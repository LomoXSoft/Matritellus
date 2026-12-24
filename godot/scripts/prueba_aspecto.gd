extends RefCounted
## The look of 0.6.3 (aspecto.gd): python tools/run_tests.py prueba-aspecto   (and with sin-aspecto: that it goes back)
const A := preload("res://scripts/aspecto.gd")
const Parts := preload("res://scripts/parts.gd")
const CHEQUERED := [Vector2(-227.4, 115.1), Vector2(95.5, -138.0), Vector2(88.8, -187.9), Vector2(-107.8, -394.0), Vector2(112.3, 356.3)]
const SLABS := [Vector2(-125.6, -425.8), Vector2(112.8, 213.3)]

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
	var bad := []
	for p: Vector2 in CHEQUERED + SLABS:
		var c := Vector2i((p - Vector2(where["o"][0], where["o"][1])).floor())
		if (im.get_pixelv(c).r8 >= 128) != (p in CHEQUERED):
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
