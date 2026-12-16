extends RefCounted
## The self-test of travelling between towns (viaje.gd), run from prueba_camunas.gd with `viaje`:
##   python tools/run_tests.py camunas pueblo=camunas viaje     the switch alone: Camuñas, Madridejos, Camuñas, and again
##   python tools/run_tests.py camunas viaje --timeout 1500     the trips as they are played, from Madridejos: a story
##       game takes the station's bus to Camuñas, saves there, leaves for the title, goes on from it, drives back
##       through the gate; then a Modo Golismeo game drives there and comes back by bus. (`shots --window`: pictures.)
## The game's scene is built anew on each trip, and the self-test with it: which leg this is comes in MapData.viaje
## ("test": the leg, "fails": what the legs before failed, "notes": what a leg leaves word of for the next).

var T
var g

## true when this leg has nothing more to do here and the town's usual checks may go on; false while a trip is under way
func run(t) -> bool:
	T = t
	g = t.g
	var leg := int(MapData.viaje.get("test", 0))
	T.fails += int(MapData.viaje.get("fails", 0))
	print("viaje: leg %d, in \"%s\" (from \"%s\"), memory %.0f MB static, %.0f MB video" % [leg, MapData.town, String(MapData.viaje.get("from", "")),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	if MapData.viaje.has("notes") or (leg == 0 and MapData.town == ""):
		await _real(leg)
		return false
	match leg:
		0:
			T._check(MapData.town == "camunas" and g.world != null and g.world.reloj != null, "the game opened on Camuñas, its clock built")
			await _go("", 1)
			return false
		1, 3:
			T._check(MapData.town == "" and String(MapData.viaje.get("from", "")) == "camunas", "from Camuñas the game is in Madridejos, inside the same run")
			T._check(g.world != null and g.world.get("plaza") != null and g.world.get("reloj") == null and g.world.get("cam_plaza") == null,
				"Madridejos's own places are built (its square), and none of Camuñas's")
			T._check(g.named.has("paca") and g.get("kebab") != null and g.get("pecados") == null, "its people and shops are there (Tía Paca, the kebab), and no Pecados")
			T._check(MapData.houses.size() > 4000 and g.world.casas.size() > 4000 and MapData.roads.size() > 600,
				"the map is Madridejos's whole: %d houses on it, %d built, %d roads" % [MapData.houses.size(), g.world.casas.size(), MapData.roads.size()])
			T._check(g.phase == "title" and g.menu.visible, "and the game stands at its title, as after any start")
			await _go("camunas", 2 if leg == 1 else 4)
			return false
		2:
			T._check(MapData.town == "camunas" and String(MapData.viaje.get("from", "x")) == "", "and back from Madridejos it is Camuñas again")
			await _go("", 3)                     # (a second round: does the memory settle, or grow with each trip?)
			return false
		_:
			T._check(MapData.town == "camunas" and String(MapData.viaje.get("from", "x")) == "", "and back from Madridejos it is Camuñas again")
			T._check(MapData.houses.size() < 4000 and MapData.roads.size() < 600 and g.world.get("plaza") == null,
				"with Camuñas's map alone (%d houses on it, %d roads), nothing of Madridejos's left in it" % [MapData.houses.size(), MapData.roads.size()])
	return true

func _go(town: String, leg: int) -> void:
	await T._frames(10)
	preload("res://scripts/viaje.gd").cambia(T.get_tree(), town, {"test": leg, "fails": T.fails})
	await T.get_tree().create_timer(3600.0).timeout      # (this self-test goes with the scene: the next leg's takes over)

# ---------------- the trips as they are played ----------------
const PREFIX := "user://selftest_viaje_"
const STEP := "alberto"

func _note(k: String, v) -> void:
	if not MapData.viaje.has("notes"):
		MapData.viaje["notes"] = {}
	MapData.viaje["notes"][k] = v

func _noted(k: String, dflt = null):
	return (MapData.viaje.get("notes", {}) as Dictionary).get(k, dflt)

## the next leg's number and this one's fails, left for the scene that comes
func _next(leg: int) -> void:
	MapData.viaje["test"] = leg
	MapData.viaje["fails"] = T.fails

## the trip's map (viaje_mapa.gd) of the trip that brought the game here: up and drawn before the town went, the
## other's loading board given to it, most of its road done by the time that board went, and nothing of it left
func _map_check(to: String, how: String, from_name: String, to_name: String) -> void:
	var mp: Dictionary = MapaS.diario.back() if not MapaS.diario.is_empty() else {}
	T._check(String(mp.get("to", "x")) == to and String(mp.get("how", "")) == how and bool(mp.get("pintado", false)) and bool(mp.get("board", false))
		and float(mp.get("far", 0.0)) > 0.8 and bool(mp.get("gone", false)) and not MapaS.hay() and g.get_tree().root.get_node_or_null("ViajeMapa") == null,
		"the trip's map was up through it: drawn before %s went, %s's loading board read from it, its road done by then (%.2f), and gone with the board (%s)" % [from_name, to_name, float(mp.get("far", 0.0)), str(mp)])

func _wait_gone() -> void:
	await T.get_tree().create_timer(3600.0).timeout      # (this self-test goes with the scene: the next leg's takes over)

func _settle() -> void:
	var sc = BusEscena.of(g)
	var t0 := Time.get_ticks_msec()
	for i in range(100000):
		await T._frames(1)
		if g.phase in ["play", "free"] and not g.cine_lock and not sc.on and g.hud.fade.modulate.a < 0.05 and i > 20:
			break
		if Time.get_ticks_msec() - t0 > 45000 or (i > 400 and not sc.on and sc.played == 0):
			break

const BusEscena = preload("res://scripts/bus_escena.gd")
const MapaS = preload("res://scripts/viaje_mapa.gd")

## A bus scene as it plays, watched to its end (bus_escena.gd): [it played, its kind, its door opened wide, the action
## key was refused (never seen before), the seconds it took]. With `shots`, a picture of each of its three moments.
func _film(name: String, after := -1) -> Array:      # (`after`: the scenes played before the one awaited)
	var sc = BusEscena.of(g)
	var t0 := Time.get_ticks_msec()
	while (sc.played <= after if after >= 0 else (not sc.on and sc.played == 0)) and Time.get_ticks_msec() - t0 < 15000:
		await T._frames(1)
	if not sc.on:
		return [sc.played > 0, String(sc.kind), false, false, 0.0]
	var kind := String(sc.kind)
	var refused: bool = not sc.can_skip and not sc.skip()
	var back: float = BusEscena.T_BACK if float(sc._r["back"]) >= 0.0 else 0.0
	var marks: Array = [1.7, BusEscena.T_IN + BusEscena.T_OPEN + (0.25 if sc._getting_on else 0.75), BusEscena.T_IN + BusEscena.T_OPEN + BusEscena.T_WALK + BusEscena.T_SHUT + back + 1.1]
	if back > 0.0:                               # (the station: and as it backs out of its bay)
		marks.append(BusEscena.T_IN + BusEscena.T_OPEN + BusEscena.T_WALK + BusEscena.T_SHUT + 0.7)
	var took: Array = []
	var open := false
	var t1 := Time.get_ticks_msec()
	var at_t: float = sc.t
	while sc.on and Time.get_ticks_msec() - t1 < 40000:
		if sc._getting_on and sc._ending:        # (to black: what comes after may take this game away, and this test with it)
			break
		await T._frames(1)
		open = open or sc.door >= 1.0
		at_t = maxf(at_t, sc.t)
		if T.shots:
			for i in range(marks.size()):
				if not (i in took) and sc.t > float(marks[i]):
					took.append(i)
					await T._shot("%s_%d" % [name, i + 1])
	print("viaje: bus scene %s: %.1f s of film in %.1f s, door %s, skip refused %s" % [kind, at_t, (Time.get_ticks_msec() - t1) / 1000.0, str(open), str(refused)])
	return [true, kind, open, refused, at_t]

## What the coach would drive through on a way of its own (its box, lifted off the ground, moved along it, a metre at
## a time): the names of what it touches, and how far from its stop. `shift`: the whole way moved aside (a control).
## how far the coach's way gets from the nearest of the stops the jump trailers keep off (props.coach_stops), in metres:
## under props.RAMP_OFF_STOP less a trailer's reach, no trailer of the shuffle can ever stand in its way
const TRAILER_REACH := 7.0            # (half its length, its place off the street's middle, half the coach's width)
func _off_stops(sc, r: Dictionary) -> float:
	if r.is_empty():
		return INF
	var stops: Array = g.props.coach_stops()
	var cin: PackedFloat32Array = sc._cum(r["in"])
	var cout: PackedFloat32Array = sc._cum(r["out"])
	var legs: Array = [[r["in"], cin, float(r["from"]), float(r["stop"])], [r["out"], cout, float(r["out_from"]), float(r["out_to"])]]
	var worst := 0.0
	for leg in legs:
		var s: float = minf(leg[2], leg[3])
		while s <= maxf(leg[2], leg[3]):
			var p: Vector2 = sc._at(leg[0], leg[1], s)
			var near := INF
			for sp in stops:
				near = minf(near, (sp as Vector2).distance_to(p))
			worst = maxf(worst, near)
			s += 1.0
	return worst

func _sweep(sc, r: Dictionary, mask := 1 | 16, shift := Vector2.ZERO) -> Array:
	if r.is_empty():
		return ["no way"]
	var space: PhysicsDirectSpaceState3D = g.player.get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(BusEscena.WIDE - 0.16, 2.0, 8.0)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.collision_mask = mask
	var found := {}
	var cin: PackedFloat32Array = sc._cum(r["in"])
	var cout: PackedFloat32Array = sc._cum(r["out"])
	var legs: Array = [[r["in"], cin, float(r["from"]), float(r["stop"])], [r["out"], cout, float(r["out_from"]), float(r["out_to"])]]
	if float(r["back"]) >= 0.0:
		legs.append([r["in"], cin, float(r["back"]), float(r["stop"])])
	for lg in legs:
		var s: float = lg[2]
		while s <= float(lg[3]):
			var fr: Vector2 = (sc._at(lg[0], lg[1], s + BusEscena.AXLE_F) as Vector2) + shift
			var bk: Vector2 = (sc._at(lg[0], lg[1], s - BusEscena.AXLE_B) as Vector2) + shift
			var dir: Vector2 = (fr - bk).normalized()
			var mid: Vector2 = bk + (fr - bk) * (BusEscena.AXLE_B / (BusEscena.AXLE_F + BusEscena.AXLE_B))
			q.transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)), Vector3(mid.x, (MapData.height(fr) + MapData.height(bk)) / 2.0 + 1.5, mid.y))
			for h in space.intersect_shape(q, 8):
				var c = h["collider"]
				var nm := "%s/%s" % [str(c.get_parent().name) if c.get_parent() != null else "", str(c.name)]
				if c is CollisionObject3D and int(h["shape"]) >= 0:      # (which of its pieces: where it is and how big)
					var ow: int = c.shape_find_owner(int(h["shape"]))
					var sh = c.shape_owner_get_shape(ow, 0)
					var at3: Vector3 = (c.global_transform * c.shape_owner_get_transform(ow)).origin
					nm += " %s %s at (%.1f, %.1f)" % [sh.get_class().replace("Shape3D", ""), str(sh.size) if sh is BoxShape3D else "", at3.x, at3.z]
				if not found.has(nm):
					found[nm] = []
				(found[nm] as Array).append(roundi(s - float(r["stop"])))
			s += 1.0
	var out: Array = []
	for k in found:
		var where: Array = found[k]
		out.append("%s, the coach %d to %d m from its stop (%d spots)" % [k, where.min(), where.max(), where.size()])
	return out

func _press(action: String) -> void:           # (as a key, a pad's button or a phone's: an event of the action)
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await T._frames(2)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)

## Madridejos's own bus scenes, and what the films of the trip do not show (bus_escena.gd)
func _bus_extras(car0) -> void:
	var sc = BusEscena.of(g)
	var A = g.autobuses
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	# what has been seen is kept from one run of the game to the next
	var tmp := "user://bus_visto_prueba.json"
	BusEscena.store = tmp
	BusEscena.keep = true
	BusEscena._seen = {}
	BusEscena._read = false
	var fresh: bool = not BusEscena.seen("sube_parada")
	BusEscena.mark("sube_parada")
	BusEscena._seen = {}
	BusEscena._read = false                      # (as the game opened again)
	var kept: bool = BusEscena.seen("sube_parada") and not BusEscena.seen("baja_parada")
	var on_disk: bool = FileAccess.file_exists(tmp)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	BusEscena.store = BusEscena.SEEN
	BusEscena.keep = false
	BusEscena._seen = {}
	BusEscena._read = false
	T._check(fresh and kept and on_disk and not BusEscena.seen("sube_parada"),
		"what has been seen of the bus scenes is written to its file and read back by a game opened again (new %s, kept %s, file %s)" % [str(fresh), str(kept), str(on_disk)])
	# the station: the coach's way in and out against what stands there
	var rs: Dictionary = sc.route_station()
	if rs.is_empty():
		T._check(false, "the station has a way for the coach")
		return
	g.player.p = rs["stand"]
	g.player.sync()
	g.zonas._here = null
	await T._frames(60)
	var es = A.station()
	var bay_step: Vector2 = (es.map_at(es.BAY, 0.0) as Vector2) - (es.map_at(0.0, 0.0) as Vector2)
	var hit_s: Array = _sweep(sc, rs)
	var ctl_a: Array = _sweep(sc, rs, 1 | 16, bay_step)
	var ctl_b: Array = _sweep(sc, rs, 1 | 16, -bay_step)
	print("viaje: sweep, station: %s; a bay to one side: %s; to the other: %s; cars on it: %s" % [str(hit_s), str(ctl_a), str(ctl_b), str(_sweep(sc, rs, 2))])
	T._check(hit_s.is_empty() and not (ctl_a.is_empty() and ctl_b.is_empty()),
		"into its bay, backing out and away the coach touches nothing of the station (%s), where a bay to either side it would (%d and %d things)" % [str(hit_s), ctl_a.size(), ctl_b.size()])
	# the station to the Garcilaso, as a ticket does it: both scenes
	var n0: int = sc.played
	A.board("garcilaso")
	var f1: Array = await _film("viaje_bus_mad_sube", n0)
	var f2: Array = await _film("viaje_bus_garcilaso", n0 + 1)
	await _settle()
	var at_g: Array = A.stop_at("garcilaso")
	T._check(f1[0] and f1[1] == "sube_estacion" and f1[2] and f2[0] and f2[1] == "baja_parada" and f2[2] and A.going == "" and A.boarding == "" and g.player.p.distance_to(at_g[0]) < 0.3
		and g.hud.toast_label.get_parsed_text().contains(Loc.t("t_bus_llegas_garcilaso")),
		"a ticket to the Garcilaso: the coach in the station (%.1f s), then it sets you down at the stop and goes (%.1f s), and you are told where you are" % [f1[4], f2[4]])
	var rg: Dictionary = sc._route("parada", at_g)
	var hit_g: Array = _sweep(sc, rg)
	print("viaje: sweep, garcilaso: %s; over where you wait: %s; cars on it: %s" % [str(hit_g), str(_sweep(sc, rg, 1 | 16, (rg["k"] as Vector2) * 2.6)), str(_sweep(sc, rg, 2))])
	var near_m := INF
	for sp in g.props.coach_stops():
		for r in g.props.ramps:
			near_m = minf(near_m, (r["p"] as Vector2).distance_to(sp))
	T._check(g.props.coach_stops().size() == 3 and near_m >= 55.0, "Madridejos: no tipped trailer on the stretch a stop's coach runs along (the nearest %.0f m from one of %d stops: the Garcilaso's, the cemetery's, the station's)" % [near_m, g.props.coach_stops().size()])
	var off_m: Array = [_off_stops(sc, rs), _off_stops(sc, rg), _off_stops(sc, sc._route("parada", A.stop_at("cementerio")))]
	T._check(off_m.max() <= float(g.props.RAMP_OFF_STOP) - TRAILER_REACH, "and none ever can: the coach's ways (station, Garcilaso, cemetery) keep within %s m of those stops, the trailers %.0f m off them" % [str(off_m.map(func(x): return snappedf(x, 0.1))), float(g.props.RAMP_OFF_STOP)])
	T._check(hit_g.is_empty(), "past the Garcilaso's stop the coach touches nothing of the street (%s)" % str(hit_g))
	# a car on its way is out of the film, and back after; seen once, the action key itself cuts it short; a phone has its button
	var cg: PackedFloat32Array = sc._cum(rg["in"])
	var f_g: Vector2 = rg["f"]
	car0.place(sc._at(rg["in"], cg, float(rg["stop"]) - 11.0), atan2(f_g.x, f_g.y))
	car0.set_speed(Vector2.ZERO)
	await T._frames(20)
	var got: Array = [false]
	var began: bool = sc.alight("parada", at_g, func(): got[0] = true)
	await T._frames(4)
	var car_out: bool = not car0.visible
	var btn: Array = Touch._wanted()
	var t_k := Time.get_ticks_msec()
	while sc.on and sc.t < 0.9 and Time.get_ticks_msec() - t_k < 8000:
		await T._frames(1)
	await _press("interact")
	t_k = Time.get_ticks_msec()
	while (sc.on or sc.coach != null or g.hud.fade.modulate.a > 0.05) and Time.get_ticks_msec() - t_k < 8000:
		await T._frames(1)
	await T._frames(5)
	T._check(began and car_out and car0.visible and sc.skipped and got[0] and not sc.on and sc._hid.is_empty(),
		"a car standing in the coach's way is out of the film (%s) and back in the street after it; the scene seen, the action key cuts it short (%s)" % [str(car_out), str(sc.skipped)])
	T._check(btn.size() == 1 and String(btn[0][1]) == "interact" and String(btn[0][0]) == Loc.t("tch_bus_saltar"),
		"on a phone a scene seen has one button, «%s», that presses the action (%s)" % [Loc.t("tch_bus_saltar"), str(btn)])
	# the pause in the middle of a scene holds it, and after it the scene goes on; the menus' accept cuts it short too;
	# with two players there is no scene
	var got2: Array = [false]
	sc.alight("parada", at_g, func(): got2[0] = true)
	t_k = Time.get_ticks_msec()
	while sc.on and sc.t < 1.0 and Time.get_ticks_msec() - t_k < 8000:
		await T._frames(1)
	g._open_pause()
	await T._frames(2)
	var t_held: float = sc.t
	await T._frames(40)
	var held_ok: bool = sc.on and absf(sc.t - t_held) < 0.01 and g.paused
	await _press("m_accept")                     # (in the pause's menu: not the scene's)
	await T._frames(2)
	if g.paused:
		g._close_pause()
	await T._frames(5)
	var went_on: bool = sc.on and not sc.skipped and sc.t > t_held
	await _press("m_accept")
	t_k = Time.get_ticks_msec()
	while (sc.on or sc.coach != null or g.hud.fade.modulate.a > 0.05) and Time.get_ticks_msec() - t_k < 8000:
		await T._frames(1)
	await T._frames(5)
	g.coop = true
	var two: bool = sc.can("parada", at_g)
	g.coop = false
	T._check(held_ok and went_on and sc.skipped and got2[0] and not sc.on and not g.cine_lock and not g.paused and not g.menu.visible and not two and sc.can("parada", at_g),
		"the pause holds a scene where it is (%s) and it goes on after (%s); the menus' accept cuts it short too (%s), no hands left tied; with two players there is no scene (%s)" % [str(held_ok), str(went_on), str(sc.skipped), str(not two)])
	# never seen: no button, the key does nothing; and a game left in the middle of it leaves nothing behind
	BusEscena._seen = {}
	n0 = sc.played
	A.board("garcilaso")
	t_k = Time.get_ticks_msec()
	while (sc.played == n0 or sc.t < 1.0) and Time.get_ticks_msec() - t_k < 10000:
		await T._frames(1)
	var none: Array = Touch._wanted()
	await _press("interact")
	await T._frames(3)
	var held: bool = sc.on and not sc.skipped and not sc._ending and A.boarding == "garcilaso"
	g.escenas.reset()                            # (what leaving the game, or loading another, does)
	await T._frames(4)
	T._check(held and none.is_empty() and not sc.on and sc.coach == null and g.traffic.extra.is_empty() and g.player.visible and g.cine_fov == 0.0 and not g.cine_lock
		and A.boarding == "" and A.going == "" and sc._hid.is_empty() and get_tree_coaches() == 0,
		"never seen, a scene has no button and the action key does nothing (%s, %s); and the game left in the middle of it, nothing of it stays: no coach, no trip pending, your hands yours" % [str(none), str(held)])
	g.hud.fade.modulate.a = 0.0
	# the cemetery's stop, in its own zone: the coach sets you down there too
	BusEscena._seen = {"sube_estacion": true}
	n0 = sc.played
	A.board("cementerio")
	t_k = Time.get_ticks_msec()
	while (sc.played == n0 or sc.t < 0.6) and Time.get_ticks_msec() - t_k < 10000:
		await T._frames(1)
	sc.skip()
	var f3: Array = await _film("viaje_bus_cementerio", n0 + 1)
	await _settle()
	var at_c: Array = A.stop_at("cementerio")
	var rc: Dictionary = sc._route("parada", at_c)
	var hit_c: Array = _sweep(sc, rc)
	var cc: PackedFloat32Array = sc._cum(rc["in"])
	var lo := 99.0
	var hi := -99.0
	var s_c: float = float(rc["from"])
	while s_c <= float(rc["out_to"]):            # (how the ground lies along its straight line, against where you stand)
		var hgt: float = MapData.height(sc._at(rc["in"], cc, s_c)) - MapData.height(at_c[0])
		lo = minf(lo, hgt)
		hi = maxf(hi, hgt)
		s_c += 2.0
	print("viaje: sweep, cementerio: %s; the ground along its way %.2f to %.2f m from yours" % [str(hit_c), lo, hi])
	T._check(f3[0] and f3[1] == "baja_parada" and f3[2] and g.player.p.distance_to(at_c[0]) < 0.3 and A.going == "" and g.hud.toast_label.get_parsed_text().contains(Loc.t("t_bus_llegas_cementerio")),
		"a ticket to the cemetery: the coach sets you down at its stop, in its own zone (%.1f s)" % f3[4])
	T._check(hit_c.is_empty() and lo > -1.0 and hi < 1.0 and rc.has("zone"), "there, with no street of the map's, it keeps to the zone's own road, touches nothing and the ground under it is level with yours (%s; %.2f to %.2f m)" % [str(hit_c), lo, hi])
	BusEscena._seen = {}
	g.player.p = rs["stand"]
	g.player.sync()
	g.zonas._here = null
	for o in g.zonas.gates:
		o["was"] = 0.0
	await T._frames(30)

func get_tree_coaches() -> int:
	return T.get_tree().get_nodes_in_group("__none__").size() + g.world.get_children().filter(func(n): return String(n.name).begins_with("AutobusEscena") and not n.is_queued_for_deletion()).size()

## the coach's way past each of these stops ([name, where you wait, the way you face]) and, in Madridejos, into its
## station: on the asphalt all the way, its door before you and its side clear of you
func _routes(stops: Array, station: bool) -> void:
	var sc = BusEscena.of(g)
	var bad: Array = []
	for st in stops:
		var r: Dictionary = sc._route("parada", [st[1], float(st[2])])
		if r.is_empty():
			bad.append("%s: no way" % st[0])
			continue
		if r.has("zone"):                        # (a zone out of town: along its own road, built by hand)
			var gz: float = ((st[1] as Vector2) - (r["door"] as Vector2)).dot(r["k"])
			print("viaje: coach at %s: along its zone's road, its door %.2f m from you" % [st[0], gz])
			if gz < 0.4 or gz > 6.0:
				bad.append(st[0])
			continue
		if r.has("free"):                        # (no street of the map's by it: straight before you)
			var near = MapData.nearest_road(st[1], true)
			print("viaje: coach at %s: no street of the map's by it (the nearest %.1f m away, %s): it goes by in a straight line before you" % [st[0], (st[1] as Vector2).distance_to(near["p"]) if not near.is_empty() else -1.0, str(near["seg"].road.get("h")) if not near.is_empty() else ""])
			continue
		var line: PackedVector2Array = r["in"]
		var cum: PackedFloat32Array = sc._cum(line)
		var off := 0
		var n := 0
		var where_off: Array = []
		var worst := 0.0                         # (round a corner its middle cuts inside the line its wheels keep: a little over the kerb there)
		var s: float = float(r["from"])
		while s <= float(r["out_to"]):
			var mid: Vector2 = sc._at(line, cum, s)
			n += 1
			var over := 99.0                     # (how far its side is past the asphalt of the street it is on: at a corner, of either)
			for sg in MapData.segs:
				if int(sg.road["k"]) != 2 and mid.distance_squared_to(sg.a) < 3600.0:
					over = minf(over, mid.distance_to(MapData.seg_point(sg, mid)) + BusEscena.WIDE / 2.0 - MapData.fitted_hw(sg))
			worst = maxf(worst, over)
			if over > 0.45:
				off += 1
				where_off.append(roundi(s - float(r["stop"])))
			s += 2.0
		var gap: float = ((st[1] as Vector2) - (r["door"] as Vector2)).dot(r["k"])
		var along: float = absf(((st[1] as Vector2) - (r["door"] as Vector2)).dot(r["f"]))
		print("viaje: coach at %s: comes %.0f m, goes %.0f m, %d of %d spots off the asphalt, its door %.2f m from you and %.2f m along" % [st[0], float(r["stop"]) - float(r["from"]), float(r["out_to"]) - float(r["out_from"]), off, n, gap, along])
		if off > 0:
			print("viaje: coach at %s: off the asphalt at %s m from its stop, %.2f m at the most" % [st[0], str(where_off), worst])
		if off * 10 > n or worst > 1.2 or gap < 0.4 or gap > 3.5 or along > 0.3 or float(r["stop"]) - float(r["from"]) < 15.0 or float(r["out_to"]) - float(r["out_from"]) < 15.0:
			bad.append(st[0])
	if station:
		var r2: Dictionary = sc.route_station()
		if r2.is_empty() or float(r2["back"]) < 0.0:
			bad.append("station: no lane")
		else:
			var gap2: float = ((r2["stand"] as Vector2) - (r2["door"] as Vector2)).length()
			print("viaje: coach at the station: comes %.0f m along the lane into its bay, backs %.0f m out and goes %.0f m; its door %.2f m from you" % [float(r2["stop"]) - float(r2["from"]), float(r2["stop"]) - float(r2["back"]), float(r2["out_to"]) - float(r2["out_from"]), gap2])
			if gap2 < 1.0 or gap2 > 2.6 or float(r2["stop"]) - float(r2["from"]) < 15.0 or float(r2["out_to"]) - float(r2["out_from"]) < 15.0:
				bad.append("station")
	T._check(bad.is_empty(), "the coach has a way to every stop%s, on the asphalt, its door before where you wait and its side clear of you (wrong: %s)" % [" and into the station's bay" if station else "", str(bad)])

## A start after one that died reading Camuñas (viaje.gd MARK, Sistemas's conditions, 13 Dec 2026): the save that says
## Camuñas goes on in Madridejos, written again as Madridejos's, and is told why; a second time, with one word more.
## And a start that did not die goes to Camuñas as ever (the legs before this one).
func _died_checks(V, home: Dictionary) -> void:
	var VS = V.get_script()
	var slot_file: String = g._slot_path(0)
	var kept: String = FileAccess.get_file_as_string(slot_file)
	VS.mark_test = PREFIX
	for junk in [VS.MARK, VS.FALLOS]:
		if FileAccess.file_exists(PREFIX + junk):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PREFIX + junk))
	for n: int in [1, 2]:
		VS.mark("camunas")                           # (what a trip there leaves while the town is read)
		var marked: bool = FileAccess.get_file_as_string(PREFIX + VS.MARK) == "camunas"
		VS.died = "?"
		VS.look_died()                               # (the next start looks, once)
		var knew: bool = VS.died == "camunas" and not FileAccess.file_exists(PREFIX + VS.MARK) and VS.fails("camunas") == n
		var d: Dictionary = home.duplicate(true)
		d["town"] = "camunas"
		d["at"] = [10.0, 20.0, 0.0]
		d["car"] = {"kind": "z15", "paint": 0, "hp": 100.0, "fuel": 1.0, "p": [12.0, 20.0, 0.0]}
		var f := FileAccess.open(slot_file, FileAccess.WRITE)
		f.store_string(JSON.stringify(d))
		f.close()
		g._continue(0)
		await T._frames(30)
		var now: Dictionary = _file(true)
		var said: String = g.hud.toast_label.get_parsed_text()
		var word: String = Loc.t("t_viaje_fallo_camunas" if n == 1 else "t_viaje_fallo2_camunas")
		T._check(marked and knew and VS.died == "", "a trip to Camuñas leaves its mark, and the start after one that died there knows it (%d so far), once" % VS.fails("camunas"))
		T._check(not V.going and not V.visiting() and MapData.town == "" and not MapData.viaje.has("trip") and g.phase in ["play", "free"] and g.chavisca,
			"so the save that says Camuñas goes on in Madridejos, no trip (%s)" % g.phase)
		T._check(not now.has("town") and not now.has("at") and not now.has("car") and int(now.get("money", -1)) == int(home.get("money", -2)),
			"written again as Madridejos's own, without the place and the car it had there")
		T._check(said.contains(word), "and told why («%s»)" % said)
	var SalidaS = load("res://scripts/salida_android.gd")      # (how the last process ended, as Android tells it: viaje.gd look_died())
	var soon: int = int(Time.get_unix_time_from_system() * 1000.0) + 5000      # (an end after the mark was left)
	var ends: Array = [[{"known": true, "reason": 2, "importance": 400, "status": 9, "time_ms": soon}, "", "closed by the phone while it was put away"],
		[{"known": true, "reason": 10, "importance": 100, "status": 0, "time_ms": soon}, "", "stopped by the player"],
		[{"known": true, "reason": 11, "importance": 100, "status": 0, "time_ms": soon}, "", "swiped away by the player"],
		[{"known": true, "reason": 3, "importance": 100, "status": 0, "time_ms": soon}, "camunas", "killed for want of memory on the screen"],
		[{"known": true, "reason": 2, "importance": 100, "status": 9, "time_ms": soon}, "camunas", "killed on the screen"],
		[{"known": true, "reason": 5, "importance": 400, "status": 11, "time_ms": soon}, "camunas", "fallen, though put away"],
		[{"known": true, "reason": 6, "importance": 400, "status": 0, "time_ms": soon}, "camunas", "hung, though put away"],
		[{"known": true, "reason": 2, "importance": 400, "status": 9, "time_ms": soon - 3600000}, "camunas", "an end put away, but an hour before this trip"],
		[{"known": false}, "camunas", "ended no one knows how"]]
	var ends_bad: Array = []
	var n0: int = VS.fails("camunas")
	var counted := 0
	for e in ends:
		SalidaS.fake = e[0]
		VS.mark("camunas")
		VS.died = "?"
		VS.look_died()
		if String(e[1]) != "":
			counted += 1
		if VS.died != String(e[1]) or FileAccess.file_exists(PREFIX + VS.MARK) or VS.fails("camunas") != n0 + counted:
			ends_bad.append(e[2])
	SalidaS.fake = null
	VS.died = ""
	T._check(ends_bad.is_empty(), "a game closed by the phone while put away, or by the player, on its way to Camuñas is no death; one killed on the screen is, one fallen or hung wherever it was, and one no one can tell or told of another time (wrong: %s)" % str(ends_bad))
	VS._guard(g.get_tree())                          # (what a trip puts under the window while the town is read: the game's own node is not there yet)
	var guard = g.get_tree().root.get_node_or_null("ViajeGuard")
	T._check(guard != null, "a trip leaves its guard under the window, there while the town is read")
	if guard != null:
		VS.mark("camunas")
		guard.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		var lifted: bool = not FileAccess.file_exists(PREFIX + VS.MARK)
		guard.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		var back_on: bool = FileAccess.get_file_as_string(PREFIX + VS.MARK) == "camunas"
		guard.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		T._check(lifted and back_on, "a phone's game put away while a town is read lifts the mark (a swipe off the recent ones is no death), and back in the game it is on again (%s, %s)" % [str(lifted), str(back_on)])
		guard.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
		T._check(not FileAccess.file_exists(PREFIX + VS.MARK), "the window closed by hand while a town is read leaves no mark: that is no death")
		VS.unmark()
		guard.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		guard.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		T._check(not FileAccess.file_exists(PREFIX + VS.MARK), "and with no trip under way putting the game away and back leaves no mark")
	for junk in [VS.MARK, VS.FALLOS]:
		if FileAccess.file_exists(PREFIX + junk):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PREFIX + junk))
	VS.mark_test = ""
	VS.died = ""
	var back := FileAccess.open(slot_file, FileAccess.WRITE)
	back.store_string(kept)
	back.close()

func _file(chavisca: bool) -> Dictionary:
	var path := "%s%s1.json" % [PREFIX, "chavisca_" if chavisca else ""]
	if not FileAccess.file_exists(path):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}

## the keys in which two saves differ
func _diff(a: Dictionary, b: Dictionary) -> Array:
	var out: Array = []
	for k in a:
		if not b.has(k) or JSON.stringify(a[k]) != JSON.stringify(b[k]):
			out.append(k)
	for k in b:
		if not a.has(k):
			out.append(k)
	out.sort()
	return out

func _gate_checks(words: String) -> void:
	var V = g.viaje
	var ok: bool = V != null and V.gates.size() == 1
	var gp := Vector2.ZERO
	var road := ""
	var out_of := true
	if ok:
		var gt: Dictionary = V.gates[0]
		gp = gt["p"]
		var r: Dictionary = MapData.nearest_road(gp, true)
		road = String(r["seg"].road.get("n", ""))
		out_of = g.limite != null and (g.limite.outside(gp) or g.limite.outside(gp - (gt["out"] as Vector2) * 60.0))
		var said := ""
		for c in (gt["node"] as Node3D).get_children():
			if c is Label3D:
				said = (c as Label3D).text
		ok = said == words and absf(MapData.height(gp) - (gt["node"] as Node3D).position.y) < 0.01
	T._check(ok and not out_of, "the gate «%s» stands across the %s at (%.0f, %.0f), inside the town's limit (%s), posts %.1f m either side" % [
		words, road, gp.x, gp.y, str(not out_of), float(V.gates[0]["post"]) if ok else 0.0])
	if ok and T.shots:
		var gt2: Dictionary = V.gates[0]
		var o: Vector2 = gt2["out"]
		await T._view_at(MapData.at(gp - o * 34.0 + Vector2(-o.y, o.x) * 3.0, 4.0), MapData.at(gp, 3.2), "viaje_puerta_%s" % words.to_lower().replace("ñ", "n"), 55.0)

## every page of the pause menu that another leads to, built as the player would open it (prueba_camunas.gd _menus):
## [how many pages, every item's text]
func _pause_pages() -> Array:
	g._open_pause()
	await T._frames(4)
	var seen := {"pause": true}
	var todo: Array = ["pause"]
	var texts: Array = []
	while not todo.is_empty() and seen.size() < 80:
		var id: String = todo.pop_front()
		var page = g._menu_page(id)
		if not (page is Dictionary):
			continue
		for it in (page as Dictionary).get("items", []):
			if not (it is Dictionary):
				continue
			texts.append(String(it.get("text", "")))
			var act = it.get("do")
			if act is Callable and (act as Callable).get_method() == "_goto":
				for arg in (act as Callable).get_bound_arguments():
					if arg is String and not seen.has(arg) and not (arg in ["main", "coop", "update", "update_dl"]):
						seen[arg] = true
						todo.append(arg)
	g._close_pause()
	await T._frames(4)
	return [seen.size(), texts]

## in a car before the gate, and through it
func _drive_through(c, hp: float, fuel: float) -> bool:
	var gt: Dictionary = g.viaje.gates[0]
	var o: Vector2 = gt["out"]
	if g.in_car != null and g.in_car != c:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	c.place((gt["p"] as Vector2) - o * 30.0, atan2(o.x, o.y))
	g.player.p = c.p
	g.player.sync()
	if g.in_car != c:
		g._enter_car(c)
	c.hp = hp
	c.fuel = fuel
	await T._frames(20)
	var pr: String = ""
	for i in range(900):
		c.set_speed(o * 16.0)
		await T._frames(1)
		if g.viaje.going:
			return true
	T._check(false, "driving at the gate takes you through (blocked: «%s», %.0f m from it)" % [g.viaje.blocked(), c.p.distance_to(gt["p"])])
	return false

## What the game's own systems do in a town to travel to, on a visit with a story save's things (phase 3: "what
## works in Camuñas"): no pumps and no garage, a car that gives up, an arrest, the phone, a night gone by, the drone.
## Everything a visit may write to the save (viaje.gd ALLOW) is put back as it was, and you where you stood.
func _visit_systems() -> void:
	var V = g.viaje
	var was_p: Vector2 = g.player.p
	var was_h: float = g.player.h
	var was := {"money": g.money, "clock": g.clock, "weekday": g.weekday, "day_n": g.day_n}
	T._check(g.gasolina == null and g.garages.is_empty() and g.rescate != null and g.camara != null and V.car_ref == null and V.own_car() == g.paca_car and g.faint_spot() == g.home_spot and MapData.room_at(g.home_spot) > 0.3,
		"on a visit there are no pumps and no garage (%s, %d), but the rescue and the video camera are there; off the bus, your car is the one by the clock; a faint or a rescue leaves you where the town's game begins, clear of its walls (%.2f m of room)" % [str(g.gasolina), g.garages.size(), MapData.room_at(g.home_spot)])
	# the phone: nobody of Madridejos rings you there
	g.llamadas.ring({"npc": "koke", "lines": "viaje_prueba"})
	await T._frames(20)
	T._check(g.phone_call == null and g.llamadas.queue.is_empty(), "nobody rings you there: a call asked for is neither on the line nor waiting (%s, %d waiting)" % [str(g.phone_call), g.llamadas.queue.size()])
	# the car by the clock: no tank to empty; it breaks as anywhere, and there is no garage for it
	var c = g.paca_car
	var own: bool = c != null and is_instance_valid(c)
	var fuel_ok := false
	var broke := false
	var told := ""
	if own:
		var c_at: Array = [c.p, c.h]
		g._enter_car(c)
		await T._frames(10)
		var fuel0: float = c.fuel
		var fwd := Vector2(sin(c.h), cos(c.h))
		for i in range(45):
			c.set_speed(fwd * 3.0)
			await T._frames(1)
		c.set_speed(Vector2.ZERO)
		await T._frames(6)
		fuel_ok = absf(c.fuel - fuel0) < 0.0001 and g.hud.gauge.fuel < 0.0 and g.in_car == c
		g._damage(c, 99999.0)
		await T._frames(6)
		told = g.hud.toast_label.get_parsed_text()
		broke = c.broken() and told.contains(Loc.t("t_broken"))
		T._check(fuel_ok and broke, "the car by the clock spends no fuel there and its gauge shows none (%s); wrecked, it says to find another (%s: «%s»)" % [str(fuel_ok), str(broke), told])
		# caught there: no barracks, so the old way -- the fine, and at the wheel of that car, mended, where the town's game begins
		g.money = 300
		var fine: int = g.fine_for(300)
		g.busted()
		var t0 := Time.get_ticks_msec()
		while g.hud.fade.modulate.a > 0.05 and Time.get_ticks_msec() - t0 < 6000:
			await T._frames(2)
		await T._frames(10)
		var cp: Vector2 = g.checkpoint.get("p", Vector2.INF)
		var rd: Dictionary = MapData.nearest_road(c.p)
		var on_road: float = float(rd["seg"].hw) - (c.p - (rd["p"] as Vector2)).length()
		T._check(g.money == 300 - fine and g.in_car == c and not c.broken() and c.p.distance_to(cp) < 3.0 and on_road > 0.0 and not g.cine_lock and g.phase in ["play", "free"] and g.hud.fade.modulate.a <= 0.05 and MapData.town == "camunas" and V.visiting(),
			"caught there, with no barracks: the fine (%d €), and you are at the wheel of the car by the clock, mended, on the street where the town's game begins (%.1f m from it, %.1f m inside its asphalt), still on the visit" % [fine, c.p.distance_to(cp), on_road])
		g._pause_save()
		await T._frames(4)
		var sv: Dictionary = _file(false)
		var scar = sv.get("car")
		T._check(int(sv.get("money", -1)) == 300 - fine and scar is Dictionary and String((scar as Dictionary).get("kind", "")) == String(c.kind) and String(sv.get("town", "")) == "camunas",
			"and the save has the fine paid and that car as yours (%s)" % str(scar))
		c.set_speed(Vector2.ZERO)
		g._exit_car()
		c.repair()
		c.place(c_at[0], c_at[1])
		c.park()
	else:
		T._check(false, "a visit has a car by where the town's game begins")
	g.player.p = was_p
	g.player.h = was_h
	g.player.sync()
	await T._frames(6)
	# a night gone by: the day turns, with none of Madridejos's days' things to wake
	g.set_time(23.985)
	var t1 := Time.get_ticks_msec()
	while g.day_n == int(was["day_n"]) and Time.get_ticks_msec() - t1 < 15000:
		await T._frames(2)
	await T._frames(20)
	T._check(g.day_n == int(was["day_n"]) + 1 and g.weekday == (int(was["weekday"]) + 1) % 7 and g.clock < 1.0 and g.phase in ["play", "free"] and V.visiting(),
		"midnight goes by there and the day turns (day %d, weekday %d, %.2f h), the visit going on" % [g.day_n, g.weekday, g.clock])
	# the drone a story save has: in the bag, up over the town, and back
	var dr = g.dron
	var row: bool = dr != null and g.inventario.key_items().any(func(it): return String(it.get("id", "")) == "dron")
	var giver: bool = g.npcs.any(func(n): return String(n.id) == "dronero")
	var up := false
	var flew := 0.0
	var high := 0.0
	var down := false
	if dr != null:
		var hud_was: bool = g.hud_hidden
		var foot_was: int = g.foot_cam
		var far_was: float = g.cam.far
		var near_was: float = g.cam.near
		up = dr.toggle() and dr.on
		await T._frames(6)
		var p0: Vector3 = dr.pos
		Input.action_press("forward")
		Input.action_press("interact")
		await T._frames(60)
		Input.action_release("forward")
		Input.action_release("interact")
		await T._frames(4)
		flew = Vector2(dr.pos.x - p0.x, dr.pos.z - p0.z).length()
		high = dr.pos.y - p0.y
		var cam_on: bool = g.cam.global_position.distance_to(dr.pos) < 0.5 and g.hud_hidden
		var stood: bool = g.player.p.distance_to(was_p) < 0.3
		if T.shots:
			dr.pitch = -0.5
			await T._frames(10)
			await T._shot("viaje_1_dron")
		_press("handbrake")
		await T._frames(90)
		down = not dr.on and g.hud_hidden == hud_was and g.foot_cam == foot_was and g.cam.global_position.distance_to(MapData.at(g.player.p, 1.6)) < 14.0 \
			and is_equal_approx(g.cam.far, far_was) and is_equal_approx(g.cam.near, near_was)
		T._check(row and not giver and dr.n == null and up and flew > 3.0 and high > 2.0 and cam_on and stood and down,
			"whoever has the drone flies it over Camuñas too: in the bag (%s), no giver there (%s); up, it flies %.1f m on and %.1f m higher with the camera on it (%s) while you stand still (%s), and the handbrake brings the view back, the camera seeing as far as it did (%s; far %.0f m, near %.2f m)" % [str(row), str(not giver), flew, high, str(cam_on), str(stood), str(down), g.cam.far, g.cam.near])
	else:
		T._check(false, "a town to travel to has the drone's engine (pueblo.gd)")
	# the Juani's video camera, if the save has it: up through your own eyes, and put away
	g.stats["camara"] = true
	var cam_row: bool = g.inventario.key_items().any(func(it): return String(it.get("id", "")) == "camara")
	var foot0: int = g.foot_cam
	var rec: bool = g.camara.toggle() and g.camara.on
	await T._frames(20)
	var eyes: bool = g.foot_cam == 1 and g.camara.visible
	var no_dron: bool = dr == null or not dr.can()
	if T.shots:
		await T._shot("viaje_1_camara")
	var put: bool = g.camara.toggle() and not g.camara.on
	await T._frames(10)
	T._check(cam_row and rec and eyes and no_dron and put and g.foot_cam == foot0 and not g.camara.visible,
		"the video camera works there too: in the bag (%s), up through your own eyes (%s, %s), no drone meanwhile (%s), and put away as you were (%s)" % [str(cam_row), str(rec), str(eyes), str(no_dron), str(put)])
	g.stats.erase("camara")
	# stuck, off the bus with the story's save: the helicopter leaves you at the Reloj with the car by the clock in the
	# street, and the visit's slate, clock and save are the story's as they were
	var z = g.paca_car
	var z_at: Array = [z.p, z.h]
	var si_file: int = int(_file(false).get("si", -1))
	g.money = 300
	g.rescate.speed = 4.0
	g.rescate.start()
	var t2 := Time.get_ticks_msec()
	while g.rescate.on and Time.get_ticks_msec() - t2 < 60000:
		if g.dlg != null:
			await T._skip_dialog(false)
		await T._frames(2)
	g.rescate.speed = 1.0
	await T._frames(50)
	var zr: Dictionary = MapData.nearest_road(z.p)
	var z_in: float = float(zr["seg"].hw) - (z.p - (zr["p"] as Vector2)).length()
	var slate: String = g.hud.obj_text.text
	g._pause_save()
	await T._frames(4)
	var sv2: Dictionary = _file(false)
	T._check(not g.rescate.on and g.player.p.distance_to(g.home_spot) < 0.5 and g.in_car == null and g.money == 250 and not g.cine_lock and g.cam_fixed == null and g.phase in ["play", "free"] and V.visiting()
			and z_in > 0.6 and int(zr["seg"].road.get("paved", 0)) == 0 and not z.broken() and z.p.distance_to(g.player.p) < 45.0,
		"«Estoy atascado» off the bus, with the story's save: you are at the foot of the Reloj, 50 € paid, the car by the clock by the kerb of a street for cars (%.0f m from you, %.1f m inside its asphalt)" % [z.p.distance_to(g.player.p), z_in])
	T._check(not g.hud.bare and slate == String(Loc.t(V.obj())) and g._obj_free() == "obj_visita_camunas" and int(sv2.get("si", -2)) == si_file and int(sv2.get("money", -1)) == 250 and String(sv2.get("town", "")) == "camunas",
		"and the visit's slate still says what it said («%s»), the save the story's own mission (step %d) with the rescue paid" % [slate, int(sv2.get("si", -2))])
	z.place(z_at[0], z_at[1])
	z.park()
	g.player.p = was_p
	g.player.h = was_h
	g.player.sync()
	await T._frames(6)
	for k in was:
		g.set(k, was[k])
	g.set_time(float(was["clock"]))
	g._refresh_counts()
	g.police.reset()
	await T._frames(6)

## Arrived in your own car (the user, 12 Dec 2026, «Sí, actívalas»): caught, it is that car you are given back, not the
## one by the clock; and «Estoy atascado» leaves you at the foot of the Reloj with it in the street, for 50 €. You end
## at its wheel where you were, with the money you had.
func _own_car() -> void:
	var V = g.viaje
	var c = V.car_ref
	var money0: int = g.money
	if c == null or not is_instance_valid(c) or g.in_car != c:
		T._check(false, "arrived by the road, the car you came in is the visit's own")
		return
	var c_at: Array = [c.p, c.h]
	var hp0: float = c.hp
	# caught at the wheel of another
	c.set_speed(Vector2.ZERO)
	g._exit_car()
	var other = g.paca_car
	var o_at: Array = [other.p, other.h]
	g._enter_car(other)
	await T._frames(6)
	g.money = 300
	var fine: int = g.fine_for(300)
	g.busted()
	var t0 := Time.get_ticks_msec()
	while g.hud.fade.modulate.a > 0.05 and Time.get_ticks_msec() - t0 < 6000:
		await T._frames(2)
	await T._frames(10)
	var cp: Vector2 = g.checkpoint.get("p", Vector2.INF)
	T._check(V.own_car() == c and other != c and g.in_car == c and c.p.distance_to(cp) < 3.0 and not c.broken() and g.money == 300 - fine and is_instance_valid(other) and V.visiting()
			and not g.cars.any(func(o): return o != c and is_instance_valid(o) and (o.p as Vector2).distance_to(c.p) < 3.2),
		"caught there at the wheel of another car, you are given back the one you came in (%s), mended, where the town's game begins (%.1f m), on no other car (the one by the clock %.1f m away), the fine paid (%d €)" % [String(c.kind), c.p.distance_to(cp), c.p.distance_to(other.p), fine])
	# stuck somewhere: 112 and the helicopter
	c.set_speed(Vector2.ZERO)
	g._exit_car()
	var far: Dictionary = V.Paradas.stops[2]
	g.player.p = far["p"]
	g.player.sync()
	await T._frames(10)
	g.money = 300
	var could: bool = g.rescate.can()
	g.rescate.speed = 1.0 if T.shots else 4.0
	g.rescate.start()
	var began: bool = g.rescate.on
	var t1 := Time.get_ticks_msec()
	var said: Array = []
	while g.rescate.on and Time.get_ticks_msec() - t1 < 60000:
		if g.dlg != null:
			said.append(String(g.dlg["lines"][0]))
			await T._skip_dialog(false)
		if T.shots and g.rescate.stage == "rope" and not said.has("foto"):
			said.append("foto")
			await T._shot("viaje_5_rescate_cuerda")
		await T._frames(2)
	g.rescate.speed = 1.0
	await T._frames(50)
	var rd: Dictionary = MapData.nearest_road(c.p)
	var inside: float = float(rd["seg"].hw) - (c.p - (rd["p"] as Vector2)).length()
	var setts: bool = int(rd["seg"].road.get("paved", 0)) != 0
	var toast: String = g.hud.toast_label.get_parsed_text()
	var cam_d: float = g.cam.global_position.distance_to(MapData.at(g.player.p, 1.6))
	T._check(cam_d > 3.0, "and the camera has room behind you there, not on your head against the tower (%.1f m from you)" % cam_d)
	T._check(could and began and not g.rescate.on and said.size() >= 2 and g.player.p.distance_to(g.home_spot) < 0.5 and g.in_car == null and not g.cine_lock and g.cam_fixed == null and g.phase in ["play", "free"] and g.hud.fade.modulate.a <= 0.05 and V.visiting() and MapData.town == "camunas",
		"«Estoy atascado» there: 112 answers, the helicopter comes, and you are at the foot of the Reloj (%.1f m from where the town's game begins), your hands yours and the visit going on" % g.player.p.distance_to(g.home_spot))
	T._check(c.p.distance_to(g.player.p) < 45.0 and inside > 0.6 and not setts and not c.broken() and g.money == 250 and toast.contains(String(Loc.t("t_rescate_camunas")).substr(0, 20)) and not toast.contains("Paca")
			and not g.cars.any(func(o): return o != c and is_instance_valid(o) and (o.p as Vector2).distance_to(c.p) < 3.0),
		"with the car you came in mended by the kerb of a street for cars (%.0f m from you, %.1f m inside its asphalt, on no other car), 50 € paid, and it says so in the town's own words («%s»)" % [c.p.distance_to(g.player.p), inside, toast])
	if T.shots:
		await T._shot("viaje_5_rescate")
	g._pause_save()
	await T._frames(4)
	var sv: Dictionary = _file(true)
	var at: Array = sv.get("at", [0, 0, 0])
	T._check(int(sv.get("money", -1)) == 250 and Vector2(float(at[0]), float(at[1])).distance_to(g.home_spot) < 0.6 and sv.get("car") is Dictionary and String((sv["car"] as Dictionary).get("kind", "")) == String(c.kind),
		"and the save has the rescue paid, you at the Reloj and that car yours")
	other.place(o_at[0], o_at[1])
	other.park()
	c.place(c_at[0], c_at[1])
	c.hp = hp0
	g._enter_car(c)
	g.money = money0
	g._refresh_counts()
	g.police.reset()
	g._pause_save()
	await T._frames(10)

func _real(leg: int) -> void:
	var V = g.viaje
	BusEscena.quick = 1.0 if T.shots else 3.0    # (with pictures: at its own pace)
	match leg:
		0:      # Madridejos, the title: a story game, and the bus to Camuñas
			_note("real", true)
			MapData.viaje["prefix"] = PREFIX
			g.save_prefix = PREFIX
			for mode in [false, true]:
				g.chavisca = mode
				for i in range(3):
					if FileAccess.file_exists(g._slot_path(i)):
						DirAccess.remove_absolute(ProjectSettings.globalize_path(g._slot_path(i)))
			g.chavisca = false
			T._check(V != null and V.can_go("camunas") and not V.visiting(), "Madridejos knows of a town to travel to (Camuñas's map is with the game)")
			g.slot = 0
			g.menu.close()
			g.start_game(g._idx(STEP))
			await T._frames(20)
			await _gate_checks("CAMUÑAS")
			if g.eventos != null:
				g.eventos.set_paused(true)
			g.money = 137
			g.stats["estacion"] = true
			for k in ["agenda", "tatus", "kebab_llave", "dron"]:      # (what a game that far has: the Agenda, a name on the Padrón, P.C., saffron, people met; and the drone)
				g.stats[k] = true
			g.stats["nombre"] = "Prudencia"
			g.pc = 55
			g.saffron = 4
			for who in ["alberto", "maruja", "eusebio", "fonsi"]:
				if g.named.has(who):
					g.folk.meet(who)
			g.arreglos.begin()
			g._save(g.save_si)
			await T._frames(10)
			var before: Dictionary = _file(false)
			_note("before", JSON.stringify(before))
			var free: String = V.blocked()
			var si_was: int = g.si
			g.si = si_was + 1
			var mid: String = V.blocked()
			var gt0: Dictionary = V.gates[0]            # (and through the gate in the middle of a mission: nothing stops the car, it says why, and you stay)
			var car0 = g.paca_car
			if g.in_car != car0:
				g._enter_car(car0)
			car0.place((gt0["p"] as Vector2) - (gt0["out"] as Vector2) * 22.0, atan2((gt0["out"] as Vector2).x, (gt0["out"] as Vector2).y))
			await T._frames(10)
			var hp0: float = car0.hp
			for i in range(240):
				car0.set_speed((gt0["out"] as Vector2) * 25.0)
				await T._frames(1)
				if (car0.p - (gt0["p"] as Vector2)).dot(gt0["out"]) > 25.0:
					break
			var past: float = (car0.p - (gt0["p"] as Vector2)).dot(gt0["out"])
			T._check(past > 20.0 and not V.going and absf(car0.hp - hp0) < 0.01 and MapData.town == "" and g.hud.toast_label.get_parsed_text().contains(Loc.t("t_viaje_mision")),
				"in the middle of a mission the gate's curtain is no wall: at 90 km/h the car goes through unhurt (%.0f m past it, bodywork %.0f), stays in Madridejos and is told why" % [past, car0.hp])
			car0.set_speed(Vector2.ZERO)
			g.si = si_was
			await T._frames(300)                         # (the edge of the map is near: back before its count ends)
			T._check(free == "" and mid == "t_viaje_mision" and int(before.get("si", -1)) == g._idx(STEP) and not before.has("town"),
				"a story game at the start of a mission may travel («%s»), in the middle of one it may not («%s»); its save is Madridejos's (step %s)" % [free, mid, str(before.get("si"))])
			await _bus_extras(car0)
			# the station's ticket window
			var es = g.world.get("estacion")
			var d = es.dentro
			if g.in_car != null:
				g.in_car.set_speed(Vector2.ZERO)
				g._exit_car()
			g.taquilla._t = 0.0
			g.set_time(12.0)
			g.taquilla.tick(0.1)
			g.player.p = d.door_out
			g.player.sync()
			await T._frames(4)
			g._use_door(true, d)
			await T._frames(6)
			g.player.p = d.client_spot
			g.player.h = d.client_h
			g.player.sync()
			g.taquilla._t = 0.0
			g.taquilla.tick(0.1)
			await T._frames(4)
			g.talk_to(g.taquilla.n)
			await T._frames(3)
			var first: Array = g._ask["options"] if g._ask != null else []      # (Sistemas's, 12 Dec: round the town, or out of it)
			for i in range(first.size()):
				if String(first[i][0]) == Loc.t("bus_afuera"):
					g._ask_pick(i)
					break
			await T._frames(4)
			var opts: Array = g._ask["options"] if g._ask != null else []
			var pick := -1
			for i in range(opts.size()):
				if String(opts[i][0]) == Loc.t("bus_a_camunas") % V.FARE:
					pick = i
			T._check(pick >= 0 and first.size() == 3, "the ticket seller asks round the town or out of it (%s), and out of it she sells Camuñas, %d € (%s)" % [str(first.map(func(o): return o[0])), V.FARE, str(opts.map(func(o): return o[0]))])
			if pick < 0:
				return
			_note("clock", g.clock)
			var rt: Array = []
			for id in ["cementerio", "garcilaso"]:
				var at_s: Array = g.autobuses.stop_at(id)
				if not at_s.is_empty():
					rt.append([id, at_s[0], at_s[1]])
			await _routes(rt, true)
			_next(1)
			var n_b: int = BusEscena.of(g).played
			g._ask_pick(pick)
			await T._frames(3)
			await T._skip_dialog(false)
			var film: Array = await _film("viaje_bus_sube_estacion", n_b)
			T._check(film[0] and film[1] == "sube_estacion" and film[2] and film[3] and not g.player.visible,
				"the ticket bought, the coach comes along the lane into its bay, its door opens, you get on and it backs out and goes, to black (%.1f s; never seen, it cannot be skipped: %s)" % [film[4], str(film[3])])
			await _wait_gone()
		1:      # Camuñas, off the bus: a visit
			var film1: Array = await _film("viaje_bus_baja_parada")
			await _settle()
			T._check(film1[0] and film1[1] == "baja_parada" and film1[2] and BusEscena.seen("baja_parada"),
				"in Camuñas the coach pulls up at the shelter by the crossroads, its door opens, you get off and it drives away (%.1f s)" % film1[4])
			var before: Dictionary = JSON.parse_string(String(_noted("before", "{}")))
			var stop := {}
			for st in V.Paradas.stops:
				if String(st["id"]) == V.Paradas.ARRIVE:
					stop = st
			T._check(MapData.town == "camunas" and V.visiting() and V.arrived == "bus" and not stop.is_empty() and g.player.p.distance_to(stop.get("p", Vector2.INF)) < 0.6 and g.in_car == null,
				"the coach gone, the game is in Camuñas and you stand at the shelter by the crossroads (%s, %.1f m from it)" % [V.arrived, g.player.p.distance_to(stop.get("p", Vector2.INF))])
			_map_check("camunas", "bus", "Madridejos", "Camuñas")
			T._check(g.chavisca and g.money == 134 and not g.hud.bare and g.hud.toast_label.get_parsed_text().contains(Loc.t("t_viaje_bus_camunas")) and g.phase in ["play", "free"] and g._obj_free() == "obj_visita_camunas" and absf(angle_difference(g.cam_yaw, float(stop.get("h", 0.0)) + PI)) < 0.1,
				"there is only walking about here (as the Modo Golismeo), with the story's money less the ticket (%d €), the little map and the clock on" % g.money)
			var rt1: Array = []
			for st in V.Paradas.stops:
				rt1.append([st["id"], st["p"], st["h"]])
			await _routes(rt1, false)
			var touched: Array = []
			for st in V.Paradas.stops:           # (and against what stands in each street: houses, shelters, lamps)
				var r_s: Dictionary = BusEscena.of(g)._route("parada", [st["p"], float(st["h"])])
				var hit_st: Array = _sweep(BusEscena.of(g), r_s)
				print("viaje: sweep, %s: %s; over where you wait: %s; cars on it: %s" % [st["id"], str(hit_st), str(_sweep(BusEscena.of(g), r_s, 1 | 16, (r_s["k"] as Vector2) * 2.6)), str(_sweep(BusEscena.of(g), r_s, 2))])
				if not hit_st.is_empty():
					touched.append(st["id"])
			var off_c: Array = []
			for st in V.Paradas.stops:
				off_c.append(_off_stops(BusEscena.of(g), BusEscena.of(g)._route("parada", [st["p"], float(st["h"])])))
			T._check(off_c.max() <= float(g.props.RAMP_OFF_STOP) - TRAILER_REACH, "the coach's ways past Camuñas's shelters keep within %s m of them, the trailers %.0f m off" % [str(off_c.map(func(x): return snappedf(x, 0.1))), float(g.props.RAMP_OFF_STOP)])
			var near_ramp := INF
			for sp in g.props.coach_stops():
				for r in g.props.ramps:
					near_ramp = minf(near_ramp, (r["p"] as Vector2).distance_to(sp))
			T._check(g.props.coach_stops().size() == V.Paradas.stops.size() and near_ramp >= 55.0, "no tipped trailer is left on the stretch a shelter's coach runs along (the nearest %.0f m from one of %d stops; %d trailers in town)" % [near_ramp, g.props.coach_stops().size(), g.props.ramps.size()])
			T._check(touched.is_empty(), "past each of Camuñas's shelters the coach touches nothing of the street (touched at: %s)" % str(touched))
			# a scene seen once can be cut short, and leaves everything as the whole scene does
			var sc = BusEscena.of(g)
			var far_st: Dictionary = V.Paradas.stops[2]
			var was_p: Vector2 = g.player.p
			var was_h: float = g.player.h
			var got: Array = [false]
			var began: bool = sc.alight("parada", [far_st["p"], float(far_st["h"])], func(): got[0] = true)
			var t_sk := Time.get_ticks_msec()
			while sc.on and sc.t < 1.2 and Time.get_ticks_msec() - t_sk < 8000:
				await T._frames(1)
			var could: bool = sc.can_skip
			var cut: bool = sc.skip()
			t_sk = Time.get_ticks_msec()
			while (sc.on or g.hud.fade.modulate.a > 0.05) and Time.get_ticks_msec() - t_sk < 8000:
				await T._frames(1)
			await T._frames(10)
			T._check(began and could and cut and got[0] and sc.skipped and not sc.on and sc.coach == null and g.player.visible and g.player.p.distance_to(far_st["p"]) < 0.1 and not g.cine_lock and not g.escenas.on and g.cine_fov == 0.0 and g.traffic.extra.is_empty(),
				"seen once, the scene can be cut short with the action key (%s, %s): you are at the stop, the coach gone, your hands yours and the screen clear" % [str(could), str(cut)])
			g.player.p = was_p
			g.player.h = was_h
			g.player.sync()
			await T._frames(4)
			var bad: Array = []
			for st in V.Paradas.stops:
				var rd: Array = V.Paradas._road_by(st["p"])
				var off: float = absf(((st["p"] as Vector2) - (rd[0] as Vector2)).dot(Vector2(-(rd[1] as Vector2).y, (rd[1] as Vector2).x))) - float(rd[2])
				print("viaje: shelter %s: you stand %.2f m off the asphalt, %.2f m of room, shelter %.1f m from the road's middle" % [st["id"], off, MapData.room_at(st["p"]), ((st["at"] as Vector2) - (rd[0] as Vector2)).length()])
				if off < 0.25 or MapData.room_at(st["p"]) < 0.3:
					bad.append(st["id"])
			T._check(V.Paradas.stops.size() == 3 and bad.is_empty(), "Camuñas has its three shelters, and before each you stand on the pavement, off the asphalt and clear of the walls (wrong: %s)" % str(bad))
			var now: Dictionary = _file(false)
			var left: Dictionary = JSON.parse_string(JSON.stringify(V.wrote))      # (what Madridejos wrote as the coach left, as a file gives it back)
			var df: Array = _diff(left, now)
			var allowed: Array = (V.ALLOW as Array) + ["town", "at", "car"]
			T._check(String(now.get("town", "")) == "camunas" and now.get("at") is Array and df.all(func(k): return k in allowed) and int(now.get("si", -1)) == int(before.get("si", -2)) and now.has("folk") and left.has("folk"),
				"the save is still the story's as Madridejos left it, word for word but for %s: it says Camuñas and where you stand" % str(df))
			_note("left", JSON.stringify(left))
			await _gate_checks("MADRIDEJOS")
			await T._frames(90)
			var pc_test = load("res://scripts/prueba_camunas.gd").new()      # (every page of the pause menu, with a story save that has the Agenda and the P.C.)
			pc_test.T = T
			pc_test.g = g
			var pages: Array = await _pause_pages()
			T._check(pages[0] >= 2 and (pages[1] as Array).has(Loc.t("m_stuck")) and not (pages[1] as Array).has(Loc.t("m_minigames")) and not (pages[1] as Array).has(Loc.t("m_comunidad")) and (pages[1] as Array).has(Loc.t("m_save")),
				"the pause menu's pages are built there for a story save with the Agenda (%d pages): no Agenda of Madridejos's people, no minigames; its Save and «Estoy atascado» are there" % pages[0])
			g._set_map(true)
			await T._frames(20)
			var map_up: bool = g.map_open
			g._set_map(false)
			await T._frames(6)
			g.inventario.toggle()
			await T._frames(12)
			var inv_up: bool = g.inventario.open
			if inv_up:
				g.inventario.close()
			await T._frames(6)
			T._check(map_up and not g.map_open and inv_up and not g.inventario.open and g.phase in ["play", "free"] and g.pc == 55 and g.saffron == 4 and String(g.stats.get("nombre", "")) == "Prudencia",
				"the big map and the inventory open and shut there (%s, %s), with the story's P.C., saffron and name as they were (%d, %d, %s)" % [str(map_up), str(inv_up), g.pc, g.saffron, str(g.stats.get("nombre"))])
			await _visit_systems()
			var off_road: Array = []                     # (each shelter's corners and where you wait, against the nearest street of any name)
			for st in V.Paradas.stops:
				var spots: Array = [st["p"]] + ((st["node"].yard as Array) if is_instance_valid(st["node"]) else [])
				for q: Vector2 in spots:
					var r: Dictionary = MapData.nearest_road(q)
					var gap: float = (q - (r["p"] as Vector2)).length() - float(r["seg"].hw)
					if gap < 0.15:
						off_road.append("%s %.2f m (%s)" % [st["id"], gap, String(r["seg"].road.get("n", ""))])
			T._check(off_road.is_empty(), "no shelter, nor where you wait at it, is on the asphalt of any street (on it: %s)" % str(off_road))
			if T.shots:
				await T._shot("viaje_1_llegada_bus")
			# the pause menu, and its Save, at another shelter
			var other: Dictionary = V.Paradas.stops[1]
			g.player.p = other["p"]
			g.player.sync()
			await T._frames(12)
			var pr: String = V.prompt()
			g._open_pause()
			await T._frames(6)
			var paused: bool = g.paused
			if paused:
				g._close_pause()
			await T._frames(4)
			g._pause_save()
			await T._frames(4)
			var kept: Dictionary = _file(false)
			var at: Array = kept.get("at", [0, 0, 0])
			T._check(pr.contains(str(V.FARE)) and V.bus_back() and Vector2(float(at[0]), float(at[1])).distance_to(other["p"]) < 0.5 and int(kept.get("si", -1)) == int(before.get("si", -2)) and JSON.stringify(kept.get("folk")) == JSON.stringify(left.get("folk")) and JSON.stringify(kept.get("stats")) == JSON.stringify(left.get("stats")),
				"at any of its shelters the bus back is offered («%s»); the pause menu opens (%s) and its Save keeps the story's save with where you are now" % [pr, str(paused)])
			g.autosave_test = true                       # (the autosave of every two hours, there: the same save, never the visit's own step)
			g._auto_due = true
			var autos: int = g.autosaves
			g._autosave_tick()
			g.autosave_test = false
			await T._frames(4)
			var auto: Dictionary = _file(false)
			T._check(g.autosaves == autos + 1 and int(auto.get("si", -1)) == int(before.get("si", -2)) and String(auto.get("town", "")) == "camunas" and not bool(auto.get("chavisca", true)) and JSON.stringify(auto.get("stats")) == JSON.stringify(left.get("stats")),
				"the autosave there writes the story's own save too: its mission (step %d, not the visit's %d), its mode and its things, with the town" % [int(auto.get("si", -1)), g.save_si])
			_next(2)
			g._quit_to_menu()
			await _wait_gone()
		2:      # Madridejos's title, the game left in Camuñas: Continuar
			var d: Dictionary = _file(false)
			T._check(MapData.town == "" and g.phase == "title" and g.menu.visible and String(d.get("town", "")) == "camunas",
				"leaving for the main menu from Camuñas brings Madridejos's title back (phase %s); the save says Camuñas" % g.phase)
			g.chavisca = false
			_next(3)
			g.menu.open("slots")
			var book = g.menu.book
			T._check(book != null and book.selected == 0 and book._clock, "the book shows the Reloj for the Camuñas save")
			await g._open_saved(0)
			T._check(book != null and book.loading and book.get_parent().get_parent() == g.get_tree().root,
				"the selected page stays up while changing towns")
			await _wait_gone()
		3:      # Camuñas again, from the title; back by the gate, in a car
			await _settle()
			T._check(not g.get_tree().root.has_node("PartidasCarga"), "the book closes after resuming in Camuñas")
			var d: Dictionary = _file(false)
			var at: Array = d.get("at", [0, 0, 0])
			T._check(MapData.town == "camunas" and V.visiting() and V.arrived == "load" and g.player.p.distance_to(Vector2(float(at[0]), float(at[1]))) < 0.6,
				"Continuar on a save left in Camuñas loads Camuñas, and you stand where you saved (%s, %.1f m off)" % [V.arrived, g.player.p.distance_to(Vector2(float(at[0]), float(at[1])))])
			_next(4)
			if await _drive_through(g.paca_car, 77.0, 0.5):
				await _wait_gone()
		4:      # Madridejos by the road, the story as it was; then a Modo Golismeo game drives to Camuñas
			await _settle()
			var before: Dictionary = JSON.parse_string(String(_noted("before", "{}")))
			var now: Dictionary = _file(false)
			var left: Dictionary = JSON.parse_string(String(_noted("left", "{}")))
			var df: Array = _diff(left, now)
			var back: Array = _diff(left, JSON.parse_string(JSON.stringify(V.wrote)))
			var allowed: Array = (V.ALLOW as Array) + ["town"]
			print("viaje: the story's save as it left Madridejos against what Camuñas sent back differs in %s; against the one made again on arriving, in %s" % [str(back), str(df)])
			var c = g.in_car
			var arr: Array = V._gate_arrival("camunas")
			_map_check("", "car", "Camuñas", "Madridejos")
			T._check(MapData.town == "" and not V.visiting() and V.arrived == "car" and c != null and String(c.kind) == "z15" and absf(c.hp - 77.0) < 1.0 and absf(c.fuel - 0.5) < 0.05 and not arr.is_empty() and c.p.distance_to(arr[0]) < 6.0,
				"through Camuñas's gate you are in Madridejos, at the wheel of the car you came in, on the Autovía (%s; %.0f of bodywork, %.2f of a tank)" % [V.arrived, c.hp if c != null else -1.0, c.fuel if c != null else -1.0])
			T._check(not g.chavisca and g.si == g._idx(STEP) and g.money == 134 and g.stats.has("estacion") and g.named.has("paca") and not now.has("town") and not now.has("at") and back.all(func(k): return k in allowed),
				"and the story is where it was: the same mission (step %d), its money less the ticket (%d €), the save Camuñas sent back the same but for %s" % [g.si, g.money, str(back)])
			if T.shots:
				await T._shot("viaje_4_llegada_coche")
			print("viaje: the story's clock %.2f at leaving, %.2f back" % [float(_noted("clock", 0.0)), g.clock])
			g._quit_to_menu()
			await T._frames(20)
			g.chavisca = true
			g.slot = 0
			g.menu.close()
			g._chavisca_begin()
			await _settle()
			g.money = 50
			g._save(g.save_si)
			await T._frames(6)
			T._check(g.chavisca and V.blocked() == "" and _file(true).has("si"), "a Modo Golismeo game may travel too («%s»)" % V.blocked())
			_next(5)
			if await _drive_through(g.paca_car, 60.0, 0.8):
				await _wait_gone()
		5:      # Camuñas by the road, Golismeo; back by bus from the shelter
			await _settle()
			var arr: Array = V._gate_arrival("")
			var c = g.in_car
			T._check(MapData.town == "camunas" and V.visiting() and V.arrived == "car" and c != null and absf(c.hp - 60.0) < 1.0 and not arr.is_empty() and c.p.distance_to(arr[0]) < 6.0 and V.path.ends_with("chavisca_1.json") and g.hud.bare and g._obj_free() == "obj_chavisca",
				"through Madridejos's gate you are on Camuñas's stretch of the Autovía, in your car (%s), the game's save its Golismeo one" % V.arrived)
			if T.shots:
				await T._shot("viaje_5_llegada_coche")
			var d: Dictionary = _file(true)
			T._check(d.get("car") is Dictionary and String((d["car"] as Dictionary).get("kind", "")) == "z15" and String(d.get("town", "")) == "camunas", "and the save keeps the car you have there")
			await _own_car()
			g.in_car.set_speed(Vector2.ZERO)
			g._exit_car()
			var stop: Dictionary = V.Paradas.stops[0]
			g.player.p = stop["p"]
			g.player.h = float(stop["h"])
			g.player.sync()
			await T._frames(100)
			if T.shots:
				g.cam_yaw = float(stop["h"]) + PI
				await T._frames(30)
				await T._shot("viaje_5_parada")
			var pr: String = V.prompt()
			g.money = 2
			var poor: bool = not V.go() and not V.going and g._ask == null
			g.money = 50
			g.interact()                                 # (the button, as it is pressed: it asks first)
			await T._frames(4)
			var asked: bool = g._ask != null and (g._ask["options"] as Array).size() == 2 and not V.going and g.money == 50
			if g._ask != null:
				g._ask_pick(1)                           # (no: you stay, nothing paid)
			await T._frames(60)
			var stayed: bool = not V.going and g.money == 50 and g.phase in ["play", "free"] and g._ask == null
			_next(6)
			g.interact()
			await T._frames(4)
			if g._ask != null:
				g._ask_pick(0)
			var film5: Array = await _film("viaje_bus_sube_parada")
			var went: bool = V.going
			T._check(film5[0] and film5[1] == "sube_parada" and film5[2] and not g.player.visible, "the coach comes down the street to the shelter, you get on and it goes, to black (%.1f s)" % film5[4])
			T._check(poor and asked and stayed and went and g.money == 47 and pr.contains("Madridejos"), "at the shelter the button offers the bus back («%s»): not with 2 € (%s); it asks first (%s), no leaves you there with your money (%s), yes costs %d (%s)" % [pr, str(poor), str(asked), str(stayed), V.FARE, str(went)])
			if went:
				await _wait_gone()
		_:      # Madridejos by bus, Golismeo
			var film6: Array = await _film("viaje_bus_baja_estacion")
			await _settle()
			T._check(film6[0] and film6[1] == "baja_estacion" and film6[2], "at Madridejos's station the coach comes into its bay, you get off on the platform and it backs out and goes (%.1f s)" % film6[4])
			var spot: Array = V.bus_spot()
			T._check(MapData.town == "" and V.arrived == "bus" and g.chavisca and g.money == 47 and not spot.is_empty() and g.player.p.distance_to(spot[0]) < 0.6 and g.in_car == null,
				"and the bus sets you down on the platform of Madridejos's station (%.0f m from its door), the Golismeo game going on with %d € (%s)" % [g.player.p.distance_to(g.world.estacion.door), g.money, V.arrived])
			T._check(MapData.room_at(g.player.p) > 0.3, "clear of its walls (%.2f m of room)" % MapData.room_at(g.player.p))
			if T.shots:
				await T._shot("viaje_6_llegada_estacion")
			var d: Dictionary = _file(true)
			T._check(not d.has("town") and not d.has("at") and not d.has("car") and JSON.parse_string(JSON.stringify(V.wrote)).get("town") == "madridejos",
				"the save Camuñas sent back said Madridejos, and the one made on arriving is Madridejos's own again")
			print("viaje: after three round trips, memory %.0f MB static, %.0f MB video" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
			await _died_checks(V, d)
