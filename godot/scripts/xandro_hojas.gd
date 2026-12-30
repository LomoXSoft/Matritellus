extends RefCounted
## Sheets for redesigning Xandro's races around the shortcuts (the user, 14 Dec 2026: «revisa las carreras que tenemos,
## muchas son un poco rectas y aburridas, podrías rediseñarlas para que pasasen cerca de atajos»; «Sí, las hojas»).
## Not a test: it builds every route of xandro.gd ROUTES, and every proposal of the JSON given with --propuestas=<file>
## (a list of route definitions as in ROUTES, with [x, z] for a Vector2 and [[x, z], "n"] for a place with a mode), by
## xandro.gd's own build_route, and writes them with the seven shortcuts' lanes and gates to --out=<file> as JSON, for
## tools/xandro/hojas.py to draw. tools/run_tests.py xandro_hojas (with the two flags).

var suite
var g

func _v(a) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))

func _def_of(j: Dictionary) -> Dictionary:
	var d := j.duplicate(true)
	var via: Array = []
	for v in j.get("via", []):
		if v is Array and v.size() == 2 and v[0] is Array:
			via.append([_v(v[0]), String(v[1])])
		else:
			via.append(_v(v))
	d["via"] = via
	if j.has("jump"):
		d["jump"] = _v(j["jump"])
	var shorts: Array = []
	for s in j.get("short", []):
		var vs: Array = []
		for q in s.get("via", []):
			vs.append(_v(q))
		shorts.append({"a": _v(s["a"]), "b": _v(s["b"]), "via": vs})
	d["short"] = shorts
	for k in ["laps"]:
		d[k] = int(d.get(k, 1))
	d["closed"] = bool(d.get("closed", false))
	d["name_key"] = String(d.get("name_key", "xandro_route_0"))
	return d

func _pts(a) -> Array:
	var out: Array = []
	for p in a:
		out.append([snappedf((p as Vector2).x, 0.1), snappedf((p as Vector2).y, 0.1)])
	return out

func _route_json(rd: Dictionary, def: Dictionary) -> Dictionary:
	var shorts: Array = []
	for s in rd.get("short", []):
		shorts.append({"pts": _pts(s["pts"]), "len": snappedf(float(s["len"]), 0.1)})
	var cps: Array = []
	for c in rd.get("base_cps", []):
		cps.append([snappedf((c as Vector2).x, 0.1), snappedf((c as Vector2).y, 0.1)])
	var jump = null
	if not (rd.get("jump", {}) as Dictionary).is_empty():
		jump = [snappedf((rd["jump"]["p"] as Vector2).x, 0.1), snappedf((rd["jump"]["p"] as Vector2).y, 0.1)]
	var via: Array = []
	for v in def["via"]:
		var p: Vector2 = v[0] if v is Array else v
		via.append([p.x, p.y])
	var hw: Array = []                       # (each point's half width, the speed a rival may take it at, and the room round
	var vl: Array = []                       #  its nearest junction: where the pack jams, 14 Dec 2026)
	var room: Array = []
	var pp: PackedVector2Array = rd["pts"]
	for k in range(pp.size()):
		hw.append(snappedf(float(rd["hw"][k]), 0.1))
		vl.append(snappedf(float(rd["vlim"][k]), 0.1))
		var sg = MapData.nearest_road(pp[k]).get("seg")
		room.append(-1.0 if sg == null else snappedf(float(MapData.clr[sg.na if sg.a.distance_to(pp[k]) < sg.b.distance_to(pp[k]) else sg.nb]), 0.1))
	return {"id": String(rd["id"]), "name": Loc.t(String(def["name_key"])), "pts": _pts(rd["pts"]), "len": snappedf(float(rd["lap_len"]), 0.1),
		"laps": int(rd["laps"]), "closed": bool(rd["closed"]), "cps": cps, "short": shorts, "jump": jump, "snaps": rd.get("snaps", []), "via": via,
		"hw": hw, "vlim": vl, "room": room}

func run(t) -> void:
	suite = t
	g = t.g
	var X = g.xandro
	var out_path := ""
	var prop_path := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.substr(6)
		elif a.begins_with("--propuestas="):
			prop_path = a.substr(13)
	var routes: Array = []
	for i in range(X.ROUTES.size()):
		var def: Dictionary = X.ROUTES[i]
		routes.append(_route_json(X.get_route(i), def))
	var props: Array = []
	if prop_path != "" and FileAccess.file_exists(prop_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(prop_path))
		if parsed is Array:
			for j in parsed:
				var def := _def_of(j)
				props.append(_route_json(X.build_route(def), def))
	var atajos: Array = []
	for nm in ["atajo_clavel", "atajo_sanfrancisco", "atajo_pinta", "atajo_plata", "atajo_sopiss", "atajo_sol", "atajo_bienvenida", "atajo_gallinero", "atajo_arcos", "atajo_arroyuelo"]:
		var a = g.world.get(nm)
		if a == null:
			continue
		var lane = a.get("path")
		if lane == null or (lane as Array).is_empty():
			lane = a.get_script().get_script_constant_map().get("LANE", [])
		var sc = a.get("shortcut")
		var gates_of: Array = []
		var gv = sc.get("gates") if sc != null else a.get("gates")
		if gv is Array:
			gates_of = gv
		var gs: Array = []
		for gd in gates_of:
			var m = gd.get("mid")
			if m is Vector2:
				gs.append([snappedf(m.x, 0.1), snappedf(m.y, 0.1)])
		atajos.append({"id": nm.substr(6), "lane": _pts(lane), "gates": gs})
	var f: FileAccess = null
	if out_path != "":
		f = FileAccess.open(out_path, FileAccess.WRITE)
	var data := {"routes": routes, "proposals": props, "atajos": atajos, "start": [X._start_proj.x, X._start_proj.y]}
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()
	suite._check(f != null and routes.size() == X.ROUTES.size(), "the sheets' data written to %s: %d routes, %d proposals, %d shortcuts" % [out_path, routes.size(), props.size(), atajos.size()])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sondeo="):           # (where the pack jams: what is solid across the road there, 14 Dec 2026)
			await g.get_tree().physics_frame
			for part: String in String(a).substr(9).split("|"):
				var bits: PackedStringArray = part.split(":")
				var rd: Dictionary = X.get_route(int(bits[0]))
				for xy: String in bits[1].split(";"):
					var c2: PackedStringArray = xy.split(",")
					_sondeo(rd, Vector2(float(c2[0]), float(c2[1])))
		if a.begins_with("--holgura="):          # (how far across each route point the road really is clear, 14 Dec 2026)
			await g.get_tree().physics_frame
			for rid: String in String(a).substr(10).split(";"):
				_holgura(X.get_route(int(rid)))
		if a.begins_with("--rejilla="):          # (what stands up off the road round a spot: rays down, 14 Dec 2026)
			await g.get_tree().physics_frame
			for xy: String in String(a).substr(10).split(";"):
				var c3: PackedStringArray = xy.split(",")
				_rejilla(Vector2(float(c3[0]), float(c3[1])), float(c3[2]) if c3.size() > 2 else 0.5, int(c3[3]) if c3.size() > 3 else 10)

	for p in props:
		var bad: Array = (p["snaps"] as Array).filter(func(d): return float(d) < 0.0 or float(d) >= 15.0)
		suite._check(bad.is_empty(), "proposal %s: every place found (a junction within 15 m), %.0f m a lap, snaps %s" % [p["id"], float(p["len"]), str(p["snaps"])])

## across the route at the point of it nearest p, every half metre from 5 m left to 5 m right at a car's height: what
## is solid there (a physics body: its node's name and its parent's), or "." for free
func _sondeo(rd: Dictionary, p: Vector2) -> void:
	var pts: PackedVector2Array = rd["pts"]
	var cum: PackedFloat32Array = rd["cum"]
	var k := 1
	for j in range(1, pts.size()):
		if Geometry2D.get_closest_point_to_segment(p, pts[j - 1], pts[j]).distance_to(p) < Geometry2D.get_closest_point_to_segment(p, pts[k - 1], pts[k]).distance_to(p):
			k = j
	var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, pts[k - 1], pts[k])
	var u: Vector2 = (pts[k] - pts[k - 1]).normalized()
	var right := Vector2(-u.y, u.x)
	var space: PhysicsDirectSpaceState3D = g.get_viewport().world_3d.direct_space_state
	var row := ""
	var names := {}
	for i in range(-10, 11):
		var at: Vector2 = q + right * (i * 0.5)
		var pq := PhysicsPointQueryParameters3D.new()
		pq.position = Vector3(at.x, MapData.height(at) + 0.6, at.y)
		pq.collide_with_areas = false
		var hits: Array[Dictionary] = space.intersect_point(pq, 4)
		var mark := "."
		for h in hits:
			var co = h.get("collider")
			if co is Node:
				var nm := "%s/%s" % [(co as Node).get_parent().name if (co as Node).get_parent() != null else "", (co as Node).name]
				if not names.has(nm):
					names[nm] = str(names.size())
				mark = names[nm]
		row += mark
	print("  ..    sondeo %s at (%.0f,%.0f) point %d hw %.1f, from 5 m left to 5 m right: [%s] %s" % [rd["id"], q.x, q.y, k, float(rd["hw"][k]), row, str(names)])

## (--rejilla) round p, every half metre 5 m each way, a ray down from 40 m up: how far above the map's ground at p it
## first meets something solid, in decimetres (. = at the ground, # = over 0,9 m), and what that is when it is not the town's
## one big body; rows north to south as the map's y grows
func _rejilla(p: Vector2, step := 0.5, n := 10) -> void:
	var space: PhysicsDirectSpaceState3D = g.get_viewport().world_3d.direct_space_state
	var names := {}
	print("  ..    rejilla round (%.1f,%.1f), x from %.1f to %.1f:" % [p.x, p.y, p.x - n * step, p.x + n * step])
	for j in range(-n, n + 1):
		var row := ""
		for i in range(-n, n + 1):
			var at := p + Vector2(i * step, j * step)
			var h0: float = MapData.height(p)
			var rq := PhysicsRayQueryParameters3D.create(Vector3(at.x, h0 + 40.0, at.y), Vector3(at.x, h0 - 3.0, at.y))
			var hit: Dictionary = space.intersect_ray(rq)
			if hit.is_empty():
				row += " "
				continue
			var up: float = (hit["position"] as Vector3).y - h0
			var co = hit.get("collider")
			if co is Node and not String((co as Node).name).begins_with("@StaticBody3D@280"):
				names["%s/%s" % [(co as Node).get_parent().name if (co as Node).get_parent() != null else "", (co as Node).name]] = true
			row += "." if up < 0.05 else ("#" if up > 0.9 else str(clampi(int(round(up * 10.0)), 1, 9)))
		print("  ..      y %7.1f |%s|" % [p.y + j * step, row])
	print("  ..      other bodies: %s" % str(names.keys()))
	var sq := PhysicsShapeQueryParameters3D.new()     # (what moves or stands loose within 6 m: what it is)
	var sph := SphereShape3D.new()
	sph.radius = 6.0
	sq.shape = sph
	sq.transform = Transform3D(Basis(), Vector3(p.x, MapData.height(p) + 0.8, p.y))
	for h in space.intersect_shape(sq, 32):
		var co = h.get("collider")
		if co is Node3D and not (co is StaticBody3D and String((co as Node).name).begins_with("@StaticBody3D@280")):
			var nd: Node3D = co
			var sc = nd.get_script()
			var par: Node = nd.get_parent()
			print("  ..      loose: %s %s at (%.1f,%.1f,%.1f) script %s, parent %s (%s), metas %s / %s" % [nd.get_class(), nd.name, nd.global_position.x, nd.global_position.z,
				nd.global_position.y - MapData.height(p), sc.resource_path if sc != null else "-", par.name if par != null else "-",
				(par.get_script().resource_path if par != null and par.get_script() != null else "-"), str(nd.get_meta_list()), str(par.get_meta_list() if par != null else [])])


## (--holgura) at every route point, rays level across the road both ways from its line, at a kerb's height (0,12 m)
## and a car's (0,7 m): how far each meets something solid, against the route's half width; the points where the
## road is narrower than it thinks first
func _holgura(rd: Dictionary) -> void:
	var space: PhysicsDirectSpaceState3D = g.get_viewport().world_3d.direct_space_state
	var pts: PackedVector2Array = rd["pts"]
	var hws: PackedFloat32Array = rd["hw"]
	var rows: Array = []
	for k in range(1, pts.size() - 1):
		var u: Vector2 = (pts[k + 1] - pts[k - 1]).normalized()
		var right := Vector2(-u.y, u.x)
		var got: Array = []
		for hgt in [0.12, 0.7]:
			for sd in [-1.0, 1.0]:
				var o3 := Vector3(pts[k].x, MapData.height(pts[k]) + hgt, pts[k].y)
				var far := 9.0
				var ex: Array[RID] = []
				var d := far
				for _t in range(4):
					var e2: Vector2 = pts[k] + right * sd * far
					var rq := PhysicsRayQueryParameters3D.create(o3, Vector3(e2.x, MapData.height(pts[k]) + hgt, e2.y))
					rq.exclude = ex
					rq.hit_back_faces = true
					var hit: Dictionary = space.intersect_ray(rq)
					if hit.is_empty():
						break
					var co = hit.get("collider")
					if co is VehicleBody3D or co is RigidBody3D:
						ex.append((co as CollisionObject3D).get_rid())
						continue
					var hp: Vector3 = hit["position"]
					d = Vector2(hp.x, hp.z).distance_to(pts[k])
					break
				got.append(d)
		rows.append([k, pts[k], float(hws[k]), got])
	var bad: Array = rows.filter(func(r): return minf(r[3][2], r[3][3]) < float(r[2]) - 0.3)
	print("  ..    holgura %s: %d points, %d with a wall nearer than the half width" % [rd["id"], rows.size(), bad.size()])
	for r in rows:
		var g3: Array = r[3]
		var flag := " <" if minf(g3[2], g3[3]) < float(r[2]) - 0.3 else ""
		print("  ..      %3d (%.0f,%.0f) hw %.1f  kerb L %.1f R %.1f  wall L %.1f R %.1f%s" % [r[0], (r[1] as Vector2).x, (r[1] as Vector2).y, r[2], g3[0], g3[1], g3[2], g3[3], flag])
