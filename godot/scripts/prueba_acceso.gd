extends RefCounted
## The south access by the old road (acceso_sur.gd). `m` is prueba_manzanas.gd, which has the walkers.
const Obra := preload("res://scripts/acceso_sur.gd")
const Trazo := preload("res://scripts/acceso_trazo.gd")
const Pasos := preload("res://scripts/pasos_cebra.gd")
const ZONA := Rect2(696,695,520,430)

static func _suelo(space,p: Vector2) -> float:
	for q: Vector2 in [p,p+Vector2(0.02,0.013)]:
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(q,3.0),MapData.at(q,-9.0),1)
		ray.hit_back_faces = false
		var hit: Dictionary = space.intersect_ray(ray)
		if not hit.is_empty():
			return hit.position.y
	return NAN

## the lanes as the traffic drives them: nothing solid in a car's way, no splitter under its wheels
static func _carriles(t,g,space) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(1.95,1.0,2.2)
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = box
	cast.collision_mask = 1
	var hits := []
	var over := []
	var n := 0
	for s in MapData.segs:
		if s.road.k!=0 or not ZONA.has_point((s.a+s.b)*0.5) or (s.a.y>1085.0 and s.a.x<800.0) or not MapData.drivable(s):
			continue
		for way in [[s.a,s.b,1],[s.b,s.a,-1]]:
			if int(s.road.get("ow",0))*int(way[2])<0:
				continue
			var u: Vector2 = way[0].direction_to(way[1])
			var side := Vector2(-u.y,u.x)*clampf(MapData.fitted_hw(s)*0.3,0.6,1.25)
			var steps := ceili(way[0].distance_to(way[1])/1.0)
			for k in steps+1:
				var p: Vector2 = way[0].lerp(way[1],float(k)/steps)+side
				n += 1
				cast.transform = Transform3D(Basis(Vector3.UP,atan2(u.x,u.y)),MapData.at(p,0.95))
				var found: Array = space.intersect_shape(cast,1)
				# (props.gd leaves one of the town's jumps, a tipped trailer, on the bypass)
				if not found.is_empty() and not g.props.ramps.any(func(r): return (r.p as Vector2).distance_to(p)<float(r.length)*0.5+3.0):
					var ray := PhysicsRayQueryParameters3D.create(MapData.at(p,9.0),MapData.at(p,-2.0),1)
					var top: Dictionary = space.intersect_ray(ray)
					hits.append([p,str(found[0].collider),top.position.y-MapData.height(p) if not top.is_empty() else -99.0])
				for key in Trazo.ISLETAS:
					var kerb := Obra._pts(Trazo.ISLETAS[key].bordillo)
					for w in [-0.8,0.0,0.8]:
						if Geometry2D.is_point_in_polygon(p+u.orthogonal()*w,kerb):
							over.append([key,p])
				if p.distance_to(Obra.C)<Obra.R+0.9:
					over.append(["centre",p])
	t._check(n>1500 and hits.is_empty(),"acceso | lanes free, %d places, blocked %s"%[n,str(hits.slice(0,6))])
	t._check(over.is_empty(),"acceso | no lane over an island %s"%str(over.slice(0,6)))

## on its own, or in one load with others: run_tests.py lote=accesosur (selftest.gd LOTE_SITIOS)
func run(t,g) -> void:
	var m = preload("res://scripts/prueba_manzanas.gd").new()
	var keep: int = g.player.collision_mask
	g.player.collision_mask = 1
	await _todo(m,t,g,g.world.get_world_3d().direct_space_state,m._player_shape())
	_mastil(t,g)
	if OS.get_cmdline_user_args().has("--fotos-noche"):      # (with --window: the mast from near and from afar)
		await _noche(t,g)
	g.player.collision_mask = keep

static func _todo(m,t,g,space,cast) -> void:
	_carriles(t,g,space)
	# the ground whole, and feet and shoes where the kerbed tops are
	var holes := []
	var off := 0.0
	var up := 0
	for x in range(700,836,2):
		for z in range(868,990,2):
			var p := Vector2(x+0.37,z+0.21)
			var y := _suelo(space,p)
			if is_nan(y):
				holes.append(p)
			elif MapData.on_deck(p) and y<MapData.foot(p)+0.3:
				up += 1
				off = maxf(off,absf(y-MapData.foot(p)))
	t._check(holes.is_empty(),"acceso | no holes %s"%str(holes.slice(0,6)))
	t._check(up>280 and off<0.03,"acceso | %d places on the kerbed ground, feet within %.3f"%[up,off])
	# one zebra, the hand-painted one
	var auto := []
	for z in Pasos.new().crossings:
		if Rect2(700,866,132,116).has_point(z.centre):
			auto.append(z.centre)
	t._check(auto.is_empty(),"acceso | no zebra of the town's %s"%str(auto))
	# on foot: over the zebra, along the shoulders, across the tracks and to the monument; not through rails or stone
	var e := Obra.en("norte",Vector2(775.3,870.6))
	var v := Vector2(-e[1].y,e[1].x)
	for way in [["zebra",[e[0]-v*5.2,e[0]+v*5.2]],["to the monument",[Obra.C+Vector2(-29,-2),Obra.C+Vector2(-2.6,-1.4)]],
			["track over the town's arm",[Vector2(797.6,811),Vector2(775,813)]],["track over the bypass",[Vector2(905.5,895),Vector2(904.5,869)]],
			["shoulder",[Obra.en("norte",Vector2(800,745),6.2)[0],Obra.en("norte",Vector2(789,802),6.2)[0]]]]:
		t._check(m._walk_body(g.player,m._line(way[1])),"acceso | open: "+way[0])
	for way in [["rail east of the town's arm",[Obra.en("norte",Vector2(803,730),-5.8)[0],Obra.en("norte",Vector2(803,730),-9.0)[0]]],
			["rail of the bypass",[Obra.en("este",Vector2(980,820),5.2)[0],Obra.en("este",Vector2(980,820),9.0)[0]]],
			["monument",[Obra.MONUMENTO+Vector2(-2,0.2),Obra.MONUMENTO+Vector2(2,0.2)]],["mast",[Obra.MASTIL+Vector2(-1.5,0),Obra.MASTIL+Vector2(1.5,0)]]]:
		t._check(m._walk(space,cast,m._line(way[1]))>=0.0,"acceso | shut: "+way[0])
	# its signs, its lamps
	var plots := {}
	for plot in g.world.street_plots:
		if plot.has("acceso"):
			plots[plot.acceso] = plot
	var signs := 0
	var lamps := 0
	for row in plots.glorieta.signs:
		for post in g.world.senales_urbanas.posts:
			if Vector2(post.position.x,post.position.z).distance_to(row[0])<0.05 and post.get_meta("panel")==row[2]:
				signs += 1
	for row in plots.norte.lamps:
		for lamp in g.world.lamp_bodies:
			if Vector2(lamp.body.global_position.x,lamp.body.global_position.z).distance_to(row[0])<0.05:
				lamps += 1
	t._check(signs==plots.glorieta.signs.size() and lamps==plots.norte.lamps.size(),"acceso | %d signs, %d lamps"%[signs,lamps])
	t._check(g.world.acceso_sur!=null,"acceso | the mast is lit by the clock")
	var draws := 0
	for node in g.world.find_children("Acceso*","Node3D",true,false):
		var mine := 0
		for mi in node.find_children("*","GeometryInstance3D",true,false):
			mine += mi.multimesh.mesh.get_surface_count() if mi is MultiMeshInstance3D else (mi.mesh.get_surface_count() if mi is MeshInstance3D and mi.mesh!=null else 1)
		print("  acceso: %s %d draws"%[node.name,mine])
		draws += mine
	t._check(draws<300,"acceso | %d draws"%draws)
	await _coches(t,g)

## the mast's light hangs low, to reach the cobbles; its glow, up at the four lamps; every other lamp has them together
static func _mastil(t,g) -> void:
	var foot := MapData.at(Obra.MASTIL,Obra.ALTO)
	var seen := []
	var others := 0
	for i in g.lights._lamps:
		var at: Vector3 = g.lights.spots[i]
		var up: float = g.lights._glow_at(i,true).origin.y-at.y
		if Vector2(at.x,at.z).distance_to(Obra.MASTIL)<0.1:
			seen.append([at.y-foot.y,at.y+up-foot.y])
		elif absf(up)>0.001 and not g.lights._arms_of.has(i):      # (several arms: a glow at each head, prueba_alumbrado.gd looks at them)
			others += 1
	t._check(seen.size()==1 and absf(seen[0][0]-8.6)<0.05 and absf(seen[0][1]-11.85)<0.1 and others==0,"acceso | the mast's light and glow, metres up %s, %d other glows moved"%[str(seen),others])

static func _noche(t,g) -> void:
	t.shots = true
	g.menu.close()
	g.hud.play_ui.visible = false
	g.set_rain(false,1e9)
	g.set_time(22.0)
	g.phase = "selfshot"
	g.player.visible = false
	for v in [["cerca",Vector2(759,950),1.9,Obra.MASTIL,5.6,72.0],["suelo",Vector2(766,941),4.2,Obra.MASTIL,0.6,62.0],["lejos",Vector2(777,868),2.2,Obra.MASTIL,5.0,40.0]]:
		g.player.p = Obra.MASTIL+Vector2(0,3)
		g.player.sync()
		g.cam.global_position = MapData.at(v[1],v[2])
		g.cam.look_at(MapData.at(v[3],v[4]))
		g.cam.fov = v[5]
		for k in 8:
			g.lights.tick(0.45,Obra.MASTIL)
			await t._frames(2)
		await t._shot("acceso_noche_"+v[0])
	g.player.visible = true
	g.phase = "free"

## real cars round the roundabout
static func _coches(t,g) -> void:
	var traffic = g.traffic
	var frozen_rails: bool = traffic.rails
	var most: int = traffic.max_cars
	traffic.clear()
	traffic.max_cars = 0
	traffic.rails = false
	g.menu.close()
	g.phase = "free"
	g.chavisca = false
	g.player.p = Obra.C+Vector2(0,2.6)
	g.player.sync()
	var mine := []
	for row in [[3012,3011],[113,618],[114,113],[612,615],[620,624],[589,605],[3011,603],[115,114]]:
		if MapData.seg_between(row[0],row[1])==null or not traffic.one_way_ok(row[0],row[1]):
			continue
		var e: Dictionary = traffic.add("panda",0,row[0],row[1])
		mine.append({"e":e,"seen":{},"far":0.0,"last":e.car.p})
	var bad := []
	for tick in 120:
		await t._frames(10)
		for c in mine:
			if not is_instance_valid(c.e.car) or not traffic.list.has(c.e):
				continue
			var p: Vector2 = c.e.car.p
			c.seen[Vector2i(c.e.a,c.e.b)] = true
			c.far += p.distance_to(c.last)
			c.last = p
			if p.distance_to(Obra.C)<Obra.R+0.4:
				bad.append(["centre",p])
			for key in Trazo.ISLETAS:
				if Geometry2D.is_point_in_polygon(p,Obra._pts(Trazo.ISLETAS[key].bordillo)):
					bad.append([key,p])
	var moved := 0
	var said := ""
	for c in mine:
		said += " %d m"%roundi(c.far)
		if c.far>60.0:
			moved += 1
	t._check(mine.size()>=5 and moved>=mine.size()-1,"acceso | traffic goes round:%s"%said)
	t._check(bad.is_empty(),"acceso | traffic keeps off the islands %s"%str(bad.slice(0,5)))
	traffic.clear()
	traffic.rails = frozen_rails
	traffic.max_cars = most
