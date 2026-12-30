extends RefCounted

const Pan = preload("res://scripts/pancarta.gd")
const Market = preload("res://scripts/mercao.gd")

func run(t,g,shots: bool) -> void:
	var v = g.world.vallas_juan_carlos
	t._check(v != null,"double hoarding on Juan Carlos I")
	if v == null:
		return
	var approach := Vector2(-552.43,176.96)
	var clearance := INF
	for x: float in [-4.22,0.0,4.22]:
		for z: float in [-0.5,0.12]:
			clearance = minf(clearance,MapData.road_edge_dist(v.spot(x,z))-MapData.PAVEMENT_OUT/2)
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	t._check(clearance>0 and v._to_frame(approach).y>38.0,"faces the approach, clear of pavement by %.2f m" % clearance)
	t._check(t._parcel_wall(space,v.spot(0,1),v.spot(0,-1)) and not t._parcel_wall(space,v.spot(0,1),v.spot(0,2)),"solid post and open ground in front")
	var audit: Dictionary = t._zfight_scan_obra(v)
	for group in audit.clusters.values():
		if group[9]:
			print("vallas: ",group[0]," ",group[7]," ",group[8]," ",group[4]/group[5])
	t._check(audit.exact_area<0.01,"hoarding coplanar faces %.4f m2" % audit.exact_area)
	g.set_rain(false,1e9)
	g.chavisca = false
	g.weekday = 0
	g.day_n = 0
	g.player.p = v.spot(0,10)
	g.player.sync()
	g.set_time(14.5)
	await t._frames(12)
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	var centre: Vector3 = v.transform*Vector3(0,4.18,0)
	if shots:
		g.lights.tick(0.55,g.player.p)
		await _photo(t,g,"calle",MapData.at(approach,2.6),centre,31)
		await _photo(t,g,"avenida",v.transform*Vector3(4.5,1.9,19.5),v.transform*Vector3(-1.5,3.84,0),32)
		await _photo(t,g,"solar",v.transform*Vector3(-19,24,24),v.transform*Vector3(0,1.5,4),49)
		await _photo(t,g,"dorso",v.transform*Vector3(8,3,-13),centre,38)
	var wall = g.world.get_node_or_null("CartelesReal")
	t._check(_wall_matches(wall,[Pan.linea(0),Pan.linea(1)]),"Real | two fair bills and the permanent telegraph plate")
	var ads := {}
	var first: String = v.title.text
	var texture = v.print_face.albedo_texture
	g.set_time(23.95)
	await t._frames(2)
	t._check(texture != null and texture==v.print_face.albedo_texture,"same sheet until midnight")
	g.clock_hold = false
	g._advance_clock(g.day_seconds/240.0)
	await t._frames(2)
	t._check(v.day==1 and v.title.text!=first and g.clock<0.1,"game clock crosses midnight and replaces the lower sheet")
	g.weekday = 0
	g.set_time(14.5)
	var count: int = v.Ads.LIST.size()
	for i in count:
		g.day_n = i
		await t._frames(2)
		var fits := true
		for l: Label3D in [v.title,v.caption]:
			fits = fits and l.font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.font_size).x*l.pixel_size<4.4
		t._check(v.day==i and fits and v.print_face.albedo_texture!=null and not ads.has(v.title.text)
			and v.event_lines[0].text==Pan.linea(0),"daily print %d %s" % [i,v.title.text])
		ads[v.title.text] = i
		if shots:
			g.lights.tick(0.55,g.player.p)
			await _photo(t,g,str(i),v.transform*Vector3(2.6,2.25,13.8),centre,37)
	g.day_n = count
	await t._frames(2)
	t._check(v.title.text==first,"cycle wraps")
	g.day_n = 3*count+1
	await t._frames(2)
	t._check(ads.get(v.title.text)==1,"absolute date after time skip")
	var ad = v.print_face.albedo_texture
	g.weekday = Market.DAY
	g.eventos.set_paused(false)
	await t._frames(2)
	t._check(Pan.es_mercado() and v.event_lines[0].text==Market.SIGN[0] and v.event_lines[1].text==Market.SIGN[1]
		and ad==v.print_face.albedo_texture,"Tuesday changes only the upper board")
	t._check(_wall_matches(wall,Market.SIGN),"Real | both bills announce the market on Tuesday")
	if shots:
		await _photo(t,g,"martes",v.transform*Vector3(-4.3,1.8,13.2),centre,39)
	g.weekday = 2
	g.eventos.set_paused(true)
	t._check(not Pan.es_mercado() and v.event_lines[0].text==Pan.linea(0) and v.event_lines[1].text==Pan.linea(1),"event restored")

	t._check(_wall_matches(wall,[Pan.linea(0),Pan.linea(1)]),"Real | both bills revert after the market")

func _wall_matches(wall,expected: Array) -> bool:
	if wall == null or wall.lines.size()!=4 or wall.plate.text!="TELEGRAFOS":
		return false
	for i in 4:
		if wall.lines[i].text!=expected[i%2]:
			return false
	return true

func _photo(t,g,id: String,eye: Vector3,aim: Vector3,fov: float) -> void:
	g.cam.global_position = eye
	g.cam.look_at(aim)
	g.cam.fov = fov
	await t._shot("vallas_"+id)
