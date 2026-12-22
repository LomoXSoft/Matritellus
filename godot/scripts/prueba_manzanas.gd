extends RefCounted
## Opt-in survey. Keep snapshots and route files out of the shipped game.
const DIR := "res://shots/"
const LINKS := ["clavel","sanfrancisco","pinta","plata","sopiss","sol","bienvenida"]

func _point(p: Vector2) -> Array:
	return [p.x,p.y]

func _line(points) -> Array:
	var result := []
	for p in points:
		result.append(_point(p))
	return result

func _snapshot(t,g) -> void:
	var walls := []
	for ring in MapData.outlines:
		walls.append(_line(ring))
	var paths := {}
	for key in LINKS:
		var link = g.world.get("atajo_"+key)
		var present: bool = link!=null and link.path.size()>=2
		t._check(present,"survey shortcut "+key)
		if present:
			paths[key] = _line(link.path)
	var doors := []
	for place in g.entradas.shops():
		if place!=null:
			doors.append(_point(place.door_out))
	t._check(not doors.is_empty(),"survey outside doors")
	var spots := [_point(g.pili._house())]
	for flower in g.flowers:
		spots.append(_point(flower.p))
	var data := {"walls":walls,"paths":paths,"doors":doors,"spots":spots}
	var f := FileAccess.open(DIR+"manzanas_base.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	print("MANZANAS %d walls, %d paths, %d doors"%[walls.size(),paths.size(),doors.size()])

func _walk(space,cast: PhysicsShapeQueryParameters3D,points: Array) -> float:
	var covered := 0.0
	for i in points.size()-1:
		var a := Vector2(points[i][0],points[i][1])
		var b := Vector2(points[i+1][0],points[i+1][1])
		var n := ceili(a.distance_to(b)/0.38)
		for j in n:
			var p := MapData.at(a.lerp(b,float(j)/n),0.84)
			var q := MapData.at(a.lerp(b,float(j+1)/n),0.84)
			cast.transform = Transform3D(Basis(),p)
			cast.motion = Vector3.ZERO
			if not space.intersect_shape(cast,1).is_empty():
				return covered
			cast.motion = q-p
			if space.cast_motion(cast)[0]<0.999:
				return covered
			covered += a.distance_to(b)/n
	return -1.0

func check_wall(t,child) -> void:
	var label := "patio "+str(child.def.number)
	_check_span(t,child,child.o,child.u,child.length,label,0.35)
	# Continue past both jambs on the street side, including where the
	# neighbouring house advances in Socorro, Huertos and San Rafael.
	var distance := 0.8
	match child.def.number:
		268: distance = 1.65
		297: distance = 2.25
		395: distance = 1.3
	var line := [_point(child.spot(-0.65,distance)),_point(child.spot(child.length+0.65,distance))]
	if child.def.number==230:
		# Follow the corner of Virgen de la Paloma, 80 cm from both
		# facades. Extending the second straight would enter the first.
		var left := Vector2(-595.62,-320.61).direction_to(child.o)
		var normal := -left.orthogonal()
		var turn: Vector2 = (normal+child.out)*distance/(1.0+normal.dot(child.out))
		line[0] = _point(child.o-left*0.95+normal*distance)
		line.insert(1,_point(child.o+turn))
	var space = child.get_world_3d().direct_space_state
	t._check(_walk(space,_player_shape(),line)<0,label+" pavement past both neighbours")

func check_drawn_fronts(t,world) -> void:
	var checked := 0
	for house in MapData.houses:
		if not world.StreetFaces.DRAWN_FRONTS.has(house.id):
			continue
		var span: Vector3 = world.StreetFaces.DRAWN_FRONTS[house.id]
		var a := Vector2(house.o[0],house.o[1])
		var u := Vector2(house.u[0],house.u[1]).normalized()
		t._check(is_equal_approx(house.len,span.x),"original frontage "+house.id)
		_check_span(t,world,a+u*span.y,u,span.z-span.y,house.id,0.25)
		checked += 1
	t._check(checked==3,"Santo, Labradores and Virgen de la Paloma")

func _check_span(t,node,a: Vector2,u: Vector2,width: float,label: String,step: float) -> void:
	var b := a+u*width
	var offset := Vector2(-u.y,u.x)*0.68
	var cast := _player_shape()
	var space = node.get_world_3d().direct_space_state
	var side := [_point(a+offset+u*0.49),_point(b+offset-u*0.49)]
	t._check(_walk(space,cast,side)<0,label+" pavement clear")
	for edge in [a-u*0.31,b+u*0.31]:
		t._check(_walk(space,cast,[_point(edge+offset),_point(edge-offset)])>=0,label+" joins neighbour")
	var count := ceili(width/step)
	var closed := true
	for i in count+1:
		var mid := a.lerp(b,float(i)/count)
		if _walk(space,cast,[_point(mid+offset),_point(mid-offset)])<0:
			closed = false
			break
	t._check(closed,label+" closed across entire frontage")

func _player_shape() -> PhysicsShapeQueryParameters3D:
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.6
	capsule.radius = 0.38
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = capsule
	cast.collision_mask = 1
	return cast

func run(t,g) -> void:
	_snapshot(t,g)
	if not OS.get_cmdline_user_args().has("--rutas-manzanas"):
		return
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(DIR+"manzanas_rutas.json"))
	var cast := _player_shape()
	var space = g.world.get_world_3d().direct_space_state
	var passed := []
	for row in cases:
		var distance := _walk(space,cast,row.path)
		print("RECORRIDO ",row.id," ",distance)
		if distance<0:
			passed.append(row)
		if row.has("passable"):
			t._check(row.passable==(distance<0),"survey route "+str(row.id))
	print("MANZANAS %d/%d traversable"%[passed.size(),cases.size()])
	if not t.shots:
		return
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	for row in cases:
		if not row.has("views") or (not row.has("passable") and not passed.has(row)):
			continue
		for i in row.views.size():
			var v: Array = row.views[i]
			cam.fov = v[6]
			cam.position = MapData.at(Vector2(v[0],v[1]),v[2])
			cam.look_at(MapData.at(Vector2(v[3],v[4]),v[5]))
			await t._frames(4)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg(DIR+("cerrado_%03d_%d.jpg" if row.has("passable") else "patio_%03d_%d.jpg")%[int(row.id),i],0.94)
	cam.queue_free()
