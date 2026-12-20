extends RefCounted
## A town to travel to (the user, 11 Dec 2026: Camuñas, made in Coconia, as "otro sitio al que viajar"; "de momento
## solo paseo"). While MapData.town is not Madridejos's "", game.gd asks this for what it sets up in the streets in
## place of its own _setup_places_and_actors: you by where you arrive, a car by you, the town's parked cars and its
## anonymous neighbours, and the engines that ask nothing of a place (dogs, the padrón, skids, the edge, pickups, the
## garages the map has). None of Madridejos's people, shops, missions or sets is made: each of their engines stays
## null in game.gd, and whoever asks them looks first.
## It knows no town: whatever it needs it asks the map for (MapData.town_centre, town_segs, pois_of). How many cars and
## neighbours goes by how much street the town has (Coconia, 6 Dec 2026: the numbers were one town's).

const Chara = preload("res://scripts/chara.gd")
const Creator = preload("res://scripts/creator.gd")
const PerrosS = preload("res://scripts/perros.gd")
const PadronS = preload("res://scripts/padron.gd")
const DerrapeS = preload("res://scripts/derrape.gd")
const LimiteS = preload("res://scripts/limite.gd")
const PickupsS = preload("res://scripts/pickups.gd")
const TironesS = preload("res://scripts/tirones.gd")
const GarageS = preload("res://scripts/garage.gd")
const ChismesS = preload("res://scripts/chismes.gd")
const LlamadasS = preload("res://scripts/llamadas.gd")
const MarcasS = preload("res://scripts/marcas.gd")
const EntradasS = preload("res://scripts/entradas.gd")
const EscenasS = preload("res://scripts/escenas.gd")
const FumarS = preload("res://scripts/fumar.gd")
const PecadosS = preload("res://scripts/camunas_fiesta.gd")      # (Camuñas's fiesta: it stands by in a town without the clock's square)
const DronS = preload("res://scripts/dron.gd")
const CamaraS = preload("res://scripts/camara.gd")
const RescateS = preload("res://scripts/rescate.gd")
const CaretaS = preload("res://scripts/careta.gd")

## where you arrive: at the foot of the town clock, before its door, in a town that has one built (the user in
## Coconia, 7 Dec 2026: «convertir el reloj municipal de camuñas en la nueva zona de comienzo»; camunas_reloj.gd) --
## "stand" is that spot. Failing that, on a street cars use with houses by it, as near the town hall (or the middle
## of the town) as there is one. {the road's stretch where the car is left, "front": what it is before}
static func home(G) -> Dictionary:
	var at: Vector2 = MapData.town_centre
	var halls: Array = MapData.pois_of("townhall")
	var stand = null
	var reloj = G.world.reloj
	if reloj != null:
		at = reloj.where
		for out: float in [1.7, 1.4, 1.1]:          # (before its door: clear of the street and of every wall but the tower's own)
			var foot: Vector2 = reloj.spot(0.0, reloj.a0 + out)
			if stand == null and MapData.road_edge_dist(foot) > 0.55 and MapData.room_at(foot) > out - 0.2:
				stand = foot
	elif not halls.is_empty() and (halls[0] as Vector2).length() >= 40.0:
		at = halls[0]
	elif not halls.is_empty():
		at = Vector2.ZERO
	var bd := 1e12
	var park := at
	var setts: Array = []                        # (the streets paved in setts: the car is not left on one, nor on the crossing at its end)
	for s in MapData.segs:
		if int(s.road.get("paved", 0)) == 3:
			setts.append(s)
	for s in MapData.town_segs:
		if int(s.road.get("paved", 0)) != 0 or int(s.road["k"]) != 0:      # (not on a street paved for whoever walks)
			continue
		var spots: Array = [Geometry2D.get_closest_point_to_segment(at, s.a, s.b)]
		if not setts.is_empty():
			spots.clear()
			var n := maxi(1, int(s.a.distance_to(s.b) / 2.0))
			for k in range(n + 1):
				spots.append(s.a.lerp(s.b, float(k) / n))
		for q: Vector2 in spots:
			var d: float = q.distance_to(at)
			if d >= bd or setts.any(func(ps): return Geometry2D.get_closest_point_to_segment(q, ps.a, ps.b).distance_to(q) < 14.0):
				continue
			bd = d
			park = q
	var road: Dictionary = MapData.nearest_road(park)
	road["front"] = at
	if stand != null:
		road["stand"] = stand
	return road

static func _perp(v: Vector2) -> Vector2:
	return Vector2(-v.y, v.x)

static func actors(G) -> void:
	G._title_center = MapData.town_centre
	G._start = home(G)
	var st: Dictionary = G._start
	var su: Vector2 = st["u"]
	G.places = {"home": st}

	var player = Chara.new()
	G.player = player
	G.foot_cam = clampi(int(Settings.data.get("foot_cam", 0)), 0, 1)
	player.set_down = true
	G.add_child(player)
	player.setup(Creator.look(G.look_sel))
	player.collision_layer = 4
	player.collision_mask = G.ON_FOOT_MASK
	player.car_floor = G.car_floor_at
	var off: float = minf(st["seg"].hw + 1.0, maxf(1.0, MapData.side_room(st) - 0.7))
	var side := 1.0                      # (the pavement on the side of what you arrive before; failing that, where the houses are nearer)
	var front: Vector2 = st.get("front", st["p"])
	if front.distance_to(st["p"]) > 0.5:
		side = 1.0 if (front - (st["p"] as Vector2)).dot(_perp(su)) > 0.0 else -1.0
	elif MapData.room_at(st["p"] - _perp(su) * off) < MapData.room_at(st["p"] + _perp(su) * off):
		side = -1.0
	player.p = st["p"] + _perp(su) * side * off
	if st.has("stand"):
		player.p = st["stand"]
	G._home_pavement = player.p
	G.home_spot = player.p
	G.cam_yaw = atan2(su.x, su.y)
	if st.has("stand") and G.world.reloj != null:      # (before the clock's door, a box with its tree at each side: you look the way you walk off, out of it)
		G.cam_yaw = _open_yaw(player.p, atan2(G.world.reloj.door_out.x, G.world.reloj.door_out.y))
	G._face = atan2(su.x, su.y)

	G.paca_car = G._park_near(st["p"], 9.0, "z15", 0xf4f4f0)      # (the car by you)
	G._paca_boot = [G.paca_car.p, G.paca_car.h]
	var res: Array = MapData.town_segs
	for i in range(clampi(int(MapData.town_len / 600.0), 14, 90)):
		if res.is_empty():
			break
		var at: Vector2 = res.pick_random().a
		if at.distance_to(st["p"]) < 40.0:
			continue
		if G.cars.any(func(c): return c.p.distance_to(at) < 9.0):
			continue
		if MapData.garages.any(func(d): return Vector2(d["m"][0], d["m"][1]).distance_to(at) < 20.0):
			continue
		if G.world.sin_muebles.any(func(r): return r is Rect2 and (r as Rect2).has_point(at)):
			continue
		G._park_near(at, 2.0, G._park_make(), 0)
	await G._boot_breath()
	G.perros = PerrosS.new()
	G.perros.setup(G)
	G.careta = CaretaS.new()                    # («Una careta pa'l Eusebio»: the errand that comes here from Madridejos; its stall of masks is stood in the clock's square before the festival's crowd is)
	G.careta.setup(G)
	if G.pecados == null:                        # (the Pecados y Danzantes, every morning in the clock's square: the user, 11 Dec 2026)
		G.pecados = PecadosS.new()
		G.pecados.on = not OS.get_cmdline_user_args().has("--selftest") or OS.get_cmdline_user_args().has("--corpus") or OS.get_cmdline_user_args().has("--careta")      # (the self-test's checks and pictures of the town are of an ordinary morning)
		G.add_child(G.pecados)
	G.pecados.setup(G)
	await G._boot_breath()
	G.padron = PadronS.new()
	G.padron.setup(G)
	await G._boot_breath()
	G.derrape = DerrapeS.new()
	G.add_child(G.derrape)
	G.derrape.setup(G)
	await G._boot_breath()
	G.limite = LimiteS.new()
	G.add_child(G.limite)
	G.limite.setup(G)
	await G._boot_breath()
	G.pickups = PickupsS.new()
	G.add_child(G.pickups)
	G.pickups.setup(G)
	if not OS.get_cmdline_user_args().has("--tirones"):
		G.tirones = TironesS.new()
		G.add_child(G.tirones)
		G.tirones.setup(G)
	# the engines every game leans on, which ask nothing of a place when they are set up: the phone and its clock, the
	# green arrows, the short scenes, the shops' arrows (none here yet), smoking, gossip, and the pause menu's guides
	G.chismes = ChismesS.new()
	G.add_child(G.chismes)
	G.chismes.setup(G)
	G.llamadas = LlamadasS.new()
	G.add_child(G.llamadas)
	G.llamadas.setup(G)
	G.marcas = MarcasS.new()
	G.add_child(G.marcas)
	G.marcas.setup(G)
	G.entradas = EntradasS.new()
	G.add_child(G.entradas)
	G.entradas.setup(G)
	G.fumar = FumarS.new()
	G.fumar.setup(G)
	G.escenas = EscenasS.new()
	G.escenas.setup(G)
	G.paseos.setup(G)
	G.mapa_vistas.setup(G)
	G.comunidad.setup(G)
	G.apartes.setup(G)
	G.aceite_saltos.setup(G)                    # (asked every tick whether its mission is on: never, here)
	G.dron = DronS.new()                        # (whoever has the drone flies it over this town too: it is for seeing a map from the air. Its giver stands only in Madridejos: dron.gd)
	G.dron.setup(G)
	G.camara = CamaraS.new()                    # (and the video camera, whoever has it: it asks nothing of a place either. The user, 12 Dec 2026)
	G.camara.setup(G)
	G.rescate = RescateS.new()                  # («Estoy atascado» there too: the helicopter leaves you where the town's game begins, your car in the street: viaje.gd bring_car)
	G.rescate.setup(G)
	G.add_child(G.rescate)
	await G._boot_breath()
	for def in MapData.garages:                  # the garages the map has; the first is the one a tow takes you to
		var gar = GarageS.new()
		G.add_child(gar)
		gar.build(def)
		G.garages.append(gar)
		if G.taller == null:
			G.taller = gar
	await G._boot_breath()

	# anonymous neighbours, each with one of the standard voices and a look to match
	var walk: Array = MapData.town_segs.filter(func(s): return s.road["h"] == "residential" or s.road["h"] == "tertiary")
	if walk.is_empty():
		walk = MapData.town_segs
	var folk_n: int = clampi(int(MapData.town_len / 500.0), 24, G.NEIGHBOURS_LITE if Settings.lean() else G.NEIGHBOURS)
	for i in range(folk_n if not walk.is_empty() else 0):
		var kind: int = G.NEIGHBOUR_MIX[i % G.NEIGHBOUR_MIX.size()]
		var n = G._add_npc("", G.street_look(i), G.NEIGHBOUR_VOICES[kind], walk.pick_random().a, randf_range(-4.0, 4.0))
		n.lines_key = "generic"
		n.line_i = randi() % 1000
		n.set_meta("street_index",i)
		n.display_name = str(kind)
		n.walker = i % 6 != 0
		n.wside = 1.0 if randf() < 0.5 else -1.0
		n.wspeed = randf_range(1.05, 1.5) * (0.8 if String(G.NEIGHBOUR_VOICES[kind]).begins_with("old") else 1.0)

## The bearing the camera begins at, as near `yaw` as leaves it room: the camera stands CAM_BACK metres behind you
## (game.gd _update_camera), and with a wall there -- the clock's tower, a step behind whoever comes out of its door --
## it is pulled in onto your head. So the map's walls (MapData.outlines) are asked: looking the other way first, at the door,
## then turning from there, until the line from you to where the camera would stand crosses none (12 Dec 2026)
const CAM_BACK := 8.0
static func _open_yaw(at: Vector2, yaw: float) -> float:
	var near: Array = []
	for ring in MapData.outlines:
		for i in range(ring.size()):
			var a: Vector2 = ring[i]
			var b: Vector2 = ring[(i + 1) % ring.size()]
			if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < CAM_BACK + 1.0:
				near.append([a, b])
	for turn: float in [0.0, 180.0, 150.0, -150.0, 120.0, -120.0, 90.0, -90.0]:      # (if not out of the door, then at it: you and the tower's front)
		var y := yaw + deg_to_rad(turn)
		var back := at - Vector2(sin(y), cos(y)) * CAM_BACK
		if not near.any(func(w): return Geometry2D.segment_intersects_segment(at, back, w[0], w[1]) != null):
			return y
	return yaw
