extends RefCounted
## The self-test's mode `camunas` (python tools/run_tests.py camunas pueblo=camunas): Matritellus opened on a town to
## travel to instead of Madridejos (ImportarCoconia, 11 Dec 2026; the first of them Camuñas, brought from Coconia,
## whose own test `coconia` this is: prueba_coconia.gd there). Played as a player would: from the title a new game of
## the free mode, the creator as it comes, out on the street, across the town by car along the street graph from one
## end to the other, a stretch on foot, another station on the radio, saved, back to the title and continued.
##
## It knows no town: no name, no coordinate. Whatever it needs it asks the map for (MapData). Any error of a script
## fails it (the runner counts them). With `shots`, pictures of the town in godot/shots/camunas_*.png.

var T                           # the self-test's node: _check, _frames
var g                           # the game

const CRUISE := 12.0            # m/s on a straight
const CORNER := 4.5             # m/s round a sharp corner
const STUCK_S := 6.0            # seconds without getting on before the car is put back on the route
const TOWN_ROOM := 14.0         # a street's node with a building this near is "in the town" (MapData.clr)

func run(t) -> void:
	T = t
	g = t.g
	if OS.get_cmdline_user_args().has("--careta"):      # `camunas careta`: «Una careta pa'l Eusebio», from Madridejos, there and back (prueba_careta.gd)
		await preload("res://scripts/prueba_careta.gd").new().run(T)
		return
	if OS.get_cmdline_user_args().has("--viaje"):       # `camunas pueblo=camunas viaje`: from town to town inside one run (prueba_viaje.gd)
		if not await preload("res://scripts/prueba_viaje.gd").new().run(T):
			return
	T._check(MapData.town != "", "the game was opened on a town to travel to (--pueblo=...: \"%s\")" % MapData.town)
	T._check(MapData.town_segs.size() > 50 and MapData.town_reach > 200.0, "the map has a town to measure: %d stretches of street with houses, %.0f m of them, its middle at (%.0f, %.0f), %.0f m to its farthest" % [
		MapData.town_segs.size(), MapData.town_len, MapData.town_centre.x, MapData.town_centre.y, MapData.town_reach])
	T._check(g.world != null and g.world.get("plaza") == null and g.world.get("coop") == null and g.get("kebab") == null and g.named.is_empty(),
		"none of Madridejos's places built by hand, shops or people is here (%d people with a name)" % g.named.size())
	var Det = load("res://scripts/detalles.gd")
	T._check(g.props.tags.is_empty() and int(Det.placed) == 0 and g.world.get_node_or_null("ToroOsborne") == null and g.get("siluetas") == null and g.flowers.all(func(f): return String(f.get("id", "")) == "camunas_iglesia") and g.flowers.size() <= 1,
		"nor what Madridejos has set by hand in its streets: the peñas' paint, its bins and signs, the bull, its saffron (%d tags, %d things, %d flowers: Camuñas hides one of its own behind its church)" % [g.props.tags.size(), int(Det.placed), g.flowers.size()])
	if OS.get_cmdline_user_args().has("--corpus"):      # `camunas pueblo=camunas corpus`: the Pecados y Danzantes, and nothing else
		await _corpus()
		return
	print("camunas: at the title, memory %.0f MB static, %.0f MB video" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	for i in range(3):                           # (no saves of an earlier run: the self-test's own slots)
		g.chavisca = true
		if FileAccess.file_exists(g._slot_path(i)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(g._slot_path(i)))
	g.chavisca = false
	await _new_game()
	if not (g.phase in ["play", "free"]):
		return
	_town_checks()
	var sitios = preload("res://scripts/prueba_camunas_sitios.gd").new(T)      # (what is built by hand here: the houses, the clock's tower, its square, the church, the fiesta)
	sitios._casas_checks()
	sitios._reloj_checks()
	sitios._plaza_checks()
	sitios._iglesia_checks()
	if OS.get_cmdline_user_args().has("--suelos"):      # `camunas pueblo=camunas suelos`: is data/<town>/aceras_suelos.json current? (read only: the
		await T._aceras_suelos(false)            # self-test's own writer keeps Madridejos's file, so it is never asked to write here)
		print("camunas: suelos -- what counts here are the two lines that say the file is current; the two checks that want over 1000 slabs and 1000 floors are Madridejos's sizes and fail in a town this small")
		return
	if T.shots:                                  # `camunas pueblo=camunas shots`: what the town looks like
		await _pictures()
		if OS.get_cmdline_user_args().has("--solofotos"):
			return
	await _menus()
	await _drive_across()
	await _walk()
	await _save_and_continue()
	print("camunas: after the drive, memory %.0f MB static, %.0f MB video" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	_release()

func _item(page: String, text: String):
	for it in g._menu_page(page)["items"]:
		if String(it.get("text", "")) == text and it.has("do"):
			return it["do"]
	return null

## the title's menu, as a player goes through it: (the free mode's page, where there is one,) Nueva partida, the
## creator as it comes, the name on the roll, and whatever is said before you are let go
func _new_game() -> void:
	T._check(g.phase == "title" and g.menu.visible, "the game boots to its title and its main menu (phase %s)" % g.phase)
	var page := "main"
	var new_game = _item(page, Loc.t("menu_new"))
	if new_game == null:
		var free = _item("main", Loc.t("menu_chavisca"))
		if free != null:
			free.call()
			await T._frames(3)
			page = String(g.menu.page)
			new_game = _item(page, Loc.t("menu_new"))
	T._check(new_game != null, "the menu has a Nueva partida (page %s)" % page)
	if new_game == null:
		return
	new_game.call()
	var guard := 0
	while g.phase != "creator" and guard < 200:
		if g.phase == "prologue":
			g._story_next()
		await T._frames(2)
		guard += 1
	T._check(g.phase == "creator" and g.player != null and g.player.visible, "a new game opens the character creator, with you in it (phase %s)" % g.phase)
	if g.phase != "creator":
		return
	await T._frames(10)
	g._creator_input("right")                    # (one thing changed and put back: the creator answers)
	g._creator_input("left")
	await T._frames(4)
	g._finish_creator()
	guard = 0
	while not (g.phase in ["play", "free"]) and guard < 900:
		await T._frames(2)
		guard += 1
		var roll = g.get("padron")
		if roll != null and roll.active and not roll.signed:
			roll.type_text("Prueba")
			roll.sign_up()
		if g.dlg != null:
			g.dialog_advance()
	await T._frames(20)
	T._check(g.phase in ["play", "free"] and g.in_car == null and g.player.visible and g.dlg == null,
		"the creator done, you are out in the street on foot (phase %s, in a car %s, talk %s)" % [g.phase, g.in_car != null, g.dlg != null])

## nothing heaped up at the map's origin (a place asked for by a name the map does not have comes back as (0, 0)),
## and everything where a town has it: you by a street, cars parked, neighbours about
func _town_checks() -> void:
	var here: Vector2 = g.player.p
	var road: Dictionary = MapData.nearest_road(here)
	var off: float = (road["p"] as Vector2).distance_to(here)
	T._check(off < 14.0, "you stand by a street (%.1f m from the middle of the nearest one)" % off)
	var hit := PhysicsRayQueryParameters3D.create(MapData.at(here, 30.0), MapData.at(here, -30.0), 1)
	var floor_hit: Dictionary = g.get_world_3d().direct_space_state.intersect_ray(hit)
	T._check(not floor_hit.is_empty() and absf(float(floor_hit["position"].y) - g.player.global_position.y) < 1.5,
		"there is ground under your feet (%s)" % ("none" if floor_hit.is_empty() else "%.2f m below" % (g.player.global_position.y - float(floor_hit["position"].y))))
	var cars_origin := 0
	for c in g.cars:
		if (c.p as Vector2).length() < 3.0:
			cars_origin += 1
	var folk_origin := 0
	var folk_out := 0
	for n in g.npcs:
		if not is_instance_valid(n) or n.away:
			continue
		folk_out += 1
		if (n.p as Vector2).length() < 3.0:
			folk_origin += 1
	T._check(g.cars.size() >= 10 and cars_origin <= 1, "cars are parked about the town, not heaped at the map's origin (%d cars, %d at the origin)" % [g.cars.size(), cars_origin])
	T._check(folk_out >= 10 and folk_origin <= 1, "neighbours are about, not heaped at the map's origin (%d out, %d at the origin)" % [folk_out, folk_origin])
	var heaped := 0                              # (two cars on the same spot: a place that was not found, or parked twice)
	for i in range(g.cars.size()):
		for j in range(i + 1, g.cars.size()):
			if (g.cars[i].p as Vector2).distance_to(g.cars[j].p) < 1.0:
				heaped += 1
	T._check(heaped == 0, "no two cars stand on the same spot (%d pairs)" % heaped)
	T._check(g.traffic != null and g.police != null and g.hud != null and g.hud.play_ui.visible, "the traffic, the police and the HUD are there")
	var mend := 0                                # (the map's fuel stations and garages: props.gd _place_repairs)
	for e in g.props.repairs:
		if (e["p"] as Vector2).length() > 3.0 and MapData.road_edge_dist(e["p"]) < 12.0:
			mend += 1
	T._check(mend >= 1, "there is somewhere to mend the car, by a street (%d repair points, %d of them by one)" % [g.props.repairs.size(), mend])
	var low := 0                                 # (MapData.sunk: the pavements are drawn 6 cm under the ground the cars drive on)
	var asked := 0
	for sg in MapData.town_segs:
		if int(sg.road.get("paved", 0)) != 0 or sg.a.distance_to(sg.b) < 20.0:
			continue
		var q: Vector2 = (sg.a + sg.b) / 2.0 + (sg.b - sg.a).normalized().orthogonal() * (MapData.fitted_hw(sg) + 1.0)
		asked += 1
		if MapData.sunk(q) < -0.03:
			low += 1
	if MapData._slab_v.is_empty():               # (no house built by hand has laid its pavement yet: nobody is set down anywhere, map_data.gd sunk)
		print("camunas: PENDING the houses built by hand (%d on the map) have laid no pavement: people are not set down on any (%d of %d spots)" % [MapData.houses.size(), low, asked])
	else:
		T._check(low * 4 > asked, "people are set down on the pavements, not left in the air over them (%d of %d spots a metre in from the kerb)" % [low, asked])

## every page of the pause menu that another leads to, built as the player would open it: none may ask for somebody
## or something this town does not have (an error of a script fails the run), nor offer Madridejos's minigames
func _menus() -> void:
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
	T._check(seen.size() >= 2 and texts.has(Loc.t("m_stuck")) and not texts.has(Loc.t("m_minigames")) and not texts.has(Loc.t("m_comunidad")) and g.unlocked.is_empty(),
		"the pause menu's pages are built without asking for anything of Madridejos's (%d pages: %s): «Estoy atascado» is there (the town's own rescue: pueblo.gd, viaje.gd bring_car), no Agenda of Madridejos's people and no minigame of its own (%d open)" % [seen.size(), ", ".join(seen.keys()), g.unlocked.size()])
	# caught by the police: no barracks here to come out of; the fine, and back in the car where the game began
	var had: int = g.money
	g.busted()
	await T._frames(30)
	T._check((g.phase == "play" or g.phase == "free") and g.in_car == g.paca_car and g.money <= had and not g.cine_lock,
		"caught by the police there is no scene at Madridejos's barracks: the fine (%d of %d euros) and back in the car where the game began" % [had - g.money, had])

## the two ends of the town: of the streets' nodes cars can use with houses by them, the farthest from their middle,
## and the farthest from that one
## pictures of the town as it stands, from where you start and from the air (only with `shots`)
func _v3(p: Vector2, up: float) -> Vector3:
	return Vector3(p.x, MapData.height(p) + up, p.y)

func _pictures() -> void:
	var here: Vector2 = g.player.p
	var c: Vector2 = MapData.town_centre
	var r: float = maxf(MapData.town_radius, 200.0)
	await T._frames(120)                         # (the camera settled behind you, as the game is seen once it has begun)
	await T._shot("camunas_1_inicio")
	await T._view_at(_v3(here + Vector2(-26, 18), 11.0), _v3(here, 1.5), "camunas_2_ayuntamiento", 60.0)
	await T._view_at(_v3(here + Vector2(4, 30), 2.0), _v3(here + Vector2(0, -40), 3.0), "camunas_3_calle", 65.0)
	await T._view_at(_v3(c + Vector2(0, r * 1.5), r * 0.75), _v3(c, 0.0), "camunas_4_pueblo_sur", 55.0)
	await T._view_at(_v3(c + Vector2(-r * 1.3, -r * 0.6), r * 0.45), _v3(c, 0.0), "camunas_5_pueblo_oeste", 55.0)
	await T._view_at(_v3(c + Vector2(r * 0.25, r * 0.15), 60.0), _v3(c + Vector2(-r * 0.2, -r * 0.3), 0.0), "camunas_6_tejados", 60.0)
	var pz = g.world.cam_plaza                   # (what is built by hand: the clock's square towards the church, and the church from before each of its doors)
	if pz != null:
		await T._view_at(MapData.at(pz._m(-5.6, 1.2), 2.3), MapData.at(pz._m(-30.0, 0.0), 3.4), "camunas_7_plaza", 64.0)
		await T._view_at(MapData.at(pz._m(-52.0, 9.0), 14.0), MapData.at(pz._m(-24.0, 0.0), 1.0), "camunas_8_plaza_aire", 62.0)
	for st in preload("res://scripts/camunas_paradas.gd").stops:      # (each bus shelter: from the road before it, and from along the pavement)
		var sp: Vector2 = st["at"]
		var sf := Vector2(sin(float(st["h"])), cos(float(st["h"])))
		var sx := Vector2(sf.y, -sf.x)
		await T._view_at(MapData.at(sp + sf * 7.5 + sx * 1.5, 1.9), MapData.at(sp, 1.4), "camunas_parada_%s_1" % st["id"], 60.0)
		await T._view_at(MapData.at(sp + sf * 4.0 - sx * 9.0, 2.2), MapData.at(sp, 1.6), "camunas_parada_%s_2" % st["id"], 60.0)
		await T._view_at(MapData.at(sp + sf * 14.0 + sx * 10.0, 16.0), MapData.at(sp, 0.5), "camunas_parada_%s_3" % st["id"], 60.0)
	var ig = g.world.cam_iglesia
	if ig != null and not ig.doors.is_empty():
		var mid := Vector2.ZERO
		for d: Vector2 in ig.doors:
			mid += d
		mid /= float(ig.doors.size())
		await _draws(pz, ig)
		for k in range(ig.doors.size()):         # (from the air, over each of its doors: from the street there is a house in the way)
			var d0: Vector2 = ig.doors[k]
			await T._view_at(MapData.at(d0 + (d0 - mid).normalized() * 22.0, 20.0), MapData.at(mid, 5.0), "camunas_9_iglesia_%d" % (k + 1), 62.0)

func _town_ends() -> Array:
	var seen := {}
	var list: Array = []
	for s in MapData.segs:
		if not MapData.drivable(s):
			continue
		for n in [s.na, s.nb]:
			if not seen.has(n) and float(MapData.clr[n]) < TOWN_ROOM:
				seen[n] = true
				list.append(n)
	if list.size() < 2:
		return []
	var mid := Vector2.ZERO
	for n in list:
		mid += MapData.nodes[n]
	mid /= float(list.size())
	var a: int = list[0]
	for n in list:
		if (MapData.nodes[n] as Vector2).distance_squared_to(mid) > (MapData.nodes[a] as Vector2).distance_squared_to(mid):
			a = n
	var b: int = list[0]
	for n in list:
		if (MapData.nodes[n] as Vector2).distance_squared_to(MapData.nodes[a]) > (MapData.nodes[b] as Vector2).distance_squared_to(MapData.nodes[a]):
			b = n
	return [MapData.nodes[a], MapData.nodes[b]]

func _release() -> void:
	for act in ["forward", "back", "left", "right", "run"]:
		Input.action_release(act)

## across the town at the wheel: the route the map gives between its two ends, driven with the player's own keys
## (forward, back, left, right) by looking a few metres ahead along it
func _drive_across() -> void:
	var ends: Array = _town_ends()
	T._check(ends.size() == 2, "the map has streets for cars from one end of the town to the other")
	if ends.size() == 2 and g.limite != null:
		var corner := Vector2(MapData.xmin + 60.0, MapData.zmin + 60.0)
		T._check(not g.limite.outside(ends[0]) and not g.limite.outside(ends[1]) and not g.limite.outside(MapData.town_centre) and g.limite.outside(corner),
			"the edge of the map is this town's, not Madridejos's: its two ends and its middle are inside, a corner of the map (%.0f m from the middle) is outside; the ends are %.0f and %.0f m from it, the circle %.0f" % [corner.distance_to(MapData.town_centre), (ends[0] as Vector2).distance_to(MapData.town_centre), (ends[1] as Vector2).distance_to(MapData.town_centre), g.limite.reach + 300.0])
	if ends.size() < 2:
		return
	var pts := PackedVector2Array([ends[0]])
	pts.append_array(MapData.path(ends[0], ends[1]))
	var total := 0.0
	var at_len := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		total += pts[i].distance_to(pts[i - 1])
		at_len.append(total)
	T._check(total > (ends[0] as Vector2).distance_to(ends[1]) * 0.99 and total > 300.0,
		"a route along the streets joins them (%.0f m of streets, %.0f m as the crow flies, %d corners)" % [total, (ends[0] as Vector2).distance_to(ends[1]), pts.size()])
	var car = null                               # the parked car nearest you: yours for the drive
	for c in g.cars:
		if c.broken() or g.cop_car(c):
			continue
		if car == null or (c.p as Vector2).distance_squared_to(g.player.p) < (car.p as Vector2).distance_squared_to(g.player.p):
			car = c
	T._check(car != null, "there is a parked car to take")
	if car == null:
		return
	var u0: Vector2 = (pts[1] - pts[0]).normalized()
	car.place(pts[0], atan2(u0.x, u0.y))
	await T._frames(10)
	g._enter_car(car)
	await T._frames(10)
	T._check(g.in_car == car and not g.player.visible and g.hud.speed_slot.visible, "you get into it (%s)" % String(car.kind))
	# the radio, while we are at the wheel
	var st0: int = Ambience.station
	var press := InputEventAction.new()
	press.action = "radio"
	press.pressed = true
	g._unhandled_input(press)
	await T._frames(6)
	T._check(Ambience.stations.size() >= 2 and Ambience.station != st0, "the radio key moves on to another station (%d stations; from %d to %d)" % [Ambience.stations.size(), st0, Ambience.station])
	var seg := 0
	var s := 0.0                                  # how far along the route
	var best_s := 0.0
	var still := 0.0
	var rescues := 0
	var took := 0.0
	var fastest := 0.0
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var limit: float = total / 3.0 + 90.0
	while took < limit:
		await g.get_tree().physics_frame
		took += dt
		if g.in_car != car:
			break
		if g.dlg != null:
			g.dialog_advance()
		if g.police.heat > 0.0 and not g.police_off():      # (a drive, not a chase: what it knocks over on the way is forgiven)
			g.police.reset()
		# where we are on the route: the nearest of the stretch we are on and the next few
		var bd := 1e12
		for k in range(seg, mini(seg + 4, pts.size() - 1)):
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(car.p, pts[k], pts[k + 1])
			var d: float = q.distance_squared_to(car.p)
			if d < bd - 0.01:
				bd = d
				seg = k
				s = at_len[k] + q.distance_to(pts[k])
		if (car.p as Vector2).distance_to(ends[1]) < 12.0 or s >= total - 6.0:
			break
		var speed: float = car.vel.length()
		fastest = maxf(fastest, speed)
		var aim: Vector2 = _along(pts, at_len, s + clampf(4.0 + speed * 0.9, 6.0, 14.0))
		var far: Vector2 = _along(pts, at_len, s + 26.0)
		var want: float = atan2(aim.x - car.p.x, aim.y - car.p.y)
		var err: float = angle_difference(car.h, want)
		var bend: float = absf(angle_difference(want, atan2(far.x - aim.x, far.y - aim.y))) if far.distance_to(aim) > 1.0 else 0.0
		var v_want: float = lerpf(CRUISE, CORNER, clampf(maxf(bend, absf(err)) / 0.9, 0.0, 1.0))
		_release()
		if absf(err) > 0.04:
			Input.action_press("left" if err > 0.0 else "right", clampf(absf(err) * 1.8, 0.15, 1.0))
		if speed < v_want:
			Input.action_press("forward", 1.0)
		elif speed > v_want + 2.5:
			Input.action_press("back", 1.0)
		if s > best_s + 0.5:
			best_s = s
			still = 0.0
		else:
			still += dt
		if still > STUCK_S or car.flipped():      # against something and going nowhere: back on the route, a little on
			rescues += 1
			still = 0.0
			var on: Vector2 = _along(pts, at_len, s + 12.0)
			var nxt: Vector2 = _along(pts, at_len, s + 16.0)
			var hu: Vector2 = (nxt - on).normalized() if nxt.distance_to(on) > 0.1 else u0
			car.place(on, atan2(hu.x, hu.y))
			car.set_speed(Vector2.ZERO)
			if car.broken():
				car.repair()
			for k in range(seg, pts.size() - 1):
				if at_len[k + 1] >= s + 12.0:
					seg = k
					break
			best_s = s + 12.0
	_release()
	var left: float = (car.p as Vector2).distance_to(ends[1])
	var allowed: int = 2 + int(total / 400.0)
	T._check(g.in_car == car and (left < 16.0 or s >= total - 8.0) and rescues <= allowed,
		"driven from one end of the town to the other with the player's keys: %.0f m of streets in %.0f s (top %.0f km/h), %.0f m from the far end; put back on the route %d times (%d allowed)" % [s, took, fastest * 3.6, left, rescues, allowed])
	car.set_speed(Vector2.ZERO)
	await T._frames(20)
	g._exit_car()
	await T._frames(20)
	T._check(g.in_car == null and g.player.visible and (g.player.p as Vector2).distance_to(car.p) < 8.0, "and you get out beside it")

## the point `d` metres along the route
func _along(pts: PackedVector2Array, at_len: PackedFloat32Array, d: float) -> Vector2:
	if d >= at_len[at_len.size() - 1]:
		return pts[pts.size() - 1]
	for k in range(1, pts.size()):
		if at_len[k] >= d:
			var l: float = at_len[k] - at_len[k - 1]
			return pts[k - 1].lerp(pts[k], (d - at_len[k - 1]) / l if l > 0.001 else 0.0)
	return pts[pts.size() - 1]

## a stretch on foot, along the street where you got out
func _walk() -> void:
	if g.in_car != null:
		return
	var road: Dictionary = MapData.nearest_road(g.player.p)
	var u: Vector2 = road["u"]
	var from: Vector2 = g.player.p
	var best := 0.0
	for way in [1.0, -1.0]:                      # (one way along the street, and if something is in it, the other)
		from = g.player.p
		var took := 0
		while took < T._tk(360):
			await g.get_tree().physics_frame
			took += 1
			g.cam_yaw = atan2(u.x * way, u.y * way)
			Input.action_press("forward", 1.0)
			if g.dlg != null:
				g.dialog_advance()
		Input.action_release("forward")
		best = maxf(best, (g.player.p as Vector2).distance_to(from))
		if best > 6.0:
			break
	await T._frames(10)
	T._check(best > 6.0 and absf(g.player.global_position.y - MapData.height(g.player.p)) < 2.5,
		"on foot along the street with the player's keys: %.1f m in six seconds, feet on the ground" % best)

## saved from the pause, back to the title, and continued: the same you, the same money, by a street
func _save_and_continue() -> void:
	g.money = 37
	var look: Array = g.look_sel.duplicate()
	g._open_pause()
	await T._frames(4)
	T._check(g.paused and g.menu.visible and g.menu.page == "pause", "the pause menu comes up")
	g._pause_save()
	g._close_pause()
	await T._frames(4)
	var saved = g._load_slot(g.slot)
	T._check(saved != null and int(saved.get("money", -1)) == 37 and saved.get("look") is Array and (saved["look"] as Array).size() == look.size(),
		"the game is saved to its slot (%s)" % g._slot_path(g.slot))
	if saved == null:
		return
	var was_slot: int = g.slot
	g._quit_to_menu()
	var guard := 0
	while g.phase != "press" and guard < 600:
		await T._frames(2)
		guard += 1
	g._title_go()
	guard = 0
	while not (g.phase == "title" and g.menu.visible) and guard < 300:
		await T._frames(2)
		guard += 1
	await T._frames(10)
	T._check(g.phase == "title" and g.menu.visible and g.in_car == null, "back to the title from the pause (phase %s)" % g.phase)
	g.money = 0
	if _item("main", Loc.t("menu_chavisca")) != null:      # (the free mode's saves are its own)
		_item("main", Loc.t("menu_chavisca")).call()
		await T._frames(3)
	g._continue(was_slot)
	guard = 0
	while not (g.phase in ["play", "free"]) and guard < 300:
		await T._frames(2)
		guard += 1
		if g.dlg != null:
			g.dialog_advance()
	await T._frames(20)
	var road: Dictionary = MapData.nearest_road(g.player.p)
	T._check(g.phase in ["play", "free"] and g.money == 37 and g.look_sel == look and g.in_car == null and (road["p"] as Vector2).distance_to(g.player.p) < 14.0,
		"Continuar brings the saved game back: your look, your 37 euros, on foot by a street (phase %s, %d euros)" % [g.phase, g.money])

## The Pecados y Danzantes (camunas_fiesta.gd), as Coconia's `--corpus` checked them: the morning played from the
## title at half past ten, each costume stood in the clock's square, and the checks of the fiesta, its crowd, what
## hangs in the square and the faces under the masks. With `shots`, a few pictures (godot/shots/camunas_corpus_*.png)
func _corpus() -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.clock = 10.5
	var fi = g.pecados
	T._check(fi != null and fi.on, "the fiesta is made in this town, and it is on")
	if fi == null:
		return
	await T._frames(45)                          # (as in a game: they are made a few at a tick, with the clock going)
	var pu0 = fi.publico
	var out := 0
	for f0 in fi.figs:
		out += 1 if f0.visible else 0
	fi.set_meta("as_played", fi.made == fi.N and pu0 != null and pu0.made == pu0.count() and out == fi.N)
	g.clock = 10.5
	fi.hold = 8.0                                # (the costumes first: the morning's crowd stays away till its own pictures)
	await T._frames(20)
	var pz = g.world.cam_plaza
	var Trajes = load("res://scripts/camunas_fiesta_trajes.gd")
	var stood: Array = []
	if pz != null and pz.floor_ring.size() >= 3:
		var face: float = atan2(pz.along.x, pz.along.y)      # (they look towards the clock)
		var fwd := Vector2(sin(face), cos(face))
		var cast := [["danzante", 0, true], ["danzante", 1, false], ["madama", 0, true], ["porra", 2, true], ["tambor", 0, true],
			["capitan", 0, true], ["alcalde", 0, true], ["cordel", 2, true],
			["pecado", 0, false], ["pecado", 1, false], ["pecado_mayor", 0, false], ["correa", 0, false], ["pecadilla", 0, false], ["escopetero", 0, true]]
		for ci in range(cast.size()):            # (the Danzantes in a row, the Pecados in another behind them)
			var f = Trajes.figure(g, cast[ci][0], cast[ci][1])
			f.p = pz._m(-14.0, (ci - 3.5) * 1.6) if ci < 8 else (pz._m(-20.0, (ci - 10) * 2.2) if ci < 13 else pz._m(-17.0, 0.0))
			f.h = face
			f.sync()
			Trajes.careta_up(f.get_meta("fiesta"), cast[ci][2])
			f.anim(false, 0.016, 0.0)
			Trajes.hold(f)
			stood.append(f)
		var mid: Vector2 = pz._m(-16.0, 0.0)
		if T.shots:
			for v in [["trajes", mid + fwd * 11.0, 2.4, 1.0, 62.0], ["trajes_espalda", mid - fwd * 12.0, 2.6, 1.0, 62.0]]:
				await _corpus_shot(String(v[0]), MapData.at(v[1], v[2]), MapData.at(mid, v[3]), v[4])
		for o in stood:
			o.visible = false
		if T.shots and fi.pz != null:
			var whole: float = fi.cordon_for
			var c0: float = fi.CORDONES[0]
			var run1: float = fi.RUN_FIRST + fi.RUN_EVERY          # (the Pecado Mayor's)
			# [what, seconds of the morning, the camera (along the square, across it, up), what it looks at, its angle]
			var scenes := [["llegada", 24.0, Vector3(-36.0, 4.0, 3.2), Vector3(-47.0, -4.0, 1.0), 62.0],
				["filas", 59.0, Vector3(-24.0, 0.0, 3.2), Vector3(-10.0, 0.0, 1.6), 55.0],
				["cordon", c0 + whole * 0.27, Vector3(-21.0, -3.0, 2.2), Vector3(-11.0, 0.0, 1.0), 60.0],
				["carrera_mayor", run1 + 3.6, Vector3(-27.0, -2.6, 1.3), Vector3(-31.75, 0.0, 1.7), 52.0],
				["aire", c0 + whole * 0.27, Vector3(-27.0, 24.0, 30.0), Vector3(-27.0, 0.0, 0.0), 60.0],
				["publico", run1 + 3.0, Vector3(-24.0, 16.0, 13.0), Vector3(-24.0, 0.0, 0.0), 62.0],
				["adornos", c0 + whole * 0.55, Vector3(-5.6, 1.2, 2.3), Vector3(-30.0, 0.0, 3.4), 64.0]]
			for sc in scenes:
				var hour: float = fi.FROM + float(sc[1]) / fi.HOUR
				g.clock = hour
				fi.pose_at(hour)
				var eye: Vector3 = sc[2]
				var aim: Vector3 = sc[3]
				await _corpus_shot(String(sc[0]), MapData.at(pz._m(eye.x, eye.y), eye.z), MapData.at(pz._m(aim.x, aim.y), aim.z), sc[4])
		fi.bare = false
		fi.hold = -1.0
	var sitios = preload("res://scripts/prueba_camunas_sitios.gd").new(T)
	sitios._corpus_checks(stood)
	sitios._fiesta_checks()
	sitios._publico_checks()
	sitios._adornos_checks()
	sitios._caras_checks()

func _corpus_shot(what: String, from: Vector3, to: Vector3, fov: float) -> void:
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.fov = fov
	cam.global_position = from
	cam.look_at(to)
	cam.current = true
	await T._frames(6)
	print("camunas: fiesta %s: %d draws, %d objects, %.0f MB static, %.0f MB video" % [what, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
	await T._shot("camunas_corpus_" + what)
	cam.queue_free()

## What each place built by hand costs to draw (the rule of the optimisation plan: about 300 draws a place in view):
## the frame's draw calls from the clock's foot looking down its square and from before the church, with everything
## and with each place hidden in turn (only in a window: the headless renderer draws nothing)
func _draws(pz, ig) -> void:
	if pz == null:
		return
	var views := [["down the square from the clock", MapData.at(pz._m(-5.6, 1.2), 2.3), MapData.at(pz._m(-30.0, 0.0), 3.4)],
		["from the square's far end to the clock", MapData.at(pz._m(-46.0, 0.0), 2.0), MapData.at(pz._m(-10.0, 0.0), 4.0)]]
	if ig != null and not ig.doors.is_empty():
		var d0: Vector2 = ig.doors[0]
		var mid := Vector2.ZERO
		for d: Vector2 in ig.doors:
			mid += d
		mid /= float(ig.doors.size())
		views.append(["before the church's door", MapData.at(d0 + (d0 - mid).normalized() * 9.0, 1.8), MapData.at(mid, 5.0)])
	var places := [["the clock", g.world.reloj], ["its square", g.world.cam_plaza], ["the church", g.world.cam_iglesia], ["the setts", g.world.cam_empedrado]]
	for v in views:
		var cam := Camera3D.new()
		g.add_child(cam)
		cam.fov = 64.0
		cam.global_position = v[1]
		cam.look_at(v[2])
		cam.current = true
		await T._frames(8)
		var all := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var line := "camunas: draws %s: %d with everything" % [v[0], all]
		for pl in places:
			var n = pl[1]
			if n == null or not (n is Node3D):
				continue
			(n as Node3D).visible = false
			await T._frames(6)
			line += "; %s %d" % [pl[0], all - int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))]
			(n as Node3D).visible = true
		print(line)
		cam.queue_free()
		await T._frames(2)
