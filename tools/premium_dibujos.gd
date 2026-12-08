extends SceneTree
## The two pictures of the Premium window (anuncios.gd, the user, 8 Dec 2026: "imagenes coloridas, que indiquen para lo
## que sirve cada una"; of the proposal, "me gustan todas tus propuestas"): built of the same simple pieces as the
## town -- boxes, cylinders, a star of CSG -- lit, and saved with a clear background into godot/assets/premium/.
##
##   anuncio.png   an old television on its legs, the colour bars on the screen, its two-whisker aerial, and a pile of
##                 euros beside it, one standing up showing its €
##   honor.png     the «Vecino de honor» medal on its añil ribbon, before a little whitewashed house with a green door
##
## Run (it needs a window: it waits for drawn frames):
##   Godot_v4.7.2-stable_win64_console.exe --path godot --script X:/MatritellusGPT/tools/premium_dibujos.gd

const OUT := "res://assets/premium/"
const SIZE := Vector2i(1024, 640)
const SAVE := Vector2i(512, 320)

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	await _shot("anuncio.png", _tv)
	await _shot("honor.png", _medal)
	print("PREMIUM DIBUJOS OK")
	quit()

func _shot(file: String, build: Callable) -> void:
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_8X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1.0, 0.97, 0.92)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	vp.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15, 140, 0)
	fill.light_energy = 0.35
	vp.add_child(fill)
	var cam := Camera3D.new()
	vp.add_child(cam)
	build.call(vp, cam)
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var used := img.get_used_rect().grow(24).intersection(Rect2i(Vector2i.ZERO, img.get_size()))      # (tight round what is drawn)
	img = img.get_region(used)
	var k := minf(float(SAVE.x) / used.size.x, float(SAVE.y) / used.size.y)
	img.resize(int(used.size.x * k), int(used.size.y * k), Image.INTERPOLATE_LANCZOS)
	img.save_png(ProjectSettings.globalize_path(OUT + file))
	print("saved ", OUT + file)
	vp.queue_free()
	await process_frame

## (look_at wants the camera in the tree; it is not yet, in _initialize)
static func _aim(cam: Camera3D, from: Vector3, to: Vector3) -> void:
	cam.transform = Transform3D(Basis.looking_at(to - from, Vector3.UP), from)

static func _mat(c: Color, metal := 0.0, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	return m

static func _box(p: Node, size: Vector3, at: Vector3, m: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = m
	mi.position = at
	mi.rotation_degrees = rot
	p.add_child(mi)
	return mi

static func _cyl(p: Node, r: float, h: float, at: Vector3, m: Material, rot := Vector3.ZERO, sides := 40) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = sides
	mi.mesh = c
	mi.material_override = m
	mi.position = at
	mi.rotation_degrees = rot
	p.add_child(mi)
	return mi

static func _ball(p: Node, r: float, at: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	mi.mesh = s
	mi.material_override = m
	mi.position = at
	p.add_child(mi)

## the old set: a wooden cabinet, the screen with its colour bars, two knobs and a grille on the right, four splayed
## legs, the aerial; and the euros
func _tv(vp: Node, cam: Camera3D) -> void:
	var wood := _mat(Color("8a5a34"), 0.0, 0.55)
	var dark := _mat(Color("2a221c"), 0.0, 0.6)
	var chrome := _mat(Color("c9c9c9"), 0.8, 0.3)
	var gold := _mat(Color("f2c230"), 0.35, 0.3)
	var t := Node3D.new()
	vp.add_child(t)
	t.rotation_degrees.y = 14.0
	_box(t, Vector3(2.0, 1.4, 1.2), Vector3(0, 1.25, 0), wood)
	_box(t, Vector3(1.38, 1.08, 0.04), Vector3(-0.22, 1.25, 0.61), dark)
	var bars := Image.create(7, 1, false, Image.FORMAT_RGB8)
	var cols := ["c0c0c0", "c8c400", "00c0c4", "00c000", "c400c4", "c40000", "0000c4"]
	for i in range(7):
		bars.set_pixel(i, 0, Color(cols[i]))
	var scr := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.22, 0.92)
	scr.mesh = q
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(bars)
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	scr.material_override = sm
	scr.position = Vector3(-0.22, 1.25, 0.64)
	t.add_child(scr)
	for k in range(2):                                   # the knobs
		_cyl(t, 0.1, 0.08, Vector3(0.72, 1.58 - k * 0.3, 0.63), chrome, Vector3(90, 0, 0))
	for k in range(5):                                   # the grille
		_box(t, Vector3(0.36, 0.03, 0.02), Vector3(0.72, 1.0 - k * 0.075, 0.61), dark)
	for sx in [-0.85, 0.85]:                             # the legs
		for sz in [-0.45, 0.45]:
			_cyl(t, 0.04, 0.6, Vector3(sx, 0.27, sz), dark, Vector3(sz * -18.0, 0, sx * 10.0), 10)
	for s in [-1.0, 1.0]:                                # the aerial
		var a := Node3D.new()
		a.position = Vector3(0.1, 1.95, -0.1)
		a.rotation_degrees.z = s * -28.0
		t.add_child(a)
		_cyl(a, 0.018, 1.1, Vector3(0, 0.55, 0), chrome, Vector3.ZERO, 8)
		_ball(a, 0.05, Vector3(0, 1.1, 0), chrome)
	_ball(t, 0.12, Vector3(0.1, 1.97, -0.1), dark)
	var pile := Node3D.new()                             # the euros
	pile.position = Vector3(1.75, 0, 0.75)
	vp.add_child(pile)
	for k in range(6):
		_cyl(pile, 0.32, 0.075, Vector3(sin(k * 1.7) * 0.03, 0.04 + k * 0.08, cos(k * 1.3) * 0.03), gold)
	_cyl(pile, 0.32, 0.075, Vector3(0.62, 0.04, 0.25), gold)
	_cyl(pile, 0.32, 0.075, Vector3(0.45, 0.12, 0.55), gold, Vector3(14, 0, -8))
	var up := Node3D.new()                               # one standing, showing its €
	up.position = Vector3(-0.5, 0.33, 0.5)
	up.rotation_degrees = Vector3(0, -8, 0)
	pile.add_child(up)
	_cyl(up, 0.32, 0.075, Vector3.ZERO, gold, Vector3(90, 0, 0))
	var eu := Label3D.new()
	eu.text = "€"
	eu.font_size = 120
	eu.pixel_size = 0.004
	eu.modulate = Color("8a6510")
	eu.outline_size = 0
	eu.position = Vector3(0, 0, 0.04)
	up.add_child(eu)
	_aim(cam, Vector3(0.9, 2.35, 6.3), Vector3(0.62, 1.3, 0.3))
	cam.fov = 40.0

## the medal: a gold disc, a paler one on it and a star on that, hanging from a clasp on two straps of añil edged in
## gold; behind it, the little whitewashed house with its green door and its roof of tiles
func _medal(vp: Node, cam: Camera3D) -> void:
	var gold := _mat(Color("f2c230"), 0.35, 0.3)
	var pale := _mat(Color("f7dc7a"), 0.3, 0.35)
	var anil := _mat(Color("3f5fae"), 0.0, 0.6)
	var white := _mat(Color("f4f1ea"), 0.0, 0.8)
	var tiles := _mat(Color("b9552f"), 0.0, 0.7)
	var green := _mat(Color("2f5a3a"), 0.0, 0.6)
	var house := Node3D.new()
	house.position = Vector3(-1.5, 0, -1.4)
	house.rotation_degrees.y = 24.0
	vp.add_child(house)
	_box(house, Vector3(2.2, 1.5, 1.4), Vector3(0, 0.75, 0), white)
	_box(house, Vector3(2.24, 0.3, 1.44), Vector3(0, 0.15, 0), anil)               # the indigo skirting
	_box(house, Vector3(0.45, 0.85, 0.04), Vector3(-0.4, 0.43, 0.71), green)       # the door
	_box(house, Vector3(0.45, 0.45, 0.04), Vector3(0.5, 0.95, 0.71), green)        # the window
	for s in [-1.0, 1.0]:                                # the roof, two slopes of tiles
		_box(house, Vector3(2.4, 0.08, 0.9), Vector3(0, 1.75, s * 0.36), tiles, Vector3(s * 32.0, 0, 0))
	var m := Node3D.new()
	m.position = Vector3(0.55, 1.15, 0.6)
	m.rotation_degrees = Vector3(0, -12, 0)
	vp.add_child(m)
	for s in [-1.0, 1.0]:                                # the straps
		var st := Node3D.new()
		st.position = Vector3(s * 0.22, 1.05, 0)
		st.rotation_degrees.z = s * 16.0
		m.add_child(st)
		_box(st, Vector3(0.42, 1.25, 0.03), Vector3.ZERO, anil)
		for e in [-1.0, 1.0]:
			_box(st, Vector3(0.05, 1.25, 0.035), Vector3(e * 0.17, 0, 0.005), gold)
	_box(m, Vector3(0.95, 0.16, 0.08), Vector3(0, 0.42, 0.03), gold)                 # the clasp
	_cyl(m, 0.62, 0.09, Vector3(0, -0.25, 0.04), gold, Vector3(90, 0, 0), 48)
	_cyl(m, 0.5, 0.1, Vector3(0, -0.25, 0.06), pale, Vector3(90, 0, 0), 48)
	var star := CSGPolygon3D.new()
	var pts := PackedVector2Array()
	for k in range(10):
		var r := 0.38 if k % 2 == 0 else 0.16
		var a := PI / 2.0 + k * PI / 5.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	star.polygon = pts
	star.depth = 0.06
	star.material = gold
	star.position = Vector3(0, -0.25, 0.17)
	m.add_child(star)
	_aim(cam, Vector3(0.0, 1.75, 5.4), Vector3(-0.3, 1.5, 0.0))
	cam.fov = 42.0
