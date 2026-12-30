extends RefCounted
## The houses built by hand (casas.gd), merged block by block: one mesh for each material in each square of the town,
## not one for each material in each house.
##
## The user, 17 Nov 2026, on a Steam Machine: "te pones en cualquier punto del pueblo y mueves la cámara 360°: habrá zonas
## con muchos fps pero otras caerán a los 30 y pocos". Turning round at nine spots (selftest --giro), the worst ways
## round -- across the town from its edge -- had some 27,000 meshes in the picture, 26,000 of them the houses' pieces
## (a house is a mesh for each material it has: walls, roof, frames, bars, doors...), and the processor took 50 ms a
## frame only to send them to the graphics card. Shadows, MSAA, SSAO, the people and the cars made no difference.
##
## A house hands its pieces over here instead of making its meshes (casas.gd, at the end of build). Everything of one
## material in one square of CELL metres becomes ONE mesh; the plain colours (Parts.mat: a colour, rough, with a rim
## of light) all become one mesh too, the colour carried in each corner. A square is made into meshes as soon as its
## last house is built (world.gd _houses), so what the houses were made from does not pile up while loading (on a
## phone it closed the game once: casas.gd, 16 Nov 2026).
##
## The houses themselves stay as they were -- their nodes, collisions, signs, cloth, the tile with your name -- only
## their meshes are here. `--casas-sueltas` builds them each with its own meshes, as before (and `--casas-suma`, which
## adds up the houses' own geometry, needs that).

const Parts = preload("res://scripts/parts.gd")
const Tex = preload("res://scripts/texturas.gd")
const Districts = preload("res://scripts/barrios.gd")
const Slabs = preload("res://scripts/aceras_lotes.gd")
var districts: Districts
var _wall_index := {}
var _sectors := (OS.get_cmdline_user_args().has("--sectores") or OS.get_cmdline_user_args().has("--sectores-visuales")) and packed
var _near_houses: bool = (_sectors or OS.get_cmdline_user_args().has("--barrios")) and not OS.get_cmdline_user_args().has("--todo")
## A phone can rebuild locally after a rejected seed. Keep the optional wall
## directory even when this launch draws the whole town, just like the installer.
var _index_walls := packed and MapData.town == ""
const CELL := 128.0                # the plain colours, where nearly all the triangles are: squares small enough to leave out of the picture
const CELL_BIG := 512.0           # the rest -- painted walls, brick, wood, each colour and way round its own mesh -- few triangles, many meshes
## On a phone, the plain colours' meshes packed (Sistemas, 28 Nov 2026; the user: lower the video memory "solo para
## android", where a phone's video memory is its RAM and the town's houses took 1.25 GB of it): ARRAY_FLAG_COMPRESS_
## ATTRIBUTES keeps each corner's place in 16 bits across the mesh's box -- a square of CELL metres, steps of 2 mm --
## and its normal smaller, some a third less memory. Only the small squares (col, colf): the big ones would step by
## 8 mm, on painted and photo walls and on the pavements MapData reads back (slabs_add). `--mallas-movil` tries it on
## a computer. (In the cache's fingerprint: a cache of one kind is never read as the other.)
## Since 9 Dec 2026 on a computer too (the user: «aplicar los dos remedios a todas las versiones», Optimización's
## guion/estudio_recursos.md: the houses' meshes 1760 -> 830 MB on the card, 8.6 -> 5.8 ms of its frame looking down a
## long street). `--mallas-pc`: a computer's meshes as they were, to compare.
static var packed: bool = not OS.get_cmdline_user_args().has("--mallas-pc")
static var plaster_small: bool = not OS.get_cmdline_user_args().has("--yeso-grande")      # (add: the painted plaster in CELL squares)
## ...and there, the small pieces (colf: bars, rods, knobs, drawn no further than FINE_FAR) kept on the graphics card
## only near the camera (Sistemas, 28 Nov 2026; the user: "Si, quitaselas cuando están lejos en android"). They were
## some 360 MB of it, 112 squares; packed in memory (zstd) they are 56. Each square's mesh is read back from the card
## as soon as it is made and let go of; stream() (game.gd, every frame, a check every FINE_EVERY ms) puts it back on
## the card when the camera comes within FINE_IN metres of where it starts being drawn, and lets go of it again
## FINE_OUT past it. With the draw distance at "no limit" every square stays on the card. The unpacking and packing
## are done by the WorkerThreadPool; a square the camera is already inside (a jump, a cut to another place) is
## unpacked there and then.
static var fine_stream: bool = packed and not OS.get_cmdline_user_args().has("--finos-todos")     # (--finos-todos: all on the card, to compare)
## Same streaming and same cache, but pay for the first ArrayMesh as in 0.5.0 (A/B).
static var fine_from_index: bool = fine_stream and not OS.get_cmdline_user_args().has("--finos-desde-malla")
## Small-memory phones can reread a nearby block from the already installed
## user:// file. Keep the desktop RAM path available for slow external storage.
static var fine_on_disk: bool = (OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--finos-archivo")) and not OS.get_cmdline_user_args().has("--finos-ram")
var _fine_file: FileAccess
var _fine_lock := Mutex.new()
var _fine_disk_bytes := 0
const FINE_IN := 60.0
const FINE_OUT := 140.0
const FINE_EVERY := 150
var _fine := {}                   # square -> {"mi": its MeshInstance3D, "c": its box's centre, "z": packed, "rs": unpacked size, "s": unpacked, waiting, "task": its WorkerThreadPool task or -1}
var _fine_next := 0
var _fine_eyes := PackedVector3Array()
var fine_on := 0                  # of them, on the card now (the self-test)
var _last := {}                  # square ("s:x:y" small, "b:x:y" big) -> the last house in it (its index in MapData.houses)

var world: Node3D
var _cells := {}                  # square -> {group key -> Group}
var _mats := {}                   # group key -> the material its mesh is drawn with (the first house's: all the same)
var _share_tints := OS.get_cmdline_user_args().has("--materiales-lotes")
var _shared_tints := {}
var _tint_reuses := 0
var _col_mat: StandardMaterial3D  # the plain colours, all in one
var made := 0                     # meshes made (the self-test, --timing)
var houses := 0                   # houses handed over
var stats := {}                   # (--timing) kind of material -> [meshes, triangles]

## Kept from one run to the next (the user, 26 Nov 2026: "El juego tarda muchísimo en cargar para lo que es"): the
## meshes as the graphics card takes them, each packed on its own, in user://casas.cache, under a fingerprint of all
## they are made from (the map, the scripts that draw houses, the textures chosen, the version). With a cache that
## fits, `dry` is true: the houses still make their nodes, signs and cloth, and say which materials they use, but
## draw no pieces (casas.gd), and each square's meshes are read when its last house is built. With none, the meshes
## are made as ever and written as they are made. The self-test builds the real thing (world.gd) unless told
## `--cache-casas`; phones keep it too since 1 Dec 2026 (tools/cache_casas_check.py --window --movil).
const CACHE := "user://casas.cache"
const CACHE_MARK := "MATRITELLUS-CASAS-2"
const MAX_RECORD := 128 * 1024 * 1024
const CACHE_SCRIPTS := ["casas", "casas_calles", "casas_clavel", "frentes_urbanos", "don_pedro", "turleque", "oasis_deportes", "reyes_nueva", "ruisenor", "arroyuelo_oliva", "vista_alegre", "cipreses_aspas", "esquinas_pendientes", "esquinas_cerradas", "tapias_repaso", "travesia_rollo", "solares_bordes", "fachadas_segunda", "cierres_segunda", "cine_amarguillo", "sorpasso", "calles_recuperadas", "portal_parto", "fachadas_farola", "calle_palma", "zaragoza_toledo", "zaragoza_alameda", "arroyuelo_alto", "isleta_alto", "cruce_real", "real_parra", "real_travesias", "real_madrid", "real_hasta_palo", "real_colon", "lotes", "parts", "texturas", "tela", "map_data", "barrios", "medianeras", "aceras_altas"]
## The package may bring it made (envio.gd; Android, 5 Dec 2026): tools/caches_envio.py runs the game with `--preparar
## --cache-envio`, which builds the houses afresh and writes them to user://casas_envio.cache under ship_key() instead
## of cache_key() (an exported game's scripts are compiled, the editor's are not: their fingerprints never meet). A game
## with a valid local cache keeps it. Desktop exports read the seed in place. Mobile installs its own copy.
const Envio = preload("res://scripts/envio.gd")
static var envio_out: bool = OS.get_cmdline_user_args().has("--cache-envio")
# The desktop installer writes the local cache, without --cache-envio.
# Keep the package baker and other towns opt-in. A first run without an
# installer writes the same local records so later boots can reuse them.
var _desktop_slabs := not envio_out and OS.get_name() in ["Windows", "Linux"] and MapData.town == ""
var _slab_cache := (_desktop_slabs or OS.get_cmdline_user_args().has("--aceras-cache")) and not OS.get_cmdline_user_args().has("--sin-aceras-cache")
var _bake_slabs := _slab_cache and (_desktop_slabs or (envio_out and OS.get_cmdline_user_args().has("--preparar")))
var _slab_hits := 0
var _slab_meshes := 0
var _slab_us := 0
static func cache_path() -> String:
	return "user://casas_envio.cache" if envio_out else Envio.user_path("casas.cache")
var dry := false                  # the meshes come from the cache
var mat_keep := {}                # a house's material key -> its material, made once for the town (casas.gd _tool)
var cache_state := "off"          # "off", "read", "writing", "written", or "broken: ..." (--timing, the self-test)
var t_cache := 0                  # microseconds spent reading or writing it
var cache_bytes := 0
var _in: FileAccess
const PC_HOUSES := "res://envio/casas.cache"
const PC_BROKEN := "user://casas_envio_rechazada.txt"
var _pc_seed := false
const Reader = preload("res://scripts/lectura_lotes.gd")
var _reader: Reader
var _index := {}                  # square -> [where each of its meshes is in the file]
var _fine_index := {}             # one colf per small square, indexed without opening its surfaces
var _fine_deferred := 0           # (--timing) bytes that did not have to be unpacked to build the town
var _index_end := 0               # end of the record area, before the index
var _out: FileAccess
var _temp_path: String
var _out_index := {}
var _read := {}                   # squares already read
var _houses := {}                 # house id -> {"v": what its building left in its variables, "k": its materials' keys}: those that are
var replayed := 0                 # nothing but their pieces (casas.gd build), and how many were not worked out this time
var curtains := 0
var curtain_bytes := 0
static var restore_cloth := not OS.get_cmdline_user_args().has("--telas-desde-codigo")

func keeping() -> bool:
	return _out != null

func keep_house(id: String, vars: Dictionary, keys: Array, cloth: Mesh = null) -> void:
	var record := {"v": vars, "k": keys}
	if cloth != null:
		# Store the surface alone. Cloth stays a separate child and uses the
		# live shared wind material. Keep large payloads outside the index.
		var raw := var_to_bytes(cloth.get("_surfaces"))
		if raw.is_empty() or raw.size() > MAX_RECORD:
			return
		var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
		if z.is_empty():
			return
		record["cloth"] = [_out.get_position(), z.size(), raw.size(), hash(z)]
		_out.store_buffer(z)
		curtains += 1
		curtain_bytes += z.size()
	_houses[id] = record

func _curtain(meta, replay: Dictionary) -> ArrayMesh:
	if not restore_cloth or _in == null or not (meta is Array) or meta.size() != 4:
		return null
	for value in meta:
		if not (value is int):
			return null
	var at: int = meta[0]
	var zs: int = meta[1]
	var rs: int = meta[2]
	if at < 0 or zs <= 0 or zs > MAX_RECORD or rs <= 0 or rs > MAX_RECORD or at > _index_end - zs:
		return null
	_in.seek(at)
	var z := _in.get_buffer(zs)
	if z.size() != zs or hash(z) != meta[3]:
		return null
	var raw := z.decompress(rs, FileAccess.COMPRESSION_ZSTD)
	var surfaces = bytes_to_var(raw) if raw.size() == rs else null
	if not (surfaces is Array) or surfaces.size() != 1 or not (surfaces[0] is Dictionary):
		return null
	var am := ArrayMesh.new()
	am.set("_surfaces", surfaces)
	if am.get_surface_count() != 1:
		return null
	curtains += 1
	curtain_bytes += zs
	# Only the transient replay dictionary, never the persistent house index.
	if MapData.floor_reuse and MapData.town == "" and surfaces[0].get("format") == MapData.CLOTH_FORMAT:
		replay["floor_cloth"] = surfaces[0]
	return am

## what was kept of a house that is nothing but its pieces (null: build it)
func house(id: String):
	var h = _houses.get(id)
	if h != null:
		if h.has("cloth"):
			h = h.duplicate(false)
			var mesh := _curtain(h["cloth"], h)
			if mesh == null:
				return null  # regenerate all house state, including the cloth, as on a miss
			h["cloth"] = mesh
		replayed += 1
	return h

## Desktop exports can reuse local Madridejos geometry across game updates.
## Older exports or a mismatched manifest retain the version and file dates.
static func _pc_fingerprints() -> PackedStringArray:
	if envio_out or OS.has_feature("editor") or OS.get_name() not in ["Windows", "Linux"] or MapData.town != "" or OS.get_cmdline_user_args().has("--sin-envio"):
		return PackedStringArray()
	var file := FileAccess.open("res://envio/huellas_pc.txt", FileAccess.READ)
	if file == null or file.get_length() > 512:
		return PackedStringArray()
	var fields := file.get_as_text().strip_edges().split("|")
	if fields.size() != 4 or fields[0] != "PC1" or fields[1] == "" or fields[1] != Envio.sello():
		return PackedStringArray()
	for i in [2, 3]:
		if fields[i].length() != 64 or not fields[i].is_valid_hex_number(false):
			return PackedStringArray()
	return fields

static func places_key() -> String:
	var base := cache_key()
	var pc := _pc_fingerprints()
	return base if pc.is_empty() else base + "|sites:" + pc[3]

static func cache_key() -> String:
	if envio_out:
		return ship_key()
	var pc := _pc_fingerprints()
	var revision := str(ProjectSettings.get_setting("application/config/version", "")) if pc.is_empty() else "pc1:" + pc[2]
	var parts: Array = [CACHE_MARK, revision, str(Engine.get_version_info().get("string", "")),
		RenderingServer.get_current_rendering_method(), FileAccess.get_md5(MapData.data_file("map.json")), str(CELL), str(CELL_BIG), "packed" if packed else "plain", "yeso%d" % (CELL if plaster_small else CELL_BIG)]
	if MapData.town == "" and pc.is_empty():
		parts.append(FileAccess.get_md5("res://data/medianeras.json"))
		parts.append("plain corners" if MapData.corners().is_empty() else FileAccess.get_md5("res://data/aceras_esquinas_pisar.json"))      # (the kerbs casas.gd leaves out)
	for s in CACHE_SCRIPTS:                       # (an exported game has them compiled: .gdc)
		var p := "res://scripts/%s.gd" % s
		parts.append(FileAccess.get_md5(p) + FileAccess.get_md5(p + "c"))
	if MapData.town != "":                        # (a town to travel to: its houses' lines are in a table of its own, casas.gd TOWNS)
		var pt := "res://scripts/%s_casas.gd" % MapData.town
		parts.append(FileAccess.get_md5(pt) + FileAccess.get_md5(pt + "c"))
	Tex.pick("render")
	parts.append(str(Tex._picks))
	if pc.is_empty() and not OS.has_feature("editor"):
		var exe := OS.get_executable_path()
		if exe != "" and FileAccess.file_exists(exe):
			parts.append("%d:%d" % [FileAccess.get_modified_time(exe), FileAccess.get_modified_time(exe.get_basename() + ".pck")])
		# (Android: no game file beside a .pck to date; the version and the compiled scripts above tell one package from another)
	return "|".join(parts)

## the shipped cache's fingerprint: the package's mark (envio.gd) and what a game can tell of itself ("" with no mark)
## (OpenGL is taken for mobile: the meshes kept are the same bytes with mobile and with gl_compatibility, measured on the PC
## 12 Dec 2026, and a phone that falls back to OpenGL built every house again on its first start after each update)
static func ship_key() -> String:
	if Envio.sello() == "":
		return ""
	Tex.pick("render")
	# Only the Android canvas differs. The 3D cache is baked by the stock editor.
	var engine := str(Engine.get_version_info().get("string", ""))
	if engine == "4.7.2-stable (matritellus)":
		engine = "4.7.2-stable (official)"
	return "|".join([CACHE_MARK, "envio", Envio.sello(), str(ProjectSettings.get_setting("application/config/version", "")),
		engine, RenderingServer.get_current_rendering_method().replace("gl_compatibility", "mobile"),
		FileAccess.get_md5(MapData.data_file("map.json")), str(CELL), str(CELL_BIG), "packed" if packed else "plain", "yeso%d" % (CELL if plaster_small else CELL_BIG), str(Tex._picks)])

## During street construction the index belongs exclusively to this task.
## Resolve render settings and paths before handing it off. Never start the
## cell reader here. It has a separate lifetime and is optional on Android.
var _opening := -1
var _pending_key := ""

func _read_houses(keys: Array, path: String, shipped: bool) -> void:
	var start := Time.get_ticks_usec()
	_open_cache(keys, "", path)
	if not dry and shipped and Envio.fetch_to("casas.cache", path):
		_open_cache(keys, "", path)
	t_cache += Time.get_ticks_usec() - start

func cache_join(cancelled := false) -> void:
	if _opening != -1:
		WorkerThreadPool.wait_for_task_completion(_opening)
		_opening = -1
		if not dry and not cancelled:
			_start_cache(_pending_key)
		_pending_key = ""

## before the houses are built: is there a cache for this town as it is? If not, one is begun
func cache_begin(use: bool) -> void:
	if not use:
		return
	var t0 := Time.get_ticks_usec()
	var key := cache_key()
	if not envio_out:                             # (making the package's: always built afresh)
		var keys: Array = [key]
		var sk := ship_key()
		if sk != "":
			keys.append(sk)
		var flags := OS.get_cmdline_user_args()
		if OS.get_name() == "Android" and _sectors and MapData.town == "" and not flags.has("--casas-anticipadas") and not flags.has("--casas-serie"):
			_pending_key = key
			t_cache += Time.get_ticks_usec() - t0
			_opening = WorkerThreadPool.add_task(_read_houses.bind(keys, cache_path(), sk != ""), false, "Madridejos houses")
			if _opening != -1:
				return
			t0 = Time.get_ticks_usec()
		_open_cache(keys)
		if not dry and sk != "":
			if OS.has_feature("precarga_pc") and not Envio.trying:
				# Keep local PC1 first. Never install a second copy, even on a key mismatch.
				if _can_read_pc_seed():
					_open_cache([sk], PC_HOUSES)
			elif Envio.fetch("casas.cache"):
				_open_cache(keys)
	if not dry:
		_start_cache(key)
	t_cache += Time.get_ticks_usec() - t0

func _start_cache(key: String) -> void:
	_temp_path = ProjectSettings.globalize_path(cache_path()) + ".%d.tmp" % OS.get_process_id()
	_out = FileAccess.open(_temp_path, FileAccess.WRITE)
	if _out != null:
		_out.store_var({"key": key})
		cache_state = "writing"

func _can_read_pc_seed() -> bool:
	if not FileAccess.file_exists(PC_HOUSES) or OS.get_cmdline_user_args().has("--sin-casas-envio"):
		return false
	if _pc_fingerprints().is_empty():
		return false
	var marker := FileAccess.open(PC_BROKEN, FileAccess.READ)
	return marker == null or marker.get_length() > 128 or marker.get_as_text() != Envio.sello()

func _open_cache(keys: Array, seed_path := "", local_path := "") -> void:
	var path := local_path if local_path != "" else (cache_path() if seed_path == "" else seed_path)
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	if not _read_index(f, keys, seed_path):
		f.close()
		return
	_pc_seed = seed_path != ""
	if _pc_seed and OS.get_cmdline_user_args().has("--timing"):
		print("buildings: houses read directly from PCK")

## A broken index or damaged detail must be rejected BEFORE casas.gd skips the houses' work.
## Read the packed colf blocks once here. Transfer them to _fine as their squares come up.
func _read_index(f: FileAccess, keys: Array, seed_path := "") -> bool:
	if f.get_length() <= 32:
		return false
	var head = f.get_var()
	if not (head is Dictionary) or head.get("key") not in keys:
		return false
	var start := f.get_position()
	f.seek(f.get_length() - 8)
	var end := f.get_64()
	if end < start or end >= f.get_length() - 8:
		return false
	f.seek(end)
	var idx = f.get_var()
	if not (idx is Dictionary) or f.get_position() != f.get_length() - 8 or idx.get("mark") != CACHE_MARK:
		return false
	if not (idx.get("cells") is Dictionary and idx.get("houses") is Dictionary and idx.get("fine") is Dictionary):
		return false
	var details: Dictionary = idx["fine"]
	if hash(var_to_bytes(details)) != idx.get("fine_hash"):
		return false
	var seen := {}
	for cell in idx["cells"]:
		var offsets = idx["cells"][cell]
		if not (cell is String and offsets is Array):
			return false
		for at in offsets:
			if not (at is int) or at < start or at + 8 > end or seen.has(at):
				return false
			seen[at] = cell
	if seen.size() != idx.get("made"):
		return false
	var source: FileAccess
	if fine_on_disk and fine_from_index and not details.is_empty():
		source = FileAccess.open(f.get_path_absolute() if seed_path == "" else seed_path, FileAccess.READ)
		if source != null and source.get_length() != f.get_length():
			source = null
	for cell in details:
		var d = details[cell]
		if not (d is Dictionary) or not d.has_all(["at", "c", "turn", "tris", "zs", "rs", "hash"]):
			return false
		if not (cell is String) or seen.get(d["at"]) != cell or not (d["c"] is Vector3 and d["c"].is_finite()) or not (d["turn"] is float and is_finite(d["turn"])):
			return false
		if not (d["tris"] is int and d["tris"] > 0):
			return false
		f.seek(d["at"])
		var zs := f.get_32()
		var rs := f.get_32()
		if zs != d["zs"] or rs != d["rs"] or rs <= 0 or rs > MAX_RECORD or zs <= 0 or f.get_position() + zs > end:
			return false
		var z := f.get_buffer(zs)
		if z.size() != zs or hash(z) != d["hash"]:
			return false
		if source == null:
			d["z"] = z
	# The optional section is backward compatible: missing or invalid metadata
	# keeps the regular whole-town path, with no deferred wall records.
	if _near_houses and (_sectors or Settings.lean()) and MapData.town == "" and idx.has("walls"):
		var candidate := Districts.new()
		if candidate.open_cache(f, idx, seen, end, seed_path):
			districts = candidate
	_fine_file = source
	_in = f
	_index = idx["cells"]
	_index_end = end
	_fine_index = details
	_houses = idx["houses"]
	cache_bytes = f.get_length()
	dry = true
	cache_state = "read"
	# Consume the installer's records in their original order. Only the
	# decompression of up to two cells runs ahead of the scene thread.
	var flags := OS.get_cmdline_user_args()
	var local_pc := not envio_out and MapData.town == "" and OS.get_name() in ["Windows", "Linux"]
	if districts == null and fine_from_index and not flags.has("--sin-casas-anticipadas") and (local_pc or flags.has("--casas-anticipadas")):
		_reader = Reader.new()
		_reader.begin(f, end, _index, details, seed_path)
	return true

## a mesh just made, into the cache as the graphics card has it
func _keep(cell: String, mi: MeshInstance3D, gk, turn: float, tris: int, slab_start := -1) -> void:
	var t0 := Time.get_ticks_usec()
	var record := {"name": String(mi.name), "gk": gk, "turn": turn, "tris": tris, "s": mi.mesh.get("_surfaces")}
	if _bake_slabs and slab_start >= 0:
		Slabs.capture(record, slab_start)
	var raw := var_to_bytes(record)
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	if not _out_index.has(cell):
		_out_index[cell] = []
	var at := _out.get_position()
	_out_index[cell].append(at)
	_out.store_32(z.size())
	_out.store_32(raw.size())
	_out.store_buffer(z)
	if (envio_out or _near_houses or _index_walls) and Districts.eligible(cell, gk):
		_wall_index[at] = Districts.describe(cell, mi, gk, turn, tris, z, raw.size())
	if gk is String and gk == "colf":
		var center := mi.mesh.get_aabb().get_center()
		_fine_index[cell] = {"at": at, "c": center, "turn": turn, "tris": tris, "zs": z.size(), "rs": raw.size(), "hash": hash(z)}
		if fine_stream:                         # already packed for disk, no second readback and worker compression
			_fine_hold(cell, mi, center, z, raw.size())
	t_cache += Time.get_ticks_usec() - t0

## a square's meshes, out of the cache
func _flush_cached(cell: String) -> void:
	if _read.has(cell) or _in == null:
		return
	_read[cell] = true
	var t0 := Time.get_ticks_usec()
	var detail: Dictionary = _fine_index.get(cell, {})
	var ready: Dictionary = _reader.take(cell) if _reader != null else {}
	for at in _index.get(cell, []):
		var zbuf: PackedByteArray
		var rs: int
		var rec = ready.get(at)
		if districts != null and districts.index.has(at):
			var entry: Dictionary = districts.index[at]
			var key: String = entry["kind"]
			# Only indexed batches with a known material. Gameplay state, floors
			# and all collision bodies stay in the normal construction path.
			if key == "col" or ((not _sectors or districts.stream_walls) and _mats.has(key)):
				var proxy := MeshInstance3D.new()
				_place(cell, proxy, key, entry["turn"], entry["tris"])
				districts.attach(at, proxy)
				continue
		if at == detail.get("at"):
			zbuf = detail.get("z", PackedByteArray())
			rs = detail["rs"]
			_fine_index.erase(cell)
			if fine_from_index:
				var placeholder := MeshInstance3D.new()
				_place(cell, placeholder, "colf", detail["turn"], detail["tris"])
				_fine_hold(cell, placeholder, detail["c"], zbuf, rs, detail)
				_fine_deferred += rs
				continue
		elif rec == null:
			_in.seek(int(at))
			var zs := _in.get_32()
			rs = _in.get_32()
			if zs <= 0 or rs <= 0 or rs > MAX_RECORD or _in.get_position() + zs > _index_end:
				cache_state = "broken: bad record size in %s" % cell
				continue
			zbuf = _in.get_buffer(zs)
		if rec == null:
			var raw := zbuf.decompress(rs, FileAccess.COMPRESSION_ZSTD)
			rec = bytes_to_var(raw) if raw.size() == rs else null
		if not (rec is Dictionary) or not rec.has_all(["s", "gk", "turn", "tris"]):
			cache_state = "broken: a mesh of %s could not be read" % cell
			continue
		var gk = rec["gk"]
		if not (gk is String and (gk == "col" or gk == "colf")) and not _mats.has(gk):
			cache_state = "broken: no house of %s gave the material of %s" % [cell, str(gk)]
			continue
		var am := ArrayMesh.new()
		am.set("_surfaces", rec["s"])
		var mi := MeshInstance3D.new()
		mi.mesh = am
		_place(cell, mi, gk, float(rec["turn"]), int(rec["tris"]), rec)
		if fine_stream and gk is String and gk == "colf":
			_fine_hold(cell, mi, mi.mesh.get_aabb().get_center(), zbuf, rs)
	t_cache += Time.get_ticks_usec() - t0

# Floors laid by the street builders are merged into the same lots as
# houses. Register their base meshes in both live and cached builds. Do
# not include paint, litter or any of the general wall/colour batches.
const STREET_FLOORS := [
	"va_gravel", "va_dirt", "va_grass", "va_tiles", "va_needles",
	"lane_road", "lane_walk",
	"dp_road", "dp_bay", "dp_tiles", "dp_cut", "dp_verge",
	"rui_stone", "rc_soil", "rc_sward", "rc_scrub", "tur_soil", "tur_tracks",
	"oas_park", "oas_sand", "mag_pavers", "cc_cement", "tv_concrete",
	"ld_paving", "ld_earth", "suenos_check", "cesped", "monjas_soil"
]

## a square's mesh into the town: its material, how far it is drawn from, its name, the way it is turned
func _place(cell: String, mi: MeshInstance3D, gk, turn: float, tris: int, record = null) -> int:
	var colour: bool = gk is String and (gk == "col" or gk == "colf")
	mi.material_override = _col_mat if colour else _mats[gk]
	# The tracks and verges follow the very same heightfield. Independent
	# coarse LODs can lift the field above the tracks at aerial distances.
	if gk is String and (gk.begins_with("rc_") or gk.begins_with("dp_")):
		mi.lod_bias = 16.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if gk is String and gk == "colf":
		Parts._range(mi, FINE_FAR)                # (the draw distance option goes for it as for the town's other small things)
	mi.name = "lote_%s_%s" % [cell.replace(":", "_"), str(gk).replace("@", "_")]
	mi.rotation.y = turn
	if packed and colour:                         # (a phone: the plain colours' pieces -- sills, bars, frames -- cast no shadow;
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # the walls do. The shadows were a third of its frame)
	world.add_child(mi)
	made += 1
	var slab_start := -1
	var base_key: String = str(gk).get_slice("@", 0)
	# The custom verges and field are close to road height. Register just
	# their base layers so cars and walkers skip the 18 cm bare-earth dip.
	if base_key in ["acera", "asfalto", "solado", "grava"] or base_key in STREET_FLOORS:
		var t0 := Time.get_ticks_usec()
		slab_start = MapData.slab_count()
		if _slab_cache and record != null and Slabs.restore(record):
			_slab_hits += 1
		else:
			MapData.slabs_add(mi.mesh, Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO))
		_slab_meshes += 1
		_slab_us += Time.get_ticks_usec() - t0
	var kind: String = base_key if colour else (base_key.left(1) if base_key.substr(1).is_valid_int() else base_key)
	if not stats.has(kind):
		stats[kind] = [0, 0]
	stats[kind][0] += 1
	stats[kind][1] += tris
	return slab_start

const TURN_STEP := 0.002          # radians: houses turned the same way to within this share a mesh of photo-textured pieces (brick: two centimetres over ten metres)
const PLASTER_STEP := 0.05        # ...and of painted plaster, which has no lines to be seen out of true: within 3 degrees
const WOOD_STEP := 0.01          # ...and of wood (doors, shutters: a couple of metres; half a degree is two centimetres across one)
class Group:
	var turn := 0.0                   # how the mesh is turned (the houses' own way round, for pieces whose texture follows it)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var has_uv := false
	var has_col := false

func _init(w: Node3D) -> void:
	world = w
	world.tree_exiting.connect(finish_stream, CONNECT_ONE_SHOT)
	_col_mat = StandardMaterial3D.new()
	_col_mat.vertex_color_use_as_albedo = true
	_col_mat.vertex_color_is_srgb = true          # (Parts.col is a colour as it is seen, as albedo_color takes it)
	_col_mat.roughness = 1.0
	_col_mat.rim_enabled = true
	_col_mat.rim = 0.35
	_col_mat.rim_tint = 0.6

static func _ids(p: Vector2) -> Array:
	return ["s:%d:%d" % [floori(p.x / CELL), floori(p.y / CELL)], "b:%d:%d" % [floori(p.x / CELL_BIG), floori(p.y / CELL_BIG)]]

## before the houses are built: which house is the last of each square
func plan(list: Array) -> void:
	_last.clear()
	for i in range(list.size()):
		var o: Array = list[i]["o"]
		for id in _ids(Vector2(o[0], o[1])):
			_last[id] = i

## house i is built: the squares it was the last of are made into meshes
func built(i: int, casa: Node3D) -> void:
	for id in _ids(Vector2(casa.position.x, casa.position.z)):
		if int(_last.get(id, -1)) == i:
			flush(id)

## what may be merged: not the cloth that moves (tela.gd: its own shader, told where you are)
func takes(key) -> bool:
	return not (key is String and (key == "tela"))

## a house's pieces of one material (casas.gd Acc), in the house's own frame
## `fine`: its thin and small pieces (casas.gd box: bars, rods, knobs), which go into a mesh drawn only near (FINE_FAR)
const FINE_FAR := 120.0
func add(casa: Node3D, key, m: Material, acc, fine := false) -> void:
	if acc.v.is_empty() and not (dry and acc.used):
		return
	var plain: bool = key is int and m == Parts.mat(int(key))
	var tinted := _tinted(key, m)                 # painted plaster or wood of any colour: one mesh, the colour in its corners
	# (Optimización, 9 Dec 2026, the user: «Sí, trozos pequeños»: the painted plaster in the small squares too -- in a
	# 512 m one the camera is always inside its box and its far versions never came in: 2.8 of the 6.35 M triangles
	# looking down a long street. `--yeso-grande`: as before.)
	var small: bool = plain or (plaster_small and tinted.size() > 0 and tinted[0] == "r")
	var cell: String = _ids(Vector2(casa.position.x, casa.position.z))[0 if small else 1]
	if not _cells.has(cell):
		_cells[cell] = {}
	var groups: Dictionary = _cells[cell]
	var gk = ("colf" if fine else "col") if plain else key
	# A photo texture laid on by the house's own axes (texturas.gd mat: triplanar, local) only looks as it did if the
	# mesh keeps those axes: those pieces merge only with houses turned exactly the same way, in a mesh turned so.
	var turn := 0.0
	var local: bool = m is BaseMaterial3D and (m as BaseMaterial3D).uv1_triplanar and not (m as BaseMaterial3D).uv1_world_triplanar
	if local:
		var step: float = PLASTER_STEP if (tinted.size() > 0 and tinted[0] == "r") else (WOOD_STEP if tinted.size() > 0 else TURN_STEP)
		turn = snappedf(casa.rotation.y, step)
		gk = "%s@%d" % [str(key) if tinted.is_empty() else String(tinted[0]), roundi(turn / step)]
	if dry:                                       # (its pieces are in the cache: only what they are drawn with is wanted of it)
		if not plain and not _mats.has(gk):
			_mats[gk] = _group_material(m, tinted)
		return
	if not groups.has(gk):
		groups[gk] = Group.new()
		groups[gk].turn = turn
		if not plain and not _mats.has(gk):
			_mats[gk] = _group_material(m, tinted)
	var g: Group = groups[gk]
	var xf: Transform3D = casa.transform
	if local:
		xf = Transform3D(Basis(Vector3.UP, -turn), Vector3.ZERO) * xf
	var at := g.v.size()
	g.v.append_array(xf * acc.v)
	g.n.append_array(Transform3D(xf.basis, Vector3.ZERO) * acc.n)
	if acc.has_uv:
		if not g.has_uv:                          # (the ones before had none: nought for them)
			g.uv.resize(at)
			g.uv.fill(Vector2.ZERO)
			g.has_uv = true
		g.uv.append_array(acc.uv)
	elif g.has_uv:
		var pad := PackedVector2Array()
		pad.resize(acc.v.size())
		pad.fill(Vector2.ZERO)
		g.uv.append_array(pad)
	if plain or not tinted.is_empty():
		var c := PackedColorArray()
		c.resize(acc.v.size())
		c.fill(Parts.col(int(key)) if plain else tinted[1])
		g.col.append_array(c)
		g.has_col = true

## Painted plaster ("render", "r" + its colour) and wood ("w" + its colour) wearing their photo texture (casas.gd _tool):
## each colour was a material of its own, the same in all but the colour. ["r" or "w", the colour] for those, [] else.
func _tinted(key, m: Material) -> Array:
	if not (key is String) or not (m is StandardMaterial3D) or (m as StandardMaterial3D).albedo_texture == null:
		return []
	var k: String = key
	if k == "render" and Tex.pick("render") != "":
		return ["r", Color(1.0, 0.995, 0.975)]
	if k.length() > 1 and k.substr(1).is_valid_int():
		if k.begins_with("r") and Tex.pick("render") != "":
			return ["r", Parts.col(int(k.substr(1)))]
		if k.begins_with("w") and Tex.pick("wood") != "":
			return ["w", Parts.col(int(k.substr(1)))]
	return []

## The material those are drawn with: what casas.gd makes for each colour (texturas.gd mat: the photo laid on by the
## house's own axes, its relief and its shading; for plaster, a fifth as bright again in the shade -- emission --, for
## wood a soft rim of light), only the colour comes from each corner. The colour is worked out as Godot does a
## material's own (sRGB to linear), so that it comes out the same.
const AspectoS = preload("res://scripts/aspecto.gd")
const TINT_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform float tint_k = 1.0;
uniform vec3 base_col = vec3(1.0);       // (a photo material's own colour, for the meshes with no colour in their corners: _photo_mat)
uniform vec3 glow_k = vec3(0.0);
uniform float emission_energy = 0.0;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_normal = false;
uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_scale = 1.0;
uniform bool use_ao = false;
uniform sampler2D texture_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 ao_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float ao_light_affect = 0.0;
uniform float roughness = 1.0;
uniform float specular = 0.5;
uniform float rim = 0.0;
uniform float rim_tint = 0.0;
uniform vec3 uv1_scale = vec3(1.0);
uniform float uv1_blend_sharpness = 1.0;
varying vec3 uv1_triplanar_pos;
varying vec3 uv1_power_normal;
varying vec3 tint;

vec3 lin(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;      // (Matritellus Lite: the Compatibility renderer lights the colours as they are seen and never turns them back at the end: as a texture, as they are; 5 Dec 2026)
#else
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
#endif
}

vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
#ifdef ONE_FACE
	// (the face's own projection only: one read of the photo, not three. The weights are those of the triplanar
	// mix -- on a flat wall one of them is all of it, so the picture is the same; the slopes are worked out from the
	// position, which runs on across a corner, so a corner's pixels pick the right mipmap)
	float zf = step(max(p_weights.x, p_weights.y), p_weights.z);
	float yf = (1.0 - zf) * step(p_weights.x, p_weights.y);
	float xf = 1.0 - zf - yf;
	vec3 dx = dFdx(p_triplanar_pos);
	vec3 dy = dFdy(p_triplanar_pos);
	vec2 flip = vec2(-1.0, 1.0);
	vec2 uv = p_triplanar_pos.xy * zf + p_triplanar_pos.xz * yf + p_triplanar_pos.zy * flip * xf;
	vec2 gx = dx.xy * zf + dx.xz * yf + dx.zy * flip * xf;
	vec2 gy = dy.xy * zf + dy.xz * yf + dy.zy * flip * xf;
	return textureGrad(p_sampler, uv, gx, gy);
#else
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
#endif
}

void vertex() {
	TANGENT = vec3(0.0, 0.0, -1.0) * abs(NORMAL.x);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(NORMAL.y);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(NORMAL.z);
	TANGENT = normalize(TANGENT);
	BINORMAL = vec3(0.0, 1.0, 0.0) * abs(NORMAL.x);
	BINORMAL += vec3(0.0, 0.0, -1.0) * abs(NORMAL.y);
	BINORMAL += vec3(0.0, 1.0, 0.0) * abs(NORMAL.z);
	BINORMAL = normalize(BINORMAL);
	uv1_power_normal = pow(abs(NORMAL), vec3(uv1_blend_sharpness));
	uv1_triplanar_pos = VERTEX * uv1_scale;
	uv1_power_normal /= dot(uv1_power_normal, vec3(1.0));
	uv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);
	tint = COLOR.rgb * base_col;
}

void fragment() {
	vec4 albedo_tex = triplanar_texture(texture_albedo, uv1_power_normal, uv1_triplanar_pos);
	ALBEDO = lin(tint * tint_k) * albedo_tex.rgb;
	METALLIC = 0.0;
	SPECULAR = specular;
	ROUGHNESS = roughness;
	if (use_normal) {
		NORMAL_MAP = triplanar_texture(texture_normal, uv1_power_normal, uv1_triplanar_pos).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	if (emission_energy > 0.0) {
		EMISSION = lin(tint * glow_k) * albedo_tex.rgb * emission_energy;
	}
	if (use_ao) {
		AO = dot(triplanar_texture(texture_ao, uv1_power_normal, uv1_triplanar_pos), ao_channel);
		AO_LIGHT_AFFECT = ao_light_affect;
	}
	RIM = rim;
	RIM_TINT = rim_tint;
}
"""
static var _tint_shader: Shader
static var one_face: bool = not OS.get_cmdline_user_args().has("--triplanar")
## Local to one town. Rotation belongs to the node, tint to the vertices.
## Only share exact matches of every uniform supplied by _tint_mat. Photo
## materials have extra parameters and retain their own cache below.
func _group_material(material: Material, tinted: Array) -> Material:
	if tinted.is_empty():
		return _photo_mat(material)
	var kind := String(tinted[0])
	var m := material as StandardMaterial3D
	if not _share_tints:
		return _tint_mat(kind, m)
	var key := [kind, m.albedo_texture, m.normal_enabled, m.normal_texture, m.normal_scale,
		m.ao_enabled, m.ao_texture, m.ao_light_affect, m.roughness, m.metallic_specular,
		m.uv1_scale, m.uv1_triplanar_sharpness, m.emission_enabled, m.emission_energy_multiplier,
		m.rim_enabled, m.rim, m.rim_tint]
	if _shared_tints.has(key):
		_tint_reuses += 1
	else:
		_shared_tints[key] = _tint_mat(kind, m)
	return _shared_tints[key]

static func _tint_mat(kind: String, m: StandardMaterial3D) -> ShaderMaterial:
	if _tint_shader == null:
		_tint_shader = Shader.new()
		# (Optimización, 10 Dec 2026, plan step 1: the walls read their photos once, by the face they are on, not
		# three times mixed -- the user's phone is held back by what each pixel costs. `--triplanar`: as before.)
		_tint_shader.code = TINT_SHADER.replace("shader_type spatial;", "shader_type spatial;
#define ONE_FACE") if one_face else TINT_SHADER
		if AspectoS.on("fachadas"):
			_tint_shader.code = AspectoS.wear_code(_tint_shader.code)
	var sm := ShaderMaterial.new()
	sm.shader = _tint_shader
	sm.set_shader_parameter("texture_albedo", m.albedo_texture)
	sm.set_shader_parameter("use_normal", m.normal_enabled and m.normal_texture != null)
	sm.set_shader_parameter("texture_normal", m.normal_texture)
	sm.set_shader_parameter("normal_scale", m.normal_scale)
	sm.set_shader_parameter("use_ao", m.ao_enabled and m.ao_texture != null)
	sm.set_shader_parameter("texture_ao", m.ao_texture)
	sm.set_shader_parameter("ao_light_affect", m.ao_light_affect)
	sm.set_shader_parameter("roughness", m.roughness)
	sm.set_shader_parameter("specular", m.metallic_specular)
	sm.set_shader_parameter("uv1_scale", m.uv1_scale)
	sm.set_shader_parameter("uv1_blend_sharpness", m.uv1_triplanar_sharpness)
	if kind == "r":                               # (casas.gd: albedo the colour x 1.1; emission the colour, less green and blue, x 0.2, by the texture)
		sm.set_shader_parameter("tint_k", 1.1)
		sm.set_shader_parameter("glow_k", Vector3(1.0, 0.97, 0.9))
		sm.set_shader_parameter("emission_energy", m.emission_energy_multiplier if m.emission_enabled else 0.0)
	else:                                         # (wood: the colour x 1.15, a rim of light)
		sm.set_shader_parameter("tint_k", 1.15)
		sm.set_shader_parameter("rim", m.rim if m.rim_enabled else 0.0)
		sm.set_shader_parameter("rim_tint", m.rim_tint)
	if AspectoS.on("fachadas"):
		AspectoS.wear(sm, kind)
	return sm

## The other photo materials of the merged houses (brick, stone, tiles laid on by the house's axes: texturas.gd mat),
## drawn by the same shader as the painted plaster, so that they too read their photo once a pixel (one_face; plan
## step 1, Optimización, 10 Dec 2026). Only a material that shader draws the same is changed: local triplanar, opaque,
## no glow, no vertex colour, nothing else on; any other is kept as it is. `--triplanar`: none changed.
static var _photo_mats := {}
static func _photo_mat(m: Material) -> Material:
	if not one_face or not (m is StandardMaterial3D):
		return m
	var s := m as StandardMaterial3D
	if (not s.uv1_triplanar
			or s.uv1_world_triplanar
			or s.albedo_texture == null
			or s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
			or s.emission_enabled
			or s.vertex_color_use_as_albedo
			or s.detail_enabled
			or s.heightmap_enabled
			or s.clearcoat_enabled
			or s.anisotropy_enabled
			or s.subsurf_scatter_enabled
			or s.backlight_enabled
			or s.refraction_enabled
			or s.rim_enabled
			or s.cull_mode != BaseMaterial3D.CULL_BACK
			or s.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL
			or s.uv1_offset != Vector3.ZERO
			or s.metallic > 0.0
			or s.metallic_texture != null
			or s.roughness_texture != null
			or s.diffuse_mode != BaseMaterial3D.DIFFUSE_BURLEY
			or s.specular_mode != BaseMaterial3D.SPECULAR_SCHLICK_GGX
			or s.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED
			or s.no_depth_test
			or s.next_pass != null
			or s.albedo_color.a < 1.0
			or s.texture_filter != BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			or not s.texture_repeat):
		return m
	if _photo_mats.has(s):
		return _photo_mats[s]
	var sm := _tint_mat("photo", s)
	sm.set_shader_parameter("tint_k", 1.0)
	sm.set_shader_parameter("base_col", Vector3(s.albedo_color.r, s.albedo_color.g, s.albedo_color.b))
	sm.set_shader_parameter("rim", 0.0)
	sm.set_shader_parameter("rim_tint", 0.0)
	sm.set_shader_parameter("ao_channel", [Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0), Vector4(0, 0, 0, 1), Vector4(0.333, 0.333, 0.333, 0)][int(s.ao_texture_channel)])
	_photo_mats[s] = sm
	return sm

## the square's meshes, made; what they were made from, gone
func flush(cell: String) -> void:
	if dry:
		_flush_cached(cell)
		return
	if not _cells.has(cell):
		return
	var groups: Dictionary = _cells[cell]
	_cells.erase(cell)
	for gk in groups:
		var g: Group = groups[gk]
		if g.v.is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g.v
		arrays[Mesh.ARRAY_NORMAL] = g.n
		if g.has_uv:
			arrays[Mesh.ARRAY_TEX_UV] = g.uv
		if g.has_col:
			arrays[Mesh.ARRAY_COLOR] = g.col
		var mi := MeshInstance3D.new()
		if gk is String and gk == "tiles" and Tex.pick("tiles") != "" and g.has_uv:
			var st := SurfaceTool.new()               # (a normal map on its own UVs needs tangents, as in casas.gd)
			st.create_from_arrays(arrays)
			st.generate_tangents()
			mi.mesh = st.commit()
		else:
			var flags: int = Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if packed and cell.begins_with("s:") else 0
			if packed and not (gk is String and gk == "colf"):
				mi.mesh = _lean(arrays, flags)
			else:
				var am := ArrayMesh.new()
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
				mi.mesh = am
		var slab_start := _place(cell, mi, gk, g.turn, g.v.size() / 3)
		if _out != null:
			_keep(cell, mi, gk, g.turn, g.v.size() / 3, slab_start)
		elif fine_stream and gk is String and gk == "colf":
			_fine_hold(cell, mi, mi.mesh.get_aabb().get_center(), PackedByteArray(), 0)

## a square's small pieces off the card, kept packed (`z`: the packed record already, from the cache; empty: read back now)
func _fine_hold(cell: String, mi: MeshInstance3D, center: Vector3, z: PackedByteArray, rs: int, detail := {}) -> void:
	var e := {"mi": mi, "c": center, "z": z, "rs": rs, "s": null, "task": -1, "retry": 0}
	_fine[cell] = e
	if _fine_file != null and not detail.is_empty():
		e["file_at"] = int(detail["at"]) + 8
		e["size"] = detail["zs"]
		e["hash"] = detail["hash"]
		_fine_disk_bytes += int(detail["zs"])
	elif z.is_empty():                            # (read back from the card: the only way to have it as the card takes it)
		# (no more than FINE_PENDING read back and waiting to be packed: while the town is built nothing else would let
		# go of them, and all of them at once are the very memory this is to spare)
		while _fine_pending.size() >= FINE_PENDING:
			_fine_reap(_fine_pending.pop_front())
		e["s"] = mi.mesh.get("_surfaces")
		e["task"] = WorkerThreadPool.add_task(_fine_pack.bind(e))
		_fine_pending.append(e)
	mi.mesh = null

const FINE_PENDING := 4
var _fine_pending: Array = []
func _fine_reap(e: Dictionary) -> void:
	if int(e["task"]) >= 0:
		WorkerThreadPool.wait_for_task_completion(int(e["task"]))
		e["task"] = -1

func _fine_pack(e: Dictionary) -> void:           # (a worker thread: nobody else touches `e` till its task is over)
	var raw := var_to_bytes(e["s"])
	e["s"] = null
	e["z"] = raw.compress(FileAccess.COMPRESSION_ZSTD)
	e["rs"] = raw.size()

func _fine_unpack(e: Dictionary) -> void:         # (a worker thread too, or there and then)
	var z: PackedByteArray = e["z"]
	if e.has("file_at"):
		# Only the file cursor is shared. Keep hashing and decompression outside the lock.
		_fine_lock.lock()
		if _fine_file != null:
			_fine_file.seek(e["file_at"])
			z = _fine_file.get_buffer(e["size"])
		_fine_lock.unlock()
		if z.size() != e["size"] or hash(z) != e["hash"]:
			e["retry"] = Time.get_ticks_msec() + 5000
			push_warning("Could not reread a house detail block")
			return
	var raw := z.decompress(int(e["rs"]), FileAccess.COMPRESSION_ZSTD)
	var v = bytes_to_var(raw) if raw.size() == e["rs"] else null
	e["s"] = v.get("s") if v is Dictionary else v
	if not (e["s"] is Array) or e["s"].is_empty():
		e["s"] = null
		e["retry"] = Time.get_ticks_msec() + 5000

func finish_stream() -> void:
	cache_join(true)
	if _reader != null:
		_reader.close()
		_reader = null
	if districts != null:
		districts.close()
	for e in _fine.values():
		_fine_reap(e)
	if _fine_file != null:
		_fine_file.close()
		_fine_file = null

func _fine_put(e: Dictionary) -> void:
	if e["s"] == null:
		return
	var am := ArrayMesh.new()
	am.set("_surfaces", e["s"])
	e["s"] = null
	(e["mi"] as MeshInstance3D).mesh = am
	fine_on += 1

## (a phone) a square's mesh indexed -- each corner kept once for the faces that share it: some 40 % fewer corners, in
## memory and for the graphics card to work out -- and with lighter versions of itself for far off, which the engine
## picks by how much a step of them would show on screen (game.gd: mesh_lod_threshold). A wall square of 66 000
## triangles has versions of 18 000, 6 500 and 2 900. (The user, 1 Dec 2026, of the phone's cuts: «Aplicalos».) Done
## once: the cache keeps the result. Not the small pieces (colf), drawn only near: they would add half the time.
func _lean(arrays: Array, flags: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.index()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, null, "", flags)
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

## Never evict a detail needed by another player. Camera cuts bypass the
## 150 ms poll but only wait for the newly visible meshes, not all jobs.
func stream(eye: Vector3, now := false, cameras: Array = []) -> void:
	if _fine.is_empty():
		return
	var t := Time.get_ticks_msec()
	if cameras.is_empty() and not now and t < _fine_next and _fine_eyes.size() == 1 and eye.distance_squared_to(_fine_eyes[0]) < 36.0:
		return
	var eyes := PackedVector3Array([eye])
	for camera in cameras:
		if is_instance_valid(camera) and camera.is_inside_tree() and camera.global_position != eye:
			eyes.append(camera.global_position)
	if t < _fine_next and not now:
		var moved := eyes.size() != _fine_eyes.size()
		if not moved:
			for i in eyes.size():
				if eyes[i].distance_squared_to(_fine_eyes[i]) >= 36.0:
					moved = true
					break
		if not moved:
			return
	_fine_eyes = eyes
	_fine_next = t + FINE_EVERY
	_fine_pending.clear()                         # (the town is built: stream() itself waits for the tasks from now on)
	var puts := 0                                 # (at "no limit", every square at once: a few each time, not a freeze)
	var started := 0
	var ahead := districts.prediction if districts != null else Vector3.ZERO
	var shot := districts.destination if districts != null else Vector3.INF
	for cell in _fine:
		var e: Dictionary = _fine[cell]
		var mi: MeshInstance3D = e["mi"]
		if not is_instance_valid(mi):
			continue
		var r: float = mi.visibility_range_end        # (0: drawn from any distance -- every one kept on the card)
		var d: float = eye.distance_to(e["c"])        # (visibility ranges go by the distance to the box's centre)
		for i in range(1, eyes.size()):
			d = minf(d, eyes[i].distance_to(e["c"]))
		var urgent := now or (r > 0.0 and d < r + 8.0)
		if int(e["task"]) >= 0:
			if not urgent and not WorkerThreadPool.is_task_completed(int(e["task"])):
				continue
			_fine_reap(e)
		if t < int(e.get("retry", 0)):
			continue
		if mi.mesh == null:
			var prepare := (ahead != Vector3.ZERO and (eye + ahead).distance_to(e["c"]) < r + 28.0) \
				or (shot.is_finite() and shot.distance_to(e["c"]) < r + 16.0)
			if not (r <= 0.0 or d < r + FINE_IN or prepare):
				e["s"] = null                         # (unpacked for nothing: the camera went off again)
			elif urgent:    # in the picture already, or about to: there and then
				if e["s"] == null:
					_fine_unpack(e)
				_fine_put(e)
			elif e["s"] != null:
				if puts < 3:
					_fine_put(e)
					puts += 1
			elif started < 3:
				e["task"] = WorkerThreadPool.add_task(_fine_unpack.bind(e))
				started += 1
		elif r > 0.0 and d > r + FINE_OUT and (not shot.is_finite() or shot.distance_to(e["c"]) >= r + 16.0):
			mi.mesh = null
			fine_on -= 1

func _write_index() -> void:
	var at := _out.get_position()
	_out.store_var({"mark": CACHE_MARK, "cells": _out_index, "made": made, "houses": _houses,
		"fine": _fine_index, "fine_hash": hash(var_to_bytes(_fine_index)),
		"walls": _wall_index, "walls_hash": hash(var_to_bytes(_wall_index))})
	_out.store_64(at)

func _curtain_fingerprint() -> void:
	var cloth := preload("res://scripts/tela.gd").material()
	var count := 0
	var mix := 0
	for house_node in world.get("casas"):
		for node in house_node.get_children():
			var mi := node as MeshInstance3D
			if mi != null and mi.material_override == cloth:
				count += 1
				mix = hash([mix, house_node.id, mi.transform, mi.extra_cull_margin, var_to_bytes(mi.mesh.get("_surfaces"))])
	print("buildings: curtains' fingerprint: %d of them, %d" % [count, mix])

func flush_all() -> void:
	for cell in _cells.keys():
		flush(cell)
	while not _fine_pending.is_empty():           # (the small pieces' last squares packed before the game goes on)
		_fine_reap(_fine_pending.pop_front())
	if dry:
		for cell in _index:                       # (none should be left: every square is read when its last house is built)
			_flush_cached(String(cell))
		if _reader != null:
			_reader.close()
			if OS.get_cmdline_user_args().has("--timing"):
				print("buildings: ahead %d hits, %d fallback, %.2f ms waiting, %d bytes peak batch" % [
					_reader.hits, _reader.misses, _reader.waits_us / 1000.0, _reader.peak_batch])
			_reader = null
		if _in != null:
			_in.close()
			_in = null
		if cache_state.begins_with("broken"):     # (never again from this one: the next run builds the town and keeps it anew)
			push_warning("The houses' cache is " + cache_state)
			if _pc_seed:
				# A late failure cannot replay the skipped houses. Rebuild locally on next start.
				var marker := FileAccess.open(PC_BROKEN, FileAccess.WRITE)
				if marker != null:
					marker.store_string(Envio.sello())
					marker.close()
			else:
				DirAccess.remove_absolute(ProjectSettings.globalize_path(cache_path()))
	elif _out != null:
		var t0 := Time.get_ticks_usec()
		_write_index()
		_wall_index.clear()  # serialized, no longer needed by the writer
		cache_bytes = _out.get_position()
		_out.flush()
		var whole: bool = _out.get_error() == OK and _out.get_length() == cache_bytes
		_out.close()
		_out = null
		if whole and DirAccess.rename_absolute(_temp_path, ProjectSettings.globalize_path(cache_path())) == OK:
			cache_state = "written"
		else:
			DirAccess.remove_absolute(_temp_path)
			cache_state = "broken: could not be put in its place" if whole else "broken: could not be written whole"
		t_cache += Time.get_ticks_usec() - t0
	if OS.get_cmdline_user_args().has("--timing"):
		if OS.get_cmdline_user_args().has("--lotes-huella"):
			_curtain_fingerprint()
		print("buildings: details on disk %d compressed bytes" % _fine_disk_bytes)
		print("buildings: curtains %d, %d compressed bytes (%s)" % [curtains, curtain_bytes, cache_state])
		print("buildings: streamed colf %d squares, %d raw bytes deferred on cache read" % [_fine.size(), _fine_deferred])
		print("buildings: pavement cache %d/%d, %.2f ms" % [_slab_hits, _slab_meshes, _slab_us / 1000.0])
		if _share_tints:
			print("buildings: tinted materials %d shared, %d reused" % [_shared_tints.size(), _tint_reuses])
