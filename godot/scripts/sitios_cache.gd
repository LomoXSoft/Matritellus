extends RefCounted
## The places kept made (Optimización, Z1 of guion/plan_zonas.md; the user, 14 Dec 2026: «Sí, con el Paseo», after the
## measure of sitios_medida.gd). With --sitios-cache a place built by hand is built once and kept in user://sitios/:
## - its node and its solids' body, with every node under them as they were set, its meshes as the graphics card has
##   them, its solids' shapes;
## - its materials by the key the place gives them, made again on reading by the place's own _material() (so they are
##   shared as always; the merged colours' ones by their finish, obra.gd's _fin_mats);
## - what it set its own vars to (its own nodes by where they hang under it);
## - what it added at the end of the world's lists: lamps, props, seats; and how many solids it gave the physics.
## The next boot with the same key reads it instead of building it: a real place of the same script, its vars, its nodes
## and its solids, into the world in the same order, its lists put back, the map's trees in it felled again by its own
## _clear_map_trees(). A place that touched anything else of the world, MapData or the seats while it was built is not
## kept (it says what); a file that cannot be read or is of another key is built over.
## Only the Paseo del Cristo for now (PLACES). Nothing changes without the flag: world.gd does not even load this.

const DIR := "user://sitios"
const VERSION := 1
const PLACES := {"_build_paseo": "paseo"}      # the world's step -> the world's var that holds its place
const LISTS := ["lamp_spots", "extra_props"]    # the world's lists a place may add to, at their end
const ALLOWED := ["world.lamp_spots", "world.extra_props", "world.tree_info", "asientos.list", "obra.n_solids", "obra._fin_mats", "obra._fin", "world children"]
const SKIP_VARS := ["W", "_mats", "body", "_tools"]
## what a place's build may fill that is only derived from the map, the first time someone asks for it: if it was empty
## before the place and full after, the reading fills it at the same point too (otherwise whoever asked next would fill
## it later, from more of the town: MapData.room_at's walls are the outlines there are when it is first asked)
const LAZY := ["MapData._wall_grid"]
const KEY_SCRIPTS := ["paseo", "obra", "parts", "texturas", "chara", "cristoprado", "world", "map_data", "asientos", "lotes", "sitios_cache"]
const Obra = preload("res://scripts/obra.gd")
const Asientos = preload("res://scripts/asientos.gd")
const Lotes = preload("res://scripts/lotes.gd")
const Parts = preload("res://scripts/parts.gd")

static var state := {}                  # step -> what happened to it this boot ("read in 20 ms", "built and kept", "built: ...")
static var _key_s := ""
static var _said := false

static func wrap(w: Node3D, l: Array) -> Array:
	if not _said:                       # (the game asks the world for its steps once for each step)
		_said = true
		DirAccess.make_dir_recursive_absolute(DIR)
	var out := []
	for st in l:
		var f: Callable = st[1]
		var m := String(f.get_method())
		if not PLACES.has(m):
			out.append(st)
			continue
		out.append([st[0], func():
			if Obra.no_write:
				return await f.call()
			var path := "%s/%s.bin" % [DIR, m]
			if _read(w, m, path):
				return null
			return await _build_keep(w, m, path, f)])
	return out

## what the kept places are made from: the houses' cache's key (the map, the version, the textures chosen...), the
## scripts that build them, how far things are drawn, the flags that change how places are built. In the editor every
## script by its date (scripts change under our feet there); in a package the compiled ones of KEY_SCRIPTS.
static func key() -> String:
	if _key_s != "":
		return _key_s
	var args := OS.get_cmdline_user_args()
	var parts: Array = [str(VERSION), Lotes.cache_key(), str(Parts.draw), str(Parts.detail), MapData.town]
	for a in ["--colores-sueltos", "--cajas-viejas", "--todo"]:
		parts.append(a if args.has(a) else "")
	if OS.has_feature("editor"):
		for fn in DirAccess.get_files_at("res://scripts"):
			if fn.ends_with(".gd"):
				parts.append("%s:%d" % [fn, FileAccess.get_modified_time("res://scripts/" + fn)])
	else:
		for s in KEY_SCRIPTS:
			var p := "res://scripts/%s.gd" % s
			parts.append(FileAccess.get_md5(p) + FileAccess.get_md5(p + "c"))
	_key_s = "|".join(parts).md5_text()
	return _key_s

# ---------------- building it, and keeping it ----------------

static func _build_keep(w: Node3D, m: String, path: String, f: Callable):
	var kids := {}
	for c in w.get_children():
		kids[c.get_instance_id()] = true
	var snap0 := _snapshot(w)
	var n0 := {}
	for nm in LISTS:
		n0[nm] = (w.get(nm) as Array).size()
	var seats0 := Asientos.list.size()
	var solids0 := Obra.n_solids
	var t0 := Time.get_ticks_usec()
	var r = await f.call()
	var dt := Time.get_ticks_usec() - t0
	var place = w.get(String(PLACES[m]))
	if place == null:
		_say(m, "built in %d ms: no place came of it" % (dt / 1000))
		return r
	var added := []
	for c in w.get_children():
		if not kids.has(c.get_instance_id()):
			added.append(c)
	var t1 := Time.get_ticks_usec()
	var why := PackedStringArray()
	var lazy := []
	var snap1 := _snapshot(w)
	for k in snap1:
		if not snap0.has(k) or snap0[k] != snap1[k]:
			if k in LAZY and snap0.has(k) and int(snap0[k][0]) == 0:
				lazy.append(k)
			elif not (k in ALLOWED):
				why.append(k)
	for nm in LISTS:                     # (only added to, at the end)
		var a: Array = w.get(nm)
		if a.size() < int(n0[nm]) or hash(a.slice(0, int(n0[nm]))) != int(snap0["world." + nm][1]):
			why.append(nm + " changed before its end")
	if Asientos.list.size() < seats0 or hash(Asientos.list.slice(0, seats0)) != int(snap0["asientos.list"][1]):
		why.append("the seats changed before their end")
	if not added.has(place):
		why.append("the place is not a child of the world")
	var body = place.get("body")
	if body != null and not added.has(body):
		why.append("its body is not a child of the world")
	var ctx := {"place": place, "miss": {}, "res": [], "res_ids": {}, "keys": {}, "fins": {}, "by_value": {}}
	var recs := []
	var tops := []
	for top in added:
		tops.append(recs.size())
		_rec(top, -1, recs, ctx)
	var vars := {}
	var refs := {}
	for p in place.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var nm: String = p["name"]
		if nm in SKIP_VARS:
			continue
		var v = place.get(nm)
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
	for nm in LISTS:
		tails[nm] = (w.get(nm) as Array).slice(int(n0[nm]))
	var data := {"script": (place.get_script() as Script).resource_path, "var": String(PLACES[m]), "recs": recs, "res": ctx["res"],
		"tops": tops, "place_top": added.find(place), "body_top": added.find(body) if body != null else -1, "vars": vars, "refs": refs,
		"tails": tails, "seats": Asientos.list.slice(seats0), "solids": Obra.n_solids - solids0, "felled": int(place.get("felled")) if place.get("felled") != null else -1, "lazy": lazy}
	var raw := var_to_bytes(data)
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	var out := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if out == null:
		_say(m, "built in %d ms, not kept: %s cannot be written" % [dt / 1000, path])
		return r
	out.store_var({"v": VERSION, "key": key(), "step": m, "build_us": dt, "rs": raw.size(), "fp": _fingerprint(added)})
	out.store_32(z.size())
	out.store_buffer(z)
	out.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))
	var far := 0
	for rc in recs:
		if (rc["s"] as Dictionary).has("metadata/far0"):
			far += 1
	_say(m, "built in %d ms and kept (%.1f MB, %d nodes, %d of them with a far range, by value %s, filled first %s, written in %d ms)" % [dt / 1000, z.size() / 1048576.0, recs.size(), far, str(ctx["by_value"]), str(lazy), (Time.get_ticks_usec() - t1) / 1000])
	return r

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
	return out

static func _snap(o: Object, pre: String, out: Dictionary) -> void:
	for p in o.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var v = o.get(p["name"])
		var t := typeof(v)
		if t == TYPE_ARRAY or t == TYPE_DICTIONARY or t >= TYPE_PACKED_BYTE_ARRAY:
			out[pre + String(p["name"])] = [v.size(), hash(v)]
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
		n = n.get_child(int(i))
	return n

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

## the place out of its file, into the world as it would have been built; false (and nothing touched) if it cannot be
static func _read(w: Node3D, m: String, path: String) -> bool:
	if not FileAccess.file_exists(path):
		state[m] = "built: nothing kept yet"
		return false
	var t0 := Time.get_ticks_usec()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		state[m] = "built: the kept one cannot be opened"
		return false
	var head = f.get_var()
	if not (head is Dictionary) or int(head.get("v", 0)) != VERSION or String(head.get("key", "")) != key():
		f.close()
		_say(m, "the kept one is of another version or key: built again")
		return false
	var z := f.get_buffer(f.get_32())
	f.close()
	var raw := z.decompress(int(head["rs"]), FileAccess.COMPRESSION_ZSTD)
	var data = bytes_to_var(raw) if raw.size() == int(head["rs"]) else null
	if not (data is Dictionary) or not (data as Dictionary).has("recs"):
		_say(m, "the kept one could not be read: built again")
		return false
	var t_file := Time.get_ticks_usec() - t0
	var place: Node3D = load(String(data["script"])).new()
	place.set("W", w)
	var vars: Dictionary = data["vars"]
	for nm in vars:
		place.set(nm, vars[nm])
	var ctx := {"place": place, "mats": {}, "res": []}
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
	if not ok or place_top < 0 or place_top >= tops.size():
		for n in tops:
			n.free()
		if not tops.has(place):
			place.free()
		_say(m, "the kept one has a node that cannot be made: built again")
		return false
	var refs: Dictionary = data["refs"]
	for nm in refs:
		place.set(nm, _by_index(place, refs[nm]))
	if int(data["body_top"]) >= 0:
		place.set("body", tops[int(data["body_top"])])
	var t_make := Time.get_ticks_usec() - t0 - t_file
	for n in tops:                       # (into the world in the order the build put them there)
		w.add_child(n)
	w.set(String(data["var"]), place)
	var tails: Dictionary = data["tails"]
	for nm in tails:
		(w.get(nm) as Array).append_array(tails[nm])
	Asientos.list.append_array(data["seats"])
	Obra.n_solids += int(data["solids"])
	for k in data.get("lazy", []):
		if String(k) == "MapData._wall_grid" and MapData._wall_grid.is_empty():
			MapData.room_at(Vector2.ZERO)
	var trees := ""
	if place.has_method("_clear_map_trees"):
		place.set("felled", 0)
		place.call("_clear_map_trees")
		if int(place.get("felled")) != int(data["felled"]):
			trees = ", felled %d of the map's trees where the build felled %d" % [int(place.get("felled")), int(data["felled"])]
	var fp := _fingerprint(tops)
	var same: bool = fp == head["fp"]
	_say(m, "read in %d ms (file %d, nodes and meshes %d) against built %d ms; the same as kept: %s%s" % [(Time.get_ticks_usec() - t0) / 1000,
		t_file / 1000, t_make / 1000, int(head["build_us"]) / 1000, "yes" if same else "NO (%s)" % _fp_diff(fp, head["fp"]), trees])
	return true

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
		"k", "f":
			return _mat(ref, ctx)
		"r":
			return (ctx["res"] as Array)[int(ref[1])]
		"p":
			return load(String(ref[1]))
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
	else:
		var mm := (place._material(ref[2]) as StandardMaterial3D).duplicate() as StandardMaterial3D
		mm.albedo_color = Color.WHITE
		mm.vertex_color_use_as_albedo = true
		mm.vertex_color_is_srgb = true
		Obra._fin_mats[ref[1]] = mm
		out = mm
	ctx["mats"][id] = out
	return out

# ---------------- the same? ----------------

## how many nodes of each kind, corners, solid shapes, meshes drawn with a material, multimeshes' instances, metas, and
## where the meshes stand on the whole (to 10 cm)
static func _fingerprint(tops: Array) -> Dictionary:
	var acc := {"kinds": {}, "corners": 0, "shapes": 0, "mid": Vector3.ZERO, "meshes": 0, "with material": 0, "instances": 0, "far": 0, "simple": 0}
	for n in tops:
		_fp_walk(n, acc)
	acc["mid"] = (acc["mid"] as Vector3).snapped(Vector3(0.1, 0.1, 0.1))
	return acc

static func _fp_walk(n: Node, acc: Dictionary) -> void:
	var k := n.get_class()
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
		acc["mid"] += mi.global_transform * mi.mesh.get_aabb().get_center()
		acc["meshes"] += 1
	if n is CollisionShape3D and (n as CollisionShape3D).shape != null:
		acc["shapes"] += 1
	if n is GeometryInstance3D and ((n as GeometryInstance3D).material_override != null or (n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).mesh.get_surface_count() > 0 and (n as MeshInstance3D).get_active_material(0) != null)):
		acc["with material"] += 1
	if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		acc["instances"] += (n as MultiMeshInstance3D).multimesh.instance_count
	for c in n.get_children():
		_fp_walk(c, acc)

static func _fp_diff(a: Dictionary, b: Dictionary) -> String:
	var out := PackedStringArray()
	for k in ["corners", "shapes", "meshes", "mid", "with material", "instances", "far", "simple"]:
		if a.get(k) != b.get(k):
			out.append("%s %s / %s" % [k, str(a.get(k)), str(b.get(k))])
	if a["kinds"] != b["kinds"]:
		out.append("kinds %s / %s" % [str(a["kinds"]), str(b["kinds"])])
	return "; ".join(out)
