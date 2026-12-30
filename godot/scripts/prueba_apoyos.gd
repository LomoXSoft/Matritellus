extends RefCounted
## Opt-in inspection only. Sample the visible floor on the same half-metre
## grid as drawn_depth, including ground outside the pavement tests.
const STEP := MapData.DRAWN_CELL
const MIN_SINK := 0.075

# A kerb and the adjacent road often use different vertical offsets.
# The optional last column is the car's visible surface in that case.
const Pedro := preload("res://scripts/don_pedro.gd")
const NORTH := [
	["baha",-57.66,-976.251,-16,-57.901,-986.614,17,0.0],
	# The new 12 cm walk has a physical kerb. Keep both tyre tracks
	# on the asphalt, rather than straddling two different heights.
	["tembl",-143.406,-790.181,17,-142.45,-782.58,-17,0.0],
	["turfin",-650.853,-955.351,166,-653.424,-968.107,166],
	["con144",67.514,-977.781,-159,64.803,-971.859,159],
	["con164",253.824,-1514.627,-171,251.318,-1499.838,171],
	["pdr",-743.65,-23.688,118,-738.472,-14.297,62,0.007],
	["pdrbay",-755.64,-20.37,-62,-753.16,-19.176,62],
	["salida",-735.465,-0.613,-126,-737.6,6.096,-11]
]
# Recent infills, hardstands, shortcut entrances and stone streets.
const URBAN := [
	["valdehierro",-455.46,369.87,29,-455.46,369.87,-30],
	["esquina",104.0,20.0,135,104.0,20.0,20],
	["patio",708.25,461.25,60,708.25,461.25,110],
	["rollo",-556.25,111.25,10,-556.25,111.25,63],
	["arranque",-100.75,-148.25,-115],
	["realpeat",-71.9,-46.5,-90],
	["realquiosco",-87.22,71.8,-90],
	["salv",-60,3.54,14],
	["cerv",-8.6,57.5,58,-8.6,57.5,32],
	["monjas",-506,-9,110,-506,-9,-20],
]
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
	"valdehierro":0.08,
	"esquina":0.028,"patio":0.036,"rollo":0.061,"arranque":0.03,
	"realpeat":-0.005,"realquiosco":-0.005,"salv":-0.005,"cerv":0.01,"monjas":0.01,
	"baha":-0.06,"tembl":preload("res://scripts/prolongacion.gd").ALZA,"turfin":-0.024,"con144":0.052,"con164":0.058,
	"pdr":0.052,"pdrbay":Pedro.BAY_Y,"salida":Pedro.LANE_Y,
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
	_tracks(t)
	for site in SITES + URBAN:
		t._check(not hits.has(Vector2(site[1],site[2])), "support survey | %s" % site[0])
	print("APOYOS meshes %d, triangles %d, samples %d, candidates %d"%[count,faces,samples,hits.size()])

# Trace both tyre tracks along every asphalt axis. A single tyre
# brushing a dirt shoulder is fine, both dropping together is not.
func _tracks(t) -> void:
	var samples_road := 0
	var dropped := 0
	for road in MapData.roads:
		if int(road.k)!=0:
			continue
		for i in range(1,road.p.size()):
			var a: Vector2 = MapData.nodes[road.p[i-1]]
			var b: Vector2 = MapData.nodes[road.p[i]]
			var side := a.direction_to(b).orthogonal() * 0.84
			var n := maxi(1,ceili(a.distance_to(b)))
			for j in n:
				var p := a.lerp(b,(j+0.5)/n)
				var left := MapData.tyre_depth(p-side)
				var right := MapData.tyre_depth(p+side)
				samples_road += 2
				if minf(left,right)>=MIN_SINK:
					if dropped<8:
						print("APOYOS road ",road.n," ",p)
					dropped += 1
	t._check(dropped==0,"support survey | %d road contacts, %d axle drops"%[samples_road,dropped])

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
			feet = MapData.walk_surface(p,ground)
			if not is_finite(feet):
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
		cam.position = MapData.at(p+dir*2.35,1.84) if row[0]=="arranque" else MapData.at(p+dir*4.25,1.04)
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
		if row.size()>7:
			level = row[7]
		var q := Vector2(row[4],row[5])
		var heading := deg_to_rad(row[6])
		var side := Vector2(cos(heading),-sin(heading))
		# Don Pedro loads parked cars on approach. Inspect the vehicle
		# already occupying the bay instead of spawning one through it.
		var car = null
		if row[0]=="pdrbay":
			for parked in g.cars:
				if is_instance_valid(parked) and not parked.running and parked.p.distance_to(q)<0.6:
					car = parked
					break
		var temporary: bool = car == null
		if temporary:
			car = preload("res://scripts/car.gd").new()
			g.add_child(car)
			car.setup("panda",0xf4f4f0,q,heading)
			car.park()
		var view := side*6.2-side.orthogonal()*1.85
		match row[0]:
			"esquina": view = Vector2(-4.2,3.8)
			"patio": view = Vector2(3.0,4.0)
			"rollo": view = Vector2(-4.7,-2.6)
			"cerv","monjas": view = side*1.65-side.orthogonal()*5.4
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
					# A tilted wheel's bounding box reaches below the rubber.
					# Compare the actual rim and tyre vertices to the terrain.
					for v: Vector3 in part.global_transform * part.mesh.get_faces():
						bottom = minf(bottom,v.y-MapData.height(Vector2(v.x,v.z))-level)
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
		if temporary:
			car.queue_free()
		player.visible = true
	cam.queue_free()

func _photo(t,label: String) -> Image:
	await RenderingServer.frame_post_draw
	var picture: Image = t.get_viewport().get_texture().get_image()
	picture.save_jpg("res://shots/apoyo_"+label+".jpg",0.95)
	return picture

# Three tracks per pavement. Include the transitions near kerbs and tree pits
# (up to 14 mm above the tiles), independently of the windowed photo run.
static func check_pavements(t) -> void:
	# The former six-centimetre dip must not reappear beneath the new
	# gravel shoulders and paving, including when lots load from cache.
	const Vista = preload("res://scripts/vista_alegre.gd")
	for side in [-1,1]:
		var dips := 0
		for i in range(8,35):
			for p in [Vista.street(i,side*4.4),Vista.road(i,side*6.4)]:
				if MapData.sunk(p)<-0.001:
					dips += 1
		t._check(dips==0,"support | Vista Alegre side %d, %d sunken spots"%[side,dips])
	for row in [
		["con144",Vector2(74.3,-1013.2),Vector2(42,-929),4,86,[5.2,6.2,6.7]],
		["con164",Vector2(250.9,-1536.4),Vector2(238.4,-1461.1),3,74,[5.3,6.8,8.1]],
		["pdr",Pedro.O,Pedro.FORK,9,65,[4.0,3.69,4.55]]]:
		var origin: Vector2 = row[1]
		var along := origin.direction_to(row[2])
		var worst := 0.0
		for i in range(row[3],row[4]):
			for d in row[5]:
				var p := origin + along*i + along.orthogonal()*float(d)
				worst = maxf(worst,absf(MapData._up(p)-SURFACE[row[0]]))
		t._check(worst<0.02,"support | %s pavement, worst difference %.3f m"%[row[0],worst])

func don_pedro(t,g) -> void:
	var dp = g.world.find_child("DonPedro",true,false)
	t._check(dp!=null,"Don Pedro | street in scene")
	if dp==null:
		return
	dp.set_process(false)
	var survey := preload("res://scripts/prueba_manzanas.gd").new()
	var space = g.world.get_world_3d().direct_space_state
	var cast := survey._player_shape()
	cast.collision_mask = 1|16
	var routes := {
		"Yébenes":[dp.street(64,0),dp.street(-26,0)],
		"Los Ángeles":[dp.angeles(32,0),dp.angeles(7,0),dp.O],
		"sur":[dp.south(36,0),dp.FORK],
		"acera":[dp.street(8,-4.21),dp.street(55,-4.21)],
	}
	for key in routes:
		var line: Array = survey._line(routes[key])
		t._check(survey._walk(space,cast,line)<0 and survey._walk_body(g.player,line),"Don Pedro | free "+key)
	if not t.shots:
		return
	await probe(t,g,NORTH)
	g.player.visible = false
	g.set_time(11.0)
	for i in dp.BAYS.size():
		dp.park_next(g)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	cam.position = MapData.at(dp.street(15,0),1.2)
	cam.look_at(MapData.at(dp.street(18,4),0.7))
	await t._frames(65)
	for bay in dp.BAYS:
		var p: Vector2 = dp.street(bay[0],bay[1])
		var ok := 0
		for car in g.cars:
			if not is_instance_valid(car) or car.p.distance_to(p)>0.6 or car.running:
				continue
			for wheel in car.wheels:
				var centre: Vector3 = wheel.global_position
				var patch := Vector2(centre.x,centre.z)
				var gap: float = centre.y-wheel.wheel_radius-car.dip-MapData.height(patch)-Pedro.BAY_Y
				print("DON PEDRO wheel ",patch," gap ",gap)
				if absf(gap)<0.035 and is_zero_approx(MapData.drawn_depth(patch)):
					ok += 1
		t._check(ok==4,"Don Pedro | "+str(bay[2])+" four wheels on the parking strip")
	var number := 0
	for v in [
		[-747,-20.68,2.2,-767,-31.6,2,63],[-764,-33.16,2.45,-735,-13.7,2.2,64],
		[-729,-11,2.52,-737,-4,1.87,69],[-760,-45.7,2.35,-766,-29,2.1,62],
		[-719.9,-6.2,2.2,-744,-19,2.1,68],[-735,-1,2.6,-730,-18,1.9,70],
		[-744,7,38,-749,-22,0,66],[-767,-30,2.15,-793,-45,1.9,63],
		[-742,-19,2.4,-749,-15,2,66],[-771,-34,2.3,-756,-47,2.3,68],
		[-769,-16,19,-755,-29,0,66],[-751,-42,62,-737,-15,0,68],
		[-735,-17,2.14,-718,-4,2,62],[-755,-47,2.4,-765,-32,2.2,68],
		[-764,-33.16,2.2,-752,-50,2.3,64],[-732,-26,20,-734,-8,0,54],
		[-746,-21,1.12,-751,-18,0.82,57]]:
		cam.position = MapData.at(Vector2(v[0],v[1]),v[2])
		cam.look_at(MapData.at(Vector2(v[3],v[4]),v[5]))
		cam.fov = v[6]
		await t._frames(12)
		await t._shot("vista_vpda%02d"%number)
		number += 1
	cam.queue_free()
