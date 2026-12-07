extends Node3D
## The picture of San Isidro Labrador on the co-op's canopy and banner (labradores.gd), drawn in the game's own way: one
## of its figures (chara.gd, as the statues of the fountain and the friar) kneeling in prayer in a green field, a ray of
## light on him, a halo; behind him an angel ploughing with two white oxen, trees, a fence (the user, 7 Dec 2026, with the
## old holy picture and Street View: «Me faltan las imágenes de san isidro labrador. Podemos hacerla a nuestro estilo con
## nuestros personajes NPC, como los carteles de películas o las estatuas»).
## Not built in the game: the self-test's --san_isidro mode puts this scene in a SubViewport of its own and writes
## godot/assets/labradores/san_isidro.png (then Godot's --import).

const Chara = preload("res://scripts/chara.gd")
const OUT := "res://assets/labradores/san_isidro.png"
const SIZE := Vector2i(600, 750)

func _ready() -> void:
	_scene(self)

func _mat(c: Color, unshaded := false, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.roughness = 0.9
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _mesh(w: Node3D, mesh: Mesh, at: Vector3, m: Material, rot := Vector3.ZERO, sc := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	mi.rotation = rot
	mi.scale = sc
	w.add_child(mi)
	return mi

func _ball(w: Node3D, at: Vector3, r: Vector3, c: Color) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	s.radial_segments = 16
	s.rings = 8
	return _mesh(w, s, at, _mat(c), Vector3.ZERO, r)

func _boxm(w: Node3D, at: Vector3, size: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mesh(w, b, at, _mat(c), rot)

func _cyl(w: Node3D, at: Vector3, r: float, h: float, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var cy := CylinderMesh.new()
	cy.top_radius = r
	cy.bottom_radius = r
	cy.height = h
	cy.radial_segments = 10
	return _mesh(w, cy, at, _mat(c), rot)

## one of the game's figures, taken out of its body (as paseo.gd's statue): its look, where it stands, which way it faces
func _figure(w: Node3D, look: Dictionary, at: Vector3, turn: float, pose: Callable) -> Node3D:
	var who = Chara.new()
	who.setup(look)
	pose.call(who)
	var fig: Node3D = who.vis
	who.remove_child(fig)
	who.free()
	var holder := Node3D.new()
	holder.position = at
	holder.rotation.y = turn
	holder.add_child(fig)
	w.add_child(holder)
	return holder

func _scene(w: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a9c9da")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.97, 0.9)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true                                   # the old print's haze far off
	env.fog_light_color = Color("d9e3d2")
	env.fog_density = 0.012
	var we := WorldEnvironment.new()
	we.environment = env
	w.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, 160.0, 0.0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	w.add_child(sun)
	# the sky: a wall of graded blue far behind, paler at the horizon
	var sky := QuadMesh.new()
	sky.size = Vector2(140.0, 60.0)
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color("6fa3c8"))
	gr.set_color(1, Color("e7eadb"))
	gt.gradient = gr
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	var sm := _mat(Color.WHITE, true)
	sm.albedo_texture = gt
	sm.disable_fog = true
	_mesh(w, sky, Vector3(0.0, 22.0, -45.0), sm)
	# the field, the dirt track the oxen go along, stones, poppies
	var field := PlaneMesh.new()
	field.size = Vector2(160.0, 120.0)
	_mesh(w, field, Vector3(0.0, 0.0, -30.0), _mat(Color("8db255")))
	var track := PlaneMesh.new()
	track.size = Vector2(16.0, 1.6)
	_mesh(w, track, Vector3(6.5, 0.01, -9.0), _mat(Color("c9b98f")), Vector3(0.0, -0.12, 0.0))
	for q: Array in [[Vector3(-1.5, 0.05, 1.2), Vector3(0.6, 0.22, 0.45)], [Vector3(-1.9, 0.05, 0.2), Vector3(0.45, 0.2, 0.35)], [Vector3(1.7, 0.05, 1.3), Vector3(0.5, 0.18, 0.3)]]:
		_ball(w, q[0], q[1], Color("b9b4a8"))
	for k in range(9):
		var a := Vector3(1.0 + (k % 3) * 0.32, 0.12, 0.3 + int(k / 3.0) * 0.38)
		_cyl(w, a + Vector3(0, -0.06, 0), 0.012, 0.14, Color("4f7d3a"))
		_ball(w, a + Vector3(0, 0.03, 0), Vector3(0.09, 0.06, 0.09), Color("c8322b"))
	for k in range(14):                                       # tufts of grass and weeds in front
		var x := -2.2 + k * 0.33
		_ball(w, Vector3(x, 0.06, 1.0 + sin(k * 1.7) * 0.5), Vector3(0.26, 0.16, 0.2), Color("6f9a45").lerp(Color("9cc063"), (k % 4) / 3.0))
	# trees: on the left near, on the right far, round crowns on trunks
	for t: Array in [[Vector3(-4.6, 0, -5.0), 1.5], [Vector3(-6.4, 0, -9.0), 1.9], [Vector3(-3.2, 0, -12.0), 1.4], [Vector3(5.5, 0, -16.0), 1.8], [Vector3(8.5, 0, -18.0), 2.2], [Vector3(3.0, 0, -22.0), 1.6], [Vector3(-9.0, 0, -20.0), 2.0]]:
		var p: Vector3 = t[0]
		var r: float = t[1]
		_cyl(w, p + Vector3(0, r * 0.8, 0), r * 0.09, r * 1.6, Color("6b5138"))
		_ball(w, p + Vector3(0, r * 1.9, 0), Vector3(r * 1.5, r * 1.6, r * 1.5), Color("5d8a3e"))
		_ball(w, p + Vector3(r * 0.4, r * 2.3, 0.2), Vector3(r * 0.9, r, r * 0.9), Color("7aa851"))
	# the wooden fence on the left, going off
	for k in range(6):
		var fp := Vector3(-2.6 - k * 0.15, 0.0, -0.8 - k * 1.3)
		_boxm(w, fp + Vector3(0, 0.45, 0), Vector3(0.09, 0.9, 0.09), Color("8a6a48"), Vector3(0, 0, 0.08 * (k % 2)))
	for y: float in [0.35, 0.72]:
		_boxm(w, Vector3(-2.97, y, -4.05), Vector3(0.06, 0.07, 6.6), Color("9b7a55"), Vector3(0, 0.11, 0))
	# the angel ploughing behind two white oxen, far off on the right
	var ox := Vector3(2.0, 0.0, -7.5)
	for k in range(2):
		var o := ox + Vector3(1.0 + k * 0.0, 0.0, 0.62 * k - 0.3)
		_boxm(w, o + Vector3(0, 0.75, 0), Vector3(1.5, 0.62, 0.55), Color("efebe2"))
		_boxm(w, o + Vector3(0.88, 0.85, 0), Vector3(0.38, 0.36, 0.34), Color("e8e3d8"))
		for hx: float in [-0.13, 0.13]:
			_boxm(w, o + Vector3(0.95, 1.07, hx), Vector3(0.05, 0.16, 0.05), Color("d8cfb0"), Vector3(hx * 2.0, 0, 0))
		for lx: float in [-0.55, 0.55]:
			for lz: float in [-0.18, 0.18]:
				_boxm(w, o + Vector3(lx, 0.22, lz), Vector3(0.13, 0.44, 0.13), Color("ddd7cb"))
	_boxm(w, ox + Vector3(1.75, 1.0, 0.0), Vector3(0.12, 0.1, 1.1), Color("6b5138"))        # the yoke
	_boxm(w, ox + Vector3(-0.3, 0.45, 0.0), Vector3(1.6, 0.06, 0.06), Color("6b5138"), Vector3(0, 0, 0.45))   # the plough's beam
	_boxm(w, ox + Vector3(-1.1, 0.12, 0.0), Vector3(0.35, 0.1, 0.12), Color("4a4a4a"))
	var angel := _figure(w, {"shirt": 0xe9a6b0, "skin": 0xf1c7a6, "hair": 0xe8c46a, "hair_style": 2, "face": 0, "brows": 0,
			"top": 1, "shoes": 0xe9a6b0, "shoe_type": 2, "eye_color": 0x4a6a8a, "lashes": 1}, ox + Vector3(-1.55, 0.0, 0.0), PI / 2.0,
			func(c): c._hl.position = Vector3(-0.2, 0.66, 0.32); c._hr.position = Vector3(0.2, 0.66, 0.32))
	angel.scale = Vector3.ONE * 0.75
	for side: float in [-1.0, 1.0]:                          # its white wings
		_ball(angel, Vector3(side * 0.28, 1.05, -0.28), Vector3(0.22, 0.85, 0.45), Color("fbfaf6")).rotation = Vector3(0.35, 0, side * 0.45)
	# the ray of light coming down on him from the top of the picture
	var ray := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3(-0.9, 9.0, -2.0), Vector3(0.9, 9.0, -2.0), Vector3(0.55, 1.2, -0.6), Vector3(-0.9, 9.0, -2.0), Vector3(0.55, 1.2, -0.6), Vector3(-0.55, 1.2, -0.6)]:
		st.add_vertex(v)
	ray = st.commit()
	var rm := _mat(Color("fff6d6"), true, 0.42)
	rm.cull_mode = BaseMaterial3D.CULL_DISABLED
	rm.disable_fog = true
	_mesh(w, ray, Vector3(0.0, 0.0, 0.0), rm, Vector3(0, 0, -0.06))
	# San Isidro: a farmer of the game's own, kneeling on one knee, his hands joined, his eyes on the sky; a brown smock,
	# a teal cape round his shoulders, grey hose, brown boots, a leather bag at his hip; dark hair and beard, a halo
	var saint := _figure(w, {"shirt": 0xb27a32, "skin": 0xe8b48e, "hair": 0x4a2f1d, "hair_style": 0, "face": 2, "brows": 1,
			"top": 0, "shoes": 0x7a5434, "socks": 0x6d706b, "shoe_type": 1, "eye_color": 0x4a3020},
			Vector3(0.0, 0.0, 0.0), 0.32, _kneel)
	_ball(saint, Vector3(-0.34, 0.42, 0.12), Vector3(0.2, 0.24, 0.1), Color("8a6a4a"))       # the bag
	_boxm(saint, Vector3(-0.1, 0.62, 0.2), Vector3(0.05, 0.62, 0.02), Color("6b4a30"), Vector3(0, 0, 0.75))   # its strap
	var cape := CylinderMesh.new()                          # his teal cape over the shoulders, open in front of the hands
	cape.top_radius = 0.17
	cape.bottom_radius = 0.4
	cape.height = 0.36
	cape.radial_segments = 18
	_mesh(saint, cape, Vector3(0.0, 0.79, 0.0), _mat(Color("1f6f7c")), Vector3(0.12, 0, 0))
	var halo := TorusMesh.new()
	halo.inner_radius = 0.33
	halo.outer_radius = 0.38
	halo.rings = 32
	halo.ring_segments = 8
	var hm := _mat(Color("e0b84a"), true)
	_mesh(saint, halo, Vector3(0.0, 1.38, -0.36), hm, Vector3(PI / 2.0 - 0.5, 0, 0))
	var disc := CylinderMesh.new()
	disc.top_radius = 0.34
	disc.bottom_radius = 0.34
	disc.height = 0.005
	disc.radial_segments = 32
	_mesh(saint, disc, Vector3(0.0, 1.38, -0.37), _mat(Color("f3dc8a"), true, 0.55), Vector3(PI / 2.0 - 0.5, 0, 0))
	# the camera, low and close, like the old print's
	var cam := Camera3D.new()
	cam.fov = 40.0
	w.add_child(cam)
	cam.look_at_from_position(Vector3(0.6, 1.05, 4.6), Vector3(0.6, 0.95, -1.0))
	cam.current = true

## down on his right knee, the left foot forward, the hands joined before his chest, the head up to the sky
func _kneel(c) -> void:
	c.vis.position.y -= 0.3
	c._fr.position += Vector3(0.0, 0.3, -0.35)
	c._fr.rotation.x = -1.2
	c._fl.position += Vector3(0.0, 0.3, 0.28)
	c._hl.position = Vector3(-0.045, 0.8, 0.44)
	c._hr.position = Vector3(0.045, 0.82, 0.44)
	# (the head and its face are the body's own pieces from the neck up, as in chara.sit(): gathered and turned up together)
	var head := Node3D.new()
	for n in c.inner.get_children():
		if n == c._fl or n == c._fr or n == c._hl or n == c._hr or n == c.neck or not (n is Node3D):
			continue
		if (n as Node3D).position.y >= 1.04 or n == c._eyes_open or n == c._eyes_closed:
			c.inner.remove_child(n)
			head.add_child(n)
	c.inner.add_child(head)
	var pivot := Vector3(0, 1.12, 0)
	var up := Basis(Vector3(1, 0, 0), -0.6)
	head.transform = Transform3D(up, pivot - up * pivot)
	c.neck.transform = head.transform
