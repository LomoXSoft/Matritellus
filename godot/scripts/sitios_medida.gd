extends RefCounted
## SOLO MEDIDA (Optimización, Z1 of guion/plan_zonas.md, 14 Dec 2026; the user: «Sí, mídelo»). With --sitios-medida,
## four hand-built places -- the plaza, the Paseo del Cristo, the cemetery and the brick house of the Calle Real
## (real_paso) -- are timed being read back from a file against being built, to see whether keeping the places made
## (a cache of them, like the houses') would be worth it: if reading is not at least three times faster, the idea is
## dropped.
## - The first boot builds them as always, then writes what each one left in the world -- its nodes with what they were
##   set to, its meshes as the graphics card has them, its solids, the material key each mesh is drawn with -- to
##   user://medida_sitios, with how long it took to build (records like lotes.gd's casas.cache: _surfaces, zstd).
## - The next boot reads each one at its own step, before the place exists, into a holder with no script: its materials
##   made again from their keys by a new copy of the place's script that builds nothing (cold, as a cache would), its
##   meshes, its solids (on no physics layer) and its nodes, into the world. It is timed, checked against what the
##   first boot built, let go, and the place is then built as always: the game goes on as it would.
## Not in the number: the places' vars other than plain data, and what they put in other lists (seats, decks, lamps, the
## Agenda's), which a cache would have to put back. Nothing changes without the flag: world.gd does not even load this.
## Take it out once Z1 is decided.

const DIR := "user://medida_sitios"
const STEPS := ["_build_plaza", "_build_paseo", "_build_cementerio", "_build_real_paso"]
const VERSION := 3
const Obra = preload("res://scripts/obra.gd")

static var _said := false
static var _sum_read := 0           # µs, over the places read this boot
static var _sum_built := 0          # µs the same places took to build in the boot that wrote them
static var _n := 0

static func wrap(w: Node3D, l: Array) -> Array:
	if not _said:                   # (the game asks the world for its steps once for each step)
		_said = true
		DirAccess.make_dir_recursive_absolute(DIR)
		print("medida: the places' files are in %s" % ProjectSettings.globalize_path(DIR))
	var out := []
	for st in l:
		var f: Callable = st[1]
		var m := String(f.get_method())
		if not (m in STEPS):
			out.append(st)
			continue
		out.append([st[0], func():
			var path := "%s/%s.bin" % [DIR, m]
			var stored = _read(w, m, path) if FileAccess.file_exists(path) else null
			var before := {}
			for c in w.get_children():
				before[c.get_instance_id()] = true
			var t0 := Time.get_ticks_usec()
			var r = await f.call()
			var dt := Time.get_ticks_usec() - t0
			var added := []
			for c in w.get_children():
				if not before.has(c.get_instance_id()):
					added.append(c)
			if stored == null:
				_write(m, path, added, dt)
			else:
				var fp := _fingerprint(added)
				print("medida: %s: built again this boot in %d ms (its textures warm), the same as the first boot built: %s" % [m, dt / 1000, "yes" if fp == stored["fp"] else "NO (%s)" % _fp_diff(fp, stored["fp"])])
			return r])
	return out

# ---------------- the first boot: what the place left in the world, to a file ----------------

static func _write(m: String, path: String, added: Array, build_us: int) -> void:
	var place: Node = null
	for n in added:
		if n.get("_mats") is Dictionary:
			place = n
			break
	var miss := {}                  # what would not come back, and how many
	var ctx := {"place": place, "miss": miss, "res": [], "res_ids": {}, "keys": {}, "fins": {}, "by_value": {}}
	var recs := []
	for top in added:
		_rec(top, -1, recs, ctx)
	var data := {"recs": recs, "res": ctx["res"], "level": float(place.get("level")) if place != null else 0.0,
		"xf": (place as Node3D).transform if place != null else Transform3D.IDENTITY,
		"script": (place.get_script() as Script).resource_path if place != null else "", "vars": _plain_vars(place, miss)}
	var raw := var_to_bytes(data)
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_var({"v": VERSION, "step": m, "build_us": build_us, "fp": _fingerprint(added), "rs": raw.size()})
	f.store_32(z.size())
	f.store_buffer(z)
	f.close()
	var sig := 0
	var busy := 0
	var scripted := 0
	for top in added:
		var c := _count_live(top, place)
		sig += c[0]
		busy += c[1]
		scripted += c[2]
	print("medida: %s: built %d ms; wrote %.1f MB (%.1f MB unpacked): %d nodes, %d material keys, %d merged colours, by value %s; %d signal connections, %d nodes processing, %d nodes with a script of their own; not coming back: %s" % [m, build_us / 1000, z.size() / 1048576.0, raw.size() / 1048576.0, recs.size(), (ctx["keys"] as Dictionary).size(), (ctx["fins"] as Dictionary).size(), str(ctx["by_value"]), sig, busy, scripted, str(miss) if not miss.is_empty() else "nothing"])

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

## an object a node or a resource holds: a material by its key, a mesh or a shape into the file's list of resources
## (once each, however many hold it), a resource with a file by its path; anything else would not come back
static func _ref(v: Object, ctx: Dictionary, what: String) -> Array:
	if v is Material:
		return _matref(v as Material, ctx)
	if v is Resource and (v as Resource).resource_path != "" and not (v as Resource).resource_path.contains("::"):
		return ["p", (v as Resource).resource_path]
	if v is Resource:
		return _by_value(v as Resource, ctx)
	_miss(ctx, "%s (%s)" % [what, v.get_class()])
	return ["x"]

## a resource with no file of its own (a mesh, a solid's shape, a multimesh, a material made on the spot, a picture
## made at runtime): by what it is set to, into the file's list, once however many hold it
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

## a material as the place has it: by its key (["k", key]), or a merged colours' one by its finish and a key of the
## place with that finish (["f", finish, key]), or by its file
static func _matref(m: Material, ctx: Dictionary) -> Array:
	var place = ctx["place"]
	if place != null:
		var mats: Dictionary = place.get("_mats")
		for k in mats:
			if is_same(mats[k], m):
				ctx["keys"][k] = true
				return ["k", k]
	for fin in Obra._fin_mats:
		if is_same(Obra._fin_mats[fin], m):
			var src = null
			if place != null:
				var mats: Dictionary = place.get("_mats")
				for k in mats:
					if Obra._finish(mats[k]) == String(fin):
						src = k
						break
			if src == null:
				_miss(ctx, "a merged colour with no key of its finish")
				return ["x"]
			ctx["fins"][fin] = true
			return ["f", fin, src]
	if m.resource_path != "" and not m.resource_path.contains("::"):
		return ["p", m.resource_path]
	return _by_value(m, ctx)          # (a material the place made on the spot, not under a key: by what it is set to)

static func _plain_vars(place: Node, miss: Dictionary) -> Dictionary:
	var out := {}
	if place == null:
		return out
	var odd := PackedStringArray()
	for p in place.get_property_list():
		if not (int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var v = place.get(p["name"])
		if v is Object or _has_object(v):
			odd.append(String(p["name"]))
		else:
			out[p["name"]] = v
	if not odd.is_empty():
		miss["vars holding objects"] = ",".join(odd)
	return out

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

## signal connections, nodes processing, and nodes with a script of their own (not the place), under a node
static func _count_live(node: Node, place: Node) -> Array:
	var sig := 0
	for s in node.get_signal_list():
		sig += node.get_signal_connection_list(s["name"]).size()
	var out := [sig, 1 if (node.is_processing() or node.is_physics_processing()) else 0, 1 if (node.get_script() != null and node != place) else 0]
	for c in node.get_children():
		var r := _count_live(c, place)
		for k in 3:
			out[k] += r[k]
	return out

# ---------------- the next boot: the place out of its file, timed ----------------

static func _read(w: Node3D, m: String, path: String):
	var tt := {}
	var t0 := Time.get_ticks_usec()
	var t := t0
	var f := FileAccess.open(path, FileAccess.READ)
	var head = f.get_var()
	if not (head is Dictionary) or int(head.get("v", 0)) != VERSION:
		f.close()
		print("medida: %s: the file is of another version: written again" % m)
		return null
	var z := f.get_buffer(f.get_32())
	f.close()
	tt["file"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var raw := z.decompress(int(head["rs"]), FileAccess.COMPRESSION_ZSTD)
	tt["unzip"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var data: Dictionary = bytes_to_var(raw)
	tt["decode"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var fresh: Node3D = load(String(data["script"])).new()     # (only for its materials: it builds nothing)
	fresh.set("W", w)
	fresh.set("level", data["level"])
	fresh.transform = data["xf"]
	var ctx := {"fresh": fresh, "mats": {}, "res": [], "t_mat": 0, "made": 0}
	tt["script"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var by_kind := {}                                  # (µs for each kind of resource made by value)
	for rr in data["res"]:
		var t1 := Time.get_ticks_usec()
		(ctx["res"] as Array).append(_make_res(rr, ctx))
		var c := String(rr["c"])
		by_kind[c] = int(by_kind.get(c, 0)) + Time.get_ticks_usec() - t1
	tt["resources"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var made := []
	var tops := []
	for r in data["recs"]:
		var n: Node = ClassDB.instantiate(String(r["c"]))
		var s: Dictionary = r["s"]
		for nm in s:
			n.set(nm, s[nm])
		var o: Dictionary = r["o"]
		for nm in o:
			n.set(nm, _obj(o[nm], ctx))
		n.name = String(r["n"])
		if n is CollisionObject3D:
			(n as CollisionObject3D).collision_layer = 0      # (a copy: nothing runs into it while it is there)
			(n as CollisionObject3D).collision_mask = 0
		if int(r["p"]) < 0:
			tops.append(n)
		else:
			(made[int(r["p"])] as Node).add_child(n)
		made.append(n)
	tt["nodes"] = Time.get_ticks_usec() - t
	t = Time.get_ticks_usec()
	var holder := Node3D.new()
	holder.name = "medida_" + m
	for n in tops:
		holder.add_child(n)
	w.add_child(holder)
	tt["into the world"] = Time.get_ticks_usec() - t
	var total := Time.get_ticks_usec() - t0
	var fp := _fingerprint(tops)
	holder.free()
	fresh.free()
	tt["resources"] -= int(ctx["t_mat"])              # (materials made from their keys while making the meshes go under their own name)
	tt["materials by key"] = int(ctx["t_mat"])
	var built := int(head["build_us"])
	_sum_read += total
	_sum_built += built
	_n += 1
	var parts := PackedStringArray()
	for k in tt:
		parts.append("%s %d" % [k, int(tt[k]) / 1000])
	var kinds := PackedStringArray()
	for c in by_kind:
		if int(by_kind[c]) >= 1000:
			kinds.append("%s %d" % [c, int(by_kind[c]) / 1000])
	print("medida: %s: read %d ms (%s; resources: %s; %d materials by key) against built %d ms in the boot that wrote it: %.1fx; the same as built: %s" % [m, total / 1000, ", ".join(parts), ", ".join(kinds), int(ctx["made"]), built / 1000, float(built) / maxf(1.0, total), "yes" if fp == head["fp"] else "NO (%s)" % _fp_diff(fp, head["fp"])])
	if _n == STEPS.size():
		print("medida: the four together: read %d ms against built %d ms: %.1fx (3x or more to go on with it)" % [_sum_read / 1000, _sum_built / 1000, float(_sum_built) / maxf(1.0, _sum_read)])
	return head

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

## a material from its key, made by the new copy of the place's script as its build would (or a merged colours' one,
## from a key of its finish, as obra.gd makes them: the one the town already has, if an earlier place made it)
static func _mat(ref: Array, ctx: Dictionary) -> Material:
	var id := str(ref)
	if (ctx["mats"] as Dictionary).has(id):
		return ctx["mats"][id]
	var t := Time.get_ticks_usec()
	var fresh = ctx["fresh"]
	var out: Material = null
	if String(ref[0]) == "k":
		out = fresh._material(ref[1])
	elif String(ref[0]) == "f":
		if Obra._fin_mats.has(ref[1]):
			out = Obra._fin_mats[ref[1]]
		else:
			var mm := (fresh._material(ref[2]) as StandardMaterial3D).duplicate() as StandardMaterial3D
			mm.albedo_color = Color.WHITE
			mm.vertex_color_use_as_albedo = true
			mm.vertex_color_is_srgb = true
			out = mm
	ctx["mats"][id] = out
	ctx["made"] = int(ctx["made"]) + 1
	ctx["t_mat"] = int(ctx["t_mat"]) + Time.get_ticks_usec() - t
	return out

# ---------------- the same? ----------------

## how many nodes of each kind, how many corners and solid shapes, and where the meshes stand on the whole (to 10 cm)
static func _fingerprint(tops: Array) -> Dictionary:
	var acc := {"kinds": {}, "corners": 0, "shapes": 0, "mid": Vector3.ZERO, "meshes": 0, "with material": 0, "instances": 0}
	for n in tops:
		_fp_walk(n, acc)
	acc["mid"] = (acc["mid"] as Vector3).snapped(Vector3(0.1, 0.1, 0.1))
	return acc

static func _fp_walk(n: Node, acc: Dictionary) -> void:
	var k := n.get_class()
	acc["kinds"][k] = int(acc["kinds"].get(k, 0)) + 1
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi := n as MeshInstance3D
		if mi.mesh is ArrayMesh:
			for i in mi.mesh.get_surface_count():
				acc["corners"] += (mi.mesh as ArrayMesh).surface_get_array_len(i)
		else:
			acc["simple"] = int(acc.get("simple", 0)) + 1      # (a box, a cylinder, a ball: made by Godot from its sizes)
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
	for k in ["corners", "shapes", "meshes", "mid", "with material", "instances"]:
		if a[k] != b[k]:
			out.append("%s %s / %s" % [k, str(a[k]), str(b[k])])
	if a["kinds"] != b["kinds"]:
		out.append("kinds %s / %s" % [str(a["kinds"]), str(b["kinds"])])
	return "; ".join(out)
