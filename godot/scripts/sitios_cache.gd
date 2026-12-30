extends RefCounted
## The places kept made (Optimización, Z1 of guion/plan_zonas.md; the user, 14 Dec 2026: «Sí, con el Paseo», after the
## measure of sitios_medida.gd). On desktop exports or with --sitios-cache a place is built once and kept in user://sitios/:
## - its node and its solids' body, with every node under them as they were set, its meshes as the graphics card has
##   them, its solids' shapes;
## - its materials by the key the place gives them, made again on reading by the place's own _material() (so they are
##   shared as always; the merged colours' ones by their finish, obra.gd's _fin_mats);
## - what it set its own vars to (its own nodes by where they hang under it);
## - additions to the world's lists, including outlines and the order of floors in MapData.decks.
## The next boot with the same key reads it instead of building it: a real place of the same script, its vars, its nodes
## and its solids, checked before anything is attached. Only deterministic places without
## live children, active interiors, flowers or untracked external state are eligible.
## The plaza registers its clock and terrace at publication. Its playground starts at boot end.
## --sitios-huella prints the same digest with or without cache and audits large arrays on writes.
## --preparar --cache-envio --sitios-cache always rebuilds into user://sitios_envio.
## An export (or --envio-prueba) can then read those files straight from res://envio/sitios.

const DIR := "user://sitios"
const SHIPPING := "user://sitios_envio"
const SHIPPED := "res://envio/sitios"
const VERSION := 3
const MAX_BYTES := 32 * 1024 * 1024
const MAX_HEADER := 65536
const BUILD_FLAGS := ["--colores-sueltos", "--cajas-viejas", "--todo", "--sin-medias"]
## Step -> world field and script basename. Keep this explicit: the file never picks a script.
const PLACES := {
	"_build_plaza": "plaza",
	"_build_calasanz": "calasanz", "_build_caridad": "caridad", "_build_santaana": "santaana",
	"_build_colegio": "colegio", "_build_cuartel": "cuartel", "_build_toledano": "toledano",
	"_build_cultura": "cultura", "_build_cristoprado": "cristoprado", "_build_residencia": "residencia",
	"_build_paseo": "paseo", "_build_beige": "beige", "_build_real_cruce": "real_cruce",
	"_build_real_palma": "real_palma", "_build_salv1": "salv_esquina", "_build_salv13": "salv_trece",
	"_build_salv15": "salv_quince", "_build_salv17": "salv_diecisiete", "_build_salv19": "salv_diecinueve",
	"_build_salv21": "salv_veintiuno", "_build_salv_vieja": "salv_vieja",
	"_build_rotonda": "rotonda", "_build_ies": "ies", "_build_salvador2": "salvador2",
	"_build_sebastian": "sebastian", "_build_cristobal": "cristobal", "_build_matias": "matias",
	"_build_ctol20": "ctol20", "_build_stana2": "stana2", "_build_mirador": "mirador",
	"_build_real_gris": "real_gris", "_build_real_porton": "real_porton", "_build_real_ocre": "real_ocre",
	"_build_real_blanca": "real_blanca", "_build_real_casona": "real_casona",
	"_build_real_corral": "real_corral", "_build_real_marcos": "real_marcos",
	"_build_tinfsolar": "tinf_solar", "_build_vinx2": "vin_x2", "_build_real_valla": "real_valla",
	"_build_real_palo": "real_palo",
}
## Additional shells cached locally on desktop and shipped with Android.
## Rebuild interiors and adjoining structures after the validated shell is attached.
const PC_PLACES := {
	"_build_masahorro": "masahorro",
	"_build_mercamona": "mercamona",
	"_build_hostal": "hostal",
}
## These exteriors also recreate their live children at every boot.
const PC_EXTERIORS := {
	"_build_maxiprecio": "maxiprecio",
	"_build_pisacastana": "pisacastana",
	"_build_optica": "optica",
	"_build_tetoqa": "tetoqa",
	"_build_camponuevo": "camponuevo",
	"_build_cementerio": "cementerio",
}
const MOBILE_ONLY := {
	"_build_ferial": "ferial",
	"_build_avenida_norte": "avenida_norte",
}
const PC_SHOPS := ["maxiprecio", "pisacastana", "optica", "tetoqa"]
const FLAGS := {
	"ies": ["res://assets/ies/bandera_region.png", "res://assets/ies/bandera_espana.png", "res://assets/ies/bandera_europa.png"],
	"rotonda": ["res://assets/rotonda/bandera.png"],
}
const PLAY_PIECES := ["torre", "columpios", "balancin", "tiovivo", "muelle_a", "muelle_b", "arco"]
const PLAZA_MESHES := ["box", "cyl", "ball", "cone"]
const LISTS := ["lamp_spots", "extra_props", "sin_muebles"]
const STREET_LISTS := LISTS + ["street_plots"]
const ALLOWED := ["world.lamp_spots", "world.extra_props", "world.sin_muebles", "MapData.outlines", "MapData.decks",
	"MapData.sin_paso", "asientos.list", "obra.n_solids", "obra._fin_mats", "obra._fin", "world children"]
const SKIP_VARS := ["W", "_mats", "body", "_tools"]
## what a place's build may fill that is only derived from the map, the first time someone asks for it: if it was empty
## before the place and full after, the reading fills it at the same point too (otherwise whoever asked next would fill
## it later, from more of the town: MapData.room_at's walls are the outlines there are when it is first asked)
const LAZY := ["MapData._wall_grid", "MapData._seg_index", "MapData._seg_lo", "MapData._seg_hi"]
const KEY_SCRIPTS := ["obra", "parts", "texturas", "chara", "tela", "real_entrada", "esquina", "world", "map_data", "asientos", "lotes", "sitios_cache"]
const Obra = preload("res://scripts/obra.gd")
const Asientos = preload("res://scripts/asientos.gd")
const Lotes = preload("res://scripts/lotes.gd")
const Parts = preload("res://scripts/parts.gd")
const AspectoS = preload("res://scripts/aspecto.gd")
const Envio = preload("res://scripts/envio.gd")

static var state := {}                  # step -> what happened to it this boot ("read in 20 ms", "built and kept", "built: ...")
static var _key_s := ""
static var _key_context := []
static var _said := false
static var _audit: bool = OS.get_cmdline_user_args().has("--sitios-huella")
static var _baking: bool = OS.get_cmdline_user_args().has("--preparar") and OS.get_cmdline_user_args().has("--cache-envio")
static var _ship_key := "?"
static var _dir := DIR
static var _stream := OS.get_cmdline_user_args().has("--sectores-visuales") and not OS.get_cmdline_user_args().has("--sin-sitios-visuales") and not OS.get_cmdline_user_args().has("--todo") and not OS.get_cmdline_user_args().has("--preparar") and not _audit

## Multi-part roadside buildings have their own files. The script and part
## always come from the live builder, never a path stored in a cache.
const STREETS := ["angeles_fin", "antigua_buen", "calle_labradores", "cantarranas", "clavel_cruce", "clavel_norte", "corrales", "dulcinea", "industrial_antigua", "juan_buen", "martin", "ortega", "paseo_este", "prolongacion", "salida_villacanas", "salinas", "san_rafael", "santa_margarita", "segadores_fin", "senorio", "silos", "solares_amar", "solares_maria", "tembleque_norte", "traseras_bodega", "villacanas_norte"]

## Keep parts with live lamps or nonportable material references procedural.
const STREET_LIVE := ["_street_antigua_buen__parking", "_street_calle_labradores__puntas", "_street_juan_buen__horno", "_street_juan_buen__solares", "_street_paseo_este__bar_pe", "_street_paseo_este__solar_pe", "_street_prolongacion__tapias", "_street_salida_villacanas__campo", "_street_salinas__chopos", "_street_san_rafael__placas", "_street_villacanas_norte__taller"]

static func street(strip: Node3D, generate: Callable) -> void:
	var args := OS.get_cmdline_user_args()
	if Obra.no_write or MapData.town != "" or not args.has("--sitios-cache") or args.has("--sin-sitios-cache") or args.has("--sin-calles-envio"):
		generate.call()
		return
	var mobile := OS.get_name() == "Android" or ((_baking or Envio.trying) and args.has("--mallas-movil"))
	if not mobile or ship_key() == "":
		generate.call()
		return
	var script_name := String(strip.get_script().resource_path).get_file().get_basename()
	if script_name not in STREETS:
		generate.call()
		return
	var step := "_street_" + script_name + "__" + String(strip.get("parte"))
	if step in STREET_LIVE:
		generate.call()
		return
	var path := "%s/%s.cache" % [SHIPPING if _baking else SHIPPED, step]
	if _baking:
		# Street builders run synchronously, including the geometry callback.
		_build_keep(strip.get_parent(), step, path, generate, strip)
	elif _read(strip.get_parent(), step, path, true, strip):
		strip.call("_register_street_floor")
		print("sitios-envio: %s read" % step)
	else:
		generate.call()

static func _field(step: String) -> String:
	if step.begins_with("_street_"):
		return step.trim_prefix("_street_").get_slice("__", 0)
	if MOBILE_ONLY.has(step):
		return MOBILE_ONLY[step]
	if PC_EXTERIORS.has(step):
		return PC_EXTERIORS[step]
	return PC_PLACES[step] if PC_PLACES.has(step) else PLACES[step]

static func _has_parcel(m: String) -> bool:
	if _field(m) not in PC_SHOPS:
		return true
	# Match the world's parcel guard even on a hit. These four builders ignore hd.
	var script = load(_script_path(m))
	for hd in MapData.houses:
		if String(hd["id"]) == script.HOUSE:
			return true
	return false

static func _shell(w: Node3D, step: String) -> void:
	var place = load(_script_path(step)).new()
	if step == "_build_cementerio" and is_same(MapData.decks, MapData._deck_list):
		# Preserve the indexed snapshot while appending the cemetery floors.
		MapData.decks = MapData.decks.duplicate(false)
	place.build_exterior(w)
	if step == "_build_hostal" and not place.fits:
		place.free()
		return
	if step == "_build_hostal":
		place.kerbs = load("res://scripts/tapia_solar.gd").prepare_kerbs()
	w.set(_field(step), place)

static func wrap(w: Node3D, l: Array, enabled: bool, audit: bool) -> Array:
	if MapData.town != "":
		return l
	if enabled and not _said:           # (the game asks the world for its steps once for each step)
		_said = true
		if Envio.trying:
			_dir = "user://envio_prueba_sitios"
		DirAccess.make_dir_recursive_absolute(SHIPPING if _baking else _dir)
	var pc := OS.get_name() in ["Windows", "Linux"] and not _baking and not Envio.trying and not OS.get_cmdline_user_args().has("--sin-sitios-extra")
	var mobile := (OS.get_name() == "Android" or ((_baking or Envio.trying) and OS.get_cmdline_user_args().has("--mallas-movil"))) and not OS.get_cmdline_user_args().has("--sin-sitios-extra")
	var out := []
	for st in l:
		var f: Callable = st[1]
		var m := String(f.get_method())
		var extra := ((pc or mobile) and (PC_PLACES.has(m) or PC_EXTERIORS.has(m))) or (mobile and MOBILE_ONLY.has(m))
		if not PLACES.has(m) and not extra:
			out.append(st)
			continue
		out.append([st[0], func():
			if Obra.no_write:
				return await f.call()
			var path := "%s/%s.bin" % [_dir, m]
			var result = null
			if not enabled or (extra and not _has_parcel(m)):
				result = await f.call()
			elif extra:
				if (m == "_build_masahorro" and MapData.masahorro.is_empty()) or (m == "_build_mercamona" and MapData.mercamona.is_empty()):
					return await f.call()
				if mobile:
					if ship_key() == "":
						return await f.call()
					if _baking:
						await _build_keep(w, m, "%s/%s.cache" % [SHIPPING, m], _shell.bind(w, m))
					elif _read(w, m, "%s/%s.cache" % [SHIPPED, m], true):
						print("sitios-envio: %s read" % m)
					else:
						return await f.call()
				elif not _read(w, m, path):
					await _build_keep(w, m, path, _shell.bind(w, m))
				var live = w.get(_field(m))
				if live != null:
					live.finish_exterior()
					if m == "_build_ferial":
						w._finish_ferial()
			elif _baking:
				if ship_key() == "":
					_say(m, "missing shipping key, building without saving")
					result = await f.call()
				else:
					result = await _build_keep(w, m, "%s/%s.cache" % [SHIPPING, m], f)
			elif ship_key() != "" and _read(w, m, "%s/%s.cache" % [SHIPPED, m], true):
				print("sitios-envio: %s read" % m)
			elif not _read(w, m, path):
				result = await _build_keep(w, m, path, f)
			if audit:
				_audit_place(w, m)
			return result])
	return out

## Only on request: a digest also covering state that a mesh fingerprint cannot see.
static func _audit_place(w: Node, m: String) -> void:
	var place = w.get(_field(m))
	if place == null:
		print("sitios-huella: %s absent" % m)
		return
	var vars := {}
	for p in place.get_property_list():
		var nm: String = p["name"]
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE) or nm in SKIP_VARS:
			continue
		var v = place.get(nm)
		if PC_EXTERIORS.has(m):
			if nm == "_lights":
				v = v.map(func(l): return [l.transform, l.visible, l.light_color, l.light_energy])
			elif nm in ["dentro", "camino"] and v != null:
				v = [v.door_out, v.out_spawn, v.in_door, v.in_spawn, v.open]
			elif nm == "dummies":
				v = v.map(func(d): return _index_path(place, d))
			elif nm == "_glow_mat" and v != null:
				v = v.shader.code
			elif nm == "_white_mm" and v != null:
				v = v.instance_count
		if m == "_build_masahorro" and nm == "vinas":
			v = v.map(func(s): return MapData.segs.find(s))
		elif m == "_build_hostal" and nm == "kerbs":
			continue # implementation detail, its full output is in the decks
		elif m in ["_build_masahorro", "_build_mercamona"] and nm == "tienda":
			v = [v.door_out, v.out_spawn, v.in_door, v.in_spawn, v.keeper_spot, v.slot, v.open]
		elif m == "_build_hostal" and nm == "solar":
			v = v.map(func(t): return [t.run, t.fits, t.segments, t.pilasters])
		if m == "_build_ies" and nm == "_flags":
			v = v.map(func(flag): return _index_path(place, flag))
		elif m == "_build_plaza" and nm == "_toys":
			v = _toy_positions(place)
		elif m == "_build_plaza" and nm == "balcony_poles":
			v = v.map(func(pole): return pole.get_index())
		vars[nm] = _index_path(place, v) if v is Node and place.is_ancestor_of(v) else v
	var tops := [place]
	if place.body != null:
		tops.append(place.body)
	var lists := [Asientos.list, MapData.decks, MapData.outlines, MapData._wall_grid, MapData.sin_paso]
	if PC_EXTERIORS.has(m):
		var parent := w.get_parent()
		if parent != null and parent.get("flowers") is Array:
			lists.append(parent.flowers.map(func(f): return [f.get("id"), f.get("p"), f.get("hidden")]))
	if m == "_build_plaza":
		lists.append([w.extra_terrazas, _clock_indices(place, w)])
	for nm in LISTS:
		lists.append(w.get(nm))
	var surfaces := []
	for top in tops:
		_audit_surfaces(top, surfaces)
	print("sitios-huella: %s vars %d nodes %d lists %d solids %d surfaces %d" % [m, hash(var_to_bytes(vars)),
		hash(var_to_bytes(_fingerprint(tops))), hash(var_to_bytes(lists)), Obra.n_solids, hash(var_to_bytes(surfaces))])

## --mundo-huella-donde checks the arrays themselves. Also compare primitive
## meshes and material settings without hashing process-specific object IDs.
static func _audit_surfaces(n: Node, out: Array) -> void:
	if n is MeshInstance3D and n.mesh != null:
		out.append([n.visibility_range_end, n.visibility_range_end_margin, n.cast_shadow])
		if n.mesh is PrimitiveMesh:
			out.append(_settings(n.mesh))
		for i in n.mesh.get_surface_count():
			var mat: Material = n.get_active_material(i)
			out.append(_settings(mat) if mat != null else null)
	for c in n.get_children():
		_audit_surfaces(c, out)

static func _settings(res: Resource) -> Dictionary:
	var props := {"class": res.get_class()}
	if res is ShaderMaterial:
		props["source"] = res.shader.code
		var tex = res.get_shader_parameter("tex")
		if tex is Texture2D:
			props["texture"] = tex.resource_path
		for key in ["centre", "r0", "band", "last", "fade", "crest"]:
			var value = res.get_shader_parameter(key)
			if value != null:
				props[key] = value.resource_path if value is Texture2D else value
	for p in res.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_STORAGE):
			continue
		var nm: String = p["name"]
		var v = res.get(nm)
		props[nm] = [v.get_class(), v.resource_path] if v is Resource else v
	return props

## what the kept places are made from: the houses' cache's key (the map, the version, the textures chosen...), the
## scripts that build them, how far things are drawn, the flags that change how places are built. In the editor every
## script by its date (scripts change under our feet there); in a package the compiled ones of KEY_SCRIPTS.
static func key() -> String:
	var context := [MapData.town, Parts.draw, Parts.detail]
	if _key_s != "" and context == _key_context:
		return _key_s
	_key_context = context
	var args := OS.get_cmdline_user_args()
	var parts: Array = [str(VERSION), Lotes.places_key(), str(Parts.draw), str(Parts.detail), MapData.town]
	for a in BUILD_FLAGS:
		parts.append(a if args.has(a) else "")
	if OS.has_feature("editor"):
		for fn in DirAccess.get_files_at("res://scripts"):
			if fn.ends_with(".gd"):
				parts.append("%s:%d" % [fn, FileAccess.get_modified_time("res://scripts/" + fn)])
	else:
		for s in KEY_SCRIPTS + PLACES.values() + (PC_PLACES.values() + PC_EXTERIORS.values() + ["tapia_solar"] if OS.get_name() in ["Windows", "Linux"] else []):
			var p := "res://scripts/%s.gd" % s
			parts.append(FileAccess.get_md5(p) + FileAccess.get_md5(p + "c"))
	if AspectoS.stamp() != "":          # (the trees of the 0.6.3 look are other meshes)
		parts.append(AspectoS.stamp())
	_key_s = "|".join(parts).md5_text()
	return _key_s

## Editor and export have different script files. Use the same package stamp as
## the houses but keep the actual renderer until equivalence is proven for places.
## 'far0' is saved, so the active preset's draw and detail can be reapplied on load.
static func ship_key() -> String:
	if _ship_key != "?":
		return _ship_key
	_ship_key = ""
	var args := OS.get_cmdline_user_args()
	if not _baking and (args.has("--sin-envio") or (OS.has_feature("editor") and not Envio.trying)):
		return ""
	var base := Lotes.ship_key()
	if base == "":
		return ""
	var parts := [str(VERSION), base, RenderingServer.get_current_rendering_method()]
	for a in BUILD_FLAGS:
		parts.append(a if args.has(a) else "")
	if AspectoS.stamp() != "":
		parts.append(AspectoS.stamp())
	_ship_key = "|".join(parts).md5_text()
	return _ship_key

# ---------------- building it, and keeping it ----------------

static func _build_keep(w: Node3D, m: String, path: String, f: Callable, strip: Node3D = null):
	# These builders only append their place and its body. Avoid indexing all
	# ten thousand existing world children twice per site.
	var first := w.get_child_count()
	var kids: Array = []
	if _audit:
		kids = w.get_children()
	var snap0 := _snapshot(w)
	var n0 := {}
	for nm in (STREET_LISTS if strip != null else LISTS):
		n0[nm] = (w.get(nm) as Array).size()
	var seats0 := Asientos.list.size()
	var outlines0 := MapData.outlines.size()
	var walks0 := MapData.sin_paso.size()
	var terraces0: Array = w.extra_terrazas.duplicate() if m == "_build_plaza" else []
	var decks0 := MapData.decks.size()
	var solids0 := Obra.n_solids
	var t0 := Time.get_ticks_usec()
	var r = await f.call()
	var dt := Time.get_ticks_usec() - t0
	var place = strip if strip != null else w.get(_field(m))
	if place == null:
		_say(m, "built in %d ms: no place came of it" % (dt / 1000))
		return r
	var added := []
	if strip != null:
		added.append(strip)
	for i in range(first, w.get_child_count()):
		added.append(w.get_child(i))
	var t1 := Time.get_ticks_usec()
	var why := PackedStringArray()
	if _audit and kids != w.get_children().slice(0, first):
		why.append("existing world children changed")
	var lazy := []
	var snap1 := _snapshot(w)
	for k in snap1:
		if not snap0.has(k) or snap0[k] != snap1[k]:
			if strip != null and k == "MapData._deck_list" and is_same(MapData.decks, MapData._deck_list):
				continue # alias of decks, whose complete prefix is checked below
			if strip != null and k in ["MapData._slab_v", "MapData._slab_cells", "MapData._slab_box"]:
				continue # replayed with the first meshes by _register_street_floor
			if (strip != null or PC_PLACES.has(m) or PC_EXTERIORS.has(m) or MOBILE_ONLY.has(m)) and k in ["world._tex_cache", "world._noise"]:
				continue # derived again by the place's own _material()
			if m == "_build_plaza" and k in ["world._hands", "world.extra_terrazas", "world._tex_cache", "world._noise"]:
				continue
			if k == "world.tree_info" and m == "_build_paseo" and snap0[k][0] == snap1[k][0]:
				continue
			if k in LAZY and snap0.has(k) and int(snap0[k][0]) == 0:
				lazy.append(k)
			elif k not in ALLOWED and not (strip != null and k == "world.street_plots"):
				why.append(k)
	for nm in (STREET_LISTS if strip != null else LISTS):                     # (only added to, at the end)
		var a: Array = w.get(nm)
		if a.size() < int(n0[nm]) or hash(a.slice(0, int(n0[nm]))) != int(snap0["world." + nm][1]):
			why.append(nm + " changed before its end")
	if Asientos.list.size() < seats0 or hash(Asientos.list.slice(0, seats0)) != int(snap0["asientos.list"][1]):
		why.append("the seats changed before their end")
	if MapData.outlines.size() < outlines0 or hash(MapData.outlines.slice(0, outlines0)) != int(snap0["MapData.outlines"][1]):
		why.append("an existing outline changed")
	if MapData.sin_paso.size() < walks0 or hash(MapData.sin_paso.slice(0, walks0)) != int(snap0["MapData.sin_paso"][1]):
		why.append("an existing pedestrian restriction changed")
	# Foot checks return the FIRST matching deck. Preserve insertions at either end.
	var before := false
	var n_decks := MapData.decks.size() - decks0
	var deck_hash: int = snap0["MapData.decks"][1]
	if n_decks < 0:
		why.append("decks removed")
	elif hash(MapData.decks.slice(0, decks0)) != deck_hash:
		if hash(MapData.decks.slice(n_decks)) == deck_hash:
			before = true
		else:
			why.append("an existing deck changed")
	if (place.get_script() as Script).resource_path != _script_path(m):
		why.append("unexpected script")
	if not added.has(place):
		why.append("the place is not a child of the world")
	var body = place.get("body")
	if body != null and not added.has(body):
		why.append("its body is not a child of the world")
	var ctx := {"place": place, "miss": {}, "res": [], "res_ids": {}, "keys": {}, "fins": {}, "by_value": {}}
	if m == "_build_plaza":
		if snap0["world._hands"][0] != 0 or _clock_indices(place, w).size() != 2:
			why.append("unexpected clock layout")
		if w.extra_terrazas.size() != terraces0.size() + 1 or w.extra_terrazas.slice(0, terraces0.size()) != terraces0:
			why.append("unexpected terrace layout")
		ctx["shared"] = _plaza_resources(place)
	var recs := []
	for top in added:
		_rec(top, -1, recs, ctx)
	var vars := {}
	var refs := {}
	for p in place.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var nm: String = p["name"]
		if nm in SKIP_VARS:
			continue
		if m == "_build_masahorro" and nm == "vinas":
			continue # map segment references are rebound in finish_exterior
		if m == "_build_avenida_norte" and nm == "axis":
			continue # bind to the current map on read
		var v = place.get(nm)
		if m == "_build_ies" and nm == "_flags":
			v = v.map(func(flag): return _index_path(place, flag))
		elif m == "_build_plaza" and nm == "_toys":
			v = _toy_positions(place)
		elif m == "_build_plaza" and nm == "balcony_poles":
			continue # Typed node references are rebound after the balcony is reconstructed.
		if v is Node and (place as Node).is_ancestor_of(v):
			refs[nm] = _index_path(place, v)
		elif v is Object or _has_object(v):
			why.append("its var %s holds objects" % nm)
		else:
			vars[nm] = v
	var live := [0, 0]
	for top in added:
		_live(top, place, live)
	if live[0] > 0:
		why.append("%d signal connections" % live[0])
	if live[1] > 0:
		why.append("%d nodes with a script of their own" % live[1])
	for k in ctx["miss"]:
		why.append("%s x%d" % [k, int(ctx["miss"][k])])
	if not why.is_empty():
		_say(m, "built in %d ms, not kept: %s" % [dt / 1000, ", ".join(why)])
		return r
	var tails := {}
	for nm in (STREET_LISTS if strip != null else LISTS):
		tails[nm] = (w.get(nm) as Array).slice(int(n0[nm]))
	var data := {"script": (place.get_script() as Script).resource_path, "var": _field(m), "recs": recs, "res": ctx["res"],
		"place_top": added.find(place), "body_top": added.find(body) if body != null else -1, "vars": vars, "refs": refs,
		"outlines": MapData.outlines.slice(outlines0), "walks": MapData.sin_paso.slice(walks0), "before": before,
		"decks": MapData.decks.slice(0, n_decks) if before else MapData.decks.slice(decks0),
		"tails": tails, "seats": Asientos.list.slice(seats0), "solids": Obra.n_solids - solids0, "felled": int(place.get("felled")) if place.get("felled") != null else -1, "lazy": lazy}
	if m == "_build_plaza":
		data["clock"] = _clock_indices(place, w)
		data["poles"] = place.balcony_poles.map(func(pole): return pole.get_index())
		data["terrace"] = w.extra_terrazas.back()
	if not _valid_data(data):
		_say(m, "unsupported data: not kept")
		return r
	var raw := var_to_bytes(data)
	if raw.is_empty() or raw.size() > MAX_BYTES:
		_say(m, "data outside the pilot's size budget")
		return r
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	var head := {"v": VERSION, "key": ship_key() if _baking else key(), "step": m, "build_us": dt, "rs": raw.size(), "hash": hash(z), "fp": _fingerprint(added)}
	if not _publish(path, head, z):
		_say(m, "built in %d ms, not kept: %s could not be published" % [dt / 1000, path])
		return r
	if _baking:
		print("sitios-envio: %s written" % m)
	if _stream and strip == null:
		_capture(w, m, place, data, ctx["res_ids"])
	var far := 0
	for rc in recs:
		if (rc["s"] as Dictionary).has("metadata/far0"):
			far += 1
	_say(m, "built in %d ms and kept (%.1f MB, %d nodes, %d of them with a far range, by value %s, filled first %s, written in %d ms)" % [dt / 1000, z.size() / 1048576.0, recs.size(), far, str(ctx["by_value"]), str(lazy), (Time.get_ticks_usec() - t1) / 1000])
	return r

## Keep the last complete file until a replacement fits the reader's limits
## and is fully on disk. A failed write must never invalidate a usable site.
static func _publish(path: String, head: Dictionary, z: PackedByteArray) -> bool:
	var header := var_to_bytes(head)
	var expected := 8 + header.size() + z.size()
	if header.is_empty() or header.size() > MAX_HEADER or z.is_empty() or expected > MAX_BYTES:
		return false
	var tmp := ProjectSettings.globalize_path(path + ".%d.tmp" % OS.get_process_id())
	var out := FileAccess.open(tmp, FileAccess.WRITE)
	if out == null:
		return false
	# FileAccess.store_var writes the same size-prefixed representation.
	var whole := out.store_32(header.size()) and out.store_buffer(header) and out.store_32(z.size()) and out.store_buffer(z)
	out.flush()
	whole = whole and out.get_error() == OK and out.get_length() == expected
	out.close()
	if whole and DirAccess.rename_absolute(tmp, ProjectSettings.globalize_path(path)) == OK:
		return true
	DirAccess.remove_absolute(tmp)
	return false

static func _say(m: String, what: String) -> void:
	state[m] = what
	print("sitios: %s: %s" % [m, what])

## the world's, MapData's and the seats' lists and values as they stand: how many, and a hash of them
static func _snapshot(w: Node) -> Dictionary:
	var out := {}
	_snap(w, "world.", out)
	_snap(MapData, "MapData.", out)
	out["asientos.list"] = [Asientos.list.size(), hash(Asientos.list)]
	out["obra.n_solids"] = [Obra.n_solids, 0]
	out["obra._fin_mats"] = [Obra._fin_mats.size(), 0]
	out["world children"] = [w.get_child_count(), 0]
	var g := w.get_parent()
	if g != null and g.get("flowers") is Array:
		out["flowers"] = [g.flowers.size(), 0]
	return out

static func _snap(o: Object, pre: String, out: Dictionary) -> void:
	for p in o.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var v = o.get(p["name"])
		var t := typeof(v)
		if t == TYPE_ARRAY or t == TYPE_DICTIONARY or t >= TYPE_PACKED_BYTE_ARRAY:
			var k := pre + String(p["name"])
			# Hashing every vertex of the map twice per place makes the first boot
			# slower than the uncached build itself. Keep full scans for audits.
			out[k] = [v.size(), hash(v) if _audit or k in ALLOWED or k == "world.street_plots" else 0]
		elif t == TYPE_INT or t == TYPE_FLOAT or t == TYPE_BOOL or t == TYPE_STRING or t == TYPE_VECTOR2 or t == TYPE_VECTOR3 or t == TYPE_VECTOR2I:
			out[pre + String(p["name"])] = [0, hash(v)]

static func _index_path(root: Node, n: Node) -> Array:
	var out := []
	while n != root:
		out.push_front(n.get_index())
		n = n.get_parent()
	return out

static func _by_index(root: Node, at: Array) -> Node:
	var n := root
	for i in at:
		if not (i is int) or i < 0 or i >= n.get_child_count():
			return null
		n = n.get_child(int(i))
	return n

## The clock pivots, three flagpoles and seven playground meshes carry live links
## before the game starts. Children are spawned later by plaza._process.
static func _clock_indices(place: Node, w: Node) -> Array:
	if w._hands.size() != 1 or w._hands[0].size() != 2:
		return []
	var out := []
	for pivot in w._hands[0]:
		if not pivot is Node3D or pivot.get_parent() != place:
			return []
		out.append(pivot.get_index())
	return out

static func _toy_positions(place: Node) -> Dictionary:
	var toys: Dictionary = place._toys.duplicate(true)
	for id in toys:
		var n = toys[id]["node"]
		if not n is MeshInstance3D or n.get_parent() != place or n.get_child_count() != 0:
			return {}
		toys[id]["node"] = n.get_index()
	return toys

## Reuse the same Parts resources and the imported meshes. No embedded
## copies of the GLB's materials, textures or renderer-specific surface data.
static func _plaza_resources(place: Node) -> Dictionary:
	var shared := {}
	for kind in PLAZA_MESHES:
		shared[Parts.mesh(kind)] = ["part", kind]
	for color in Parts._mats:
		shared[Parts._mats[color]] = ["paint", color]
	for id in place._toys:
		var n = place._toys[id]["node"]
		if n is MeshInstance3D and n.mesh != null:
			shared[n.mesh] = ["toy", id]
	return shared

static func _play_meshes(place: Node) -> Dictionary:
	var out := {}
	if not ResourceLoader.exists(place.PLAY_SET):
		return out
	var scene := load(place.PLAY_SET) as PackedScene
	if scene == null:
		return out
	var kit := scene.instantiate()
	for id in PLAY_PIECES:
		var child := kit.get_node_or_null(id) as MeshInstance3D
		if child != null and child.mesh != null:
			out[id] = child.mesh
	kit.free()
	return out

static func _link_plaza(place: Node, data: Dictionary, meshes: Dictionary, hands: Array) -> bool:
	for id in PLAY_PIECES:
		var t: Dictionary = place._toys[id]
		var node := _by_index(place, [t["node"]]) as MeshInstance3D
		if node == null or node.mesh != meshes[id]:
			return false
		t["node"] = node
	for at in data["clock"]:
		var pivot := _by_index(place, [at]) as Node3D
		if pivot == null or pivot in hands or pivot.get_child_count() != 1 or not pivot.get_child(0) is MeshInstance3D:
			return false
		hands.append(pivot)
	for at in data["poles"]:
		var pole := _by_index(place, [at]) as Node3D
		if pole == null or pole in place.balcony_poles or pole.get_child_count() != 2:
			return false
		if not pole.get_child(0) is MeshInstance3D or not pole.get_child(1) is MeshInstance3D:
			return false
		place.balcony_poles.append(pole)
	return true

## signal connections, and nodes with a script of their own (not the place), under a node
static func _live(node: Node, place: Node, acc: Array) -> void:
	for s in node.get_signal_list():
		acc[0] += node.get_signal_connection_list(s["name"]).size()
	if node.get_script() != null and node != place:
		acc[1] += 1
	for c in node.get_children():
		_live(c, place, acc)

## a node, and under it its children, as records: [parent's index, class, name, plain settings, objects it holds]
static func _rec(node: Node, parent: int, recs: Array, ctx: Dictionary) -> void:
	var i := recs.size()
	var cls := node.get_class()
	var props := {}
	var objs := {}
	for p in node.get_property_list():
		var u := int(p["usage"])
		if not (u & PROPERTY_USAGE_STORAGE) or (u & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var nm: String = p["name"]
		if nm == "script":
			continue
		var v = node.get(nm)
		if v is Object:
			objs[nm] = _ref(v, ctx, "%s.%s" % [cls, nm])
			continue
		if v == null:
			continue
		if _has_object(v):
			_miss(ctx, "%s.%s (objects inside)" % [cls, nm])
			continue
		var dv = ClassDB.class_get_property_default_value(cls, nm)
		if typeof(dv) == typeof(v) and dv == v:
			continue
		props[nm] = v
	recs.append({"p": parent, "c": cls, "n": String(node.name), "s": props, "o": objs})
	for c in node.get_children():
		_rec(c, i, recs, ctx)

static func _ref(v: Object, ctx: Dictionary, what: String) -> Array:
	if v is SystemFont and ctx["place"].get_script().resource_path == "res://scripts/hostal.gd" and v.font_weight in [800, 900]:
		return ["hostal_font", v.font_weight]
	if ctx.has("shared") and ctx["shared"].has(v):
		return ctx["shared"][v]
	if v is Material:
		return _matref(v as Material, ctx)
	if v is Resource and (v as Resource).resource_path != "" and not (v as Resource).resource_path.contains("::"):
		return ["p", (v as Resource).resource_path]
	if v is Resource:
		return _by_value(v as Resource, ctx)
	_miss(ctx, "%s (%s)" % [what, v.get_class()])
	return ["x"]

## a resource with no file of its own (a mesh, a solid's shape, a multimesh, a material made on the spot): by what it is
## set to, into the file's list, once however many hold it
static func _by_value(v: Resource, ctx: Dictionary) -> Array:
	var id := v.get_instance_id()
	if not (ctx["res_ids"] as Dictionary).has(id):
		var rr := _res(v, ctx)
		ctx["res_ids"][id] = (ctx["res"] as Array).size()
		(ctx["res"] as Array).append(rr)
		var k := v.get_class()
		ctx["by_value"][k] = int(ctx["by_value"].get(k, 0)) + 1
	return ["r", int(ctx["res_ids"][id])]

static func _res(res: Resource, ctx: Dictionary) -> Dictionary:
	var cls := res.get_class()
	var props := {}
	var objs := {}
	var surf = null
	var surf_mats := []
	for p in res.get_property_list():
		var u := int(p["usage"])
		if not (u & PROPERTY_USAGE_STORAGE):
			continue
		var nm: String = p["name"]
		if nm == "script" or nm == "resource_path":
			continue
		var v = res.get(nm)
		if nm == "_surfaces" and res is ArrayMesh:
			surf = []
			for d in (v as Array):
				var s: Dictionary = (d as Dictionary).duplicate()
				var mref = null
				for k in s.keys():
					if s[k] is Object:
						if s[k] is Material:
							mref = _matref(s[k], ctx)
						else:
							_miss(ctx, "a mesh's surface %s" % k)
						s.erase(k)
				surf.append(s)
				surf_mats.append(mref)
			continue
		if v is Object:
			objs[nm] = _ref(v, ctx, "%s.%s" % [cls, nm])
			continue
		if v == null:
			continue
		if _has_object(v):
			_miss(ctx, "%s.%s (objects inside)" % [cls, nm])
			continue
		var dv = ClassDB.class_get_property_default_value(cls, nm)
		if typeof(dv) == typeof(v) and dv == v:
			continue
		props[nm] = v
	return {"c": cls, "s": props, "o": objs, "a": surf, "am": surf_mats}

## a material as the place has it: by its key (["k", key]), a merged colours' one by its finish and a key of the place
## with that finish (["f", finish, key]), one with a file by its path, any other by what it is set to
static func _matref(m: Material, ctx: Dictionary) -> Array:
	var place = ctx["place"]
	var mats: Dictionary = place.get("_mats")
	for k in mats:
		if is_same(mats[k], m):
			ctx["keys"][k] = true
			return ["k", k]
	if m is ShaderMaterial:
		# Never store shader source or accept a shader path from a writable cache.
		var site: String = place.get_script().resource_path.get_file().get_basename()
		if site == "plaza" and m.shader.code == place.RING_SHADER:
			return ["rings", m.get_shader_parameter("centre"), m.get_shader_parameter("r0"),
				m.get_shader_parameter("band"), m.get_shader_parameter("last"), m.get_shader_parameter("fade")]
		var tex = m.get_shader_parameter("tex")
		if FLAGS.has(site) and tex is Texture2D and tex.resource_path in FLAGS[site] and m.shader.code == (place.FLAG_SHADER if site == "ies" else place.SHADER):
			return ["flag", FLAGS[site].find(tex.resource_path)]
		_miss(ctx, "unknown shader material")
		return ["x"]
	for fin in Obra._fin_mats:
		if is_same(Obra._fin_mats[fin], m):
			for k in mats:
				if Obra._finish(mats[k]) == String(fin):
					ctx["fins"][fin] = true
					return ["f", fin, k]
			_miss(ctx, "a merged colour with no key of its finish")
			return ["x"]
	if m.resource_path != "" and not m.resource_path.contains("::"):
		return ["p", m.resource_path]
	return _by_value(m, ctx)

static func _has_object(v) -> bool:
	if v is Object:
		return true
	if v is Array:
		for e in v:
			if _has_object(e):
				return true
	elif v is Dictionary:
		for k in v:
			if _has_object(k) or _has_object(v[k]):
				return true
	return false

static func _miss(ctx: Dictionary, what: String) -> void:
	ctx["miss"][what] = int(ctx["miss"].get(what, 0)) + 1

# ---------------- reading it ----------------

static func _script_path(m: String) -> String:
	return "res://scripts/%s.gd" % _field(m)

## the place out of its file, into the world as it would have been built; false (and nothing touched) if it cannot be
static func _read(w: Node3D, m: String, path: String, shipped := false, strip: Node3D = null) -> bool:
	if not FileAccess.file_exists(path):
		state[m] = "built: nothing kept yet"
		return false
	var t0 := Time.get_ticks_usec()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		state[m] = "built: the kept one cannot be opened"
		return false
	var length := f.get_length()
	var header_size := f.get_32() if length >= 32 else 0
	if length > MAX_BYTES or header_size < 1 or header_size > MAX_HEADER or header_size + 8 >= length:
		_say(m, "bad file length: built again")
		return false
	var head = bytes_to_var(f.get_buffer(header_size))
	if not (head is Dictionary and head.get("v") is int and head.get("step") is String and head.get("key") is String):
		_say(m, "bad header: built again")
		return false
	if head["v"] != VERSION or head["step"] != m or head["key"] != (ship_key() if shipped else key()):
		f.close()
		_say(m, "different step, version or key: built again")
		return false
	var zs := f.get_32()
	if zs < 1 or zs != f.get_length() - f.get_position() or not (head.get("rs") is int and head["rs"] > 0 and head["rs"] <= MAX_BYTES):
		_say(m, "truncated file or invalid size: built again")
		return false
	var z := f.get_buffer(zs)
	f.close()
	if z.size() != zs or not (head.get("hash") is int and head.get("fp") is Dictionary and head.get("build_us") is int) or hash(z) != head["hash"]:
		_say(m, "damaged file: built again")
		return false
	var raw := z.decompress(int(head["rs"]), FileAccess.COMPRESSION_ZSTD)
	var data = bytes_to_var(raw) if raw.size() == int(head["rs"]) else null
	if not (data is Dictionary) or data.get("script") != _script_path(m) or data.get("var") != _field(m) or not _valid_data(data):
		_say(m, "the kept one could not be read: built again")
		return false
	var t_file := Time.get_ticks_usec() - t0
	var place: Node3D = load(_script_path(m)).new()
	place.set("W", w)
	var vars: Dictionary = data["vars"]
	if strip != null:
		if vars.get("parte") != strip.get("parte") or not vars.get("_street_paving") is int or int(vars["_street_paving"]) < 0 or not data["refs"].is_empty():
			place.free()
			return false
		place.set("_mats", strip.get("_mats").duplicate())
	for nm in vars:
		place.set(nm, vars[nm])
	if m == "_build_avenida_norte":
		place.call("bind_avenue")
	var ctx := {"place": place, "mats": {}, "res": [], "new_fins": {}, "ok": true}
	if m == "_build_plaza":
		ctx["toys"] = _play_meshes(place)
		if ctx["toys"].size() != PLAY_PIECES.size() or not w._hands.is_empty():
			place.free()
			return false
	for rr in data["res"]:
		(ctx["res"] as Array).append(_make_res(rr, ctx))
	var made := []
	var tops := []
	var place_top := int(data["place_top"])
	var ok := true
	for r in data["recs"]:
		var at_top := int(r["p"]) < 0
		var n: Node = place if at_top and tops.size() == place_top else ClassDB.instantiate(String(r["c"]))
		if n == null:
			ok = false
			break
		var s: Dictionary = r["s"]
		for nm in s:
			n.set(nm, s[nm])
		var o: Dictionary = r["o"]
		for nm in o:
			n.set(nm, _obj(o[nm], ctx))
		n.name = String(r["n"])
		if at_top:
			tops.append(n)
		else:
			(made[int(r["p"])] as Node).add_child(n)
		made.append(n)
	if not ok or not ctx["ok"] or place_top < 0 or place_top >= tops.size():
		_discard(place, tops)
		_say(m, "the kept one has a node that cannot be made: built again")
		return false
	var refs: Dictionary = data["refs"]
	for nm in refs:
		var child := _by_index(place, refs[nm])
		if child == null:
			_discard(place, tops)
			_say(m, "missing child: built again")
			return false
		place.set(nm, child)
	if int(data["body_top"]) >= 0:
		place.set("body", tops[int(data["body_top"])])
	if m == "_build_avenida_norte" and int(vars["_pavements"]) > place.get_child_count():
		_discard(place, tops)
		return false
	var hands := []
	if m == "_build_plaza" and not _link_plaza(place, data, ctx["toys"], hands):
		_discard(place, tops)
		_say(m, "incomplete playground, clock or flagpoles: built again")
		return false
	if m == "_build_ies":
		var flags := []
		for at in vars["_flags"]:
			var flag := _by_index(place, at)
			if not flag is MeshInstance3D or not flag.material_override is ShaderMaterial:
				_discard(place, tops)
				return false
			flags.append(flag)
		place.set("_flags", flags)
	if shipped:
		for top in tops:
			Parts.retune(top)
	# Stage the whole graph. No tree, seat, solid or outline has been published yet.
	var fp := _fingerprint(tops)
	if fp != head["fp"]:
		_discard(place, tops)
		_say(m, "fingerprint mismatch: built again")
		return false
	if strip != null and (int(vars["_street_paving"]) > place.get_child_count() or strip.get_child_count() != 0 or strip.get("body") != null or place.transform != strip.transform):
		_discard(place, tops)
		return false
	var to_clear := PackedInt32Array()
	if m == "_build_paseo":
		to_clear = place.call("trees_to_clear")
		if to_clear.size() != data["felled"]:
			_discard(place, tops)
			_say(m, "different trees: built again")
			return false
	var t_make := Time.get_ticks_usec() - t0 - t_file
	Obra._fin_mats.merge(ctx["new_fins"])
	if strip != null:
		# Keep the node already registered by build_part. Publish only once
		# the staged resources, geometry and body have all passed validation.
		for nm in vars:
			strip.set(nm, vars[nm])
		strip.set("_mats", place.get("_mats"))
		strip.set("body", place.get("body"))
		for child in place.get_children():
			place.remove_child(child)
			strip.add_child(child)
		tops.erase(place)
		made[made.find(place)] = strip # the floor pass below still traverses this array
		place.free()
		place = strip
	for n in tops:                       # (into the world in the order the build put them there)
		w.add_child(n)
	if shipped and MapData.floor_origin:
		# Only after all validation and attachment. The local arrays in data
		# are exactly the ones given to _make_res; keep no references to them.
		var recs: Array = data["recs"]
		for i in made.size():
			var mi := made[i] as MeshInstance3D
			if mi == null or not mi.mesh is ArrayMesh:
				continue
			var ref = recs[i]["o"].get("mesh")
			if not (ref is Array) or ref.size() != 2 or ref[0] != "r":
				continue
			var index := int(ref[1])
			if ctx["res"][index] != mi.mesh:
				continue
			var packed = data["res"][index]["a"]
			if packed is Array and packed.size() == 1 and packed[0] is Dictionary:
				MapData.offer_floor(mi, packed[0])
	if strip == null:
		w.set(_field(m), place)
	if m == "_build_plaza":
		w._hands = [hands]
		w.extra_terrazas.append(data["terrace"])
	var tails: Dictionary = data["tails"]
	for nm in (STREET_LISTS if strip != null else LISTS):
		(w.get(nm) as Array).append_array(tails[nm])
	Asientos.list.append_array(data["seats"])
	for poly in data["walks"]:
		MapData.keep_walk_clear(poly)
	Obra.n_solids += int(data["solids"])
	for pts in data["outlines"]:
		MapData.outlines.append(pts)
		if not MapData._wall_grid.is_empty():
			for i in range(pts.size()):
				var a: Vector2 = pts[i]
				var b: Vector2 = pts[(i + 1) % pts.size()]
				MapData._grid_add(MapData._wall_grid, a.min(b), a.max(b), [a, b])
	if data["before"]:
		MapData.decks = data["decks"] + MapData.decks
	elif m == "_build_cementerio" and is_same(MapData.decks, MapData._deck_list):
		# Publish only after validating the complete place, in the same order as a build.
		MapData.decks = MapData.decks + data["decks"]
	else:
		MapData.decks.append_array(data["decks"])
	for k in data.get("lazy", []):
		if String(k) == "MapData._wall_grid" and MapData._wall_grid.is_empty():
			MapData.room_at(Vector2.ZERO)
		elif String(k) == "MapData._seg_index" and MapData._seg_index.is_empty():
			MapData.nearest_road(Vector2.ZERO)
	for i in to_clear:
		w.fell_tree(i)
	if _stream and strip == null:
		var ids := {}
		for i in ctx["res"].size():
			var mesh = ctx["res"][i]
			if mesh is ArrayMesh:
				ids[mesh.get_instance_id()] = i
		_capture(w, m, place, data, ids)
	_say(m, "read in %d ms (file %d, nodes and meshes %d) against built %d ms; the same as kept: yes" % [(Time.get_ticks_usec() - t0) / 1000,
		t_file / 1000, t_make / 1000, int(head["build_us"]) / 1000])
	return true

## Only after validation and publication. Reuse the serialized arrays instead
## of reading meshes back from the graphics card or adding a second disk cache.
static func _capture(w: Node3D, step: String, place: Node3D, data: Dictionary, ids: Dictionary) -> void:
	if step == "_build_plaza" or PC_EXTERIORS.has(step) or MOBILE_ONLY.has(step) or not place.is_inside_tree():
		return
	var manager = w.get("sitios_visuales")
	if manager == null:
		manager = preload("res://scripts/sitios_visuales.gd").new()
		w.set("sitios_visuales", manager)
	manager.capture(step, place, data, ids)

static func _discard(place: Node, tops: Array) -> void:
	if not tops.has(place):
		place.free()
	for n in tops:
		n.free()

const NODE_KINDS := ["Node3D", "StaticBody3D", "CollisionShape3D", "MeshInstance3D", "Label3D", "Sprite3D", "OccluderInstance3D"]
const RES_KINDS := ["ArrayMesh", "BoxMesh", "SphereMesh", "CylinderMesh", "QuadMesh", "StandardMaterial3D",
	"BoxShape3D", "CylinderShape3D", "ConvexPolygonShape3D", "ConcavePolygonShape3D", "SphereShape3D", "ArrayOccluder3D"]

# The payload is local and writable. Reject stale or incomplete per-place inputs
# before constructing any node or touching the world lists.
static func _empty_array(fields: Dictionary, key: String) -> bool:
	return fields.get(key) is Array and fields[key].is_empty()

static func _valid_exterior(name: String, fields: Dictionary) -> bool:
	if not (fields.get("level") is float and is_finite(fields["level"])):
		return false
	if name in PC_SHOPS:
		if fields.get("dentro") != null or fields.get("maniqui") != null or fields.get("semaforo") != null:
			return false
		if fields.get("_shut") != null or fields.get("_open") != null or not _empty_array(fields, "_lights"):
			return false
		var normals: Array = {"maxiprecio": ["_na", "_nm", "_ng"], "pisacastana": ["_na", "_nw"],
			"optica": ["_nf"], "tetoqa": ["_ns", "_nc", "_ne"]}[name]
		for key in normals:
			if not fields.get(key) is Vector2 or not (fields[key] as Vector2).is_finite():
				return false
		if name == "tetoqa":
			if not _empty_array(fields, "dummies") or not fields.get("_slots") is Array:
				return false
			for slot in fields["_slots"]:
				if not slot is Array or slot.size() != 4 or not slot.all(func(x): return x is float and is_finite(x)):
					return false
		return true
	if name == "camponuevo":
		if fields.get("dentro") != null or fields.get("camino") != null or not fields.get("plano") is bool or fields["plano"]:
			return false
		if not fields.get("_pc_collect") is bool or fields["_pc_collect"] or not _empty_array(fields, "_lights") or not fields.get("door") is Vector2:
			return false
		var spots = fields.get("_pc_spots")
		if not spots is Array or spots.size() != 4 or not fields.get("towers") is int or fields["towers"] != 4:
			return false
		for i in spots.size():
			var spot = spots[i]
			if not spot is Array or spot.size() != 2 or not spot[0] is int or spot[0] != i:
				return false
			if not spot[1] is Transform3D or not (spot[1] as Transform3D).is_finite():
				return false
		return true
	if name != "cementerio" or not _empty_array(fields, "saffron") or not _empty_array(fields, "_white"):
		return false
	if fields.get("_glow_mi") != null or fields.get("_glow_mat") != null or fields.get("_white_mm") != null:
		return false
	for key in ["_candle_at", "_vases", "trees_put"]:
		if not fields.get(key) is Array or fields[key].is_empty():
			return false
	for point in fields["_candle_at"]:
		if not point is Vector3 or not point.is_finite():
			return false
	for tree in fields["trees_put"]:
		if not tree is Array or tree.size() != 5 or not tree[2] is int or tree[2] not in [0, 1, 2]:
			return false
		for i in [0, 1, 3, 4]:
			if not tree[i] is float or not is_finite(tree[i]):
				return false
	var mm = fields.get("_mm")
	if not mm is Dictionary or mm.size() != 12:
		return false
	for kind in ["base", "top", "stone", "book", "cross_v", "cross_h", "vase", "flower", "candle", "wax", "rip", "dep"]:
		if not mm.get(kind) is Array or mm[kind].size() != 4:
			return false
		for quarter in mm[kind]:
			if not quarter is Array:
				return false
			for piece in quarter:
				if not piece is Array or piece.size() != 2 or not piece[0] is Transform3D or not piece[1] is Color:
					return false
	for v in fields["_vases"]:
		if not v is Array or v.size() != 4 or not v[0] is Vector2 or not v[1] is float:
			return false
		if not v[2] is int or v[2] != 3 or not v[3] is int or v[3] < 0 or v[3] >= mm["flower"][3].size():
			return false
	return true


## These arrays are consumed immediately after publication by the fountains,
## the accessible toilets, pavement registration and tree placement.
static func _valid_mobile_shell(name: String, fields: Dictionary) -> bool:
	if name == "avenida_norte":
		if fields.has("axis") or not _empty_array(fields, "masts"):
			return false
		if not fields.get("_pavements") is int or fields["_pavements"] <= 0:
			return false
		if not fields.get("trees_put") is Array or not fields.get("shrubs") is Array:
			return false
		for tree in fields["trees_put"]:
			if not tree is Array or tree.size() != 5 or not tree.all(func(x): return (x is int or x is float) and is_finite(x)):
				return false
		return true
	if not fields.get("_wc_door") is Vector2 or not fields["_wc_door"].is_finite() or fields.get("aseos") != null:
		return false
	if fields.get("jets") != 0 or not fields.get("frame_grid") is Dictionary or fields["frame_grid"].is_empty():
		return false
	for key in ["_jets", "_water_sheets", "_tags", "terraces"]:
		if not fields.get(key) is Array or fields[key].is_empty():
			return false
	for jet in fields["_jets"]:
		if not jet is Array or jet.size() != 3 or not jet[0] is Vector3 or not jet[0].is_finite():
			return false
		if not jet.slice(1).all(func(x): return x is float and is_finite(x)):
			return false
	for sheet in fields["_water_sheets"]:
		if not sheet is Array or sheet.size() != 5 or not sheet[0] is Vector2 or not sheet[4] is Vector2:
			return false
		if not sheet[0].is_finite() or not sheet[4].is_finite() or not sheet.slice(1, 4).all(func(x): return x is float and is_finite(x)):
			return false
	return true

## Validate indices and dependencies before ClassDB sees any type from a writable file.
static func _valid_data(data: Dictionary) -> bool:
	for k in ["recs", "res", "seats", "decks", "outlines", "walks", "lazy"]:
		if not (data.get(k) is Array):
			return false
	for k in ["vars", "refs", "tails"]:
		if not (data.get(k) is Dictionary):
			return false
	for k in ["place_top", "body_top", "solids", "felled"]:
		if not (data.get(k) is int):
			return false
	if not (data.get("before") is bool) or data["solids"] < 0:
		return false
	for nm in (STREET_LISTS if data.get("var") in STREETS else LISTS):
		if not (data["tails"].get(nm) is Array):
			return false
	if data.get("var") in STREETS and not data["refs"].is_empty():
		return false
	if data.get("var") in MOBILE_ONLY.values():
		if not data["refs"].is_empty() or not _valid_mobile_shell(data["var"], data["vars"]):
			return false
	if data.get("var") in PC_EXTERIORS.values():
		if not data["refs"].is_empty() or not _valid_exterior(data["var"], data["vars"]):
			return false
	if data.get("var") == "cementerio":
		var deck_count = data["vars"].get("decks")
		if data["before"] or not (deck_count is int) or deck_count <= 0 or deck_count != data["decks"].size():
			return false
	if data.get("var") == "hostal":
		if not (data["vars"].get("kerbs") is PackedFloat64Array) or data["vars"].get("fits") != true:
			return false
	if data.get("var") in ["masahorro", "mercamona"]:
		if data["vars"].get("tienda") != null or not (data["vars"].get("door") is Vector2):
			return false
		if data["vars"].has("vinas") or not (data["vars"].get("parked", []) is Array) or not data["vars"].get("parked", []).is_empty():
			return false
	if data.get("var") == "ies":
		var flags = data["vars"].get("_flags")
		if not (flags is Array) or flags.size() != FLAGS["ies"].size() or not flags.all(func(at): return at is Array):
			return false
	if data.get("var") == "plaza":
		if data["vars"].has("balcony_poles") or data["refs"].has("balcony_poles"):
			return false
		var poles = data.get("poles")
		if not poles is Array or poles.size() != 3 or not poles.all(func(i): return i is int and i >= 0):
			return false
		if not data.get("clock") is Array or data["clock"].size() != 2 or not data["clock"].all(func(i): return i is int):
			return false
		var terrace = data.get("terrace")
		if not terrace is Array or terrace.size() != 3 or not terrace[0] is Vector2 or not terrace[1] is Vector2:
			return false
		if not terrace[2] is Dictionary or not terrace[2].get("props") is Array or not terrace[2].get("gente") is Array:
			return false
		var toys = data["vars"].get("_toys")
		if not toys is Dictionary or toys.size() != PLAY_PIECES.size():
			return false
		for key in PLAY_PIECES:
			var t = toys.get(key)
			if not t is Dictionary or not t.get("node") is int or not t.get("front") is Vector2 or not t.get("at") is Vector2:
				return false
	for ring in data["outlines"] + data["walks"]:
		if not (ring is PackedVector2Array):
			return false
	for nm in data["refs"]:
		if not (data["refs"][nm] is Array) or nm in SKIP_VARS or nm == "script":
			return false
	for nm in data["vars"]:
		if nm in SKIP_VARS or nm == "script":
			return false
	var available := 0
	for rr in data["res"]:
		if not (rr is Dictionary) or rr.get("c") not in RES_KINDS or not _valid_record(rr, available):
			return false
		if not (rr.get("am") is Array) or not rr.has("a"):
			return false
		if rr["a"] != null and (not (rr["a"] is Array) or rr["a"].size() != rr["am"].size()):
			return false
		for ref in rr["am"]:
			if ref != null and not _valid_ref(ref, available):
				return false
		available += 1
	var tops := []
	var i := 0
	for r in data["recs"]:
		if not (r is Dictionary) or r.get("c") not in NODE_KINDS or not _valid_record(r, available):
			return false
		if not (r.get("n") is String and r.get("p") is int) or r["p"] < -1 or r["p"] >= i:
			return false
		if r["p"] == -1:
			tops.append(r["c"])
		i += 1
	var p: int = data["place_top"]
	var b: int = data["body_top"]
	return p >= 0 and p < tops.size() and tops[p] == "Node3D" and (b == -1 or (b >= 0 and b < tops.size() and tops[b] == "StaticBody3D"))

static func _valid_record(r: Dictionary, available: int) -> bool:
	if not (r.get("s") is Dictionary and r.get("o") is Dictionary) or r["s"].has("script") or r["o"].has("script"):
		return false
	for ref in r["o"].values():
		if not _valid_ref(ref, available):
			return false
	return true

static func _valid_ref(ref, available: int) -> bool:
	if not (ref is Array) or ref.size() < 2:
		return false
	match ref[0]:
		"hostal_font":
			return ref.size() == 2 and ref[1] is int and ref[1] in [800, 900]
		"toy":
			return ref[1] in PLAY_PIECES
		"part":
			return ref[1] in PLAZA_MESHES
		"paint":
			return ref[1] is int and ref[1] >= 0 and ref[1] <= 0xffffff
		"rings":
			return ref.size() == 6 and ref[1] is Vector2 and ref.slice(2).all(func(x): return x is float and is_finite(x))
		"flag":
			return ref.size() == 2 and ref[1] is int and ref[1] >= 0 and ref[1] < 3
		"k":
			return ref[1] is String or ref[1] is int
		"f":
			return ref.size() == 3 and ref[1] is String and (ref[2] is String or ref[2] is int)
		"r":
			return ref[1] is int and ref[1] >= 0 and ref[1] < available
		"p":
			return ref[1] is String and ref[1].begins_with("res://assets/") and not ref[1].contains("..") and ref[1].get_extension() in ["png", "jpg", "webp"]
	return false

static func _make_res(rr: Dictionary, ctx: Dictionary) -> Resource:
	var res: Resource = ClassDB.instantiate(String(rr["c"]))
	var s: Dictionary = rr["s"]
	for nm in s:
		res.set(nm, s[nm])
	if rr["a"] != null and res is ArrayMesh:
		res.set("_surfaces", rr["a"])
		var am: Array = rr["am"]
		for i in am.size():
			if am[i] != null:
				(res as ArrayMesh).surface_set_material(i, _obj(am[i], ctx))
	var o: Dictionary = rr["o"]                         # (after the surfaces: a mesh has nothing to hang its shadow mesh on before)
	for nm in o:
		res.set(nm, _obj(o[nm], ctx))
	return res

static func _obj(ref: Array, ctx: Dictionary):
	match String(ref[0]):
		"hostal_font":
			if ctx["place"].get_script().resource_path != "res://scripts/hostal.gd":
				ctx["ok"] = false
				return null
			return ctx["place"].sign_font(ref[1])
		"toy", "part", "paint", "rings":
			if not ctx.has("toys"):
				ctx["ok"] = false
				return null
			match String(ref[0]):
				"toy": return ctx["toys"][ref[1]]
				"part": return Parts.mesh(ref[1])
				"paint": return Parts.mat(ref[1])
				"rings": return ctx["place"].ring_material(ref[1], ref[2], ref[3], ref[4], ref[5])
		"flag":
			var place = ctx["place"]
			var site: String = place.get_script().resource_path.get_file().get_basename()
			if not FLAGS.has(site) or int(ref[1]) >= FLAGS[site].size():
				ctx["ok"] = false
				return null
			var shader := Shader.new()
			shader.code = place.FLAG_SHADER if site == "ies" else place.SHADER
			var material := ShaderMaterial.new()
			material.shader = shader
			var tex = load(FLAGS[site][ref[1]])
			if tex == null:
				ctx["ok"] = false
			material.set_shader_parameter("tex", tex)
			return material
		"k", "f":
			return _mat(ref, ctx)
		"r":
			return (ctx["res"] as Array)[int(ref[1])]
		"p":
			var resource = load(String(ref[1]))
			if resource == null:
				ctx["ok"] = false
			return resource
	return null

## a material from its key, made by the place's own _material() as its build would (its _mats fill as they would), or a
## merged colours' one: the town's, or made from a key of its finish as obra.gd makes it, and the town's from then on
static func _mat(ref: Array, ctx: Dictionary) -> Material:
	var id := str(ref)
	if (ctx["mats"] as Dictionary).has(id):
		return ctx["mats"][id]
	var place = ctx["place"]
	var out: Material = null
	if String(ref[0]) == "k":
		out = place._material(ref[1])
	elif Obra._fin_mats.has(ref[1]):
		out = Obra._fin_mats[ref[1]]
	elif ctx["new_fins"].has(ref[1]):
		out = ctx["new_fins"][ref[1]]
	else:
		var mm := (place._material(ref[2]) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mm.albedo_color = Color.WHITE
		mm.vertex_color_use_as_albedo = true
		mm.vertex_color_is_srgb = true
		ctx["new_fins"][ref[1]] = mm
		out = mm
	ctx["mats"][id] = out
	return out

# ---------------- the same? ----------------

## how many nodes of each kind, corners, solid shapes, meshes drawn with a material, multimeshes' instances, metas, and
## where the meshes stand on the whole (to 10 cm)
static func _fingerprint(tops: Array) -> Dictionary:
	var acc := {"kinds": {}, "corners": 0, "shapes": 0, "geometry": 0, "mid": Vector3.ZERO, "meshes": 0, "with material": 0, "instances": 0, "far": 0, "simple": 0, "layout": 0}
	for n in tops:
		_fp_walk(n, acc, Transform3D.IDENTITY)
	acc["mid"] = (acc["mid"] as Vector3).snapped(Vector3(0.1, 0.1, 0.1))
	return acc

static func _fp_walk(n: Node, acc: Dictionary, parent: Transform3D) -> void:
	var k := n.get_class()
	var xf := parent * (n as Node3D).transform if n is Node3D else parent
	acc["layout"] = hash([acc["layout"], k, xf, n.get_meta("far0", 0.0)])
	acc["kinds"][k] = int(acc["kinds"].get(k, 0)) + 1
	if n.has_meta("far0"):
		acc["far"] += 1
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi := n as MeshInstance3D
		if mi.mesh is ArrayMesh:
			for i in mi.mesh.get_surface_count():
				acc["corners"] += (mi.mesh as ArrayMesh).surface_get_array_len(i)
		else:
			acc["simple"] += 1
		acc["mid"] += xf * mi.mesh.get_aabb().get_center()
		acc["meshes"] += 1
	if n is CollisionShape3D and (n as CollisionShape3D).shape != null:
		acc["shapes"] += 1
		acc["geometry"] = hash([acc["geometry"], n.disabled, _settings(n.shape)])
	if n is GeometryInstance3D and ((n as GeometryInstance3D).material_override != null or (n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).mesh.get_surface_count() > 0 and (n as MeshInstance3D).get_active_material(0) != null)):
		acc["with material"] += 1
	if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		acc["instances"] += (n as MultiMeshInstance3D).multimesh.instance_count
	for c in n.get_children():
		_fp_walk(c, acc, xf)
