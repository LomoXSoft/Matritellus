extends RefCounted
## Opt-in inspection only. Sample the visible floor on the same half-metre
## grid as drawn_depth, including ground outside the pavement tests.
const STEP := MapData.DRAWN_CELL
const MIN_SINK := 0.075
const SITES := [
	["tur",-577.75,-674.25,110,-575.75,-678.25,22],
	["mag",-518.75,-395.75,77,-518.75,-391.25,90],
	["oas",396.75,799.75,-145,394.75,803.75,158.5],
	["cip",-639.25,-510.25,41,-643.75,-509.75,-90],
	["raf",242.75,-166.75,123,242.25,-162.25,-17],
	["tv",-182.25,306.25,8,-186.75,306.25,-111],
	["sil",-520.25,-423.75,18,-515.75,-423.25,87],
	["tol",461.75,381.25,-45,458.25,377.75,-133],
	["jc",-709.25,216.25,-105],
	["cons",-902.75,263.75,-103],
	["ana",877.25,263.25,13],
	["sue",-79.25,-673.25,-39],
	["rosa",-385.25,-119.25,15],
	["peso",-414.25,118.75,124],
	["arro",-166.75,-293.75,195],
	["reyes",222.5,-445.24,29]
]
# Ground offsets measured from the visible triangles, independent of the
# baked table. A four-centimetre tolerance includes unraised shallow soil.
const SURFACE := {
	"tur":-0.024,"mag":0.086,"oas":0.009,"cip":0.063,"raf":0.063,
	"tv":0.061,"sil":0.062,"tol":0.087,"jc":0.068,"cons":0.035,
	"ana":0.090,"sue":0.052,"rosa":0.081,"peso":0.130,"reyes":-0.037,"arro":0.012,
}
var hits := {}
var faces := 0
var samples := 0

func scan(t,g) -> void:
	MapData.built_refresh()
	while MapData.built_holding:
		MapData.built_step(INF)
	t._check(not MapData.floors_off and not MapData._slab_v.is_empty() and MapData._floors_ok and not MapData.built_roots.is_empty(),"support survey | depth map ready")
	var meshes := []
	t._aceras_meshes(g.world,meshes)
	var count := 0
	for mi: MeshInstance3D in meshes:
		if not mi.is_visible_in_tree():
			continue
		var root: Node = mi
		while root.get_parent()!=g.world:
			root = root.get_parent()
		var scr: Script = root.get_script()
		var label: String = scr.resource_path.get_file() if scr else String(root.name)
		if root==mi and label.begins_with("lote_"):
			label = label.split("_",false,2)[-1]
		var mesh := mi.mesh
		for sf in mesh.get_surface_count():
			if mesh is ArrayMesh and mesh.surface_get_primitive_type(sf)!=Mesh.PRIMITIVE_TRIANGLES:
				continue
			var data := mesh.surface_get_arrays(sf)
			if data.is_empty() or data[Mesh.ARRAY_VERTEX]==null:
				continue
			var vs: PackedVector3Array = mi.global_transform*(data[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ix: PackedInt32Array = data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var n := ix.size() if not ix.is_empty() else vs.size()
			for i in range(0,n-2,3):
				var a := vs[i if ix.is_empty() else ix[i]]
				var b := vs[i+1 if ix.is_empty() else ix[i+1]]
				var c := vs[i+2 if ix.is_empty() else ix[i+2]]
				var normal := (b-a).cross(c-a)
				if absf(normal.y)<0.012 or normal.y*normal.y<0.90*normal.length_squared():
					continue
				var m := (a+b+c)/3.0
				var dy := m.y-MapData.height(Vector2(m.x,m.z))
				if dy < -0.11 or dy>0.20:
					continue
				_triangle(a,b,c,label)
		count += 1
	var cast = preload("res://scripts/prueba_manzanas.gd").new()._player_shape()
	cast.collision_mask = 1|8|16
	var space = g.world.get_world_3d().direct_space_state
	var out := FileAccess.open("res://shots/apoyos.csv",FileAccess.WRITE)
	out.store_line("x,z,surface,offset,feet,dip,mm,indoors,blocked")
	var exposed := {}
	for p: Vector2 in hits:
		var row: Array = hits[p]
		cast.transform = Transform3D(Basis(),MapData.at(p,0.84))
		var blocked: bool = not space.intersect_shape(cast,1).is_empty()
		var indoors: bool = t._aceras_indoors(p)
		if not indoors and not blocked:
			exposed[p] = true
		out.store_line("%.2f,%.2f,%s,%.3f,%.3f,%.3f,%d,%d,%d"%[p.x,p.y,row[0],row[1],row[2],row[3],roundi(row[4]*1000),int(indoors),int(blocked)])
	out.close()
	# Spot new continuous patches too, not just the named reproductions.
	# Shrink the grid one half-metre per pass. Keep thin kerbs, posts and
	# doorsteps in the CSV for review without treating them as whole yards.
	var original := exposed.size()
	for width in range(2,7):
		var squares := {}
		for p: Vector2 in exposed:
			if exposed.has(p+Vector2(STEP,0)) and exposed.has(p+Vector2(0,STEP)) and exposed.has(p+Vector2(STEP,STEP)):
				squares[p] = true
		exposed = squares
	print("APOYOS unblocked exterior cells ",original,", 3 m squares ",exposed.size())
	t._check(exposed.is_empty(),"support survey | no 3 m exterior patch sunk by 7.5 cm or more")
	for site in SITES:
		t._check(not hits.has(Vector2(site[1],site[2])), "support survey | %s" % site[0])
	print("APOYOS meshes %d, triangles %d, samples %d, candidates %d"%[count,faces,samples,hits.size()])

func _triangle(a: Vector3,b: Vector3,c: Vector3,label: String) -> void:
	var start := Vector2(a.x,a.z)
	var u := Vector2(b.x,b.z)-start
	var v := Vector2(c.x,c.z)-start
	var det := u.cross(v)
	var lo := start.min(start+u).min(start+v)
	var hi := start.max(start+u).max(start+v)
	faces += 1
	for i in range(floori(lo.x/STEP),floori(hi.x/STEP)+1):
		for j in range(floori(lo.y/STEP),floori(hi.y/STEP)+1):
			var p := Vector2(i+0.5,j+0.5)*STEP
			var ab := (p-start).cross(v)/det
			var ac := u.cross(p-start)/det
			if ab<0 or ac<0 or ab+ac>1:
				continue
			var ground := MapData.height(p)
			var level := a.y+ab*(b.y-a.y)+ac*(c.y-a.y)-ground
			if level < -0.099 or level>0.15:
				continue
			samples += 1
			var feet := MapData.foot(p)-ground
			if absf(feet)>0.004:
				continue
			var dip := MapData.drawn_depth(p)
			feet = MapData.sunk(p)
			if is_zero_approx(feet):
				feet = -dip
			var gap := level-feet
			if feet>=0 or gap<MIN_SINK:
				continue
			if not hits.has(p) or hits[p][4]<gap:
				hits[p] = [label,level,feet,dip,gap]

# Reproduce suspect spots with a real character and, where there is room,
# a stationary vehicle. Only run inside a fresh self-test session.
func probe(t,g,sites: Array) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	cam.fov = 39
	var player = g.player
	player.set_physics_process(false)
	MapData.built_refresh()
	while MapData.built_holding:
		MapData.built_step(INF)
	for row in sites:
		var p := Vector2(row[1],row[2])
		var dir := Vector2.from_angle(deg_to_rad(row[3]))
		player.p = p
		player.y = 0.0
		player.global_position = Vector3(p.x,MapData.foot(p),p.y)
		player.h = atan2(dir.x,dir.y)
		cam.position = MapData.at(p+dir*4.25,1.04)
		cam.look_at(MapData.at(p,0.87))
		for i in 2:
			MapData.sunk_eye = p
			MapData.sunk_eye_at = Engine.get_process_frames()
			player._sunk_p = Vector2.INF
			player.sync()
			await t._frames(5)
		var rendered: float = player.vis.global_position.y-MapData.height(p)
		print("PIES ",row[0]," ",p," sole ",rendered," dip ",MapData.drawn_depth(p))
		var level: float = SURFACE[row[0]]
		t._check(absf(rendered-level)<0.04, "support | %s sole %.3f, surface %.3f"%[row[0],rendered,level])
		await _photo(t,"pies_"+row[0])
		cam.position = MapData.at(p+dir*11.0,12.0)
		cam.look_at(MapData.at(p,0.0))
		await t._frames(4)
		await _photo(t,"zona_"+row[0])
		if row.size()<7:
			continue
		var q := Vector2(row[4],row[5])
		var heading := deg_to_rad(row[6])
		var side := Vector2(cos(heading),-sin(heading))
		var car = preload("res://scripts/car.gd").new()
		g.add_child(car)
		car.setup("panda",0xf4f4f0,q,heading)
		car.park()
		var view := side*6.2-side.orthogonal()*1.85
		match row[0]:
			"raf": view = Vector2(-3.1,4.7)
			"cip": view = Vector2(5.2,2.9)
			"tol": view = Vector2(5.8,1.2)
			# Keep the camera inside the alley. Its far wall blocks the
			# previous side view from the adjacent enclosed yard.
			"tv": view = Vector2(2.65,3.3)
		cam.position = MapData.at(q+view,1.15)
		player.visible = false
		cam.look_at(MapData.at(q,0.85))
		await t._frames(41)
		print("RUEDAS ",row[0]," ",car.p," dip ",car.dip)
		var shift: float = car.inner.position.y
		t._check(car.p.distance_to(q)<0.2 and absf(shift-level)<0.04, "support | %s parked car %.3f, surface %.3f"%[row[0],shift,level])
		var supported := 0
		var nearest := 1e6
		var furthest := -1e6
		for wheel: VehicleWheel3D in car.wheels:
			var bottom := INF
			for part in car.wheel_meshes(wheel):
				if part is MeshInstance3D and part.is_visible_in_tree():
					var box: AABB = part.global_transform * part.mesh.get_aabb()
					var centre := box.get_center()
					var contact := Vector2(centre.x,centre.z)
					bottom = minf(bottom,box.position.y-MapData.height(contact)-level)
			nearest = minf(nearest,bottom)
			furthest = maxf(furthest,bottom)
			# Allow the stock tyre compression and the shallow soil offset.
			if bottom > -0.07 and bottom < 0.04:
				supported += 1
		t._check(supported==4,"support | %s tyres %d/4 (%.3f to %.3f m)"%[row[0],supported,nearest,furthest])
		var picture := await _photo(t,"coche_"+row[0])
		# This side view has light concrete behind both tyres. Check the
		# rubber below the axle in the actual frame as well as the meshes.
		if row[0]=="tv":
			var dark := 0
			for wheel: VehicleWheel3D in car.wheels:
				if wheel.position.x<0:
					continue
				var sample := wheel.global_position+Vector3.UP*(shift-wheel.wheel_radius*0.71)
				var px := Vector2i(cam.unproject_position(sample)*Vector2(picture.get_size())/cam.get_viewport().get_visible_rect().size)
				if Rect2i(Vector2i.ZERO,picture.get_size()).has_point(px) and picture.get_pixelv(px).get_luminance()<0.36:
					dark += 1
			t._check(dark==2,"support | both near tyres visible in Travesía de las Viñas")
		car.queue_free()
		player.visible = true
	cam.queue_free()

func _photo(t,label: String) -> Image:
	await RenderingServer.frame_post_draw
	var picture: Image = t.get_viewport().get_texture().get_image()
	picture.save_jpg("res://shots/apoyo_"+label+".jpg",0.95)
	return picture
