extends RefCounted

func run(t,g) -> void:
	var island = g.world.barrio_farola
	t._check(island!=null,"island built in Madridejos")
	if island==null:
		return
	var houses := {}
	for h in g.world.casas:
		if h.id in ["nav_14","paz_18","paz_sa8","paz_25"]:
			houses[h.id] = h.get_node_or_null("FachadaFarola")
	t._check(houses.size()==4 and not houses.values().has(null),"four fronts around the lamp")
	for id in ["nav_14","paz_18","paz_sa8"]:
		var front = houses.get(id)
		t._check(front!=null and front.roof_area>40 and absf(front.roof_area-front.roof_outline)<0.12 and (id=="paz_sa8" or front.rail_posts>=20),id+" complete roof and corner")
	t._check(g.world.silo.windows==5 and g.world.silo.dentro!=null,"five openings and the silo entrance")
	var lamp: RigidBody3D = island.post
	var p: Vector2 = island.CENTRE
	var home := lamp.global_transform
	var l = g.lights
	var idx := -1
	for i in l._lamp_of:
		if l._lamp_of[i][0]==lamp:
			idx = i
	t._check(idx>=0 and lamp.get_meta("kind","")=="farola" and lamp.freeze,"lamp registered for lights and impacts")
	if idx<0:
		return
	var panes: Array = l._lamp_of[idx][1]
	var lit = island.Parts.mat(island.LIT)
	g.player.p = p+Vector2(0,5.9)
	g.player.sync()
	g.set_time(13.0)
	await t._frames(8)
	g.traffic._still_t = 0
	g.traffic._gather(p)
	g.traffic._index()
	t._check(g.traffic._around(p).any(func(o): return o[0]==p and o[3]==g.traffic.FIXED and o[1]==island.RADIUS),"neighbour drivers see the kerb as a fixed obstacle")
	t._check(island.global_position.distance_to(MapData.at(Vector2(524.58,328.73)))<0.05 and lamp.global_position.distance_to(MapData.at(p,0.131))<0.01,"kerb and base at San Agustin and La Paz")
	t._check(panes.size()==3 and not lit.emission_enabled,"three shades by day")
	if t.shots:
		g.phase = "selfshot"
		g.player.visible = false
		g.hud.play_ui.visible = false
		await _photo(t,g,island,"dia",Vector3(-0.09,2.24,6.45),Vector3(0,3.12,0),63)
		await _photo(t,g,island,"forja",Vector3(0.82,5.21,3.36),Vector3(0,5.39,0),36)
		await _photo(t,g,island,"isleta",Vector3(0.17,1.51,2.95),Vector3(0,0.78,0),44)
		await _photo(t,g,island,"navas",Vector3(1.50,2.1,-1.7),Vector3(2.6,3.04,-9.6),56)
		await _photo(t,g,island,"balcon",Vector3(8.15,2.44,-4.2),Vector3(2.78,3.0,-9.65),63)
		await _photo(t,g,island,"paz",Vector3(1.75,2.18,-4.4),Vector3(6.6,2.82,3.45),62)
		await _photo(t,g,island,"melocoton",Vector3(1.38,1.98,3.25),Vector3(-10.63,2.38,5.04),49)
		await _photo(t,g,island,"ochre",Vector3(-1.48,2.02,6.62),Vector3(5.8,2.91,7.01),60)
		await _photo(t,g,island,"piedra",Vector3(5.85,2.18,0.22),Vector3(13.45,3.2,-6.46),54)
		await _photo(t,g,island,"silo",Vector3(-5.3,1.94,1.6),Vector3(-5.83,1.85,-10),44)
		await _photo(t,g,island,"cruce",Vector3(2,13,9),Vector3(0,1.6,0),59)
	g.set_time(23)
	l.tick(0.5,p)
	t._check(l.standing(idx) and lit.emission_enabled and panes.all(func(m): return m.material_override==lit),"all three lanterns light up at night")
	if t.shots:
		await _photo(t,g,island,"noche",Vector3(-2.3,1.75,6.48),Vector3(0,3.18,0),58)
	var miss: Array = g.props.punch(p+Vector2(2.4,0),Vector2.LEFT)
	t._check(lamp.freeze and miss[0]==0,"walking past leaves the lamp alone")
	var hit: Array = g.props.punch(p+Vector2(0,0.55),Vector2.UP)
	await t._frames(4)
	l.tick(0.5,p)
	t._check(hit[0]==1 and hit[1]==5 and not lamp.freeze and not l.standing(idx),"one punch knocks the post over once")
	t._check(panes.all(func(m): return m.material_override!=lit and not m.material_override.emission_enabled),"all three panes dark while down")
	t._check(g.props.punch(p,Vector2.UP)[0]==0,"no second penalty while down")
	g.props.mend(true)
	await t._frames(2)
	l.tick(0.5,p)
	t._check(lamp.global_transform.is_equal_approx(home) and lamp.freeze and l.standing(idx) and panes.all(func(m): return m.material_override==lit),"post and lights restored")
	g.set_time(13.0)
	var car := {"vel":Vector2(0,-4),"off":1.1,"h":PI,"p":p+Vector2(0,1.30),"spec":{},"r":0.83,"linear_velocity":Vector3(0,0,-4)}
	var crash: Array = g.props.sweep(car)
	await t._frames(85)
	t._check(crash[0]==1 and not lamp.freeze and lamp.global_position.distance_to(home.origin)>0.3 and lamp.global_position.distance_to(home.origin)<22.0 and island.global_position.distance_to(MapData.at(p))<0.01,"car sweep moves the post but not the island")
	if t.shots:
		var mid: Vector3 = island.to_local(lamp.to_global(Vector3.UP*3.0))*0.55
		await _photo(t,g,island,"golpe",mid+Vector3(-1,8.5,6.2),mid,62)
	g.props.mend(true)
	l.tick(0.5,p)
	g.phase = "free"
	g.player.visible = true
	g.hud.play_ui.visible = true

func _photo(t,g,island,title: String,eye: Vector3,aim: Vector3,fov: float) -> void:
	var old: float = g.cam.fov
	g.cam.position = island.global_position+eye
	g.cam.look_at(island.global_position+aim)
	g.cam.fov = fov
	await t._shot("barrio_farola_"+title)
	g.cam.fov = old
