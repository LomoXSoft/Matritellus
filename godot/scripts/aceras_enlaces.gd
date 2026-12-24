extends RefCounted
## Small enclosed gaps surveyed against the actual house slabs (tools/aceras_enlaces.py).
## Place after lotes, before the dry plants. No per-frame work.
const Parts = preload("res://scripts/parts.gd")
const DATA := "res://data/aceras_enlaces.json"

static func build(w) -> void:
	if MapData.town != "":
		return
	var started := Time.get_ticks_usec()
	var patches: Array = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	var v := PackedVector3Array()
	var idx := PackedInt32Array()
	for row: Array in patches:
		for i in range(0, row.size(), 2):
			idx.append(v.size())
			v.append(Vector3(row[i], 0, row[i + 1]))
	var laid: Array = w._drape(v, idx, 0.006)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = laid[0]
	arrays[Mesh.ARRAY_NORMAL] = laid[1]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var floor_node := MeshInstance3D.new()
	floor_node.name = "EnlacesAceras"
	floor_node.mesh = mesh
	var stone: StandardMaterial3D = w._tmat(0xdcd5c8, "pavement", 2.0)
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	floor_node.material_override = w.AspectoS.paving(stone)
	floor_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(floor_node)
	MapData.slabs_add(mesh, Transform3D.IDENTITY)
	_trim(w, laid[0])
	if Settings.testing or OS.get_cmdline_user_args().has("--timing"):
		print("ACERAS ENLACES ", patches.size(), " patches, ", laid[0].size() / 3, " triangles, ", Time.get_ticks_usec() - started, " us")

static func _strip(v: PackedVector3Array, colors: PackedColorArray, mid: Vector2, axis: Vector2, width: float, depth: float, lift: float, ink: int) -> void:
	var a := axis * (width * 0.5)
	var b := axis.orthogonal() * (depth * 0.5)
	for p: Vector2 in [mid-a+b, mid+a+b, mid+a-b, mid-a+b, mid+a-b, mid-a-b]:
		v.append(Vector3(p.x, MapData.height(p) + lift, p.y))
		colors.append(Parts.col(ink))

# Close the 6 cm step to the older pavement. Use the actual cut edges,
# so the return follows the slope. Keep vertical faces out of slabs_add.
static func _returns(top: PackedVector3Array, v: PackedVector3Array, colors: PackedColorArray) -> void:
	var edges := {}
	for i in range(0, top.size(), 3):
		for j in 3:
			var a := top[i + j]
			var b := top[i + (j + 1) % 3]
			if not edges.erase([b, a]):
				edges[[a, b]] = true
	var down := Vector3.DOWN * 0.19
	for pair: Array in edges:
		var a: Vector3 = pair[0]
		var b: Vector3 = pair[1]
		for point: Vector3 in [a, b, b + down, a, b + down, a + down]:
			v.append(point)
			colors.append(Parts.col(0xafa697))

# Sancho Panza. The world road ribbon continues under the coping of the
# yard wall. Cut off the projecting triangle from the side street with a
# continuous apron, inset a clay courtyard and keep the open drive on the west.
static func _sancho(w, v: PackedVector3Array, colors: PackedColorArray) -> void:
	var a := Vector2(-494.99,-475.47)
	var axis := a.direction_to(Vector2(-462.66,-465.38))
	var street := Vector2(axis.y,-axis.x)
	var left := Vector2(-489.72,-473.65)
	var right := Vector2(-475.57,-469.32)
	var rear := Vector2(-492.87,-463.43)
	var points := PackedVector2Array([a, a+street*0.68, a+axis*31.4+street*0.68,
		a+axis*33.9, right, left, rear])
	var rim := PackedVector2Array([left, right, Vector2(-477.61,-461.02),Vector2(-487.7,-463.12),rear])
	var center := Vector2(-484.2,-466.9)
	var inset := PackedVector2Array()
	for p in rim:
		inset.append(p.lerp(center,0.09))
	# Keep both colours in one surface and include the actual paving in the
	# floor index. Finish the step and drain with the existing kerb mesh.
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var paint := PackedColorArray()
	var pieces := [[points,0xdcd5c8],[inset,0xd5996f]]
	for i in rim.size():
		var j: int = (i+1)%rim.size()
		pieces.append([PackedVector2Array([rim[i],rim[j],inset[j],inset[i]]),0x985e43])
	for row: Array in pieces:
		var poly: PackedVector2Array = row[0]
		var flat := PackedVector3Array()
		for p in poly:
			flat.append(Vector3(p.x,0,p.y))
		var laid: Array = w._drape(flat,Geometry2D.triangulate_polygon(poly),0.065)
		verts.append_array(laid[0])
		normals.append_array(laid[1])
		for p in laid[0]:
			paint.append(Parts.col(row[1]))
	_returns(verts,v,colors)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = paint
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var patio := MeshInstance3D.new()
	patio.name = "PatioSancho"
	patio.mesh = mesh
	var stone: StandardMaterial3D = w._tmat(0xffffff,"pavement",1.56)
	stone.vertex_color_use_as_albedo = true
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	patio.material_override = stone
	patio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(patio)
	MapData.slabs_add(mesh,Transform3D.IDENTITY)
	for i in 32:
		var len_m := 31.4/32.0
		_strip(v,colors,a+axis*(i+0.5)*len_m+street*0.59,axis,len_m-0.012,0.16,0.076,0xb6aea1)
	_strip(v,colors,center,axis,0.54,0.45,0.083,0x555151)
	for i in 6:
		_strip(v,colors,center+axis*(i-2.5)*0.08,axis,0.04,0.35,0.089,0x242222)

static func _trim(w, top: PackedVector3Array) -> void:
	var v := PackedVector3Array()
	var colors := PackedColorArray()
	_returns(top, v, colors)
	_sancho(w,v,colors)
	var axis := Vector2(56.7, 12.2).normalized()
	var out := axis.orthogonal()
	var origin := Vector2(430.5, 144)
	# Two pairs facing Merkocarry, leaving the zebra landing and the entrances clear.
	for x in [456.0, 462.0, 480.0, 486.0]:
		var root := origin + out * 7.28
		root += axis * ((x - root.x) / axis.x)
		w._tree_add(root.x, root.y, 0, 0.78, x * 0.37)
		_strip(v, colors, root, axis, 1.36, 1.36, 0.025, 0xa39a8b)
		_strip(v, colors, root, axis, 1.13, 1.13, 0.04, 0x806344)
	# Joint between the older paving and the broader forecourt.
	for i in 20:
		_strip(v, colors, origin + axis * (23.0 + 2.0*i) + out * 6.24, axis, 2.0, 0.18, 0.024, 0xbd9680)
	var idx := PackedInt32Array()
	for i in v.size():
		idx.append(i)
	w._flat(v, idx, 0xffffff, 0, colors)
