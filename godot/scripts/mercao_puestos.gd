extends "res://scripts/obra.gd"
## The stalls of El Mercao', the Tuesday market at the fairground (the user, 6 Dec 2026; guion/eventos.md), as the
## CMM report of 2014 shows them: frames of thin tube with a tarp on top, clothes on high rails and in heaps on trestle
## tables with cards written by hand, crates of fruit under green netting, salt cod in white boxes, a white van behind.
##
## One node for each LAYER of the market, so that it goes up and comes down in steps (mercao.gd shows and hides them):
##   "furgos"   the vans and lorries (Kenney's Car Kit, CC0), from midnight
##   "bultos"   what they unload before the stalls are up: bundles of tube, folded tables, boxes
##   "armazon"  frames, tarps and bare tables
##   "genero"   what is sold, and its cards
##   "trastos"  what lies about a stall while it sells: boxes, crates, a sack truck, its rubbish, the market's bins
##   "papeles"  the scraps dropped on the ground while it sells
##   "luces"    the strings of bulbs, lit when it gets dark
##   "basura"   what is left when they go: cardboard, crates, bags
##
## Frame: the map's own, like ferial.gd. A stall is {id, kind, p, ang, w, d, tarp, van, roof}: `p` the middle of its
## table's front on the map, `ang` the way it faces (its customers' side), `w` wide and `d` deep. In a stall's own
## frame +z is out to the customers and +x to the seller's left.

const Modelos = preload("res://scripts/modelos.gd")
const TUBE := 0x8d9299
const WOOD := 0xb89466
const CARD := 0xb08a5a
const WHITE := 0xeeeeea
const VAN := 0xf1f1ee
const DARK := 0x23252a
const CORK := 0xf4f4f0
const TARPS := {"azul": 0x2f6fb5, "blanco": 0xeeeeea, "verde": 0x3f8a55, "rojo": 0xc44a3a, "amarillo": 0xe2b93b, "malla": 0x2f6b3f}
const CLOTHES_M := [0x2c3e5a, 0x4a4f57, 0x6b4a32, 0x394a3a, 0x8a2f2f, 0xd8d4c8, 0x1f2126, 0x3d6a8a]
const CLOTHES_F := [0xd9457a, 0xe8a23a, 0x7a4fb0, 0x38a7a0, 0xe6e0d4, 0xc23b3b, 0xf0b8c8, 0x4a78c4]
const PASTEL := [0xf3b8c8, 0xb8d8f0, 0xf4eaa8, 0xc8e8c0, 0xe0c8f0, 0xffffff, 0xf0c8a8]
const LEATHER := [0x3a2a1e, 0x6b4a32, 0x15161a, 0x8a5a2a, 0xa83232]
const CARPET := [0x9a2a2a, 0x2a4a8a, 0xc8a04a, 0x2a6a4a, 0x7a2a5a]
const THREADS := [0xc23b2e, 0xe8862a, 0xe2d24a, 0x4f8a3a, 0x3a6ab0, 0x7a4fb0, 0xd9457a, 0xeeeeea, 0x23252a, 0x38a7a0]
const KIDS := [0xe2d24a, 0x5ab0e0, 0xe8553d, 0x6ac06a, 0xf3b8c8, 0xffffff]
const BULBS := 7
## the stalls that are a trailer with a hatch: [its stripe and flap, its board, the board's ink, what the board says]
const TRAILERS := ["churros", "helados", "bocadillos", "pollos"]
const TRAILER := {
	"churros": [0xc44a3a, 0xe2b93b, 0xa3261c, "CHURROS"],
	"helados": [0x4aa8c8, 0xf3b8c8, 0x1f4a8a, "HELADOS"],
	"bocadillos": [0x3f8a55, 0xeeeeea, 0x1f5a2a, "BOCADILLOS"],
	"pollos": [0xe2862a, 0xf4e0a0, 0x8a2a14, "POLLOS ASADOS"],
}

var capa := ""
var labels := 0                     # the hand-written cards (the self-test)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	if key is String and key == "bombilla":
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(1.0, 0.93, 0.7)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.86, 0.55)
		m.emission_energy_multiplier = 2.6
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[key] = m
		return m
	return super._material(key)

func build(world, capa_: String, puestos: Array, atras: Array = []) -> void:
	W = world
	level = 0.0
	transform = Transform3D.IDENTITY
	capa = capa_
	name = "Mercao_" + capa
	W.add_child(self)
	var nth := -1
	for s: Dictionary in puestos:
		nth += 1
		_xf = xf_of(s)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(String(s["id"]) + "/" + capa)
		match capa:
			"furgos":
				if s.get("van") != null:
					_van(s, rng)
			"bultos":
				_bundles(s, rng)
			"armazon":
				_frame(s)
			"genero":
				_goods(s, rng)
			"trastos":
				_clutter(s, rng, nth)
			"papeles":
				_scraps(s, rng)
			"luces":
				_bulbs(s)
			"basura":
				_litter(s, rng)
	if capa == "trastos":
		_washing_lines(puestos)
	for e: Dictionary in atras:                   # (behind the stalls: mercao.gd _back_lot)
		var bp: Vector2 = e["p"]
		_xf = Transform3D(Basis(Vector3.UP, float(e["ang"])), Vector3(bp.x, MapData.height(bp), bp.y))
		var brng := RandomNumberGenerator.new()
		brng.seed = hash("atras/%d/%s" % [int(e["i"]), capa])
		var bkind := String(e["kind"])
		if capa == "furgos":
			match bkind:
				"autocaravana":
					_camper(brng)
				"camion":
					_lorry()
		elif capa == "trastos":
			match bkind:
				"autocaravana":
					_camper_life(bool(e.get("toldo", false)), brng)
				"camion":
					_lorry_load(brng)
				"pila":
					_pallet_piles(brng)
				"carga":
					_pallet_loads(brng)
				"cajas":
					_box_heap(brng)
			back_n += 1
	home()
	_commit()
	if capa == "furgos":
		_vans_commit()

## where a stall stands: its own frame on the map (y: the ground under the middle of its table's front)
static func xf_of(s: Dictionary) -> Transform3D:
	var p: Vector2 = s["p"]
	return Transform3D(Basis(Vector3.UP, float(s["ang"])), Vector3(p.x, MapData.height(p), p.y))

## a spot of a stall's own frame (x to the seller's left, z out to the customers), on the map
static func spot_of(s: Dictionary, x: float, z: float) -> Vector2:
	var v: Vector3 = xf_of(s) * Vector3(x, 0.0, z)
	return Vector2(v.x, v.z)

## shown or put away, and solid only while it is there
func set_on(on_: bool) -> void:
	visible = on_
	if body != null:
		body.collision_layer = 1 if on_ else 0

func _solid_here(mid: Vector3, size: Vector3) -> void:
	solid(_xf * mid, size, _xf.basis.get_euler().y)

# ---------------- the van behind ----------------
## The vans and lorries are models of Kenney's Car Kit (CC0: assets/vehiculos/LICENCIA_Kenney.txt, the kit the town's
## cars first came from), stretched to a van's size and painted like modelos.gd paints the cars: the swatches of the
## kit's palette that are its bodywork take the van's colour. kind -> [model, wide, long, how much taller than the
## model's own proportions, those swatches (column, row)].
const VANS := {
	"furgoneta": ["van", 1.95, 4.9, 1.18, [[15, 1]]],
	"caja": ["delivery", 2.1, 5.9, 1.12, [[7, 1], [7, 2]]],
	"camion": ["delivery", 2.35, 6.9, 1.18, [[7, 1], [7, 2]]],
	"plataforma": ["delivery-flat", 2.05, 5.7, 1.05, [[13, 1]]],
	"ranchera": ["truck", 1.9, 5.1, 1.05, [[7, 1]]],
	"autocaravana": ["delivery", 2.25, 6.6, 1.2, [[7, 1], [7, 2]], true],    # (the box lorry, cream: what makes it a motorhome is put on it, _camper)
	"camion_grande": ["delivery", 2.5, 8.2, 1.26, [[7, 1], [7, 2]], true],   # (the one on the middle street) -- `true`: clean paint, _clean_mat
}
const VAN_MIX := ["furgoneta", "caja", "furgoneta", "camion", "caja", "plataforma", "furgoneta", "ranchera", "caja", "camion"]
const VAN_SHORT := ["furgoneta", "ranchera"]      # (inside the bend the backs come together: no room for a long one)
const VAN_PAIR := ["furgoneta", "caja", "furgoneta", "plataforma", "caja", "ranchera", "furgoneta"]      # (behind one of a pair, beside its partner's: not the longest)
const VAN_PAINT := [0x2f5fb8, 0xb23a3a, 0x3f7d4a, 0xd8d4c8, 0x4a4f57]      # (the pick-ups and the flat lorries are not all white)

static var _van_meshes := {}        # kind + paint -> [its one mesh, what it measures]
static var _van_glass_m: StandardMaterial3D
var _vans: Array = []               # [kind, paint, where] of each, until they are made
var vans_n := 0                     # how many stand (the self-test)
var van_kinds := {}

static func _van_glass() -> StandardMaterial3D:
	if _van_glass_m == null:
		_van_glass_m = StandardMaterial3D.new()
		_van_glass_m.albedo_color = Color(0.13, 0.17, 0.21)
		_van_glass_m.roughness = 0.15
		_van_glass_m.metallic = 0.3
	return _van_glass_m

## The kit's material with these swatches in a paint that stays what it is: modelos.gd's paint goes as dark down
## the body as the kit's own does (a white van's sides come out grey), which is right for a van that has seen years of
## markets and wrong for a motorhome; here only a third of that shading is kept.
static func _clean_mat(from: StandardMaterial3D, cells: Array, paint: int) -> StandardMaterial3D:
	var img: Image = from.albedo_texture.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var c := Color8((paint >> 16) & 0xff, (paint >> 8) & 0xff, paint & 0xff)
	var cw: int = img.get_width() / 16
	var ch: int = img.get_height() / 4
	for cell in cells:
		var x0: int = int(cell[0]) * cw
		var y0: int = int(cell[1]) * ch
		for x in range(x0, x0 + cw):
			var top: float = maxf(0.05, img.get_pixel(x, y0).get_luminance())
			for y in range(y0, y0 + ch):
				var f: float = lerpf(1.0, clampf(img.get_pixel(x, y).get_luminance() / top, 0.0, 1.0), 0.3)
				img.set_pixel(x, y, Color(c.r * f, c.g * f, c.b * f, 1.0))
	var m: StandardMaterial3D = from.duplicate()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## a van of this kind and paint as ONE mesh (bodywork and wheels a surface, the windows another), standing on y = 0
## with its nose to +z: [the mesh, its size]
static func van_mesh(kind: String, paint: int) -> Array:
	var key := "%s|%x" % [kind, paint]
	if _van_meshes.has(key):
		return _van_meshes[key]
	var spec: Array = VANS[kind]
	var src: Node = (load(Modelos.DIR + String(spec[0]) + ".glb") as PackedScene).instantiate()
	var found: Array = []
	Modelos._gather(src, Transform3D.IDENTITY, found, [])
	var bounds := AABB()
	for i in range(found.size()):
		var fb: AABB = (found[i][1] as Transform3D) * (found[i][0] as MeshInstance3D).mesh.get_aabb()
		bounds = fb if i == 0 else bounds.merge(fb)
	var sx: float = float(spec[1]) / bounds.size.x
	var sz: float = float(spec[2]) / bounds.size.z
	var sy: float = sx * float(spec[3])
	var grow := Vector3(sx, sy, sz)
	var shift := Vector3(-(bounds.position.x + bounds.size.x / 2.0) * sx, -bounds.position.y * sy, -(bounds.position.z + bounds.size.z / 2.0) * sz)
	var swaps: Array = []
	for c in spec[4]:
		swaps.append([int(c[0]), int(c[1]), Modelos.OWN])
	var body_st := SurfaceTool.new()
	var glass_st := SurfaceTool.new()
	body_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	glass_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_mat: Material = null
	var panes_n := 0
	for f in found:
		var from: MeshInstance3D = f[0]
		var xf: Transform3D = f[1]
		var wheel: bool = String(from.name).begins_with("wheel-")
		var at := Transform3D(Basis.from_scale(Vector3(sx, sy, sy) if wheel else grow) * xf.basis, xf.origin * grow + shift)      # (a wheel stays round)
		var mesh: Mesh = from.mesh
		var panes: Array = []
		if not wheel:
			var cut: Array = Modelos._glaze(mesh)
			mesh = cut[0]
			panes = cut[1]
		for k in range(mesh.get_surface_count()):
			if k in panes:
				glass_st.append_from(mesh, k, at)
				panes_n += 1
				continue
			var mat = mesh.surface_get_material(k)
			if body_mat == null and mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture != null:
				body_mat = _clean_mat(mat, spec[4], paint) if spec.size() > 5 and bool(spec[5]) else Modelos._mat(mat, swaps, paint)
			body_st.append_from(mesh, k, at)
	src.free()
	var out := ArrayMesh.new()
	body_st.commit(out)
	out.surface_set_material(0, body_mat)
	if panes_n > 0:
		glass_st.commit(out)
		out.surface_set_material(out.get_surface_count() - 1, _van_glass())
	_van_meshes[key] = [out, bounds.size * grow]
	return _van_meshes[key]

func _van(s: Dictionary, rng: RandomNumberGenerator) -> void:
	var inside: bool = String(s.get("fila", "")) == "Sd"
	var jn: float = float(s.get("junto", 0.0))       # (one of a pair: the side its partner is at, mercao.gd _pair_up)
	var pool: Array = VAN_SHORT if inside else (VAN_PAIR if jn != 0.0 else VAN_MIX)
	var kind: String = String(s.get("furgo", pool[rng.randi() % pool.size()]))
	var spec: Array = VANS[kind]
	var wd: float = float(spec[1])
	var ln: float = float(spec[2])
	var paint: int = int(s["van"])
	if kind == "plataforma" or kind == "ranchera":
		paint = VAN_PAINT[rng.randi() % VAN_PAINT.size()]
	var back: float = -float(s["d"]) - 0.75 - wd / 2.0      # its middle, behind the stall
	var x0: float = 0.0 if inside else rng.randf_range(-0.4, 0.4)
	var flip := 1.0 if rng.randf() < 0.5 else -1.0     # (nose to one side or the other)
	if jn != 0.0:                                      # (out towards the stall's free end, clear of its partner's van, its back doors and their boxes that way)
		x0 = -jn * maxf(0.0, ln / 2.0 + 0.3 - (float(s["w"]) + float(s.get("raja", 0.0))) / 2.0)
		flip = jn
	var at: Vector2 = spot_of(s, x0, back)
	_vans.append([kind, paint, Transform3D(Basis(Vector3.UP, float(s["ang"]) + flip * PI / 2.0), Vector3(at.x, MapData.height(at), at.y))])
	van_kinds[kind] = true
	# boxes on the ground at its back doors
	var rear: float = x0 - flip * (ln / 2.0 + 0.15)
	for i in range(rng.randi_range(2, 4)):
		var bx: float = rear - flip * (0.3 + i * 0.52)
		var bz: float = back - 0.5 + rng.randf_range(0.0, 0.6)
		var by: float = _rise(s, bx, bz)
		box(bx - 0.22, by, bz, 0.44, 0.34, 0.5, CARD)
		if rng.randf() < 0.35:
			box(bx - 0.2, by + 0.34, bz + 0.03, 0.4, 0.3, 0.44, CARD)
	_solid_here(Vector3(x0, 1.0, back), Vector3(ln, 2.0, wd))

## the vans of this layer: one MultiMesh for each kind and paint
func _vans_commit() -> void:
	var groups := {}
	for v in _vans:
		var key := "%s|%x" % [String(v[0]), int(v[1])]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(v)
	for key in groups:
		var rows: Array = groups[key]
		var made: Array = van_mesh(String(rows[0][0]), int(rows[0][1]))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = made[0]
		mm.instance_count = rows.size()
		for i in range(rows.size()):
			mm.set_instance_transform(i, rows[i][2])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.name = "furgos_" + String(key).replace("|", "_")
		add_child(mmi)
	vans_n = _vans.size()
	_vans.clear()

## how much higher (or lower) the ground is at a spot of a stall's frame than under the middle of its table's front
func _rise(s: Dictionary, x: float, z: float) -> float:
	return MapData.height(spot_of(s, x, z)) - MapData.height(s["p"])

# ---------------- what lies about a stall while it sells ----------------
## Boxes and crates under the table and stacked at its side, a sack truck, a bucket or a box for the rubbish at a
## corner, and at every third stall one of the market's wheelie bins with its bags (the user, 7 Dec 2026: "está un
## poco vacío, debería haber cajas, cubos de basura, algo de basura por el suelo"). Only the stacks and the bins are
## solid, and they stand back from the table's front: the way between the stalls is as clear as it was.
const CRATES := [0x3a6ab0, 0x2f8a55, 0xc23b2e, 0x23252a, 0xe2b93b]
const FOOD := ["fruta", "verdura", "melones", "frutos_secos", "aceitunas", "quesos", "bacalao", "dulces", "especias", "flores", "vino", "animales"]
const BIN := 0x2c5a35
const BAG := 0x1c1d20

## a stack of `n` plastic crates, the top one empty
func _crate_stack(foot: Vector3, rng: RandomNumberGenerator, n: int) -> void:
	var y: float = foot.y
	for k in range(n):
		var c: int = CRATES[rng.randi() % CRATES.size()]
		var jx: float = rng.randf_range(-0.03, 0.03)
		box(foot.x - 0.3 + jx, y, foot.z - 0.2, 0.6, 0.27, 0.4, c)
		if k == n - 1:
			box(foot.x - 0.26 + jx, y + 0.27, foot.z - 0.16, 0.52, 0.006, 0.32, DARK)
		y += 0.28

func _sack_truck(at: Vector3) -> void:
	var blue := 0x2f63b5
	for sx in [-0.2, 0.2]:
		bar(at + Vector3(sx, 0.1, 0.0), at + Vector3(sx, 1.15, -0.35), 0.035, 0.035, blue)
	bar(at + Vector3(-0.2, 1.13, -0.345), at + Vector3(0.2, 1.13, -0.345), 0.035, 0.035, blue)
	bar(at + Vector3(-0.2, 0.6, -0.17), at + Vector3(0.2, 0.6, -0.17), 0.03, 0.03, blue)
	box(at.x - 0.22, at.y + 0.02, at.z, 0.44, 0.02, 0.26, TUBE)                  # its plate
	for wx in [-0.29, 0.23]:
		_lying(at + Vector3(wx, 0.11, -0.02), Vector3.RIGHT, 0.11, 0.06, DARK, 8)

## a wheelie bin, shut or with its lid back and the bags showing, and a bag or two at its foot
func _wheelie(at: Vector3, rng: RandomNumberGenerator) -> void:
	box(at.x - 0.27, at.y + 0.06, at.z - 0.32, 0.54, 0.92, 0.62, BIN)
	for wx in [-0.3, 0.24]:
		_lying(at + Vector3(wx, 0.1, -0.3), Vector3.RIGHT, 0.1, 0.06, DARK, 8)
	bar(at + Vector3(-0.24, 0.99, -0.36), at + Vector3(0.24, 0.99, -0.36), 0.035, 0.035, DARK)       # its handle
	if rng.randf() < 0.45:
		bar(at + Vector3(0.0, 0.98, -0.33), at + Vector3(0.0, 1.5, -0.62), 0.58, 0.04, BIN)             # the lid, thrown back
		ball(at + Vector3(-0.08, 1.02, -0.02), 0.22, BAG, 0.7, 6, 4)
		ball(at + Vector3(0.1, 1.06, 0.06), 0.17, 0xf2f2f2, 0.7, 6, 4)
	else:
		box(at.x - 0.3, at.y + 0.98, at.z - 0.35, 0.6, 0.05, 0.68, BIN)
	for k in range(rng.randi_range(0, 2)):
		ball(at + Vector3(rng.randf_range(0.4, 0.75), 0.15, rng.randf_range(-0.4, 0.2)), rng.randf_range(0.2, 0.27), BAG if rng.randf() < 0.7 else 0xf2f2f2, 0.7, 6, 4)
	if rng.randf() < 0.5:
		bar(at + Vector3(-0.42, 0.0, -0.3), at + Vector3(-0.3, 0.62, -0.3), 0.03, 0.5, CARD)             # cardboard folded flat, leaning on it
	_solid_here(Vector3(at.x, 0.5, at.z), Vector3(0.6, 1.0, 0.7))

func _clutter(s: Dictionary, rng: RandomNumberGenerator, i: int) -> void:
	var hw: float = float(s["w"]) / 2.0
	var kind := String(s["kind"])
	var trailer: bool = TRAILERS.has(kind)
	var food: bool = FOOD.has(kind)
	if not trailer:
		for k in range(rng.randi_range(2, 4)):                 # under the table
			var bx: float = rng.randf_range(-hw + 0.45, hw - 1.0)
			if food and rng.randf() < 0.6:
				_crate_stack(Vector3(bx + 0.3, 0.0, rng.randf_range(-0.62, -0.42)), rng, rng.randi_range(1, 2))
			else:
				box(bx, 0.0, rng.randf_range(-0.85, -0.5), 0.5, rng.randf_range(0.28, 0.4), 0.4, CARD)
	var jn: float = float(s.get("junto", 0.0))                # (one of a pair: what lies about it at its free end, the way between the two tables clear for whoever keeps both)
	var side := -1.0 if rng.randf() < 0.5 else 1.0           # a stack at one side, behind the front legs
	if jn != 0.0:
		side = -jn
	var sx: float = side * (2.55 if trailer else hw + 0.45)
	var sz: float = rng.randf_range(-2.3, -1.1)
	var sy: float = _rise(s, sx, sz)
	if food or trailer:
		_crate_stack(Vector3(sx, sy, sz), rng, rng.randi_range(2, 5))
		if rng.randf() < 0.6:
			_crate_stack(Vector3(sx, sy, sz + 0.5), rng, rng.randi_range(1, 3))
	else:
		var top := sy
		for k in range(rng.randi_range(2, 4)):
			var bh: float = rng.randf_range(0.3, 0.42)
			box(sx - 0.3 + rng.randf_range(-0.04, 0.04), top, sz - 0.24 + rng.randf_range(-0.04, 0.04), 0.6, bh, 0.48, CARD)
			top += bh
		if rng.randf() < 0.5:
			box(sx - 0.26, sy, sz + 0.34, 0.52, 0.36, 0.44, CARD)
	_solid_here(Vector3(sx, 0.5, sz + 0.12), Vector3(0.66, 1.0, 0.85))
	if rng.randf() < 0.45 and jn == 0.0:                      # the sack truck, at the other side
		var tx: float = -side * (hw + 0.5)
		var tz: float = rng.randf_range(-2.2, -1.4)
		_sack_truck(Vector3(tx, _rise(s, tx, tz), tz))
	var cx: float = (side if jn != 0.0 else -side) * (hw + 0.38)      # the stall's own rubbish, at a front corner
	var cy: float = _rise(s, cx, 0.2)
	if rng.randf() < 0.5:
		drum(Vector3(cx, cy, 0.2), 0.2, 0.26, 0.38, DARK, 10)
		ball(Vector3(cx, cy + 0.36, 0.2), 0.2, 0xf2f2f2 if rng.randf() < 0.5 else CARD, 0.5, 6, 4)
	else:
		box(cx - 0.25, cy, 0.0, 0.5, 0.36, 0.4, CARD)
		ball(Vector3(cx - 0.05, cy + 0.36, 0.2), 0.15, 0xf2f2f2, 0.6, 6, 4)
		ball(Vector3(cx + 0.1, cy + 0.36, 0.14), 0.1, [0x3a6ab0, 0xc23b2e, 0xe2b93b][rng.randi() % 3], 0.7, 6, 4)
	if i % 3 == 1 and not trailer:                            # one of the market's bins, in the gap to the next stall
		var bz: float = rng.randf_range(-0.9, -0.3)
		var wx: float = (hw + 1.55) * (-1.0 if jn > 0.0 else 1.0)
		_wheelie(Vector3(wx, _rise(s, wx, bz), bz), rng)

# ---------------- behind the stalls ----------------
## The motorhomes, the pallets and the boxes on the ground behind the vans, the lorry on the middle street, and the
## washing hung between stalls (the user, 7 Dec 2026: "Añadiría alguna autocaravana y cajas y palets en la zona roja,
## y puede que un camión en la zona azul"; "Incluso algún cable uniendo dos puestos con ropa tendida quedaría
## increíble, ya que esta gente suele ser nómada y hace vida diaria en donde trabajan"). Where each stands is
## mercao.gd's (_back_lot); here its own frame is the builder's: its nose to +z, its living side to +x.
const CAMPER := 0xf0ece0
const CAMPER_DOOR := 0xdcd6c6
const CAMPER_TRIM := [0x2f7a8a, 0xb2553a, 0x4a5a8a, 0x7a8a3a, 0x8a2f4a]
const AWNING := [0x2f6fb5, 0xc44a3a, 0x3f8a55, 0xe2b93b, 0xd8d4c8]
const BUTANO := 0xe8762a
const PALLET_WOOD := [0xb89466, 0xa9895e, 0xc4a070, 0x9a8468]
const TRUCK_RED := 0xc23b2e
const WASH_EVERY := 3               # a washing line at one stall in so many, to the next of its row (four until the pairs: fewer gaps between stalls now)

var back_n := 0                     # how many things stand behind the stalls in this layer (the self-test)
var lines_n := 0                    # how many washing lines
var hung_n := 0                     # ...and things hung on them

## how much higher the ground is at a spot of the frame in hand than under its middle
func _lift(x: float, z: float) -> float:
	var v: Vector3 = _xf * Vector3(x, 0.0, z)
	return MapData.height(Vector2(v.x, v.z)) - _xf.origin.y

## a plate on a side of a body `hx` wide from its middle: `sg` which side, standing `proud` of it
func _side_plate(sg: float, hx: float, y: float, z: float, h: float, ln: float, key, proud := 0.008) -> void:
	box(sg * hx - (proud if sg < 0.0 else 0.0), y, z, proud, h, ln, key)

func _side_window(sg: float, hx: float, y: float, z: float, h: float, ln: float) -> void:
	_side_plate(sg, hx, y - 0.04, z - 0.04, h + 0.08, ln + 0.08, 0xfafaf6, 0.008)
	_side_plate(sg, hx, y, z, h, ln, DARK, 0.014)

## A motorhome: Kenney's box lorry in cream, and on it the bed over the cab, its stripes, its windows, the door and its
## step on the living side, the awning's case over them, a ladder and a window at the back, a hatch and an aerial on
## the roof. The lorry's body, at this size: 1.95 wide, 2.97 tall, its box from z -3.2 to 0.97, the cab on to 3.3.
func _camper(rng: RandomNumberGenerator) -> void:
	_vans.append(["autocaravana", CAMPER, _xf])
	van_kinds["autocaravana"] = true
	var trim: int = CAMPER_TRIM[rng.randi() % CAMPER_TRIM.size()]
	var hx := 0.975
	var z0 := -3.2
	var z1 := 0.97
	var top := 2.97
	box(-hx - 0.012, 2.6, z1 - 0.06, hx * 2.0 + 0.024, top - 2.6 + 0.035, 1.72, CAMPER)          # the bed over the cab
	box(-0.48, 2.7, z1 + 1.66, 0.96, 0.2, 0.012, DARK)                                           # ...and its window
	for sg in [-1.0, 1.0]:
		_side_plate(sg, hx, 1.2, z0 + 0.06, 0.2, z1 - z0 - 0.12, trim)                           # the stripes
		_side_plate(sg, hx, 1.45, z0 + 0.06, 0.055, z1 - z0 - 0.12, trim)
		_side_plate(sg, hx + 0.012, 2.68, z1 + 0.1, 0.1, 1.45, trim)
	_side_window(-1.0, hx, 1.72, z0 + 0.5, 0.5, 1.15)                                            # the far side: two windows
	_side_window(-1.0, hx, 1.72, z0 + 2.45, 0.5, 1.15)
	_side_window(1.0, hx, 1.72, z0 + 0.55, 0.5, 1.2)                                             # the living side: one, and the door
	_side_plate(1.0, hx, 0.62, z1 - 1.2, 1.95, 0.66, CAMPER_DOOR, 0.02)
	_side_plate(1.0, hx, 1.8, z1 - 1.08, 0.5, 0.42, DARK, 0.026)
	_side_plate(1.0, hx, 1.45, z1 - 0.66, 0.05, 0.08, DARK, 0.04)                                # its handle
	box(hx, 0.3, z1 - 1.17, 0.3, 0.05, 0.6, TUBE)                                                # ...and its step
	box(hx + 0.02, 2.72, z0 + 0.3, 0.11, 0.11, 3.4, 0xe2dfd6)                                    # the awning's case
	box(-0.45, 1.75, -3.153, 0.9, 0.42, 0.015, DARK)                                             # the back: a window in its door (set in a hand), the ladder
	for lx in [0.5, 0.82]:
		bar(Vector3(lx, 0.75, z0 - 0.07), Vector3(lx, top + 0.1, z0 - 0.07), 0.03, 0.03, TUBE)
	for k in range(6):
		bar(Vector3(0.5, 0.9 + k * 0.38, z0 - 0.07), Vector3(0.82, 0.9 + k * 0.38, z0 - 0.07), 0.025, 0.025, TUBE)
	box(-0.32, top, -1.9, 0.64, 0.09, 0.64, 0xe2dfd6)                                            # the roof: its hatch, the aerial
	bar(Vector3(-0.6, top, -0.3), Vector3(-0.6, top + 0.55, -0.3), 0.02, 0.02, TUBE)
	bar(Vector3(-0.78, top + 0.5, -0.3), Vector3(-0.42, top + 0.5, -0.3), 0.015, 0.015, TUBE)
	_solid_here(Vector3(0.0, 1.45, 0.05), Vector3(2.0, 2.9, 6.55))

## the life about it while the market is up: the awning out with the table and two chairs under it and the gas
## bottle by the door, or the washing on a line from its back to a pole
func _camper_life(awning: bool, rng: RandomNumberGenerator) -> void:
	var hx := 0.975
	var z0 := -3.2
	var z1 := 0.97
	drum(Vector3(hx + 0.28, _lift(hx + 0.28, z1 + 0.25), z1 + 0.25), 0.16, 0.16, 0.5, BUTANO, 10)        # the gas bottle
	drum(Vector3(hx + 0.28, _lift(hx + 0.28, z1 + 0.25) + 0.5, z1 + 0.25), 0.16, 0.06, 0.1, BUTANO, 10)
	box(hx + 0.12, _lift(hx + 0.3, z0 + 0.5), z0 + 0.35, 0.3, 0.38, 0.22, 0x2f63b5)                      # a jerrycan of water
	if awning:
		var col: int = AWNING[rng.randi() % AWNING.size()]
		var zc := -1.2
		var ox: float = hx + 2.45
		bar(Vector3(hx + 0.06, 2.74, zc), Vector3(ox, 2.22, zc), 3.4, 0.02, col)
		box(ox - 0.01, 2.06, zc - 1.7, 0.02, 0.17, 3.4, col)                                             # its skirt
		for lz in [zc - 1.62, zc + 1.62]:
			bar(Vector3(ox - 0.04, 2.2, lz), Vector3(ox - 0.04, _lift(ox, lz) - 0.05, lz), 0.03, 0.03, TUBE)
		var tx: float = hx + 1.35                                                                    # the folding table...
		var ty: float = _lift(tx, zc)
		box(tx - 0.4, ty + 0.68, zc - 0.3, 0.8, 0.03, 0.6, 0xe6e2d8)
		for lx in [-0.34, 0.34]:
			for lz in [-0.24, 0.24]:
				box(tx + lx - 0.015, ty, zc + lz - 0.015, 0.03, 0.68, 0.03, TUBE)
		drum(Vector3(tx - 0.15, ty + 0.71, zc + 0.05), 0.04, 0.03, 0.26, 0x2f6b3f, 8)                 # (a bottle, a pan)
		drum(Vector3(tx + 0.18, ty + 0.71, zc - 0.08), 0.11, 0.12, 0.07, 0x8d9299, 10)
		for sg in [-1.0, 1.0]:                                                                       # ...and a chair at each end, facing it
			var cz: float = zc + sg * 0.72
			var chair: int = [0x2f63b5, 0xc44a3a, 0x3f8a55][rng.randi() % 3]
			box(tx - 0.21, ty + 0.4, cz - 0.21, 0.42, 0.035, 0.42, chair)
			box(tx - 0.21, ty + 0.44, cz + sg * 0.19 - 0.015, 0.42, 0.42, 0.03, chair)                   # (its back to the outside)
			for lx in [-0.19, 0.19]:
				for lz in [-0.19, 0.19]:
					box(tx + lx - 0.012, ty, cz + lz - 0.012, 0.024, 0.4, 0.024, TUBE)
		_solid_here(Vector3(tx, 0.4, zc), Vector3(0.8, 0.8, 1.9))
	else:
		var px := 0.55
		var pz: float = z0 - 3.5
		var py: float = _lift(px, pz)
		drum(Vector3(px, py, pz), 0.2, 0.2, 0.12, DARK, 10)                                          # the pole in its base
		bar(Vector3(px, py + 0.1, pz), Vector3(px, py + 2.3, pz), 0.04, 0.04, TUBE)
		_washing(Vector3(px, 2.3, z0 - 0.06), Vector3(px, py + 2.25, pz), rng)
		_solid_here(Vector3(px, 1.0, pz), Vector3(0.3, 2.0, 0.3))

## the lorry on the middle street: the kit's box lorry, white and big, a stripe down its box
func _lorry() -> void:
	_vans.append(["camion_grande", VAN, _xf])
	van_kinds["camion_grande"] = true
	var hx := 1.0834                    # (its box's sides: the model's 0.65 at this width)
	for sg in [-1.0, 1.0]:
		_side_plate(sg, hx, 1.5, -3.9, 0.32, 5.0, TRUCK_RED)
	_solid_here(Vector3(0.0, 1.5, 0.0), Vector3(2.4, 3.0, 8.1))

## ...and what it brought, on the street behind it: two pallets with their load and the pallet truck
func _lorry_load(rng: RandomNumberGenerator) -> void:
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(-0.2, 0.0, -5.6))
	_loaded_pallet(-1.3, _lift(-0.7, 0.0), -0.4, rng)
	if rng.randf() < 0.7:
		_loaded_pallet(0.15, _lift(0.75, 0.0), -0.4, rng)
	_xf = keep
	_pallet_truck(Vector3(-0.2, _lift(-0.2, -8.25), -8.25), PI / 2.0)       # (its forks to them)
	_solid_here(Vector3(-0.2, 0.6, -5.6), Vector3(1.0, 1.2, 2.8))

## a pallet, its long side (1.2) along x from (x, y, z): three runners and the boards across them (`boards`: every
## board, for one that is seen from above; one in a pile shows only its edges)
func _pallet(x: float, y: float, z: float, wood: int, boards := true) -> void:
	for k in range(3):
		box(x, y + 0.022, z + k * 0.35, 1.2, 0.1, 0.1, wood)
	if boards:
		for k in range(5):
			box(x + k * 0.26375, y + 0.122, z, 0.145, 0.022, 0.8, wood)
		for k in range(3):
			box(x + k * 0.5275, y, z, 0.145, 0.022, 0.8, wood)
	else:
		box(x, y + 0.122, z, 1.2, 0.022, 0.8, wood)
		box(x, y, z, 1.2, 0.022, 0.8, wood)

## empty pallets in a pile, or two piles side by side, one maybe leaning on them
func _pallet_piles(rng: RandomNumberGenerator) -> void:
	var piles: int = 1 if rng.randf() < 0.45 else 2
	var tall := 0.0
	for j in range(piles):
		var x: float = -0.6 if piles == 1 else (-1.27 + j * 1.34)
		var y: float = _lift(x + 0.6, 0.0)
		var n: int = rng.randi_range(3, 8)
		for k in range(n):
			_pallet(x + rng.randf_range(-0.03, 0.03), y + k * 0.146, -0.4 + rng.randf_range(-0.03, 0.03), PALLET_WOOD[rng.randi() % PALLET_WOOD.size()], k == n - 1)
		tall = maxf(tall, n * 0.146)
	if rng.randf() < 0.5:                         # one stood against the pile's end
		var ex: float = 0.66 if piles == 1 else 1.33
		var wood: int = PALLET_WOOD[rng.randi() % PALLET_WOOD.size()]
		var keep := _xf
		_xf = keep * Transform3D(Basis(Vector3.BACK, deg_to_rad(104.0)), Vector3(ex + 0.45, _lift(ex + 0.45, 0.0) + 0.04, 0.0))
		_pallet(0.0, 0.0, -0.4, wood)
		_xf = keep
	_solid_here(Vector3(0.0, tall / 2.0, 0.0), Vector3(1.25 if piles == 1 else 2.6, maxf(0.3, tall), 0.85))

## a pallet with its load from (x, y, z): cardboard boxes in layers, crates, or sacks
func _loaded_pallet(x: float, y: float, z: float, rng: RandomNumberGenerator) -> void:
	_pallet(x, y, z, PALLET_WOOD[rng.randi() % PALLET_WOOD.size()])
	var top: float = y + 0.146
	var what := rng.randf()
	if what < 0.55:
		var layers: int = rng.randi_range(1, 3)
		for l in range(layers):
			var h: float = rng.randf_range(0.3, 0.36)
			for i in range(3):
				for j in range(2):
					if l == layers - 1 and layers > 1 and rng.randf() < 0.35:
						continue
					box(x + 0.02 + i * 0.39 + rng.randf_range(-0.01, 0.01), top, z + 0.02 + j * 0.39, 0.37, h, 0.37, CARD)
			top += h
	elif what < 0.8:
		for i in range(2):
			for j in range(2):
				_crate_stack(Vector3(x + 0.31 + i * 0.6, top, z + 0.2 + j * 0.4), rng, rng.randi_range(2, 4))
	else:
		for l in range(rng.randi_range(2, 3)):
			for i in range(2):
				ball(Vector3(x + 0.32 + i * 0.56 + (0.1 if l % 2 == 1 else 0.0), top + 0.11 + l * 0.2, z + 0.4), 0.34, [0xd8cdb4, 0xcfc4a8, 0xe2d8c0][rng.randi() % 3], 0.34, 8, 5)

## one to three of them in a row, the pallet truck by them now and then
func _pallet_loads(rng: RandomNumberGenerator) -> void:
	var n: int = rng.randi_range(1, 3)
	var x0: float = -float(n) * 0.68
	for k in range(n):
		var x: float = x0 + k * 1.36
		_loaded_pallet(x, _lift(x + 0.6, 0.0), -0.4, rng)
	if rng.randf() < 0.4:
		_pallet_truck(Vector3(-x0 + 0.5, _lift(-x0 + 0.5, 1.0), 0.95))
	_solid_here(Vector3(0.0, 0.6, 0.0), Vector3(float(n) * 1.36, 1.2, 0.85))

## a hand pallet truck at `root`: its two forks back along x from there, the pump and the handle at their root
func _pallet_truck(root: Vector3, turn := 0.0) -> void:
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3.UP, turn), root)
	for fz in [-0.2, 0.08]:
		box(-1.15, 0.05, fz, 1.15, 0.045, 0.16, TRUCK_RED)
	box(0.0, 0.04, -0.24, 0.18, 0.34, 0.52, TRUCK_RED)
	bar(Vector3(0.12, 0.36, 0.02), Vector3(0.42, 1.12, 0.02), 0.035, 0.035, DARK)
	bar(Vector3(0.42, 1.12, -0.15), Vector3(0.42, 1.12, 0.19), 0.035, 0.035, DARK)
	for wz in [-0.2, 0.14]:
		_lying(Vector3(0.1, 0.07, wz), Vector3.BACK, 0.07, 0.05, DARK, 8)
	_xf = keep

## boxes in a heap, some crates, cardboard folded flat, a bag or two
func _box_heap(rng: RandomNumberGenerator) -> void:
	for k in range(rng.randi_range(5, 9)):
		var x: float = rng.randf_range(-1.1, 0.7)
		var z: float = rng.randf_range(-0.7, 0.5)
		var y: float = _lift(x, z)
		var w: float = rng.randf_range(0.38, 0.6)
		var h: float = rng.randf_range(0.28, 0.42)
		box(x, y, z, w, h, w * 0.8, CARD)
		if rng.randf() < 0.45:
			box(x + 0.03, y + h, z + 0.02, w - 0.08, h * 0.85, w * 0.8 - 0.06, CARD)
	_crate_stack(Vector3(1.2, _lift(1.2, 0.0), -0.1), rng, rng.randi_range(2, 5))
	if rng.randf() < 0.6:
		_crate_stack(Vector3(1.2, _lift(1.2, 0.5), 0.42), rng, rng.randi_range(1, 4))
	for k in range(rng.randi_range(3, 6)):                # cardboard, folded flat in a pile
		box(-1.0 + rng.randf_range(-0.04, 0.04), _lift(-0.7, 1.0) + k * 0.022, 0.75, 0.9, 0.02, 0.6, CARD)
	for k in range(rng.randi_range(0, 2)):
		var bx: float = rng.randf_range(0.2, 0.9)
		ball(Vector3(bx, _lift(bx, 1.0) + 0.16, 0.95), rng.randf_range(0.2, 0.27), BAG, 0.7, 6, 4)
	_solid_here(Vector3(0.05, 0.4, -0.05), Vector3(2.6, 0.8, 1.3))

## A washing line from `a` to `b` (of the frame in hand), sagging, and what is hung on it: T-shirts, trousers, towels,
## socks, a sheet. Nothing of it is solid.
func _washing(a: Vector3, b: Vector3, rng: RandomNumberGenerator) -> void:
	var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var ln: float = flat.length()
	if ln < 1.2:
		return
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3.UP, atan2(-flat.z, flat.x)), a)         # (the line along x from here on, `a` at its start)
	var drop: float = b.y - a.y
	var sag: float = 0.035 * ln + 0.04
	var line_y := func(x: float) -> float:
		var u: float = x / ln
		return drop * u - sag * 4.0 * u * (1.0 - u)
	var parts := 6
	for k in range(parts):
		var x0: float = ln * float(k) / float(parts)
		var x1: float = ln * float(k + 1) / float(parts)
		bar(Vector3(x0, line_y.call(x0), 0.0), Vector3(x1, line_y.call(x1), 0.0), 0.012, 0.012, 0xe6e6e0)
	var x := 0.3
	while x < ln - 0.45:
		var r := rng.randf()
		var wide := 0.0
		var cols: Array = CLOTHES_F if rng.randf() < 0.5 else CLOTHES_M
		var col: int = cols[rng.randi() % cols.size()]
		if r < 0.3:                                   # a T-shirt, by its hem
			wide = 0.46
			var y: float = line_y.call(x + wide / 2.0)
			box(x, y - 0.56, -0.012, wide, 0.57, 0.024, col)
			for sx in [-0.13, wide]:
				box(x + sx, y - 0.56, -0.012, 0.13, 0.17, 0.024, col)
		elif r < 0.5:                                 # trousers, by the waist
			wide = 0.4
			var y2: float = line_y.call(x + wide / 2.0)
			box(x, y2 - 0.2, -0.012, wide, 0.21, 0.024, col)
			for lx in [0.0, 0.22]:
				box(x + lx, y2 - 0.88, -0.012, 0.18, 0.68, 0.024, col)
		elif r < 0.68:                                # a towel
			wide = 0.52
			var y3: float = line_y.call(x + wide / 2.0)
			box(x, y3 - 0.74, -0.014, wide, 0.75, 0.028, PASTEL[rng.randi() % PASTEL.size()])
		elif r < 0.84:                                # a pair of socks
			wide = 0.3
			var y4: float = line_y.call(x + wide / 2.0)
			for lx in [0.0, 0.18]:
				box(x + lx, y4 - 0.26, -0.01, 0.09, 0.27, 0.02, col)
				box(x + lx, y4 - 0.26, -0.01, 0.16, 0.08, 0.02, col)
		elif ln - x > 1.5:                            # a sheet
			wide = 1.05
			var y5: float = line_y.call(x + wide / 2.0)
			box(x, y5 - 0.95 + sag * 0.3, -0.014, wide, 0.95 - sag * 0.3, 0.028, [0xf4f2ea, 0xf3b8c8, 0xb8d8f0, 0xf4eaa8][rng.randi() % 4])
		else:
			wide = 0.2
			x += wide
			continue
		hung_n += 1
		x += wide + rng.randf_range(0.1, 0.32)
	_xf = keep
	lines_n += 1

## Washing lines between stalls: from a stall's back post to the nearest back post of the next stall of its row (not
## of the one it is a pair with: they stand together), at
## one gap in WASH_EVERY, behind where they sell (the user: "algún cable uniendo dos puestos con ropa tendida").
func _washing_lines(puestos: Array) -> void:
	var done := {}
	var nth := -1
	for s: Dictionary in puestos:
		nth += 1
		if nth % WASH_EVERY != 1 or TRAILERS.has(String(s["kind"])) or String(s.get("roof", "")) == "malla":
			continue
		var hw: float = float(s["w"]) / 2.0
		var d: float = float(s["d"])
		var mine := xf_of(s)
		var best := INF
		var from := Vector3.ZERO
		var to := Vector3.ZERO
		var other := ""
		for o: Dictionary in puestos:
			if String(o["id"]) == String(s["id"]) or String(o["id"]) == String(s.get("pareja", "")) or String(o.get("fila", "")) != String(s.get("fila", "")) or TRAILERS.has(String(o["kind"])) or String(o.get("roof", "")) == "malla" or done.has(String(o["id"])):
				continue
			var theirs := xf_of(o)
			var ohw: float = float(o["w"]) / 2.0
			for sx in [-1.0, 1.0]:
				for ox in [-1.0, 1.0]:
					var p0: Vector3 = mine * Vector3(sx * hw, 2.02, -d + 0.04)
					var p1: Vector3 = theirs * Vector3(ox * ohw, 2.02, -float(o["d"]) + 0.04)
					var gap: float = Vector2(p0.x, p0.z).distance_to(Vector2(p1.x, p1.z))
					if gap < best:
						best = gap
						from = p0
						to = p1
						other = String(o["id"])
		if best < 1.8 or best > 7.8:
			continue
		done[String(s["id"])] = true
		done[other] = true
		_xf = mine
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("tendido/" + String(s["id"]))
		var inv := mine.affine_inverse()
		_washing(inv * from, inv * to, rng)

# ---------------- what is dropped while it sells ----------------
## Scraps on the ground before each stall and at its sides: leaflets and paper, cardboard trodden flat, a plastic bag,
## a can, and by the food what falls from it. Nothing of it is solid.
func _scraps(s: Dictionary, rng: RandomNumberGenerator) -> void:
	var hw: float = float(s["w"]) / 2.0
	var food: bool = FOOD.has(String(s["kind"]))
	for i in range(rng.randi_range(5, 9)):
		var x: float = rng.randf_range(-hw - 1.8, hw + 1.8)
		var z: float = rng.randf_range(0.5, 3.2) if rng.randf() < 0.7 else rng.randf_range(-2.6, 0.3)
		if z < 0.45 and absf(x) < hw + 0.25:                    # (not through the table: at its sides)
			x = (1.0 if x >= 0.0 else -1.0) * (hw + rng.randf_range(0.3, 1.7))
		var keep := _xf
		_xf = _xf * Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, _rise(s, x, z) + 0.012, z))
		var r := rng.randf()
		if r < 0.3:
			box(-0.105, 0.0, -0.15, 0.21, 0.004, 0.3, [0xf4f2ea, 0xf4f2ea, 0xe8d24a, 0xe58fb0, 0x9ad0f0][rng.randi() % 5])      # a sheet, a leaflet
		elif r < 0.5:
			box(-0.25, 0.0, -0.2, 0.5, 0.012, 0.4, CARD)                 # cardboard trodden flat
		elif r < 0.66:
			ball(Vector3(0.0, 0.06, 0.0), 0.13, 0xf2f2f2, 0.5, 6, 4)       # a plastic bag
		elif r < 0.82 and food:
			if rng.randf() < 0.5:
				for k in range(3):
					ball(Vector3(k * 0.13, 0.04, rng.randf_range(-0.1, 0.1)), 0.05, [0xe8862a, 0xc23b2e, 0x6a9a3a][rng.randi() % 3], 0.8, 6, 4)
			else:
				box(-0.1, 0.0, -0.08, 0.2, 0.008, 0.16, 0x6a9a3a)          # a leaf of lettuce
				box(0.12, 0.0, 0.02, 0.15, 0.008, 0.12, 0x86b04a)
		elif r < 0.92:
			_lying(Vector3(0.0, 0.034, 0.0), Vector3.RIGHT, 0.033, 0.11, [0xc23b2e, 0x2f63b5, 0xc8ccd0][rng.randi() % 3], 6)      # a can
		else:
			ball(Vector3(0.0, 0.04, 0.0), 0.05, 0xf4f2ea, 0.8, 6, 4)       # a paper napkin, screwed up
		_xf = keep

# ---------------- before the stall is up ----------------
func _bundles(s: Dictionary, rng: RandomNumberGenerator) -> void:
	var w: float = float(s["w"])
	for i in range(5):                                # the tubes, in a bundle on the ground
		bar(Vector3(-w * 0.4, 0.05 + (i % 2) * 0.05, -0.6 - i * 0.06), Vector3(w * 0.25, 0.05 + (i % 2) * 0.05, -0.75 - i * 0.06), 0.045, 0.045, TUBE)
	box(-w * 0.3, 0.0, -1.7, 1.9, 0.12, 0.8, WOOD)     # the tables, folded flat
	box(-w * 0.3 + 0.1, 0.12, -1.66, 1.9, 0.1, 0.8, WOOD)
	box(w * 0.1, 0.0, -1.5, 0.9, 0.2, 0.6, int(TARPS.get(String(s.get("tarp", "azul")), 0x2f6fb5)))   # the tarp, folded
	for i in range(4):
		var bx: float = rng.randf_range(-w * 0.4, w * 0.4)
		box(bx, 0.0, rng.randf_range(-2.4, -1.0), 0.5, 0.36, 0.42, CARD)
		if rng.randf() < 0.5:
			box(bx + 0.03, 0.36, rng.randf_range(-2.3, -1.2), 0.46, 0.32, 0.4, CARD)

# ---------------- frame, tarp and table ----------------
func _frame(s: Dictionary) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var hw := w / 2.0
	var kind: String = String(s["kind"])
	if TRAILERS.has(kind):
		_trailer(kind)
		return
	if String(s.get("roof", "")) == "malla":          # under the square's blue frames: green netting on them, no frame of its own
		var top: float = float(s.get("top", 3.1))
		box(-hw - 0.2, top + 0.07, -d + 0.1, w + 0.4, 0.025, d + 0.5, TARPS["malla"])
		box(-hw - 0.2, top - 0.5, -d + 0.1, w + 0.4, 0.57, 0.02, TARPS["malla"])            # ...hanging down the back
	else:
		var tarp: int = int(TARPS.get(String(s.get("tarp", "azul")), 0x2f6fb5))
		var hf := 2.45
		var hb := 2.15
		for sx in [-hw, hw]:
			box(sx - 0.02, -0.08, 0.38, 0.04, hf + 0.08, 0.04, TUBE)
			box(sx - 0.02, -0.08, -d + 0.02, 0.04, hb + 0.08, 0.04, TUBE)
			bar(Vector3(sx, hf, 0.4), Vector3(sx, hb, -d + 0.04), 0.04, 0.04, TUBE)
		bar(Vector3(-hw, hf, 0.4), Vector3(hw, hf, 0.4), 0.04, 0.04, TUBE)
		bar(Vector3(-hw, hb, -d + 0.04), Vector3(hw, hb, -d + 0.04), 0.04, 0.04, TUBE)
		# the tarp, sloping back, a hand over the frame all round, and its skirt at the front
		var a := Vector3(0.0, hf + 0.035, 0.55)
		var b := Vector3(0.0, hb + 0.035, -d - 0.1)
		bar(a, b, w + 0.3, 0.025, tarp)
		box(-hw - 0.15, hf - 0.2, 0.545, w + 0.3, 0.24, 0.02, tarp)
		if bool(s.get("back", false)):                 # a tarp down the back, behind the rails
			box(-hw, 0.25, -d + 0.0, w, hb - 0.3, 0.02, tarp)
	_table(-hw + 0.15, hw - 0.15, 0.0, -0.95, kind in ["bisuteria", "gafas", "merceria"])
	_solid_here(Vector3(0.0, 0.45, -0.475), Vector3(w - 0.3, 0.9, 0.95))

## a trestle table from x0 to x1, its front at z0 and its back at z1 (z1 < z0); `cloth`: a dark cloth down its front
func _table(x0: float, x1: float, z0: float, z1: float, cloth := false) -> void:
	box(x0, 0.78, z1, x1 - x0, 0.04, z0 - z1, WOOD)
	var n: int = maxi(2, int(round((x1 - x0) / 1.9)) + 1)
	for i in range(n):
		var x: float = lerpf(x0 + 0.2, x1 - 0.2, float(i) / float(n - 1))
		bar(Vector3(x, 0.78, z0 - 0.12), Vector3(x, -0.06, z0 + 0.06), 0.05, 0.04, WOOD)
		bar(Vector3(x, 0.78, z1 + 0.12), Vector3(x, -0.06, z1 - 0.06), 0.05, 0.04, WOOD)
		bar(Vector3(x, 0.32, z0 - 0.03), Vector3(x, 0.32, z1 + 0.03), 0.04, 0.03, WOOD)
	if cloth:
		box(x0 - 0.02, 0.1, z0 + 0.005, x1 - x0 + 0.04, 0.73, 0.015, 0x2a2440)
		box(x0 - 0.02, 0.82, z1, x1 - x0 + 0.04, 0.012, z0 - z1 + 0.02, 0x2a2440)

## a trailer (churros, ice cream, sandwiches, roast chickens): white, its hatch open to the customers, a stripe in its
## colour and its board on the roof
func _trailer(kind: String) -> void:
	var look: Array = TRAILER[kind]
	box(-2.0, 0.45, -2.1, 4.0, 1.95, 2.0, WHITE)
	box(-2.02, 0.75, -0.105, 4.04, 0.2, 0.012, int(look[0]))
	box(-1.6, 1.25, -0.115, 3.2, 0.85, 0.03, 0x33302c)                 # the hatch, dark inside
	box(-1.7, 1.2, -0.12, 3.4, 0.05, 0.4, 0xc8ccd0)                    # its counter
	bar(Vector3(-1.7, 2.12, -0.1), Vector3(-1.7, 2.5, 0.75), 0.03, 0.03, TUBE)
	bar(Vector3(1.7, 2.12, -0.1), Vector3(1.7, 2.5, 0.75), 0.03, 0.03, TUBE)
	bar(Vector3(0.0, 2.13, -0.1), Vector3(0.0, 2.52, 0.8), 3.5, 0.03, int(look[0]))       # the flap, up
	for wx in [-1.2, 1.2]:
		box(wx - 0.3, 0.0, -1.95, 0.6, 0.6, 0.18, DARK)
		box(wx - 0.3, 0.0, -0.33, 0.6, 0.6, 0.18, DARK)
	box(-0.04, 0.0, -1.1, 0.08, 0.45, 0.08, DARK)
	bar(Vector3(-2.0, 0.5, -1.1), Vector3(-3.0, 0.4, -1.1), 0.06, 0.06, DARK)          # the drawbar
	box(-1.5, 2.4, -1.4, 3.0, 0.5, 0.06, int(look[1]))
	_text(String(look[3]), Vector3(0.0, 2.65, -1.335), 110 if String(look[3]).length() <= 8 else 76, int(look[2]), 0.0038)
	labels += 1
	_solid_here(Vector3(0.0, 1.2, -1.1), Vector3(4.0, 2.4, 2.0))

# ---------------- what is sold ----------------
func _goods(s: Dictionary, rng: RandomNumberGenerator) -> void:
	var w: float = float(s["w"])
	var d: float = float(s["d"])
	var hw := w / 2.0 - 0.3
	var pr: int = int(s.get("precio", 0))      # (what the stall charges for what it sells, if it sells: mercao.gd)
	match String(s["kind"]):
		"ropa_h":
			_rail(-hw, hw, 2.05, -d + 0.35, CLOTHES_M, rng)
			_heaps(-hw, hw, CLOTHES_M, rng, 5)
			_card("DESDE %d €" % pr if pr > 0 else "OFERTAS", -hw + 0.5)
			_card("CAMISAS", hw - 0.7)
		"ropa_m":
			_rail(-hw, hw, 2.05, -d + 0.35, CLOTHES_F, rng)
			_heaps(-hw, hw, CLOTHES_F, rng, 6)
			_card("DESDE %d €" % pr if pr > 0 else "OFERTAS", hw - 0.5)
			_card("REBAJAS", -hw + 0.7)
		"bragas":
			_rail(-hw, hw, 2.05, -d + 0.35, PASTEL, rng, true)
			_heaps(-hw, hw, PASTEL, rng, 7, 0.16)
			_card("4 x 5 €", 0.0)
			_card("2 x 3 €", -hw + 0.5)
		"zapatos":
			_shoes(-hw, hw, rng)
			_card("DESDE %d €" % pr if pr > 0 else "ZAPATOS", hw - 0.6)
		"cinturones":
			_belts(-hw, hw, d, rng)
			_card("1/2 PRECIO", 0.0)
		"gafas":
			_glasses(-hw, hw, rng)
			_card("ORIGINALES", -hw + 0.7)
		"alfombras":
			_carpets(-hw, hw, d, rng)
		"bisuteria":
			_jewels(-hw, hw, rng)
			_card("ORO 18 K", hw - 0.6)
		"fruta":
			_crates(-hw, hw, [[0xe8862a, 0xf0a030], [0xf2b25a, 0xe8963a], [0xc23b2e, 0xd8493a], [0xd8c83a, 0xe2d24a], [0x6a9a3a, 0x86b04a]], rng)
			_card("MALACATONES", -hw + 0.9)
			_card("BOLSA %d €" % pr if pr > 0 else "1 € KILO", hw - 0.8)
		"verdura":
			_crates(-hw, hw, [[0xc23b2e, 0xd8493a], [0x4f8a3a, 0x6aa84a], [0x3a6a2a, 0x5a8a3a], [0xe2d8b8, 0xf0e8d0], [0x7a3a8a, 0x5a2a6a]], rng)
			_card("DE LA HUERTA", 0.0)
		"bacalao":
			_cod(-hw, hw, rng)
			_card("BACALAO", -hw + 0.7)
		"vino":
			_wine(-hw, hw, d, rng)
			_card("A GRANEL", 0.0)
		"merceria":
			_haberdashery(-hw, hw, rng)
		"animales":
			_pets(-hw, hw, d, rng)
			_card("PIENSOS", hw - 0.7)
		"helados":
			for i in range(7):                        # cones in their stand on the counter
				drum(Vector3(-1.25 + i * 0.17, 1.25, 0.12), 0.012, 0.045, 0.15, 0xd9a55a, 6)
				ball(Vector3(-1.25 + i * 0.17, 1.44, 0.12), 0.052, [0xf3b8c8, 0xf4eaa8, 0x8a5a3a, 0xc8e8c0][i % 4], 1.0, 6, 4)
			for i in range(3):                        # ...and the tubs, their lids off
				drum(Vector3(0.5 + i * 0.4, 1.25, 0.08), 0.15, 0.15, 0.1, 0xc8ccd0, 10)
				drum(Vector3(0.5 + i * 0.4, 1.35, 0.08), 0.13, 0.13, 0.012, [0xf3b8c8, 0x8a5a3a, 0xf4eaa8][i], 10)
			_card("CONO %d €" % pr if pr > 0 else "HELADO", -1.3)
		"bocadillos":
			for i in range(5):                        # loaves on the counter, and the sauces
				box(-1.3 + i * 0.32, 1.25, 0.0, 0.26, 0.075, 0.1, 0xd9a55a)
				box(-1.28 + i * 0.32, 1.3, 0.02, 0.22, 0.02, 0.06, [0xb23a3a, 0x8a5a3a, 0xc44a3a][i % 3])
			for i in range(3):
				drum(Vector3(0.7 + i * 0.16, 1.25, 0.1), 0.035, 0.03, 0.17, [0xc23b2e, 0xe2b93b, 0xeeeeea][i], 6)
			_card("BOCATA %d €" % pr if pr > 0 else "BOCATAS", -1.2)
		"pollos":
			for row in range(2):                      # the spits, a row of chickens on each
				var sy: float = 1.52 + row * 0.3
				bar(Vector3(-1.5, sy, 0.0), Vector3(1.5, sy, 0.0), 0.02, 0.02, TUBE)
				for i in range(7):
					ball(Vector3(-1.2 + i * 0.4, sy, 0.0), 0.12, [0xb8742a, 0xa8641f, 0xc8843a][(i + row) % 3], 0.8, 6, 4)
			_card("POLLO %d €" % pr if pr > 0 else "POLLOS", -1.2)
		"telas":
			_cloth(-hw, hw, d, rng)
			_card("METRO 2 €", 0.0)
		"ropa_nino":
			_rail(-hw, hw, 2.05, -d + 0.35, KIDS, rng, true)
			_heaps(-hw, hw, KIDS, rng, 6, 0.15)
			_card("NIÑOS 3 €", hw - 0.7)
		"calcetines":
			bar(Vector3(-hw, 2.05, -d + 0.35), Vector3(hw, 2.05, -d + 0.35), 0.035, 0.035, TUBE)
			var sx := -hw + 0.15
			while sx < hw - 0.1:                      # pairs hung in a row, heaps of them on the table
				var sc: int = (CLOTHES_M + PASTEL)[rng.randi() % (CLOTHES_M.size() + PASTEL.size())]
				box(sx - 0.04, 1.62, -d + 0.33, 0.08, 0.4, 0.03, sc)
				box(sx - 0.04, 1.62, -d + 0.36, 0.17, 0.08, 0.03, sc)
				sx += 0.2
			_heaps(-hw, hw, CLOTHES_M + PASTEL, rng, 9, 0.13)
			_card("3 PARES 2 €", 0.0)
		"mantas":
			_blankets(-hw, hw, d, rng)
			_card("MANTAS", hw - 0.6)
		"menaje":
			_pots(-hw, hw, rng)
			_card("MENAJE", -hw + 0.6)
		"quesos":
			_cheese(-hw, hw, d, rng)
			_card("MANCHEGO", -hw + 0.7)
			_card("CUÑA %d €" % pr if pr > 0 else "QUESO", hw - 0.7)
		"frutos_secos":
			_sacks(-hw, hw, rng)
			_card("PIPAS", -hw + 0.5)
			_card("BOLSA %d €" % pr if pr > 0 else "QUICOS", hw - 0.7)
		"especias":
			_spices(-hw, hw, rng)
			_card("ESPECIAS", 0.0)
		"flores":
			_plants(-hw, hw, rng)
			_card("GERANIOS", hw - 0.7)
		"melones":
			_melons(-hw, hw, rng)
			_card("MELONES", -hw + 0.7)
			_card("MELÓN %d €" % pr if pr > 0 else "SANDÍAS", hw - 0.7)
		"dulces":
			_pastries(-hw, hw, rng)
			_card("TORTAS", -hw + 0.6)
			_card("BOLSA %d €" % pr if pr > 0 else "ROSQUILLAS", hw - 0.7)
		"aceitunas":
			_olives(-hw, hw, rng)
			_card("ACEITUNAS", -hw + 0.7)
			_card("TARRINA %d €" % pr if pr > 0 else "ALIÑÁS", hw - 0.75)
		"juguetes":
			_toys(-hw, hw, d, rng)
			_card("JUGUETES", 0.0)
		"bolsos":
			_bags(-hw, hw, d, rng)
			_card("BOLSOS", hw - 0.6)
		"churros":
			_card("RACIÓN %d €" % pr if pr > 0 else "PORRAS", -1.2)
			for i in range(5):                        # a rack of them on the counter, and paper cones
				bar(Vector3(-1.2 + i * 0.12, 1.3, 0.05), Vector3(-1.15 + i * 0.12, 1.3, 0.25), 0.05, 0.05, 0xd9a55a)
			for i in range(3):
				drum(Vector3(0.6 + i * 0.22, 1.25, 0.1), 0.03, 0.07, 0.2, WHITE, 6)

## a card written by hand, standing at the table's front
func _card(text: String, x: float) -> void:
	var wd: float = clampf(0.09 * text.length() + 0.14, 0.4, 1.1)
	box(x - wd / 2.0, 0.83, -0.1, wd, 0.3, 0.015, 0xf2ead2)
	var l := _text(text, Vector3(x, 0.98, -0.083), 64, 0x1f2a6a, 0.0028)
	l.visibility_range_end = 38.0
	labels += 1

## garments on a rail from x0 to x1 at height y; `sets`: pyjamas, a top and its trousers
func _rail(x0: float, x1: float, y: float, z: float, cols: Array, rng: RandomNumberGenerator, sets := false) -> void:
	bar(Vector3(x0, y, z), Vector3(x1, y, z), 0.035, 0.035, TUBE)
	var x := x0 + 0.3
	while x < x1 - 0.25:
		var c: int = cols[rng.randi() % cols.size()]
		var gw: float = rng.randf_range(0.34, 0.46)
		var gh: float = rng.randf_range(0.5, 0.72)
		box(x - gw / 2.0, y - 0.07 - gh, z - 0.035, gw, gh, 0.07, c)
		box(x - gw / 2.0 - 0.1, y - 0.07 - 0.26, z - 0.03, 0.1, 0.24, 0.06, c)
		box(x + gw / 2.0, y - 0.07 - 0.26, z - 0.03, 0.1, 0.24, 0.06, c)
		if sets:
			box(x - gw / 2.0 + 0.02, y - 0.1 - gh - 0.5, z - 0.03, gw * 0.42, 0.5, 0.06, c)
			box(x + gw * 0.08, y - 0.1 - gh - 0.5, z - 0.03, gw * 0.42, 0.5, 0.06, c)
		x += gw + rng.randf_range(0.2, 0.32)

## heaps of clothes on the table
func _heaps(x0: float, x1: float, cols: Array, rng: RandomNumberGenerator, n: int, r := 0.22) -> void:
	for i in range(n):
		var x: float = lerpf(x0 + 0.3, x1 - 0.3, (float(i) + 0.5) / float(n))
		for k in range(4):
			var c: int = cols[rng.randi() % cols.size()]
			ball(Vector3(x + rng.randf_range(-0.22, 0.22), 0.86 + k * 0.035, rng.randf_range(-0.8, -0.3)), r * rng.randf_range(0.8, 1.25), c, 0.38, 7, 4)

func _shoes(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.2
	while x < x1 - 0.2:                               # boxes in piles at the back of the table, a pair on each pile and pairs in front
		var n: int = rng.randi_range(1, 4)
		for k in range(n):
			box(x - 0.16, 0.82 + k * 0.12, -0.9, 0.32, 0.115, 0.2, [0xb08a5a, 0x2a2c33, 0xd8d4c8, 0xa83232][rng.randi() % 4])
		var c: int = LEATHER[rng.randi() % LEATHER.size()]
		for sx in [-0.07, 0.07]:
			box(x + sx - 0.045, 0.82 + n * 0.12, -0.88, 0.09, 0.07, 0.24, c)
			box(x + sx - 0.045, 0.82, -0.5 + rng.randf_range(0.0, 0.2), 0.09, 0.07, 0.24, LEATHER[rng.randi() % LEATHER.size()])
		x += 0.42

func _belts(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	bar(Vector3(x0, 2.05, -d + 0.35), Vector3(x1, 2.05, -d + 0.35), 0.035, 0.035, TUBE)
	var x := x0 + 0.12
	while x < x1 - 0.1:                               # belts hanging in a row, bags among them
		if rng.randf() < 0.22:
			var c: int = LEATHER[rng.randi() % LEATHER.size()]
			box(x - 0.17, 1.42, -d + 0.28, 0.34, 0.3, 0.14, c)
			box(x - 0.1, 1.72, -d + 0.34, 0.2, 0.3, 0.02, c)
			x += 0.42
		else:
			box(x - 0.022, 2.0 - rng.randf_range(0.95, 1.15), -d + 0.34, 0.044, 1.1, 0.012, LEATHER[rng.randi() % LEATHER.size()])
			box(x - 0.03, 1.97, -d + 0.335, 0.06, 0.06, 0.022, 0xc8a84a)
			x += 0.11
	for i in range(7):                                # and bags and rolled belts on the table
		var bx: float = lerpf(x0 + 0.3, x1 - 0.3, float(i) / 6.0)
		if i % 2 == 0:
			box(bx - 0.18, 0.82, -0.75, 0.36, 0.26, 0.16, LEATHER[rng.randi() % LEATHER.size()])
		else:
			drum(Vector3(bx, 0.82, -0.5), 0.09, 0.09, 0.045, LEATHER[rng.randi() % LEATHER.size()], 8)
			drum(Vector3(bx + 0.2, 0.82, -0.62), 0.08, 0.08, 0.045, LEATHER[rng.randi() % LEATHER.size()], 8)

func _glasses(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	for px in [x0 + 0.6, x1 - 0.6]:                   # two boards of them, leaning back
		box(px - 0.5, 0.83, -0.86, 1.0, 0.95, 0.04, 0xf2f0ea)
		for r in range(5):
			for c in range(5):
				var gx: float = px - 0.4 + c * 0.2
				var gy: float = 0.93 + r * 0.17
				var gc: int = [0x15161a, 0x3a2a1e, 0x7a2a2a, 0xc8a84a][rng.randi() % 4]
				box(gx - 0.075, gy, -0.815, 0.065, 0.045, 0.012, gc)
				box(gx + 0.01, gy, -0.815, 0.065, 0.045, 0.012, gc)
	for i in range(10):
		var gx: float = lerpf(x0 + 0.2, x1 - 0.2, float(i) / 9.0)
		box(gx - 0.07, 0.835, -0.4, 0.14, 0.03, 0.05, 0x15161a)

func _carpets(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	bar(Vector3(x0, 2.1, -d + 0.3), Vector3(x1, 2.1, -d + 0.3), 0.04, 0.04, TUBE)
	var x := x0
	while x < x1 - 0.8:                               # hung at the back, each with its border and its stripe
		var cw: float = rng.randf_range(0.9, 1.25)
		var c: int = CARPET[rng.randi() % CARPET.size()]
		box(x, 0.5, -d + 0.27, cw, 1.6, 0.03, c)
		box(x + 0.1, 0.62, -d + 0.302, cw - 0.2, 1.36, 0.006, CARPET[rng.randi() % CARPET.size()])
		box(x + 0.26, 0.9, -d + 0.31, cw - 0.52, 0.8, 0.006, 0xe6d8a8)
		x += cw + 0.06
	for i in range(6):                                # rolled, on the table and stood against it
		var c: int = CARPET[rng.randi() % CARPET.size()]
		_lying(Vector3(x0 + 0.2, 0.92 + (i % 2) * 0.17, -0.3 - (i / 2) * 0.22), Vector3.RIGHT, 0.1, 1.7, c, 8)
	for i in range(4):
		drum(Vector3(x1 - 0.25 - i * 0.24, 0.0, 0.25), 0.1, 0.1, rng.randf_range(1.2, 1.6), CARPET[rng.randi() % CARPET.size()], 8)
	for i in range(5):                                # babuchas, in pairs
		var c: int = [0xe2b93b, 0xc44a3a, 0xeeeeea, 0x2a6a4a][rng.randi() % 4]
		for sx in [-0.06, 0.06]:
			box(0.3 + i * 0.3 + sx - 0.04, 0.82, -0.6, 0.08, 0.05, 0.22, c)

func _jewels(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	for i in range(3):                                # black busts with their necklaces, trays of dots of gold and silver
		var bx: float = lerpf(x0 + 0.4, x1 - 0.4, float(i) / 2.0)
		drum(Vector3(bx, 0.835, -0.75), 0.11, 0.07, 0.3, 0x15161a, 8)
		drum(Vector3(bx, 1.02, -0.75), 0.085, 0.1, 0.012, 0xe6b422, 8)
	var x := x0 + 0.2
	while x < x1 - 0.2:
		box(x - 0.16, 0.835, -0.55, 0.32, 0.02, 0.4, 0x15161a)
		for r in range(4):
			for c in range(4):
				ball(Vector3(x - 0.11 + c * 0.075, 0.862, -0.5 + r * 0.09), 0.014, 0xe6b422 if rng.randf() < 0.6 else 0xd8dde2, 1.0, 5, 3)
		x += 0.42

## rows of crates leaning to the customers, each with its fruit: `kinds` [crate fill, fruit on top]
func _crates(x0: float, x1: float, kinds: Array, rng: RandomNumberGenerator) -> void:
	var x := x0
	var i := 0
	while x < x1 - 0.5:
		for row in range(2):
			var k: Array = kinds[(i + row * 2) % kinds.size()]
			var z: float = -0.12 - row * 0.44
			var y: float = 0.82 + row * 0.1
			box(x, y, z - 0.38, 0.56, 0.2, 0.38, [0x3a6ab0, 0x2f8a55, 0xc23b2e, 0x23252a][rng.randi() % 4])
			box(x + 0.03, y + 0.2, z - 0.35, 0.5, 0.03, 0.32, int(k[0]))
			for b in range(5):
				ball(Vector3(x + 0.1 + (b % 3) * 0.17 + rng.randf_range(-0.02, 0.02), y + 0.26, z - 0.27 + (b / 3) * 0.16), 0.075, int(k[1]), 0.9, 6, 4)
		x += 0.6
		i += 1
	# crates stacked on the ground at one end, and the scales
	for k in range(3):
		box(x0 - 0.1, k * 0.21, 0.1, 0.56, 0.2, 0.38, [0x3a6ab0, 0x2f8a55, 0xc23b2e][k % 3])
	box(x1 - 0.5, 0.82, -0.9, 0.34, 0.1, 0.3, 0xc8ccd0)
	drum(Vector3(x1 - 0.33, 0.92, -0.75), 0.17, 0.2, 0.05, 0xc8ccd0, 10)

func _cod(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0
	var i := 0
	while x < x1 - 0.6:
		if i % 3 == 2:                                # tubs of olives and pickles, green and black
			for z in [-0.3, -0.68]:
				drum(Vector3(x + 0.3, 0.82, z), 0.17, 0.19, 0.24, 0xeeeeea, 10)
				drum(Vector3(x + 0.3, 1.06, z), 0.16, 0.16, 0.012, [0x5a6a2a, 0x2a2a22, 0x8a8a3a, 0xb04a3a][rng.randi() % 4], 10)
		else:                                         # white boxes of salt cod, the slabs standing out
			box(x + 0.02, 0.82, -0.9, 0.62, 0.22, 0.8, CORK)
			for k in range(6):
				ball(Vector3(x + 0.16 + (k % 2) * 0.3 + rng.randf_range(-0.05, 0.05), 1.05, -0.8 + (k / 2) * 0.28), 0.17, [0xe6dfc8, 0xd8cfb4, 0xf0ead8][rng.randi() % 3], 0.3, 6, 4)
		x += 0.68
		i += 1

func _wine(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	for i in range(2):                                # two casks lying on their stands behind the table
		var bx: float = lerpf(x0 + 0.7, x1 - 0.7, float(i))
		box(bx - 0.4, 0.0, -d + 0.4, 0.8, 0.5, 0.7, WOOD)
		_lying(Vector3(bx, 0.93, -d + 0.35), Vector3.BACK, 0.4, 0.95, 0x6b4a32, 12)
		_lying(Vector3(bx, 0.93, -d + 0.52), Vector3.BACK, 0.415, 0.05, 0x3a3a3e, 12)
		_lying(Vector3(bx, 0.93, -d + 1.08), Vector3.BACK, 0.415, 0.05, 0x3a3a3e, 12)
		drum(Vector3(bx, 0.6, -d + 1.3), 0.03, 0.03, 0.12, 0xc8a84a, 6)
	var x := x0 + 0.15
	while x < x1 - 0.1:                               # garrafas, bottles and bricks on the table
		var r := rng.randf()
		if r < 0.35:
			drum(Vector3(x, 0.82, -0.6), 0.13, 0.13, 0.3, 0x3a5a2a, 8)
			drum(Vector3(x, 1.12, -0.6), 0.04, 0.04, 0.1, 0x3a5a2a, 6)
		elif r < 0.7:
			for k in range(2):
				drum(Vector3(x - 0.05 + k * 0.11, 0.82, -0.4 - k * 0.2), 0.04, 0.04, 0.24, 0x2a3a22, 6)
				drum(Vector3(x - 0.05 + k * 0.11, 1.06, -0.4 - k * 0.2), 0.016, 0.016, 0.08, 0x2a3a22, 5)
		else:
			for k in range(3):
				box(x - 0.05, 0.82, -0.35 - k * 0.14, 0.1, 0.2, 0.07, 0xb23a3a)
		x += 0.34

func _haberdashery(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.15
	while x < x1 - 0.15:                              # trays of reels of thread of every colour, ribbons, scissors
		box(x - 0.14, 0.835, -0.85, 0.3, 0.03, 0.75, 0xd8d4c8)
		for r in range(6):
			for c in range(3):
				drum(Vector3(x - 0.07 + c * 0.085, 0.865, -0.78 + r * 0.115), 0.03, 0.03, 0.06, THREADS[rng.randi() % THREADS.size()], 6)
		x += 0.36

func _pets(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	for i in range(5):                                # sacks of feed on the ground, stood against the table
		var c: int = [0xd8c8a0, 0xc8a84a, 0xb04a3a, 0x4a78c4][rng.randi() % 4]
		box(x0 + i * 0.5, 0.0, 0.06, 0.44, 0.7, 0.24, c)
		box(x0 + i * 0.5 + 0.08, 0.3, 0.3, 0.28, 0.2, 0.006, 0xf2ead2)
	for i in range(4):                                # cages on the table, a bird in each
		var cx: float = lerpf(x0 + 0.4, x1 - 0.4, float(i) / 3.0)
		box(cx - 0.2, 0.82, -0.8, 0.4, 0.03, 0.34, 0xc8ccd0)
		box(cx - 0.2, 1.24, -0.8, 0.4, 0.02, 0.34, 0xc8ccd0)
		for k in range(5):
			box(cx - 0.2 + k * 0.095, 0.85, -0.47, 0.012, 0.39, 0.012, 0xc8ccd0)
			box(cx - 0.2 + k * 0.095, 0.85, -0.8, 0.012, 0.39, 0.012, 0xc8ccd0)
		ball(Vector3(cx + rng.randf_range(-0.08, 0.08), 0.98, -0.63), 0.05, [0xe2d24a, 0x5aa84a, 0x4a78c4, 0xe8862a][rng.randi() % 4], 1.0, 6, 4)
	for i in range(6):
		box(x0 + 0.2 + i * 0.3, 0.82, -0.35, 0.2, 0.26, 0.14, [0xc44a3a, 0x4a78c4, 0xe2b93b][i % 3])      # boxes of biscuits

## bolts of cloth: lying in a pile on the table, stood at one end, lengths hung at the back
func _cloth(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	var cols: Array = CLOTHES_F + PASTEL
	for layer in range(3):
		for k in range(4 - layer):
			_lying(Vector3(x0 + 0.1, 0.9 + layer * 0.14, -0.22 - k * 0.17 - layer * 0.085), Vector3.RIGHT, 0.075, x1 - x0 - 1.0, cols[rng.randi() % cols.size()], 8)
	for i in range(4):
		drum(Vector3(x1 - 0.15 - i * 0.19, 0.82, -0.5 - (i % 2) * 0.2), 0.07, 0.07, rng.randf_range(0.7, 1.0), cols[rng.randi() % cols.size()], 8)
	bar(Vector3(x0, 2.1, -d + 0.3), Vector3(x1, 2.1, -d + 0.3), 0.04, 0.04, TUBE)
	var x := x0
	while x < x1 - 0.7:
		var cw: float = rng.randf_range(0.7, 1.0)
		box(x, 0.55, -d + 0.27, cw, 1.55, 0.03, cols[rng.randi() % cols.size()])
		x += cw + 0.05

## blankets: folded in stacks on the table, three hung at the back with their stripes
func _blankets(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	var cols: Array = [0x8a5a3a, 0x6b4a32, 0x9a2a2a, 0x2a4a8a, 0xd8c8a0, 0x4a4f57]
	bar(Vector3(x0, 2.1, -d + 0.3), Vector3(x1, 2.1, -d + 0.3), 0.04, 0.04, TUBE)
	for i in range(3):
		var bx: float = lerpf(x0, x1 - 1.15, float(i) / 2.0)
		var c: int = cols[rng.randi() % cols.size()]
		box(bx, 0.6, -d + 0.27, 1.1, 1.5, 0.04, c)
		for k in range(3):
			box(bx, 0.8 + k * 0.42, -d + 0.312, 1.1, 0.1, 0.006, 0xe6d8a8)
	var x := x0 + 0.35
	while x < x1 - 0.3:
		for k in range(rng.randi_range(3, 7)):
			box(x - 0.29, 0.82 + k * 0.09, -0.85, 0.58, 0.085, 0.62, cols[rng.randi() % cols.size()])
		x += 0.68

## pots and pans on the table, plastic basins and buckets stacked on the ground before it
func _pots(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.2
	var i := 0
	while x < x1 - 0.15:
		if i % 2 == 0:                                # a pot with its lid
			var c: int = [0xc8ccd0, 0xb23a3a, 0x2f6fb5, 0x23252a][rng.randi() % 4]
			drum(Vector3(x, 0.82, -0.68), 0.14, 0.15, 0.17, c, 10)
			drum(Vector3(x, 0.99, -0.68), 0.155, 0.12, 0.03, c, 10)
			drum(Vector3(x, 1.02, -0.68), 0.025, 0.025, 0.035, DARK, 6)
		else:                                         # a pan, its handle to the customers
			drum(Vector3(x, 0.82, -0.7), 0.13, 0.15, 0.04, DARK, 10)
			bar(Vector3(x, 0.85, -0.56), Vector3(x, 0.87, -0.3), 0.035, 0.02, DARK)
		drum(Vector3(x, 0.82, -0.28), 0.08, 0.1, 0.1, [0xe2b93b, 0xc44a3a, 0x3f8a55, 0x2f6fb5][rng.randi() % 4], 8)      # beakers and bowls in front
		x += 0.4
		i += 1
	for i2 in range(3):
		var bx: float = lerpf(x0 + 0.3, x1 - 0.3, float(i2) / 2.0)
		var c2: int = [0xc44a3a, 0x2f6fb5, 0xe2b93b, 0x3f8a55][rng.randi() % 4]
		for k in range(3):
			drum(Vector3(bx, k * 0.07, 0.3), 0.19, 0.27, 0.2, c2 if k % 2 == 0 else 0xeeeeea, 10)

## cheeses on the table, whole and in stacks, and the sausages hung at the back
func _cheese(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	bar(Vector3(x0, 2.0, -d + 0.35), Vector3(x1, 2.0, -d + 0.35), 0.035, 0.035, TUBE)
	var x := x0 + 0.1
	while x < x1 - 0.05:
		var ln: float = rng.randf_range(0.35, 0.6)
		box(x - 0.025, 2.0 - ln, -d + 0.33, 0.05, ln, 0.05, [0x8a2f2f, 0x6b2a22, 0xa83232, 0x5a2a1e][rng.randi() % 4])
		x += 0.13
	x = x0 + 0.2
	while x < x1 - 0.15:
		for row in range(2):
			var n: int = rng.randi_range(1, 3)
			for k in range(n):
				drum(Vector3(x, 0.82 + k * 0.105, -0.3 - row * 0.4), 0.16, 0.16, 0.1, [0xe2c268, 0xd8b050, 0x5a4630, 0xf0dfa0][rng.randi() % 4], 10)
		x += 0.4

## open sacks of seeds and nuts, two rows of them
func _sacks(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var fills: Array = [0x8a5a2a, 0xd8c8a0, 0x3a2a1e, 0xe8862a, 0xc23b2e, 0x6a9a3a, 0xf0e0c0]
	var x := x0 + 0.2
	while x < x1 - 0.15:
		for z in [-0.27, -0.68]:
			drum(Vector3(x, 0.82, z), 0.15, 0.175, 0.2, 0xc8a878, 8)
			drum(Vector3(x, 1.02, z), 0.16, 0.16, 0.015, fills[rng.randi() % fills.size()], 8)
		x += 0.38

## bowls with a cone of spice in each
func _spices(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var cols: Array = [0xc23b2e, 0xe2b93b, 0xe8862a, 0x6a8a3a, 0x7a4a2a, 0xd8493a, 0xc8a04a]
	var x := x0 + 0.2
	while x < x1 - 0.15:
		for z in [-0.27, -0.68]:
			drum(Vector3(x, 0.835, z), 0.13, 0.16, 0.07, 0xd8d4c8, 10)
			drum(Vector3(x, 0.9, z), 0.14, 0.012, 0.2, cols[rng.randi() % cols.size()], 10)
		x += 0.38
	for i in range(4):                                # boxes of tea at one end
		box(x1 - 0.3, 0.835 + i * 0.07, -0.95, 0.24, 0.065, 0.16, [0x2a6a4a, 0xc8a04a][i % 2])

## plants in their pots: on the table, and the big ones on the ground before it
func _plants(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var blooms: Array = [0xd9457a, 0xc23b2e, 0xf0b8c8, 0xeeeeea, 0xe8862a]
	var x := x0 + 0.18
	while x < x1 - 0.12:
		for z in [-0.25, -0.65]:
			drum(Vector3(x, 0.82, z), 0.07, 0.095, 0.13, 0xb86a42, 8)
			ball(Vector3(x, 1.04, z), 0.13, [0x3f8a55, 0x4f9a4a, 0x2f6b3f][rng.randi() % 3], 0.85, 6, 4)
			var bc: int = blooms[rng.randi() % blooms.size()]
			for k in range(3):
				ball(Vector3(x + rng.randf_range(-0.08, 0.08), 1.13 + rng.randf_range(0.0, 0.05), z + rng.randf_range(-0.08, 0.08)), 0.04, bc, 1.0, 5, 3)
		x += 0.33
	for i in range(4):
		var gx: float = lerpf(x0 + 0.3, x1 - 0.3, float(i) / 3.0)
		drum(Vector3(gx, 0.0, 0.32), 0.13, 0.17, 0.24, 0xb86a42, 8)
		ball(Vector3(gx, 0.55, 0.32), 0.27, [0x3f8a55, 0x2f6b3f][i % 2], 1.2, 6, 4)

## melons and watermelons, heaped on the table and in a crate on the ground
func _melons(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.2
	while x < x1 - 0.15:
		for row in range(3):
			var water: bool = rng.randf() < 0.4
			ball(Vector3(x + rng.randf_range(-0.03, 0.03), 0.82 + (0.17 if water else 0.13), -0.2 - row * 0.3), 0.17 if water else 0.135, (0x2f6b3f if water else [0xc8c04a, 0x9aa84a, 0xd8d08a][rng.randi() % 3]), 1.0 if water else 0.92, 7, 5)
		x += 0.36
	box(x0 - 0.1, 0.0, 0.1, 0.7, 0.22, 0.5, 0x2f8a55)
	for k in range(3):
		ball(Vector3(x0 + 0.1 + k * 0.2, 0.34, 0.33 + (k % 2) * 0.08), 0.15, 0x2f6b3f, 1.0, 7, 5)
	box(x1 - 0.5, 0.82, -0.9, 0.34, 0.1, 0.3, 0xc8ccd0)      # the scales
	drum(Vector3(x1 - 0.33, 0.92, -0.75), 0.17, 0.2, 0.05, 0xc8ccd0, 10)

## trays of tortas, rosquillas and mantecados
func _pastries(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.05
	while x < x1 - 0.5:
		for row in range(2):
			var z: float = -0.08 - row * 0.44
			box(x, 0.82, z - 0.38, 0.5, 0.025, 0.38, 0xf2f0ea)
			var c: int = [0xd9a55a, 0xc88a3a, 0xf0e0c0, 0x8a5a2a][rng.randi() % 4]
			var ring: bool = rng.randf() < 0.4
			for k in range(12):
				drum(Vector3(x + 0.08 + (k % 4) * 0.115, 0.845, z - 0.31 + (k / 4) * 0.12), 0.05, 0.05, 0.025 if not ring else 0.04, c, 8)
		x += 0.56

## tubs of olives and pickles, all down the table
func _olives(x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var x := x0 + 0.22
	while x < x1 - 0.18:
		for z in [-0.27, -0.68]:
			drum(Vector3(x, 0.82, z), 0.17, 0.19, 0.24, 0xeeeeea, 10)
			drum(Vector3(x, 1.06, z), 0.16, 0.16, 0.012, [0x5a6a2a, 0x2a2a22, 0x8a8a3a, 0xb04a3a, 0x6a2a5a][rng.randi() % 5], 10)
		x += 0.44

## toys: balls in their nets hung at the back, boxes and more balls on the table, the big ones on the ground
func _toys(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	var bright: Array = [0xe2362e, 0x2f6fd8, 0xf2c230, 0x3aa84a, 0xe85aa0, 0xf08a2a, 0x8a4fd0]
	bar(Vector3(x0, 2.05, -d + 0.35), Vector3(x1, 2.05, -d + 0.35), 0.035, 0.035, TUBE)
	var x := x0 + 0.2
	while x < x1 - 0.15:
		var ln: float = rng.randf_range(0.25, 0.6)
		box(x - 0.006, 2.05 - ln, -d + 0.345, 0.012, ln, 0.012, WHITE)
		ball(Vector3(x, 2.05 - ln - 0.12, -d + 0.35), rng.randf_range(0.1, 0.14), bright[rng.randi() % bright.size()], 1.0, 7, 5)
		x += 0.36
	x = x0 + 0.2
	while x < x1 - 0.2:
		for k in range(rng.randi_range(1, 3)):
			box(x - 0.16, 0.82 + k * 0.2, -0.9, 0.32, 0.19, 0.24, bright[rng.randi() % bright.size()])
		if rng.randf() < 0.5:
			ball(Vector3(x, 0.92, -0.35), 0.1, bright[rng.randi() % bright.size()], 1.0, 6, 4)
		else:                                         # a toy lorry
			box(x - 0.13, 0.84, -0.42, 0.26, 0.09, 0.11, bright[rng.randi() % bright.size()])
			box(x + 0.04, 0.93, -0.42, 0.09, 0.07, 0.11, bright[rng.randi() % bright.size()])
		x += 0.42
	for i in range(3):
		ball(Vector3(x0 + 0.3 + i * 0.45, 0.19, 0.35), 0.19, bright[rng.randi() % bright.size()], 1.0, 8, 5)

## handbags: two rows of them hung at the back, more stood on the table
func _bags(x0: float, x1: float, d: float, rng: RandomNumberGenerator) -> void:
	var cols: Array = LEATHER + [0xc8a04a, 0xd9457a, 0xeeeeea, 0x2f6fb5]
	for row in range(2):
		var y: float = 2.05 - row * 0.62
		bar(Vector3(x0, y, -d + 0.35), Vector3(x1, y, -d + 0.35), 0.035, 0.035, TUBE)
		var x := x0 + 0.25
		while x < x1 - 0.2:
			var c: int = cols[rng.randi() % cols.size()]
			box(x - 0.17, y - 0.5, -d + 0.28, 0.34, 0.28, 0.14, c)
			box(x - 0.1, y - 0.22, -d + 0.34, 0.2, 0.22, 0.02, c)
			x += 0.44
	var tx := x0 + 0.25
	while tx < x1 - 0.2:
		var c2: int = cols[rng.randi() % cols.size()]
		box(tx - 0.18, 0.82, -0.7, 0.36, 0.26, 0.16, c2)
		drum(Vector3(tx, 1.08, -0.62), 0.09, 0.09, 0.015, c2, 8)
		box(tx - 0.1, 0.82, -0.3, 0.2, 0.03, 0.12, cols[rng.randi() % cols.size()])      # a purse before it
		tx += 0.46

## a drum lying down: from `foot` along `dir` (Vector3.RIGHT or Vector3.BACK of the stall's frame)
func _lying(foot: Vector3, dir: Vector3, r: float, ln: float, key, sides := 10) -> void:
	var keep := _xf
	var turn := Basis(Vector3.RIGHT, PI / 2.0) if dir == Vector3.BACK else Basis(Vector3.FORWARD, PI / 2.0)
	_xf = _xf * Transform3D(turn, foot)
	drum(Vector3.ZERO, r, r, ln, key, sides)
	_xf = keep

# ---------------- bulbs ----------------
func _bulbs(s: Dictionary) -> void:
	if TRAILERS.has(String(s["kind"])):
		for i in range(BULBS):
			ball(Vector3(lerpf(-1.6, 1.6, float(i) / float(BULBS - 1)), 2.36, 0.4), 0.07, "bombilla", 1.0, 6, 4)
		return
	var hw: float = float(s["w"]) / 2.0
	var y: float = (float(s.get("top", 3.1)) - 0.55) if String(s.get("roof", "")) == "malla" else 2.2
	var z: float = 0.3 if String(s.get("roof", "")) == "malla" else 0.5
	var n: int = BULBS if hw < 3.0 else BULBS * 2 - 1
	for i in range(n):
		var t: float = float(i) / float(n - 1)
		ball(Vector3(lerpf(-hw, hw, t), y - sin(t * PI) * 0.12, z), 0.07, "bombilla", 1.0, 6, 4)

# ---------------- what is left ----------------
func _litter(s: Dictionary, rng: RandomNumberGenerator) -> void:
	var hw: float = float(s["w"]) / 2.0
	for i in range(rng.randi_range(3, 6)):
		var p := Vector3(rng.randf_range(-hw, hw), 0.0, rng.randf_range(-float(s["d"]), 1.6))
		var r := rng.randf()
		var keep := _xf
		_xf = _xf * Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p)
		if r < 0.45:
			box(-0.3, 0.0, -0.22, 0.6, 0.02, 0.44, CARD)                 # cardboard, flat
		elif r < 0.7:
			box(-0.28, 0.0, -0.19, 0.56, 0.2, 0.38, [0x3a6ab0, 0x2f8a55, 0xc23b2e][rng.randi() % 3])      # a crate left behind
		elif r < 0.88:
			ball(Vector3(0.0, 0.07, 0.0), 0.16, 0xf2f2f2, 0.45, 6, 4)      # a plastic bag
		else:
			for k in range(3):
				ball(Vector3(k * 0.14, 0.05, rng.randf_range(-0.1, 0.1)), 0.06, [0xe8862a, 0xc23b2e, 0x6a9a3a][rng.randi() % 3], 0.8, 6, 4)
		_xf = keep
