extends RefCounted
## The pavements carried out to the street (the user, 25 Dec 2026: «la línea de la acera no corresponde con la verdadera
## acera»). The houses' slabs end where their front does, or short of the street, with their kerb, and the map's flat
## pavement went on 9 cm below, past the kerb, as far as the asphalt. Here the raised pavement goes on to the asphalt and
## round the corner, with its kerb there; casas.gd leaves out the kerb that would cross it (MapData.on_corner). Pieces in
## data/aceras_esquinas.json, made by tools/aceras_esquinas.py from the finished town's floors (`run_tests.py calzada
## perfiles`, which leaves these out): squares of 160 m, each base64 of floats, x, the ground's height, z: "piso" and "bordillo" three to a
## triangle, "canto" the edge that shows, two to a stretch, its outside on the right. `--sin_esquinas`: without them.
const Parts = preload("res://scripts/parts.gd")
const FLOOR := 0.028      # (the houses' slabs 0.03, their kerb 0.05: casas.gd's _acera)
const KERB := 0.048
const SEEN := 420.0       # (farther off nobody tells it from the map's flat one, which is under it)
const FOOT := -0.075      # (under the map's flat pavement, 6 cm down)

static func pieces() -> Array:
	var squares: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_esquinas.json"))
	for sq: Dictionary in squares:
		for k in ["piso", "bordillo", "canto"]:
			sq[k] = Marshalls.base64_to_raw(sq[k]).to_vector3_array() if sq.has(k) else PackedVector3Array()
		_trim_alto(sq)
	return squares

# Retire the baked corner infills where these measured walks take over.
# Keep the rest of the 160 m square untouched, even after re-baking it.
static func _trim_alto(sq: Dictionary) -> void:
	var tiles: PackedVector3Array = sq.piso
	if tiles.is_empty() or not Rect2(-165,-648,333,620).has_point(Vector2(tiles[0].x,tiles[0].z)):
		return
	var palo := Vector2(42.3,39.7).normalized()
	for key in ["piso","bordillo","canto"]:
		var src: PackedVector3Array = sq[key]
		var step := 2 if key=="canto" else 3
		var kept := PackedVector3Array()
		for i in range(0,src.size(),step):
			var p := (src[i]+src[i+1])*.5
			if step==3:
				p = (p*2.0+src[i+2])/3.0
			# Replace the old straight edges, including the pointed infill
			# between Palo and the cut corner of the long house on Real.
			if p.x > -52 and p.x < -21 and p.z > -145 and p.z < -115:
				var offset := Vector2(p.x+51.5,p.z+143)
				var along := offset.dot(palo)
				var across := palo.cross(offset)
				if (along>5.5 and along<33.57 and across>3.0 and across<7.5
						or along>7.5 and along<34.3 and across< -3.0 and across> -6.6):
					continue
			# The narrow return at Palo and the bend by the glazed gallery.
			if p.z > -135.6 and p.z < -89.4 and absf(p.x+59.49+(p.z+102.72)*.252)<1.9:
				continue
			# The continuous walks replace the old triangular aprons by
			# the stationery shop and the return of the brick house.
			if (p.z >= -191 and p.z < -175.1 and absf(p.x+43.2+(p.z+177.2)*.408)<5.5
					or p.z> -148 and p.z< -140.3 and p.x> -49.3 and p.x< -42.1):
				continue
			# The four kerbs at Madrid / Alameda replace the baked strips.
			if (key!="piso" and p.x> -54 and p.x< -42 and absf(p.z+229.8-(p.x+54)*.81)<.55
					or p.z> -251.8 and p.z< -191.0 and absf(p.x+31+(p.z+207.1)*.422)<6.65
					or p.x> -46.78 and p.x< -18.3 and absf(p.z+207.1-(p.x+31)*.751)<6.4):
				continue
			# Real at the travesías. Keep the sidewalks across the block.
			if (p.z > -303.2 and p.z < -251.8 and absf(p.x+1.6+(p.z+274.9)*.454)<6.4
					or p.z> -279 and p.z< -261 and p.x>1 and p.x<22.5 and absf(p.z+276.0-(p.x-1.96)*.581)<1.76
					or p.x> -13.2 and p.x< -5.9 and absf(p.z+273.17-(p.x+7.97)*.79)<4.0
					or p.x> -13.6 and p.x< -3 and absf(p.z+282.27-(p.x+6.31)*.88)<3.15
					or p.x> -2 and p.x<6.9 and absf(p.z+267.75-(p.x+1.78)*.625)<3.15):
				continue
			# The baked kerbs followed the asphalt, cutting diagonally across
			# both new corners on La Parra and the front on Las Delicias.
			if (p.z> -378.85 and p.z< -358.1 and absf(p.x-33.54+(p.z+359.3)*.51)<2.05
					or p.z> -356 and p.z< -344.4 and p.x>25.4 and p.x<30.85
					or p.z> -361.8 and p.z< -359.1 and p.x>30 and p.x<33.7
					or p.z> -349.8 and p.z< -347.1 and p.x>36.5 and p.x<41.1
					or p.z> -350.2 and p.z< -340 and absf(p.x-36.6+(p.z+349.5)*.46)<1.9):
				continue
			# The rounded corners on Covadonga, the red shop and the two approaches.
			if (p.z>=-410.4 and p.z< -379.4 and absf(p.x-52+(p.z+410.4)*.277)<2.36
					or p.z>=-383.1 and p.z< -377.85 and p.x>48.3 and p.x<57.7
					or p.z>=-377.85 and p.z< -364.0 and p.x>55.0 and p.x<59.62
					or p.z>=-443.15 and p.z< -378.71 and p.x>57.96 and p.x<62.44
					or p.x>=62.44 and p.x<73.12 and p.z> -408.4 and p.z< -400.4):
				continue
			# Retire the other half of the same kerb across the cell seam.
			if p.z>=-478 and p.z < -410.4 and absf(p.x-41.14-(p.z+479.57)*.2375)<3.3:
				continue
			if Rect2(21,-517,7.5,26).has_point(Vector2(p.x,p.z)) or Rect2(26,-492,16.5,14).has_point(Vector2(p.x,p.z)):
				continue
			for j in step:
				kept.append(src[i+j])
		sq[key] = kept

static func build(w) -> void:
	var started := Time.get_ticks_usec()
	if MapData.corners().is_empty():
		return
	var stone: StandardMaterial3D = w._tmat(0xdcd5c8, "pavement", 2.0)
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	var paving: Material = w.AspectoS.paving(stone)
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Parts.col(0xcec8bb)      # (the houses' kerb as their shader leaves it)
	grey.roughness = 1.0
	grey.cull_mode = BaseMaterial3D.CULL_DISABLED
	var all := pieces()
	preload("res://scripts/zaragoza_toledo.gd").support_white_corner()
	var floors := 0
	var kerbs := 0
	for i in range(all.size()):
		_lay(w, "EsquinasAceras%d" % i, all[i]["piso"], _up(all[i]["piso"].size()), paving, FLOOR)
		var v: PackedVector3Array = all[i]["bordillo"]
		var n := _up(v.size())
		_edges(all[i]["canto"], v, n)
		_lay(w, "EsquinasBordillos%d" % i, v, n, grey, KERB)
		floors += all[i]["piso"].size() / 3
		kerbs += v.size() / 3
	if Settings.testing or OS.get_cmdline_user_args().has("--timing"):
		print("ACERAS ESQUINAS ", all.size(), " squares, ", floors, " triangles of floor, ", kerbs, " of kerb, ", Time.get_ticks_usec() - started, " us")

static func _up(count: int) -> PackedVector3Array:
	var n := PackedVector3Array()
	n.resize(count)
	n.fill(Vector3.UP)
	return n

static func _edges(ends: PackedVector3Array, v: PackedVector3Array, n: PackedVector3Array) -> void:
	var down := Vector3(0.0, FOOT - KERB, 0.0)
	for i in range(0, ends.size(), 2):
		var a := ends[i]
		var b := ends[i + 1]
		var side := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized()
		var quad := [a, b, b + down, a, b + down, a + down]
		if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(side) > 0.0:
			quad = [a, b + down, b, a, a + down, b + down]
		for p: Vector3 in quad:
			v.append(p)
			n.append(side)

static func _lay(w, name: String, v: PackedVector3Array, n: PackedVector3Array, mat: Material, lift: float) -> void:
	if v.is_empty():
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.position.y = lift
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = SEEN
	w.add_child(node)
