extends RefCounted
## Opt-in survey. Keep snapshots and route files out of the shipped game.
const DIR := "res://shots/"
const LINKS := ["clavel","sanfrancisco","pinta","plata","sopiss","sol","bienvenida","gallinero","arcos"]

var pavements := []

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
		var spans: Array = world.StreetFaces.DRAWN_FRONTS[house.id]
		var a := Vector2(house.o[0],house.o[1])
		var u := Vector2(house.u[0],house.u[1]).normalized()
		t._check(is_equal_approx(house.len,spans[0]),"original frontage "+house.id)
		for j in range(1,spans.size()):
			var span: Vector2 = spans[j]
			_check_span(t,world,a+u*span.x,u,span.y-span.x,house.id+" "+str(j),0.25)
			checked += 1
	t._check(checked==24,"3 previous and 21 surveyed recesses")

# Probe the outside of the row as well as the partitions. The two
# short ends of each wall meet existing geometry, so sample inside it.
func check_low_walls(t,world) -> void:
	var space = world.get_world_3d().direct_space_state
	var cast := _player_shape()
	var faces = world.StreetFaces
	var count := 0
	for house in MapData.houses:
		if house.id not in ["rosa_6","rosa_8","rosa_10"]:
			continue
		for ring in faces.rosa_returns(house):
			var a: Vector2 = ring[0]
			var b: Vector2 = ring[3]
			var side: Vector2 = (ring[1]-a).normalized()*0.6
			var closed := MapData.outlines.has(ring) and MapData.sin_paso.has(ring)
			for j in range(1,16):
				var mid := a.lerp(b,j/16.0)
				if _walk(space,cast,[_point(mid-side),_point(mid+side)])<0:
					closed = false
			t._check(closed,house.id+" solid courtyard partition "+str(a))
			count += 1
	t._check(count==6,"Rosa | all six rendered side walls")
	var rosa := [[-390.04,-133.95],[-372.56,-127.98],[-369.52,-127.48]]
	pavements.append(["rosa",rosa])
	t._check(_walk(space,cast,rosa)<0,
		"Rosa | public pavement outside all three courtyards")
	var yard := PackedVector2Array(faces.RUI_YARD)
	t._check(MapData.outlines.has(yard) and MapData.sin_paso.has(yard),"Ruiseñor | stair inside enclosed yard")
	var u := yard[0].direction_to(yard[1])
	_check_span(t,world,yard[0],u,yard[0].distance_to(yard[1]),"Ruiseñor | stair railing",0.2)
	var end: Vector2 = faces.INFILL_HOUSES[487][1]
	var pavement := -u.orthogonal()*0.79
	var rui := [_point(yard[0]-u+pavement),_point(end+u+pavement)]
	pavements.append(["ruisenor",rui])
	t._check(_walk(space,cast,rui)<0,
		"Ruiseñor | walk across yard and garage front")

func check_rollo(t,child) -> void:
	# The paved wedge is public. Only the breakable doors should stop you in the middle.
	var walk := [[-553.523,115.607],[-552.69,113.32],[-552.95,110.18],
		[-554.43,109.67],[-557.72,109.33],[-560.72,109.08],[-562.41,108.79]]
	pavements.append(["Travesía del Rollo",walk])
	pavements.append(["Rollo · cocheras",[[-552.77,109.44],[-552.34,114.53],[-551.62,115.87]]])
	pavements.append(["Rollo · portal",[[-554.31,111.26],[-554.22,109.19]]])
	var space = child.get_world_3d().direct_space_state
	t._check(_walk(space,_player_shape(),walk)<0,"Travesía del Rollo | open to both garages and no. 4")
	var shut := _player_shape()
	shut.collision_mask |= 16
	for z in [109.16,110.26,111.58,112.99,114.17]:
		t._check(_walk(space,shut,[[-553.10,z],[-551.06,z]])>=0,"Rollo | garage frontage "+str(z))

func check_boundary(t,child) -> void:
	var line: Array = child.Tapias.FRONTS[child.def.number][0]
	var label := "front "+str(child.def.number)
	t._check(child.boxes>0,label+" built")
	var space = child.get_world_3d().direct_space_state
	var cast := _player_shape()
	var walk := []
	for i in line.size()-1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i+1]
		var u := a.direction_to(b)
		var offset := -u.orthogonal()*0.72
		walk.append(_point(a+offset))
		walk.append(_point(b+offset))
		var count := ceili(a.distance_to(b)/0.28)
		var solid := true
		for j in count+1:
			var mid := a.lerp(b,float(j)/count)
			if _walk(space,cast,[_point(mid+offset),_point(mid-offset)])<0:
				solid = false
				break
		t._check(solid,label+" solid including gate and corners")
	for edge in [0,-1]:
		var a: Vector2 = line[edge]
		var u := a.direction_to(line[1 if edge==0 else -2])
		var offset := u.orthogonal()*0.66
		var p := a-u*0.32
		t._check(_walk(space,cast,[_point(p+offset),_point(p-offset)])>=0,label+" joins neighbour")
	pavements.append([label,walk])
	t._check(_walk(space,cast,walk)<0,label+" pavement clear")

func _check_span(t,node,a: Vector2,u: Vector2,width: float,label: String,step: float) -> void:
	var b := a+u*width
	var offset := Vector2(-u.y,u.x)*0.68
	var cast := _player_shape()
	var space = node.get_world_3d().direct_space_state
	var side := [_point(a+offset+u*0.49),_point(b+offset-u*0.49)]
	pavements.append([label,side])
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

# Cross-check the survey capsule against the live walking body. Keep
# parked cars and other transient objects out of the masonry test.
func _walk_body(player,points: Array) -> bool:
	var start: Transform3D = player.global_transform
	for i in points.size()-1:
		var a := Vector2(points[i][0],points[i][1])
		var b := Vector2(points[i+1][0],points[i+1][1])
		var steps := ceili(a.distance_to(b)/0.14)
		for j in steps:
			var p := a.lerp(b,float(j)/steps)
			start.origin = Vector3(p.x,MapData.foot(p)+player.CLEAR,p.y)
			if player.test_move(start,Vector3(b.x-a.x,0,b.y-a.y)/steps,null,0.001,true):
				return false
	return true


# The two new enclosures must stop a walking player, but the path by
# the grey gate, all three roadside walks and both road forks stay open.
func _entradas_norte(t,g,space,cast) -> void:
	var plots := 0
	var trees := 0
	var standing := {}
	for tree in g.world.tree_info:
		if not tree.down:
			standing[tree.p] = true
	for site in g.world.street_plots:
		if not site.has("approach") or site.has("sierras") or site.has("variante"):
			continue
		plots += 1
		for row in site.get("grove",[]):
			if standing.has(Vector2(row[0],row[1])):
				trees += 1
		if site.has("boundary"):
			var ring: PackedVector2Array = site.boundary
			t._check(MapData.outlines.count(ring)==1 and MapData.sin_paso.has(ring),site.id+" | navigation")
			for i in ring.size():
				var a := ring[i]
				var b := ring[(i+1)%ring.size()]
				var offset := a.direction_to(b).orthogonal()*0.95
				var closed := true
				var steps := ceili(a.distance_to(b)/0.65)
				for k in steps:
					var p := a.lerp(b,(k+0.5)/steps)
					if _walk(space,cast,[_point(p+offset),_point(p-offset)])<0:
						closed = false
						break
				t._check(closed,"%s | edge %d incl. gates"%[site.id,i])
		else:
			var u: Vector2 = site.u
			var out := Vector2(u.y,-u.x)
			var a: Vector2 = site.o
			var b: Vector2 = a+u*site.len
			var offsets: Array = [5.26,-5.26] if site.id=="pinar" else ([6.6] if site.id=="damero" else [5.22])
			for offset in offsets:
				var d := out*float(offset)
				var path := [_point(a+u*4+d),_point(b-u*3+d)]
				t._check(_walk(space,cast,path)<0 and _walk_body(g.player,path),site.id+" | footway "+str(offset))
	t._check(plots==5 and trees==52,"entradas norte | five sites, 52 roadside trees standing")
	for path in [[[-141.2,-798],[-151.28,-765]],
			[[-132,-801.15],[-167.6,-809.5],[-194,-811]],
			[[-74,-1032],[-54.2,-965],[-42.25,-924.6],[-35.58,-853]],
			[[-108.29,-864],[-80.54,-1029]]]:
		t._check(_walk(space,cast,path)<0 and _walk_body(g.player,path),"north | through route "+str(path[0]))

# The country plots by the Camino de las Sierras (fincas_sierras.gd): every edge shut to a walker,
# both lanes and the track open, trees standing off the lanes.
func _fincas_sierras(t,g,space,cast) -> void:
	var standing := {}
	for tree in g.world.tree_info:
		if not tree.down:
			standing[tree.p] = true
	var plots := 0
	for site in g.world.street_plots:
		if not site.has("sierras"):
			continue
		plots += 1
		var up := 0
		for row in site.grove:
			if standing.has(Vector2(row[0],row[1])):
				up += 1
		t._check(up==site.grove.size(),"%s | %d of %d trees standing"%[site.id,up,site.grove.size()])
		var ring: PackedVector2Array = site.boundary
		t._check(MapData.outlines.count(ring)==1 and MapData.sin_paso.has(ring),site.id+" | navigation")
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			var offset := a.direction_to(b).orthogonal()*0.95
			var closed := true
			var steps := ceili(a.distance_to(b)/0.65)
			for k in steps:
				var p := a.lerp(b,(k+0.5)/steps)
				if _walk(space,cast,[_point(p+offset),_point(p-offset)])<0:
					closed = false
					break
			t._check(closed,"%s | edge %d shut"%[site.id,i])
	t._check(plots==4,"fincas de las Sierras | four plots")
	for path in [[[-673.6,797.5],[-712.0,787.0],[-764.0,767.2],[-800.0,755.0],[-846.0,740.8]],
			[[-655.2,710.6],[-709.0,691.0],[-736.6,680.2]],
			[[-653.2,707.0],[-665.8,750.2],[-674.0,797.0]]]:
		t._check(_walk(space,cast,path)<0 and _walk_body(g.player,path),"fincas | open lane from "+str(path[0]))

func run(t,g) -> void:
	_snapshot(t,g)
	if not OS.get_cmdline_user_args().has("--rutas-manzanas"):
		return
	var cases: Array = JSON.parse_string(FileAccess.get_file_as_string(DIR+"manzanas_rutas.json"))
	var cast := _player_shape()
	var space = g.world.get_world_3d().direct_space_state
	var passed := []
	var keep: int = g.player.collision_mask
	g.player.collision_mask = 1
	_entradas_norte(t,g,space,cast)
	_fincas_sierras(t,g,space,cast)
	preload("res://scripts/prueba_variante.gd").run(self,t,g,space,cast)
	var ramp := Vector2(-2.620,-68.561)
	var ground := MapData.foot(ramp)
	t._check(absf(ground-2.895)<0.02,"Parto garage slope")
	var parked = preload("res://scripts/car.gd").new()
	g.add_child(parked)
	parked.setup("panda",0xffffff,ramp,0.0)
	parked.park()
	parked.doze(false)
	parked.global_position.y = ground+0.12
	parked.doze(true)
	t._check(absf(parked.global_position.y-ground-0.12)<0.01,"Parto parked car stays on slope")
	parked.queue_free()
	var ray := PhysicsRayQueryParameters3D.create(Vector3(ramp.x,5.0,ramp.y),Vector3(ramp.x,1.0,ramp.y),1)
	ray.hit_back_faces = true
	var hit: Dictionary = space.intersect_ray(ray)
	t._check(not hit.is_empty() and absf(hit.position.y-ground)<0.02,"Parto garage physical floor")
	t._check(_walk_body(g.player,[[-7.285, -76.332], [-11.43, -68.343]]),"Parto pavement")
	t._check(_walk_body(g.player,[[-10.039, -71.632], [-9.151, -71.171], [5.948, -59.452]]),"Parto walkway")
	t._check(_walk_body(g.player,[[0.506, -63.728], [1.551, -65.743]]),"Parto landing")
	t._check(_walk_body(g.player,[[-9.031, -73.576], [-1.838, -68.2]]),"Parto approach")
	t._check(not _walk_body(g.player,[[-2.551, -68.694], [-0.072, -66.957]]),"Parto garage")
	t._check(not _walk_body(g.player,[[-5.002, -70.483], [-5.923, -68.708]]),"Parto railing")
	t._check(not _walk_body(g.player,[[5.944, -59.443], [7.85, -58.341]]),"Parto back")
	t._check(absf(MapData.foot(Vector2(-9.023,-71.071))-4.04)<0.015,"Parto deck 0.16")
	t._check(absf(MapData.foot(Vector2(-1.287,-65.049))-4.71)<0.015,"Parto deck 9.8")
	t._check(absf(MapData.foot(Vector2(4.491,-60.551))-4.87)<0.015,"Parto deck 17")
	for row in cases:
		# Survey 157 crosses a gate that used to be solid masonry.
		# Test the intact street here. The drive test covers the broken state.
		cast.collision_mask = (1 | 16) if int(row.id)==157 else 1
		g.player.collision_mask = cast.collision_mask
		var distance := _walk(space,cast,row.path)
		print("RECORRIDO ",row.id," ",distance)
		if distance<0:
			passed.append(row)
		if row.has("passable"):
			t._check(row.passable==(distance<0),"survey route "+str(row.id))
			t._check(_walk_body(g.player,row.path)==row.passable,"walking body "+str(row.id))
	g.player.collision_mask = keep
	print("MANZANAS %d/%d traversable"%[passed.size(),cases.size()])
	if not t.shots or OS.get_cmdline_user_args().has("--atajos"):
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
