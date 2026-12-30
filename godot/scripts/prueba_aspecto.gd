extends RefCounted
## The look of 0.6.3 (aspecto.gd): python tools/run_tests.py prueba-aspecto   (and with sin-aspecto: that it goes back)
const A := preload("res://scripts/aspecto.gd")
const Parts := preload("res://scripts/parts.gd")
const INFILLS := [Vector2(105, 289), Vector2(108, 316), Vector2(-160, -188), Vector2(-159, -181)]
const CHEQUERED := INFILLS + [
	Vector2(212, -1324), Vector2(-2.2, -289), Vector2(-165, -143), Vector2(-149, -169), Vector2(-167, -178), Vector2(113.7, 328),
	Vector2(-227.4, 115.1), Vector2(95.5, -138.0), Vector2(88.8, -187.9), Vector2(-107.8, -394.0), Vector2(112.3, 356.3), Vector2(108.5, -113.5), Vector2(425.5, 150.5), Vector2(206.5, -1322.5), Vector2(-93.8, -725.0)]
const SLABS := [Vector2(-125.6, -425.8), Vector2(112.8, 213.3), Vector2(-95.5, -733.5), Vector2(-66.6, -59.9)]

func run(t, g) -> void:
	var off: bool = OS.get_cmdline_user_args().has("--sin-aspecto")
	t._check(A.on("suelo") != off and A.on("arboles") != off and A.on("luz") != off, "the new look is %s" % ("off when asked" if off else "on by itself"))
	var paved := 0
	var plain := 0
	for mi in g.world.find_children("*", "MeshInstance3D", true, false):
		var m = mi.material_override
		if m is ShaderMaterial and m == A._paving:
			paved += 1
		elif m is StandardMaterial3D and m == g.world._tmat(0xdcd5c8, "pavement", 2.0):
			plain += 1
	print("ASPECTO %d pavement meshes read the map, %d plain" % [paved, plain])
	# the houses' fronts and roofs (0.6.4): their one shader carries the wear, and knows the ground under them
	var worn := 0
	var fresh := 0
	var seen := {}
	for mi in g.world.find_children("lote_*", "MeshInstance3D", true, false):
		var hm = mi.material_override
		if hm == null or seen.has(hm):
			continue
		seen[hm] = true
		if hm is ShaderMaterial and hm.shader == g.world.lotes._tint_shader:
			if hm.get_shader_parameter("wear_pic") != null:
				worn += 1
			else:
				fresh += 1
	t._check((worn == 0 and fresh > 0) if off else (worn > 0 and fresh == 0), "the houses' walls are %s (%d worn materials, %d not)" % ["as they were" if off else "worn", worn, fresh])
	if off:
		t._check(paved == 0 and A.stamp() == "", "nothing reads the pavement map")
		return
	t._check(paved > 0, "the town's pavements read the map (%d meshes)" % paved)
	var where = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_tipo.json"))
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://assets/aspecto/aceras_mapa.png"))
	t._check(im != null and im.get_size() == Vector2i(where["n"][0], where["n"][1]), "the map is as large as its data says")
	var tex: Texture2D = A._pic("aceras_mapa")
	t._check(tex.get_size() == Vector2(im.get_size()), "and it is imported at that size")
	var imp := FileAccess.get_file_as_string("res://assets/aspecto/aceras_mapa.png.import")
	t._check(imp.contains("compress/mode=0") and imp.contains("mipmaps/generate=false"), "lossless and with no mipmaps, or the bytes would not be what was written")
	for p: Vector2 in INFILLS:
		t._check(MapData._slab_clear(p) == 0.0 and is_zero_approx(MapData.sunk(p)), "the pavement supports feet and wheels at %s" % p)
	var ground: Image = A._ground.get_image()
	var far := 0.0
	for p: Vector2 in CHEQUERED + SLABS:
		var c := (p - Vector2(MapData.rx0, MapData.rz0)) / MapData.rg
		var f := c - c.floor()
		var i := Vector2i(c.floor())
		var h := lerpf(lerpf(ground.get_pixel(i.x, i.y).r, ground.get_pixel(i.x + 1, i.y).r, f.x), lerpf(ground.get_pixel(i.x, i.y + 1).r, ground.get_pixel(i.x + 1, i.y + 1).r, f.x), f.y)
		far = maxf(far, absf(h - MapData.height(p)))
	t._check(far < 0.15, "the damp starts at the street's own height (%.2f m off at worst)" % far)
	# The headless renderer may not keep GPU images.
	var imported := tex.get_image() if DisplayServer.get_name() != "headless" else im
	var bad := []
	for p: Vector2 in CHEQUERED + SLABS:
		var origin := Vector2(where["o"][0], where["o"][1])
		var c := Vector2i((p - origin).floor())
		var code := im.get_pixelv(c).r8
		var angle := float(code & 127) * PI / 256.0
		var mid := (p.rotated(-angle).floor() + Vector2(0.5, 0.5)).rotated(angle)
		var cell := Vector2i((mid - origin).floor())
		if imported == null or imported.get_pixelv(c).r8 != code or (imported.get_pixelv(cell).r8 >= 128) != (p in CHEQUERED):
			bad.append(p)
	t._check(bad.is_empty(), "chequers and slabs where the real streets have them %s" % [bad])
	for kind: String in ["frondosa", "pino", "tronco"]:
		var box: AABB = Parts.mesh(kind).get_aabb()
		t._check(box.size.y > 0.5 and box.size.length() < 12.0, "the %s of the trees is there and of a tree's size" % kind)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	A.leafy(st, Transform3D.IDENTITY, Vector3(0, 5, 0), 2.0, 0.8)
	var ball := st.commit()
	var out := 0
	var arr := ball.surface_get_arrays(0)
	for i in range(0, 3 * 320, 3):
		if ((arr[Mesh.ARRAY_VERTEX][i] as Vector3) - Vector3(0, 5, 0)).dot(arr[Mesh.ARRAY_NORMAL][i]) < 0.0:
			out += 1
	t._check(ball.get_aabb().size.length() < 9.0 and out == 0, "a hand-built tree's crown is lit from outside (%d the wrong way)" % out)
