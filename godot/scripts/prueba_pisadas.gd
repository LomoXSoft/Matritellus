extends RefCounted

# Test-only. Sample the geometry actually drawn under the avatar, independently
# of the pavement lookup table, collision terrain and the portal's decks.
var points := {}
var cells := {}
const CELL := MapData.WALK_CELL
var vertices := PackedVector3Array()
var grid := {}
var bake := false

func _index(cell: Vector2i,a: Vector3,b: Vector3,c: Vector3,start: int) -> int:
	if start<0:
		start = vertices.size()
		vertices.append(a)
		vertices.append(b)
		vertices.append(c)
	if not grid.has(cell):
		grid[cell] = [cell.x,cell.y]
	grid[cell].append(start)
	return start

func _save() -> void:
	var f := FileAccess.open("res://data/aceras_repaso.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"cell":CELL,"xyz":Marshalls.raw_to_base64(vertices.to_byte_array()),"cells":grid.values()}))
	f.close()
	MapData.load_walk_surfaces()
	print("PISADAS index ",vertices.size()/3," triangles ",grid.size()," cells")

func _sample(label: String,p: Vector2) -> void:
	if points.has(p):
		return
	var cell := Vector2i((p/CELL).floor())
	if not cells.has(cell):
		cells[cell] = []
	cells[cell].append(p)
	points[p] = [label,MapData.foot(p),-INF,""]

func _line(label: String,path: Array) -> void:
	for i in path.size()-1:
		var a := Vector2(path[i][0],path[i][1])
		var b := Vector2(path[i+1][0],path[i+1][1])
		var n := maxi(1,ceili(a.distance_to(b)/0.15))
		for j in n+1:
			_sample(label,a.lerp(b,float(j)/n))

func _floors(t,g) -> void:
	var meshes := []
	t._aceras_meshes(g.world,meshes)
	for mi: MeshInstance3D in meshes:
		if not mi.is_visible_in_tree() or not mi.mesh is ArrayMesh:
			continue
		var bounds := mi.global_transform*mi.get_aabb()
		var rect := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z).grow(0.001)
		if rect.get_area()<0.005:
			continue
		var nearby := false
		for cell: Vector2i in cells:
			if rect.intersects(Rect2(Vector2(cell)*CELL,Vector2.ONE*CELL)):
				nearby = true
				break
		if not nearby:
			continue
		var vs: PackedVector3Array = mi.global_transform*mi.mesh.get_faces()
		for i in range(0,vs.size(),3):
			var a := vs[i]
			var b := vs[i+1]
			var c := vs[i+2]
			var normal := (b-a).cross(c-a)
			if absf(normal.y)<0.0001 or normal.y*normal.y<0.82*normal.length_squared():
				continue
			var x := Vector2(a.x,a.z)
			var y := Vector2(b.x,b.z)
			var z := Vector2(c.x,c.z)
			var lo := Vector2i((x.min(y).min(z)/CELL).floor())
			var hi := Vector2i((x.max(y).max(z)/CELL).floor())
			var start := -1
			var mid := (a+b+c)/3.0
			var pavement := bake and absf(mid.y-MapData.height(Vector2(mid.x,mid.z)))<0.105
			# Large triangles (e.g. the ground beyond the map) can't be paving.
			if (hi.x-lo.x+1)*(hi.y-lo.y+1)>10000:
				continue
			for u in range(lo.x,hi.x+1):
				for v in range(lo.y,hi.y+1):
					var near = cells.get(Vector2i(u,v))
					if near==null:
						continue
					if pavement:
						start = _index(Vector2i(u,v),a,b,c,start)
					for p: Vector2 in near:
						# Include points exactly on a shared edge (e.g. the terrain diagonal).
						var ab := (y-x).cross(p-x)
						var bc := (z-y).cross(p-y)
						var ca := (x-z).cross(p-z)
						if minf(ab,minf(bc,ca))<0.0 and maxf(ab,maxf(bc,ca))>0.0:
							continue
						var level := a.y-((p.x-a.x)*normal.x+(p.y-a.z)*normal.z)/normal.y
						var row: Array = points[p]
						if level>row[2] and level<row[1]+0.24:
							row[2] = level
							row[3] = mi.name

func _stand(player,p: Vector2) -> void:
	MapData.sunk_eye = p
	MapData.sunk_eye_at = Engine.get_process_frames()
	player.p = p
	player.y = 0.0
	player._sunk_p = Vector2.INF
	player.sync()

func run(t,g,survey) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var player = g.player
	player.set_physics_process(false)
	MapData.built_refresh()
	while MapData.built_holding:
		MapData.built_step(INF)
	var portal = g.world.casas.filter(func(h): return h.id=="parto_b301")[0]
	for row in survey.pavements:
		_line(row[0],row[1])
	for path in [[[13,0.72],[22,0.72]],[[18.44,0.8],[18.44,0],[21.9,-18.8],[18.58,-19]],[[16.25,0.8],[16.65,-3.11],[17.71,-7.95]]]:
		var route := []
		for pt in path:
			route.append(survey._point(portal.spot(pt[0],pt[1])))
		_line("parto",route)
	var sites := []
	for row in [["escalon",18.46,0.15],["pasarela",19.1,3.8],["rampa",17.52,6.6],["patio",20.75,16.3],["fondo",19.5,18.3]]:
		sites.append([row[0],portal.spot(row[1],-row[2]),portal.spot(row[1]-1.12,-row[2]+2.5)])
	sites.append(["juanxxiii",Vector2(463.68,-74.16),Vector2(465,-77.6)])
	sites.append(["arroyuelo",Vector2(-271.98,119.21),Vector2(-275.0,119.74)])
	for row in survey.pavements:
		if row[0] in ["rosa","ruisenor"]:
			var path: Array = row[1]
			var a := Vector2(path[0][0],path[0][1])
			var b := Vector2(path[1][0],path[1][1])
			var p := a.lerp(b,0.55)
			sites.append([row[0],p,p-a.direction_to(b).orthogonal()*3.75])
	for site in sites:
		_sample(site[0],site[1])
	bake = OS.get_cmdline_user_args().has("--escribe") and ["--tanda1","--tanda2","--tanda3"].all(func(flag): return OS.get_cmdline_user_args().has(flag))
	_floors(t,g)
	if bake:
		_save()
	var out := FileAccess.open("res://shots/pisadas.tsv",FileAccess.WRITE)
	var missing := 0
	var worst := 0.0
	var local_max := 0.0
	var high := 0
	for p: Vector2 in points:
		_stand(player,p)
		var row: Array = points[p]
		var feet: float = player.vis.global_position.y
		var diff: float = feet-row[2]
		out.store_line("%s\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f\t%s"%[row[0],p.x,p.y,feet,row[2],diff,row[3]])
		if not is_finite(diff):
			missing += 1
			continue
		worst = maxf(worst,absf(diff))
		if row[0]=="parto":
			local_max = maxf(local_max,absf(diff))
		if absf(diff)>0.015:
			high += 1
	out.close()
	print("PISADAS samples ",points.size()," routes ",survey.pavements.size()," missing ",missing," high ",high," max ",worst," local ",local_max)
	t._check(missing==0 and high==0 and points.size()>500,"visible support on the surveyed paths")
	var flowers: Array = g.flowers.filter(func(f): return f.get("id","")=="portal_parto" and f.get("hidden",false))
	t._check(flowers.size()==1,"Parto | one hidden flower")
	if flowers.size()!=1:
		return
	var flower: Dictionary = flowers[0]
	var fp: Vector2 = flower.p
	var approach := [survey._point(portal.spot(21.86,-18.6)),survey._point(fp)]
	t._check(survey._walk_body(player,approach) and absf(flower.node.global_position.y-MapData.foot(fp)-0.12)<0.01,"Parto | flower reachable on landing")
	if t.shots:
		var cam := Camera3D.new()
		g.add_child(cam)
		cam.current = true
		cam.fov = 59
		for site in sites:
			var p: Vector2 = site[1]
			var eye: Vector2 = site[2]
			player.h = PI*0.5-p.angle_to_point(eye)
			_stand(player,p)
			player.anim(false,0.0,0.0)
			if site[0] in ["rampa","pasarela"]:
				for foot in [player._fl,player._fr]:
					var sole: Vector3 = foot.to_global(Vector3(0,-0.13,0))
					var dy := sole.y-MapData.foot(Vector2(sole.x,sole.z))
					t._check(absf(dy)<0.012,site[0]+" sole "+str(dy))
			cam.position = Vector3(eye.x,MapData.foot(p)+0.87,eye.y)
			cam.look_at(player.global_position+Vector3.UP*0.78)
			await t._frames(5)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/pisada_"+site[0]+".jpg",0.95)
		cam.queue_free()
	var before: int = g.saffron
	var count: Array = g.hidden_saffron()
	_stand(player,fp)
	g.set_physics_process(true)
	await t._frames(12)
	t._check(flower.get("gone",false) and not flower.node.visible and g.saffron==before+1 and g.hidden_saffron()[0]==count[0]+1 and "portal_parto" in g.stats.get("saffron_hidden",[]),"Parto | picked once and recorded")
