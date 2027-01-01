extends Node3D
## Houses built by hand, one by one, each after the real one: real walls with real openings in them, balconies, eaves,
## a porch you can step into. (The ordinary houses of the town are a painted front on a flat wall.)
##
## The method, for the next one:
##   1. python tools/house_data.py CL ALEMANIA 7   -> tools/casas/<reference>/: what Catastro knows (year, uses and
##      surfaces by floor, every part's footprint with its storeys -- a part with 0 storeys is a floor that flies over
##      the pavement), Catastro's own photo of the front, the aerial photo with the footprint drawn on it, the ground.
##   2. In tools/bake_godot.py, HOUSES: its reference, the two ends of its front, how high its walls are, its porch.
##      The bake then keeps the block solid but draws no walls or roof for it, and hands over the frame of its front.
##   3. Here: a function for it, in metres measured off the photos. x runs along the front from its left end as you
##      face it, y up from its floor, z out into the street (the ground-floor wall is z = 0).
##
## Everything is boxes (and a few flat pieces for roofs and gables), gathered into one mesh for each material.
##
## House rule (the user, 12 November 2026): the references and street numbers here are for building them and stay in
## the code. In the game no house wears its number and no text names its street and number: several are real houses,
## some empty for decades, and they are not to be pointed at.

const Parts = preload("res://scripts/parts.gd")
const Tex = preload("res://scripts/texturas.gd")              # photographic textures, for the kinds of surface that have one chosen
const Tela = preload("res://scripts/tela.gd")                 # cloth that moves: the curtains at the doors
const Short = preload("res://scripts/casas_calles.gd")       # whole streets of houses, each described in a line or two
const TOWNS := {"camunas": preload("res://scripts/camunas_casas.gd")}      # the same for a town to travel to (MapData.town), each in a table of its own

var W                       # the world (for its textures)
var def: Dictionary
var id := ""
var o := Vector2.ZERO       # the left end of the front, as you face the house
var u := Vector2.RIGHT      # along the front, to the right
var out := Vector2.DOWN     # out into the street
var length := 0.0
var base := 0.0
var boxes := 0              # how many pieces it took (for the self-test)
var pavement := 0           # how many lengths of pavement were laid in front of it
var _tools := {}            # material key -> Acc (or a SurfaceTool, for the cloth: tela.gd)
var _fine := {}             # plain colour -> Acc of its thin and small pieces (bars, rods, knobs), when merged (lotes.gd): drawn only near
var _fine_on := false
var _dry := false           # its meshes are in the cache (lotes.gd): everything but its pieces is made
const FINE_THIN := 0.05     # a piece no thicker than this across both its narrow sides...
const FINE_SMALL := 0.35    # ...or no bigger than this every way is "fine"
## The foot of a house: its ground floor's walls, its side and back walls, its steps and porches all start FOOT under
## its level (the level is near the top of its stretch of street, bake_godot.py). Where the ground falls further than
## that under them -- a steep street, the back of a deep plot -- the house was left hanging, a gap under it (the user,
## 30 Nov 2026: «hay algunas casas en el pueblo (sobretodo en calles de inclinación pronunciada) que se quedan como
## "colgando"... ¿Se podría hacer algo así como "extruir el último pixel" de las casas hacia abajo?», and of the ways
## put to him, «La A»). So every corner of a piece that starts at FOOT goes on down to the ground under that corner and
## FOOT_SINK more (never up): the plinth, the render or the stone of that piece carried down, as on a real house in a
## steep street. Worked out piece by piece as it is drawn (box, quad), not afterwards over the whole mesh.
const FOOT := -1.4
const FOOT_SINK := 0.5
static var feet_down := 0       # (corners carried down, and the most any was, in metres: --pies-casas)
static var feet_most := 0.0
var _home := Transform3D.IDENTITY   # the house in the town: from its own frame to the map
## What a house's pieces of one material are gathered in before they become a mesh: plain lists of corners, normals and
## texture places, the mesh made of them in one go. (The user, 17 Nov 2026: the loading took 45 s, 19 of them the
## houses drawing their pieces a corner at a time into a SurfaceTool. The same corners, in the same order: the same mesh.)
class Acc:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var used := false           # (with the meshes in the cache, lotes.gd `dry`: something would have been drawn in it)
	var first := true           # (as a SurfaceTool: whether there are texture places is settled by the first corner;
	var has_uv := false         # a corner given none after that takes the last one given)
	var last_uv := Vector2.ZERO
static var t_geom := 0      # (--timing: microseconds the town's houses spent drawing their pieces, making their meshes, making their materials)
static var t_commit := 0
static var t_mats := 0
static var old_boxes := false       # (--cajas-viejas: boxes face by face, as before 26 Nov 2026, to check the new way makes the same houses)
static var slow := false    # (--casas-lento: the old way, a SurfaceTool a corner at a time, to check the new one makes the same houses)
var _mats := {}             # material key -> Material
var _xf := Transform3D.IDENTITY     # where what is being built stands in the house's own frame (a side front has its own)
var pieces: Array = []      # the plot's outline(s), in the house's frame: {ring: PackedVector2Array (x, z), edges: [[a, b, hidden, street], ...]}
var top := 0.0              # the top of the walls

## Brick and the like: [the colour the town's brick texture is multiplied by, the size of its repeat in metres]
const MASONRY := {
	"brick": [Color(1.22, 1.2, 1.12), 1.15],            # tan facing brick
	"brick_red": [Color(0.96, 0.74, 0.68), 1.15],        # the pressed red of a block of flats
	"brick_orange": [Color(1.18, 0.95, 0.78), 1.15],
	"brick_brown": [Color(0.84, 0.76, 0.76), 1.15],     # the mottled brown of the 2000s
	"brick_dark": [Color(0.6, 0.48, 0.44), 1.15],       # nearly chocolate
	"tile_brown": [Color(0.62, 0.44, 0.38), 0.55],      # little glazed tiles
	"tile_tan": [Color(1.05, 0.9, 0.74), 0.6],
	"brick_pale": [Color(1.42, 1.4, 1.3), 1.15],        # the pale yellow facing brick of the communications tower
	"brick_salmon": [Color(1.22, 1.06, 0.96), 1.15],    # ...and the pinker one of its foot
	"brick_rose": [Color(1.2, 1.3, 1.5), 1.15],        # the pale pink facing brick of houses built since 2005
	"brick_buff": [Color(1.14, 1.26, 1.34), 1.15],      # buff, nearly grey: the facing brick of the 2000s on the Calle de Colón
	"brick_blanco": [Color(1.5, 1.9, 2.2), 1.15],       # whitish facing brick (the Calle Michel Bert, Street View 2013)
	"brick_pardo": [Color(0.9, 0.98, 1.0), 1.15],       # the dull brown-tan of the 1990s and 2000s (Calle del Clavel 54, 55)
	"brick_tostado": [Color(0.88, 0.84, 0.86), 1.15],   # salmon gone brown: the terraces of 1987 at the end of the Calle del Clavel
}

## RULE (26 Nov 2026, the houses' cache: lotes.gd). In the real game a house that is nothing but its pieces is not
## worked out at all once its meshes are kept on disk: it is given back what its building left in its own variables.
## So the building of a house may leave things ONLY in its own variables, in its children (add_child), in
## world.hand_tags and in MapData.outlines. Make it leave anything anywhere else and that must be added to `left`
## below, or the game would lose it with no test failing (the self-test builds every house: it reads no cache).
## A house with a function of its own (_<id>) is always built. Checked by tools/cache_casas_check.py.
func build(world, d: Dictionary) -> Node3D:
	W = world
	_fine_on = W != null and W.get("lotes") != null
	_dry = _fine_on and W.lotes.dry
	def = d
	id = String(d["id"])
	o = Vector2(d["o"][0], d["o"][1])
	u = Vector2(d["u"][0], d["u"][1])
	out = Vector2(-u.y, u.x)
	length = float(d["len"])
	base = float(d["base"])
	top = float(d.get("h", 6.2))
	# First the pair of balconies, then the low garage towards Alemania.
	if id=="real_66":
		top = 9.3
	elif id=="real_64":
		top = 5.6
	position = Vector3(o.x, base, o.y)
	rotation.y = atan2(-u.y, u.x)
	_home = Transform3D(Basis(Vector3.UP, rotation.y), position)
	for pc in d.get("pieces", []):
		var ring := PackedVector2Array()
		var flat: Array = pc["ring"]
		for i in range(0, flat.size(), 2):
			ring.append(_local(Vector2(flat[i], flat[i + 1])))
		var edges: Array = []
		for e in pc.get("edges", []):
			edges.append([_local(Vector2(e[0], e[1])), _local(Vector2(e[2], e[3])), int(e[4]) == 1, int(e[5]) == 1])
		pieces.append({"ring": ring, "edges": edges})
	if Short.HOUSES.has(id) and (Short.HOUSES[id] as Array).size() == 1 and String(Short.HOUSES[id][0]) == "obra":
		boxes = 99                                    # built by hand elsewhere, walls and roof and all (farmacia.gd): nothing of it is drawn here
		return self
	var t0 := Time.get_ticks_usec()
	var lotes = W.get("lotes") if W != null else null
	var own := has_method("_" + id)
	var kept = lotes.house(id) if _dry else null
	var cloth: Mesh
	if kept != null:                              # (nothing but its pieces, and they are in the cache: as its building left it. lotes.gd)
		replayed = true
		cloth = kept.get("cloth")
		for k in kept["v"]:
			set(k, kept["v"][k])
		for key in kept["k"]:
			if String(key) == "acera":
				_acera_tool()
			else:
				_tool(key)
			_tools[key].used = true
	else:
		var watch: bool = lotes != null and lotes.keeping() and not own       # (those with a function of their own are always built: anything may be in it)
		var was := _state() if watch else {}
		var left := [W.hand_tags.size(), MapData.outlines.size()] if watch else []
		if own:
			call("_" + id)
		elif Short.ADOSADOS.has(id):
			_adosado(String(Short.ADOSADOS[id]))
		elif Short.ROSAS.has(id):
			_rosa(Short.ROSAS[id] as Array)
		elif Short.CIERRES.has(id):
			_cierre(Short.CIERRES[id] as Array)
		elif Short.HILERA21.has(id):
			_hilera21(String(Short.HILERA21[id]))
		elif Short.PORCHES.has(id):
			_porche(Short.PORCHES[id] as Array)
		elif TRY.has(id):
			_from_spec(_unpack(TRY[id]))
		elif SPECS.has(id):
			_from_spec(SPECS[id])
		elif id in ["mta_4","mta_5","pre_t1m"] and MapData.town == "":
			# The sliding gates and tile lintels are in bajada_olvido.
			_acera(length)
		elif Short.HOUSES.has(id):
			var spec := _unpack(Short.HOUSES[id])
			if id == "zaragoza_44":
				top = 4.18 # spring of the shed roof, ridge at 6 m
			if id.begins_with("palma_"):
				preload("res://scripts/calle_palma.gd").set_kerb(id,spec)
			elif id == "zaragoza_7" or id.begins_with("alto_"):
				spec.min_pavement = .78
			elif id == "trzar_12":
				spec.min_flank = .88
			if id in ["zaragoza_5","zaragoza_7","palma_10"]:
				spec.min_flank = .76
			if id in ["real_76","real_74","real_72","real_70"]:
				spec.min_pavement = .86
			_from_spec(spec)
			if preload("res://scripts/real_parra.gd").FRONTS.has(id):
				preload("res://scripts/real_parra.gd").finish(self)
			if preload("res://scripts/real_hasta_palo.gd").FRONTS.has(id):
				preload("res://scripts/real_hasta_palo.gd").finish(self)
			if preload("res://scripts/real_colon.gd").FRONTS.has(id):
				preload("res://scripts/real_colon.gd").finish(self)
			if preload("res://scripts/real_madrid.gd").FRONTS.has(id):
				preload("res://scripts/real_madrid.gd").finish(self)
			if preload("res://scripts/real_travesias.gd").FRONTS.has(id):
				preload("res://scripts/real_travesias.gd").finish(self)
			if id.begins_with("alto_"):
				preload("res://scripts/arroyuelo_alto.gd").finish(self)
			if id in ["real_80","real_93","real_91","constitucion_81","constitucion_83","constitucion_79","constitucion_100","cov_c102","constitucion_106"]:
				preload("res://scripts/cruce_real.gd").finish(self)
			if id.begins_with("palma_"):
				preload("res://scripts/calle_palma.gd").finish(self, spec)
			if id.begins_with("zaragoza_") or id == "palma_10":
				preload("res://scripts/zaragoza_toledo.gd").finish(self, spec)
			if preload("res://scripts/zaragoza_alameda.gd").HOUSES.has(id):
				preload("res://scripts/zaragoza_alameda.gd").finish(self)
		elif TOWNS.has(MapData.town) and TOWNS[MapData.town].HOUSES.has(id):      # (a house of a town to travel to: its line is in that town's table)
			_from_spec(_unpack(TOWNS[MapData.town].HOUSES[id]))
		if watch and get_child_count() == 0 and left == [W.hand_tags.size(), MapData.outlines.size()]:
			var now := _changed(was)
			if not now.has("!"):
				if _tools.has("tela"):
					cloth = (_tools["tela"] as SurfaceTool).commit()
					_tools.erase("tela")
				lotes.keep_house(id, now, _tools.keys().filter(func(k): return not (k is int) and _tools[k] is Acc and not _tools[k].v.is_empty()), cloth)
	var t1 := Time.get_ticks_usec()
	t_geom += t1 - t0
	for key in _fine:
		lotes.add(self, key, _mats[key], _fine[key], true)
	_fine.clear()
	for key in _tools:
		var tool = _tools[key]
		if lotes != null and tool is Acc and lotes.takes(key):
			lotes.add(self, key, _mats[key], tool)        # (into the meshes of its square of the town, with the houses round it: lotes.gd)
			continue
		var mi := MeshInstance3D.new()
		if tool is Acc:
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = tool.v
			arrays[Mesh.ARRAY_NORMAL] = tool.n
			if tool.has_uv:
				arrays[Mesh.ARRAY_TEX_UV] = tool.uv
			if key is String and key == "tiles" and Tex.pick("tiles") != "":
				var st := SurfaceTool.new()                   # (a normal map on its own UVs needs tangents)
				st.create_from_arrays(arrays)
				st.generate_tangents()
				mi.mesh = st.commit()
			else:
				var am := ArrayMesh.new()
				if not tool.v.is_empty():
					am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
				mi.mesh = am
		else:
			mi.mesh = (tool as SurfaceTool).commit()
		mi.material_override = _mats[key]
		if key is String and key == "tela":
			mi.extra_cull_margin = 1.5              # (it moves out of where its mesh says it is)
		add_child(mi)
	if cloth != null:
		var curtain := MeshInstance3D.new()
		curtain.mesh = cloth
		curtain.material_override = Tela.material()
		curtain.extra_cull_margin = 1.5
		if kept != null and kept.has("floor_cloth"):
			MapData.offer_curtain(curtain, kept["floor_cloth"])
		add_child(curtain)
	t_commit += Time.get_ticks_usec() - t1
	_tools.clear()                                  # (the meshes are made: what they were made from goes. Kept, the town's houses held
	return self                                     # 3.7 GB between them, and a phone closed the game while loading -- 16 Nov 2026)

## The sheets of a uralita roof, made once: 1.6 m of roof each way (the roof's UVs are in those units), eight ribs
## across it (u: along the eaves), the lap where one sheet lies over the next (v: down the slope), and the grime and
## lichen of years run down it in streaks.
static var _uralita: ImageTexture = null
static func _uralita_tex() -> ImageTexture:
	if _uralita != null:
		return _uralita
	const N := 256
	var noise := FastNoiseLite.new()
	noise.seed = 4407
	noise.frequency = 0.02
	var grime := noise.get_seamless_image(N, N)          # (seamless: the sheets repeat along the roof)
	var img := Image.create(N, N, false, Image.FORMAT_RGB8)
	var base := Color(0.72, 0.705, 0.66)
	var dirt := Color(0.55, 0.53, 0.45)
	for y in N:
		var lap := 0.82 if y < 3 else (1.06 if y < 6 else 1.0)       # the edge of the sheet above, and the light on its lip
		for x in N:
			var rib := 0.5 + 0.5 * cos(float(x) / 32.0 * TAU)           # (the crest of a rib at x = 0, 32, 64...)
			var g := grime.get_pixel(x, (y * 5) % N).r                   # (squeezed down the slope: streaks, not blots)
			var c := base.lerp(dirt, clampf((g - 0.45) * 1.6, 0.0, 0.7))
			img.set_pixel(x, y, c * ((0.8 + 0.28 * rib) * lap))
	img.generate_mipmaps()
	_uralita = ImageTexture.create_from_image(img)
	return _uralita

## a place on the map, in the house's frame: x along the front, y out into the street
## What a house's building leaves in its own variables (not what it is given, nor what its meshes are made from):
## kept with the meshes for the houses that are nothing but their pieces, so that those need not be worked out again.
const STATE_SKIP := ["W", "def", "_tools", "_fine", "_mats", "pieces", "_dry", "_fine_on", "replayed", "_uralita", "_alero", "_pretil_c", "_pretil_h", "_pretil_post", "_top_runs"]      # (the last five: read only while the eaves are built, as "_uralita")
var replayed := false       # not worked out this time: its meshes and what its building left came from the cache
func _state() -> Dictionary:
	var d := {}
	for p in (get_script() as Script).get_script_property_list():
		var n: String = p["name"]
		if (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and not STATE_SKIP.has(n):
			var v = get(n)
			d[n] = v.duplicate(true) if (v is Array or v is Dictionary) else v
	return d

## ...and what of it is not as it was (with "!" if any of it cannot be written down: a node, say)
func _changed(was: Dictionary) -> Dictionary:
	var d := {}
	for n in was:
		var v = get(n)
		if typeof(v) != typeof(was[n]) or v != was[n]:
			var back = bytes_to_var(var_to_bytes(v))
			if typeof(back) != typeof(v) or back != v:
				d["!"] = n
			d[n] = v
	return d

func _local(p: Vector2) -> Vector2:
	return Vector2((p - o).dot(u), (p - o).dot(out))

## a place given along the front and out from it, on the map
func spot(x: float, z: float) -> Vector2:
	return o + u * x + out * z

# The secondary fronts here turn onto the lamp rather than continuing
# along the street used by the map. Like the other individual houses
# they also build their own details on a warm house cache.
const FarolaFronts = preload("res://scripts/fachadas_farola.gd")

func _cip_x2() -> void:
	if pieces.size()!=1 or pieces[0].ring.size()!=17:
		_from_spec(_unpack(Short.HOUSES[id]))
		return
	preload("res://scripts/cipreses_aspas.gd").new().draw(self)

func _nav_14() -> void:
	FarolaFronts.new().build(self)

func _paz_sa8() -> void:
	FarolaFronts.new().build(self)

func _paz_18() -> void:
	FarolaFronts.new().build(self)

func _paz_25() -> void:
	FarolaFronts.new().build(self)

# ---------------- materials ----------------
func _tool(key):
	if not _tools.has(key):
		if slow:
			var old_st := SurfaceTool.new()
			old_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			_tools[key] = old_st
		else:
			_tools[key] = Acc.new()
		var tm0 := Time.get_ticks_usec()
		var m: Material = null
		var kept = W.lotes.mat_keep if _fine_on else null      # (merged, the town draws each kind with the first house's material: lotes.gd)
		if kept != null and kept.has(key):
			m = kept[key]
		else:
			var name := String(key) if key is String else ""
			if name == "render" or (name.begins_with("r") and name.substr(1).is_valid_int()):       # painted render (white, or "r" + its colour)
				var photo := Tex.pick("render")
				var sm: StandardMaterial3D = W._tmat(0xffffff, "plaster", 4.0) if photo == "" else Tex.mat(photo)
				var c: Color = Parts.col(int(name.substr(1))) if name != "render" else Color(1.0, 0.995, 0.975)
				sm.albedo_color = Color(c.r * 1.1, c.g * 1.1, c.b * 1.1)
				if photo != "":
					sm.emission_texture = sm.albedo_texture       # (...and its stains and cracks with it)
					sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				sm.emission_enabled = true          # (a painted wall keeps its colour in the shade, where the sky would turn white to blue-grey)
				sm.emission = Color(c.r, c.g * 0.97, c.b * 0.9)
				sm.emission_energy_multiplier = 0.2
				m = sm
			elif MASONRY.has(name):
				if Tex.pick(name) != "":            # (a set made to be coloured takes this brick's own colour)
					m = Tex.mat(Tex.pick(name), MASONRY[name][0] if Tex.info(Tex.pick(name).get_slice("@", 0))["tint"] else Color.WHITE)
				else:
					var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", MASONRY[name][1])
					bm.albedo_color = MASONRY[name][0]
					m = bm
			elif name == "stone":           # dressed stone, in blocks
				m = W._tmat(0x9a8c78, "pavement", 0.9) if Tex.pick(name) == "" else Tex.mat(Tex.pick(name))
			elif name.begins_with("w") and name.substr(1).is_valid_int():       # wood, painted or varnished this colour
				if Tex.pick("wood") == "":
					m = Parts.mat(int(name.substr(1)))
				else:
					var wm: StandardMaterial3D = Tex.mat(Tex.pick("wood"), Parts.col(int(name.substr(1))) * 1.15)
					wm.rim_enabled = true           # (as the plain colours of the town have it)
					wm.rim = 0.35
					wm.rim_tint = 0.6
					m = wm
			elif name == "slab" and Tex.pick(name) != "":
				var pl: StandardMaterial3D = Tex.mat(Tex.pick(name), Color(0.957, 0.918, 0.831) * 1.08)
				pl.emission_enabled = true
				pl.emission = Color(0.95, 0.9, 0.78)
				pl.emission_texture = pl.albedo_texture
				pl.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				pl.emission_energy_multiplier = 0.2
				m = pl
			elif name == "slab":            # sawn stone cladding
				var lm: StandardMaterial3D = W._tmat(0xf4ead4, "pavement", 1.7)
				lm.emission_enabled = true
				lm.emission = Color(0.95, 0.9, 0.78)
				lm.emission_energy_multiplier = 0.2
				m = lm
			elif name == "tiles" and Tex.pick(name) != "":
				var pm: StandardMaterial3D = Tex.mat(Tex.pick(name), Color.WHITE, true, 1.6)       # (its UVs are in units of 1.6 m)
				pm.cull_mode = BaseMaterial3D.CULL_DISABLED
				W.AspectoS.dress_tiles(pm)
				m = pm
			elif name == "tiles":           # the roof (this one has its own UVs: the tiles run down the slope)
				var tm := StandardMaterial3D.new()
				tm.albedo_color = Parts.col(0xe6a682)            # (what the town's other roofs come out as)
				tm.albedo_texture = W._tex("tiles")
				tm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				tm.roughness = 1.0
				tm.cull_mode = BaseMaterial3D.CULL_DISABLED
				m = tm
			elif name == "uralita":         # a roof of corrugated fibre cement (the roof's own UVs: its ribs run down the slope)
				var um := StandardMaterial3D.new()
				um.albedo_texture = _uralita_tex()
				um.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				um.roughness = 1.0
				um.cull_mode = BaseMaterial3D.CULL_DISABLED
				m = um
			elif name.begins_with("chapa_"):     # the same sheets painted a colour ("chapa <colour>": its grey is 0.72, so lifted back)
				var cm := StandardMaterial3D.new()
				var pc := Parts.col(name.substr(6).hex_to_int())
				cm.albedo_color = Color(minf(pc.r / 0.72, 1.0), minf(pc.g / 0.72, 1.0), minf(pc.b / 0.72, 1.0))
				cm.albedo_texture = _uralita_tex()
				cm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				cm.roughness = 1.0
				cm.cull_mode = BaseMaterial3D.CULL_DISABLED
				m = cm
			elif name == "reportajes":
				var print_mat := StandardMaterial3D.new()
				print_mat.albedo_texture = Parts.texture("res://assets/calle_real/reportajes.png")
				print_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				print_mat.roughness = 1.0
				print_mat.metallic_specular = 0.0
				print_mat.albedo_color = Color(.91,.91,.91)
				print_mat.emission_enabled = true
				print_mat.emission_texture = print_mat.albedo_texture
				print_mat.emission = Color.WHITE
				print_mat.emission_energy_multiplier = .19
				m = print_mat
			elif name == "cesped":          # a garden's lawn (_cierre: the user, 5 Dec 2026, «algo más tipo césped»)
				m = W._tmat(0x8cc45e, "grass", 3.0)
			elif name == "solado":          # paving by a garden's fence, off the street (_cierre): not one of the pavements MapData reads back
				m = W._tmat(0xdcd5c8, "pavement", 2.0)
			elif name == "asfalto":         # a forecourt or a way in laid in the roadway's own asphalt ("explanada", "vado": 6 Dec 2026)
				m = W._tmat(0x77727a, "asphalt", 3.0)
			elif name == "hormigon":        # a lane of poured concrete between the backs of two rows ("explanada", 28 Dec 2026)
				m = W._tmat(0xb4b0a8, "asphalt", 3.0)
			elif name == "grava":           # a gravel lane (_cierre: the Camino de las Sierras, 5 Dec 2026)
				m = W._tmat(0xc2b6a0, "earth", 1.5)
			else:
				m = Parts.mat(int(key))
			if kept != null:
				kept[key] = m
		_mats[key] = m
		t_mats += Time.get_ticks_usec() - tm0
	return _tools[key]

func _tri(st, a: Vector3, b: Vector3, c: Vector3, n: Vector3, uvs = null) -> void:
	if st is Acc:                                 # (the usual way: straight into the lists, no list made per triangle)
		var acc: Acc = st
		if _dry:
			acc.used = true
			return
		var flip := (b - a).cross(c - a).dot(n) > 0.0          # Godot wants clockwise front faces
		if acc.first:
			acc.first = false
			acc.has_uv = uvs != null
		acc.v.append(a)
		if flip:
			acc.v.append(c)
			acc.v.append(b)
		else:
			acc.v.append(b)
			acc.v.append(c)
		acc.n.append(n)
		acc.n.append(n)
		acc.n.append(n)
		if acc.has_uv:
			if uvs != null:
				acc.uv.append(uvs[0])
				if flip:
					acc.uv.append(uvs[2])
					acc.uv.append(uvs[1])
					acc.last_uv = uvs[1]
				else:
					acc.uv.append(uvs[1])
					acc.uv.append(uvs[2])
					acc.last_uv = uvs[2]
			else:
				acc.uv.append(acc.last_uv)
				acc.uv.append(acc.last_uv)
				acc.uv.append(acc.last_uv)
		return
	var pts := [a, b, c]
	var tex = uvs
	if (b - a).cross(c - a).dot(n) > 0.0:         # Godot wants clockwise front faces
		pts = [a, c, b]
		if uvs != null:
			tex = [uvs[0], uvs[2], uvs[1]]
	for k in range(3):
		st.set_normal(n)
		if tex != null:
			st.set_uv(tex[k])
		st.add_vertex(pts[k])

## a flat four-sided piece, facing `n`
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, key, n: Vector3, uvs = null) -> void:
	if _dry and key is int:
		return
	var st = _tool(key)
	if _dry and st is Acc:
		st.used = true
		return
	n = (_xf.basis * n).normalized()
	var fa: bool = absf(a.y - FOOT) < 0.001       # (a corner at the foot: on down to the ground)
	var fb: bool = absf(b.y - FOOT) < 0.001
	var fc: bool = absf(c.y - FOOT) < 0.001
	var fd: bool = absf(d.y - FOOT) < 0.001
	a = _xf * a; b = _xf * b; c = _xf * c; d = _xf * d
	if fa or fb or fc or fd:
		if fa:
			a = _foot(a)
		if fb:
			b = _foot(b)
		if fc:
			c = _foot(c)
		if fd:
			d = _foot(d)
	if uvs == null and st is Acc:
		_quad_acc(st, a, b, c, d, n)
		return
	_tri(st, a, b, c, n, [uvs[0], uvs[1], uvs[2]] if uvs != null else null)
	_tri(st, a, c, d, n, [uvs[0], uvs[2], uvs[3]] if uvs != null else null)

## a corner of the foot (in the house's frame, FOOT under its level) on down to the ground under it and FOOT_SINK more
func _foot(p: Vector3) -> Vector3:
	var w: Vector3 = _home * p
	var y: float = MapData.height(Vector2(w.x, w.z)) - base - FOOT_SINK
	if y < p.y - 0.001:
		feet_down += 1
		feet_most = maxf(feet_most, p.y - y)
		p.y = y
	return p

## two triangles, a b c and a c d, already in the town's frame, straight into the lists: the same as two _tri()
## without texture places, without the calls and the lists in between (the loading, 17 Nov 2026)
func _quad_acc(acc: Acc, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	if _dry:
		acc.used = true
		return
	if acc.first:
		acc.first = false
		acc.has_uv = false
	acc.v.append(a)
	if (b - a).cross(c - a).dot(n) > 0.0:          # Godot wants clockwise front faces
		acc.v.append(c)
		acc.v.append(b)
	else:
		acc.v.append(b)
		acc.v.append(c)
	acc.v.append(a)
	if (c - a).cross(d - a).dot(n) > 0.0:
		acc.v.append(d)
		acc.v.append(c)
	else:
		acc.v.append(c)
		acc.v.append(d)
	for k in range(6):
		acc.n.append(n)
	if acc.has_uv:
		for k in range(6):
			acc.uv.append(acc.last_uv)

## The 36 corners of a box out of its eight (0 p000, 1 p100, 2 p010, 3 p110, 4 p001, 5 p101, 6 p011, 7 p111), face by
## face as six _quad_acc() lay them. Which way round each triangle goes hangs only on the frame the box stands in (_xf:
## mirrored or not), never on its size, so it is settled once for each frame, with the six normals, and a box is its
## eight corners and two lists added whole. (The user, 26 Nov 2026: "El juego tarda muchísimo en cargar". The town's
## houses are some 900,000 boxes; each was 12 cross products and 72 corners and normals added one at a time.)
const BOX_FACES := [[4, 5, 7, 6], [0, 1, 3, 2], [0, 4, 6, 2], [1, 5, 7, 3], [2, 3, 7, 6], [0, 1, 5, 4]]
const BOX_NORMALS := [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0)]
const BOX_PLAIN := [4, 7, 5, 4, 6, 7, 0, 1, 3, 0, 3, 2, 0, 6, 4, 0, 2, 6, 1, 5, 7, 1, 7, 3, 2, 3, 7, 2, 7, 6, 0, 5, 1, 0, 4, 5]
const BOX_MIRRORED := [4, 5, 7, 4, 7, 6, 0, 3, 1, 0, 2, 3, 0, 4, 6, 0, 6, 2, 1, 7, 5, 1, 3, 7, 2, 7, 3, 2, 6, 7, 0, 1, 5, 0, 5, 4]
static var _box_basis := Basis()
static var _box_way := -1                         # 0 plain, 1 mirrored, 2 neither (a frame out of square: face by face, as before); -1 not settled yet
static var _box_n := PackedVector3Array()         # the 36 normals in that frame

static func _box_frame(bs: Basis) -> void:
	_box_basis = bs
	var c: Array = []
	for i in range(8):
		c.append(bs * Vector3(i & 1, (i >> 1) & 1, (i >> 2) & 1))
	var order: Array = []
	_box_n = PackedVector3Array()
	for f in range(6):
		var q: Array = BOX_FACES[f]
		var n: Vector3 = (bs * BOX_NORMALS[f]).normalized()
		var a: Vector3 = c[q[0]]
		var b: Vector3 = c[q[1]]
		var cc: Vector3 = c[q[2]]
		var d: Vector3 = c[q[3]]
		order.append(q[0])
		order.append_array([q[2], q[1]] if (b - a).cross(cc - a).dot(n) > 0.0 else [q[1], q[2]])
		order.append(q[0])
		order.append_array([q[3], q[2]] if (cc - a).cross(d - a).dot(n) > 0.0 else [q[2], q[3]])
		for k in range(6):
			_box_n.append(n)
	_box_way = 0 if order == BOX_PLAIN else (1 if order == BOX_MIRRORED else 2)

## a box: its left, bottom, back corner, then how wide, high and deep (towards the street) it is
func box(x: float, y: float, z: float, w: float, h: float, d: float, key) -> void:
	if w <= 0.0 or h <= 0.0 or d <= 0.0:
		return
	boxes += 1
	if _dry and key is int:                       # (a plain colour's pieces are in the cache, and its material is the town's one for them all)
		return
	var a := Vector3(x, y, z)
	var b := Vector3(x + w, y + h, z + d)
	var st = _tool(key)
	if _fine_on and key is int and st is Acc:    # (thin or small: into the pieces that are drawn only near. lotes.gd)
		var big := maxf(w, maxf(h, d))
		if big <= FINE_SMALL or w + h + d - big - minf(w, minf(h, d)) <= FINE_THIN:
			if not _fine.has(key):
				_fine[key] = Acc.new()
			st = _fine[key]
	if _dry and st is Acc:
		st.used = true
		return
	if st is Acc and not old_boxes:
		var acc: Acc = st
		if _box_way < 0 or _xf.basis != _box_basis:
			_box_frame(_xf.basis)
		if _box_way < 2:
			var p0 := _xf * Vector3(a.x, a.y, a.z); var p1 := _xf * Vector3(b.x, a.y, a.z)
			var p2 := _xf * Vector3(a.x, b.y, a.z); var p3 := _xf * Vector3(b.x, b.y, a.z)
			var p4 := _xf * Vector3(a.x, a.y, b.z); var p5 := _xf * Vector3(b.x, a.y, b.z)
			var p6 := _xf * Vector3(a.x, b.y, b.z); var p7 := _xf * Vector3(b.x, b.y, b.z)
			if absf(a.y - FOOT) < 0.001:             # (a piece of the foot: its bottom corners down to the ground)
				p0 = _foot(p0); p1 = _foot(p1); p4 = _foot(p4); p5 = _foot(p5)
			if acc.first:
				acc.first = false
				acc.has_uv = false
			if _box_way == 0:
				acc.v.append_array(PackedVector3Array([p4, p7, p5, p4, p6, p7, p0, p1, p3, p0, p3, p2, p0, p6, p4, p0, p2, p6, p1, p5, p7, p1, p7, p3, p2, p3, p7, p2, p7, p6, p0, p5, p1, p0, p4, p5]))
			else:
				acc.v.append_array(PackedVector3Array([p4, p5, p7, p4, p7, p6, p0, p3, p1, p0, p2, p3, p0, p4, p6, p0, p6, p2, p1, p7, p5, p1, p3, p7, p2, p7, p3, p2, p6, p7, p0, p1, p5, p0, p5, p4]))
			acc.n.append_array(_box_n)
			if acc.has_uv:
				for k in range(36):
					acc.uv.append(acc.last_uv)
			return
	if st is Acc:                                 # (its eight corners worked out once, not four times a face)
		var p000 := _xf * Vector3(a.x, a.y, a.z); var p100 := _xf * Vector3(b.x, a.y, a.z)
		var p010 := _xf * Vector3(a.x, b.y, a.z); var p110 := _xf * Vector3(b.x, b.y, a.z)
		var p001 := _xf * Vector3(a.x, a.y, b.z); var p101 := _xf * Vector3(b.x, a.y, b.z)
		var p011 := _xf * Vector3(a.x, b.y, b.z); var p111 := _xf * Vector3(b.x, b.y, b.z)
		if absf(a.y - FOOT) < 0.001:
			p000 = _foot(p000); p100 = _foot(p100); p001 = _foot(p001); p101 = _foot(p101)
		var bs: Basis = _xf.basis
		_quad_acc(st, p001, p101, p111, p011, (bs * Vector3(0, 0, 1)).normalized())
		_quad_acc(st, p000, p100, p110, p010, (bs * Vector3(0, 0, -1)).normalized())
		_quad_acc(st, p000, p001, p011, p010, (bs * Vector3(-1, 0, 0)).normalized())
		_quad_acc(st, p100, p101, p111, p110, (bs * Vector3(1, 0, 0)).normalized())
		_quad_acc(st, p010, p110, p111, p011, (bs * Vector3(0, 1, 0)).normalized())
		_quad_acc(st, p000, p100, p101, p001, (bs * Vector3(0, -1, 0)).normalized())
		return
	quad(Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), key, Vector3(0, 0, 1))
	quad(Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), key, Vector3(0, 0, -1))
	quad(Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, b.z), Vector3(a.x, b.y, b.z), Vector3(a.x, b.y, a.z), key, Vector3(-1, 0, 0))
	quad(Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), key, Vector3(1, 0, 0))
	quad(Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), key, Vector3(0, 1, 0))
	quad(Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z), key, Vector3(0, -1, 0))

# ---------------- the pieces of a house ----------------
## A wall from x0 to x1 and y0 to y1, its face at `face`, `thick` deep, with holes in it (Rect2: x, y, width, height):
## the wall is cut into a grid along the edges of the holes, so every opening has its real depth
func wall(x0: float, x1: float, y0: float, y1: float, face: float, thick: float, holes: Array, key) -> void:
	var xs := [x0, x1]
	var ys := [y0, y1]
	for hole in holes:
		var r: Rect2 = hole
		for v in [r.position.x, r.end.x]:
			if v > x0 + 0.001 and v < x1 - 0.001:
				xs.append(v)
		for v in [r.position.y, r.end.y]:
			if v > y0 + 0.001 and v < y1 - 0.001:
				ys.append(v)
	xs.sort()
	ys.sort()
	for i in range(xs.size() - 1):
		for j in range(ys.size() - 1):
			var c := Vector2((xs[i] + xs[i + 1]) / 2.0, (ys[j] + ys[j + 1]) / 2.0)
			var open := false
			for hole in holes:
				if (hole as Rect2).has_point(c):
					open = true
					break
			if not open:
				box(xs[i], ys[j], face - thick, xs[i + 1] - xs[i], ys[j + 1] - ys[j], thick, key)

## what fills a window's hole: the glass, set back; its frame; the roller blind, `drop` of the way down
func window(x: float, y: float, w: float, h: float, face: float, drop := 0.7, frame := 0xf1eee6, blind := 0xf1eee6) -> void:
	var z := face - 0.24
	box(x, y, z - 0.03, w, h, 0.03, 0x2f4a6b)
	box(x, y, z, 0.06, h, 0.05, frame)
	box(x + w - 0.06, y, z, 0.06, h, 0.05, frame)
	box(x, y, z, w, 0.06, 0.05, frame)
	box(x, y + h - 0.14, z, w, 0.14, 0.07, frame)                # the blind's box
	box(x + w / 2.0 - 0.03, y, z, 0.06, h, 0.05, frame)
	if drop > 0.0:
		var bh := (h - 0.14) * drop
		box(x + 0.06, y + h - 0.14 - bh, z + 0.005, w - 0.12, bh, 0.02, blind)       # (1.2 cm behind its slats, which stay 9 mm behind the frame: zfighting_repaso.md 2)
		var slat := Parts.col(blind).darkened(0.14).to_rgba32() >> 8
		for i in range(1, int(bh / 0.09) + 1):                    # its slats
			box(x + 0.06, y + h - 0.14 - i * 0.09, z + 0.037, w - 0.12, 0.012, 0.004, slat)
	box(x - 0.04, y - 0.035, face - 0.24, w + 0.08, 0.05, 0.3, 0xd9d2c2)         # the sill (its top 1.5 cm over the foot of the hole, not in its plane: zfighting_repaso.md)

## an iron grille over a window: uprights, three cross bars, a band of curls near the foot
func grille(x: float, y: float, w: float, h: float, face: float, stand := 0.07, iron := 0x24221f) -> void:
	var n := maxi(4, int(round(w / 0.12)))
	for i in range(n + 1):
		box(x + (w - 0.02) * i / n, y, face + stand, 0.02, h, 0.02, iron)
	for by in [0.0, 0.2, h * 0.55, h - 0.025]:
		box(x, y + by, face + stand - 0.005, w, 0.025, 0.03, iron)
	for i in range(n):                                            # the curls: a little square between each pair of uprights
		box(x + (w - 0.02) * (i + 0.5) / n - 0.025, y + 0.07, face + stand, 0.07, 0.07, 0.015, iron)
	for sx in [x, x + w - 0.02]:                                  # how it is held to the wall
		for sy in [y + 0.03, y + h - 0.05]:
			box(sx, sy, face, 0.02, 0.02, stand, iron)

## a quarter round of wall (a bay's corner): centre (cx, cz) in the plan, radius r, from angle a0 to a1 (degrees: 0 along
## the front, 90 out into the street), from yb up to yt
func _round(cx: float, cz: float, r: float, a0: float, a1: float, yb: float, yt: float, key) -> void:
	var n := 6
	for k in range(n):
		var t0 := deg_to_rad(a0 + (a1 - a0) * k / float(n))
		var t1 := deg_to_rad(a0 + (a1 - a0) * (k + 1) / float(n))
		var tm := (t0 + t1) / 2.0
		quad(Vector3(cx + r * cos(t0), yb, cz + r * sin(t0)), Vector3(cx + r * cos(t1), yb, cz + r * sin(t1)),
			Vector3(cx + r * cos(t1), yt, cz + r * sin(t1)), Vector3(cx + r * cos(t0), yt, cz + r * sin(t0)), key, Vector3(cos(tm), 0, sin(tm)))
		boxes += 1

## the crest of iron on top of a window's grille: a low arch of flat bar, a curl at each side, a knob at the top
func crest(xc: float, y: float, w: float, z: float) -> void:
	var iron := 0x24221f
	var hw := w * 0.32
	var ht := 0.2
	var n := 8
	for k in range(n):                       # the arch, a short bar at a time
		var t := PI * (k + 0.5) / float(n)
		box(xc - hw * cos(t) - 0.03, y + ht * sin(t) - 0.012, z, 0.06, 0.025, 0.015, iron)
	box(xc - hw, y, z, hw * 2.0, 0.025, 0.015, iron)
	for sx in [-1.0, 1.0]:                   # the curls either side: a little ring of four bars
		var cx: float = xc + sx * (hw + 0.09)
		box(cx - 0.06, y, z, 0.12, 0.02, 0.015, iron)
		box(cx - 0.06, y + 0.1, z, 0.12, 0.02, 0.015, iron)
		box(cx + sx * 0.05 - 0.01, y, z, 0.02, 0.12, 0.015, iron)
		box(cx - sx * 0.05 - 0.01, y + 0.05, z, 0.02, 0.07, 0.015, iron)
	box(xc - 0.035, y + ht, z, 0.07, 0.07, 0.02, iron)

## a little pediment over a window: a triangle of moulding standing out of the wall, on a ledge
func pediment(xc: float, y: float, w: float, face: float, key) -> void:
	var ph := 0.26
	var x0 := xc - w / 2.0
	var x1 := xc + w / 2.0
	var zf := face + 0.07
	box(x0 - 0.03, y, face, w + 0.06, 0.06, 0.09, key)
	var yb := y + 0.06
	tri(Vector3(x0, yb, zf), Vector3(x1, yb, zf), Vector3(xc, yb + ph, zf), key, Vector3(0, 0, 1))
	quad(Vector3(x0, yb, face), Vector3(x0, yb, zf), Vector3(xc, yb + ph, zf), Vector3(xc, yb + ph, face), key, Vector3(-ph, w / 2.0, 0).normalized())
	quad(Vector3(xc, yb + ph, face), Vector3(xc, yb + ph, zf), Vector3(x1, yb, zf), Vector3(x1, yb, face), key, Vector3(ph, w / 2.0, 0).normalized())
	boxes += 1

## the iron of an arched opening: uprights up to the curve, a bar at the springing, and with `fan` the rays of a fan
## in the arch (the gate of a doorway)
func arch_grille(x: float, sy: float, w: float, spring: float, z: float, fan := false) -> void:
	var iron := 0x24221f
	var rr := w / 2.0
	var cx := x + rr
	var n := maxi(4, int(round(w / 0.12)))
	for i in range(1, n):
		var bx := x + w * i / float(n)
		var dx := bx - cx
		var top := spring + (0.0 if fan else sqrt(maxf(0.0, rr * rr - dx * dx)) - 0.02)
		box(bx - 0.01, sy, z, 0.02, top - sy, 0.02, iron)
	for by in [sy + 0.12, sy + (spring - sy) * 0.5, spring]:
		box(x, by, z - 0.005, w, 0.025, 0.03, iron)
	var m := 14
	for k in range(m):                       # the curve itself, in flat bar
		var t := PI * (k + 0.5) / float(m)
		box(cx + (rr - 0.02) * cos(t) - 0.04, spring + (rr - 0.02) * sin(t) - 0.012, z, 0.08, 0.025, 0.02, iron)
	if fan:
		for k in range(1, 6):                # the rays, from a half ring at the springing
			var t := PI * k / 6.0
			for j in range(4):
				var rj := 0.12 + (rr - 0.16) * (j + 0.5) / 4.0
				box(cx + rj * cos(t) - 0.015, spring + rj * sin(t) - 0.04, z, 0.03, 0.08, 0.02, iron)
		for k in range(6):
			var t := PI * (k + 0.5) / 6.0
			box(cx + 0.1 * cos(t) - 0.02, spring + 0.1 * sin(t) - 0.01, z, 0.04, 0.025, 0.02, iron)

## the wooden window of an arched opening: jambs and a sill, a transom where the arch springs, a mullion between its
## two leaves, the frame round the half circle and three bars in the fanlight -- the glass is the opening's dark back
func arch_frame(x: float, sy: float, w: float, spring: float, z: float, fc: int) -> void:
	var rr := w / 2.0
	var cx := x + rr
	var t := 0.07
	box(x, sy, z, t, spring - sy, 0.05, fc)
	box(x + w - t, sy, z, t, spring - sy, 0.05, fc)
	box(x, sy, z, w, 0.09, 0.06, fc)
	box(x, spring - 0.04, z, w, 0.07, 0.05, fc)
	box(cx - 0.03, sy, z, 0.06, spring - sy, 0.05, fc)
	box(x + 0.02, sy + (spring - sy) * 0.5, z + 0.01, w - 0.04, 0.035, 0.03, fc)      # (each leaf split in panes)
	for lx in [x + w * 0.25, x + w * 0.75]:
		box(lx - 0.015, sy, z + 0.01, 0.03, spring - sy, 0.03, fc)
	var m := 12
	for k in range(m):                                   # the frame round the half circle
		var a := PI * (k + 0.5) / float(m)
		box(cx + (rr - 0.04) * cos(a) - 0.045, spring + (rr - 0.04) * sin(a) - 0.035, z, 0.09, 0.07, 0.05, fc)
	for k in range(1, 4):                                # the bars of the fanlight
		var a := PI * k / 4.0
		for j in range(3):
			var rj := (rr - 0.06) * (j + 0.5) / 3.0
			box(cx + rj * cos(a) - 0.02, spring + rj * sin(a) - 0.02, z + 0.005, 0.04, 0.04, 0.04, fc)

## a glazed gallery hung on the front of a floor, from x0 to x1 and `d` out: its floor, a panel under the glass, thin
## frames, pale glass with white curtains behind, a head and a little roof of tiles
func _gallery(x0: float, x1: float, d: float, fc: int, y: float, h: float, face: float) -> void:
	var w := x1 - x0
	var yb := y + 0.08
	var yt := y + h - 0.35
	var gy := yb + 0.8
	var glass := 0x9fb4c0
	box(x0 - 0.06, yb - 0.14, face, w + 0.12, 0.14, d + 0.06, fc)                  # its floor, hung off the wall
	box(x0, yb, face + d - 0.05, w, 0.8, 0.05, fc)                                  # the panel under the glass, front and sides
	box(x0, yb, face, 0.05, 0.8, d, fc)
	box(x1 - 0.05, yb, face, 0.05, 0.8, d, fc)
	box(x0 + 0.05, gy, face + d - 0.035, w - 0.1, yt - gy, 0.012, glass)            # the glass
	box(x0 + 0.02, gy, face + 0.05, 0.012, yt - gy, d - 0.1, glass)
	box(x1 - 0.032, gy, face + 0.05, 0.012, yt - gy, d - 0.1, glass)
	box(x0 + 0.1, gy + 0.05, face + d - 0.22, w - 0.2, (yt - gy) * 0.72, 0.012, 0xf2eee6)   # the curtains behind it
	var nm := maxi(2, int(round(w / 0.55)))
	for k in range(nm + 1):                  # the frames: uprights along the front, one at each back corner
		box(x0 + (w - 0.05) * k / float(nm), gy, face + d - 0.06, 0.05, yt - gy, 0.06, fc)
	for sx in [x0, x1 - 0.05]:
		box(sx, gy, face, 0.05, yt - gy, 0.06, fc)
	box(x0, gy + (yt - gy) * 0.62, face + d - 0.055, w, 0.04, 0.05, fc)            # a transom across the top lights
	box(x0, yt, face, w, 0.12, d, fc)                                                # its head
	box(x0 - 0.1, yt + 0.12, face, w + 0.2, 0.08, d + 0.16, 0xb0603e)              # a little roof of tiles

## a lintel of bricks on end over an opening, with the little ears that hang down at each side of it
func lintel(xc: float, y: float, w: float, face: float) -> void:
	box(xc - w / 2.0, y, face - 0.02, w, 0.24, 0.06, "brick")
	for sx in [xc - w / 2.0, xc + w / 2.0 - 0.13]:
		box(sx, y - 0.13, face - 0.02, 0.13, 0.13, 0.06, "brick")

## a little balcony of iron: its slab, the railing round three sides, a band of curls at its foot
## An outside stair climbing along the front from x0 at the floor's level to x1 a floor higher (x1 < x0: it climbs to
## the left), `w` out from the wall: solid steps of grey stone on a slab of the wall's own render (its edge a band up the
## side you see), and an iron rail along its open side.
func _stair(x0: float, x1: float, y: float, rise: float, face: float, w: float, iron: int, key) -> void:
	if absf(x1 - x0) < 0.5 or rise <= 0.0:
		return
	var n := maxi(3, int(ceil(rise / 0.19)))
	var run := (x1 - x0) / float(n)
	var st := rise / float(n)
	for k in range(n):
		var sx := minf(x0 + run * k, x0 + run * (k + 1))
		box(sx, y + st * k - 0.05, face, absf(run) + 0.01, st + 0.05 - 0.04, w, key)
		box(sx - 0.01, y + st * (k + 1) - 0.04, face, absf(run) + 0.03, 0.04, w + 0.02, 0x9a958c)     # the tread
	_bar(Vector2(x0, y - 0.12), Vector2(x1, y + rise - 0.12), face + w + 0.006, 0.3, key)       # the slab's edge
	var rz := face + w - 0.04
	var posts := maxi(4, int(absf(x1 - x0) / 0.12))
	for i in range(posts + 1):
		var t := float(i) / float(posts)
		var px := lerpf(x0, x1, t)
		var k := clampi(int(t * n), 0, n - 1)
		var base := y + st * (k + 1)
		var top_y := y + rise * t + 0.95
		box(px - 0.01, base, rz, 0.02, maxf(0.1, top_y - base), 0.02, iron)
	for by in [0.95, 0.2]:
		_bar(Vector2(x0, y + by), Vector2(x1, y + rise + by), rz + 0.025, 0.04 if by > 0.5 else 0.03, iron)

func balcony(xc: float, y: float, w: float, face: float, deep := 0.38, iron := 0x24221f) -> void:
	var x := xc - w / 2.0
	box(x, y - 0.09, face, w, 0.09, deep, 0xd9d2c2)
	box(x + 0.03, y - 0.14, face, w - 0.06, 0.05, deep - 0.04, 0xc4bdb0)
	var z := face + deep - 0.03
	var n := maxi(6, int(round(w / 0.115)))
	for i in range(n + 1):
		box(x + (w - 0.02) * i / n, y, z, 0.02, 0.95, 0.02, iron)
	for by in [0.02, 0.2, 0.93]:
		box(x, y + by, z - 0.005, w, 0.03, 0.03, iron)
	for i in range(n):
		box(x + (w - 0.02) * (i + 0.5) / n - 0.025, y + 0.08, z, 0.07, 0.07, 0.015, iron)
	for sx in [x, x + w - 0.02]:
		for k in range(1, 3):
			box(sx, y, face + (deep - 0.03) * k / 3.0, 0.02, 0.95, 0.02, iron)
		for by in [0.02, 0.2, 0.93]:
			box(sx, y + by, face, 0.03, 0.03, deep, iron)

## a pair of plank doors (a garage's), set back in their hole: boards, iron straps, a grille along the top of each leaf
func plank_doors(x: float, w: float, h: float, face: float, wood: int) -> void:
	var z := face - 0.2
	var dark := 0x6f4a1c
	box(x, 0.0, z - 0.04, w, h, 0.04, "w%d" % wood)
	for i in range(1, int(w / 0.19) + 1):                         # the joints between the boards
		box(x + i * 0.19 - 0.006, 0.0, z, 0.012, h - 0.5, 0.004, dark)
	box(x + w / 2.0 - 0.02, 0.0, z, 0.04, h, 0.012, dark)          # where the two leaves meet
	for leaf in range(2):
		var lx := x + leaf * w / 2.0
		box(lx + 0.12, h - 0.46, z, w / 2.0 - 0.24, 0.34, 0.01, 0x1c1a18)          # the grille at the top
		for i in range(1, int((w / 2.0 - 0.24) / 0.1)):
			box(lx + 0.12 + i * 0.1, h - 0.46, z + 0.01, 0.018, 0.34, 0.012, 0x3a342c)
		for sy in [0.45, h * 0.52]:                               # iron straps, with their studs
			box(lx + 0.05, sy, z, w / 2.0 - 0.1, 0.07, 0.012, 0x2e2a25)
			for i in range(5):
				box(lx + 0.14 + i * (w / 2.0 - 0.28) / 4.0 - 0.02, sy + 0.015, z + 0.012, 0.04, 0.04, 0.012, 0x15130f)
	box(x - 0.02, 0.0, z - 0.02, 0.08, h, 0.14, dark)              # the frame
	box(x + w - 0.06, 0.0, z - 0.02, 0.08, h, 0.14, dark)
	box(x, h - 0.08, z - 0.02, w, 0.08, 0.14, dark)

## a street door of varnished wood: two leaves with raised panels and a turned lattice above them, a fanlight with bars
func wood_door(x: float, y: float, w: float, h: float, z: float, wood: int) -> void:
	var dark := 0x8a5a1e
	var fan := 0.38
	box(x - 0.09, y, z, w + 0.18, h + fan + 0.1, 0.07, dark)       # the frame
	box(x, y, z + 0.05, w, h, 0.04, "w%d" % wood)
	box(x + w / 2.0 - 0.012, y, z + 0.09, 0.024, h, 0.008, dark)
	for leaf in range(2):
		var lx := x + leaf * w / 2.0 + 0.07
		var lw := w / 2.0 - 0.14
		box(lx, y + 0.12, z + 0.09, lw, 0.62, 0.02, 0xb58a4a)                      # the lower panel, raised
		box(lx + 0.05, y + 0.17, z + 0.11, lw - 0.1, 0.52, 0.012, wood)
		box(lx, y + 0.86, z + 0.09, lw, h - 1.0, 0.012, 0x7a4f1a)                  # the lattice
		for i in range(1, int(lw / 0.08)):
			box(lx + i * 0.08, y + 0.86, z + 0.1, 0.02, h - 1.0, 0.014, 0xb58a4a)
		for i in range(1, int((h - 1.0) / 0.16)):
			box(lx, y + 0.86 + i * 0.16, z + 0.1, lw, 0.02, 0.014, 0xb58a4a)
	box(x + w / 2.0 - 0.1, y + h * 0.48, z + 0.1, 0.07, 0.07, 0.04, 0xd8c04a)      # the knob, in the middle as they are here
	box(x, y + h + 0.04, z + 0.05, w, fan, 0.02, 0x1c1a18)         # the fanlight
	for i in range(1, int(w / 0.1)):
		box(x + i * 0.1, y + h + 0.04, z + 0.07, 0.018, fan, 0.012, 0x3a342c)

# ---------------- Calle de Alemania, 7 ----------------
## Catastro 4294305VJ5649S: built in 2000, 285 m2 -- a store of 123 m2 and a hall of 19 on the ground floor, the home
## (143 m2) above. A straight front of 10.75 m on a plot that leans to the left as it goes back 14 m; the upper floor
## flies over the pavement. From Catastro's photo of the front and the user's video (referencias/calle-alemania):
## white render over a skirting of tan brick, a brick pier at the left corner; the plank doors of the store, a barred
## window, and at the right the porch with the door at the back of it, under a ceiling of boards. Upstairs, three
## window-doors under brick lintels, each with its iron balcony. Deep eaves on wooden brackets.
func _alemania_7() -> void:
	var L := length
	var G := 2.9                    # the ground floor, up to the beam the upper one stands on
	var F := 3.2                    # the floor of the upper storey
	var T := 6.2                    # the top of the walls
	var FLY := 0.6                  # how far the upper floor comes out over the pavement
	var wood := 0xa98548
	var garage := Rect2(0.6, -0.4, 3.45, 3.0)                 # (to y = 2.6)
	var win := Rect2(4.75, 0.95, 1.5, 1.45)
	var porch := Rect2(7.75, -0.4, 2.55, 3.15)                # (to y = 2.75)
	# --- the ground floor ---
	wall(0.0, L, 0.9, G, 0.0, 0.3, [garage, win, porch], "render")
	wall(0.0, L, -1.4, 0.9, 0.035, 0.335, [garage, porch], "brick")                # the skirting (and on down, where the street falls away)
	box(0.0, -1.4, -0.3, 0.45, G + 1.4, 0.36, "brick")                             # the pier at the corner
	box(0.5, -1.4, -0.3, 3.65, 1.4, 0.42, 0x9a958c)                               # the threshold of the store
	plank_doors(garage.position.x, garage.size.x, 2.6, 0.0, wood)
	lintel(garage.position.x + garage.size.x / 2.0, 2.62, garage.size.x + 0.3, 0.0)
	window(win.position.x, win.position.y, win.size.x, win.size.y, 0.0, 0.75)
	grille(win.position.x - 0.06, win.position.y - 0.08, win.size.x + 0.12, win.size.y + 0.14, 0.0)
	lintel(win.position.x + win.size.x / 2.0, win.end.y + 0.03, win.size.x + 0.4, 0.0)
	box(6.72, 1.25, 0.0, 0.5, 0.36, 0.03, 0xbdb9ae)                               # the meters, behind their grey door
	for i in range(2):
		box(6.8 + i * 0.2, 1.42, 0.03, 0.13, 0.1, 0.004, 0x4a4d50)
	box(7.33, 1.4, 0.0, 0.24, 0.34, 0.11, 0x24221f)                               # the letter box
	box(7.3, 1.72, 0.0, 0.3, 0.05, 0.14, 0x24221f)
	# --- the porch: floor, three walls with the skirting carried round, a ceiling of boards; the door at the back ---
	var deep := 1.3
	box(porch.position.x, -1.4, -deep, porch.size.x, 1.45, deep + 0.12, 0xb9b2a6)                  # granite underfoot
	box(porch.position.x, 0.05, -deep, porch.size.x, 0.13, 0.3, 0xb9b2a6)                          # the doorstep
	box(porch.position.x - 0.2, 0.9, -deep - 0.2, 0.2, G - 0.9, deep - 0.1, "render")              # left wall
	box(porch.position.x - 0.2, -0.2, -deep - 0.2, 0.235, 1.1, deep - 0.1, "brick")
	box(porch.end.x, 0.9, -deep - 0.2, 0.2, G - 0.9, deep - 0.1, "render")                         # right wall
	box(porch.end.x - 0.035, -0.2, -deep - 0.2, 0.235, 1.1, deep - 0.1, "brick")
	box(porch.position.x, 0.9, -deep - 0.2, porch.size.x, G - 0.9, 0.2, "render")                  # the back
	box(porch.position.x, -0.2, -deep - 0.2, porch.size.x, 1.1, 0.235, "brick")
	wood_door(8.55, 0.18, 1.25, 2.1, -deep, 0xa27a40)
	box(porch.position.x - 0.2, 2.75, -deep, porch.size.x + 0.65, 0.15, deep + FLY, 0x9a7646)      # the ceiling of boards, out to the edge of the floor above
	for i in range(1, int((deep + FLY) / 0.16)):
		box(porch.position.x - 0.2, 2.745, -deep + i * 0.16, porch.size.x + 0.65, 0.006, 0.012, 0x6f5630)
	# --- the beam, and the upper floor flying out on it ---
	box(0.0, G, -0.3, L, F - G, 0.3 + FLY, "render")
	box(0.0, G - 0.13, 0.0, porch.position.x - 0.2, 0.13, FLY * 0.5, 0xe9dcc0)                     # the moulding under its edge
	var doors: Array = []
	for xc in [2.3, 5.3, 8.3]:
		doors.append(Rect2(xc - 0.65, F + 0.04, 1.3, 2.26))
	wall(0.0, L, F, T, FLY, FLY, doors, "render")
	for r in doors:
		var d: Rect2 = r
		window(d.position.x, d.position.y, d.size.x, d.size.y, FLY, 0.78)
		lintel(d.position.x + d.size.x / 2.0, d.end.y + 0.03, d.size.x + 0.5, FLY)
		balcony(d.position.x + d.size.x / 2.0, F + 0.02, 2.0, FLY)
	box(L - 0.22, -0.1, 0.0, 0.09, G + 0.1, 0.09, 0xf1eee6)                                        # the downpipe
	box(L - 0.22, G, FLY, 0.09, T - G, 0.09, 0xf1eee6)
	# --- the eaves: brackets of wood, a soffit of tiles, then the roof ---
	box(0.0, T, 0.0, L, 0.24, FLY, "render")
	var eave := FLY + 0.7
	for i in range(int(L / 0.56) + 1):
		box(0.12 + i * 0.56, T, FLY, 0.09, 0.17, 0.62, 0x5a3a22)
	box(-0.15, T + 0.17, FLY - 0.1, L + 0.3, 0.05, 0.8, 0x9c5a3e)
	box(-0.18, T + 0.2, eave - 0.06, L + 0.36, 0.09, 0.08, 0xb0603e)                               # the ends of the first row of tiles
	# The plot leans: the left side wall runs back from (0, 0) to (3.12, -14.87), the right from (10.75, 0) through
	# (11.25, -6.69) to (11.73, -13.08). The ridge runs parallel to the street, 6.5 m back.
	var ey := T + 0.26              # the roof at the edge of the eaves
	var ry := T + 2.2               # ...and at the ridge
	var rz := -6.5
	var e0 := Vector3(-0.18, ey, eave); var e1 := Vector3(L + 0.18, ey, eave)
	var r0 := Vector3(1.2, ry, rz); var r1 := Vector3(11.4, ry, rz)
	var b0 := Vector3(2.95, T + 0.2, -15.0); var b1 := Vector3(11.9, T + 0.2, -13.2)
	var run_f := (r0 - e0).length()
	var run_b := (b0 - r0).length()
	quad(e0, e1, r1, r0, "tiles", Vector3(0, 0.95, 0.3), [Vector2(e0.x, run_f) / 1.6, Vector2(e1.x, run_f) / 1.6, Vector2(r1.x, 0) / 1.6, Vector2(r0.x, 0) / 1.6])
	quad(r0, r1, b1, b0, "tiles", Vector3(0, 0.95, -0.3), [Vector2(r0.x, 0) / 1.6, Vector2(r1.x, 0) / 1.6, Vector2(b1.x, run_b) / 1.6, Vector2(b0.x, run_b) / 1.6])
	box(1.1, ry - 0.04, rz - 0.09, 10.4, 0.1, 0.18, 0xb0603e)                                      # the ridge tiles
	# the side walls and the back, a hand's breadth inside the plot's edge (the neighbours' own walls stand on it)
	var slope_f := (ry - ey) / (eave - rz)
	var top0 := ey + eave * slope_f - 0.06                    # the roof over the front wall
	var inl := 0.06
	var st = _tool("render")
	var l0 := Vector3(inl, -1.4, 0.0); var l2 := Vector3(3.12 + inl, -1.4, -14.87 + inl)
	var lt0 := Vector3(inl, top0, 0.0); var lt1 := Vector3(1.37 + inl, ry - 0.06, rz); var lt2 := Vector3(3.12 + inl, T + 0.14, -14.87 + inl)
	var ln := Vector3(-1.0, 0.0, -0.21)
	_tri(st, l0, l2, lt2, ln.normalized()); _tri(st, l0, lt2, lt1, ln.normalized()); _tri(st, l0, lt1, lt0, ln.normalized())
	var q0 := Vector3(L - inl, -1.4, 0.0); var q2 := Vector3(11.73 - inl, -1.4, -13.08 + inl)
	var qt0 := Vector3(L - inl, top0, 0.0); var qt1 := Vector3(11.24 - inl, ry - 0.06, rz); var qt2 := Vector3(11.73 - inl, T + 0.14, -13.08 + inl)
	var qn := Vector3(1.0, 0.0, 0.075)
	_tri(st, q0, q2, qt2, qn.normalized()); _tri(st, q0, qt2, qt1, qn.normalized()); _tri(st, q0, qt1, qt0, qn.normalized())
	quad(l2, q2, qt2, lt2, "render", Vector3(0.2, 0.0, -1.0))
	_acera(L)

# ---------------- a house from its description ----------------
# Most houses need no function of their own: a description is enough (SPECS, below). What it says:
#   "floors": one entry for each storey, from the ground up:
#       "wall": what it is made of -- a colour (painted render) or a kind of masonry ("brick", "brick_red", "stone"...)
#       "plinth": [how high, of what] -- a skirting (on an upper floor: the apron under its windows)
#       "fly": how far this floor's wall stands out over the pavement (the floors above keep it unless they say otherwise)
#       "h": the height of the ground floor (3.0 if not given; the upper ones share out the rest, up to the house's `h` in the bake)
#       "open": its openings, each [kind, where along the front (0 at its left end as you face it .. 1), how wide, ...]:
#           ["win", at, w, sill, h, {...}]   a window          ["bal", at, w, h, {...}]   a window-door with its balcony
#           ["door", at, w, h, {...}]        a street door     ["gar", at, w, h, {...}]   a garage or store door
#           ["shop", at, w, h, {...}]        a shop window, glass from knee height ("f" its frame's colour)
#         and in {...}: "g" a grille ("bars", "lattice", "tijera": folding, on a window or a door), "b" the blind's colour, "d" how far down it is (0..1), "f" the
#         frame's colour, "s" a surround (colour or masonry) + "sb" its width, "l": "brick" a lintel of bricks on end,
#         "bal" a low rail on a window's sill ("iron", "white"), "rem" (1) a crest of iron on top of the grille (bars; on an
#         arc the bars follow its curve, and rem makes a fan in it), "fr" a little pediment of that colour over the window, "k" the kind of door ("wood", "metal", "curtain";
#         "planks", "roller", "sect", "metal"), "c" its colour, "bw" a balcony's width, "nb" no balcony of its own
#       "terrace": [from, to, how deep, awning colour or -1, (the railing's colour)] -- one long balcony, under an awning
#       "signs": [[from, to, colour, what it says, the letters' colour], ...] -- the boards over the shops. They say what
#           is sold, never whose it is: the real shops' names are not ours to use
#       "awnings": [[from, to, colour], ...] -- over a shop window
#       "plates": [[at, y, kind, z, colour, style, lado], ...] -- a notice on the front, its middle at (at, y) and z out from the
#           wall (on a window's grille: about 0.12): "sevende"/"sealquila" (a board for sale or to let: colour is its
#           band, or with style 1 its letters on a white board), "vado" (the town's plate for a garage way), "noaparcar"
#           (the yellow one people paint themselves), "papel" (a sheet taped to a gate, written by hand). colour -1 and
#           style 0 are the usual. lado 1: on the house's longest wall to another street instead (at along it,
#           from its left end as you face it). In the short form: "cartel at y kind [z=..] [c=colour] [t=1] [lado=1]"
#       "band": a string course at its foot, of this colour or masonry
#       "panels": [[from, to, what, plinth], ...] -- a stretch of this floor's wall in another render or masonry (where one
#           wall runs across two buildings); plinth as above, null for none, "same" for the floor's own.
#           In the short form: "paño <from> <to> wall=<what> [plinth=<height>:<what>, or plinth=0 for none] [out=<m>]"; out= makes
#           it a body standing that far out of the wall (a bay of brick up the front), with its openings in its face; r=<m>
#           rounds its two front corners
#   "eaves": "tiles" (the plain edge of the roof), "brackets" (deep, on wooden brackets), "cornice" (a moulded one), "flat";
#     "pinon<" / "pinon>": the roof falls along the front, from its high end at the left / right to its low end, the
#     front cut to that slope (the saw-tooth of a row of mirrored pairs, each pair a gable to the street: the Calle de
#     Úrsula Mayorga; the user, 30 Nov 2026: "la mayoría los tienen en zigzag"). The walls rise to `h` at the low end.
#   "tol": how far off the straight line of the front the plot's own outline may wander and still be the front
# Walls that give on to another street get the same materials and a plain row of the house's own windows.
const SLOPE := 0.27
var _folds := PackedFloat32Array()
var _rz := -6.0                 # where the ridge is (z, in the house's frame)
var _ey := 0.0                  # the roof at the edge of the eaves...
var _ez := 0.3                  # ...and where that edge is
var _flat_roof := false
var _slope := SLOPE              # the pitch of this house's roof: SLOPE, or what its line "pend <rise per metre>" says
var _gable := 0                 # eaves "pinon<" / "pinon>": the roof falls along the front (-1 high at its left end, 1 at its right)
var _rise := 0.0                # ...and how much higher it stands at its high end
var _hip := 0                   # "faldon": the roof hipped at its left end (1), its right end (2) or both (3)...
var _hx0 := 0.0                 # ...the plot's ends there (x, in the house's frame)
var _hx1 := 0.0
var _flank := false             # the side front being built is the house's longest to another street (its notices: lado=1)
var _ring := PackedVector2Array()     # the outline of the piece of the plot whose walls are being built (_plain: its corners)
var _roof_key := "tiles"        # what the sloping roof is laid in: "tiles", or "uralita" (the line "uralita")
var _bordillos: Array = []       # where its kerb is drawn back ("bordillo" lines): [x, z, r, at its left end, at its right]
var _acera_max := 11.0          # how far off the road its pavement may reach (an "acera" line)
var _alero := -1                # the eaves' course of tiles painted with lime, this colour ("cal", or the line "alero=<colour>"); -1: bare tiles
var _pretil_c := -1               # a flat roof's parapet pierced in a lattice of this colour (the line "pretil=<colour>"); -1: a plain one
var _pretil_h := 0.7            # ...and how high it stands over the coping
var _pretil_post = 0xf2efe6     # ...and what its posts are of: the top floor's own wall
var _top_runs: Array = []       # the stretches of the front [x0, x1] with a flat roof's coping and parapet over them: all of it but
                                # where a "gar … k=hueco" of the ground floor runs up over the top of the wall (a gap left for
                                # whoever has the place: the site fences of the lot on the Calle de la Plata, the gates of a shortcut)
static var TRY := {}            # id -> a line in the short form, for trying one out (the self-test's `casas prueba`): read before the tables

func _mat(spec):
	if spec is int:
		return "r%d" % spec
	return String(spec)

## a value written in a house's short description: a colour (six hex digits), a number, or a word
static func _word(s: String):
	if s.length() == 6 and s.is_valid_hex_number():
		return s.hex_to_int()
	if s.is_valid_float():
		return s.to_float()
	return s

## The short way of describing a house (casas_calles.gd): [eaves, the ground floor, the floor above, ...], each floor a
## line of pieces separated by "|". The first piece is the floor itself: wall=<colour or masonry> plinth=<height>:<what>
## fly=<m> h=<m> band=<what>. The others are what is in it:
##     win <at> [w sill h]      bal <at> [w h]      door <at> [w h]      gar <at> [w h]      shop <at> [w h]
##     arc <at> [w sill h]   (an arched bay set into the wall, a loggia: s= its ring, sb= how wide, d= how deep, bal=iron a rail,
##                            f=<colour> a window of wood inside it, g=bars its iron; sq=1 a square top: a porch or doorway
##                            let into the house, gh=<m> a low iron gate across it, bd=<colour> a door at its back, bg=<colour> a garage gate)
##     sign <from> <to> <colour> <WORDS_LIKE_THIS> <letters' colour>      awn <from> <to> <colour>
##     ter <from> <to> <deep> <awning colour or -1> [railing colour]
##     teja <from> <to> [deep] [y=<m>]   (a tejadillo: a strip of tiled roof leaning out over the doors, its foot y up the wall)
##     mir <from> <to> [deep] [c=frame]   (a glazed gallery hung on the floor's front, a mirador)
##     pintada <at> [room]   (graffiti in the photo: props.gd paints a peña's tag there, one of the town's sixty)
##     parche <at> [w sill h] wall=<what> [k=chapa]   (a patch of other brick or render laid on the wall: a window walled up, a mend;
##           k=chapa: corrugated sheet, with its ribs)
## <at> may be several places at once (.2,.5,.8); what is left out takes the usual size; options are key=value as in
## the long form (g=bars b=8a6a4a d=0.5 f=... s=... sb=... l=brick bal=iron k=curtain c=... bw=... nb=1).
##     oc <at> [across sill]   (a round window, an óculo: s= the ring round it -- brick if nothing is said --, sb= how
##                              wide, f= its frame's colour. It is laid on the wall: no hole is cut for it)
## and a door or a gate may be k=clavos: two leaves of wooden panels (cuarterones) with rows of big nail heads.
## A floor written "=" is the one below it again. "tol=0.9" and "trim=<colour>" may stand as lines of their own.
## The eaves "cal" are the plain ones of tiles with their course on edge and the ends of the first row painted with
## lime, as in the old streets of Camuñas (Principal, 7 Dec 2026); a line "alero=<colour>" paints them that colour
## under any eaves.
## A line "pretil=<colour>" or "pretil=<colour>:<height>" pierces a flat roof's parapet: over the coping, a lattice of
## rhombs of that colour between posts of the wall's own render (the blue one on the Plaza Ramón y Cajal).
## A line that begins "lado " is a floor of the house's longest wall to another street, ground floor first, written the
## same way (positions along that wall from its left end as you face it; its notices, signs, awnings and lean-tos go on it). Without them that wall
## gets a plain row of the house's own windows; a floor written "lado wall=..." with nothing else is a blank wall.
## A line "ciego" makes every side to another street a blank wall (the ones the "lado" lines do not reach too).
## A line "tierra" lays no pavement before its walls: bare earth to the road, as on a country road with its ditch (the
## yards of the Camino de las Sierras, the user, 5 Dec 2026).
## A line "explanada <asfalto|grava|solado|hormigon> [from to [depth [from z]]]" (depth: at most so far out, 60 m if not given) lays a forecourt from the foot of the front out to the street's own
## pavement wherever the house's pavement does not reach (a front more than 11 m from the road), with no kerb: the way in
## for a car to a nave or a shop set back from the road (the Carretera Antigua, the user, 6 Dec 2026). A line
## "vado <from> <to>" lays the house's own pavement in asphalt there, with no kerb, before a garage door.
## A line "bordillo <x> <z> <r> <a> <b>" draws the kerb back in front of the wall whose middle is within <r> m of that
## spot of the map: <a> metres at its left end, <b> at its right (where the pavements at both sides have theirs further
## in than the road's edge: the user, 25 Dec 2026, «hay algunas aceras que parecen hechas a trozos»).
## A line "acera <far>" lets its pavement reach a road up to <far> m off (11 if it does not say). A line
## "losa <x0> <x1> <x2> <x3> <z>" paves a gap beside the front: from x0..x1 at <z> m out from its wall's line to x2..x3
## at the road's edge, kerb and all (_tapa_hueco).
## A line "pend <rise per metre>" pitches its roof steeper than the town's 0.27 (0.1-0.8; 0.45 an old tiled roof seen from
## the road, the Carretera Antigua, 6 Dec 2026).
## A line "uralita" lays the roof in grey corrugated fibre cement instead of tiles (naves, farms, stores: the user,
## 1 Dec 2026), with a plain grey edge for its eaves.
## A line "chapa <colour>" lays it in corrugated sheet painted that colour (the red sheds of the Camino de las Sierras,
## 5 Dec 2026), with an edge of the same colour.
## A line "faldon <" / "faldon >" / "faldon <>" hips the roof at its left / right / both ends (as you face the front):
## it falls to that side too, and the wall there stops straight at the eaves instead of rising to a gable. For a
## corner whose side shows no gable to the other street (the user, 30 Nov 2026, of the Fray Petronillo Cobo: the
## gables there read as a saw-tooth that is not in the photos, "olvídalos para siempre a no ser que lo especifique").
## A line "chimenea <at> <z> [h]" stands a brick stack with its cap on the roof, <at> along the front and <z> m out from it
## (behind it is below 0), h over the tiles (0.95): the rows of Salvador Dalí and Guzmán el Bueno (Texturas, 28 Dec 2026). With it,
## "parche ... k=aire" is an air conditioner's box hung on the wall, and gc=<colour> on a window with g=bars paints its bars.
## A line that begins "quiebro " is a floor of the wall that carries the front on past a bend of the street (a street
## side that starts at an end of the front and runs on along it), written like a "lado" line, from its left end as you
## face it. For a house whose "lado" lines belong to a longer wall on another street (sanisidro_34, 25 Nov 2026).
## A line that begins "costado <x>,<z> " is a floor of a wall that gives on to no street (on a garden, a yard, seen over
## its fence), written like a "lado" line: <x>,<z> is a point near the middle of that wall in the house's own frame (x
## along the front from its left end, z out from it, so behind the front is below 0). That wall is built as a front of
## its own then, its places from its left end as you face it, with no street pavement laid along it. For the end house of
## the Calle de las Viñas on its corner garden (the user, 5 Dec 2026: «La esquina es muy distinta»).
static func _unpack(a: Array) -> Dictionary:
	var spec := {"eaves": String(a[0]), "floors": []}
	var usual := {"win": [1.1, 1.0, 1.2], "bal": [1.1, 2.2], "door": [1.1, 2.3], "gar": [2.8, 2.6], "shop": [3.0, 2.6], "arc": [1.6, 0.1, 2.4]}
	for i in range(1, a.size()):
		var line := String(a[i])
		var into := "floors"
		if line.begins_with("lado "):              # a floor of the long side to another street, from the photos (see the docs)
			into = "flank"
			line = line.substr(5).strip_edges()
			if not spec.has("flank"):
				spec["flank"] = []
		if line.begins_with("quiebro "):           # a floor of the wall that carries the front on past a bend (see the docs)
			into = "turn"
			line = line.substr(8).strip_edges()
			if not spec.has("turn"):
				spec["turn"] = []
		if line.begins_with("costado "):           # a floor of one wall off the street, on a garden or a yard (see the docs)
			var at_w := line.substr(8).strip_edges().get_slice(" ", 0)
			into = "costado " + at_w
			line = line.substr(8).strip_edges().substr(at_w.length()).strip_edges()
			if not spec.has(into):
				spec[into] = []
				if not spec.has("costados"):
					spec["costados"] = []
				spec["costados"].append(into)
		if line.begins_with("faldon "):          # the roof hipped at an end (see the docs)
			var hw := line.substr(7).strip_edges()
			spec["hip"] = (1 if hw.contains("<") else 0) + (2 if hw.contains(">") else 0)
			continue
		if line == "ciego":                     # every side to another street a blank wall (huts, sheds: Texturas, 23 Nov 2026)
			spec["blind"] = true
			continue
		if line == "tierra":                    # no pavement before it: bare earth to the road (see the docs)
			spec["tierra"] = true
			continue
		if line.begins_with("explanada"):      # a forecourt out to the street (see the docs)
			var ew := line.split(" ", false)
			if not spec.has("explanadas"):
				spec["explanadas"] = []
			spec["explanadas"].append([String(ew[1]) if ew.size() > 1 else "asfalto", String(ew[2]).to_float() if ew.size() > 3 else 0.0, String(ew[3]).to_float() if ew.size() > 3 else 1.0, String(ew[4]).to_float() if ew.size() > 4 else 60.0, String(ew[5]).to_float() if ew.size() > 5 else 0.0])
			continue
		if line.begins_with("vado "):           # the house's own pavement laid in asphalt with no kerb, from to (see the docs)
			var vw := line.split(" ", false)
			if vw.size() > 2:
				if not spec.has("vados"):
					spec["vados"] = []
				spec["vados"].append([String(vw[1]).to_float(), String(vw[2]).to_float()])
			continue
		if line.begins_with("bordillo "):       # the kerb drawn back before one wall (see the docs)
			var bw := line.split(" ", false)
			if bw.size() > 5:
				if not spec.has("bordillos"):
					spec["bordillos"] = []
				spec["bordillos"].append([bw[1].to_float(), bw[2].to_float(), bw[3].to_float(), bw[4].to_float(), bw[5].to_float()])
			continue
		if line.begins_with("acera ") or line.begins_with("losa "):      # how far off the road may be, and a gap beside the front (see the docs)
			var aw := line.split(" ", false)
			if aw[0] == "acera" and aw.size() > 1:
				spec["acera_max"] = aw[1].to_float()
			elif aw[0] == "losa" and aw.size() > 5:
				if not spec.has("losas"):
					spec["losas"] = []
				spec["losas"].append([aw[1].to_float(), aw[2].to_float(), aw[3].to_float(), aw[4].to_float(), aw[5].to_float()])
			continue
		if line.begins_with("pend ") and line.substr(5).strip_edges().is_valid_float():    # a steeper (or flatter) roof than the town's 0.27 (Texturas, 6 Dec 2026:
			spec["pend"] = clampf(line.substr(5).strip_edges().to_float(), 0.1, 0.8)    # the long old tiled buildings of the Carretera Antigua «salen planos desde la calle»)
			continue
		if line.begins_with("chimenea "):        # a brick stack on the roof (see the docs)
			var cw := line.split(" ", false)
			if cw.size() > 2:
				if not spec.has("chimeneas"):
					spec["chimeneas"] = []
				spec["chimeneas"].append([cw[1].to_float(), cw[2].to_float(), cw[3].to_float() if cw.size() > 3 else 0.95])
			continue
		if line == "uralita":                   # a roof of corrugated fibre cement (Texturas, 1 Dec 2026)
			spec["roof"] = "uralita"
			continue
		if line.begins_with("chapa ") and line.substr(6).strip_edges().is_valid_hex_number():    # a roof of painted sheet (5 Dec 2026)
			spec["roof"] = "chapa_" + line.substr(6).strip_edges()
			continue
		if line == "=":
			spec[into].append(spec[into][-1])
			continue
		if line.begins_with("pretil="):            # a flat roof's parapet pierced in a lattice (see the docs)
			var pv := line.substr(7).strip_edges()
			spec["pretil"] = [pv.get_slice(":", 0).hex_to_int(), pv.get_slice(":", 1).to_float() if ":" in pv else 0.7]
			continue
		if line.begins_with("tol=") or line.begins_with("trim=") or line.begins_with("alero="):
			spec[line.get_slice("=", 0)] = _word(line.get_slice("=", 1))
			continue
		var segs := line.split("|")
		var f := {"open": []}
		for tok in segs[0].split(" ", false):
			var key := tok.get_slice("=", 0)
			var val := tok.get_slice("=", 1)
			match key:
				"wall", "band":
					f[key] = _word(val)
				"plinth":
					if val.get_slice(":", 0).to_float() > 0.0 and val.contains(":"):
						f["plinth"] = [val.get_slice(":", 0).to_float(), _word(val.get_slice(":", 1))]
					# (else "plinth=0" on a floor: no skirting -- it used to give a null material and stop the whole build; 8 Dec 2026)
				"fly", "h":
					f[key] = val.to_float()
		for s in range(1, segs.size()):
			var t := segs[s].strip_edges().split(" ", false)
			if t.is_empty():
				continue
			var kind := t[0]
			var words: Array = []
			var o := {}
			for k in range(1, t.size()):
				if "=" in t[k]:
					o[t[k].get_slice("=", 0)] = _word(t[k].get_slice("=", 1))
				else:
					words.append(t[k])
			match kind:
				"sign":
					if not f.has("signs"):
						f["signs"] = []
					f["signs"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).hex_to_int(), String(words[3]).replace("_", " "), String(words[4]).hex_to_int()])
				"cartel":                         # a notice: cartel at y kind (sevende, sealquila, vado, noaparcar, papel) [z=out] [c=colour] [t=1] [lado=1]
					if not f.has("plates"):
						f["plates"] = []
					f["plates"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]), float(o.get("z", 0.04)), int(o.get("c", -1)), int(o.get("t", 0)), int(o.get("lado", 1 if into != "floors" else 0))])
				"awn":
					if not f.has("awnings"):
						f["awnings"] = []
					f["awnings"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).hex_to_int()])
				"paño", "pano":                   # a stretch of this floor's wall in another render: paño from to wall=... [plinth=h:what or 0]
					if not f.has("panels"):
						f["panels"] = []
					var pp = "same"
					if o.has("plinth"):
						var ps := str(o["plinth"])
						pp = null if ps.to_float() <= 0.0 else [ps.get_slice(":", 0).to_float(), _word(ps.get_slice(":", 1))]
					f["panels"].append([String(words[0]).to_float(), String(words[1]).to_float(), o.get("wall", 0xf2efe6), pp, float(o.get("out", 0.0)), float(o.get("r", 0.0))])
				"parche":                         # a patch of other brick or render on the wall: parche <at>[,<at>...] [w sill h] wall=<what>
					if not f.has("patches"):
						f["patches"] = []
					for at in String(words[0]).split(","):
						f["patches"].append([at.to_float(), String(words[1]).to_float() if words.size() > 1 else 1.0, String(words[2]).to_float() if words.size() > 2 else 0.6, String(words[3]).to_float() if words.size() > 3 else 1.5, o.get("wall", 0xe8e0d0), String(o.get("k", ""))])
				"mir":                            # a glazed gallery hung on the wall: mir <from> <to> [deep] [c=its frame]
					if not f.has("galleries"):
						f["galleries"] = []
					f["galleries"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).to_float() if words.size() > 2 else 0.6, int(o.get("c", 0x5a4030))])
				"pintada":                        # graffiti seen in the photo: pintada <at> [room]; a peña's tag goes there (props.gd)
					if not f.has("tags"):
						f["tags"] = []
					f["tags"].append([String(words[0]).to_float(), String(words[1]).to_float() if words.size() > 1 else 3.0])
				"teja":                           # a little lean-to of tiles over the doors: teja <from> <to> [deep] [y=its foot on the wall]
					if not f.has("tejas"):
						f["tejas"] = []
					f["tejas"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).to_float() if words.size() > 2 else 0.6, float(o.get("y", -1.0))])
				"esc":                            # an outside stair up the front to the floor above: esc <from> <to> [w=how far out] [c=its rail]
					if not f.has("stairs"):
						f["stairs"] = []
					f["stairs"].append([String(words[0]).to_float(), String(words[1]).to_float(), float(o.get("w", 0.9)), int(o.get("c", 0x24221f))])
				"frontis":                        # a shaped parapet over the top floor, stepping up to the middle: frontis <from> <to> <h> [steps=2] [c=its coping]
					if not f.has("frontis"):
						f["frontis"] = []
					f["frontis"].append([String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).to_float() if words.size() > 2 else 1.2, int(o.get("steps", 2)), o.get("c", "brick_red")])
				"maceta":                         # planters on the pavement before the front: maceta <at>[,<at>...] [d=how far out] [v=props.gd maceton variant]
					if not f.has("macetas"):
						f["macetas"] = []
					for at in String(words[0]).split(","):
						f["macetas"].append([at.to_float(), float(o.get("d", 0.9)), int(o.get("v", 3))])
				"oc":                             # a round window: oc <at>[,<at>...] [across sill] [s=its ring] [sb=how wide] [f=its frame]
					if not f.has("oculi") and not words.is_empty():
						f["oculi"] = []
					for at in (String(words[0]).split(",") if not words.is_empty() else PackedStringArray()):
						f["oculi"].append([at.to_float(), String(words[1]).to_float() if words.size() > 1 else 0.7, String(words[2]).to_float() if words.size() > 2 else 1.2, o.get("s", "brick"), float(o.get("sb", 0.14)), int(o.get("f", 0xf1eee6))])
				"ter":
					var tr: Array = [String(words[0]).to_float(), String(words[1]).to_float(), String(words[2]).to_float(), -1 if String(words[3]) == "-1" else String(words[3]).hex_to_int()]
					if words.size() > 4:
						tr.append(String(words[4]).hex_to_int())
					f["terrace"] = tr
				_:
					if not usual.has(kind) or words.is_empty():
						continue
					var sizes: Array = (usual[kind] as Array).duplicate()
					for k in range(mini(sizes.size(), words.size() - 1)):
						sizes[k] = String(words[k + 1]).to_float()
					for at in String(words[0]).split(","):
						f["open"].append([kind, at.to_float()] + sizes + [o])
		spec[into].append(f)
	return spec

func _dark(hex: int, by := 0.25) -> int:
	return Parts.col(hex).darkened(by).to_rgba32() >> 8

func tri(a: Vector3, b: Vector3, c: Vector3, key, n: Vector3, uvs = null) -> void:
	if _dry and key is int:
		return
	var st = _tool(key)
	if _dry and st is Acc:
		st.used = true
		return
	_tri(st, _xf * a, _xf * b, _xf * c, (_xf.basis * n).normalized(), uvs)

## a band of another colour or material round an opening (a door's goes down to the floor)
func surround(r: Rect2, face: float, key, band := 0.13, to_floor := false) -> void:
	box(r.position.x - band, r.end.y, face - 0.02, r.size.x + band * 2.0, band, 0.05, key)
	if not to_floor:
		box(r.position.x - band, r.position.y - band, face - 0.02, r.size.x + band * 2.0, band, 0.05, key)
	box(r.position.x - band, r.position.y, face - 0.02, band, r.size.y, 0.05, key)
	box(r.end.x, r.position.y, face - 0.02, band, r.size.y, 0.05, key)

## A round window (an óculo) on the face of a wall: its middle (cx, cy), its radius, a ring `band` wide round it
## (brick, mostly) standing a little out of the wall, a thin frame and a cross of wood in the dark of its glass.
func oculus(cx: float, cy: float, r: float, face: float, ring, band: float, frame: int) -> void:
	var n := 20
	var zg := face + 0.012
	var zr := face + 0.04
	var o := Vector3(cx, cy, 0.0)
	for k in range(n):
		var c0 := Vector3(cos(TAU * k / n), sin(TAU * k / n), 0.0)
		var c1 := Vector3(cos(TAU * (k + 1) / n), sin(TAU * (k + 1) / n), 0.0)
		var up := Vector3(0, 0, 1)
		tri(o + up * zg, o + c0 * r + up * zg, o + c1 * r + up * zg, 0x2f4a6b, up)                                                   # the glass
		quad(o + c0 * (r - 0.05) + up * (zg + 0.01), o + c0 * r + up * (zg + 0.01), o + c1 * r + up * (zg + 0.01), o + c1 * (r - 0.05) + up * (zg + 0.01), frame, up)      # its frame
		quad(o + c0 * r + up * zr, o + c0 * (r + band) + up * zr, o + c1 * (r + band) + up * zr, o + c1 * r + up * zr, ring, up)     # the ring
		var mid := ((c0 + c1) / 2.0).normalized()
		quad(o + c0 * (r + band) + up * face, o + c1 * (r + band) + up * face, o + c1 * (r + band) + up * zr, o + c0 * (r + band) + up * zr, ring, mid)       # ...its edge, outside and in
		quad(o + c0 * r + up * zg, o + c1 * r + up * zg, o + c1 * r + up * zr, o + c0 * r + up * zr, ring, -mid)
	box(cx - 0.02, cy - r + 0.04, zg, 0.04, 2.0 * r - 0.08, 0.012, frame)
	box(cx - r + 0.04, cy - 0.02, zg, 2.0 * r - 0.08, 0.04, 0.012, frame)

## The pierced parapet of a flat roof: from x0 to x1 over the coping at y, `h` high, in the plane z -- posts of the
## wall's own render, a rail on top, and between them a lattice of rhombs of colour `col`.
func pretil(x0: float, x1: float, y: float, h: float, z: float, col: int, post) -> void:
	var bays := maxi(1, int(round((x1 - x0) / 2.2)))
	var pw := 0.22
	var span := (x1 - x0 - pw) / bays
	for k in range(bays + 1):
		box(x0 + k * span, y, z - 0.11, pw, h + 0.06, 0.22, post)
	box(x0, y + h, z - 0.08, x1 - x0, 0.07, 0.16, post)
	box(x0, y, z - 0.06, x1 - x0, 0.06, 0.12, post)
	var pitch := 0.21
	var t := 0.034                              # (half of how wide a bar of it is, across its run)
	var y0 := y + 0.06
	var ph := h - 0.06
	for k in range(bays):
		var a := x0 + k * span + pw
		var w := span - pw
		for dir in [1.0, -1.0]:
			var i := -int(ceil(ph / pitch))
			while i * pitch < w:
				# the bar that starts at (i * pitch, 0) and climbs one for one, cut to the bay
				var s0 := maxf(0.0, -i * pitch)
				var s1 := minf(ph, w - i * pitch)
				if s1 - s0 > 0.03:
					var xa := i * pitch + s0
					var xb := i * pitch + s1
					if dir < 0.0:
						xa = w - xa
						xb = w - xb
					var p := Vector3(a + xa, y0 + s0, z)
					var q := Vector3(a + xb, y0 + s1, z)
					var across := Vector3(-(q.y - p.y), q.x - p.x, 0.0).normalized() * t
					quad(p - across, p + across, q + across, q - across, col, Vector3(0, 0, 1))
					quad(p - across, q - across, q + across, p + across, col, Vector3(0, 0, -1))
				i += 1

## A gate of old wood in two leaves, each of framed panels (cuarterones) with a big nail head at every crossing of its
## frame: the gates of the labradores' houses.
func studded_doors(x: float, y: float, w: float, h: float, face: float, wood: int) -> void:
	var z := face - 0.2
	var dark := _dark(wood, 0.3)
	var iron := 0x1c1a18
	box(x, y, z - 0.04, w, h, 0.04, "w%d" % wood)
	var leaves := 2 if w > 1.15 else 1
	var rows := maxi(2, int(round(h / 0.62)))
	for l in range(leaves):
		var lx := x + l * w / leaves
		var lw := w / leaves
		var cols := maxi(1, int(round(lw / 0.6)))
		var cw := (lw - 0.1) / cols
		var rh := (h - 0.1) / rows
		for r in range(rows):
			for cc in range(cols):
				box(lx + 0.05 + cc * cw + 0.07, y + 0.05 + r * rh + 0.07, z, cw - 0.14, rh - 0.14, 0.012, dark)      # a panel, sunk in its frame's shadow
				box(lx + 0.05 + cc * cw + 0.11, y + 0.05 + r * rh + 0.11, z + 0.012, cw - 0.22, rh - 0.22, 0.014, "w%d" % wood)
		for r in range(rows + 1):                # the nails: one at each crossing of the frame
			for cc in range(cols + 1):
				box(lx + 0.05 + cc * cw - 0.03, y + 0.05 + r * rh - 0.03, z, 0.06, 0.06, 0.03, iron)
	if leaves == 2:
		box(x + w / 2.0 - 0.02, y, z, 0.04, h, 0.016, dark)       # where the two leaves meet
	box(x - 0.04, y, z - 0.02, 0.06, h, 0.12, dark)              # the frame
	box(x + w - 0.02, y, z - 0.02, 0.06, h, 0.12, dark)
	box(x - 0.04, y + h - 0.04, z - 0.02, w + 0.08, 0.06, 0.12, dark)

## a folding lattice shut over a window
func lattice(x: float, y: float, w: float, h: float, face: float) -> void:
	box(x, y, face + 0.02, w, h, 0.03, 0xe6dcb8)
	for i in range(1, int(w / 0.17) + 1):
		box(x + i * 0.17 - 0.01, y, face + 0.05, 0.02, h, 0.006, 0xb8ac88)
	for i in range(1, int(h / 0.17) + 1):
		box(x, y + i * 0.17 - 0.01, face + 0.05, w, 0.02, 0.006, 0xb8ac88)
	for e in [[x - 0.04, y - 0.04, w + 0.08, 0.04], [x - 0.04, y + h, w + 0.08, 0.04], [x - 0.04, y, 0.04, h], [x + w, y, 0.04, h]]:
		box(e[0], e[1], face + 0.02, e[2], e[3], 0.05, 0xa89c7a)

## a folding grille (a tijera): uprights, the links between them crossed like scissors, a rail top and bottom
func tijera(x: float, y: float, w: float, h: float, face: float) -> void:
	var iron := 0x5c5e5c
	var z := face + 0.05
	var n := maxi(3, int(round(w / 0.11)))
	var step := w / n
	for i in range(n + 1):
		box(x + i * step - 0.01, y, z, 0.02, h, 0.025, iron)
	var rows := maxi(2, int(round(h / 0.24)))
	var rh := h / rows
	for i in range(n):
		for j in range(rows):
			var a := Vector2(x + i * step, y + j * rh)
			var b := Vector2(x + (i + 1) * step, y + (j + 1) * rh)
			_bar(a, b, z + 0.026, 0.012, iron)
			_bar(Vector2(a.x, b.y), Vector2(b.x, a.y), z + 0.026, 0.012, iron)
	box(x - 0.02, y + h - 0.05, z - 0.01, w + 0.04, 0.05, 0.04, iron)
	box(x - 0.02, y, z - 0.01, w + 0.04, 0.04, 0.04, iron)

## a flat strip from a to b (x, y), `t` wide, facing the street `z` out (one side only: it is seen from the street)
func _bar(a: Vector2, b: Vector2, z: float, t: float, key) -> void:
	var d := (b - a).normalized()
	var q := Vector2(-d.y, d.x) * t / 2.0
	quad(Vector3(a.x - q.x, a.y - q.y, z), Vector3(b.x - q.x, b.y - q.y, z), Vector3(b.x + q.x, b.y + q.y, z), Vector3(a.x + q.x, a.y + q.y, z), key, Vector3(0, 0, 1))

## a low rail on a window's sill: iron bars, or a white balustrade
func rail(xc: float, y: float, w: float, face: float, h := 0.5, white := false) -> void:
	var c := 0xe8e4d8 if white else 0x24221f
	var t := 0.06 if white else 0.02
	var x := xc - w / 2.0
	var z := face + 0.1
	var n := maxi(4, int(round(w / (0.16 if white else 0.115))))
	for i in range(n + 1):
		box(x + (w - t) * i / n, y, z, t, h, t, c)
	box(x, y + h - 0.04, z - 0.01, w, 0.05, t + 0.02, c)
	box(x, y, z - 0.01, w, 0.04, t + 0.02, c)
	box(x - 0.03, y - 0.06, face, w + 0.06, 0.06, 0.2, 0xd9d2c2)

## a doorway left open behind its curtain
## (the curtain is cloth, moved by the wind and by whoever goes past -- tela.gd). What `o` may say of it, so that it is
## the one in the photo:  c=<colour>  or  c=<colour>+<colour>+...  the colours of its stripes, in order (the same one
## twice makes that stripe twice as wide);  sw=<m> how wide a stripe is (0.09);  p=liso (plain), rayas (stripes: what it
## is if nothing is said -- of one colour, in its lighter and darker tones), flores (flowers) or cuadros (little
## checks), these two printed in  m=<colour>  on the first colour.
func curtain_door(x: float, y: float, w: float, h: float, face: float, o: Dictionary = {}) -> void:
	var z := face - 0.22
	box(x, y, z - 0.03, w, h, 0.03, 0x2a241f)
	box(x, y + h - 0.08, z, w, 0.08, 0.14, 0x5a4a3a)
	if not _tools.has("tela"):
		_tools["tela"] = Tela.begin()
		_mats["tela"] = Tela.material()
	var tones: Array = []
	var given = o.get("c", 0xb9a070)
	if given is String:
		for part in String(given).split("+", false):
			tones.append(Parts.col(part.hex_to_int()))
	else:
		tones.append(Parts.col(int(given)))
	var kind := String(o.get("p", "rayas"))
	if kind == "rayas" and tones.size() == 1:                 # one colour: its own lighter and darker tones
		var base: Color = tones[0]
		tones = [base, base.darkened(0.3), base.lightened(0.3), base.darkened(0.12)]
	elif kind != "rayas":
		tones = [tones[0]]
	var bands := maxi(1, int(round(w / float(o.get("sw", 0.09)))))
	var stripes := func(a: float, d: float) -> Color:
		return (tones[int(a * bands) % tones.size()] as Color) * (1.0 - 0.1 * d)          # (a little grubbier towards the floor)
	var motif := Color(0, 0, 0, 0)
	if kind == "flores" or kind == "cuadros":
		var ink: Color = Parts.col(int(o.get("m", 0x8a4a30)))
		motif = Color(ink.r, ink.g, ink.b, 1.0 if kind == "flores" else 2.0)
	var hang := h - 0.13
	Tela.sheet(_tools["tela"], _xf * Vector3(x + w - 0.01, y + h - 0.08, z + 0.1), _xf.basis * Vector3(-(w - 0.02), 0.0, 0.0), _xf.basis * Vector3(0.0, -hang, 0.0),
		true, stripes, 0.16, fposmod(x * 0.37 + self.o.x * 0.13 + self.o.y * 0.29, 1.0), 0.028, bands * maxi(1, int(ceil(w / 0.06 / bands))), 9, motif)
	boxes += 1

## a door or gate of sheet metal, ribbed
func sheet_door(x: float, y: float, w: float, h: float, face: float, col: int, ribs := 0.3) -> void:
	var z := face - 0.18
	var dark := _dark(col)
	box(x, y, z - 0.04, w, h, 0.04, col)
	for i in range(1, int(w / ribs) + 1):
		box(x + i * ribs - 0.012, y, z, 0.024, h, 0.012, dark)
	box(x, y + h * 0.55, z, w, 0.05, 0.014, dark)
	if w > 1.8:
		box(x + w / 2.0 - 0.02, y, z, 0.04, h, 0.016, _dark(col, 0.45))

func roller_door(x: float, y: float, w: float, h: float, face: float, col: int) -> void:
	var z := face - 0.18
	box(x, y, z - 0.04, w, h, 0.04, col)
	for i in range(1, int(h / 0.12) + 1):
		box(x, y + i * 0.12, z, w, 0.02, 0.01, _dark(col))
	box(x, y + h - 0.2, z, w, 0.2, 0.06, _dark(col, 0.15))

func sect_door(x: float, y: float, w: float, h: float, face: float, col: int) -> void:
	var z := face - 0.18
	box(x, y, z - 0.04, w, h, 0.04, col)
	for i in range(1, 4):
		box(x, y + h * i / 4.0, z, w, 0.03, 0.01, _dark(col))
	for i in range(3):
		box(x + w * (0.14 + i * 0.27), y + h * 0.82, z, w * 0.18, h * 0.09, 0.012, 0xcfd6d0)

## a plain panelled street door, one leaf or two
func panel_door(x: float, y: float, w: float, h: float, face: float, col: int) -> void:
	var z := face - 0.2
	var dark := _dark(col)
	box(x, y, z - 0.04, w, h, 0.04, "w%d" % col)
	var leaves := 2 if w > 1.15 else 1
	for l in range(leaves):
		var lx := x + l * w / leaves + 0.08
		var lw := w / leaves - 0.16
		box(lx, y + 0.12, z, lw, h * 0.34, 0.015, dark)
		box(lx, y + 0.12 + h * 0.4, z, lw, h * 0.48, 0.015, dark)
	box(x + w * (0.5 if leaves == 2 else 0.86) - 0.03, y + h * 0.47, z + 0.015, 0.06, 0.06, 0.03, 0xd8c04a)
	box(x - 0.04, y, z - 0.02, 0.04, h, 0.1, dark)
	box(x + w, y, z - 0.02, 0.04, h, 0.1, dark)

func _opening(kind: String, r: Rect2, o: Dictionary, face: float, y: float, fitted := false) -> void:
	var x := r.position.x
	var w := r.size.x
	match kind:
		"win", "bal":
			window(x, r.position.y, w, r.size.y, face, float(o.get("d", 0.7)), int(o.get("f", 0xf1eee6)), int(o.get("b", 0xf1eee6)))
			match String(o.get("g", "")):
				"bars":
					grille(x - 0.06, r.position.y - 0.08, w + 0.12, r.size.y + 0.14, face, 0.07, int(o.get("gc", 0x24221f)))
					if o.get("rem", false):
						crest(x + w / 2.0, r.end.y + 0.06, w + 0.12, face + 0.07)
				"lattice":
					lattice(x, r.position.y, w, r.size.y, face)
				"tijera":
					tijera(x - 0.03, r.position.y - 0.03, w + 0.06, r.size.y + 0.06, face)
			if o.has("s"):
				surround(r, face, _mat(o["s"]), float(o.get("sb", 0.13)), kind == "bal")
			if String(o.get("l", "")) == "brick":
				lintel(x + w / 2.0, r.end.y + 0.03, w + 0.45, face)
			if o.has("fr"):
				pediment(x + w / 2.0, r.end.y + (0.3 if o.get("rem", false) else 0.04), w + 0.3, face, _mat(o["fr"]))
			if kind == "bal":
				if not o.get("nb", false):
					balcony(x + w / 2.0, y + 0.02, float(o.get("bw", w + 0.7)), face, 0.38, 0xe8e8e4 if String(o.get("k", "")) == "white" else 0x24221f)
			elif o.has("bal"):
				rail(x + w / 2.0, r.position.y, w + 0.3, face, 0.5, String(o["bal"]) == "white")
		"arc":                                   # an arched bay set into the wall (a loggia): its back in shadow, a ring of brick round its top
			var sy := r.position.y
			var rr := w / 2.0
			var sq: bool = o.get("sq", 0.0) != 0.0          # sq=1: a square top, a porch let into the house under the floor above
			var spring := r.end.y - (0.0 if sq else rr)
			var cx := x + rr
			var dd := float(o.get("d", 1.1))
			var wk = o.get("_wall", "r%d" % 0xf2efe6)
			box(x, sy, face - dd - 0.04, w, r.size.y, 0.04, int(o.get("c", 0x4a3c34)))          # the back of the bay, in shadow
			box(x - 0.05, sy, face - dd, 0.05, r.size.y, dd, wk)                                   # its sides, as deep as it goes
			box(x + w, sy, face - dd, 0.05, r.size.y, dd, wk)
			box(x - 0.04, sy - 0.045, face - dd, w + 0.08, 0.06, dd + 0.2, 0xd9d2c2)              # its floor, a little out over the front (1.5 cm over the foot of the hole)
			if o.has("bd"):                      # bd=<colour>: the house's own door at the back of it
				var dw := minf(0.95, w - 0.3)
				panel_door(x + (w - dw) / 2.0, sy, dw, minf(2.2, r.size.y - 0.2), face - dd + 0.25, int(o["bd"]))      # (it sits 0.2 back from what it is given)
			if o.has("bg"):                      # bg=<colour>: a sectional garage door at the back of it
				sect_door(x + 0.03, sy, w - 0.06, r.size.y - 0.08, face - dd + 0.25, int(o["bg"]))
			var n := 16
			var ring = _mat(o.get("s", "brick"))
			var sb := float(o.get("sb", 0.16))
			var zr := face + 0.03
			if sq:                               # its ceiling, and a lintel over it when it has a frame
				box(x, r.end.y - 0.04, face - dd, w, 0.04, dd, wk)
				if o.has("s"):
					box(x - sb, r.end.y, face - 0.02, w + 2.0 * sb, sb, 0.05, ring)
			else:
				for k in range(n):                   # the round top: the wall filled back above the curve, a strip at a time
					var xa := x + w * k / float(n)
					var dx := xa + w / (2.0 * n) - cx
					var yc := spring + sqrt(maxf(0.0, rr * rr - dx * dx))
					box(xa, yc, face - dd, w / float(n) + 0.002, r.end.y - yc + 0.01, dd, wk)
				for k in range(n):                   # the ring round it
					var t0 := PI * k / float(n)
					var t1 := PI * (k + 1) / float(n)
					quad(Vector3(cx + rr * cos(t0), spring + rr * sin(t0), zr), Vector3(cx + (rr + sb) * cos(t0), spring + (rr + sb) * sin(t0), zr),
						Vector3(cx + (rr + sb) * cos(t1), spring + (rr + sb) * sin(t1), zr), Vector3(cx + rr * cos(t1), spring + rr * sin(t1), zr), ring, Vector3(0, 0, 1))
			if not sq or o.has("s"):
				box(x - sb, sy, face - 0.02, sb, spring - sy, 0.05, ring)
				box(x + w, sy, face - 0.02, sb, spring - sy, 0.05, ring)
			if o.has("gh"):                      # gh=<m>: a low iron gate across it, that high
				rail(cx, sy, w, face - 0.08, float(o["gh"]))
			elif o.has("bal"):
				rail(cx, sy, w + 0.1, face, 0.5, String(o["bal"]) == "white")
			if o.has("f"):                       # a window of wood inside it: its frame, set back behind the iron
				arch_frame(x, sy, w, spring, face - minf(dd, 0.3) + 0.08, int(o["f"]))
			if String(o.get("g", "")) == "bars":
				arch_grille(x, sy, w, spring, face - 0.06, o.get("rem", false))
		"door":
			var h := r.end.y - y
			match String(o.get("k", "wood")):
				"curtain":
					curtain_door(x, y, w, h, face, o)
				"metal":
					sheet_door(x, y, w, h, face, int(o.get("c", 0x6a7278)), 0.28)
				"clavos", "cuarterones":
					studded_doors(x, y, w, h, face, int(o.get("c", 0x6b4424)))
				_:
					panel_door(x, y, w, h, face, int(o.get("c", 0x6b4424)))
			if String(o.get("g", "")) == "tijera":
				tijera(x, y, w, h, face)
			# One jamb can be at the end of a raised pavement.
			var depth := 1.15 if fitted else 0.6
			box(x - 0.05, y - depth, face - 0.3, w + 0.1, depth + 0.05, 0.42, 0xb9b2a6)
			if o.has("s"):
				surround(Rect2(x, y, w, h), face, _mat(o["s"]), float(o.get("sb", 0.13)), true)
		"shop":
			var fr: int = o.get("f", 0x2a2c30)
			var z := face - 0.16
			box(x, r.position.y, z - 0.03, w, r.size.y, 0.03, 0x24384a)                 # the glass, dark with what is behind it
			box(x, r.position.y + r.size.y * 0.45, z, w * 0.5, r.size.y * 0.5, 0.004, 0x35506a)       # a little sky in it
			for e in [[x, r.position.y, 0.07, r.size.y], [x + w - 0.07, r.position.y, 0.07, r.size.y], [x, r.position.y, w, 0.07], [x, r.end.y - 0.09, w, 0.09]]:
				box(e[0], e[1], z, e[2], e[3], 0.06, fr)
			for i in range(1, int(round(w / 1.4))):
				box(x + w * i / round(w / 1.4) - 0.03, r.position.y, z, 0.06, r.size.y, 0.06, fr)
			box(x - 0.03, r.position.y - 0.045, face - 0.16, w + 0.06, 0.06, 0.22, 0xb9b2a6)      # (its sill 1.5 cm over the foot of the hole)
		"gar":
			var gh := r.end.y - y
			if String(o.get("k", "")) == "hueco":            # the hole left as it is: what fills it is built by whoever has the place
				return
			if String(o.get("k", "")) == "void":             # a way through under the house: nothing but the dark of it
				box(x, y, face - 0.3, w, gh, 0.02, 0x15161a)
				box(x, y - 0.6, face - 0.3, w, 0.62, 0.34, 0x8a8480)
				if String(o.get("g", "")) == "bars":         # ...shut off by an iron gate (a porch behind a railing)
					grille(x + 0.03, y + 0.02, w - 0.06, gh - 0.08, face - 0.14, 0.02)
				return
			match String(o.get("k", "planks")):
				"planks":
					plank_doors(x, w, gh, face, int(o.get("c", 0x6b4424)))
				"roller":
					roller_door(x, y, w, gh, face, int(o.get("c", 0x7a5a40)))
				"sect":
					sect_door(x, y, w, gh, face, int(o.get("c", 0x7a5a40)))
				"clavos", "cuarterones":
					studded_doors(x, y, w, gh, face, int(o.get("c", 0x6b4424)))
				_:
					sheet_door(x, y, w, gh, face, int(o.get("c", 0x6a7278)), 0.35)
			if fitted:
				_drive_sill(x, w, face)
			else:
				box(x - 0.05, y - 0.6, face - 0.3, w + 0.1, 0.6, 0.4, 0x9a958c)
			if o.has("s"):
				surround(Rect2(x, y, w, gh), face, _mat(o["s"]), float(o.get("sb", 0.15)), true)

## the windows of a wall that gives on to another street: the house's own, in a plain row
## (`room`: the height of the floor; a floor too low for the window -- a loft, a yard wall, a stone foot -- gets none:
## they stood out above the wall, the user, 25 Nov 2026: "hay edificios que tienen ventanas que sobresalen por arriba")
func _rhythm(f: Dictionary, L: float, ground: bool, room := 1e9) -> Array:
	if L < 2.6:
		return []
	var tmpl: Array = []
	for op in f.get("open", []):
		if op[0] == "win":
			tmpl = op
			break
		if op[0] == "bal" and tmpl.is_empty():
			tmpl = ["win", 0.0, op[2], 1.0, 1.2, op[-1] if op[-1] is Dictionary else {}]
	if tmpl.is_empty():
		tmpl = ["win", 0.0, 1.1, 1.0, 1.2, {}]
	if float(tmpl[3]) + float(tmpl[4]) > room + 0.001:
		return []
	var o: Dictionary = (tmpl[-1] as Dictionary).duplicate() if tmpl[-1] is Dictionary else {}
	o.erase("bal")
	if ground and not o.has("g"):
		o["g"] = "bars"
	var n := maxi(1, int(round(L / 3.8)))
	var res: Array = []
	for k in range(n):
		res.append(["win", (k + 0.5) / n, tmpl[2], tmpl[3], tmpl[4], o])
	return res

# A plot has one datum, often taken from the high end of a much deeper
# building. Use the finished street level for ordinary ground-floor openings.
# Only the baked terrain and raised pavements are available on a cold build.
const Pavements = preload("res://scripts/aceras_altas.gd")
const HIGH_SILL := 0.48
static var _report_sills := OS.get_cmdline_user_args().has("--umbrales")

func _street_y(x: float, z: float) -> float:
	var p := _on_map(x, z)
	var ground := MapData.height(p) - base
	if ground < -HIGH_SILL:
		var raised := Pavements.top_at(p)
		if is_finite(raised):
			ground = maxf(ground, raised - base)
	return ground

# Keep the levels of authored passages, stairs and shopfronts. Sample both
# jambs as well as the centre so a sloping pavement won't bury the threshold.
func _sills(ops: Array, L: float, face: float, floor_spec: Dictionary) -> Dictionary:
	var levels := {}
	if MapData.town != "" or not Short.HOUSES.has(id) or floor_spec.has("stairs"):
		return levels
	for op in ops:
		if op[0] != "door" and op[0] != "gar":
			continue
		var opts: Dictionary = op[-1] if op[-1] is Dictionary else {}
		if opts.get("k", "") in ["hueco", "void"]:
			continue
		var x := float(op[1]) * L
		var p := _on_map(x, face + 0.12)
		# Follow the downhill kerb even at the shallower driveways of La Palma.
		var limit := 0.055 if op[0] == "gar" and id in ["palma_11", "palma_12", "palma_13", "palma_15"] else HIGH_SILL
		if (id in ["zaragoza_9","zaragoza_11","zaragoza_26","zaragoza_30","zaragoza_32"] or (id == "palma_10" and _flank)
				or preload("res://scripts/real_madrid.gd").FRONTS.has(id)
				or (not _flank and preload("res://scripts/real_colon.gd").FRONTS.has(id))):
			limit = .075
		if MapData.height(p) - base >= -limit or _in_old_bed(p):
			continue
		var half := float(op[2]) * 0.5
		var mid := _street_y(x, face + 0.12)
		var left := _street_y(x - half, face + 0.12)
		var right := _street_y(x + half, face + 0.12)
		var high := maxf(mid, maxf(left, right))
		if high >= -limit:
			continue
		var sill := high + 0.035 if op[0] == "door" else mid + 0.04
		# A wall corner at exactly FOOT is reserved for automatic extrusion.
		if absf(sill - 0.6 - FOOT) < 0.002:
			sill += 0.004
		levels[op[1]] = sill
		if _report_sills:
			print("UMBRAL %s %s %.3f %.3f %.3f %.3f %.3f" % [id, op[0], x, left, mid, right, sill])
	return levels

# The old FOOT sentinel extrudes a wall downwards. Below that level the
# wall needs actual cuts for the new holes, all the way to the lowest jamb.
func _street_bottom(L: float, levels: Dictionary) -> float:
	var bottom := FOOT
	if not levels.is_empty():
		for v: float in levels.values():
			bottom = minf(bottom, v - 0.65)
		if bottom < FOOT:
			var steps := ceili(L)
			for i in steps + 1:
				bottom = minf(bottom, MapData.height(_on_map(i * L / steps, 0.0)) - base - FOOT_SINK)
	return bottom

# Set the frame of the whole assembly, including its doorstep, ironwork,
# curtain and wooden leaves (the latter are built at local zero).
func _fit_opening(item: Array, face: float, y: float) -> void:
	var r: Rect2 = item[1]
	var sill: float = item[3]
	if sill == 0.0:
		_opening(item[0], r, item[2], face, y)
		return
	var before := _xf
	_xf.origin.y += sill
	r.position.y -= sill
	_opening(item[0], r, item[2], face, 0.0, true)
	_xf = before

# The panels stay square. A short concrete apron meets the sloping footway
# across both leaves. The far edge dips into the pavement, not above it.
func _drive_sill(x: float, width: float, face: float) -> void:
	var z := face + 0.21
	var prev := Vector3.ZERO
	for i in 3:
		var u := x + width * (0.5 * i)
		var edge := Vector3(u, _street_y(u, z) - _xf.origin.y + 0.015, z)
		var inner := Vector3(u, 0, face - 0.225)
		if i > 0:
			quad(Vector3(prev.x, 0, inner.z), inner, edge, prev, 0x9a958c, Vector3.UP)
			quad(prev, edge, Vector3(edge.x, -0.65, z), Vector3(prev.x, -0.65, z), 0x887f73, Vector3.BACK)
		if i != 1:
			quad(inner, edge, Vector3(u, -0.65, z), Vector3(u, -0.65, inner.z), 0x887f73, Vector3.RIGHT * (i - 1))
		prev = edge

## one front, `L` long, in the frame that is set: returns how far its top floor stands out
func _facade(L: float, spec: Dictionary, side := false) -> float:
	var floors: Array = spec["floors"]
	var n := floors.size()
	var gh: float = top if n == 1 else float(floors[0].get("h", 3.0))
	# The rear lots on Zaragoza sit two metres below Calle Real.
	if side and _flank and id in ["real_43","real_45"] and _on_map(L*.5,0).x < -68.0:
		gh = 1.56
	var y := 0.0
	var prev_fly := 0.0
	for i in range(n):
		var f: Dictionary = floors[i]
		var h: float = gh if i == 0 else (top - gh) / float(n - 1)
		var fly: float = 0.0 if side else float(f.get("fly", prev_fly))
		var ops: Array = ([] if spec.get("blind", false) else _rhythm(f, L, i == 0, h)) if side else f.get("open", [])
		var panels: Array = [] if side else f.get("panels", [])
		if side and _flank and spec.has("flank") and i < (spec["flank"] as Array).size():
			f = f.duplicate()                    # (the long side as it is in the photos: its own openings, render, foot)
			f.merge(spec["flank"][i], true)
			ops = f.get("open", [])
			panels = (spec["flank"][i] as Dictionary).get("panels", [])
		var holes: Array = []
		var items: Array = []
		var levels := _sills(ops, L, fly, f) if i == 0 else {}
		# If the entire ground floor is high, bring its windows and skirting
		# down together. Keep the roof at its surveyed height.
		var course := 0.0
		if not levels.is_empty() and panels.is_empty() and ops.all(func(a): return a[0] == "win" or levels.has(a[1])):
			course = maxf(levels.values().max(), maxf(_street_y(0.0, fly + 0.12), _street_y(L, fly + 0.12)))
			course = 0.0 if course > -HIGH_SILL else course
			# Share the extra height between storeys instead of making a
			# double-height blank strip immediately above a lowered doorway.
			if n > 1 and course < -1.0 and not side and not spec.has("flank"):
				gh += course * (n - 1) / n
				h = gh
		for op in ops:
			var kind: String = op[0]
			var w: float = op[2]
			var xc: float = float(op[1]) * L
			var o: Dictionary = op[-1] if op[-1] is Dictionary else {}
			var r := Rect2()
			match kind:
				"win", "arc":
					r = Rect2(xc - w / 2.0, y + float(op[3]), w, float(op[4]))
				"bal":
					r = Rect2(xc - w / 2.0, y + 0.04, w, float(op[3]))
				"shop":
					r = Rect2(xc - w / 2.0, y + 0.45, w, float(op[3]) - 0.45)
				_:
					r = Rect2(xc - w / 2.0, y - 0.6, w, float(op[3]) + 0.6)
			var sill: float = levels.get(op[1], 0.0) if kind in ["door", "gar"] else 0.0
			r.position.y += course if kind == "win" else sill
			holes.append(r)
			items.append([kind, r, o, sill])
		var key = _mat(f.get("wall", spec.get("wall", 0xf2efe6)))
		var thick := fly + 0.3
		var y0 := _street_bottom(L, levels) if i == 0 else y
		var pl = f.get("plinth", null)
		var cuts: Array = [[0.0, L, key, pl, 0.0, 0.0]]       # its stretches: its own render, and any paño of another
		for pn in panels:
			var a0 := clampf(float(pn[0]) * L, 0.0, L)
			var a1 := clampf(float(pn[1]) * L, 0.0, L)
			if a1 - a0 < 0.05:
				continue
			var rest: Array = []
			for c in cuts:
				if c[1] <= a0 or c[0] >= a1:
					rest.append(c)
					continue
				if c[0] < a0:
					rest.append([c[0], a0, c[2], c[3], c[4], c[5]])
				if c[1] > a1:
					rest.append([a1, c[1], c[2], c[3], c[4], c[5]])
			rest.append([a0, a1, _mat(pn[2]), pl if (pn[3] is String) else pn[3], float(pn[4]) if pn.size() > 4 else 0.0, float(pn[5]) if pn.size() > 5 else 0.0])
			cuts = rest
		for c in cuts:
			var cpl = c[3]
			var co: float = c[4]                     # (out=: a body that stands out of the wall, a bay of brick up the front)
			var cr: float = minf(float(c[5]), co) if co > 0.0 else 0.0      # (r=: its two front corners rounded)
			if cpl != null:
				wall(c[0] + cr, c[1] - cr, y0, y + course + float(cpl[0]), fly + co + 0.035, thick + co + 0.035, holes, _mat(cpl[1]))
				wall(c[0] + cr, c[1] - cr, y + course + float(cpl[0]), y + h, fly + co, thick + co, holes, c[2])
			else:
				wall(c[0] + cr, c[1] - cr, y0, y + h, fly + co, thick + co, holes, c[2])
			if cr > 0.0:
				var bands: Array = [[y0, y + h, c[2], 0.0]] if cpl == null else [[y0, y + course + float(cpl[0]), _mat(cpl[1]), 0.035], [y + course + float(cpl[0]), y + h, c[2], 0.0]]
				for bd in bands:
					var e: float = bd[3]
					_round(c[0] + cr, fly + co - cr, cr + e, 180.0, 90.0, bd[0], bd[1], bd[2])
					_round(c[1] - cr, fly + co - cr, cr + e, 90.0, 0.0, bd[0], bd[1], bd[2])
					box(c[0] - e, bd[0], -0.3, cr + e, bd[1] - bd[0], fly + co - cr + 0.3, bd[2])      # (the wall's thickness behind each round)
					box(c[1] - cr, bd[0], -0.3, cr + e, bd[1] - bd[0], fly + co - cr + 0.3, bd[2])
			if co > 0.0 and i == n - 1:              # ...its top under the eaves: a little roof of its own
				box(c[0] - 0.05, y + h - 0.02, fly, c[1] - c[0] + 0.1, 0.1, co + 0.14, 0xb0603e)
		if i > 0 and fly > prev_fly + 0.05:                   # this floor comes out over the one below: what you see of it from underneath
			box(0.0, y - 0.2, prev_fly, L, 0.2, fly - prev_fly, _mat(spec.get("trim", 0xe9dcc0)))
		if f.has("band"):
			box(0.0, y - 0.07, fly, L, 0.14, 0.04, _mat(f["band"]))
		if not side:
			for oc in f.get("oculi", []):            # a round window, laid on the face of the wall
				var orr: float = float(oc[1]) / 2.0
				oculus(float(oc[0]) * L, y + minf(float(oc[2]) + orr, h - orr - float(oc[4]) - 0.05), orr, fly, _mat(oc[3]), float(oc[4]), int(oc[5]))
			for pt in f.get("patches", []):          # a window walled up, a mended stretch: laid on the face of the wall
				var px0: float = float(pt[0]) * L - float(pt[1]) / 2.0
				if i == n - 1:                       # (on the top floor it ends at the wall's top)
					pt = [pt[0], pt[1], pt[2], minf(float(pt[3]), h - float(pt[2]))] + pt.slice(4)
				if pt.size() > 5 and pt[5] == "aire":     # (k=aire: an air conditioner on its brackets, the grating of its fan)
					var ay: float = y + float(pt[2])
					box(px0, ay, fly + 0.06, pt[1], pt[3], 0.28, _mat(pt[4]))
					box(px0 + float(pt[1]) * 0.1, ay + 0.06, fly + 0.34, float(pt[1]) * 0.55, float(pt[3]) - 0.12, 0.012, 0x3a3c3e)
					for k in range(1, 6):
						box(px0 + float(pt[1]) * 0.1, ay + 0.06 + (float(pt[3]) - 0.12) * k / 6.0 - 0.008, fly + 0.352, float(pt[1]) * 0.55, 0.016, 0.01, 0xb8bab8)
					for sx in [0.12, 0.84]:
						box(px0 + float(pt[1]) * sx, ay - 0.05, fly, 0.04, 0.05, 0.32, 0x6a6c6e)
					continue
				box(px0, y + float(pt[2]), fly - 0.01, pt[1], pt[3], 0.025, _mat(pt[4]))
				if pt.size() > 5 and pt[5] == "chapa" and pt[4] is int:      # (k=chapa: corrugated sheet, its ribs)
					for k in range(1, int(float(pt[1]) / 0.19) + 1):
						box(px0 + k * 0.19 - 0.025, y + float(pt[2]), fly + 0.015, 0.06, pt[3], 0.03, _dark(int(pt[4]), 0.32))
		for it in items:
			if it[0] == "arc":
				it[2]["_wall"] = key                 # (an arched bay fills its round top back with the floor's own wall)
			var oface := fly
			for c in cuts:                           # (an opening in a body that stands out is set in its face)
				if float(c[4]) > 0.0 and (it[1] as Rect2).get_center().x > float(c[0]) and (it[1] as Rect2).get_center().x < float(c[1]):
					oface = fly + float(c[4])
			_fit_opening(it, oface, y)
		# what hangs on the wall: the front's own, or on the long side to another street what its "lado" lines say
		var deco: Dictionary = f if not side else ((spec["flank"][i] as Dictionary) if _flank and spec.has("flank") and i < (spec["flank"] as Array).size() else {})
		if not deco.is_empty():
			for sg in deco.get("signs", []):         # the board over a shop, and what it says on it
				var sx0: float = float(sg[0]) * L
				var sw: float = (float(sg[1]) - float(sg[0])) * L
				var sy: float = y + (minf(2.66, h - 0.46) if i == n - 1 else 2.66)      # (under the top of a low wall)
				box(sx0, sy, fly, sw, 0.46, 0.07, int(sg[2]))
				var word := Label3D.new()
				word.text = String(sg[3])
				word.font_size = 64
				word.pixel_size = minf(0.0052, sw * 0.86 / maxf(1.0, String(sg[3]).length() * 40.0))
				word.modulate = Parts.col(int(sg[4]))
				word.outline_size = 0
				word.transform = _xf * Transform3D(Basis.IDENTITY, Vector3(sx0 + sw / 2.0, sy + 0.23, fly + 0.075))      # (_xf: the long side's frame)
				add_child(word)
			for aw in deco.get("awnings", []):          # an awning let down over a shop window
				var ax0: float = float(aw[0]) * L
				var aww: float = (float(aw[1]) - float(aw[0])) * L
				for k in range(5):                    # (it slopes: five strips, each a little lower and further out)
					box(ax0, y + 2.56 - k * 0.07, fly + k * 0.19, aww, 0.04, 0.2, int(aw[2]))
				box(ax0, y + 2.1, fly + 0.93, aww, 0.2, 0.025, _dark(int(aw[2]), 0.12))
			for gl in deco.get("galleries", []):        # a glazed gallery (a mirador): thin frames, pale glass, curtains, a little roof
				_gallery(float(gl[0]) * L, float(gl[1]) * L, float(gl[2]), int(gl[3]), y, h, fly)
			for tg in deco.get("tags", []):          # where the photo shows graffiti: the wall is handed to props.gd for a peña's tag
				if not side and W != null and "hand_tags" in W:
					W.hand_tags.append([spot(float(tg[0]) * L, fly), out, float(tg[1]), base + y])
			for tj in deco.get("tejas", []):            # a tejadillo: a strip of tiled roof leaning out over the doors
				var tx0: float = float(tj[0]) * L
				var tx1: float = float(tj[1]) * L
				var td: float = tj[2]
				var ty: float = y + (float(tj[3]) if float(tj[3]) > 0.0 else h - 0.2)
				var drop := td * 0.42
				quad(Vector3(tx0, ty - drop, fly + td), Vector3(tx1, ty - drop, fly + td), Vector3(tx1, ty, fly), Vector3(tx0, ty, fly), "tiles", Vector3(0, 1, 0.42),
					[Vector2(tx0 / 1.6, td / 1.6), Vector2(tx1 / 1.6, td / 1.6), Vector2(tx1 / 1.6, 0), Vector2(tx0 / 1.6, 0)])
				box(tx0, ty - drop - 0.1, fly + td - 0.06, tx1 - tx0, 0.1, 0.08, 0x9c5236)       # the row of tile ends along its edge
				box(tx0, ty - drop - 0.04, fly, tx1 - tx0, 0.03, td - 0.04, 0x8a4a32)             # its underside, seen from the pavement
			for es in deco.get("stairs", []):          # an outside stair, from this floor up to the one above
				_stair(float(es[0]) * L, float(es[1]) * L, y, h, fly, float(es[2]), int(es[3]), key)
			for mc in deco.get("macetas", []):        # planters on the pavement: street furniture of props.gd, a car knocks them over
				if not side and W != null and W.get("extra_props") != null:
					W.extra_props.append(["maceton", spot(float(mc[0]) * L, fly + float(mc[1])), atan2(out.x, out.y), int(mc[2])])
			if i == n - 1 and not side:
				for fr in deco.get("frontis", []):       # (Texturas, 6 Dec 2026, the furniture hall of the Carretera Antigua: «falla un poco la forma
					var fx0: float = float(fr[0]) * L    # de la fachada»): the wall goes on above the roof in steps up to the middle, each with its coping
					var fx1: float = float(fr[1]) * L
					var fh: float = fr[2]
					var ns: int = maxi(1, int(fr[3]))
					var fy: float = y + h + 0.08
					var inset: float = (fx1 - fx0) * 0.5 / (ns + 0.5)
					var cop = _mat(fr[4])
					for k in range(ns):
						var hk: float = fh * (k + 1) / ns
						var a0: float = fx0 + inset * k
						var b0: float = fx1 - inset * k
						if k == ns - 1:                  # the top step: the whole middle
							box(a0, fy, fly - 0.25, b0 - a0, hk, 0.25, key)
							box(a0 - 0.03, fy + hk, fly - 0.28, b0 - a0 + 0.06, 0.08, 0.34, cop)
						else:                            # a lower step: only its two shoulders, so no faces lie one on another
							for sx in [a0, b0 - inset]:
								box(sx, fy, fly - 0.25, inset, hk, 0.25, key)
								box(sx - (0.03 if sx == a0 else 0.0), fy + hk, fly - 0.28, inset + 0.03, 0.08, 0.34, cop)
		if not side or _flank:
			for nt in f.get("plates", []):           # the notices people put up: for sale, a garage way, no parking
				if (nt.size() > 6 and int(nt[6]) == 1) == side:     # (lado=1: on the long side to another street, not on the front)
					_plate(float(nt[0]) * L, y + float(nt[1]), fly + float(nt[3]), String(nt[2]), int(nt[4]) if nt.size() > 4 else -1, int(nt[5]) if nt.size() > 5 else 0)
		var own: Dictionary = f if not side else ((spec["flank"][i] as Dictionary) if _flank and spec.has("flank") and i < (spec["flank"] as Array).size() else {})
		if own.has("terrace"):                   # (a long balcony: the front's, or the long side's own as the photos show it)
			var tr: Array = own["terrace"]
			var tx: float = float(tr[0]) * L
			var tw: float = (float(tr[1]) - float(tr[0])) * L
			var td: float = tr[2]
			box(tx, y - 0.2, fly, tw, 0.12, td, 0xe9e4d8)
			balcony(tx + tw / 2.0, y + 0.02, tw, fly, td, int(tr[4]) if tr.size() > 4 else 0x24221f)
			if int(tr[3]) >= 0:
				box(tx, y + 2.3, fly, tw, 0.05, td + 0.25, int(tr[3]))
				box(tx, y + 2.1, fly + td + 0.22, tw, 0.2, 0.03, _dark(int(tr[3]), 0.12))
		y += h
		prev_fly = fly
	return prev_fly

## A notice on the front, its middle at (x, y) and `z` out from the wall, in the frame of the front being built.
## The words are generic: no real licence, and where the telephone number goes, a scribble (the user, 14 November 2026).
func _plate(x: float, y: float, z: float, kind: String, colour := -1, style := 0) -> void:
	var n := Node3D.new()
	n.transform = _xf * Transform3D(Basis(), Vector3(x, y, z))
	add_child(n)
	var words := "SE VENDE" if kind != "sealquila" else "SE ALQUILA"
	match kind:
		"sevende", "sealquila":
			if style == 1:                   # an agency's board: white, the words big in its colour (black, blue...)
				var ink: int = colour if colour >= 0 else 0x1c1c1e
				n.add_child(Parts.part("box", 0xf6f5f0, Vector3(0, 0, 0), Vector3(0.7, 0.48, 0.012)))
				n.add_child(Parts.part("box", ink, Vector3(0, 0.205, 0.008), Vector3(0.7, 0.05, 0.004)))
				_words(n, words, Vector3(0, 0.05, 0.009), 64, ink, 0.0023 if kind == "sevende" else 0.002, 0.62)
				_scribble(x, y - 0.14, z + 0.009, 0.5, 0.08, ink, absi(hash(id)) + int(x * 100.0))
			else:                            # a printed board: a band with the words in white, white below for the phone
				var band: int = colour if colour >= 0 else (0xc8202a if kind == "sevende" else 0x1f55c4)
				n.add_child(Parts.part("box", 0xf4f2ec, Vector3(0, 0, 0), Vector3(0.66, 0.44, 0.012)))
				n.add_child(Parts.part("box", band, Vector3(0, 0.09, 0.008), Vector3(0.62, 0.2, 0.004)))
				_words(n, words, Vector3(0, 0.09, 0.012), 64, 0xffffff, 0.0021 if kind == "sevende" else 0.0019, 0.56)
				_words(n, "TEL.", Vector3(-0.2, -0.11, 0.009), 40, 0x1c1c1e, 0.0018, 0.2)
				_scribble(x + 0.07, y - 0.11, z + 0.009, 0.4, 0.065, 0x1c1c1e, absi(hash(id)) + int(x * 100.0))
			for sx in [-0.28, 0.28]:         # the wire it hangs by
				n.add_child(Parts.part("box", 0x6a6a6a, Vector3(sx, 0.26, -0.02), Vector3(0.006, 0.08, 0.006)))
		"vado":                              # the town's plate, as they are here: the council over the disc, the yellow licence band
			n.add_child(Parts.part("box", 0xf4f4f0, Vector3(0, 0, 0), Vector3(0.32, 0.5, 0.012)))
			n.add_child(Parts.part("box", 0x3a3c40, Vector3(0, 0, -0.003), Vector3(0.335, 0.515, 0.008)))
			_words(n, "AYUNTAMIENTO", Vector3(0, 0.205, 0.008), 32, 0x1c1c1e, 0.0011, 0.28)
			for layer in [[0xc8202a, 0.12, 0.008], [0x1f55c4, 0.094, 0.011]]:
				var disc := Parts.part("cyl", layer[0], Vector3(0, 0.05, layer[2]), Vector3(layer[1], 0.004, layer[1]))
				disc.rotation.x = PI / 2.0
				n.add_child(disc)
			var bar := Parts.part("box", 0xc8202a, Vector3(0, 0.05, 0.014), Vector3(0.22, 0.028, 0.003))
			bar.rotation.z = -PI / 4.0
			n.add_child(bar)
			n.add_child(Parts.part("box", 0xf4f4f0, Vector3(0, 0.05, 0.017), Vector3(0.21, 0.045, 0.002)))
			_words(n, "VADO PERMANENTE", Vector3(0, 0.05, 0.019), 28, 0xa81c24, 0.00095, 0.19)
			n.add_child(Parts.part("box", 0xf0c419, Vector3(0, -0.17, 0.008), Vector3(0.3, 0.12, 0.003)))
			_words(n, "LICENCIA MUNICIPAL", Vector3(0, -0.14, 0.011), 28, 0x1c1c1e, 0.00095, 0.27)
			_words(n, "Nº %d" % (100 + absi(hash(id)) % 800), Vector3(0, -0.19, 0.011), 36, 0x1c1c1e, 0.0014, 0.27)
		"noaparcar":                         # painted on a yellow board by whoever owns the gate
			n.add_child(Parts.part("box", 0xf0c419, Vector3(0, 0, 0), Vector3(0.6, 0.42, 0.012)))
			_words(n, "NO APARCAR", Vector3(0, 0.1, 0.008), 64, 0xc8202a, 0.0021, 0.54)
			_words(n, "SALIDA DE
VEHÍCULOS", Vector3(0, -0.1, 0.008), 40, 0x1c1c1e, 0.0018, 0.54)
		"papel":                             # a sheet of paper taped on, written with a marker, a little askew
			n.rotation.z = 0.05
			n.add_child(Parts.part("box", 0xf2f0e8, Vector3(0, 0, 0), Vector3(0.3, 0.21, 0.004)))
			_words(n, "NO APARCAR", Vector3(0, 0.035, 0.004), 48, 0x22305a, 0.001, 0.27)
			_words(n, "SALIDA DE COCHES", Vector3(0, -0.04, 0.004), 32, 0x22305a, 0.00085, 0.27)
			for c in [Vector2(-0.14, 0.095), Vector2(0.14, 0.095), Vector2(-0.14, -0.095), Vector2(0.14, -0.095)]:
				n.add_child(Parts.part("box", 0xd9d6c8, Vector3(c.x, c.y, 0.003), Vector3(0.045, 0.02, 0.002)))

## where a telephone number would be, a hurried scribble: a figure, then two groups of three, each a line that goes up
## and down, `w` wide and `h` high round (x, y) in the frame of the front being built, `z` out
func _scribble(x: float, y: float, z: float, w: float, h: float, ink: int, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var gap := w * 0.06
	var x0 := x - w / 2.0
	for g in [0.12, 0.44, 0.44]:
		var gw: float = (w - gap * 2.0) * g
		var n := maxi(3, int(round(gw / 0.02)))
		var prev := Vector2(x0, y + rng.randf_range(-h, h) * 0.5)
		for i in range(1, n + 1):
			var q := Vector2(x0 + gw * i / n, y + rng.randf_range(0.2, 1.0) * h * 0.5 * (1.0 if i % 2 == 0 else -1.0))
			_bar(prev, q, z, 0.008, ink)
			prev = q
		x0 += gw + gap

## words on a notice, their middle at `at`, `size` metres to a pixel of a `px` font; smaller if need be, so that they
## are no wider than `fit` (the board they are written on)
func _words(on: Node3D, text: String, at: Vector3, px: int, hex: int, size: float, fit: float) -> void:
	var wide: float = ThemeDB.fallback_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, px).x
	var l := Label3D.new()
	l.text = text
	l.font_size = px
	l.pixel_size = minf(size, fit / maxf(1.0, wide))
	l.modulate = Parts.col(hex)
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.position = at
	on.add_child(l)

## the edge of the roof over a front `L` long whose top floor stands `zf` out: returns how far out the roof's edge is
func _eaves(L: float, zf: float, kind: String) -> float:
	var row := _dark(_alero, 0.07) if _alero >= 0 else 0xb0603e      # the ends of the first row of tiles (lime-washed with the course under them, if so)
	match kind:
		"brackets":
			for i in range(int(L / 0.56) + 1):
				box(0.12 + i * 0.56, top, zf, 0.09, 0.17, 0.62, 0x5a3a22)
			box(-0.15, top + 0.17, zf - 0.1, L + 0.3, 0.05, 0.8, 0x9c5a3e)
			box(-0.18, top + 0.2, zf + 0.64, L + 0.36, 0.09, 0.08, row)
			return zf + 0.7
		"cornice":
			box(0.0, top - 0.24, zf, L, 0.24, 0.1, 0xf4f0e6)
			box(-0.05, top - 0.09, zf, L + 0.1, 0.15, 0.24, 0xf4f0e6)
			box(-0.08, top + 0.06, zf + 0.2, L + 0.16, 0.09, 0.08, row)
			return zf + 0.28
		"flat":
			for rn in _top_runs:                 # (not over a gap left open to the sky: "gar … k=hueco" over 4 m high)
				var c0: float = rn[0] - (0.03 if rn[0] <= 0.0 else 0.0)
				var c1: float = rn[1] + (0.03 if rn[1] >= L else 0.0)
				box(c0, top - 0.02, zf - 0.28, c1 - c0, 0.1, 0.34, 0xd9d4c8)       # the coping of its parapet
				if _pretil_c >= 0:
					pretil(rn[0], rn[1], top + 0.08, _pretil_h, zf - 0.14, _pretil_c, _pretil_post)
			return zf
		"pinon<", "pinon>":                    # (the rake along the sloping top is drawn with it: _gable_top)
			return zf + 0.14
		"dientes":                               # a toothed course of brick under the tiles: bricks set out one by one, a band over them
			for i in range(int((L - 0.1) / 0.24) + 1):
				box(0.05 + i * 0.24, top - 0.24, zf, 0.12, 0.12, 0.1, "brick_red")
			box(-0.05, top - 0.12, zf, L + 0.1, 0.12, 0.16, "brick_red")
			box(-0.1, top, zf + 0.1, L + 0.2, 0.1, 0.14, row)
			return zf + 0.24
	if _roof_key == "uralita" or _roof_key.begins_with("chapa_"):     # the sheets' edge: no course of tiles, a thin lip (and its shadow on the wall)
		var painted := _roof_key.substr(6).hex_to_int() if _roof_key != "uralita" else -1
		box(-0.08, top - 0.05, zf, L + 0.16, 0.06, 0.12, 0x8a877e if painted < 0 else _dark(painted, 0.3))
		box(-0.1, top + 0.08, zf + 0.22, L + 0.2, 0.05, 0.08, 0xa8a59a if painted < 0 else painted)
		return zf + 0.3
	box(-0.08, top - 0.05, zf, L + 0.16, 0.11, 0.2, _alero if _alero >= 0 else 0xc9a07a)      # a course of tiles on edge under the first row
	box(-0.1, top + 0.06, zf + 0.18, L + 0.2, 0.09, 0.1, row)
	return zf + 0.3

## Some cadastral wings touch at one vertex. A single self-touching ring
## fails ear clipping. Split only the roof, keeping the plot and its walls intact.
func _roof_loops(ring: PackedVector2Array) -> Array:
	var seen := {}
	for j in ring.size():
		if seen.has(ring[j]):
			var i: int = seen[ring[j]]
			var outer := ring.slice(0, i) + ring.slice(j)
			return _roof_loops(ring.slice(i, j)) + _roof_loops(outer)
		seen[ring[j]] = j
	return [ring] if ring.size() >= 3 else []

## Both the gable wall and the tiles need a vertex at every ridge and valley.
## Divide a deep plot into bays of at most 14 m instead of interpolating
## across the break where the old rear slope reached its minimum height.
func _roof_bands(zmin: float, surveyed: bool) -> Array:
	_folds.clear()
	_rz = maxf(zmin / 2.0, -6.5)
	if not surveyed or _flat_roof or _gable != 0 or _hip != 0 or zmin >= -14.0:
		return [[_rz, 0.02], [-500.0, _rz]]
	var count := 2 * ceili(-zmin / 14.0)
	_rz = zmin / count
	var bands := []
	var high := 0.02
	for i in range(1, count):
		var low := i * _rz
		_folds.append(low)
		bands.append([low, high])
		high = low
	bands.append([-500.0, high])
	return bands

func _roof_y(z: float) -> float:
	if _flat_roof:
		return top - 0.3
	if not _folds.is_empty() and z < _rz:
		var from_ridge := absf(fposmod(-z, -2.0 * _rz) + _rz)
		return _ey + (_ez - _rz - from_ridge) * _slope
	if z >= _rz:
		return _ey + (_ez - z) * _slope
	return maxf(top + 0.12, _ey + (_ez - _rz) * _slope - (_rz - z) * _slope)

## the roof over a point of the frame (x along the front, z out from it): _roof_y unless it falls along the front
func _roof_at(x: float, z: float) -> float:
	if _gable == 0:
		var y := _roof_y(z)
		if _hip & 1:
			y = minf(y, top + 0.12 + _slope * (x - _hx0))
		if _hip & 2:
			y = minf(y, top + 0.12 + _slope * (_hx1 - x))
		return y
	var f := clampf(x / length, 0.0, 1.0)
	return top + 0.12 + _rise * (f if _gable > 0 else 1.0 - f)

## the front of a roof that falls along it: the wall cut to the slope above `top`, the rake of tiles over it
func _gable_top(L: float, zf: float, key) -> void:
	var ya := _roof_at(0.0, 0.0)
	var yb := _roof_at(L, 0.0)
	quad(Vector3(0.0, top - 0.02, zf - 0.02), Vector3(L, top - 0.02, zf - 0.02), Vector3(L, yb - 0.02, zf - 0.02), Vector3(0.0, ya - 0.02, zf - 0.02), key, Vector3(0, 0, 1))
	var s := (yb - ya) / L
	var a0 := ya - 0.1 * s
	var b0 := yb + 0.1 * s
	quad(Vector3(-0.1, a0 - 0.02, zf + 0.14), Vector3(L + 0.1, b0 - 0.02, zf + 0.14), Vector3(L + 0.1, b0 + 0.12, zf + 0.14), Vector3(-0.1, a0 + 0.12, zf + 0.14), 0xb0603e, Vector3(0, 0, 1))
	quad(Vector3(-0.1, a0 + 0.12, zf + 0.14), Vector3(L + 0.1, b0 + 0.12, zf + 0.14), Vector3(L + 0.1, b0 + 0.12, -0.5), Vector3(-0.1, a0 + 0.12, -0.5), _roof_key, Vector3(0, 1, 0),
		[Vector2(-0.5, -0.1) / 1.6, Vector2(-0.5, L + 0.1) / 1.6, Vector2(zf + 0.14, L + 0.1) / 1.6, Vector2(zf + 0.14, -0.1) / 1.6])

## the pieces of the roof cut along the creases of its hips ("faldon"), so that each lies in one plane
func _hip_split(polys: Array) -> Array:
	if _hip == 0:
		return polys
	var out: Array = polys
	for end in [1, 2]:
		if (_hip & end) == 0:
			continue
		var nxt: Array = []
		for poly in out:
			var za := 1e9
			var zb := -1e9
			for q in poly:
				za = minf(za, q.y)
				zb = maxf(zb, q.y)
			if zb - za < 0.01:
				nxt.append(poly)
				continue
			var s := 1.0 if end == 1 else -1.0
			var e0 := _hx0 if end == 1 else _hx1
			var xa := e0 + s * (_roof_y(za) - top - 0.12) / _slope       # (where the hip meets the main slope, at each end of the piece)
			var xb := e0 + s * (_roof_y(zb) - top - 0.12) / _slope
			var k := (xb - xa) / (zb - za)
			var far := e0 - s * 500.0
			var half := PackedVector2Array([Vector2(xa - k * 1.0, za - 1.0), Vector2(xb + k * 1.0, zb + 1.0), Vector2(far, zb + 1.0), Vector2(far, za - 1.0)])
			nxt.append_array(Geometry2D.intersect_polygons(poly, half))
			nxt.append_array(Geometry2D.clip_polygons(poly, half))
		out = nxt
	return out

func _on_front(p: Vector2, tol: float) -> bool:
	return absf(p.y) < tol and p.x > -0.6 and p.x < length + 0.6

## A piece of the plot's edges. One that runs along the line of the front but on past its ends is cut down to what lies
## beyond them: the stretch in front of the front is the front, and drawn a second time as a wall of its own it walls
## up the doors and windows (the plot is often a little wider than the front taken for it). The pieces left are marked
## (a fifth value), so that one that ends within a hand's breadth of the front is still drawn.
## the "costado" lines of the spec whose point lies on the wall from a to b (within 0.6 m), or ""
func _costado(a: Vector2, b: Vector2, spec: Dictionary) -> String:
	for key in spec.get("costados", []):
		var xz := String(key).substr(8).split(",")
		if xz.size() != 2:
			continue
		var q := Vector2(xz[0].to_float(), xz[1].to_float())
		if Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) < 0.6:
			return String(key)
	return ""

func _edges(pc: Dictionary, tol: float) -> Array:
	var res: Array = []
	for e in pc["edges"]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		if absf(a.y) < tol and absf(b.y) < tol and absf(b.x - a.x) > 0.05 and maxf(a.x, b.x) > 0.3 and minf(a.x, b.x) < length - 0.3 \
				and (minf(a.x, b.x) < -0.05 or maxf(a.x, b.x) > length + 0.05):
			for lim in [0.0, length]:
				var out_a: bool = a.x < lim if lim == 0.0 else a.x > lim
				var out_b: bool = b.x < lim if lim == 0.0 else b.x > lim
				if out_a == out_b:
					continue
				var m: Vector2 = a.lerp(b, (lim - a.x) / (b.x - a.x))
				var piece: Array = [a, m] if out_a else [m, b]
				if (piece[0] as Vector2).distance_to(piece[1]) > 0.1:
					res.append([piece[0], piece[1], e[2], e[3], true])
			continue
		res.append(e)
	return res

## a plain wall along the plot's edge from a to b, a hand's breadth inside it, from y0 up to the roof
func _plain(a: Vector2, b: Vector2, nrm: Vector2, y0: float, key, cap := 1e9) -> void:
	var pts: Array = [a]
	if not _folds.is_empty():
		for i in _folds.size():
			var cut := _folds[i if a.y > b.y else -1 - i]
			if (a.y - cut) * (b.y - cut) < 0.0:
				pts.append(a.lerp(b, (a.y - cut) / (a.y - b.y)))
	elif (a.y - _rz) * (b.y - _rz) < 0.0:
		pts.append(a.lerp(b, (a.y - _rz) / (a.y - b.y)))
	pts.append(b)
	if _hip != 0:                            # (a hipped end: the top of the wall follows the roof half a metre at a time)
		var fine: Array = [pts[0]]
		for i in range(pts.size() - 1):
			var f0: Vector2 = pts[i]
			var f1: Vector2 = pts[i + 1]
			var m: int = maxi(1, ceili(f0.distance_to(f1) / 0.5))
			for j in range(1, m + 1):
				fine.append(f0.lerp(f1, float(j) / m))
		pts = fine
	var n3 := Vector3(nrm.x, 0.0, nrm.y)
	# (where the outline turns in at an end, the wall goes on 10 cm past it, behind the next wall: set in and no longer,
	# the two left a slit right through at such a corner -- Santa Ana, zfighting_repaso.md 5. Where it turns out they
	# cross already; and an end on the line of the front stays, or it would stand out of the front)
	var dir := (b - a).normalized()
	var a_out := Vector2.ZERO
	var b_out := Vector2.ZERO
	if _ring.size() >= 3:
		if not _on_front(a, 0.1) and Geometry2D.is_point_in_polygon(a - dir * 0.03 - nrm * 0.05, _ring):
			a_out = dir * 0.1
		if not _on_front(b, 0.1) and Geometry2D.is_point_in_polygon(b + dir * 0.03 - nrm * 0.05, _ring):
			b_out = dir * 0.1
	for i in range(pts.size() - 1):
		var p: Vector2 = pts[i] - nrm * 0.05 - (a_out if i == 0 else Vector2.ZERO)
		var q: Vector2 = pts[i + 1] - nrm * 0.05 + (b_out if i == pts.size() - 2 else Vector2.ZERO)
		var py: float = minf(cap, _roof_at(pts[i].x, pts[i].y) - 0.04)
		var qy: float = minf(cap, _roof_at(pts[i + 1].x, pts[i + 1].y) - 0.04)
		if maxf(py, qy) <= y0 + 0.02:
			continue
		if minf(py, qy) < y0 - 0.02:              # (where the roof comes down to the foot of this wall -- a side that goes on past the eaves, over a terrace -- it stops: drawn on, its slope stood up over the roof like a sail)
			var cut: Vector2 = p.lerp(q, (y0 - py) / (qy - py))
			if py < qy:
				p = cut
				py = y0
			else:
				q = cut
				qy = y0
		quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, maxf(qy, y0), q.y), Vector3(p.x, maxf(py, y0), p.y), key, n3)
		# A narrow tile edge over the render, only on exposed full-height walls.
		if not _folds.is_empty() and y0 < 0 and cap > top + 3.0 and absf(p.y - q.y) > 1.0:
			var lip := n3 * 0.025 + Vector3.UP * 0.03
			var left := Vector3(p.x, py, p.y) + lip
			var right := Vector3(q.x, qy, q.y) + lip
			quad(left - Vector3.UP * 0.13, right - Vector3.UP * 0.13, right, left, 0xb0603e, n3)
	if not _folds.is_empty() and y0 < 0 and absf(a.y - b.y) > 22.0 and id in ["sap_5b", "ste_8"]:
		_attic_vents(a, b, dir, n3)

## Small louvres under the peaks and rain pipes at the valleys of the long
## party walls visible from the adjoining yards. All trim sits on the plot.
func _attic_vents(a: Vector2, b: Vector2, dir: Vector2, normal: Vector3) -> void:
	var saved := _xf
	var axes := Basis(Vector3(-dir.x, 0.0, -dir.y), Vector3.UP, normal)
	for i in _folds.size():
		var t := (_folds[i] - a.y) / (b.y - a.y)
		if t < 0.04 or t > 0.96:
			continue
		var p := a.lerp(b, t)
		var y := _roof_y(p.y)
		_xf = Transform3D(axes, Vector3(p.x, y, p.y) - normal * 0.05)
		if i % 2 == 0:
			box(-0.43, -1.02, -0.01, 0.86, 0.54, 0.046, 0xb0603e)
			box(-0.35, -0.94, 0.03, 0.70, 0.38, 0.014, 0x44332b)
			for k in 3:
				box(-0.35, -0.88 + 0.11 * k, 0.04, 0.70, 0.04, 0.01, 0xa68263)
		else:
			box(-0.058, -y - 0.5, -0.04, 0.116, y + 0.35, 0.085, 0x67554a)
			box(-0.14, -0.39, -0.015, 0.28, 0.24, 0.065, 0x514139)
	_xf = saved

## a piece of the ground floor that stands `z` in front of the front, from x0 to x1: the front's own openings there
func _step(x0: float, x1: float, z: float, gh: float, spec: Dictionary) -> void:
	var f: Dictionary = spec["floors"][0]
	var levels := _sills(f.get("open", []), length, z, f)
	var bottom := _street_bottom(length, levels)
	var holes: Array = []
	var items: Array = []
	for op in f.get("open", []):
		var kind: String = op[0]
		var w: float = op[2]
		var xc: float = float(op[1]) * length
		if xc - w / 2.0 < x0 + 0.15 or xc + w / 2.0 > x1 - 0.15:
			continue
		var o: Dictionary = op[-1] if op[-1] is Dictionary else {}
		var r := Rect2()
		match kind:
			"win":
				r = Rect2(xc - w / 2.0, float(op[3]), w, float(op[4]))
			"bal":
				r = Rect2(xc - w / 2.0, 0.04, w, float(op[3]))
			"shop":
				r = Rect2(xc - w / 2.0, 0.45, w, float(op[3]) - 0.45)
			_:
				r = Rect2(xc - w / 2.0, -0.6, w, float(op[3]) + 0.6)
		var sill: float = levels.get(op[1], 0.0) if kind in ["door", "gar"] else 0.0
		r.position.y += sill
		holes.append(r)
		items.append([kind, r, o, sill])
	var key = _mat(f.get("wall", spec.get("wall", 0xf2efe6)))
	var pl = f.get("plinth", null)
	if pl != null:
		wall(x0, x1, bottom, float(pl[0]), z + 0.035, 0.335, holes, _mat(pl[1]))
		wall(x0, x1, float(pl[0]), gh, z, 0.3, holes, key)
	else:
		wall(x0, x1, bottom, gh, z, 0.3, holes, key)
	for it in items:
		_fit_opening(it, z, 0.0)
	box(x0 - 0.05, gh - 0.02, -0.05, x1 - x0 + 0.1, 0.16, z + 0.15, 0xd9d2c2)          # its flat top: the floor of the terrace above

## The pavement in front of a front `L` long (in the frame that is set): slabs from the foot of the wall out to the
## edge of the road, however far that is (the town's own pavements are a strip of fixed width along each street, and
## a wide street leaves bare earth between it and the houses), lying on the ground as it rises and falls, and a line
## of kerb stones where it meets the road.
func _acera_tool() -> void:
	if not _mats.has("acera"):
		if slow:
			var old_st := SurfaceTool.new()
			old_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			_tools["acera"] = old_st
		else:
			_tools["acera"] = Acc.new()
		_mats["acera"] = W.AspectoS.paving(W._tmat(0xdcd5c8, "pavement", 2.0))

func _acera(L: float, vados: Array = [], kerb := true, minimum := 0.0) -> void:
	_acera_tool()
	var n := maxi(1, int(ceil(L / 2.0)))
	var _mete: Array = []
	for r: Array in _bordillos:
		if _on_map(L / 2.0, 0.0).distance_to(Vector2(r[0], r[1])) < float(r[2]):
			_mete = [float(r[3]), float(r[4])]
	var xs: Array = []
	var deep: Array = []
	for i in range(n + 1):
		var x := L * i / n
		var at := _on_map(x, 0.3)
		var d: float = maxf(minimum, MapData.road_edge_dist(at) + 0.3)
		if d > 0.5 and not _mete.is_empty():
			d -= lerpf(_mete[0], _mete[1], x / L)
		if _in_old_bed(at):                 # (the bed the old bridge crosses, and its raised pavements, are puente.gd's to pave)
			d = 0.0
		elif MapData.road_hit != null and int(MapData.road_hit.road["k"]) == 1:
			d = 0.0                         # (a dirt track: bare earth to the wall's foot, where the weeds grow -- matojos.gd)
			# (the tracks that are asphalt are streets since the bake: ASPHALT_TRACKS in tools/bake_godot.py)
		xs.append(x)
		deep.append(d if d > 0.5 and d < _acera_max else 0.0)
	for i in range(n):
		if deep[i] <= 0.0 or deep[i + 1] <= 0.0:
			continue
		var a := _ground(xs[i], -0.02, 0.03)
		var b := _ground(xs[i + 1], -0.02, 0.03)
		var c := _ground(xs[i + 1], deep[i + 1] - 0.2, 0.03)
		var d2 := _ground(xs[i], deep[i] - 0.2, 0.03)
		var xm: float = (xs[i] + xs[i + 1]) / 2.0
		var vado := false
		for v in vados:                      # (a way in for a car: asphalt and no kerb)
			if xm > float(v[0]) * L and xm < float(v[1]) * L:
				vado = true
		if vado:
			quad(a, b, _ground(xs[i + 1], deep[i + 1] + 0.02, 0.03), _ground(xs[i], deep[i] + 0.02, 0.03), "asfalto", Vector3.UP)
			pavement += 1
			continue
		quad(a, b, c, d2, "acera", Vector3.UP)
		if kerb:
			var cut: Array = []                  # (half a metre at a time: does the pavement go on past it to the corner? MapData.on_corner)
			for h in range(-1, 5):
				var th := (h + 0.5) / 4.0
				var out_x := lerpf(xs[i], xs[i + 1], th)
				var out_z := lerpf(deep[i], deep[i + 1], th)
				cut.append(MapData.on_corner(_on_map(out_x, out_z + 0.1)) or MapData.on_corner(_on_map(out_x, out_z + 0.3)))
			for h in range(1, 5):                # (nor a lone bit of it between two that are left out)
				if not cut[h] and cut[h - 1] and cut[h + 1]:
					cut[h] = true
			cut = cut.slice(1, 5)
			for h in range(4):                   # (nor beside the kerb at the road's edge: MapData.kerb_twice)
				var tk := (h + 0.5) / 4.0
				if not cut[h] and MapData.kerb_twice(_on_map(lerpf(xs[i], xs[i + 1], tk), lerpf(deep[i], deep[i + 1], tk) - 0.1)):
					cut[h] = true
			var from := 0
			for h in range(1, 5):
				if h < 4 and cut[h] == cut[from]:
					continue
				var xa: float = lerpf(xs[i], xs[i + 1], from / 4.0)
				var xb: float = lerpf(xs[i], xs[i + 1], h / 4.0)
				var da: float = lerpf(deep[i], deep[i + 1], from / 4.0)
				var db: float = lerpf(deep[i], deep[i + 1], h / 4.0)
				if cut[from]:
					quad(_ground(xa, da - 0.2, 0.03), _ground(xb, db - 0.2, 0.03), _ground(xb, db + 0.06, 0.03), _ground(xa, da + 0.06, 0.03), "acera", Vector3.UP)
				else:
					quad(_ground(xa, da - 0.2, 0.05), _ground(xb, db - 0.2, 0.05), _ground(xb, db + 0.02, 0.05), _ground(xa, da + 0.02, 0.05), 0xb9b4a8, Vector3.UP)       # the kerb
				from = h
		pavement += 1

## a gap in the pavement beside the front ("losa"): from xa..xb at z out to xc..xd at the road's edge, with its kerb
func _tapa_hueco(xa: float, xb: float, xc: float, xd: float, z: float) -> void:
	_acera_tool()
	var n := maxi(1, int(ceil(absf(xd - xc) / 1.5)))
	var rows: Array = []
	for i in range(n + 1):
		var far := lerpf(xc, xd, float(i) / n)
		var d: float = MapData.road_edge_dist(_on_map(far, 0.3)) + 0.3
		if d < z + 0.4 or d > _acera_max + 2.0:
			return
		rows.append([lerpf(xa, xb, float(i) / n), far, d])
	for i in range(n):
		var p: Array = rows[i]
		var q: Array = rows[i + 1]
		var m := 3
		for k in range(m):
			var a := float(k) / m
			var b := float(k + 1) / m
			quad(_ground(lerpf(p[0], p[1], a), lerpf(z, p[2] - 0.2, a), 0.03), _ground(lerpf(q[0], q[1], a), lerpf(z, q[2] - 0.2, a), 0.03), _ground(lerpf(q[0], q[1], b), lerpf(z, q[2] - 0.2, b), 0.03), _ground(lerpf(p[0], p[1], b), lerpf(z, p[2] - 0.2, b), 0.03), "acera", Vector3.UP)
		var on: bool = MapData.on_corner(_on_map((float(p[1]) + float(q[1])) / 2.0, (float(p[2]) + float(q[2])) / 2.0 + 0.2))
		var lift := 0.03 if on else 0.05
		quad(_ground(p[1], p[2] - 0.2, lift), _ground(q[1], q[2] - 0.2, lift), _ground(q[1], q[2] + 0.02, lift), _ground(p[1], p[2] + 0.02, lift), "acera" if on else 0xb9b4a8, Vector3.UP)
		pavement += 1

## a forecourt before a front set back from the road ("explanada"): from the foot of the wall out to the street's own
## pavement (_hasta), a metre at a time, wherever the house's own pavement (_acera, under 11 m) does not lie; no kerb
func _explanada(L: float, x0: float, x1: float, kind: String, hondo: float = 60.0, desde: float = 0.0) -> void:
	var key := kind if (kind in ["grava", "solado", "hormigon"]) else "asfalto"
	var n := maxi(1, int(ceil((x1 - x0) / 1.0)))
	for i in range(n):
		var xa := x0 + (x1 - x0) * i / n
		var xb := x0 + (x1 - x0) * (i + 1) / n
		var dm: float = MapData.road_edge_dist(_on_map((xa + xb) / 2.0, 0.3)) + 0.3
		if dm > 0.5 and dm < 11.0 and kind != "hormigon":
			continue                         # (the house's own pavement is there)
		var da := _hasta(xa, desde, hondo)
		var db := _hasta(xb, desde, hondo)
		if da < 1.0 or db < 1.0:
			continue
		quad(_ground(xa, desde - 0.02, 0.04), _ground(xb, desde - 0.02, 0.04), _ground(xb, db, 0.04), _ground(xa, da, 0.04), key, Vector3.UP)
		pavement += 1

## whether a spot is in the stretch of the Arroyuelo Medio that is still the bed of the stream, wall to wall (puente.gd)
func _in_old_bed(at: Vector2) -> bool:
	var pu: Dictionary = MapData.puente
	if pu.is_empty():
		return false
	var along := Vector2(pu["u"][0], pu["u"][1])
	var rel: Vector2 = at - Vector2(pu["o"][0], pu["o"][1])
	return absf(rel.dot(Vector2(along.y, -along.x))) < 8.0 and rel.dot(along) > -45.0 and rel.dot(along) < 8.0

## where a point of the frame that is set is on the map
func _on_map(x: float, z: float) -> Vector2:
	var q: Vector3 = _xf * Vector3(x, 0.0, z)
	return spot(q.x, q.z)

## a point of the frame that is set, on the ground there (`lift` above it)
func _ground(x: float, z: float, lift: float) -> Vector3:
	var q: Vector3 = _xf * Vector3(x, 0.0, z)          # (a frame only turns about the upright: heights are the same in it)
	return Vector3(x, MapData.height(spot(q.x, q.z)) - base + lift, z)

func _cover_loop(ring: PackedVector2Array, bands: Array) -> void:
	if _flat_roof:
		var idx := Geometry2D.triangulate_polygon(ring)
		for t in range(0, idx.size(), 3):
			var p0: Vector2 = ring[idx[t]]; var p1: Vector2 = ring[idx[t + 1]]; var p2: Vector2 = ring[idx[t + 2]]
			tri(Vector3(p0.x, top - 0.3, p0.y), Vector3(p1.x, top - 0.3, p1.y), Vector3(p2.x, top - 0.3, p2.y), 0x9a9ea2, Vector3.UP)
		return
	var big := 500.0
	for band in bands:              # (not over what steps out in front of the front: that has its own flat top)
		var clip := PackedVector2Array([Vector2(-big, band[0]), Vector2(big, band[0]), Vector2(big, band[1]), Vector2(-big, band[1])])
		for poly in _hip_split(Geometry2D.intersect_polygons(ring, clip)):
			var idx2 := Geometry2D.triangulate_polygon(poly)
			for t in range(0, idx2.size(), 3):
				var v: Array = []
				var uv: Array = []
				for k in range(3):
					var q2: Vector2 = poly[idx2[t + k]]
					v.append(Vector3(q2.x, _roof_at(q2.x, q2.y), q2.y))
					uv.append((Vector2(q2.x, absf(q2.y - _rz)) if _gable == 0 else Vector2(q2.y, q2.x)) / 1.6)
				tri(v[0], v[1], v[2], _roof_key, Vector3(0.0, 1.0, 0.0), uv)

func _from_spec(spec: Dictionary) -> void:
	var L := length
	var eaves := String(spec.get("eaves", "tiles"))
	_flat_roof = eaves == "flat"
	_slope = float(spec.get("pend", SLOPE))
	_bordillos = spec.get("bordillos", [])
	_acera_max = float(spec.get("acera_max", 11.0))
	var roof_in := String(spec.get("roof", ""))
	_roof_key = roof_in if (roof_in == "uralita" or roof_in.begins_with("chapa_")) else "tiles"
	_gable = -1 if eaves == "pinon<" else (1 if eaves == "pinon>" else 0)
	_alero = int(spec.get("alero", 0xeeeae0 if eaves == "cal" else -1))
	_pretil_c = int(spec["pretil"][0]) if spec.has("pretil") else -1
	_pretil_h = float(spec["pretil"][1]) if spec.has("pretil") else 0.7
	_pretil_post = _mat((spec["floors"] as Array)[-1].get("wall", spec.get("wall", 0xf2efe6)))
	_top_runs = [[0.0, L]]
	for op in ((spec["floors"] as Array)[0] as Dictionary).get("open", []):
		if String(op[0]) == "gar" and String((op[-1] as Dictionary).get("k", "")) == "hueco" and float(op[3]) > 4.0:
			var g0 := float(op[1]) * L - float(op[2]) / 2.0
			var g1 := float(op[1]) * L + float(op[2]) / 2.0
			var kept: Array = []
			for rn in _top_runs:
				if rn[0] < g0 - 0.05: kept.append([rn[0], minf(rn[1], g0)])
				if rn[1] > g1 + 0.05: kept.append([maxf(rn[0], g1), rn[1]])
			_top_runs = kept
	_rise = 0.22 * L if _gable != 0 else 0.0
	_hip = int(spec.get("hip", 0)) if _gable == 0 else 0
	_hx0 = 1e9
	_hx1 = -1e9
	for hpc in pieces:
		for hq in hpc["ring"]:
			_hx0 = minf(_hx0, hq.x)
			_hx1 = maxf(_hx1, hq.x)
	_hx0 += 0.0                                  # (a -0.0 made +0.0: the cache keeps only what differs from 0.0, and -0.0 does not)
	_hx1 += 0.0
	var zf := _facade(L, spec)
	if not spec.get("tierra", false):
		if (preload("res://scripts/isleta_alto.gd").HAND.has(id) or preload("res://scripts/cruce_real.gd").FOOTWAYS.has(id)
				or preload("res://scripts/real_travesias.gd").FRONTS.has(id)
				or preload("res://scripts/real_hasta_palo.gd").FRONTS.has(id)
				or preload("res://scripts/real_hasta_palo.gd").PALO_WALKS.has(id)
				or preload("res://scripts/real_colon.gd").FRONTS.has(id)
				or preload("res://scripts/real_madrid.gd").FRONTS.has(id)):
			pass # The two walks and the garage apron are laid continuously, across property lines.
		elif preload("res://scripts/zaragoza_alameda.gd").FRONTS.has(id):
			preload("res://scripts/zaragoza_alameda.gd").front(self)
		elif preload("res://scripts/zaragoza_toledo.gd").FRONTS.has(id):
			preload("res://scripts/zaragoza_toledo.gd").pavement(self)
		else:
			_acera(L, spec.get("vados", []), true, spec.get("min_pavement", 0.0))
		for lo: Array in spec.get("losas", []):
			_tapa_hueco(lo[0], lo[1], lo[2], lo[3], lo[4])
	for ex in spec.get("explanadas", []):
		_explanada(L, float(ex[1]) * L, float(ex[2]) * L, String(ex[0]), float(ex[3]), float(ex[4]))
	_ez = _eaves(L, zf, eaves)
	_ey = top + 0.26
	var tol: float = spec.get("tol", 0.6)
	var floors: Array = spec["floors"]
	var side_key = _mat(spec.get("side", floors[-1].get("wall", spec.get("wall", 0xf2efe6))))
	var flank := 0.0                                          # the longest wall that gives on to another street
	for pc in pieces:
		for e in _edges(pc, tol):
			var a: Vector2 = e[0]
			var b: Vector2 = e[1]
			if (_on_front(a, tol) and _on_front(b, tol)) or e[2] or not e[3]:
				continue
			if minf(a.y, b.y) > -0.05 and maxf(a.y, b.y) > 0.3 and maxf(a.x, b.x) < L + 0.6 and minf(a.x, b.x) > -0.6:
				continue
			var ln0 := a.distance_to(b)
			var off := maxf(absf(a.y), absf(b.y))
			if absf(b.x - a.x) > 0.9 * ln0 and (off < 1.6 or (off < 2.0 and minf(a.x, b.x) > -1.0 and maxf(a.x, b.x) < L + 1.0)):
				continue                             # (just in front of or behind the front and along it: the front set out or in, not a side)
			flank = maxf(flank, ln0)
	var surveyed := MapData.town == "" and Short.CUBIERTAS_REVISADAS.has(id)
	for pc in pieces:
		var ring: PackedVector2Array = pc["ring"]
		_ring = ring
		var zmin := 0.0
		for q in ring:
			zmin = minf(zmin, q.y)
		var bands := _roof_bands(zmin, surveyed)
		# --- the walls that are not the front ---
		for e in _edges(pc, tol):
			var a: Vector2 = e[0]
			var b: Vector2 = e[1]
			if e.size() < 5 and _on_front(a, tol) and _on_front(b, tol):
				continue
			var ln := a.distance_to(b)
			var d := (b - a) / ln
			var nrm := Vector2(d.y, -d.x)                     # outwards (the outline runs counter-clockwise)
			var gh: float = top if floors.size() == 1 else float(floors[0].get("h", 3.0))
			if minf(a.y, b.y) > -0.05 and maxf(a.y, b.y) > 0.3 and maxf(a.x, b.x) < L + 0.6 and minf(a.x, b.x) > -0.6:
				# The ground floor steps out here in front of the line of the front (a low piece with the terrace on top
				# of it). Along the street it carries the openings the front has at that place; its ends are plain.
				if absf(d.x) > 0.97 and not e[2]:
					_step(minf(a.x, b.x), maxf(a.x, b.x), (a.y + b.y) / 2.0, gh, spec)
				elif not e[2]:
					_plain(a, b, nrm, -1.4, _mat(floors[0].get("wall", spec.get("wall", 0xf2efe6))), gh)
				continue
			var own := _costado(a, b, spec)                   # (a wall off the street with floors of its own: "costado" lines)
			if e[2]:                                          # a neighbour as tall stands against it: only what shows above
				_plain(a, b, nrm, top - 0.02, side_key)
			elif (e[3] or own != "") and ln >= 3.0:           # it gives on to another street: a front of its own
				_xf = Transform3D(Basis(Vector3(-d.x, 0.0, -d.y), Vector3.UP, Vector3(nrm.x, 0.0, nrm.y)), Vector3(b.x, 0.0, b.y))
				# (the front carried on past a bend of the street: what its "quiebro" lines say, in the place of the "lado" ones)
				var bend: bool = spec.has("turn") and absf(b.x - a.x) > 0.9 * ln and (_on_front(a, tol) or _on_front(b, tol))
				var keep = spec.get("flank")
				if bend:
					spec["flank"] = spec["turn"]
				if own != "":
					spec["flank"] = spec[own]
				_flank = bend or own != "" or ln >= flank - 0.001
				_facade(ln, spec, true)
				if id == "trzar_12" and _flank:
					preload("res://scripts/arroyuelo_alto.gd").basement(self, ln)
				_flank = false
				if (bend or own != "") and keep == null:
					spec.erase("flank")
				elif bend or own != "":
					spec["flank"] = keep
				var hand_return := id in ["real_36","real_38","real_44","real_46","real_49","real_52","madrid_2","alto_50","alto_57","cov_c102","constitucion_100","real_85","real_78"]
				if (id in ["real_65","real_62"] or (id=="real_67" and ln>9.0)
						or (id=="tralemania_1" and _on_map(ln*.5,0).x<7.0)):
					hand_return = true
				# The side of Bienvenida looks into the lower yard of El Olvido.
				if id=="bien_3" and _on_map(ln*.5,0).distance_squared_to(Vector2(480.25,493.06))<.25:
					hand_return = true
				if id=="real_83" and ln>20.0:
					hand_return = true
				if id=="real_80" and (_on_map(ln*.5,0).y < -368.0 or _on_map(ln*.5,0).x < 43.0):
					hand_return = true
				if own == "" and not hand_return and not spec.get("tierra", false):      # (no street along a garden's wall: no pavement)
					_acera(ln, [], true, spec.get("min_flank", 0.0) if ln >= flank - .001 else 0.0)
				if not _flat_roof:
					box(-0.05, top - 0.05, 0.0, ln + 0.1, 0.11, 0.14, 0xc9a07a)
				_xf = Transform3D.IDENTITY
				_plain(a, b, nrm, top - 0.02, side_key)
			elif floors.size() > 1 and maxf(a.y, b.y) > 0.6 and minf(a.y, b.y) < -0.6 and maxf(a.x, b.x) < L + 0.6 and minf(a.x, b.x) > -0.6:
				var at_front: Vector2 = a.lerp(b, a.y / (a.y - b.y))      # (beside the terrace over a low piece in front: no higher than its floor)
				_plain(a, at_front, nrm, -1.4, side_key, gh if a.y > 0.0 else 1e9)
				_plain(at_front, b, nrm, -1.4, side_key, gh if b.y > 0.0 else 1e9)
			else:
				_plain(a, b, nrm, -1.4, side_key)
		# --- the roof over this piece of the plot ---
		for loop: PackedVector2Array in (_roof_loops(ring) if surveyed else [ring]):
			_cover_loop(loop, bands)
	for ch in (spec.get("chimeneas", []) if not _flat_roof else []):      # its brick stacks: out of the tiles, two courses standing out, an open top under a slab
		var cx: float = float(ch[0]) * L
		var cz: float = ch[1]
		var cy: float = _roof_at(cx, cz)
		var ct: float = cy + float(ch[2])
		box(cx - 0.24, cy - 0.35, cz - 0.24, 0.48, ct - cy + 0.35, 0.48, "brick_red")
		box(cx - 0.3, ct, cz - 0.3, 0.6, 0.07, 0.6, "brick_red")
		for px in [-0.27, 0.17]:
			for pz in [-0.27, 0.17]:
				box(cx + px, ct + 0.07, cz + pz, 0.1, 0.18, 0.1, "brick_red")
		box(cx - 0.32, ct + 0.25, cz - 0.32, 0.64, 0.07, 0.64, 0xb0603e)
	_folds.clear()
	if _gable != 0:                                          # a roof that falls along the front: the front cut to its slope
		_gable_top(L, zf, _mat(floors[-1].get("wall", spec.get("wall", 0xf2efe6))))
	elif not _flat_roof:                                      # ...and out over the front wall to the edge of the eaves
		# The front wall stops at `top` and the roof starts higher (0.34 m over it at the front with plain tiles): what the
		# eaves did not cover was a slit under them, the house's inside seen through it and the street beyond (Santa
		# Ana, zfighting_repaso.md 5). The wall of the top floor goes on up to the roof, 2 cm behind the eaves' face.
		var y_fill := _ey + (_ez - zf) * _slope - 0.03
		if y_fill > top + 0.02:
			var fl: Dictionary = floors[-1]
			var runs: Array = [[0.0, L, fl.get("wall", spec.get("wall", 0xf2efe6))]]      # (a paño of the top floor goes on up in its own render)
			for pn in fl.get("panels", []):
				var p0 := clampf(float(pn[0]) * L, 0.0, L)
				var p1 := clampf(float(pn[1]) * L, 0.0, L)
				var rest: Array = []
				for rn in runs:
					if rn[1] <= p0 or rn[0] >= p1:
						rest.append(rn)
						continue
					if rn[0] < p0:
						rest.append([rn[0], p0, rn[2]])
					if rn[1] > p1:
						rest.append([p1, rn[1], rn[2]])
				rest.append([p0, p1, pn[2]])
				runs = rest
			for rn in runs:
				box(rn[0], top - 0.02, zf - 0.3, rn[1] - rn[0], y_fill - top + 0.02, 0.28, _mat(rn[2]))
		var y_wall := _ey + (_ez + 0.1) * _slope
		var run := (_ez + 0.1) / 1.6
		quad(Vector3(-0.12, _ey, _ez), Vector3(L + 0.12, _ey, _ez), Vector3(L + 0.12, y_wall, -0.1), Vector3(-0.12, y_wall, -0.1), _roof_key, Vector3(0.0, 1.0, 0.2),
			[Vector2(-0.12 / 1.6, run), Vector2((L + 0.12) / 1.6, run), Vector2((L + 0.12) / 1.6, 0.0), Vector2(-0.12 / 1.6, 0.0)])
	else:                                                     # a flat roof: its parapet along the front
		for rn in _top_runs:
			box(rn[0], top - 0.3, zf - 0.25, rn[1] - rn[0], 0.3, 0.25, side_key)

# The houses of Calle de Alemania, each from Catastro's record and its photo of the front (tools/casas/<reference>/).
# Where Catastro's photo shows the house's other street (it stands on a corner, or backs on to this one), the front
# on Calle de Alemania keeps the photo's materials and the openings are the ones it has on this side.
## The house you inherit, Calle de Alemania 5: old, low, the lime coming away from the adobe, a corral gate beside the
## door, and a roof that is there in places. (Catastro has the plot as bare ground: this one is made up.)
## One of the twenty-four terraced houses of 2009 (Calle de los Segadores, Calle de los Labradores), from Catastro's
## photos and parts. Its front is the whole width of its plot, on the line of the garage door. On one side (`side`:
## "L" or "R" as you face it) the garage stands forward to the pavement, a terrace with a white rail on top of it;
## beside it the house stands 4 m back behind a little garden and its low wall and white railing, a tiled porch over
## the door; two floors of ochre render, white blinds, a white grille on the ground-floor window; a tiled roof.
func _adosado(side: String) -> void:
	var W: float = length
	var H: float = top
	var wall_k := "r%d" % 0xe4b25a
	var gar_k := "r%d" % 0xd39a40
	var foot_k := "r%d" % 0xc48f62
	var white := 0xf4f2ec
	var gw := 3.25
	var left: bool = side == "L"
	var gx: float = 0.0 if left else W - gw             # the garage
	var hx0: float = gw if left else 0.0                # the stretch of the house that shows beside it
	var hx1: float = W if left else W - gw
	var F := -4.15                                      # the house's own front
	var back := -14.4
	var gh := 2.95                                      # the garage, and the floor of the terrace
	var f1 := 3.0
	# --- the house: ground floor behind the garden, the upper floor right across ---
	var door_x: float = (hx0 + 0.35) if left else (hx1 - 1.3)
	var win_x: float = (hx0 + 2.3) if left else (hx0 + 0.9)
	wall(hx0, hx1, -1.4, f1, F, 0.25, [Rect2(door_x, 0.0, 0.95, 2.1), Rect2(win_x, 1.0, 1.5, 1.15)], wall_k)
	panel_door(door_x, 0.0, 0.95, 2.1, F, 0x6a4a2e)
	window(win_x, 1.0, 1.5, 1.15, F, 0.55, white, white)
	grille(win_x, 1.0, 1.5, 1.15, F)
	box(hx0, 0.0, F, hx1 - hx0, 0.45, 0.03, foot_k)
	var up_a: float = hx0 + (hx1 - hx0) * 0.24 - 0.6
	var up_b: float = hx0 + (hx1 - hx0) * 0.74 - 0.6
	var tdoor: float = gx + gw / 2.0 - 0.45
	wall(0.0, W, f1, H, F, 0.25, [Rect2(up_a, f1 + 1.0, 1.2, 1.1), Rect2(up_b, f1 + 1.0, 1.2, 1.1), Rect2(tdoor, f1 + 0.05, 0.9, 2.05)], wall_k)
	window(up_a, f1 + 1.0, 1.2, 1.1, F, 0.7, white, white)
	window(up_b, f1 + 1.0, 1.2, 1.1, F, 0.35, white, white)
	window(tdoor, f1 + 0.05, 0.9, 2.05, F, 0.25, white, white)
	# where one house ends and the next begins: a dark line down the front, and down the garage's outer corner
	for x in [-0.02, W - 0.02]:
		box(x, -1.4, F, 0.04, H + 1.4, 0.02, 0x2a2420)
	box((-0.02) if left else (W - 0.02), -1.4, 0.0, 0.04, gh + 1.7, 0.02, 0x2a2420)
	# its ends and its back, with their gables; the roof, its ridge along the street
	var ridge_z: float = (F + back) / 2.0
	var ridge_y: float = H + 1.45
	for x in [0.0, W]:
		var n := Vector3(-1.0 if x == 0.0 else 1.0, 0, 0)
		quad(Vector3(x, -1.4, back), Vector3(x, -1.4, F), Vector3(x, H, F), Vector3(x, H, back), wall_k, n)
		tri(Vector3(x, H, back), Vector3(x, H, F), Vector3(x, ridge_y, ridge_z), wall_k, n)
	quad(Vector3(0, -1.4, back), Vector3(W, -1.4, back), Vector3(W, H, back), Vector3(0, H, back), wall_k, Vector3(0, 0, -1))
	boxes += 3
	var eave := 0.4
	var run: float = (F + eave - ridge_z) / 1.6
	quad(Vector3(0, H - 0.08, F + eave), Vector3(W, H - 0.08, F + eave), Vector3(W, ridge_y, ridge_z), Vector3(0, ridge_y, ridge_z), "tiles", Vector3(0, 1, 0.3),
		[Vector2(0, run), Vector2(W / 1.6, run), Vector2(W / 1.6, 0), Vector2(0, 0)])
	quad(Vector3(0, H - 0.08, back - eave), Vector3(W, H - 0.08, back - eave), Vector3(W, ridge_y, ridge_z), Vector3(0, ridge_y, ridge_z), "tiles", Vector3(0, 1, -0.3),
		[Vector2(0, run), Vector2(W / 1.6, run), Vector2(W / 1.6, 0), Vector2(0, 0)])
	box(0.0, H - 0.16, F, W, 0.1, eave, 0xc9a07a)
	box(W * 0.5 - 0.3, ridge_y - 0.5, ridge_z - 1.6, 0.6, 1.1, 0.6, wall_k)                # the chimney, and its cap
	box(W * 0.5 - 0.36, ridge_y + 0.6, ridge_z - 1.66, 0.72, 0.08, 0.72, 0xb0603e)
	# --- the garage, standing forward to the pavement; its door; the terrace on top, railed in white ---
	wall(gx, gx + gw, -1.4, gh, 0.0, 0.25, [Rect2(gx + 0.33, 0.0, gw - 0.66, 2.3)], gar_k)
	sect_door(gx + 0.33, 0.0, gw - 0.66, 2.3, 0.0, white)
	for x in [gx, gx + gw - 0.22]:
		box(x, -1.4, F, 0.22, gh + 1.4, -F - 0.25, gar_k)
	box(gx + 0.015, gh - 0.175, F, gw - 0.03, 0.16, -F - 0.015, 0xc9c4b8)      # (its floor 1.5 cm in from the walls' faces and under their tops: zfighting_repaso.md)
	box(gx, gh, -0.24, gw, 0.3, 0.24, gar_k)                                              # a low kerb round the terrace
	rail(gx + gw / 2.0, gh + 0.3, gw - 0.1, -0.3, 0.7, true)
	var open_x: float = (gx + gw - 0.2) if left else gx                                 # its side over the garden: railed too
	box(open_x, gh, F, 0.2, 0.3, -F, gar_k)
	var zz: float = F + 0.3
	while zz < -0.4:
		box(open_x + 0.07, gh + 0.3, zz, 0.06, 0.7, 0.06, 0xe8e4d8)
		zz += 0.17
	box(open_x + 0.06, gh + 0.96, F + 0.25, 0.08, 0.05, -F - 0.45, 0xe8e4d8)
	box((gx + gw + 0.02) if left else (gx - 0.1), 0.0, -0.12, 0.08, gh + 0.2, 0.08, white)       # the rainwater pipe down its corner
	# --- the porch: a strip of tiled roof over the door, from the house out ---
	var py := 2.86
	var pd := 1.75
	quad(Vector3(hx0, py - 0.42, F + pd), Vector3(hx1, py - 0.42, F + pd), Vector3(hx1, py, F), Vector3(hx0, py, F), "tiles", Vector3(0, 1, 0.3),
		[Vector2(hx0 / 1.6, pd / 1.6), Vector2(hx1 / 1.6, pd / 1.6), Vector2(hx1 / 1.6, 0), Vector2(hx0 / 1.6, 0)])
	box(hx0, py - 0.52, F + pd - 0.06, hx1 - hx0, 0.1, 0.08, 0x8a5a3a)
	boxes += 1
	# --- the garden: paved; a low wall and a white railing along the pavement, a gate by the garage, the meter box ---
	box(hx0, -1.4, F, hx1 - hx0, 1.44, -F - 0.2, 0xc99270)             # (a solid floor: the street may fall away under it)
	var gate0: float = hx0 + 0.15 if left else hx1 - 1.15
	var w0: float = (gate0 + 1.0) if left else hx0
	var w1: float = hx1 if left else gate0
	box(hx0, -1.4, -0.22, hx1 - hx0, 1.44, 0.2, foot_k)
	box(w0, 0.0, -0.22, w1 - w0, 0.55, 0.2, foot_k)
	rail((w0 + w1) / 2.0, 0.6, w1 - w0 - 0.7, -0.28, 0.6, true)
	var meter: float = (w1 - 0.62) if left else w0 + 0.05
	box(meter, 0.55, -0.26, 0.56, 0.86, 0.28, white)
	box(meter + 0.06, 0.62, 0.02, 0.44, 0.72, 0.012, 0xdad6cc)
	for gp in [gate0, gate0 + 0.94]:
		box(gp, 0.0, -0.2, 0.06, 1.15, 0.06, 0xe8e4d8)
	for k in range(6):
		box(gate0 + 0.1 + k * 0.15, 0.1, -0.19, 0.04, 1.0, 0.04, 0xe8e4d8)
	box(gate0, 1.06, -0.2, 1.0, 0.05, 0.05, 0xe8e4d8)
	_acera(W)

## A front garden's fence on the plot line at the pavement, the house standing back behind its garden (the terraced
## houses of the Calle de las Viñas, their fronts 6 m back). The user, 5 Dec 2026: «se supone que todas las casas están
## a la misma distancia de la carretera pero luego cambia la entrada (unas tienen cochera cubierta, otras jardinillo,
## otras bancos, casi todas vallas, ...)». Its key (rc null, casas_calles.gd CIERRES) has the plot line for its front;
## `p` is its stretches from the left end as you face it, in metres: [from, to, kind, {...}], a pillar at each end of
## each. Kinds: "valla" a low wall with an iron railing on it, "seto" the same with a hedge behind, "lamas" a low wall
## with brown slats on it, "muro" a wall of pale stone panels, "puerta" a wooden door in it, "verja" an iron gate,
## "porton" a double iron gate for a car (sheet below, bars above), "porche" an iron gate under a tiled roof on brick
## pillars. In {...}: "b" the low wall's colour (or the wall's, or a masonry), "c" the iron's (the door's, the slats'), "p"
## the pillars' (a colour or a masonry), "v" the hedge's, "vh" its height, "d" how deep a porch's roof goes in, "h" ivy
## grown in an arch over a gate, "sin0" / "sin1" no pillar at its start / end (where another fence's pillar turns the corner).
## Two kinds draw no fence but the ground (the user, 5 Dec 2026: «El suelo de los jardines lo cambiaría a algo más tipo
## césped»): "cesped" the garden's lawn behind the fence, from "z" in to "d" in; "solado" paving in front of it from "z" out
## to "d", "y" over the ground, kept off the street's own pavement. And by the Camino de las Sierras: "cuneta" a concrete
## ditch out in front ("o" its near edge, "w" its width, "f" its floor, "e0"/"e1" its ends: 1 a wall, 2 a culvert's
## mouth, "auto" into a pipe under every street that crosses it, with a red railing over each mouth), "losa" a slab of
## concrete over it from "za" to "zb" (the way in to a gate), "malla" a fence of galvanised wire mesh on posts ("h" its
## height, "g" 1 a gate of tube in it), "murete" a plain concrete wall ("h", "t" its thickness: a planter's, a kerb), "grava" a lane's gravel laid
## like "solado" (from "z" out to "d"), "baranda" a railing of red tubes from (from, "za") to (to, "zb"), along the fence or across it.
func _cierre(p: Array) -> void:
	var L: float = length
	var posts := {}                     # x -> [height, what]
	for s in p:
		var x0: float = float(s[0])
		var x1: float = float(s[1])
		var kind := String(s[2])
		var o: Dictionary = s[3] if s.size() > 3 else {}
		if kind == "cesped" or kind == "solado" or kind == "grava":
			_suelo(x0, x1, kind, o)
			continue
		if kind == "cuneta":
			_cuneta(x0, x1, o)
			continue
		if kind == "losa":
			_losa(x0, x1, float(o.get("za", -1.0)), float(o.get("zb", 2.0)))
			continue
		if kind == "baranda":
			_baranda(x0, float(o.get("za", 0.0)), x1, float(o.get("zb", o.get("za", 0.0))), int(o.get("c", 0xb0302a)))
			continue
		if kind == "malla":
			_malla(x0, x1, o)
			continue
		if kind == "murete":
			box(x0, FOOT, -float(o.get("t", 0.25)), x1 - x0, float(o.get("h", 0.8)) - FOOT, float(o.get("t", 0.25)), int(o.get("c", 0xb9b3a7)))
			continue
		if kind == "pretil":
			_pretil(x0, x1, o)
			continue
		if kind == "barandal":
			_barandal(x0, x1, o)
			continue
		var w := x1 - x0
		var iron: int = int(o.get("c", 0x6e2422))
		var low = String(o["b"]) if o.get("b") is String else "r%d" % int(o.get("b", 0x8e2f2c))
		var ph := 1.8
		match kind:
			"valla", "seto":
				box(x0, FOOT, -0.25, w, 0.55 - FOOT, 0.25, low)
				box(x0, 0.55, -0.27, w, 0.04, 0.29, 0xe8e2d4)                       # its coping
				_verja(x0 + 0.05, x1 - 0.05, 0.59, 1.0, -0.14, iron)
				if kind == "seto":
					box(x0 + 0.1, 0.0, -0.95, w - 0.2, float(o.get("vh", 1.85)), 0.68, "r%d" % int(o.get("v", 0x3f5f2e)))
			"lamas":
				box(x0, FOOT, -0.25, w, 0.6 - FOOT, 0.25, low)
				for k in range(7):
					box(x0, 0.64 + k * 0.155, -0.17, w, 0.12, 0.05, int(o.get("c", 0x7a5636)))
			"muro":
				box(x0, FOOT, -0.3, w, 1.65 - FOOT, 0.3, "r%d" % int(o.get("b", 0xe6dcc6)))
				box(x0 - 0.02, 1.65, -0.32, w + 0.04, 0.06, 0.34, 0xd6ccb4)          # its coping
				for k in range(1, 4):                                                # the joints of its panels
					box(x0, k * 0.5 - 0.0075, 0.0, w, 0.015, 0.004, 0xc9bda4)
				var n := maxi(1, int(round(w / 1.0)))
				for k in range(1, n):
					box(x0 + k * w / n - 0.0075, 0.0, 0.0, 0.015, 1.65, 0.004, 0xc9bda4)
				ph = 1.75
			"puerta":
				box(x0, FOOT, -0.3, w, 0.04 - FOOT, 0.3, 0xb8b0a0)                  # its step
				box(x0, 0.04, -0.2, w, 2.0, 0.06, int(o.get("c", 0x6a4a30)))        # the door
				box(x0, 2.04, -0.32, w, 0.16, 0.34, "r%d" % int(o.get("b", 0xe6dcc6)))   # the lintel
				box(x0 + w - 0.2, 0.95, -0.15, 0.03, 0.14, 0.04, 0x2a2622)            # its handle
				ph = 2.2
			"verja":
				box(x0, FOOT, -0.22, w, 0.05 - FOOT, 0.22, 0xb8b0a0)
				_verja(x0 + 0.03, x1 - 0.03, 0.05, 1.75, -0.13, iron)
				if o.has("h"):                  # ivy grown over it in an arch (the corner of the Viñas, Street View 2024)
					var iv := "r%d" % int(o.get("v", 0x3a5a2a))
					box(x0 - 0.35, 0.55, -0.75, 0.33, 1.9, 0.5, iv)
					box(x1 + 0.02, 0.55, -0.75, 0.33, 1.9, 0.5, iv)
					box(x0 - 0.35, 2.0, -0.75, w + 0.7, 0.5, 0.5, iv)
			"porton":
				box(x0, FOOT, -0.22, w, 0.05 - FOOT, 0.22, 0xb8b0a0)
				box(x0 + 0.03, 0.08, -0.14, w - 0.06, 0.85, 0.025, iron)              # sheet below...
				_verja(x0 + 0.03, x1 - 0.03, 0.05, 1.8, -0.13, iron)                  # ...bars above
				box(x0 + w / 2.0 - 0.03, 0.05, -0.15, 0.06, 1.8, 0.05, iron)           # where its two leaves meet
			"porche":
				box(x0, FOOT, -0.22, w, 0.05 - FOOT, 0.22, 0xb8b0a0)
				_verja(x0 + 0.03, x1 - 0.03, 0.05, 1.9, -0.13, iron)
				ph = 2.55
		if kind == "porche" or (s.size() > 3 and o.has("roof")):
			ph = maxf(ph, 2.55)                 # (the pillars go up to the roof they carry: the inn's porch on the Carretera Antigua, 6 Dec 2026)
			var dp: float = float(o.get("d", 2.2))
			quad(Vector3(x0 - 0.2, 2.55, 0.3), Vector3(x1 + 0.2, 2.55, 0.3), Vector3(x1 + 0.2, 2.8, -dp), Vector3(x0 - 0.2, 2.8, -dp), "tiles", Vector3(0, 0.97, 0.12),
				[Vector2(x0 - 0.2, dp + 0.3) / 1.6, Vector2(x1 + 0.2, dp + 0.3) / 1.6, Vector2(x1 + 0.2, 0) / 1.6, Vector2(x0 - 0.2, 0) / 1.6])
			box(x0 - 0.2, 2.47, -dp, w + 0.4, 0.06, dp + 0.3, 0x8a5a3a)           # its underside of boards
			box(x0 - 0.2, 2.35, 0.1, w + 0.4, 0.12, 0.14, 0xe8e2d4)                # the white edge along its front
		for ei in range(2):
			if o.get("sin%d" % ei, false):
				continue
			var k := snappedf(x0 if ei == 0 else x1, 0.01)
			if not posts.has(k) or float(posts[k][0]) < ph:
				posts[k] = [ph, o.get("p", 0xf2efe6)]
	for k in posts:                     # the pillars: at each end of each stretch, inside the plot's own line
		var x: float = clampf(float(k), 0.17, L - 0.17)
		var what = posts[k][1]
		box(x - 0.17, FOOT, -0.36, 0.34, float(posts[k][0]) - FOOT, 0.4, ("r%d" % int(what)) if (what is int or what is float) else String(what))
		box(x - 0.2, float(posts[k][0]), -0.39, 0.4, 0.05, 0.46, 0xe8e2d4)       # its cap

## a garden's ground (_cierre): its lawn behind the fence ("cesped", from z0 in to deep in) or paving in front of it
## ("solado", out to deep, but never onto the street's own pavement: MapData.PAVEMENT_OUT), over the ground a metre at a time
func _suelo(x0: float, x1: float, kind: String, o: Dictionary) -> void:
	var deep := float(o.get("d", 5.0))
	var z0 := float(o.get("z", 0.3 if kind == "cesped" else 0.02))
	var lift := float(o.get("y", 0.03))
	var n := maxi(1, int(ceil((x1 - x0) / 1.0)))
	for i in range(n):
		var xa := x0 + (x1 - x0) * i / n
		var xb := x0 + (x1 - x0) * (i + 1) / n
		if kind == "cesped":
			quad(_ground(xa, -z0, 0.08), _ground(xb, -z0, 0.08), _ground(xb, -deep, 0.08), _ground(xa, -deep, 0.08), kind, Vector3.UP)
			continue
		var da := _hasta(xa, z0, deep)
		var db := _hasta(xb, z0, deep)
		if da < z0 + 0.4 or db < z0 + 0.4:
			continue
		quad(_ground(xa, z0, lift), _ground(xb, z0, lift), _ground(xb, db - 0.15, lift), _ground(xa, da - 0.15, lift), kind, Vector3.UP)
		quad(_ground(xa, da - 0.15, lift + 0.02), _ground(xb, db - 0.15, lift + 0.02), _ground(xb, db, lift + 0.02), _ground(xa, da, lift + 0.02), 0xb9b4a8, Vector3.UP)      # its kerb
		boxes += 5                              # (its pieces count as a house's for the self-test: a gravel lane's key has nothing else, ate_10g)

## how far out from the fence, at x, paving from z0 may go (to "deep" at most) before it meets the pavement of any street,
## the one ahead or one at its side (a garden's side fence on the Camino de las Sierras has the Calle de las Viñas beside)
func _hasta(x: float, z0: float, deep: float) -> float:
	var keep := MapData.PAVEMENT_OUT / 2.0 - 0.03      # (a little under the street's pavement, which lies lower: no earth between)
	var z := z0
	for k in range(24):                 # (the distance to a street's edge never changes faster than one walks: step by it)
		var step := MapData.road_edge_dist(_on_map(x, z)) - keep
		if step < 0.02 or z >= deep:
			break
		z += step
	return minf(z, deep)

## A concrete ditch out in front of the fence, from x0 to x1 (_cierre "cuneta"): sloping sides from a concrete edge to a
## narrow floor. The ground cannot be dug from here (the earth is one sheet, world.gd ROAD_Y under the ground, and the
## houses have no bodies), so its floor lies just over the earth: some 0.2 m down, to be seen, not walked in.
func _cuneta(x0: float, x1: float, o: Dictionary) -> void:
	var z0 := float(o.get("o", 2.2))
	var z1 := z0 + float(o.get("w", 1.3))
	var f := float(o.get("f", -0.14))
	var top := 0.04
	var s0 := z0 + 0.12                 # where its sides start down...
	var s1 := z1 - 0.12
	var f0 := s0 + 0.22                 # ...and where they meet its floor
	var f1 := s1 - 0.22
	var n := maxi(1, int(ceil((x1 - x0) / 1.0)))
	var auto := int(o.get("auto", 0)) != 0   # ("auto": it goes into a pipe wherever another street's pavement crosses it)
	var keep := MapData.PAVEMENT_OUT / 2.0 + 0.05
	var open: Array[bool] = []
	for i in range(n):
		var xm := x0 + (x1 - x0) * (i + 0.5) / n
		open.append(not auto or (MapData.road_edge_dist(_on_map(xm, z0 - 0.3)) >= keep and MapData.road_edge_dist(_on_map(xm, z1)) >= keep))
	for i in range(n):
		if not open[i]:
			continue
		boxes += 5                              # (its pieces count as a house's for the self-test: a ditch's key has nothing else)
		var xa := x0 + (x1 - x0) * i / n
		var xb := x0 + (x1 - x0) * (i + 1) / n
		quad(_ground(xa, f0, f), _ground(xb, f0, f), _ground(xb, f1, f), _ground(xa, f1, f), 0x8a867c, Vector3.UP)                 # its floor, stained by the water
		quad(_ground(xa, s0, top), _ground(xb, s0, top), _ground(xb, f0, f), _ground(xa, f0, f), 0xb0aa9e, Vector3(0.0, 0.6, 0.8))     # the side by the fence
		quad(_ground(xa, f1, f), _ground(xb, f1, f), _ground(xb, s1, top), _ground(xa, s1, top), 0xb0aa9e, Vector3(0.0, 0.6, -0.8))    # the side by the road
		quad(_ground(xa, z0, top), _ground(xb, z0, top), _ground(xb, s0, top), _ground(xa, s0, top), 0xc8c2b4, Vector3.UP)          # its edges
		quad(_ground(xa, s1, top), _ground(xb, s1, top), _ground(xb, z1, top), _ground(xa, z1, top), 0xc8c2b4, Vector3.UP)
		for e in range(2):                      # its ends: the key's own, or where a street crosses it
			var x := xa if e == 0 else xb
			var nx := 1.0 if e == 0 else -1.0   # (facing into the ditch)
			var k := 0
			if e == 0 and i == 0:
				k = int(o.get("e0", 0))
			elif e == 1 and i == n - 1:
				k = int(o.get("e1", 0))
			elif not open[i - 1 if e == 0 else i + 1]:
				k = 3
			if k == 0:
				continue
			quad(_ground(x, s0, top), _ground(x, s1, top), _ground(x, f1, f), _ground(x, f0, f), 0xb0aa9e, Vector3(nx, 0.0, 0.0))
			if k >= 2:                          # the mouth of the culvert it runs on in
				var xm := x + nx * 0.01
				quad(_ground(xm, f0 + 0.04, f + 0.01), _ground(xm, f1 - 0.04, f + 0.01), _ground(xm, f1 - 0.04, top - 0.03), _ground(xm, f0 + 0.04, top - 0.03), 0x2a2622, Vector3(nx, 0.0, 0.0))
			if k == 3:                          # and over it, by the street, a red railing across
				_baranda(x - nx * 0.1, z0 - 0.1, x - nx * 0.1, z1 + 0.1, 0xb0302a)

## a fence of galvanised wire mesh from x0 to x1 (_cierre "malla"): posts at most 2.5 m apart, the mesh as fine wires
## 30 cm apart up and 60 cm along (finer read as a white grid from the road); "g" 1 a gate of tube with its own frame (the fields of the Camino de las Sierras)
func _malla(x0: float, x1: float, o: Dictionary) -> void:
	var h := float(o.get("h", 1.6))
	var w := x1 - x0
	var gate := int(o.get("g", 0)) != 0
	var c := 0x8f9497
	var n := maxi(1, int(ceil(w / 2.5)))
	for i in range(n + 1):
		if gate and i > 0 and i < n:
			continue
		box(x0 + w * i / n - 0.025, FOOT, -0.06, 0.05, h + 0.05 - FOOT, 0.05, c)
	if gate:
		box(x0 + w / 2.0 - 0.02, 0.05, -0.05, 0.04, h - 0.05, 0.04, 0xb4b8ba)        # where its two leaves meet
		for y in [0.08, h - 0.04]:
			box(x0, y, -0.05, w, 0.04, 0.04, 0xb4b8ba)
	for k in range(int(h / 0.3) + 1):
		box(x0, 0.06 + k * 0.3, -0.04, w, 0.01, 0.01, 0x767b7d)
	for i in range(1, int(w / 0.6)):
		box(x0 + i * w / int(w / 0.6), 0.06, -0.04, 0.01, h - 0.08, 0.01, 0x767b7d)

## a slab of concrete laid over the ditch from x0 to x1, from za to zb out (a gate's way in from the road): its top
## follows the ground 8 cm over it, its edges go down to the earth
func _losa(x0: float, x1: float, za: float, zb: float) -> void:
	var c := 0x9f9a90
	var top := 0.08
	var down := -0.2
	var n := maxi(1, int(ceil((zb - za) / 1.0)))
	for i in range(n):
		var a := za + (zb - za) * i / n
		var b := za + (zb - za) * (i + 1) / n
		quad(_ground(x0, a, top), _ground(x1, a, top), _ground(x1, b, top), _ground(x0, b, top), c, Vector3.UP)
		quad(_ground(x0, a, down), _ground(x0, a, top), _ground(x0, b, top), _ground(x0, b, down), c, Vector3(-1.0, 0.0, 0.0))
		quad(_ground(x1, a, top), _ground(x1, a, down), _ground(x1, b, down), _ground(x1, b, top), c, Vector3(1.0, 0.0, 0.0))
	quad(_ground(x0, zb, down), _ground(x1, zb, down), _ground(x1, zb, top), _ground(x0, zb, top), 0x8c877e, Vector3(0.0, 0.0, 1.0))

## a railing of red tubes on posts from (xa, za) to (xb, zb) in the frame, along the fence (za == zb) or across it (xa == xb)
func _baranda(xa: float, za: float, xb: float, zb: float, c: int) -> void:
	var L := Vector2(xb - xa, zb - za).length()
	var n := maxi(1, int(ceil(L / 1.6)))
	var g: float = _ground((xa + xb) / 2.0, (za + zb) / 2.0, 0.0).y
	for i in range(n + 1):
		box(lerpf(xa, xb, float(i) / n) - 0.025, g, lerpf(za, zb, float(i) / n) - 0.025, 0.05, 1.0, 0.05, c)
	for h in [0.45, 0.9]:
		if absf(xb - xa) >= absf(zb - za):
			box(minf(xa, xb), g + h, za - 0.03, absf(xb - xa), 0.05, 0.06, c)
		else:
			box(xa - 0.03, g + h, minf(za, zb), 0.06, 0.05, absf(zb - za), c)

## an iron railing or gate along the front from x0 to x1: uprights every 12 cm between a bar at its foot and one on top
func _verja(x0: float, x1: float, y: float, h: float, z: float, c: int) -> void:
	var n := maxi(2, int(round((x1 - x0) / 0.12)))
	for i in range(n + 1):
		box(x0 + (x1 - x0 - 0.02) * i / n, y, z, 0.02, h, 0.02, c)
	box(x0, y, z - 0.01, x1 - x0, 0.04, 0.04, c)
	box(x0, y + h - 0.04, z - 0.01, x1 - x0, 0.04, 0.04, c)

## The bridge of the Camino de las Sierras over the stream (Street View, November 2024; the user, 6 Dec 2026: «Sí,
## tanda C»): at each end, on both sides, a parapet of grey-ochre rubble some 0.75 m high under a coping of pale dressed
## stone that stands out over both its faces, a square pillar of dressed stone at each end (_cierre "pretil"; "sin0" /
## "sin1" leave out that end's pillar). Its face to the road is the key's own line; it follows the ground a stretch at a time.
func _pretil(x0: float, x1: float, o: Dictionary) -> void:
	var T := 0.45
	var H := float(o.get("h", 0.75))
	var P := 0.52                                # (the pillars' side)
	var xs := x0 + (0.0 if o.get("sin0", false) else P)
	var xe := x1 - (0.0 if o.get("sin1", false) else P)
	var n := maxi(1, int(ceil((xe - xs) / 1.25)))       # (a stretch of 1.25 m at most: it follows the ground)
	for i in range(n):
		var xa := xs + (xe - xs) * i / n
		var xb := xs + (xe - xs) * (i + 1) / n
		var g: float = _ground((xa + xb) / 2.0, -T / 2.0, 0.0).y
		box(xa, FOOT, -T, xb - xa, g + H - FOOT, T, "stone")
		box(xa, g + H, -T - 0.06, xb - xa, 0.12, T + 0.12, 0xc9c5b9)          # its coping
	for e in range(2):
		if o.get("sin%d" % e, false):
			continue
		var x := x0 if e == 0 else x1 - P
		var g: float = _ground(x + P / 2.0, -T / 2.0, 0.0).y
		box(x, FOOT, -T - 0.04, P, g + 1.02 - FOOT, T + 0.08, 0xc4bfb2)
		box(x - 0.03, g + 1.02, -T - 0.07, P + 0.06, 0.09, T + 0.14, 0xcfcbc0)   # its cap

## ...and between them, over the stream bed, railings of dark brown iron on a concrete kerb (_cierre "barandal"): a post
## every two metres or so, bars 16 cm apart, and along the top under the handrail a band of crossed bars, the loops of
## the photo. "c" its colour.
func _barandal(x0: float, x1: float, o: Dictionary) -> void:
	var c: int = int(o.get("c", 0x3b2a22))
	var n := maxi(1, int(ceil((x1 - x0) / 2.0)))
	var k := 0.0
	for i in range(n):
		var xa := x0 + (x1 - x0) * i / n
		var xb := x0 + (x1 - x0) * (i + 1) / n
		var w := xb - xa
		k = _ground((xa + xb) / 2.0, -0.12, 0.0).y + 0.16          # (the kerb's top)
		box(xa, FOOT, -0.4, w, k - FOOT, 0.52, 0xbab5a9)            # the kerb
		box(xa, k, -0.2, 0.06, 0.99, 0.06, c)                       # the post
		box(xa, k + 0.1, -0.185, w, 0.035, 0.03, c)                 # the rail at the foot of the bars,
		box(xa, k + 0.78, -0.185, w, 0.03, 0.03, c)                 # the one under the band,
		box(xa, k + 0.95, -0.195, w, 0.04, 0.05, c)                 # the handrail
		var m := maxi(2, int(round(w / 0.16)))
		for j in range(1, m):
			box(xa + w * j / m - 0.01, k + 0.13, -0.18, 0.02, 0.82, 0.02, c)
		for j in range(m):                       # the band: in each gap a pair of bars crossed, seen from either side
			var ba := xa + w * j / m + 0.02
			var bb := xa + w * (j + 1) / m - 0.02
			for p in [[Vector2(ba, k + 0.81), Vector2(bb, k + 0.95)], [Vector2(ba, k + 0.95), Vector2(bb, k + 0.81)]]:
				var d: Vector2 = (p[1] - p[0]).normalized()
				var q := Vector2(-d.y, d.x) * 0.01
				for z in [-0.16, -0.18]:
					var nz := Vector3(0, 0, 1) if z > -0.17 else Vector3(0, 0, -1)
					quad(Vector3(p[0].x - q.x, p[0].y - q.y, z), Vector3(p[1].x - q.x, p[1].y - q.y, z), Vector3(p[1].x + q.x, p[1].y + q.y, z), Vector3(p[0].x + q.x, p[0].y + q.y, z), c, nz)
	box(x1 - 0.06, k, -0.2, 0.06, 0.99, 0.06, c)                     # the last post

## A wall of the roofless field huts by the stream (sie_casilla, sie_corral): from a to b in the house's frame (its middle
## line), T thick, h high and, if "rough", broken along its top; render gone dirty white over a band of earth-stained
## foot; holes [from, to, sill, top] along it (sill 0: a doorway); "solid" also makes it a wall to walk into (MapData.outlines).
func _tapia(a: Vector2, b: Vector2, h: float, holes: Array, rng: RandomNumberGenerator, solid := true, rough := true, T := 0.25) -> void:
	var L := a.distance_to(b)
	var d := (b - a) / L
	_xf = Transform3D(Basis(Vector3(d.x, 0.0, d.y), Vector3.UP, Vector3(-d.y, 0.0, d.x)), Vector3(a.x, 0.0, a.y))
	var wall := "r%d" % 0xe0dbcf
	var foot := "r%d" % 0xb7aa92
	var cuts: Array[float] = [0.0, L]
	for hl in holes:
		cuts.append(clampf(float(hl[0]), 0.0, L))
		cuts.append(clampf(float(hl[1]), 0.0, L))
	cuts.sort()
	for i in range(cuts.size() - 1):
		var p := cuts[i]
		var q := cuts[i + 1]
		if q - p < 0.02:
			continue
		var hole: Array = []
		for hl in holes:
			if p >= float(hl[0]) - 0.01 and q <= float(hl[1]) + 0.01:
				hole = hl
		var m := maxi(1, int(ceil((q - p) / 0.8)))
		for j in range(m):
			var xa := p + (q - p) * j / m
			var xb := p + (q - p) * (j + 1) / m
			var g: float = _ground((xa + xb) / 2.0, 0.0, 0.0).y
			var ht := h - (rng.randf_range(0.06, 0.3) if rough and rng.randf() < 0.22 else 0.0)     # (its top, broken here and there)
			if hole.is_empty():
				box(xa, FOOT, -T / 2.0, xb - xa, g + ht - FOOT, T, wall)
				box(xa, FOOT, -T / 2.0 - 0.015, xb - xa, g + 0.4 - FOOT, T + 0.03, foot)
				continue
			var sill := float(hole[2])
			var tp := float(hole[3])
			if sill > 0.0:
				box(xa, FOOT, -T / 2.0, xb - xa, g + sill - FOOT, T, wall)
				box(xa, FOOT, -T / 2.0 - 0.015, xb - xa, g + minf(0.4, sill - 0.05) - FOOT, T + 0.03, foot)
			ht = maxf(ht, tp + 0.3)
			box(xa, g + tp, -T / 2.0, xb - xa, ht - tp, T, wall)
	if solid:
		var ol := PackedVector2Array([_on_map(0.0, -T / 2.0), _on_map(L, -T / 2.0), _on_map(L, T / 2.0), _on_map(0.0, T / 2.0)])
		MapData.outlines.append(ol)
		if not MapData._wall_grid.is_empty():
			for k in range(ol.size()):
				var p1: Vector2 = ol[k]
				var p2: Vector2 = ol[(k + 1) % ol.size()]
				MapData._grid_add(MapData._wall_grid, p1.min(p2), p1.max(p2), [p1, p2])
	_xf = Transform3D.IDENTITY

## The roofless hut in the waste ground east of the bridge (IGN orthophoto and Street View, November 2024; the user, 6
## Dec 2026: «Sí, tanda C»): its front the west face, 5.6 m (north to south), 7.6 deep. Two rooms under walls of 2.7 m
## to the north, a lower lean-to of two more to the south; a brown door in the west face with a peña's tag beside it
## (props.gd). Some twelve metres east, a bare slab of concrete where another stood (drawn from here: it has no key of
## its own, nothing on it to walk into).
func _sie_casilla() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var T := 0.25
	var t := T / 2.0
	var D := 7.6
	var hi := 2.7
	var lo := 1.9
	# the main block, x 0..3.8: the west and east walls own the corners, the others run between them
	_tapia(Vector2(-t, -t), Vector2(3.8 + t, -t), hi, [[0.85, 1.75, 0.0, 2.05], [3.0, 3.5, 1.1, 1.85]], rng, false)   # the west face: the door, a window
	_tapia(Vector2(-t, -D + t), Vector2(3.8 + t, -D + t), hi, [[1.2, 2.0, 1.1, 1.8]], rng, false)                  # the east wall
	_tapia(Vector2(t, -T), Vector2(t, -D + T), hi, [[1.75, 2.55, 1.0, 1.8]], rng, false)                          # the north wall
	_tapia(Vector2(3.8, -T), Vector2(3.8, -D + T), hi, [[4.4, 5.2, 0.0, 2.0]], rng, false)                         # between it and the lean-to
	_tapia(Vector2(T, -4.0), Vector2(3.8 - t, -4.0), hi - 0.2, [[1.3, 2.1, 0.0, 2.0]], rng, false)                # between its two rooms
	# the lean-to, x 3.8..5.6, from 0.8 to 6.0 in
	_tapia(Vector2(3.8 + t, -0.8), Vector2(5.6 - t, -0.8), lo, [], rng, false)
	_tapia(Vector2(3.8 + t, -6.0), Vector2(5.6 - t, -6.0), lo, [], rng, false)
	_tapia(Vector2(5.6 - t, -0.8 - t), Vector2(5.6 - t, -6.0 + t), lo, [[1.0, 1.6, 0.9, 1.5], [3.1, 3.9, 0.0, 1.75]], rng, false)
	_tapia(Vector2(3.8 + t, -3.2), Vector2(5.6 - T, -3.2), lo - 0.15, [], rng, false)
	# the door, brown, shut, in the west face
	var g: float = _ground(1.3, 0.0, 0.0).y
	box(0.87, g, -0.07, 0.86, 2.0, 0.05, "w%d" % 0x6a3f26)
	if W != null and "hand_tags" in W:
		W.hand_tags.append([spot(2.35, 0.02), out, 1.0, base + g])
	# the slab: its corners on the map
	var c: Array[Vector2] = [_local(Vector2(-428.6, 508.2)), _local(Vector2(-425.9, 510.0)), _local(Vector2(-424.6, 506.9)), _local(Vector2(-427.3, 505.0))]
	var mid := (c[0] + c[2]) / 2.0
	var gs: float = _ground(mid.x, mid.y, 0.0).y + 0.16
	quad(Vector3(c[0].x, gs, c[0].y), Vector3(c[1].x, gs, c[1].y), Vector3(c[2].x, gs, c[2].y), Vector3(c[3].x, gs, c[3].y), 0xb4aea2, Vector3.UP)
	for k in range(4):
		var p: Vector2 = c[k]
		var q: Vector2 = c[(k + 1) % 4]
		var nm := Vector2(q.y - p.y, p.x - q.x).normalized()
		if nm.dot((p + q) / 2.0 - mid) < 0.0:
			nm = -nm
		quad(Vector3(p.x, FOOT, p.y), Vector3(q.x, FOOT, q.y), Vector3(q.x, gs, q.y), Vector3(p.x, gs, p.y), 0x9f998d, Vector3(nm.x, 0.0, nm.y))

## The roofless pen some twenty metres south-west of it (IGN orthophoto, Street View November 2024): four walls on a crooked square, its
## front the south-west one (9 m, the key's line) with two window holes and, at its west end, a little cell under a
## slab of concrete; the north-west wall lower with one hole; the other two fallen to stumps with gaps.
func _sie_corral() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var T := 0.25
	var t := T / 2.0
	var L: float = length
	var Nc := _local(Vector2(-455.2, 519.4))
	var E := _local(Vector2(-449.3, 522.6))
	var xw := Nc.x * 1.9 / -Nc.y                 # (where the north-west wall is 1.9 m in)
	_tapia(Vector2(0.0, -t), Vector2(3.4 + t, -t), 2.4, [], rng, false, false)                                   # the front: by the cell,
	_tapia(Vector2(3.4 + t, -t), Vector2(L, -t), 2.3, [[1.1, 2.0, 0.95, 1.75], [3.3, 4.1, 0.95, 1.75]], rng, false)   # then on with its two holes
	_tapia(Nc.normalized() * 0.3, Nc, 1.8, [[3.0, 3.8, 0.8, 1.5]], rng)                                           # the north-west wall
	var dne := (E - Nc).normalized()
	_tapia(Nc + dne * 0.2, Nc + dne * 2.0, 0.9, [], rng)                                                         # the north-east one, fallen
	_tapia(Nc + dne * 3.2, E, 0.6, [], rng)
	var Si := Vector2(L - t, -T)
	var des := (Si - E).normalized()
	_tapia(E + des * 0.2, E + des * 1.5, 0.8, [], rng)                                                           # the south-east one
	_tapia(E + des * 2.8, Si, 0.55, [], rng)
	# the cell at the west end, 3.4 m along the front and 1.9 in, its way in from the pen on its east side
	_tapia(Vector2(xw + 0.15, -1.9), Vector2(3.4, -1.9), 2.4, [], rng, true, false)
	_tapia(Vector2(3.4, -T), Vector2(3.4, -1.9 - t), 2.4, [[0.45, 1.25, 0.0, 2.0]], rng, true, false)
	var g: float = _ground(1.7, -1.0, 0.0).y + 2.54                  # (its top: it lies on the walls of 2.4)
	var sl := [Vector3(0.0, g, 0.08), Vector3(3.6, g, 0.08), Vector3(3.6, g, -2.08), Vector3(xw - 0.05, g, -2.08)]
	var c := 0xc9c4b8
	quad(sl[0], sl[1], sl[2], sl[3], c, Vector3.UP)                                                              # the slab over it
	var dn := Vector3(0.0, 0.14, 0.0)
	quad(sl[0] - dn, sl[1] - dn, sl[2] - dn, sl[3] - dn, c, Vector3.DOWN)
	for k in range(4):
		var p: Vector3 = sl[k]
		var q: Vector3 = sl[(k + 1) % 4]
		var nm := Vector3(q.z - p.z, 0.0, p.x - q.x).normalized()
		if nm.dot((p + q) / 2.0 - Vector3(1.8, g, -1.0)) < 0.0:
			nm = -nm
		quad(p - dn, q - dn, q, p, 0xb8b3a7, nm)

## The two bare yards at the back of Catastro 3988003, the old naves behind the office on the Calle de las Viñas (parts 4
## and 8: no roof in the IGN orthophoto, earth and stacked pallets; the user, 6 Dec 2026: «Sigue con la finca»): a block
## wall round them where they give on to the field and the lane, the naves' own walls on their north side; a grey
## sheet gate on the field. Their key claims both parts (2.4 m: lower than the naves, whose walls stay drawn).
func _sie_pl_y() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var ring := [Vector2(-327.1, 373.4), Vector2(-330.5, 384.9), Vector2(-312.8, 390.1), Vector2(-311.3, 384.9),
		Vector2(-307.4, 386.1), Vector2(-312.8, 404.2), Vector2(-281.5, 413.6), Vector2(-273.3, 389.5), Vector2(-289.3, 384.4)]
	for k in range(ring.size() - 1):
		var a := _local(ring[k])
		var b := _local(ring[k + 1])
		var holes: Array = []
		if k == 5:
			holes = [[12.0, 17.0, 0.0, 2.2]]               # (the gate on the field, its leaves drawn below)
		_tapia(a, b, 2.4, holes, rng, true, false, 0.22)
	var a5 := _local(ring[5])
	var d := (_local(ring[6]) - a5).normalized()
	_xf = Transform3D(Basis(Vector3(d.x, 0.0, d.y), Vector3.UP, Vector3(-d.y, 0.0, d.x)), Vector3(a5.x, 0.0, a5.y))
	for x in [12.05, 14.55]:
		var g: float = _ground(x + 1.2, 0.0, 0.0).y
		box(x, FOOT, -0.04, 2.4, g + 2.2 - FOOT, 0.08, "r%d" % 0x7c8286)
		for r in range(1, 6):
			box(x + 0.02, g + r * 0.37, 0.04, 2.36, 0.04, 0.02, "r%d" % 0x6a7074)
	_xf = Transform3D.IDENTITY

## One of the ochre terraced houses of 1999-2000 in the Calle de la Rosa de Santa María (Catastro's "CL ROSA"), after
## Catastro's parts, its photos and Street View 2024, built the way the Segadores ones are (_adosado). Its front, `length`
## wide, is the line of its yard's low wall at the pavement. Behind the yard, on one side (p[0]: "L" or "R" as you face
## it) a block of three floors stands forward, its face p[2] in from the wall; on the other side, from the split p[1]
## (from the left end), the house goes back to p[3]: a recess of darker render where a stair climbs to the door. p[4] is
## where the house ends behind. Over a garage half below the street, two floors of ochre with white blinds and white
## balustrades; deep eaves on wooden brackets; one roof with its ridge along the street. In the yard: a paved floor,
## its low terracotta wall with white railing gates, a little gabled roof of tiles over the gate to the stair (25 Dec 2026).
func _rosa(p: Array) -> void:
	var W: float = length
	var H: float = top
	var left: bool = String(p[0]) == "L"
	var xs: float = float(p[1])
	var Ff: float = float(p[2])
	var Fr: float = float(p[3])
	var back: float = float(p[4])
	var och := "r%d" % 0xdf9f48
	var ter := "r%d" % 0xc46a3c
	var foot := "r%d" % 0xb05a36
	var white := 0xf4f2ec
	var rail_c := 0xe8e4d8
	var fx0: float = 0.0 if left else xs              # the block that stands forward...
	var fx1: float = xs if left else W
	var rx0: float = xs if left else 0.0              # ...and the recess beside it
	var rx1: float = W if left else xs
	var fw: float = fx1 - fx0
	var rw: float = rx1 - rx0
	var f1 := 2.8
	var f2 := 5.6
	# --- the block that stands forward: the garage half below the street, two floors of windows ---
	var gw: float = clampf(fw - 1.0, 1.6, 2.4)
	var gx: float = fx0 + (fw - gw) / 2.0
	var wa: float = fx0 + fw * 0.27 - 0.5
	var wb: float = fx0 + fw * 0.73 - 0.5
	var holes := [Rect2(gx, 0.0, gw, 2.1), Rect2(wa, f1 + 0.9, 1.0, 1.2), Rect2(wb, f1 + 0.9, 1.0, 1.2), Rect2(wa, f2 + 0.5, 1.0, 1.4), Rect2(wb, f2 + 0.5, 1.0, 1.4)]
	wall(fx0, fx1, -1.4, 0.55, Ff, 0.25, holes, foot)
	wall(fx0, fx1, 0.55, H, Ff, 0.25, holes, och)
	sheet_door(gx, 0.0, gw, 2.1, Ff, 0x6a4a34, 0.3)
	for x in [wa, wb]:
		window(x, f1 + 0.9, 1.0, 1.2, Ff, 0.55, white, white)
		window(x, f2 + 0.5, 1.0, 1.4, Ff, 0.4, white, white)
		rail(x + 0.5, f2 + 0.5, 1.15, Ff, 0.85, true)
	box(fx0, f1 - 0.05, Ff, fw, 0.1, 0.06, foot)                                  # a band of the darker render between the floors
	# --- the recess: darker render, the door up a stair, a window over it, a balustraded one at the top ---
	var dx: float = rx0 + (rw - 0.95) / 2.0
	var mx: float = rx0 + (rw - 0.8) / 2.0
	var tx: float = rx0 + (rw - 1.0) / 2.0
	var holes2 := [Rect2(dx, 1.1, 0.95, 2.1), Rect2(mx, 4.1, 0.8, 1.0), Rect2(tx, f2 + 0.5, 1.0, 1.4)]
	wall(rx0, rx1, -1.4, H, Fr, 0.25, holes2, ter)
	panel_door(dx, 1.1, 0.95, 2.1, Fr, 0x6a4428)
	window(mx, 4.1, 0.8, 1.0, Fr, 0.5, white, white)
	window(tx, f2 + 0.5, 1.0, 1.4, Fr, 0.4, white, white)
	rail(tx + 0.5, f2 + 0.5, 1.15, Fr, 0.85, true)
	for k in range(5):                                                             # the stair up to the door
		box(dx - 0.15, -1.4, Fr, 1.25, 1.4 + 0.22 * (k + 1), 0.32 * (5 - k), 0xc9b4a0)
	for x in [dx - 0.27, dx + 1.1]:                                                # its two parapets, going down with it, with a white coping
		var y0 := 2.05
		var y1 := 1.12
		var z1: float = Fr + 1.72
		for q in [[x, -1.0], [x + 0.12, 1.0]]:
			quad(Vector3(q[0], -1.4, Fr), Vector3(q[0], -1.4, z1), Vector3(q[0], y1, z1), Vector3(q[0], y0, Fr), ter, Vector3(q[1], 0, 0))
		quad(Vector3(x, -1.4, z1), Vector3(x + 0.12, -1.4, z1), Vector3(x + 0.12, y1, z1), Vector3(x, y1, z1), ter, Vector3(0, 0, 1))
		_liston(Vector3(x + 0.06, y0 + 0.03, Fr), Vector3(x + 0.06, y1 + 0.03, z1 + 0.05), 0.2, 0.07, white)
	# the side of the forward block, over the recess
	var sn := Vector3(1.0 if left else -1.0, 0, 0)
	quad(Vector3(xs, -1.4, Fr), Vector3(xs, -1.4, Ff), Vector3(xs, H, Ff), Vector3(xs, H, Fr), och, sn)
	# --- its ends against the neighbours, its back, the gables; the roof ---
	var ridge_z: float = minf((Fr + back) / 2.0, Fr - 1.0)
	var ridge_y: float = H + 1.45
	for x in [0.0, W]:
		var n := Vector3(-1.0 if x == 0.0 else 1.0, 0, 0)
		var zf: float = Ff if ((x == 0.0) == left) else Fr
		quad(Vector3(x, -1.4, back), Vector3(x, -1.4, zf), Vector3(x, H, zf), Vector3(x, H, back), och, n)
		tri(Vector3(x, H, back), Vector3(x, H, zf), Vector3(x, ridge_y, ridge_z), och, n)
		box(x - 0.02, -1.4, zf, 0.04, H + 1.4, 0.02, 0x3a2a20)                    # where one house ends and the next begins
	quad(Vector3(0, -1.4, back), Vector3(W, -1.4, back), Vector3(W, H, back), Vector3(0, H, back), och, Vector3(0, 0, -1))
	tri(Vector3(xs, H, Ff), Vector3(xs, H, Fr), Vector3(xs, ridge_y, ridge_z), och, sn)     # (between the two front slopes)
	boxes += 4
	var eave := 0.45
	for part in [[fx0, fx1, Ff], [rx0, rx1, Fr]]:
		var a0: float = part[0]
		var a1: float = part[1]
		var zf: float = part[2]
		var run: float = (zf + eave - ridge_z) / 1.6
		quad(Vector3(a0, H - 0.08, zf + eave), Vector3(a1, H - 0.08, zf + eave), Vector3(a1, ridge_y, ridge_z), Vector3(a0, ridge_y, ridge_z), "tiles", Vector3(0, 1, 0.3),
			[Vector2(a0 / 1.6, run), Vector2(a1 / 1.6, run), Vector2(a1 / 1.6, 0), Vector2(a0 / 1.6, 0)])
		box(a0, H - 0.16, zf, a1 - a0, 0.1, eave, 0xc9a07a)
		var bx: float = a0 + 0.12
		while bx < a1 - 0.15:                                                      # the wooden brackets under the eaves
			box(bx, H - 0.42, zf, 0.09, 0.27, eave - 0.06, 0x6a3422)
			bx += 0.42
	var runb: float = (ridge_z - back + eave) / 1.6
	quad(Vector3(0, H - 0.08, back - eave), Vector3(W, H - 0.08, back - eave), Vector3(W, ridge_y, ridge_z), Vector3(0, ridge_y, ridge_z), "tiles", Vector3(0, 1, -0.3),
		[Vector2(0, runb), Vector2(W / 1.6, runb), Vector2(W / 1.6, 0), Vector2(0, 0)])
	var cx: float = (fx0 + fx1) / 2.0
	box(cx - 0.3, ridge_y - 0.6, ridge_z - 0.9, 0.6, 1.3, 0.6, ter)                  # the chimney and its cap
	box(cx - 0.36, ridge_y + 0.7, ridge_z - 0.96, 0.72, 0.08, 0.72, 0xb0603e)
	# --- the yard: paved, a low wall to each neighbour, its front wall at the pavement with two white gates ---
	box(fx0, -1.4, Ff, fw, 1.44, -Ff - 0.2, 0xc99270)
	box(rx0, -1.4, Fr, rw, 1.44, -Fr - 0.2, 0xc99270)
	box(0.0, -1.4, Ff if left else Fr, 0.12, 2.5, -(Ff if left else Fr) - 0.2, ter)
	box(W - 0.12, -1.4, Fr if left else Ff, 0.12, 2.5, -(Fr if left else Ff) - 0.2, ter)
	var cg0: float = gx - 0.15                                                     # the car's gate, before the garage...
	var cg1: float = gx + gw + 0.15
	var pg0: float = dx - 0.05                                                     # ...and the one to the stair
	var pg1: float = dx + 1.0
	var gates := [[cg0, cg1], [pg0, pg1]]
	gates.sort_custom(func(u, v): return u[0] < v[0])
	var at := 0.0
	for g in gates + [[W, W]]:
		if g[0] - at > 0.05:
			box(at, -1.4, -0.22, g[0] - at, 2.5, 0.2, ter)
			box(at, 1.1, -0.25, g[0] - at, 0.06, 0.26, 0xd9c8b0)                    # its coping
		at = maxf(at, g[1])
	for g in gates:
		for e in [g[0] - 0.3, g[1]]:                                                # the pillars either side
			box(e, -1.4, -0.26, 0.3, 2.85, 0.28, ter)
		var x: float = g[0] + 0.04
		while x < g[1] - 0.04:
			box(x, 0.02, -0.17, 0.035, 1.3, 0.035, rail_c)
			x += 0.12
		box(g[0], 0.05, -0.18, g[1] - g[0], 0.05, 0.05, rail_c)
		box(g[0], 1.28, -0.18, g[1] - g[0], 0.05, 0.05, rail_c)
	box(pg1 + 0.05, 0.35, -0.27, 0.5, 0.75, 0.12, white)                           # the meter box in the wall
	# --- the porch over the gate to the stair: a little roof of tiles in two slopes on white struts, up from its pillars ---
	var q0: float = pg0 - 0.62
	var q1: float = pg1 + 0.62
	var qz := -0.12                                                                # (its ridge, over the wall)
	var ey := 2.1
	var ry := 2.5
	for x in [pg0 - 0.15, pg1 + 0.15]:
		_liston(Vector3(x, 1.45, qz), Vector3(x, ry - 0.06, qz), 0.08, 0.08, white)
		_liston(Vector3(x, ey - 0.09, qz - 0.72), Vector3(x, ey - 0.09, qz + 0.72), 0.07, 0.08, white)
		for s in [-1.0, 1.0]:
			_liston(Vector3(x, ey - 0.09, qz + s * 0.72), Vector3(x, ry - 0.06, qz), 0.07, 0.08, white)
			_liston(Vector3(x, 1.47, qz), Vector3(x, ey - 0.09, qz + s * 0.45), 0.07, 0.07, white)
	for s in [-1.0, 1.0]:
		var o := Vector3(0, 0.055, 0)
		var e0 := Vector3(q0, ey - 0.05, qz + s * 0.82)
		var e1 := Vector3(q1, ey - 0.05, qz + s * 0.82)
		var t0 := Vector3(q0, ry, qz)
		var t1 := Vector3(q1, ry, qz)
		var u: float = (q1 - q0) / 1.6
		quad(e0 + o, e1 + o, t1 + o, t0 + o, "tiles", Vector3(0, 0.83, s * 0.56), [Vector2(0, 0.58), Vector2(u, 0.58), Vector2(u, 0), Vector2(0, 0)])
		quad(e0, e1, t1, t0, white, Vector3(0, -0.83, s * -0.56))                    # (its boards, seen from under it)
		quad(e0, e1, e1 + o, e0 + o, 0xb0603e, Vector3(0, 0, s))
	_liston(Vector3(q0, ry + 0.06, qz), Vector3(q1, ry + 0.06, qz), 0.17, 0.08, 0xb0603e)
	boxes += 2
	_acera(W)

## a straight batten from a to b, slanted or not, `w` wide across and `h` thick, in the house's own mesh
func _liston(a: Vector3, b: Vector3, w: float, h: float, key) -> void:
	var d := (b - a).normalized()
	var side := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.BACK).normalized()
	var up := side.cross(d).normalized()
	var s := side * w / 2.0
	var u := up * h / 2.0
	quad(a - s + u, a + s + u, b + s + u, b - s + u, key, up)
	quad(a - s - u, a + s - u, b + s - u, b - s - u, key, -up)
	quad(a + s - u, a + s + u, b + s + u, b + s - u, key, side)
	quad(a - s - u, a - s + u, b - s + u, b - s - u, key, -side)
	quad(a - s - u, a + s - u, a + s + u, a - s + u, key, -d)
	quad(b - s - u, b + s - u, b + s + u, b - s + u, key, d)

## a bar from one point to another (the lattice of a mast), as a node of its own
func _strut(a: Vector3, b: Vector3, thick: float, hex: int) -> void:
	var d := b - a
	if d.length() < 0.01:
		return
	var m := Parts.part("box", hex, (a + b) / 2.0, Vector3(thick, d.length(), thick))
	var up := d.normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD).normalized()
	m.basis = Basis(side, up, side.cross(up)) * Basis.from_scale(Vector3(thick, d.length(), thick))
	add_child(m)

## Calle del Descanso 9 (Street View, November 2024; the user, 22 November 2026: "Añade la bandera de españa ahí"): the
## house is its short description (casas_calles.gd); out of the left upper window hangs the flag of Spain, red, yellow,
## red, over the sill and down the wall, as in the photo.
func _des_9() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	var xc := 0.3 * length                       # (the window's middle: "win .3,.72 1.2 1.0 1.2" over a ground floor 3 m high)
	var sill := 3.0 + 1.0
	var w := 1.1
	var red := 0xc60b1e
	var yellow := 0xf1bf00
	box(xc - w / 2.0, sill, 0.0, w, 0.06, 0.1, red)                    # folded over the sill
	box(xc - w / 2.0, sill - 0.18, 0.07, w, 0.24, 0.02, red)           # ...and down the wall: the top red stripe,
	box(xc - w / 2.0, sill - 0.55, 0.07, w, 0.37, 0.02, yellow)        # the yellow twice as wide,
	box(xc - w / 2.0, sill - 0.73, 0.07, w, 0.18, 0.02, red)           # the bottom red

## Calle de los Remedios 36 (Street View, November 2024; the user, 25 Nov 2026: "Ponte con lo que falta frente a las
## fotos"): the house is its short description (casas_calles.gd); on the rail of its balcony a pole leans out with the
## flag of Spain hanging from it, red, yellow, red, as in the photo.
func _rem_36() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	var xc := 0.3 * length                       # (the balcony: "bal .3 2.4 2.2 bw=3.4" over a ground floor 3 m high)
	var rail := 3.0 + 0.95
	var z := 0.36                                # (the rail, at the balcony's edge)
	box(xc - 0.02, rail - 0.6, z, 0.04, 1.9, 0.04, 0xd8d8d4)           # the pole, tied to the rail
	var red := 0xc60b1e
	var yellow := 0xf1bf00
	var w := 0.95
	var fy := rail + 1.3                         # (the flag's top, at the pole's head)
	box(xc + 0.02, fy - 0.16, z, w, 0.16, 0.02, red)                   # the top red stripe,
	box(xc + 0.02, fy - 0.48, z, w, 0.32, 0.02, yellow)                # the yellow twice as wide,
	box(xc + 0.02, fy - 0.64, z, w, 0.16, 0.02, red)                   # the bottom red

## A brick shed at the east end of the yard walls of the Calle de los Remedios (Street View, November 2024; nothing in
## Catastro): its short description gives the front and the gate; over it the gable of brick to the street and a roof of
## tiles on its two slopes back to the end of the piece (the user, 25 Nov 2026: "Ponte con lo que falta frente a las fotos").
func _rem_t49b() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	var L := length
	var g := 1.4                                 # (how high the ridge stands over the walls)
	var dp := 4.0                                # (the piece's depth, calles.json "deep")
	var o := 0.25                                # (the eaves out over the front)
	var br = _mat("brick_orange")
	quad(Vector3(0, top, 0), Vector3(L, top, 0), Vector3(L / 2.0, top + g, 0), Vector3(L / 2.0, top + g, 0), br, Vector3(0, 0, 1))
	quad(Vector3(L, top, -dp), Vector3(0, top, -dp), Vector3(L / 2.0, top + g, -dp), Vector3(L / 2.0, top + g, -dp), br, Vector3(0, 0, -1))
	quad(Vector3(-0.1, top - 0.05, o), Vector3(L / 2.0, top + g + 0.05, o), Vector3(L / 2.0, top + g + 0.05, -dp - 0.1), Vector3(-0.1, top - 0.05, -dp - 0.1), "tiles", Vector3(-g, L / 2.0, 0))
	quad(Vector3(L + 0.1, top - 0.05, o), Vector3(L + 0.1, top - 0.05, -dp - 0.1), Vector3(L / 2.0, top + g + 0.05, -dp - 0.1), Vector3(L / 2.0, top + g + 0.05, o), "tiles", Vector3(g, L / 2.0, 0))

## Avenida de la Reina Sofía 10 (Street View, February 2020 and November 2024): the new building where Catastro's photo
## still has a brick social centre. The house is its short description (casas_calles.gd); its whole front is a screen of
## pale brick laid open, a checker of dark holes kept clear of the blue gate and the blue-framed windows, and just over
## the blue band some of the holes are filled with blue tiles, as in the photos.
func _rsof_10() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	var keep_clear: Array[Vector4] = [                  # (x from, x to, y from, y to): the gate, the window band, the upper window, the band
		Vector4(0.1 * length - 1.3, 0.1 * length + 1.3, 0.0, 2.8),
		Vector4(0.52 * length - 0.8, 0.94 * length + 0.8, 0.45, 1.85),
		Vector4(0.51 * length - 1.0, 0.51 * length + 1.0, 3.8, 5.45),
		Vector4(-1.0, length + 1.0, 2.9, 3.2)]
	var dark := 0x2e2a26
	var blue := 0x2a3a9a
	var c := 0.18                                       # (a cell of the checker: a hole, then a brick as wide, and so on)
	var s := 0.15                                       # (the hole itself, a little less than its cell)
	var n := Vector3(0, 0, 1)
	var row := 0
	var y := 0.45
	while y + s < top - 0.3:
		var x := 0.2 + (c if row % 2 == 1 else 0.0)
		var col := 0
		while x + s < length - 0.2:
			var ok := true
			for r in keep_clear:
				if x + s > r.x and x < r.y and y + s > r.z and y < r.w:
					ok = false
					break
			if ok:
				var key: int = blue if (y > 3.2 and y < 3.75 and col % 3 == row % 3) else dark
				quad(Vector3(x, y, 0.012), Vector3(x + s, y, 0.012), Vector3(x + s, y + s, 0.012), Vector3(x, y + s, 0.012), key, n)
			x += 2.0 * c
			col += 1
		y += c
		row += 1

## the openings of a house's front as its short description cuts them (Rect2s in the front's frame: x, y, w, h)
func _holes_of(spec: Dictionary) -> Array:
	var floors: Array = spec["floors"]
	var n := floors.size()
	var gh: float = top if n == 1 else float(floors[0].get("h", 3.0))
	var out: Array = []
	var y := 0.0
	for i in range(n):
		for op in (floors[i] as Dictionary).get("open", []):
			var w: float = op[2]
			var xc: float = float(op[1]) * length
			match String(op[0]):
				"win", "arc":
					out.append(Rect2(xc - w / 2.0, y + float(op[3]), w, float(op[4])))
				_:
					out.append(Rect2(xc - w / 2.0, y, w, float(op[3])))
		y += gh if i == 0 else (top - gh) / float(n - 1)
	return out

## a render scored in courses like dressed stone: pale joints a course `ch` high, the upright ones `cw` apart and
## staggered from course to course, from `y0` (over the foot) to under the eaves, kept off the openings and their frames
func _sillares(spec: Dictionary, y0: float, joint: int, ch := 0.45, cw := 0.9) -> void:
	var keep: Array = []
	for r in _holes_of(spec):
		keep.append((r as Rect2).grow(0.1))
	var n := Vector3(0, 0, 1)
	var t := 0.025
	var z := 0.012
	var row := 0
	var y := y0
	while y < top - 0.35:
		var x := 0.0
		while x < length - 0.01:                       # the course's bed joint, in short pieces round the openings
			var x1: float = minf(x + 0.3, length)
			if _sillar_clear(keep, x, x1, y, y + t):
				quad(Vector3(x, y, z), Vector3(x1, y, z), Vector3(x1, y + t, z), Vector3(x, y + t, z), joint, n)
			x = x1
		var yb: float = minf(y + ch, top - 0.35)
		var xv: float = cw * (0.5 if row % 2 == 1 else 1.0)
		while xv < length - 0.1:                       # ...and its upright joints
			if _sillar_clear(keep, xv, xv + t, y, yb):
				quad(Vector3(xv, y, z), Vector3(xv + t, y, z), Vector3(xv + t, yb, z), Vector3(xv, yb, z), joint, n)
			xv += cw
		y += ch
		row += 1
	boxes += 2

func _sillar_clear(keep: Array, x0: float, x1: float, y0: float, y1: float) -> bool:
	for r in keep:
		if x1 > r.position.x and x0 < r.end.x and y1 > r.position.y and y0 < r.end.y:
			return false
	return true

## Calle de las Delicias 28 and 30 (Street View, November 2024): their short descriptions (casas_calles.gd), and the tan
## render of both scored in courses like dressed stone, as in the photos
func _delicias_28() -> void:
	var spec := _unpack(Short.HOUSES[id])
	_from_spec(spec)
	_sillares(spec, 0.9, 0xf2e8d0)

func _delicias_30() -> void:
	var spec := _unpack(Short.HOUSES[id])
	_from_spec(spec)
	_sillares(spec, 0.8, 0xf2e8d0)

## Calle de las Delicias 64 (Street View, November 2024): the white house of 2006 with a wooden gallery the length of its
## floor above, on the ends of its beams, its iron rail and the posts that carry the deep wooden eaves over it; wooden
## lintels over the doors below.
func _delicias_64() -> void:
	var spec := _unpack(Short.HOUSES[id])
	_from_spec(spec)
	var W: float = length
	var gh := 3.2
	var wood := 0x5a3a24
	var dark := 0x3e2818
	box(0.25, gh, 0.0, W - 0.5, 0.14, 1.05, wood)              # its floor, out over the pavement
	for k in range(7):                                          # the beams' ends under it
		box(0.35 + (W - 0.84) * k / 6.0, gh - 0.3, 0.0, 0.14, 0.3, 1.0, dark)
	rail(W / 2.0, gh + 0.14, W - 0.6, 0.9, 1.0)                 # its rail
	for k in range(4):                                          # the posts up to the eaves
		box(0.3 + (W - 0.74) * k / 3.0, gh + 0.14, 0.86, 0.14, top - gh - 0.2, 0.14, wood)
	box(0.0, top - 0.06, 0.0, W, 0.16, 1.3, dark)               # the eaves' board over it all
	for o in [[0.3, 3.2, 3.0], [0.6, 1.3, 2.5], [0.86, 0.9, 2.3]]:     # the wooden lintels: [at, width, top]
		box(W * o[0] - o[1] / 2.0 - 0.15, o[2], 0.0, o[1] + 0.3, 0.18, 0.08, wood)

## Avenida de la Constitución 23: the other front of "df Mecánica" (garage.gd, the Calle del Palo), its shop of car
## parts in blue tiles. Over the shop window the same board with the tyre and the letters (assets/df_mecanica.png,
## tools/make_df.py) on its grey frame, and at the north end the blue sign hung out over the pavement, as at the garage.
func _constitucion_23() -> void:
	var spec := _unpack(Short.HOUSES[id])
	_from_spec(spec)
	var L: float = length
	var wide := 3.4
	var high := wide * 400.0 / 1024.0
	var cx := L * 0.42
	var cy := 2.42 + high / 2.0
	box(cx - wide / 2.0 - 0.05, cy - high / 2.0 - 0.05, 0.02, wide + 0.1, high + 0.1, 0.06, 0xc9ced4)
	var board := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(wide, high)
	board.mesh = quad
	var m := StandardMaterial3D.new()
	m.albedo_texture = Parts.texture("res://assets/df_mecanica.png")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = 1.0
	board.material_override = m
	board.transform = _xf * Transform3D(Basis.IDENTITY, Vector3(cx, cy, 0.09))
	add_child(board)
	box(L - 0.34, 3.0, 0.05, 0.08, 0.9, 1.0, 0x1f3fa8)          # the sign hung out, blue...
	box(L - 0.35, 3.24, 0.34, 0.1, 0.42, 0.42, 0xf4f1e8)        # ...with its white face

## Avenida de la Constitución 91: the brick wall of a lot, PROHIBIDO PEGAR CARTELES painted on it in black, by hand
func _constitucion_91() -> void:
	var spec := _unpack(Short.HOUSES[id])
	_from_spec(spec)
	var L: float = length
	box(-0.02, top - 0.08, 0.0, L + 0.04, 0.1, 0.62, 0x9a8a80)          # the coping, cement on the bricks
	for k in range(5):                                                  # the piers of the wall, a brick proud of it
		box(k * (L - 0.36) / 4.0, 0.0, 0.0, 0.36, top - 0.08, 0.04, "brick_dark")
		box(k * (L - 0.36) / 4.0 - 0.03, top + 0.02, -0.02, 0.42, 0.06, 0.66, 0x9a8a80)   # and a cement cap on each
	var text := "PROHIBIDO PEGAR CARTELES"
	var px := 64
	var wide: float = ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var word := Label3D.new()
	word.text = text
	word.font_size = px
	word.pixel_size = L * 0.9 / maxf(1.0, wide)
	word.modulate = Parts.col(0x1c1a18)
	word.outline_size = 0
	word.double_sided = false
	word.transform = _xf * Transform3D(Basis.IDENTITY, Vector3(L / 2.0, 1.75, 0.06))        # (in front of the piers, or they would eat letters)
	add_child(word)

## One of the five ochre terraced houses of 2008 at the east end of the Calle de las Delicias (Catastro's "21(1)" to
## "21(5)"), after Catastro's parts, its photos and Street View (November 2024), built the way the Rosa ones are (_rosa).
## Its front, `length` wide, is the line of its yard's wall at the pavement; the house stands 3.2 m behind it. On one
## side (`side`: "L" or "R" as you face it) its porch, a recess 1.4 m wide and 2.7 deep up to a dark wooden lintel on
## corbels, with a stair of red tiles climbing in it from the yard to the door; beside it, over the garage at the street's
## level, the main floor with one broad window under a wooden lintel, its brown roller blind down. Ochre render; deep
## eaves on little dark brackets; one roof with its ridge along the street, two gabled dormers on it. The yard: its wall
## of rubble stone under a terracotta coping, an iron railing with a screen of brown reed, stone pillars, a brown sliding
## gate before the garage and a little one before the stair, the meter box in a pillar.
func _hilera21(side: String) -> void:
	var W: float = length
	var H: float = top                                  # (the eaves)
	var left: bool = side == "L"
	var F := -3.2                                       # the house's face
	var back := F - 14.6
	var och_c := 0xdcb46c                               # (a pale warm ochre in the photo of 2024)
	var och := "r%d" % och_c
	var shade := "r%d" % _dark(och_c, 0.3)              # the porch's walls, out of the sun
	var wood := 0x4a3020
	var brown := 0x5e3c28
	var iron := 0x2a2420
	var pw := 1.4                                       # the porch...
	var px0: float = 0.0 if left else W - pw
	var px1: float = px0 + pw
	var pd := 2.7
	var pb: float = F - pd                              # (its back, with the door)
	var py := 4.5                                       # (its lintel)
	var fl := 2.6                                       # the main floor, over the garage
	var hx0: float = px1 if left else 0.0               # ...and the rest of the front beside it
	var hx1: float = W if left else px0
	var hc: float = (hx0 + hx1) / 2.0
	# --- the front: the garage at the street's level, the main floor's window, the wall up to the eaves ---
	var gw := 2.6
	var gx: float = hc - gw / 2.0
	var ww := 2.0
	var wx: float = hc - ww / 2.0
	wall(hx0, hx1, -1.4, H, F, 0.25, [Rect2(gx, 0.0, gw, 2.15), Rect2(wx, 3.35, ww, 1.2)], och)
	sect_door(gx, 0.0, gw, 2.15, F, brown)
	window(wx, 3.35, ww, 1.2, F, 0.9, 0x5a3a26, 0x6a4a34)
	box(wx - 0.2, 4.55, F, ww + 0.4, 0.16, 0.12, wood)                                   # its wooden lintel, on two corbels
	for x in [wx - 0.2, wx + ww + 0.05]:
		box(x, 4.43, F, 0.15, 0.12, 0.1, wood)
	box(hx0, fl - 0.06, F, hx1 - hx0, 0.06, 0.04, _dark(och_c, 0.12))                    # (where the main floor begins)
	# --- the porch: open to its lintel, the wall over it; its back with the door, its sides, its ceiling ---
	wall(px0, px1, py, H, F, 0.25, [], och)
	box(px0 - 0.05, py - 0.18, F, pw + 0.1, 0.2, 0.14, wood)
	for x in [px0, px1 - 0.16]:
		box(x, py - 0.32, F, 0.16, 0.14, 0.12, wood)
	var dx: float = px0 + (pw - 0.96) / 2.0
	wall(px0, px1, -1.4, py, pb, 0.2, [Rect2(dx, fl, 0.96, 2.1)], shade)
	panel_door(dx, fl, 0.96, 2.1, pb, wood)
	quad(Vector3(px0, -1.4, pb), Vector3(px0, -1.4, F), Vector3(px0, py, F), Vector3(px0, py, pb), shade, Vector3(1, 0, 0))
	quad(Vector3(px1, -1.4, pb), Vector3(px1, -1.4, F), Vector3(px1, py, F), Vector3(px1, py, pb), shade, Vector3(-1, 0, 0))
	quad(Vector3(px0, py, pb), Vector3(px1, py, pb), Vector3(px1, py, F), Vector3(px0, py, F), shade, Vector3(0, -1, 0))
	boxes += 3
	# the stair, from the yard up to a landing before the door: red tiles, a white riser to each step; its iron rail
	var steps := 10
	var rise: float = fl / steps
	var z0: float = F + 0.6
	var tread: float = (z0 - (pb + 0.9)) / steps
	var sx0: float = px0 + 0.06
	var sw: float = pw - 0.12
	for k in range(steps):
		var zk: float = z0 - (k + 1) * tread
		box(sx0, -1.4, zk, sw, 1.4 + (k + 1) * rise, tread, 0xa84a32)
		box(sx0, k * rise, zk + tread, sw, rise, 0.012, 0xece6da)
	box(sx0, -1.4, pb, sw, 1.4 + fl, 0.9, 0xa84a32)
	var rx: float = (px1 - 0.1) if left else (px0 + 0.06)
	_strut(Vector3(rx + 0.02, 0.95, z0), Vector3(rx + 0.02, fl + 0.95, pb + 0.9), 0.04, iron)
	for k in [0, 4, 9]:
		var zk: float = z0 - (k + 0.5) * tread
		box(rx, (k + 1) * rise, zk, 0.04, 0.95, 0.04, iron)
	# --- its ends against the neighbours, its back, the gables; the roof; the eaves on their brackets ---
	var eave := 0.5
	var ridge_z: float = (F + back) / 2.0
	var ridge_y: float = H + 2.5
	var kz: float = (ridge_y - (H - 0.08)) / (F + eave - ridge_z)             # (how the roof climbs, a metre back)
	for x in [0.0, W]:
		var nx := Vector3(-1.0 if x == 0.0 else 1.0, 0, 0)
		quad(Vector3(x, -1.4, back), Vector3(x, -1.4, F), Vector3(x, H, F), Vector3(x, H, back), och, nx)
		tri(Vector3(x, H, back), Vector3(x, H, F), Vector3(x, ridge_y, ridge_z), och, nx)
		box(x - 0.02, -1.4, F, 0.04, H + 1.4, 0.02, 0x3a2a20)                  # where one house ends and the next begins
	quad(Vector3(0, -1.4, back), Vector3(W, -1.4, back), Vector3(W, H, back), Vector3(0, H, back), och, Vector3(0, 0, -1))
	boxes += 3
	var run: float = (F + eave - ridge_z) / 1.6
	quad(Vector3(0, H - 0.08, F + eave), Vector3(W, H - 0.08, F + eave), Vector3(W, ridge_y, ridge_z), Vector3(0, ridge_y, ridge_z), "tiles", Vector3(0, 1, 0.3),
		[Vector2(0, run), Vector2(W / 1.6, run), Vector2(W / 1.6, 0), Vector2(0, 0)])
	quad(Vector3(0, H - 0.08, back - eave), Vector3(W, H - 0.08, back - eave), Vector3(W, ridge_y, ridge_z), Vector3(0, ridge_y, ridge_z), "tiles", Vector3(0, 1, -0.3),
		[Vector2(0, run), Vector2(W / 1.6, run), Vector2(W / 1.6, 0), Vector2(0, 0)])
	box(0.0, H - 0.14, F, W, 0.08, eave, 0x5a3a26)
	var bx := 0.1
	while bx < W - 0.1:
		box(bx, H - 0.34, F, 0.07, 0.2, eave - 0.06, wood)
		bx += 0.34
	# --- the two dormers on the front slope: a gabled front of ochre with a shuttered window, tiles over it ---
	var dy0: float = H - 0.1
	var dy1: float = H + 1.5
	var dz1: float = F + eave - (dy1 - (H - 0.08)) / kz - 0.2               # (where its top meets the roof)
	for f in ([0.3, 0.78] if left else [0.22, 0.7]):
		var c: float = f * W
		var dw := 1.25
		var d0: float = c - dw / 2.0
		var d1: float = c + dw / 2.0
		wall(d0, d1, dy0, dy1, F, 0.2, [Rect2(c - 0.38, H + 0.3, 0.76, 0.85)], och)
		window(c - 0.38, H + 0.3, 0.76, 0.85, F, 1.0, 0x5a3a26, 0x6a4a34)
		tri(Vector3(d0, dy1, F), Vector3(d1, dy1, F), Vector3(c, dy1 + 0.55, F), och, Vector3(0, 0, 1))
		quad(Vector3(d0, dy0, dz1), Vector3(d0, dy0, F), Vector3(d0, dy1, F), Vector3(d0, dy1, dz1), och, Vector3(-1, 0, 0))
		quad(Vector3(d1, dy0, dz1), Vector3(d1, dy0, F), Vector3(d1, dy1, F), Vector3(d1, dy1, dz1), och, Vector3(1, 0, 0))
		var rl: float = (F + 0.25 - dz1) / 1.6
		quad(Vector3(d0 - 0.12, dy1 - 0.04, F + 0.25), Vector3(c, dy1 + 0.6, F + 0.25), Vector3(c, dy1 + 0.6, dz1), Vector3(d0 - 0.12, dy1 - 0.04, dz1), "tiles", Vector3(-0.6, 1, 0),
			[Vector2(0, 0), Vector2(0, 0.5), Vector2(rl, 0.5), Vector2(rl, 0)])
		quad(Vector3(c, dy1 + 0.6, F + 0.25), Vector3(d1 + 0.12, dy1 - 0.04, F + 0.25), Vector3(d1 + 0.12, dy1 - 0.04, dz1), Vector3(c, dy1 + 0.6, dz1), "tiles", Vector3(0.6, 1, 0),
			[Vector2(0, 0.5), Vector2(0, 0), Vector2(rl, 0), Vector2(rl, 0.5)])
		box(d0 - 0.1, dy1 - 0.02, F + 0.18, dw + 0.2, 0.06, 0.06, 0xe8dcc0)          # (its pale board under the gable)
		boxes += 4
	# --- the yard: its floor, low walls to the neighbours, its wall at the pavement with its pillars and gates ---
	box(0.0, -1.4, F, W, 1.44, -F - 0.4, 0xb8ac98)
	for x in [0.0, W - 0.12]:
		box(x, -1.4, F, 0.12, 2.45, -F - 0.4, "stone")
	var cg0: float = gx - 0.25                                                   # the car's gate, before the garage...
	var cg1: float = gx + gw + 0.25
	var pg0: float = 0.2 if left else W - 1.25                                   # ...and the little one, before the stair
	var pg1: float = pg0 + 1.05
	var piers: Array = [[0.0, 0.2], [W - 0.2, W], [cg0 - 0.4, cg0], [cg1, cg1 + 0.4], [pg1, pg1 + 0.4] if left else [pg0 - 0.4, pg0]]
	for pr in piers:
		var a: float = clampf(pr[0], 0.0, W)
		var b: float = clampf(pr[1], 0.0, W)
		if b - a < 0.05:
			continue
		box(a, -1.4, -0.42, b - a, 3.45, 0.42, "stone")
		box(a - 0.02, 2.05, -0.44, b - a + 0.04, 0.07, 0.46, 0xb05a3a)
	var gates: Array = [[cg0, cg1], [pg0, pg1]]
	gates.sort_custom(func(p, q): return p[0] < q[0])
	var at := 0.0
	for g in gates + [[W, W]]:
		if g[0] - at > 0.05:                                                     # the wall between: stone, coping, railing, reed
			box(at, -1.4, -0.37, g[0] - at, 2.4, 0.35, "stone")
			box(at, 1.0, -0.39, g[0] - at, 0.06, 0.41, 0xb05a3a)
			box(at, 1.06, -0.24, g[0] - at, 0.78, 0.02, 0x8a6a40)
			var x: float = at + 0.06
			while x < g[0] - 0.04:
				box(x, 1.06, -0.18, 0.025, 0.82, 0.025, iron)
				x += 0.12
			box(at, 1.86, -0.19, g[0] - at, 0.04, 0.04, iron)
		at = maxf(at, g[1])
	for g in gates:                                                              # the gates: brown iron, a panel below, bars over reed
		var gl: float = g[1] - g[0]
		box(g[0], 0.03, -0.2, gl, 0.9, 0.04, brown)
		for k in range(int(gl / 1.4) + 1):
			box(g[0] + gl * (k + 0.5) / (int(gl / 1.4) + 1) - 0.12, 0.36, -0.165, 0.24, 0.24, 0.02, 0x8a6040)
		box(g[0], 0.93, -0.26, gl, 0.92, 0.02, 0x8a6a40)
		var x: float = g[0] + 0.05
		while x < g[1] - 0.03:
			box(x, 0.93, -0.2, 0.025, 0.95, 0.025, brown)
			x += 0.11
		box(g[0], 1.86, -0.21, gl, 0.05, 0.05, brown)
	var mx: float = (pg1 + 0.02) if left else (pg0 - 0.38)
	box(mx, 0.35, -0.47, 0.36, 0.55, 0.06, 0xf2f0ea)                             # the meter box in its pillar
	box(mx + 0.04, 0.4, -0.48, 0.28, 0.45, 0.012, 0xdad6cc)
	_acera(W)

## The twenty houses of one kind in the little estate at the north end of the Avenida de la Constitución, 2018-2020
## (casas_calles.gd, PORCHES; Catastro's parts and Street View, November 2024). As you face one with its garage at the
## right (`side` "R"; "L" the other way round): two floors of tan brick on a foot of grey stone; at the garage's end the
## ground floor is let in 1.7 m, an open porch with two steps and a floor of red clay, a round white pillar on a white
## block at its corner and a low brick wall to the garage's way in; the white door and a little barred window at its
## back, a balcony over it; beside it a barred window under another; then the garage, a storey high, 1.7 m back, tiled.
## `p`: side, how wide the two floors are, how wide the porch, how deep the house, 1 if another stands against its other
## end (their roofs are one), that end's wall in the plan ([] a straight one) and the windows in it [from the front, wide,
## sill, high, 1 with bars].
func _porche(p: Array) -> void:
	var L: float = length
	var H: float = top
	var m: bool = String(p[0]) == "L"
	var b: float = p[1]
	var p0: float = b - float(p[2])
	var D: float = p[3]
	var joint: bool = int(p[4]) == 1
	var left: Array = p[5] if not (p[5] as Array).is_empty() else [[0.0, 0.0], [0.0, -D]]
	var brick := "brick_pardo"
	var stone := "stone"
	var white := 0xf0eee8
	var pipe := 0x4a3226
	var clay := 0x9a5a44
	var dp := 1.7                                        # the porch's depth
	var fy := 0.36                                       # its floor
	var cy := 2.62                                       # its ceiling
	var X := func(x: float, w := 0.0) -> float: return L - x - w if m else x
	var V := func(x: float, y: float, z: float) -> Vector3: return Vector3(L - x if m else x, y, z)
	var B := func(x: float, y: float, z: float, w: float, h: float, d: float, key) -> void: box(L - x - w if m else x, y, z, w, h, d, key)
	var R := func(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(L - x - w if m else x, y, w, h)
	var A := func(x0: float, x1: float, y0: float, y1: float, z: float, holes: Array, key) -> void:
		wall(L - x1 if m else x0, L - x0 if m else x1, y0, y1, z, 0.25, holes, key)
	var nx: float = -1.0 if m else 1.0
	var r := RandomNumberGenerator.new()
	r.seed = hash(id)
	# --- the front beside the porch: a barred window under another ---
	var narrow: bool = p0 < 1.9
	var ww: float = minf(1.25, p0 - 0.8)
	var wx: float = (p0 - ww) / 2.0
	var bx: float = p0 + (b - p0) / 2.0
	A.call(0.0, p0, FOOT, H, 0.0, [] if narrow else [R.call(wx, 1.0, ww, 1.35), R.call(wx, 3.8, ww, 1.25)], brick)
	A.call(p0, b, cy, H, 0.0, [R.call(bx - 0.6, 3.02, 1.2, 2.05)], brick)
	if not narrow:
		window(X.call(wx, ww), 1.0, ww, 1.35, 0.0, r.randf_range(0.35, 1.0))
		grille(X.call(wx, ww), 1.0, ww, 1.35, 0.0)
		window(X.call(wx, ww), 3.8, ww, 1.25, 0.0, r.randf_range(0.5, 1.0))
	window(X.call(bx - 0.6, 1.2), 3.02, 1.2, 2.05, 0.0, r.randf_range(0.5, 1.0))
	balcony(X.call(bx), 3.0, 1.75, 0.0, 0.42)
	B.call(0.0, FOOT, 0.0, p0, 0.45 - FOOT, 0.03, stone)
	B.call(0.05, 0.45, 0.0, 0.09, H - 0.45, 0.08, pipe)
	# --- the porch ---
	A.call(p0, b, FOOT, cy, -dp, [R.call(p0 + 0.15, fy, 0.95, 2.05), R.call(b - 1.45, fy + 0.85, 1.0, 1.1)], brick)
	panel_door(X.call(p0 + 0.15, 0.95), fy, 0.95, 2.05, -dp, white)
	window(X.call(b - 1.45, 1.0), fy + 0.85, 1.0, 1.1, -dp, r.randf_range(0.3, 1.0))
	grille(X.call(b - 1.45, 1.0), fy + 0.85, 1.0, 1.1, -dp)
	quad(V.call(p0, FOOT, -dp), V.call(p0, FOOT, 0.0), V.call(p0, cy, 0.0), V.call(p0, cy, -dp), brick, Vector3(nx, 0, 0))
	quad(V.call(p0, cy, -dp), V.call(b, cy, -dp), V.call(b, cy, 0.0), V.call(p0, cy, 0.0), 0xe9e6dd, Vector3(0, -1, 0))
	B.call(p0, cy - 0.05, 0.0, b - p0 + 0.03, 0.18, 0.03, 0xe2ddd0)                       # the pale edge of the floor above
	B.call(b, cy - 0.05, -dp, 0.03, 0.18, dp, 0xe2ddd0)
	B.call(p0, FOOT, -dp, b - p0, fy - FOOT, dp, clay)                                    # its floor and its step
	B.call(p0, FOOT, 0.0, b - p0 - 0.45, fy / 2.0 - FOOT, 0.32, clay)
	B.call(b - 0.42, FOOT, -0.4, 0.42, 1.12 - FOOT, 0.42, white)                          # the pillar on its block
	B.call(b - 0.45, 1.12, -0.43, 0.48, 0.06, 0.48, 0xe2ddd0)
	for k in 4:
		_round(X.call(b - 0.21), -0.19, 0.15, 90.0 * k, 90.0 * (k + 1), 1.18, cy - 0.06, white)
	B.call(b - 0.38, cy - 0.12, -0.36, 0.34, 0.1, 0.34, white)
	B.call(b - 0.2, FOOT, -dp, 0.2, 0.9 - FOOT, dp - 0.4, brick)                          # the low wall to the garage's way in
	B.call(b - 0.23, 0.9, -dp, 0.26, 0.05, dp - 0.4, 0xe2ddd0)
	# --- the two floors' other walls ---
	quad(V.call(b, cy, -dp), V.call(b, cy, 0.0), V.call(b, H, 0.0), V.call(b, H, -dp), brick, Vector3(nx, 0, 0))
	quad(V.call(b, FOOT, -D), V.call(b, FOOT, -dp), V.call(b, H, -dp), V.call(b, H, -D), brick, Vector3(nx, 0, 0))
	var end: Array = left[-1]
	quad(V.call(end[0], FOOT, -D), V.call(b, FOOT, -D), V.call(b, H, -D), V.call(end[0], H, -D), brick, Vector3(0, 0, -1))
	boxes += 5
	for i in left.size() - 1:
		var f: Vector3 = V.call(left[i][0], 0.0, left[i][1])
		var g: Vector3 = V.call(left[i + 1][0], 0.0, left[i + 1][1])
		var q0: Vector3 = f if m else g                   # (its left end as you face it)
		var q1: Vector3 = g if m else f
		var d := (q1 - q0).normalized()
		var long := q0.distance_to(q1)
		var holes: Array = []
		var mine: Array = []
		for o_: Array in p[6]:
			if int(o_[5]) == i:
				var hx: float = float(o_[0]) if m else long - float(o_[0]) - float(o_[1])
				holes.append(Rect2(hx, o_[2], o_[1], o_[3]))
				mine.append([hx, o_])
		_xf = Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), q0)
		wall(0.0, long, FOOT, H, 0.0, 0.25, holes, brick)
		if not joint:
			box(0.0, FOOT, 0.0, long, 0.45 - FOOT, 0.03, stone)
		for e: Array in mine:
			window(e[0], e[1][2], e[1][1], e[1][3], 0.0, r.randf_range(0.4, 1.0))
			if int(e[1][4]) == 1:
				grille(e[0], e[1][2], e[1][1], e[1][3], 0.0)
		_xf = Transform3D.IDENTITY
	# --- their roof: a ridge along the street up to the house it stands against, or down the middle of one that stands alone ---
	var plan := PackedVector2Array()
	for q: Array in left:
		plan.append(Vector2(q[0], q[1]))
	plan.append(Vector2(b, -D))
	plan.append(Vector2(b, 0.0))
	var over: Array = Geometry2D.offset_polygon(Geometry2D.convex_hull(plan), 0.4, Geometry2D.JOIN_MITER)
	var rim: PackedVector2Array = over[0]
	var cx: float = (left[0][0] + float(end[0]) + 2.0 * b) / 4.0
	var r0 := Vector2(cx, -b / 2.0)
	var r1 := Vector2(cx, -D + b / 2.0)
	var ry: float = H + (b / 2.0 + 0.4) * SLOPE
	if joint:
		r0 = Vector2(0.0, -D / 2.0)
		r1 = Vector2(b - 4.0, -D / 2.0)
		ry = H + (D / 2.0 + 0.4) * SLOPE
		for i in rim.size():
			rim[i].x = maxf(rim[i].x, 0.0)
	var under: Array = []
	for i in rim.size():
		var a: Vector2 = rim[i]
		var c: Vector2 = rim[(i + 1) % rim.size()]
		if a.distance_to(c) < 0.02:
			continue
		var n2 := (c - a).normalized().orthogonal()
		if n2.dot((a + c) / 2.0 - (r0 + r1) / 2.0) < 0.0:
			n2 = -n2
		var n3 := Vector3(n2.x * nx, 0.0, n2.y)
		var ra := Geometry2D.get_closest_point_to_segment(a, r0, r1)
		var rc := Geometry2D.get_closest_point_to_segment(c, r0, r1)
		if joint and a.x < 0.01 and c.x < 0.01:
			continue
		var e := (c - a).normalized()
		var uv := func(q: Vector2) -> Vector2: return Vector2((q - a).dot(e), -absf((q - a).dot(n2))) / 1.6
		var up := (n3 * 0.27 + Vector3.UP).normalized()
		if ra.distance_to(rc) < 0.05:
			tri(V.call(a.x, H, a.y), V.call(c.x, H, c.y), V.call(ra.x, ry, ra.y), "tiles", up, [uv.call(a), uv.call(c), uv.call(ra)])
		else:
			quad(V.call(a.x, H, a.y), V.call(c.x, H, c.y), V.call(rc.x, ry, rc.y), V.call(ra.x, ry, ra.y), "tiles", up, [uv.call(a), uv.call(c), uv.call(rc), uv.call(ra)])
		quad(V.call(a.x, H - 0.1, a.y), V.call(c.x, H - 0.1, c.y), V.call(c.x, H, c.y), V.call(a.x, H, a.y), 0x7a4a34, n3)
		boxes += 2
	if joint:                                             # (its gable against the other, whose floor may stand a hand lower)
		tri(V.call(0.0, H, -D), V.call(0.0, H, 0.0), V.call(0.0, ry, -D / 2.0), brick, Vector3(-nx, 0, 0))
		boxes += 1
	for i in range(1, rim.size() - 1):
		tri(V.call(rim[0].x, H - 0.1, rim[0].y), V.call(rim[i].x, H - 0.1, rim[i].y), V.call(rim[i + 1].x, H - 0.1, rim[i + 1].y), 0x8a6a52, Vector3(0, -1, 0))
	if not joint:                                         # a chimney of the same brick
		B.call(cx - 0.3, H + 0.2, -D * 0.62, 0.6, ry - H + 0.75, 0.6, brick)
		B.call(cx - 0.38, ry + 0.95, -D * 0.62 - 0.08, 0.76, 0.08, 0.76, 0x5a4a40)
	# --- the garage ---
	var gh := 2.62
	var gm := -(dp + D) / 2.0
	var gy: float = gh + (D - dp) / 2.0 * SLOPE
	var gw: float = minf(2.45, L - b - 0.35)
	var gx: float = b + (L - b - gw) / 2.0
	A.call(b, L, FOOT, gh, -dp, [R.call(gx, 0.0, gw, 2.15)], brick)
	sect_door(X.call(gx, gw), 0.0, gw, 2.15, -dp, white)
	quad(V.call(L, FOOT, -D), V.call(L, FOOT, -dp), V.call(L, gh, -dp), V.call(L, gh, -D), brick, Vector3(nx, 0, 0))
	tri(V.call(L, gh, -D), V.call(L, gh, -dp), V.call(L, gy, gm), brick, Vector3(nx, 0, 0))
	quad(V.call(b, FOOT, -D), V.call(L, FOOT, -D), V.call(L, gh, -D), V.call(b, gh, -D), brick, Vector3(0, 0, -1))
	var gr: float = (dp + gm - 0.4) / -1.6
	var gu: float = (L - b) / 1.6
	quad(V.call(b, gh - 0.02, -dp + 0.4), V.call(L, gh - 0.02, -dp + 0.4), V.call(L, gy, gm), V.call(b, gy, gm), "tiles", Vector3(0, 1, 0.27).normalized(), [Vector2(0, gr), Vector2(gu, gr), Vector2(gu, 0), Vector2(0, 0)])
	quad(V.call(b, gh - 0.02, -D - 0.3), V.call(L, gh - 0.02, -D - 0.3), V.call(L, gy, gm), V.call(b, gy, gm), "tiles", Vector3(0, 1, -0.27).normalized(), [Vector2(0, gr), Vector2(gu, gr), Vector2(gu, 0), Vector2(0, 0)])
	B.call(b + 0.004, gh - 0.13, -dp, L - b - 0.004, 0.11, 0.4, 0x7a4a34)
	boxes += 6
	_acera(L)
	_acera_tool()                                         # ...and the pavement goes on in, up to its gate
	quad(_ground(X.call(b), -dp, 0.034), _ground(X.call(L), -dp, 0.034), _ground(X.call(L), 0.0, 0.034), _ground(X.call(b), 0.0, 0.034), "acera", Vector3.UP)

## Calle de las Monjas 10, and beside it the brick arch of the yard between it and the block of the 2 (Street View,
## November 2024; the user, 21 November 2026: "Falta el arco de ladrillo con patio interior. Tendrá la portada abierta y
## habrá un azafrán escondido ahí"). The house is its short description (casas_calles.gd). The arch stands across the
## gap the map leaves between the two, where Catastro has no building: a wall of brick with a round arch, a coping of
## tiles that follows the arch, a strip of white render against the 2, the iron gate swung open into the yard, the yard
## paved in red, and at the back of it, behind a pallet of old bricks, a saffron flower in a pot (hidden: Sistemas keeps
## count of these). The arch has a frame of its own: x along the gap from the corner of the 10, z out into the street.
const ARCO_A := Vector2(-505.93, -0.21)          # the arch's left end as you face it: the corner of the 10
const ARCO_B := Vector2(-508.21, 4.15)           # ...and its right end: the corner of the block of the 2
const ARCO_PATIO := [Vector2(-505.93, -0.21), Vector2(-500.05, 0.83), Vector2(-495.5, 1.6), Vector2(-497.6, 7.9), Vector2(-498.6, 7.9),
	Vector2(-500.0, 6.9), Vector2(-503.6, 5.2), Vector2(-507.1, 3.6), Vector2(-508.21, 4.15)]      # the yard, between the walls round it (on the map)
var arco_saffron := Vector2.ZERO                 # where its flower is (on the map), for the self-test

func _mon_10() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	var a := _local(ARCO_A)
	var b := _local(ARCO_B)
	var la := a.distance_to(b)
	var d := (b - a) / la
	_xf = Transform3D(Basis(Vector3(d.x, 0.0, d.y), Vector3.UP, Vector3(-d.y, 0.0, d.x)), Vector3(a.x, 0.0, a.y))
	var brick = _mat("brick_tostado")
	var ring = _mat("brick_red")
	var T := 0.35                                # how thick the wall is
	var S := 2.2                                 # how high the arch springs
	var R := 1.45                                # its radius: an opening 2.9 m wide, from x 0.45 to 3.35
	var RO := 1.75                               # the outside of its ring of bricks
	var cx := 1.9                                # its middle
	var gm: float = _ground(cx, -T / 2.0, 0.0).y                  # (the arch is level: its heights from the ground at its middle)
	var foot: float = minf(_ground(0.2, -T / 2.0, 0.0).y, _ground(la - 0.2, -T / 2.0, 0.0).y) - 0.4
	# --- the piers and the ring of the arch, in strips 10 cm wide; the coping of tiles along their tops ---
	var x := 0.0
	while x < 4.0 - 0.001:
		var w := minf(0.1, 4.0 - x)
		var dx := x + w / 2.0 - cx
		var hi: float = gm + (S + sqrt(RO * RO - dx * dx) if absf(dx) < RO else S + 0.3)
		if absf(dx) < R:                         # over the opening: the ring alone
			var lo: float = gm + S + sqrt(R * R - dx * dx)
			box(x, lo, -T, w, hi - lo, T, ring)
		elif absf(dx) < RO:                      # the foot of the ring, on the pier
			box(x, foot, -T, w, gm + S - foot, T, brick)
			box(x, gm + S, -T, w, hi - gm - S, T, ring)
		else:
			box(x, foot, -T, w, hi - foot, T, brick)
		box(x - 0.005, hi, -T - 0.06, w + 0.01, 0.08, T + 0.12, 0xb5653d)
		x += w
	box(-0.01, foot, -T - 0.02, 0.46, gm + 0.4 - foot, T + 0.04, 0x9a9a98)        # the granite at the foot of the piers
	box(3.35, foot, -T - 0.02, 0.66, gm + 0.4 - foot, T + 0.04, 0x9a9a98)
	box(4.0, foot, -T, la - 4.0, gm + 3.2 - foot, T, 0xf0eee8)                      # the white render against the 2
	box(4.0, gm + 3.2, -T - 0.04, la - 4.0, 0.06, T + 0.08, 0xb8b4ac)
	# --- the gate, its two leaves swung right back into the yard ---
	_arco_leaf(0.47, gm)
	_arco_leaf(3.29, gm)
	# --- the yard, paved in red, under the arch as well ---
	var inv := _xf.affine_inverse()
	var yard := PackedVector2Array()
	for p: Vector2 in ARCO_PATIO:
		var q := _local(p)
		var r: Vector3 = inv * Vector3(q.x, 0.0, q.y)
		yard.append(Vector2(r.x, r.z))
	var cell := 0.7
	for i in range(-7, 9):
		for j in range(-18, 1):
			var c := Vector2((i + 0.5) * cell, (j + 0.5) * cell)
			var inside := true
			for o2: Vector2 in [Vector2(0.3, 0.3), Vector2(-0.3, 0.3), Vector2(0.3, -0.3), Vector2(-0.3, -0.3)]:
				if not Geometry2D.is_point_in_polygon(c + o2, yard):
					inside = false
			if inside:                           # (on the highest of its corners, and deep: the ground's own triangles must not show through it)
				var gt := -1e9
				var gb := 1e9
				for o3: Vector2 in [Vector2(0.35, 0.35), Vector2(-0.35, 0.35), Vector2(0.35, -0.35), Vector2(-0.35, -0.35)]:
					var gy: float = _ground(c.x + o3.x, c.y + o3.y, 0.0).y
					gt = maxf(gt, gy)
					gb = minf(gb, gy)
				box(c.x - cell / 2.0, gb - 0.25, c.y - cell / 2.0, cell, gt + 0.08 - gb + 0.25, cell, 0x9a5642 if (i + j) % 2 == 0 else 0x8e4e3c)
	# --- at the back, on the left, a pallet of old bricks, and behind it the flower in its pot ---
	var gp: float = _ground(-2.12, -8.55, 0.0).y + 0.08
	box(-2.65, gp, -9.0, 1.05, 0.22, 0.9, 0x8a6a40)
	box(-2.6, gp + 0.22, -8.95, 0.95, 0.95, 0.8, ring)          # (as high as a man's chest: from the arch it hides the flower)
	box(-2.5, gp + 1.17, -8.9, 0.7, 0.2, 0.6, ring)
	var sp := Vector2(-2.55, -9.6)
	var gs: float = _ground(sp.x, sp.y, 0.0).y + 0.1                # (on the paving)
	box(sp.x - 0.13, gs, sp.y - 0.13, 0.26, 0.24, 0.26, 0xb0623a)
	box(sp.x - 0.11, gs + 0.24, sp.y - 0.11, 0.22, 0.015, 0.22, 0x5a3a26)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = _xf * Vector3(sp.x, gs + 0.2, sp.y)
	add_child(flower)
	arco_saffron = _on_map(sp.x, sp.y)
	var game = W.get_parent() if W != null else null           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": arco_saffron, "id": "arco_monjas", "hidden": true})
	# --- the piers, the white wall and the pallet are solid; the arch is the way in ---
	for r2: Array in [[0.0, 0.45, -T, 0.0], [3.35, la, -T, 0.0], [-2.65, -1.6, -9.0, -8.1]]:
		var ol := PackedVector2Array([_on_map(r2[0], r2[2]), _on_map(r2[1], r2[2]), _on_map(r2[1], r2[3]), _on_map(r2[0], r2[3])])
		MapData.outlines.append(ol)
		if not MapData._wall_grid.is_empty():
			for k in range(ol.size()):
				var p1: Vector2 = ol[k]
				var p2: Vector2 = ol[(k + 1) % ol.size()]
				MapData._grid_add(MapData._wall_grid, p1.min(p2), p1.max(p2), [p1, p2])
	_acera(la)
	_xf = Transform3D.IDENTITY

## Monjas 22's yard, east of its front house (the user, 2 Dec 2026, of Street View 2013's open plot: «tres paredes de
## ladrillo metidas dentro de la finca que cierran las fachadas, pondría suelo más tirando a verdáceo, malas hierbas, un
## pequeño árbol y un azafrán oculto»). This house is the sheds at the back of the yard, their fronts closed in brick; it also lays the yard's
## greenish earth (in squares of half a metre, on the ground as it rises and falls) and, in the nook between the two
## sheds' fronts, a saffron flower (hidden: Sistemas keeps count of these). Its weeds are in matojos.gd HAND_MATAS
## and its small olive in matojos.gd HAND_TREES. On the map, like the arch's yard above.
const MON22_PATIO := [Vector2(-446.1, -27.3), Vector2(-443.5, -33.5), Vector2(-443.3, -34.0), Vector2(-439.7, -32.9),
	Vector2(-440.2, -31.3), Vector2(-435.2, -29.8), Vector2(-431.5, -28.7), Vector2(-432.3, -26.6)]
const MON22_AZAFRAN := Vector2(-440.6, -32.4)
var mon22_saffron := Vector2.ZERO                # where its flower is (on the map), for the self-test

func _mon_22n() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	_xf = Transform3D.IDENTITY
	var yard := PackedVector2Array()
	for p: Vector2 in MON22_PATIO:
		yard.append(_local(p))
	var lo: Vector2 = yard[0]
	var hi: Vector2 = yard[0]
	for q in yard:
		lo = lo.min(q)
		hi = hi.max(q)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cell := 0.5
	var n := 0
	var x := lo.x
	while x < hi.x:
		var z := lo.y
		while z < hi.y:
			if Geometry2D.is_point_in_polygon(Vector2(x + cell / 2.0, z + cell / 2.0), yard):
				var a := _ground(x, z, 0.07)
				var b := _ground(x + cell, z, 0.07)
				var c := _ground(x + cell, z + cell, 0.07)
				var d := _ground(x, z + cell, 0.07)
				for v: Vector3 in [a, b, c, a, c, d]:
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
				n += 1
			z += cell
		x += cell
	if n > 0 and W != null:
		var earth := MeshInstance3D.new()
		earth.mesh = st.commit()
		var m: StandardMaterial3D = W._tmat(0xa6aa72, "grass", 3.0)      # (the town's grass, dulled toward the earth: weedy, not a lawn)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		earth.material_override = m
		earth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(earth)
	# --- the flower, in the nook behind the weed there ---
	var sp := _local(MON22_AZAFRAN)
	var gs: float = _ground(sp.x, sp.y, 0.0).y + 0.07
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(sp.x, gs, sp.y)
	add_child(flower)
	mon22_saffron = MON22_AZAFRAN
	var game = W.get_parent() if W != null else null           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": mon22_saffron, "id": "corral_monjas", "hidden": true})

## The 40 bis of the Calle de Silos del Toledillo (Texturas, 2 Dec 2026): its own spec, as any house; and the alley at its
## north side, between it and the 44. The user, 2 Dec 2026, on sheet sto_1 (D): «Aquí solo hay una valla verde que protege
## de entrar al callejón. Yo lo dejaría hueco y la valla verde un objeto que se pueda golpear/tirar al suelo. Así podemos
## esconder un azafrán detrás». So the alley is left open, its mouth shut by a green builder's fence that is street
## furniture (props.gd "valla" 2: a car or a fist knocks it down), and a saffron lies in the alley behind it (hidden:
## Sistemas keeps count of these). Both are set from the house's front: o is its north end, at the alley's mouth.
var sto40b_saffron := Vector2.ZERO               # where its flower is (on the map), for the self-test

func _sto_40b() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	_xf = Transform3D.IDENTITY
	var fence: Vector2 = o - u * 1.5 - out * 0.4                 # (the mouth is 3 m wide, up to the 44)
	if W != null and W.get("extra_props") != null:
		W.extra_props.append(["valla", fence, atan2(out.x, out.y), 2])
	sto40b_saffron = o - u * 1.6 - out * 2.6
	var sp := _local(sto40b_saffron)
	var gs: float = _ground(sp.x, sp.y, 0.0).y + 0.07
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(sp.x, gs, sp.y)
	add_child(flower)
	var game = W.get_parent() if W != null else null           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": sto40b_saffron, "id": "callejon_toledillo", "hidden": true})

## one leaf of the arch's iron gate, open: flat against the yard side of the arch's jamb at `hx`, out 1.4 m into the yard
func _arco_leaf(hx: float, gy: float) -> void:
	var z0 := -0.4
	var z1 := z0 - 1.4
	var k := 0x1c1c1e
	box(hx, gy + 0.05, z1, 0.04, 2.15, 0.05, k)                  # the post at its free end
	box(hx, gy + 0.05, z0 - 0.05, 0.04, 2.15, 0.05, k)           # ...and the one on its hinges
	for yy: float in [0.12, 1.05, 2.1]:
		box(hx, gy + yy, z1, 0.04, 0.05, z0 - z1, k)
	var zb := z1 + 0.12
	while zb < z0 - 0.08:
		box(hx + 0.008, gy + 0.12, zb, 0.025, 2.1, 0.025, k)
		box(hx, gy + 2.22, zb - 0.01, 0.04, 0.07, 0.045, k)      # its spear point
		zb += 0.12

## The communications tower, between the Calle de la Cruz and the Calle de la Virgen de Gracia, from the user's photos
## of 12 November 2026 (referencias/torre_comunicaciones) and Catastro's parts: a tall blank building of pale brick
## that fills its plot, redder brick below a dark joint, a strip of rusty steel up each corner, a band of glass blocks
## high on its long walls and red louvres low down, a black gate at its east end; on its roof, by the Virgen de Gracia
## side, a square concrete shaft with a platform that overhangs it, and on that a red-and-white lattice mast full of
## aerials and dishes, a red light on its tip.
func _central() -> void:
	_flat_roof = true
	var H: float = top
	var low := 3.3
	var rust := 0x5e2e1c
	var red := 0x8a2a22
	var glass := 0xc3ced0
	for pc in pieces:
		var ring: PackedVector2Array = pc["ring"]
		var n := ring.size()
		var area := 0.0
		for i in range(n):
			area += ring[i].x * ring[(i + 1) % n].y - ring[(i + 1) % n].x * ring[i].y
		var sgn := 1.0 if area > 0.0 else -1.0
		for i in range(n):
			var a: Vector2 = ring[i]
			var b: Vector2 = ring[(i + 1) % n]
			var ln := a.distance_to(b)
			if ln < 0.05:
				continue
			var d := (b - a) / ln
			var nrm := Vector2(d.y, -d.x) * sgn
			var n3 := Vector3(nrm.x, 0, nrm.y)
			var face := func(s0: float, s1: float, y0: float, y1: float, lift: float, key) -> void:
				var p: Vector2 = a + d * s0 + nrm * lift
				var q: Vector2 = a + d * s1 + nrm * lift
				quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y), key, n3)
				boxes += 1
			face.call(0.0, ln, -1.5, low, 0.0, "brick_salmon")
			face.call(0.0, ln, low, H + 0.5, 0.0, "brick_pale")
			face.call(0.0, ln, low - 0.05, low + 0.05, 0.015, 0x4a3a30)
			face.call(0.0, ln, H + 0.42, H + 0.5, 0.02, 0x9a958c)                      # the coping
			var end_wall: bool = absf(nrm.x) > 0.8
			if ln > 9.0 and not end_wall:
				# the band of glass blocks, in its red frame
				var g0: float = ln * 0.06
				var g1: float = ln * 0.94
				face.call(g0, g1, H - 3.3, H - 2.3, 0.02, glass)
				face.call(g0, g1, H - 3.38, H - 3.3, 0.03, red)
				face.call(g0, g1, H - 2.3, H - 2.22, 0.03, red)
				var s: float = g0
				while s < g1 - 0.2:
					face.call(s, s + 0.06, H - 3.3, H - 2.3, 0.03, red if int(round((s - g0) / 1.2)) % 5 == 0 else 0xe6eef0)
					s += 1.2
				# red louvres low down
				var count := int(ln / 8.0)
				for k in range(count):
					var c: float = ln * (k + 0.5) / count
					face.call(c - 1.7, c + 1.7, 1.95, 3.0, 0.02, 0x3a1614)
					var bar: float = c - 1.7
					while bar < c + 1.65:
						face.call(bar, bar + 0.09, 1.95, 3.0, 0.05, red)
						bar += 0.22
					face.call(c - 1.75, c + 1.75, 3.0, 3.07, 0.05, red)
					face.call(c - 1.75, c + 1.75, 1.88, 1.95, 0.05, red)
			elif ln > 7.0 and end_wall and a.x + b.x < length:               # its east end: the black gate, and a vent
				var gc: float = ln * 0.42
				face.call(gc - 1.9, gc + 1.9, 0.0, 3.25, 0.03, 0x1b1b1f)
				var rib: float = gc - 1.85
				while rib < gc + 1.85:
					face.call(rib, rib + 0.05, 0.0, 3.25, 0.045, 0x2c2c32)
					rib += 0.24
				face.call(gc - 2.0, gc + 2.0, 3.25, 3.4, 0.05, 0x8a8478)
				face.call(gc + 3.0, gc + 3.7, 3.7, 4.4, 0.03, 0xb9b4a8)
		# a strip of rusty steel up each outer corner
		for i in range(n):
			var prev: Vector2 = ring[(i + n - 1) % n]
			var here: Vector2 = ring[i]
			var next: Vector2 = ring[(i + 1) % n]
			if prev.distance_to(here) < 6.0 or here.distance_to(next) < 6.0:
				continue
			if (here - prev).cross(next - here) * sgn > 0.0:
				box(here.x - 0.36, -1.5, here.y - 0.36, 0.72, H + 2.2, 0.72, rust)
		# the roof
		var flat := Geometry2D.triangulate_polygon(ring)
		for k in range(0, flat.size(), 3):
			tri(Vector3(ring[flat[k]].x, H, ring[flat[k]].y), Vector3(ring[flat[k + 1]].x, H, ring[flat[k + 1]].y), Vector3(ring[flat[k + 2]].x, H, ring[flat[k + 2]].y), 0x8f8a80, Vector3.UP)
	# what stands on the roof (where Catastro has it): the stair head, the shaft, and its platform
	var concrete := 0xb9b2a4
	box(21.6, H, -13.2, 2.4, 3.4, 6.0, 0xa8a294)
	box(23.8, H, -12.0, 3.2, 8.2, 5.6, concrete)
	var py: float = H + 8.2
	box(22.5, py, -13.3, 5.8, 0.5, 8.2, 0xa39c8e)
	for e in [[22.5, -13.3, 5.8, 0.06], [22.5, -5.16, 5.8, 0.06], [22.5, -13.3, 0.06, 8.2], [28.24, -13.3, 0.06, 8.2]]:
		box(e[0], py + 1.45, e[1], e[2], 0.06, e[3], rust)
		box(e[0], py + 0.95, e[1], e[2], 0.04, e[3], rust)
	for cx in [22.5, 25.4, 28.24]:
		for cz in [-13.3, -9.2, -5.16]:
			if cx != 25.4 or cz != -9.2:
				box(cx, py + 0.5, cz, 0.06, 1.0, 0.06, rust)
	# the mast: four legs that close in as they rise, banded red and white, braced on every face
	var foot := Vector3(25.4, py + 0.5, -9.2)
	var bands := 7
	var rise := 2.7
	var paint: Array = [0xd42a2a, 0xf4f2ea]
	var half := func(k: int) -> float:
		return lerpf(1.9, 0.5, float(k) / bands)
	for k in range(bands):
		var h0: float = half.call(k)
		var h1: float = half.call(k + 1)
		var y0: float = foot.y + k * rise
		var y1: float = y0 + rise
		var col: int = paint[k % 2]
		var corners0: Array = []
		var corners1: Array = []
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			corners0.append(Vector3(foot.x + q.x * h0, y0, foot.z + q.y * h0))
			corners1.append(Vector3(foot.x + q.x * h1, y1, foot.z + q.y * h1))
		for c in range(4):
			_strut(corners0[c], corners1[c], 0.13, col)
			_strut(corners1[c], corners1[(c + 1) % 4], 0.07, col)
			_strut(corners0[c], corners1[(c + 1) % 4] if k % 2 == 0 else corners0[(c + 1) % 4].lerp(corners1[(c + 1) % 4], 1.0), 0.05, col)
	var tip: float = foot.y + bands * rise
	_strut(Vector3(foot.x, tip, foot.z), Vector3(foot.x, tip + 3.6, foot.z), 0.09, 0xf4f2ea)
	_strut(Vector3(foot.x - 1.1, tip + 1.2, foot.z), Vector3(foot.x + 1.1, tip + 1.2, foot.z), 0.05, 0x9aa0a6)
	_strut(Vector3(foot.x, tip + 2.2, foot.z - 0.8), Vector3(foot.x, tip + 2.2, foot.z + 0.8), 0.05, 0x9aa0a6)
	var lamp := Parts.part("ball", 0xff3a2a, Vector3(foot.x, tip + 3.7, foot.z), Vector3.ONE * 0.14)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.2, 0.15)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.15, 0.1)
	glow.emission_energy_multiplier = 2.5
	lamp.material_override = glow
	add_child(lamp)
	# aerials: white panels standing off the legs at three heights, and a few drums
	for level in [[2, 0.0], [4, 0.6], [5, 0.2], [6, 0.9]]:
		var k: int = level[0]
		var y: float = foot.y + k * rise + 0.9
		var r: float = float(half.call(k)) + 0.45
		for s in range(3):
			var ang: float = float(level[1]) + s * TAU / 3.0
			var at := Vector3(foot.x + sin(ang) * r, y, foot.z + cos(ang) * r)
			var panel := Parts.part("box", 0xf1f1ee, at, Vector3(0.3, 1.7, 0.14))
			panel.rotation.y = ang
			add_child(panel)
			_strut(Vector3(foot.x, y, foot.z), at, 0.04, 0x9aa0a6)
	for drum in [[1, 0.4, 0.62], [3, 2.6, 0.5], [3, 4.4, 0.4], [5, 1.5, 0.34]]:
		var k2: int = drum[0]
		var ang2: float = drum[1]
		var r2: float = float(half.call(k2)) + 0.5
		var at2 := Vector3(foot.x + sin(ang2) * r2, foot.y + k2 * rise + 1.3, foot.z + cos(ang2) * r2)
		var dish := Parts.part("cyl", 0xe9e9e4, at2, Vector3(float(drum[2]), 0.3, float(drum[2])))
		dish.rotation = Vector3(PI / 2.0, ang2, 0)
		add_child(dish)
		_strut(Vector3(foot.x, at2.y, foot.z), at2, 0.05, 0x9aa0a6)
	# on the walls: the lamp over the Virgen de Gracia side, a drainpipe; and the pavement along the front
	box(length * 0.4, 6.4, 0.0, 0.06, 0.06, 1.3, 0x8a8f96)
	box(length * 0.4 - 0.12, 6.3, 1.3, 0.3, 0.1, 0.5, 0x9aa0a6)
	_acera(length)

func _alemania_5() -> void:
	_from_spec(SPECS["alemania_5"])
	var L := length
	for patch in [[1.2, 0.5, 1.1, 0.9], [4.3, 1.7, 0.9, 1.2], [5.6, 0.45, 0.8, 0.7]]:      # where the lime has come away: adobe
		box(patch[0], patch[1], 0.0, patch[2], patch[3], 0.012, "brick_orange")
		box(patch[0] + 0.25, patch[1] + patch[3], 0.0, patch[2] * 0.5, 0.2, 0.012, "brick_orange")
	for i in range(3):                                                                   # the window nobody opens: boarded up
		box(3.25, 1.2 + i * 0.36, 0.03, 1.2, 0.2, 0.03, 0x7a6248)
	box(L * 0.3, top + 0.3, -2.6, 1.9, 0.5, 1.6, 0x2a221c)                               # the hole in the roof
	box(L * 0.3 - 0.2, top + 0.5, -2.75, 0.5, 0.06, 0.4, 0xb0603e)                       # a tile or two, slipped
	box(L * 0.3 + 1.5, top + 0.62, -1.3, 0.45, 0.06, 0.35, 0xb0603e)

const W1 := 0xf1eee6            # white blinds and frames
const SPECS := {
	# --- the odd side ---
	"alemania_19": {"eaves": "tiles", "floors": [          # 1970: taupe render; lattices shut over the windows, a curtain at the door; white balustrades upstairs
		{"wall": 0x9a9284, "open": [["win", 0.2, 1.5, 0.8, 1.6, {"g": "lattice"}], ["win", 0.54, 1.3, 0.8, 1.6, {"g": "lattice"}], ["door", 0.86, 1.0, 2.2, {"k": "curtain", "s": 0x8a8274}]]},
		{"wall": 0x9a9284, "open": [["win", 0.3, 1.2, 0.95, 1.25, {"bal": "white", "s": 0x8a8274, "d": 0.85}], ["win", 0.72, 1.2, 0.95, 1.25, {"bal": "white", "s": 0x8a8274, "d": 0.85}]]}]},
	"alemania_17": {"eaves": "tiles", "floors": [          # 1970: on the street, a dark door between its neighbours and a balcony over it
		{"wall": 0xe0b65a, "plinth": [1.0, 0x5a3a30], "open": [["door", 0.5, 1.0, 2.2, {"c": 0x3a2a20}]]},
		{"wall": 0xe0b65a, "open": [["win", 0.5, 1.0, 0.95, 1.25, {"b": 0x8a7a60, "bal": "iron"}]]}]},
	"alemania_15": {"eaves": "tiles", "floors": [          # 1960: yellow over a dark skirting; a wooden door, an iron grille, a doorway behind its curtain
		{"wall": 0xe0b65a, "plinth": [1.0, 0x5a3a30], "open": [["door", 0.14, 1.0, 2.25, {"c": 0x9a6a3a}], ["win", 0.48, 1.3, 0.9, 1.5, {"g": "bars", "f": 0x3a3030}], ["door", 0.82, 1.1, 2.3, {"k": "curtain"}]]},
		{"wall": 0xe0b65a, "open": [["win", 0.3, 1.2, 1.0, 1.2, {"b": 0x8a7a60, "bal": "iron"}], ["win", 0.74, 1.2, 1.0, 1.2, {"b": 0x8a7a60, "bal": "iron"}]]}]},
	"alemania_13": {"eaves": "tiles", "floors": [          # 1960: sand render on a grey skirting; a steel door for the cart, grilles, the curtain in its granite frame
		{"wall": 0xc9a86a, "plinth": [0.9, 0x8a8680], "open": [["gar", 0.12, 2.6, 2.6, {"k": "metal", "c": 0x6a7278, "s": 0x8a8680}], ["win", 0.32, 0.9, 1.0, 1.2, {"g": "bars", "s": 0x8a8680, "f": 0x3a3d40}],
			["door", 0.5, 1.15, 2.3, {"k": "curtain", "s": 0x8a8680}], ["win", 0.68, 0.9, 1.0, 1.2, {"g": "bars", "s": 0x8a8680, "f": 0x3a3d40}], ["door", 0.93, 0.85, 2.1, {"c": 0x8a5a2a}]]},
		{"wall": 0xc9a86a, "open": [["win", 0.27, 1.2, 0.95, 1.2, {"b": 0x8a6a4a, "s": 0x9a958c, "bal": "iron"}], ["win", 0.5, 1.2, 0.95, 1.2, {"b": 0x8a6a4a, "s": 0x9a958c, "bal": "iron"}], ["win", 0.73, 1.2, 0.95, 1.2, {"s": 0x9a958c, "bal": "iron", "d": 0.2}]]}]},
	"alemania_11": {"eaves": "tiles", "tol": 0.9, "trim": 0xcbbd9f, "floors": [          # 2006 (Street View, Nov 2024): cream render; a brick arch round the wooden garage door; the floors above stand out on an apron of brick, dark blue frames
		{"wall": 0xe9dcc0, "plinth": [0.5, 0xcbbd9f], "open": [["gar", 0.3, 2.8, 2.55, {"k": "sect", "c": 0xb98a4a, "s": "brick_red", "sb": 0.3}], ["door", 0.75, 1.1, 2.35, {"c": 0x5a3a22, "s": "brick_red", "sb": 0.3}]]},
		{"wall": 0xe9dcc0, "fly": 0.7, "plinth": [1.05, "brick_red"], "open": [["win", 0.2, 0.6, 1.25, 1.45, {"f": 0x1f2c55, "d": 0.0}], ["win", 0.32, 0.6, 1.25, 1.45, {"f": 0x1f2c55, "d": 0.0}], ["win", 0.68, 1.4, 1.25, 1.45, {"f": 0x1f2c55, "d": 0.5}]]},
		{"wall": 0xe9dcc0, "fly": 0.7, "open": [["win", 0.22, 0.9, 1.0, 1.3, {"f": 0x1f2c55, "d": 0.3}], ["win", 0.62, 1.1, 1.0, 1.3, {"f": 0x1f2c55, "d": 0.0}]]}]},
	"alemania_nave": {"eaves": "tiles", "floors": [        # the shed (Street View, Nov 2024): rough grey render and a grey gate of sheet metal in a pale frame
		{"wall": 0xb3a894, "plinth": [0.4, 0x9a9080], "open": [["gar", 0.55, 3.6, 2.9, {"k": "metal", "c": 0x8a9094, "s": 0xd9d4c8, "sb": 0.2}]]}]},
	"alemania_tapia": {"eaves": "tiles", "floors": [       # 1950 (Street View, Nov 2024): an old house of rough grey-brown render under its tiles, three barred windows (one in a red frame), the gable of a taller part behind
		{"wall": 0xb3a894, "plinth": [0.5, 0x9a9080], "open": [["win", 0.22, 1.0, 1.0, 1.2, {"g": "bars", "f": 0x3a3d40, "d": 0.0}], ["win", 0.36, 1.0, 1.0, 1.2, {"g": "bars", "f": 0x3a3d40, "d": 0.0}],
			["win", 0.68, 0.9, 1.0, 1.3, {"g": "bars", "f": 0x8a3a2a, "d": 0.0}]]},
		{"wall": 0xb3a894}],
		"flank": [                                       # its long side on the Travesía de Alemania (Street View, Nov 2024): a whitewashed house, barred window, curtained door, barred window, small iron balconies above (its spacing beyond the door is a guess: the panoramas there are a few metres off)
			{"wall": 0xe8e4d8, "plinth": [0.5, 0xa8a49a], "open": [["win", 0.12, 1.2, 1.0, 1.2, {"g": "bars", "s": 0xb8a890, "sb": 0.15}], ["door", 0.40, 1.2, 2.3, {"k": "curtain", "c": 0xb87a6a, "s": 0xb8a890, "sb": 0.15}], ["win", 0.70, 1.2, 1.0, 1.2, {"g": "bars", "s": 0xb8a890, "sb": 0.15}]]},
			{"wall": 0xe8e4d8, "open": [["win", 0.12, 0.9, 0.9, 1.1, {"bal": "iron", "s": 0xb8a890, "sb": 0.12, "b": 0xf0ece4, "d": 0.6}], ["win", 0.40, 0.9, 0.9, 1.1, {"bal": "iron", "s": 0xb8a890, "sb": 0.12, "b": 0xf0ece4, "d": 0.6}], ["win", 0.70, 0.9, 0.9, 1.1, {"bal": "iron", "s": 0xb8a890, "sb": 0.12}]]}]},
	"alemania_9": {"eaves": "cornice", "tol": 1.1, "floors": [       # 2009: cream render framed in oxide red on a skirting of tiles; mottled brown brick upstairs
		{"wall": 0xe6cf9f, "plinth": [0.8, "tile_tan"], "open": [["win", 0.1, 1.1, 0.9, 1.45, {"g": "bars", "s": 0x8a5a48}], ["door", 0.3, 1.15, 2.3, {"k": "curtain", "c": 0xc9b89a, "s": 0x8a5a48}],
			["win", 0.54, 1.1, 0.9, 1.45, {"g": "bars", "s": 0x8a5a48}], ["win", 0.8, 1.1, 0.9, 1.45, {"g": "bars", "s": 0x8a5a48}]]},
		{"wall": "brick_brown", "band": 0x8a5a48, "open": [["win", 0.2, 1.1, 1.0, 1.2, {}], ["win", 0.44, 1.1, 1.0, 1.2, {}], ["bal", 0.74, 1.1, 2.1, {}]]}],
		"flank": [                                       # its long side on the Travesía (Street View, Nov 2024): the same cream framed in brown below, one barred window; brown brick above with an iron balcony (the far half was not in view: left plain)
			{"wall": 0xe6cf9f, "plinth": [0.8, "tile_tan"], "open": [["win", 0.38, 1.2, 0.9, 1.45, {"g": "bars", "s": 0x8a5a48}]]},
			{"wall": "brick_brown", "band": 0x8a5a48, "open": [["bal", 0.42, 1.1, 2.1, {"bw": 1.6}]]}]},
	"alemania_3": {"eaves": "brackets", "floors": [        # 1994 (Street View, Nov 2024): chocolate brick in a chequer of white panels round every opening; four arched balconies, a maroon gate, a pink curtain
		{"wall": "brick_dark", "plinth": [0.8, "stone"], "open": [["gar", 0.16, 3.4, 2.9, {"k": "planks", "c": 0x6a2a3a, "s": W1, "sb": 0.4}], ["win", 0.45, 1.2, 1.0, 1.3, {"g": "bars", "s": W1, "sb": 0.5, "b": 0x4a3428}],
			["door", 0.65, 1.1, 2.3, {"k": "curtain", "c": 0xc9a090, "s": W1, "sb": 0.45}], ["win", 0.85, 1.2, 1.0, 1.3, {"g": "bars", "s": W1, "sb": 0.5, "b": 0x4a3428}]]},
		{"wall": "brick_dark", "open": [["bal", 0.15, 1.2, 2.2, {"s": W1, "sb": 0.5, "b": 0x3a2a24, "bw": 2.0}], ["bal", 0.39, 1.2, 2.2, {"s": W1, "sb": 0.5, "b": 0x3a2a24, "bw": 2.0}],
			["bal", 0.62, 1.2, 2.2, {"s": W1, "sb": 0.5, "b": 0x3a2a24, "bw": 2.0}], ["bal", 0.85, 1.2, 2.2, {"s": W1, "sb": 0.5, "b": 0x3a2a24, "bw": 2.0}]]}]},
	"alemania_1": {"eaves": "brackets", "floors": [        # tan brick on a foot of white stone, long: little barred windows, the porch door, the great brown garage door
		{"wall": "brick", "plinth": [0.7, 0xe6e0d2], "open": [["win", 0.07, 0.8, 1.15, 1.0, {"g": "bars", "f": 0x3a3028, "d": 0.0}], ["win", 0.15, 0.8, 1.15, 1.0, {"g": "bars", "f": 0x3a3028, "d": 0.0}],
			["win", 0.23, 0.8, 1.15, 1.0, {"g": "bars", "f": 0x3a3028, "d": 0.0}], ["door", 0.41, 1.3, 2.4, {"c": 0x3a2a20, "s": 0xd9cdb0, "sb": 0.25}], ["gar", 0.78, 5.0, 2.7, {"k": "sect", "c": 0x4a2e24}]]},
		{"wall": "brick", "fly": 0.3, "open": [["bal", 0.08, 1.0, 2.1, {"b": 0x3a2a24, "bw": 1.6}], ["bal", 0.2, 1.0, 2.1, {"b": 0x3a2a24, "bw": 1.6}], ["bal", 0.37, 1.1, 2.1, {"b": 0x3a2a24, "bw": 1.8}],
			["bal", 0.6, 1.1, 2.1, {"b": 0x3a2a24, "bw": 1.8}], ["bal", 0.82, 1.3, 2.1, {"b": 0x3a2a24, "bw": 2.6}]]}],
		"flank": [                                       # its long side on Calle de Madrid (Street View, Nov 2024): the same tan brick on white stone, three barred windows below, two balconies and a window above
			{"wall": "brick", "plinth": [0.7, 0xe6e0d2], "open": [["win", 0.155, 1.3, 1.1, 1.1, {"g": "bars", "f": 0x3a3028, "d": 0.5, "b": 0x3a2a24}], ["win", 0.385, 1.3, 1.1, 1.1, {"g": "bars", "f": 0x3a3028, "d": 0.5, "b": 0x3a2a24}], ["win", 0.72, 1.3, 1.1, 1.1, {"g": "bars", "f": 0x3a3028, "d": 0.5, "b": 0x3a2a24}]]},
			{"wall": "brick", "open": [["bal", 0.13, 1.1, 2.1, {"b": 0x3a2a24, "bw": 1.9}], ["bal", 0.37, 1.1, 2.1, {"b": 0x3a2a24, "bw": 1.9}], ["win", 0.75, 1.3, 1.0, 1.2, {"b": 0x3a2a24, "d": 0.6}]]}]},
	"alemania_5": {"eaves": "tiles", "floors": [           # the house you inherit: old lime on a worn foot, a door, a window, the corral gate
		{"wall": 0xe4dccb, "plinth": [0.55, 0xb8ab98], "open": [["door", 0.2, 1.0, 2.1, {"c": 0x5a3a22, "s": 0xf4f0e6, "sb": 0.16}], ["win", 0.36, 0.9, 1.15, 1.0, {"f": 0x5a3a22, "d": 1.0, "b": 0x6a5a48}],
			["gar", 0.74, 2.8, 2.5, {"k": "planks", "c": 0x6a5238}]]}]},
	# --- Calle Real, from the square (Catastro's photos of the fronts; the shops' signs say what they sell, not their real names) ---
	"real_1": {"eaves": "tiles", "floors": [               # 1980: stone-faced shops below, a long wooden balcony above
		{"wall": "slab", "h": 3.2, "plinth": [0.45, 0xb9b2a6], "open": [["shop", 0.24, 4.0, 2.5, {"f": 0x8a8f96}], ["door", 0.56, 1.1, 2.4, {"c": 0x3a3028, "s": 0xd9cdb8}], ["shop", 0.82, 2.6, 2.4, {"f": 0x8a8f96}]],
			"signs": [[0.07, 0.41, 0x8a2a2a, "CHUCHES", 0xf4f0e6]], "awnings": [[0.69, 0.95, 0xd9682a]]},
		{"wall": 0xd9c9a8, "terrace": [0.04, 0.7, 1.0, -1, 0x6a4a30], "open": [["bal", 0.2, 1.6, 2.2, {"nb": true, "d": 0.4}], ["bal", 0.52, 1.4, 2.2, {"nb": true, "d": 0.6}], ["win", 0.86, 1.6, 0.9, 1.5, {"d": 0.3}]]}]},
	"real_3": {"eaves": "brackets", "floors": [            # 1965: a bar behind big windows framed in varnished wood; two balconies over it
		{"wall": "brick_brown", "h": 3.2, "open": [["shop", 0.2, 2.6, 2.5, {"f": 0xb9802f}], ["door", 0.5, 1.2, 2.45, {"c": 0xb9802f}], ["shop", 0.79, 2.4, 2.5, {"f": 0xb9802f}]],
			"signs": [[0.14, 0.86, 0x4a2e1c, "BAR", 0xf2e6c4]]},
		{"wall": 0xc9a878, "open": [["bal", 0.42, 1.2, 2.2, {"bw": 2.0, "d": 0.6}], ["bal", 0.8, 1.0, 2.1, {"bw": 1.6, "d": 0.5}]]}]},
	"real_5": {"eaves": "flat", "floors": [                # 1980: grey render, an office behind dark glass; upstairs a terrace set into the front
		{"wall": 0xa9a9a3, "h": 3.2, "open": [["gar", 0.15, 2.2, 2.7, {"k": "roller", "c": 0x3a2e28}], ["shop", 0.56, 2.8, 2.75, {"f": 0x22262c}], ["win", 0.9, 1.0, 1.2, 1.2, {"f": 0x22262c, "d": 0.0}]]},
		{"wall": 0xa9a9a3, "terrace": [0.38, 0.86, 0.9, -1, 0x3a3d40], "open": [["win", 0.16, 2.2, 0.6, 1.9, {"b": 0xb9b6ae, "d": 1.0}], ["bal", 0.62, 2.4, 2.2, {"nb": true, "f": 0x22262c, "d": 0.2}]]}]},
	"real_7": {"eaves": "tiles", "floors": [               # brown brick over white: a shop, the way through under the house to the next street, two barred windows
		{"wall": 0xe9e4d8, "h": 3.3, "plinth": [0.9, 0x4a4d52], "open": [["gar", 0.13, 3.0, 2.7, {"k": "roller", "c": 0x8a8f96}], ["gar", 0.42, 3.2, 3.0, {"k": "void"}],
			["win", 0.68, 1.4, 1.0, 1.3, {"g": "bars"}], ["win", 0.88, 1.4, 1.0, 1.3, {"g": "bars"}]], "signs": [[0.02, 0.3, 0xc0392b, "TIENDA", 0xf4f0e6]]},
		{"wall": "brick_brown", "open": [["win", 0.12, 1.3, 0.95, 1.2, {}], ["win", 0.37, 1.3, 0.95, 1.2, {"d": 0.4}], ["win", 0.62, 1.3, 0.95, 1.2, {}], ["win", 0.87, 1.3, 0.95, 1.2, {"d": 0.9}]]},
		{"wall": "brick_brown", "open": [["win", 0.12, 1.3, 0.95, 1.2, {"d": 0.5}], ["win", 0.37, 1.3, 0.95, 1.2, {}], ["win", 0.62, 1.3, 0.95, 1.2, {"d": 0.3}], ["win", 0.87, 1.3, 0.95, 1.2, {}]]}]},
	"real_9": {"eaves": "tiles", "floors": [               # three floors of brown brick; below, a phone shop, the garage, the street door and another shop
		{"wall": 0xd9a888, "h": 3.2, "plinth": [0.8, 0x6a7a8a], "open": [["shop", 0.16, 4.2, 2.6, {"f": 0x1c1a18}], ["gar", 0.46, 2.8, 2.6, {"k": "sect", "c": 0x4a2e24}], ["door", 0.64, 1.1, 2.4, {"c": 0x4a2e24, "s": 0xb9b2a6}],
			["shop", 0.85, 3.0, 2.5, {"f": 0x3a3028}]], "signs": [[0.03, 0.3, 0x1c1a18, "MÓVILES", 0xf4f0e6], [0.76, 0.95, 0xd9a41a, "REGALOS", 0x2a221c]]},
		{"wall": "brick_brown", "open": [["win", 0.15, 2.0, 0.9, 1.3, {}], ["win", 0.45, 1.2, 0.95, 1.2, {"d": 0.5}], ["win", 0.65, 1.2, 0.95, 1.2, {}], ["win", 0.87, 1.2, 0.95, 1.2, {"d": 0.9}]]},
		{"wall": "brick_brown", "open": [["win", 0.15, 2.0, 0.9, 1.3, {"d": 0.3}], ["win", 0.45, 1.2, 0.95, 1.2, {}], ["win", 0.65, 1.2, 0.95, 1.2, {"d": 0.6}], ["win", 0.87, 1.2, 0.95, 1.2, {}]]}]},
	"real_4": {"eaves": "cornice", "floors": [             # 1920: an old house, its ochre render flaking; the shop below shut behind its blinds
		{"wall": 0xd9c24a, "h": 3.4, "open": [["gar", 0.2, 2.8, 2.7, {"k": "roller", "c": 0x3a3d40}], ["gar", 0.52, 2.8, 2.7, {"k": "roller", "c": 0x3a3d40}], ["door", 0.85, 1.3, 2.7, {"c": 0x8a6a40, "s": 0xd9cdb0}]],
			"signs": [[0.36, 0.68, 0x3a3028, "SE TRASPASA", 0xf2e6c4]]},
		{"wall": 0xc9b060, "open": [["bal", 0.2, 1.1, 2.3, {"s": 0xd9cdb0, "b": 0x5a5a58, "bw": 1.7, "d": 0.5}], ["bal", 0.5, 1.1, 2.3, {"s": 0xd9cdb0, "b": 0x5a5a58, "bw": 1.7, "d": 0.9}], ["bal", 0.8, 1.1, 2.3, {"s": 0xd9cdb0, "b": 0x5a5a58, "bw": 1.7, "d": 0.3}]]}]},
	"real_6": {"eaves": "brackets", "floors": [            # tan brick, the windows framed in pale stone, long iron balconies (the photo shows only the upper floors: the shops are a guess)
		{"wall": "slab", "h": 3.3, "plinth": [0.6, 0x9a8c78], "open": [["shop", 0.2, 3.2, 2.6, {}], ["door", 0.5, 1.3, 2.6, {"c": 0x5a3a22, "s": 0xe9dfc8}], ["shop", 0.8, 3.2, 2.6, {}]]},
		{"wall": "brick", "open": [["bal", 0.2, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4}], ["bal", 0.5, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4, "d": 0.4}], ["bal", 0.8, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4}]]},
		{"wall": "brick", "open": [["bal", 0.2, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4, "d": 0.5}], ["bal", 0.5, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4}], ["bal", 0.8, 1.1, 2.2, {"s": 0xe9dfc8, "b": 0x8a5a40, "bw": 2.4, "d": 0.9}]]}]},
	"real_8": {"eaves": "cornice", "floors": [             # the long new block: shops in dark cladding below, white floors with iron balconies above
		{"wall": 0x4a4642, "h": 3.3, "open": [["shop", 0.09, 5.4, 2.6, {"f": 0x1c1a18}], ["shop", 0.3, 5.4, 2.6, {"f": 0x5a3a2a}], ["door", 0.47, 1.4, 2.5, {"c": 0x3a3028, "s": 0xe9dfc8, "sb": 0.3}],
			["shop", 0.61, 4.6, 2.6, {"f": 0x3a3028}], ["gar", 0.77, 3.0, 2.6, {"k": "roller", "c": 0x8a8f96}], ["shop", 0.91, 4.2, 2.6, {"f": 0x3a3028}]],
			"signs": [[0.02, 0.16, 0x1c1a18, "TELÉFONOS", 0xf28a2a], [0.23, 0.37, 0x2a8ab8, "ORTOPEDIA", 0xf4f0e6]]},
		{"wall": W1, "band": 0x8a5a48, "open": [["bal", 0.07, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.19, 1.4, 2.2, {"bw": 2.8, "d": 0.4}], ["bal", 0.31, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.43, 1.4, 2.2, {"bw": 2.8, "d": 0.9}],
			["bal", 0.56, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.68, 1.4, 2.2, {"bw": 2.8, "d": 0.5}], ["bal", 0.8, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.92, 1.4, 2.2, {"bw": 2.8, "d": 0.3}]]},
		{"wall": W1, "open": [["bal", 0.07, 1.4, 2.2, {"bw": 2.8, "d": 0.5}], ["bal", 0.19, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.31, 1.4, 2.2, {"bw": 2.8, "d": 0.9}], ["bal", 0.43, 1.4, 2.2, {"bw": 2.8}],
			["bal", 0.56, 1.4, 2.2, {"bw": 2.8, "d": 0.4}], ["bal", 0.68, 1.4, 2.2, {"bw": 2.8}], ["bal", 0.8, 1.4, 2.2, {"bw": 2.8, "d": 0.6}], ["bal", 0.92, 1.4, 2.2, {"bw": 2.8}]]}]},
	"real_10": {"eaves": "brackets", "floors": [           # 1992: a white house in the old manner: windows framed in brick red, ornate grilles, three balconies
		{"wall": W1, "plinth": [0.7, 0xb9b2a6], "open": [["win", 0.14, 1.1, 1.0, 1.4, {"g": "bars", "s": 0x8a5a48}], ["door", 0.4, 1.2, 2.4, {"c": 0x4a2e1c, "s": 0x8a5a48}],
			["win", 0.65, 1.1, 1.0, 1.4, {"g": "bars", "s": 0x8a5a48}], ["win", 0.88, 1.1, 1.0, 1.4, {"g": "bars", "s": 0x8a5a48}]]},
		{"wall": W1, "open": [["bal", 0.16, 1.1, 2.2, {"s": 0x8a5a48, "b": 0x4a3428, "bw": 1.8}], ["bal", 0.46, 1.1, 2.2, {"s": 0x8a5a48, "b": 0x4a3428, "bw": 1.8}], ["bal", 0.76, 1.1, 2.2, {"s": 0x8a5a48, "b": 0x4a3428, "bw": 1.8}]]}]},
	# --- the even side ---
	"alemania_bloque": {"eaves": "tiles", "floors": [      # the block of flats: a yellow ground floor on a foot of slate, three floors of red brick with their balconies
		{"wall": 0xe0a830, "plinth": [1.0, "stone"], "h": 3.4, "open": [["win", 0.08, 0.7, 1.4, 1.1, {"g": "bars", "f": 0x7a4a34, "d": 0.0}], ["win", 0.26, 0.7, 1.4, 1.1, {"g": "bars", "f": 0x7a4a34, "d": 0.0}],
			["gar", 0.52, 3.2, 3.0, {"k": "planks", "c": 0x8a3a2a}], ["win", 0.76, 0.7, 1.4, 1.1, {"g": "bars", "f": 0x7a4a34, "d": 0.0}], ["win", 0.92, 0.7, 1.4, 1.1, {"g": "bars", "f": 0x7a4a34, "d": 0.0}]]},
		{"wall": "brick_red", "band": 0xd9cdb8, "open": [["bal", 0.1, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.25, 1.1, 1.0, 1.2, {}], ["bal", 0.42, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.58, 1.1, 1.0, 1.2, {}], ["bal", 0.74, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.9, 1.1, 1.0, 1.2, {}]]},
		{"wall": "brick_red", "band": 0xd9cdb8, "open": [["bal", 0.1, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.25, 1.1, 1.0, 1.2, {"d": 0.4}], ["bal", 0.42, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.58, 1.1, 1.0, 1.2, {}], ["bal", 0.74, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.9, 1.1, 1.0, 1.2, {"d": 0.3}]]},
		{"wall": "brick_red", "band": 0xd9cdb8, "open": [["bal", 0.1, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.25, 1.1, 1.0, 1.2, {}], ["bal", 0.42, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.58, 1.1, 1.0, 1.2, {"d": 0.5}], ["bal", 0.74, 1.3, 2.2, {"k": "white", "bw": 2.6}], ["win", 0.9, 1.1, 1.0, 1.2, {}]]}],
		"flank": [                                       # its long side on the Avenida (Street View, Nov 2024): the yellow ground floor with red gates, a red door, a blue curtain, a side door by the corner; red brick above with white-framed windows (approximate past the middle: the panoramas there are a few metres off)
			{"wall": 0xe0a830, "plinth": [1.0, "stone"], "h": 3.4, "open": [["gar", 0.14, 2.6, 2.8, {"k": "planks", "c": 0x9a3a2a}], ["door", 0.32, 0.9, 2.3, {"c": 0x9a3a2a}], ["door", 0.415, 1.4, 2.3, {"k": "curtain", "c": 0x4a6ab8}], ["gar", 0.55, 2.8, 2.8, {"k": "planks", "c": 0x9a3a2a}], ["door", 0.85, 0.9, 2.2, {"c": 0x6a4a34}]]},
			{"wall": "brick_red", "band": 0xd9cdb8, "open": [["win", 0.2, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.42, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.56, 1.4, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.72, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["bal", 0.86, 1.2, 2.1, {"k": "white", "bw": 1.8}]]},
			{"wall": "brick_red", "band": 0xd9cdb8, "open": [["win", 0.2, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.42, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.56, 1.4, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.72, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["bal", 0.86, 1.2, 2.1, {"k": "white", "bw": 1.8}]]},
			{"wall": "brick_red", "band": 0xd9cdb8, "open": [["win", 0.2, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.42, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.56, 1.4, 1.0, 1.2, {"f": 0xf0ece4}], ["win", 0.72, 1.2, 1.0, 1.2, {"f": 0xf0ece4}], ["bal", 0.86, 1.2, 2.1, {"k": "white", "bw": 1.8}]]}]},
	"alemania_c65": {"eaves": "tiles", "floors": [         # 1992 (Catastro has no photo of it): plain cream, its back to this street
		{"wall": 0xe3d2a8, "plinth": [0.5, 0xa8a096], "open": [["door", 0.15, 1.0, 2.2, {"c": 0x6b4424}], ["win", 0.45, 1.1, 1.0, 1.25, {"g": "bars"}], ["gar", 0.78, 2.2, 2.3, {"k": "roller", "c": 0x7a5a40}]]},
		{"wall": 0xe3d2a8, "open": [["win", 0.25, 1.1, 1.0, 1.25, {}], ["win", 0.7, 1.1, 1.0, 1.25, {}]]}],
		"flank": [                                       # its long side on the Avenida de la Constitución (Street View, Nov 2024): cream on a foot of rubble stone, a barred window, a wooden door in a stone frame, three windows above
			{"wall": 0xdccaa4, "plinth": [1.0, "stone"], "open": [["win", 0.165, 0.9, 1.1, 1.0, {"g": "bars"}], ["door", 0.72, 0.9, 2.2, {"c": 0x6a3a26, "s": 0xa8a29a, "sb": 0.2}]]},
			{"wall": 0xdccaa4, "open": [["win", 0.15, 1.1, 0.9, 1.1, {"b": 0xf0ece4, "d": 0.8}], ["win", 0.58, 1.1, 0.9, 1.1, {"b": 0xf0ece4, "d": 0.8}], ["win", 0.86, 1.1, 0.9, 1.1, {"b": 0xf0ece4, "d": 0.8}]]}]},
	"alemania_c63": {"eaves": "tiles", "tol": 0.8, "trim": 0xb9b0a0, "floors": [         # 2007: white tiles below, and above them a box of red brick that stands out, one wide dark window in it
		{"wall": 0xf1efe8, "plinth": [0.5, 0xb9b6ae], "open": [["win", 0.4, 1.4, 0.9, 1.5, {"g": "bars", "f": 0x3a3028, "d": 0.0}]]},
		{"wall": "brick_red", "fly": 0.6, "open": [["win", 0.5, 2.0, 0.9, 1.5, {"f": 0x3a3028, "d": 0.0}]]},
		{"wall": "brick_red", "fly": 0.6}],
		"flank": [                                       # its long side on the Avenida (Street View, Nov 2024): the white tiles with a wide barred window and a curtained door, the red brick above
			{"wall": 0xf1efe8, "plinth": [0.5, 0xb9b6ae], "open": [["win", 0.45, 1.4, 0.9, 1.5, {"g": "bars", "f": 0x3a3028, "d": 0.0}], ["door", 0.87, 1.0, 2.3, {"k": "curtain", "c": 0xb89878}]]},
			{"wall": "brick_red", "open": [["win", 0.45, 1.4, 0.9, 1.3, {"f": 0x3a3028, "d": 0.3}]]},
			{"wall": "brick_red"}]},
	"alemania_t10": {"eaves": "brackets", "floors": [      # 1980: sand render, the windows framed in brown, a skirting of brown tiles (its front is on the Travesía)
		{"wall": 0xd9b98a, "plinth": [0.9, "tile_brown"], "open": [["win", 0.5, 1.1, 1.0, 1.3, {"g": "bars", "s": 0x8a4a38}]]},
		{"wall": 0xd9b98a, "open": [["win", 0.5, 1.1, 1.0, 1.2, {"s": 0x8a4a38, "bal": "iron"}]]}],
		"flank": [                                       # its long side on the Travesía (Street View, Nov 2024): the long face of the house: a door and a wide barred window with the for-sale board on its grille, framed in brown; two windows with iron rails above
			{"wall": 0xd9b98a, "plinth": [0.9, "tile_brown"], "open": [["door", 0.34, 1.1, 2.3, {"c": 0x6a4a34, "s": 0x8a4a38}], ["win", 0.755, 1.6, 1.0, 1.3, {"g": "bars", "s": 0x8a4a38}]], "plates": [[0.755, 2.05, "sevende", 0.12, -1, 0, 1]]},
			{"wall": 0xd9b98a, "open": [["win", 0.48, 1.2, 1.0, 1.2, {"s": 0x8a4a38, "bal": "iron"}], ["win", 0.81, 1.2, 1.0, 1.2, {"s": 0x8a4a38, "bal": "iron"}]]}]},
	"alemania_16": {"eaves": "brackets", "floors": [       # 1998: red brick on a foot of stone; a curtain at the door, an iron grille, the brown doors of the store
		{"wall": "brick_red", "plinth": [1.0, "stone"], "open": [["door", 0.1, 1.0, 2.2, {"k": "curtain"}], ["win", 0.38, 1.3, 1.0, 1.3, {"g": "bars", "b": 0x8a6a4a}], ["gar", 0.74, 3.2, 2.8, {"k": "planks", "c": 0x6a3a30}]]},
		{"wall": "brick_red", "fly": 0.3, "open": [["bal", 0.14, 1.0, 2.1, {"b": 0x8a6a4a, "bw": 1.5}], ["win", 0.42, 1.2, 1.0, 1.2, {"b": 0x8a6a4a, "bal": "iron"}], ["bal", 0.74, 1.6, 2.1, {"bw": 2.4}]]}]},
	"alemania_14": {"eaves": "flat", "floors": [           # 1970 (Street View, Nov 2024): little tiles in a brown diamond pattern below, a pale curtain in a grey frame; brick above, one long balcony under a striped beige awning
		{"wall": "tile_brown", "open": [["win", 0.25, 1.2, 0.9, 1.5, {"g": "bars"}], ["door", 0.7, 1.8, 2.6, {"k": "curtain", "c": 0xe9e2d4, "s": 0x8a8680, "sb": 0.18}]]},
		{"wall": "brick_brown", "terrace": [0.04, 0.96, 0.9, 0xc9b08a], "open": [["bal", 0.3, 1.2, 2.1, {"nb": true, "d": 0.3}], ["bal", 0.7, 1.2, 2.1, {"nb": true, "d": 0.5}]]}]},
	"alemania_12": {"eaves": "tiles", "floors": [          # 1970 (Street View, Nov 2024): an old low house: cream lime, worn, on a foot of blue-grey cement; a grille with a diamond in it, a varnished wooden door up a step
		{"wall": 0xe9dfa8, "plinth": [1.0, 0x7a8288], "open": [["win", 0.3, 1.0, 1.1, 1.2, {"g": "bars", "d": 0.0}], ["door", 0.64, 1.1, 2.2, {"c": 0x8a5a2a}]]}]},
	"alemania_10": {"eaves": "brackets", "floors": [       # 1960: pebble-dash on a foot of dark brick; dark brick above, a long balcony under a striped awning
		{"wall": 0x9a8c7c, "plinth": [0.8, "brick_dark"], "open": [["win", 0.06, 0.7, 1.0, 1.3, {"g": "bars"}], ["door", 0.2, 1.1, 2.3, {"k": "curtain", "c": 0xd9c4a8, "s": 0x6a4a3a}], ["win", 0.42, 1.2, 1.0, 1.3, {"g": "bars", "b": 0xb8a070, "d": 1.0}],
			["gar", 0.68, 2.8, 2.6, {"k": "roller", "c": 0xb8a878}], ["win", 0.92, 0.7, 1.0, 1.3, {"g": "bars"}]]},
		{"wall": "brick_dark", "terrace": [0.03, 0.97, 1.0, 0xa85a30], "open": [["win", 0.2, 1.0, 1.0, 1.0, {"b": 0xb8a070, "d": 1.0}], ["bal", 0.5, 2.0, 2.2, {"b": 0xb8a070, "d": 1.0, "nb": true}], ["win", 0.8, 1.0, 1.0, 1.0, {"b": 0xb8a070, "d": 1.0}]]}]},
	"alemania_8": {"eaves": "cornice", "floors": [         # 2001 (Street View, Nov 2024): tan brick, every opening framed in white render; an iron gate at the door, a wide brown gate with a grille along its top
		{"wall": "brick", "open": [["door", 0.22, 1.2, 2.4, {"k": "metal", "c": 0x3a2a24, "s": "brick", "sb": 0.25}], ["gar", 0.66, 3.4, 2.9, {"k": "metal", "c": 0x6a4a30, "s": "brick", "sb": 0.25}]]},
		{"wall": "brick", "open": [["bal", 0.32, 1.2, 2.1, {"s": W1, "sb": 0.3}], ["bal", 0.68, 1.2, 2.1, {"s": W1, "sb": 0.3}]]}]},
	"alemania_6": {"eaves": "tiles", "floors": [           # 1900: a store: bare cement and a green gate
		{"wall": 0xa89c88, "open": [["gar", 0.62, 2.8, 3.0, {"k": "metal", "c": 0x2f6a3a}]]}]},
	"alemania_4": {"eaves": "tiles", "floors": [           # 1976: grey cement, a red gate, one window over it
		{"wall": 0x9a968c, "open": [["gar", 0.5, 3.0, 2.5, {"k": "metal", "c": 0x9a3a2a}]]},
		{"wall": 0x9a968c, "open": [["win", 0.5, 1.3, 1.0, 1.1, {"f": 0x5a3a2a, "d": 0.0}]]}]},
	"alemania_m11": {"eaves": "tiles", "floors": [         # 1970: cream over a skirting of orange (its front, with the long balcony, is on Calle de Madrid)
		{"wall": 0xe9d9a8, "plinth": [0.9, 0xc9702a], "open": [["gar", 0.1, 2.4, 2.4, {"k": "metal", "c": 0x4a3a34}], ["win", 0.27, 1.0, 1.0, 1.2, {"g": "bars"}], ["win", 0.5, 1.2, 0.9, 1.5, {"g": "bars"}],
			["door", 0.68, 1.1, 2.3, {"k": "curtain"}], ["win", 0.86, 1.2, 0.9, 1.5, {"g": "bars"}]]},
		{"wall": 0xe9d9a8, "open": [["win", 0.12, 1.4, 1.0, 1.2, {}], ["bal", 0.5, 1.0, 2.1, {}], ["bal", 0.8, 1.0, 2.1, {}]]}],
		"flank": [                                       # its long side on Calle de Madrid (Street View, Nov 2024): a wide barred window, a wooden door, a small one; one long balcony the length of it above
			{"wall": 0xe9d9a8, "plinth": [0.9, 0xc9702a], "open": [["win", 0.25, 1.4, 0.9, 1.4, {"g": "bars", "d": 0.0}], ["door", 0.51, 0.9, 2.2, {"c": 0x8a4a28}], ["win", 0.75, 0.6, 1.1, 1.0, {"g": "bars"}]]},
			{"wall": 0xe9d9a8, "terrace": [0.08, 0.98, 0.8, -1, 0xe8e2d0], "open": [["bal", 0.24, 1.1, 2.1, {"nb": true, "b": 0xe8e4dc, "d": 0.6}], ["win", 0.72, 1.0, 1.0, 1.1, {}]]}]},
}

func _parto_b301() -> void:
	_from_spec(_unpack(Short.HOUSES[id]))
	preload("res://scripts/portal_parto.gd").new().build(self)
