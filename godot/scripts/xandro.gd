extends RefCounted
## Xandro and underground street races (Carreras Callejeras): unlocked when you finish your first taxi shift with Koke.
##   - Xandro stands by Talleres Xandro (Carretera de Madridejos a Villacañas), dressed in cholo plaid over white sleeves,
##     baggy dark trousers, goatee & moustache, sunglasses and white flat cap.
##   - If you don't visit him within 4 in-game hours after finishing Koke's job, he rings you on the phone.
##   - Entry fee: 100 €. Prizes: 1st 500 €, 2nd 200 €, 3rd 100 €. 8 Seta Panda cars of distinct colours, at night (auto
##     22:30). If you bring your own Seta Panda (< 25 m), 0 % commission; if Xandro lends you one, -10 % commission.
##   - Mission mode (until you finish top 3 once): always "Circuito de las Rondas" (1 lap); free retries until podium.
##   - Daily minigame afterwards: once per in-game day for 100 € (lose fee if 4th+), rotating between 6 Madridejos routes.
##   - The routes (the user, 9 Dec 2026: «Algunas carreras de Xandro son demasiado rectas, planas y aburridas», and of the
##     answer «De Xandro me gusta todo, impleméntalo»): bends through the old town and round the roundabouts, the real
##     climbs and drops of the relief, a tipped trailer to jump on two of them, a dirt shortcut on the Molino's, the town's
##     traffic left out on the Ferial's, a Tricornio posted on three (racing is not legal: seen, it is a chase), Xandro's
##     crowd at the sharpest bends, flares at the line, and the slipstream behind any car for you and for the rivals.

const Chara = preload("res://scripts/chara.gd")
const CarS = preload("res://scripts/car.gd")
const Parts = preload("res://scripts/parts.gd")
const MenuS = preload("res://scripts/menu.gd")

const LOOK := {
	"top": Chara.CHOLO_CAMISA, "shirt": 0x2b3152, "skin": 0xe6b48a, "hair": 0x241c18, "hair_style": 33,
	"brows": 1, "eyes": 0, "eye_color": 0x2a1c14, "face": 8, "barba3": 1, "glasses": 5,
	"hat": "beisbol", "hat_color": 0xf2f2ee, "shoe_type": 5, "shoes": 0xf4f4f2,
	"build": 1.24, "scale": 1.03,
}

const CALL_AFTER_H := 4.0
const ENTRY_FEE := 100
const PRIZES := [500, 200, 100]
const LOAN_COMMISSION := 0.10
const OUT_OF_CAR := 10.0
const NIGHT_HOUR := 22.5
const CP_RADIUS := 14.0
const COUNTDOWN_S := 3.2

const CAR_COLORS := [0xe6c229, 0x6fb7e6, 0xef7f1a, 0x3b5fa8, 0xf4f4f0, 0xef8fa9, 0x26262b, 0x8d99ae]
const STORY_PC := 5             # the first race won: a main mission's Puntos Cívicos
## The rivals (the user, 5 Dec 2026: "Mejorar IA coches Xandro. Demasiado fácil ganarles + se chocan con el tráfico y
## hacen cuellos de botella todo el rato"). The route is closed to the town's traffic while the race lasts
## (_close_route); each rival brakes for the bends ahead by how sharp they are (get_route "vlim"), goes round what is
## slower in its way on whichever side is free, and keeps a line of its own across the road (AI_LANES); and its car has
## a little more in it than yours (AI_BOOST: a Panda tops at 25 m/s and its pull fades near it, so they could never
## quite keep up), more still when you lead by a lot, a little less when it is far ahead of you.
const AI_PACES := [1.04, 1.02, 1.0, 0.99, 0.97, 0.955, 0.94]      # each one's skill: its top speed, and its bends (as the root)
const BulevarS := preload("res://scripts/bulevar.gd")
const Bascula := preload("res://scripts/xandro_bascula.gd")
const Olvido := preload("res://scripts/xandro_olvido.gd")
const Aspas := preload("res://scripts/xandro_aspas.gd")
const Vendimia := preload("res://scripts/xandro_vendimia.gd")
const AI_LANES := [-1.5, 1.5, -0.5, 0.5, -2.2, 2.2, 0.0]          # where across the road each keeps, nothing in the way (m)
const AI_BOOST := 1.07          # their cars' speed_boost (car.gd)
const AI_BOOST_MAX := 1.12      # ...you a long way ahead of it
const AI_BOOST_MIN := 0.97      # ...it a long way ahead of you
const A_LAT := 11.0             # m/s²: the grip a rival of skill 1.0 takes a bend at (v = sqrt(a r)). TO TUNE
const A_BRAKE := 7.0            # m/s²: how hard it brakes before one (v² = vc² + 2 a d). TO TUNE
const CORNER_W := 14.0          # m either side of a point that a bend is measured over
const AHEAD := 26.0             # m ahead a rival looks for something in its way (more at speed)
const MY_HALF := 0.95           # half a Panda's width, and a little

const SLIP_REACH := 22.0        # m behind another car that its slipstream reaches
const SLIP_HALF := 1.7          # ...m either side of its line
const SLIP_MAX := 0.06          # the most it adds to top speed and pull, right behind it (you and the rivals alike)
const A_LAT_DIRT := 0.72        # the grip on a farm track, as a share of A_LAT
const CROWD_BENDS := 3          # bends with Xandro's crowd at them
const CROWD_EACH := 4           # ...neighbours at each
const GUARD_SIGHT := 48.0       # m a posted Tricornio sees you racing from (a clear line, police.gd _can_see)
const PATROL_SIGHT := 60.0      # ...and the town's own patrol cars, on a route left open to traffic
const ATAJO_SIGHT := 120.0      # m from a town's shortcut you are for a back-marker to take it (you see it go in; atajo.gd looks within 150)

## Each route: the places it goes through, in order ("via"), each reached from the one before by the shortest way
## (MapData's one-way streets kept, so the roundabouts go round the right way). A bare Vector2 is reached over the wide
## asphalt (6.5 m and more, as before); [p, mode] over "n" any asphalt (the old town's narrow streets, the Camino Hondo),
## "t" the farm tracks too, "p" the fairground's paths too, or "r" a point of its own, straight on from the one before
## (a finish beside a place). "jump": a tipped trailer of Xandro's own put in the middle of the road for the race
## (props.gd _trailer, taken away after), on the straight of wide asphalt nearest that spot -- the town's own are put
## about at random each time the game starts. "closed": round to the line again (laps); "traffic": the town's cars left out on it (on the others its streets are
## closed); "guard": a Tricornio posted along it (not in the story's race); "short": dirt shortcuts, {a, b, via}: from
## the route's point nearest a to the one nearest b over the farm tracks through via, with no checkpoint between, so
## each racer takes the way it likes; "atajos": the town's shortcuts (atajo.gd: a lane through the yards between two
## rusted gates) the route goes round the long way, both ends on it or a short street off it ("b": where the route is
## again; "rev": gone through from its far end), with no checkpoint on the stretch each cuts (the user, 14 Dec 2026: «que
## no pierdas puntos de control por utilizar el atajo»): a back-marker takes one now and then (_atajo_goes). All by where
## they are, never by node: the map is baked again now and then.
const ROUTES := [
	{"id": "rondas", "name_key": "xandro_route_0", "laps": 1, "closed": true, "guard": true,          # (one lap: the first race, the story's -- the user, 28 Nov 2026: "Dos vueltas es demasiado")
		"via": [Vector2(772.0, -277.0), Vector2(693.0, -268.0), Vector2(632.0, -266.0), Vector2(505.0, -263.0),      # (out along the Rondas and back west down the Sol...)
			Vector2(516.0, -330.0), Vector2(419.0, -308.0),      # (...round the block the Sol's shortcut cuts, to the Camino Hondo)
			Vector2(315.0, -258.0), Vector2(205.0, -210.0), Vector2(149.3, -227.1), Vector2(87.0, -242.0), Vector2(90.0, -216.0),      # (down the Clavel and round the corner its shortcut cuts)
			[Vector2(81.0, -218.0), "r"], [Vector2(54.0, -236.0), "r"],      # (36 m against the Travesía's one way, as the user drew it: shut for the race)
			Vector2(72.0, -296.0), Vector2(78.0, -303.0), Vector2(-20.0, -390.0), Vector2(32.0, -533.0),      # (up the Arroyuelo Alto, 19 m)
			Vector2(14.9, -566.0), Vector2(65.0, -619.0)],      # (round the Tricornios' roundabout and a half, by their barracks)
		"atajos": [{"id": "sol", "b": Vector2(419.0, -308.0)}, {"id": "clavel", "rev": true}]},
	{"id": "avenidas", "name_key": "xandro_route_1", "laps": 1, "closed": true,
		"jump": Vector2(250.0, 98.0),      # (on the long straight of the Avenida, past the Alegría's)
		"via": [Vector2(701.0, -192.0), Vector2(702.0, -138.0), Vector2(698.0, -26.0), Vector2(744.0, -16.0), Vector2(792.0, -5.0),      # (down the Pinta and round the block its shortcut cuts...)
			Vector2(770.0, 29.0), Vector2(730.0, 77.0), Vector2(712.0, 102.0), Vector2(674.0, 151.0), Vector2(647.0, 184.0),      # (...back by the Alegría)
			Vector2(556.0, 166.0), Vector2(498.0, 158.0), Vector2(424.0, 143.0), Vector2(343.0, 124.0), Vector2(146.0, 70.0),
			Vector2(113.0, 74.0), Vector2(66.0, 80.0),      # (past Seguros Sopiss, whose shortcut comes out on it again)
			Vector2(8.0, 89.0), Vector2(18.0, 114.0), Vector2(-1.0, 152.0), Vector2(-14.0, 215.0), Vector2(-64.0, 208.0),      # (the Portugal and the Cervantes are one way: round by these)
			Vector2(-100.0, 200.0), Vector2(-87.0, 103.0), Vector2(-157.0, 112.0),      # (round the block San Francisco's shortcut cuts, back by Ramón y Cajal)
			Vector2(-158.0, 39.0), Vector2(-148.0, 1.0), Vector2(-20.0, -390.0), Vector2(32.0, -533.0)],      # (up the Arroyuelo Alto, 19 m)
		"atajos": [{"id": "pinta", "b": Vector2(770.0, 29.0)}, {"id": "sopiss"}, {"id": "sanfrancisco", "b": Vector2(-157.0, 112.0)}]},
	{"id": "ferial", "name_key": "xandro_route_2", "laps": 1, "closed": false, "traffic": true, "guard": true,
		"via": [Vector2(883.0, 260.0), Vector2(857.0, 230.0), Vector2(498.0, 158.0), Vector2(113.0, 74.0), Vector2(130.0, 451.0),      # (round the roundabout of the old Madrid road; down the Calle de los Arcos)
			Vector2(234.0, 493.0), Vector2(212.0, 555.0), Vector2(199.0, 595.0), Vector2(192.4, 615.4), [Vector2(178.2, 610.5), "p"],
			[Vector2(166.4, 587.7), "p"], [Vector2(150.3, 592.8), "p"], [Vector2(156.2, 602.8), "p"], [Vector2(134.2, 660.3), "r"]]},      # (round the fountain at the fairground's gate, and on into it)
	{"id": "molino", "name_key": "xandro_route_3", "laps": 1, "closed": false, "jump": Vector2(-400.0, -480.0),
		"via": [Vector2(65.0, -619.0), Vector2(14.9, -566.0), Vector2(-7.0, -555.0), Vector2(-63.0, -473.0), Vector2(-166.0, -310.0),      # (down the Calle del Santo, 17 m)
			Vector2(-186.0, -277.0), Vector2(-311.0, -364.0), Vector2(-278.0, -430.0), Vector2(-416.0, -489.0), Vector2(-524.0, -523.0),      # (up the Cipreses)
			[Vector2(-538.0, -596.0), "n"], [Vector2(-616.0, -603.0), "n"], [Vector2(-677.1, -664.3), "t"], [Vector2(-594.8, -745.5), "aspas"],      # (the Camino de las Aspas)
			Vector2(-591.0, -736.0), Vector2(-457.0, -715.0), [Vector2(-460.0, -653.0), "n"], [Vector2(-385.0, -595.0), "n"], [Vector2(-318.0, -604.0), "n"],
			Vector2(-314.0, -625.0), [Vector2(-293.5, -735.0), "r"]],      # (and up the Dulcinea del Toboso to the mill)
		"short": [{"a": Vector2(-457.0, -715.0), "b": Vector2(-314.0, -625.0), "via": [Vector2(-402.0, -734.0), Vector2(-339.0, -676.0)]}]},
	{"id": "ermitas", "name_key": "xandro_route_4", "laps": 1, "closed": false, "guard": true,
		"via": [Vector2(460,-988), Vector2(330.4,-1288.7), Vector2(186.2,-1317),
			[Vector2(74.3,-1013.2),"bascula"], Vector2(-17.0, -710.0),      # (San Cristóbal's)
			Vector2(-104.0, -733.0), Vector2(-152.0, -592.0), Vector2(-183.0, -491.0), Vector2(-134.0, -470.0), Vector2(-146.0, -446.0),      # (down the Cristo del Humilladero; round San Sebastián's park)
			Vector2(-102.0, -414.0), Vector2(-126.0, -378.0), Vector2(-166.0, -310.0), Vector2(-246.0, -192.0), Vector2(-347.0, -68.0),
			Vector2(-488.0, -81.0), Vector2(-524.0, 36.0), Vector2(-578.0, 96.0), Vector2(-541.1, 130.8), [Vector2(-491.3, 115.2), "r"]]},      # (to the Caridad's)
	{"id": "estacion", "name_key": "xandro_route_5", "laps": 1, "closed": false,
		"via": [Vector2(701.0, -192.0), Vector2(474.0, -75.0), Vector2(462.0, -4.0), Vector2(448.0, 55.0), Vector2(430.0, 144.0),
			Vector2(498.0, 158.0), Vector2(646.0, 191.0), Vector2(630.0, 273.0), Vector2(550.0, 264.0), Vector2(533.0, 327.0),
			Vector2(544.0, 445.0), Vector2(536.0, 512.0), Vector2(460.0, 496.0), Vector2(426.0, 578.0), Vector2(399.0, 560.0),      # (round the block the Bienvenida's shortcut cuts, it gone through from its far end...)
			Vector2(372.2, 556.3), Vector2(349.0, 601.0), Vector2(300.0, 725.0), Vector2(291.0, 644.0), Vector2(337.0, 538.0)],      # (...to the station's roundabout, and on to the line on the straight back north)
		"atajos": [{"id": "bienvenida", "rev": true, "b": Vector2(372.2, 556.3)}]},
]

var G
var n                              # Xandro NPC
# Project the original start marker onto the same segment for solo and co-op.
# The meeting point and the return parking space follow the workshop at no. 14.
const GRID_MARK := Vector2(377.19, -597.72)
var gar_pos := Vector2(446.22, -645.94)
var gar_out := Vector2(-0.9961, -0.0879)
var gar_right := Vector2(-0.0879, 0.9961)
var _start_ne := -1                # Graph node toward Abox-Oil / Antigua Madrid-Cádiz
var _start_sw := -1                # Graph node toward Errejota / Reyes Católicos
var _start_proj := Vector2(371.9, -603.7)
var _start_u := Vector2(0.78, -0.62)
var _start_h := 0.0
var _road_adj: Dictionary = {}     # Cached wide asphalt graph (width >= 6.5 m)
var _route_cache: Dictionary = {}  # route_idx -> built route Dictionary
var _adj: Dictionary = {}          # mode ("n", "t", "p") -> its road graph, as _road_adj ("w")
var _b_pts: Array = []             # (get_route's working lists: the points, their half widths, on a track, the junctions)
var _b_hw: Array = []
var _b_dirt: Array = []
var _b_ids: Array = []

var _t := 0.0
var _rung := false
var _chat_i := 0

# Active race state
var _player_car = null
var _loan_car = null
var _rivals: Array = []            # [{car, pace, lane, wp, stuck_t, stuck_p, progress, col}]
var _tractor = null                # Slow tractor cameo on the road without ITV
var _tractor_wp := 0
var _route: Dictionary = {}        # Active route data
var _checkpoints: Array = []       # Expanded per-lap checkpoints: Array[Vector2]
var _cp_path_idx: Array = []       # Matching path index (with lap offset) per checkpoint
var _cp_s: Array = []              # ...and how far round the race it is, in metres (progress, for the places)
var _fx: Array = []                # what the race put about (flares, dust): freed with it
var _flares: Array = []            # [light, phase] of each flare at the line
var _crowd: Array = []             # Xandro's crowd at the bends: [figure, bend point, phase]
var _guard = null                  # the Tricornio posted along the route (until it gives chase: then police.gd's)
var _chased := false               # seen racing: a chase on (police.spotted)
var _watch_t := 0.0
var _slip: Dictionary = {}         # car -> how deep in another's slipstream it is (0..1)
var _hud_slip: Label
var _bump_t := 0.0
var _p_boost0 := 1.0               # your car's speed_boost before the race (put back after)
var _shortcut_told := false
var _atajo_used: Dictionary = {}   # this race: each town's shortcut a back-marker has taken (its route point ia), one car each
var _atajo_told := false           # ...and the screen's line about it, once a race
var _ramp = null                   # Xandro's own tipped trailer on the route (get_route "jump"), and its entry in props.ramps
var _ramp_rec = null
var _cp_i := 0
var _out_t := 0.0
var _cd_t := 0.0
var _cd_last := 4
var _revving := false
var _race_t := 0.0
var _was_muted := false
var _was_max_cars := 12
var _closed_on := false            # the route closed to the town's traffic by us (_close_route)
var _was_closed: Dictionary = {}   # ...and what was closed before (sabotaje.gd's lorry)
var _closed_keys: Dictionary = {}  # ...and what we closed
var _movers: Array = []            # this tick: what moves on the road (the racers first, _n_racers of them)
var _n_racers := 0
var _parked_at: Dictionary = {}    # route point index -> the parked cars on the stretch that ends there (race start)
var _moved_away: Array = []        # parked cars taken off a narrow street of a closed route for the race (put back after)
var _win := PackedFloat32Array()   # one rival's look ahead: [ahead, across, half width, speed along] per thing
var _lights := preload("res://scripts/luces_carrera.gd").new()
var _hud_slot: Control
var _hud_box: PanelContainer
var _hud_pos: Label
var _hud_lap: Label
var _hud_time: Label
var _hud_banner: Label
var _minimap_t := 0.0
# Co-op multiplayer race state
var _coop_race := false
var _coop_race_id := 0
var _coop_humans: Array = []
var _coop_human_cars: Dictionary = {}   # peer_id -> Car
var _coop_prog: Dictionary = {}         # peer_id -> float progress
var _coop_finishes: Dictionary = {}     # peer_id -> {name, time, pos}
var _local_cp: Dictionary = {}          # slot_num -> next checkpoint index
var _local_done: Dictionary = {}        # slot_num -> bool finished
var _coop_ai_targets: Array = []        # [[pos3, rot3, progress], ...]
var _coop_ai_tx := 0.0
var _coop_prog_tx := 0.0

func setup(game) -> void:
	G = game
	var gar = _find_garage()
	if gar != null:
		gar_pos = gar.mouth
		gar_out = gar.out.normalized()
		gar_right = gar.right.normalized()
	# Leave the space below the flags clear for the player.
	post = gar_pos + gar_out * 2.4 - gar_right * 8.0
	zone.setup(G, gar_pos + gar_out * 3.2 - gar_right * 5.2, false)
	_init_start_road()
	n = G._make_npc("xandro", LOOK.duplicate(), "adult_m", post)
	n.still = true
	n.h = atan2(gar_out.x, gar_out.y)
	n.sync()
	place_npc()

func _find_garage():
	for g in G.garages:
		if g.id == "xandro":
			return g
	return null

func _init_start_road() -> void:
	var best_seg = null
	var best_d := 1e9
	var best_q := GRID_MARK
	for s in MapData.segs:
		if not MapData.drivable(s) or s.hw * 2.0 < 6.5:
			continue
		var q: Vector2 = MapData.seg_point(s, GRID_MARK)
		var d: float = q.distance_to(GRID_MARK)
		if d < best_d:
			best_d = d
			best_seg = s
			best_q = q
	if best_seg != null:
		_start_proj = best_q
		# Orient _start_u NE (increasing x toward Abox-Oil / Antigua Madrid-Cádiz)
		if best_seg.b.x >= best_seg.a.x:
			_start_ne = best_seg.nb
			_start_sw = best_seg.na
			_start_u = (best_seg.b - best_seg.a).normalized()
		else:
			_start_ne = best_seg.na
			_start_sw = best_seg.nb
			_start_u = (best_seg.a - best_seg.b).normalized()
		_start_h = atan2(_start_u.x, _start_u.y)

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func unlocked() -> bool:
	if G == null:
		return false
	if bool(G.get("coop")):
		return true
	if G.chavisca:
		return false
	return G.stats.has("koke_ok") or G.stats.has("koke_done_h") or called() or met()      # (Koke's story run passed: koke.gd; koke_done_h, a game saved before 28 Nov 2026)

func met() -> bool:
	return bool(G.stats.get("xandro_intro", false))

func called() -> bool:
	return bool(G.stats.get("xandro_called", false))

func mission_won() -> bool:
	if bool(G.get("coop")):
		return true
	return bool(G.stats.get("xandro_won", false))

func available() -> bool:
	if bool(G.get("coop")):
		return unlocked() and not running()
	return unlocked() and not running() and (not mission_won() or int(G.stats.get("xandro_dia", -1)) != int(G.day_n))

func running() -> bool:
	return G.trabajos != null and G.trabajos.active() and G.trabajos.kind() == "xandro"

func current_route_idx() -> int:
	if not mission_won():
		return 0
	var i: int = posmod(int(G.stats.get("xandro_route", 0)), ROUTES.size())
	if G.get("eventos") != null and G.eventos != null:      # (an event on a route's way -- El Mercao' at the fairground, all Tuesday: the next one)
		for _k in range(ROUTES.size()):
			if not G.eventos.blocks(String(ROUTES[i]["id"])):
				break
			i = (i + 1) % ROUTES.size()
	return i

## One organiser and a garage to return to even if he was out.
var zone := preload("res://scripts/zona_actividad.gd").new()
var post: Vector2
var venue := "taller"
var _comment_at := 0.0

func on_duty() -> bool:
	return running() or not _x_was.is_empty() or (not G.chavisca and not mission_won())

func at_garage() -> bool:
	return not n.away and n.p.distance_to(zone.p) < 9.0

func _plan() -> String:
	if (not G.chavisca and not mission_won()) or (not n.away and G.rondas.wanted(n)):
		return "taller"
	var h: float = G.clock
	if h >= 2.0 and h < 7.0:
		return "casa"
	if h >= 7.0 and h < 9.0:
		return "cafe"
	if h >= 9.0 and h < 14.0:
		return "plaza" if G.weekday == 6 and h >= 11.0 else "taller"
	if h >= 14.0 and h < 16.0:
		return "henry" if int(G.day_n) % 2 == 0 else "comida"
	if h >= 16.0 and h < 20.0:
		if G.weekday != 6:
			return "taller"
		return "toti" if G.world.toti != null and G.world.toti.open_at(G.weekday,h) else "plaza"
	if h >= 20.0 and h < 22.0:
		return "ferial" if h < 21.0 or G.gasolina.pumps.is_empty() else "gasolinera"
	return "bar"

func _destination(place: String) -> Vector2:
	match place:
		"taller":
			return post
		"ferial":
			return G.koke.post + G.koke._perp(G.koke._u) * G.koke.side_sg * 1.85
		"gasolinera":
			var pumps: Array = G.gasolina.pumps
			return G._pavement(pumps[int(G.day_n) % pumps.size()].p)
		"henry":
			if G.places.has("henry"):
				return G._pavement(G.places.henry.p)
		"toti":
			return G._pavement(G.world.toti.door)
		"plaza":
			return G.rondas.zones.square.front()
	# The terrace stays even when its customers go home. Choose an open one.
	var tables: Array = []
	for t in G.props.terrazas:
		if not t is Dictionary or not t.has("p"):
			continue
		var owner = t.get("owner")
		if owner == null or not owner.has_method("open_at") or owner.open_at(G.weekday,G.clock):
			tables.append(t.p)
	if tables.is_empty():
		return G.rondas.zones.square.front()
	if place == "cafe" or G.paseos.horarios._watched(n):
		return G._pavement(G.paseos.horarios.closest(tables, post if place == "cafe" else n.p))
	return G._pavement(tables[posmod(int(G.day_n) + place.length(), tables.size())])

func _arrive(place: String, to: Vector2, walk_last := false) -> void:
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.away = false
	n.visible = true
	n.state = "idle"
	n.still = true
	n.home = to
	n.h = atan2(gar_out.x, gar_out.y)
	if not walk_last:
		n.tick_bark(INF) # A remark from the previous venue should stay there.
		G.paseos._put(n, to)
	venue = place

func sync_routine(force := false) -> void:
	if not is_instance_valid(n) or not (G.chavisca or unlocked()) or running() or not _x_was.is_empty():
		return
	if not force and (G.cine_lock or G.escenas.on or G.rondas._talking(n) or G.paseos.corrillo_with(n) or n.state not in ["idle","walk"]):
		return
	if n.away and venue != "casa" and not force:
		return
	var H = G.paseos.horarios
	var next := _plan()
	var end: float = {"cafe":9.0, "henry":16.0, "comida":16.0, "ferial":21.0, "gasolinera":22.0,
		"bar":2.0, "plaza":14.0 if G.clock < 14.0 else 20.0, "toti":20.0}.get(next, 20.0)
	var back: Vector2 = post if next == "cafe" or (next in ["henry","comida"] and G.weekday != 6) else Vector2.INF
	if force:
		H.clear(n.id)
	elif back.is_finite() and not n.away and H.return_due(n, back, end):
		next = "taller"
	if not force and next == venue and not n.walker:
		if H.trips.has(n.id):
			H.cancel(n)
		return
	if next == "casa":
		if not force and G.sees(n.p):
			return
		H.clear(n.id)
		G.paseos.untether(n)
		G.paseos.settle(n)
		n.away = true
		n.visible = false
		venue = next
		return
	var to: Vector2 = H.destination(n, next, _destination)
	if not force and n.away and next == "cafe" and not H.fits(to, post, n.wspeed, end):
		next = "taller"
		to = post
	if not force and n.away and G.sees(to):
		return
	var move: int = H.PLACE if force or n.away else H.trip(n, next, to, end, next == "taller", back)
	if move != H.WAIT:
		_arrive(next, to, move == H.HERE)

## The same short outings and speech bubbles as the other neighbours.
func parked_near(point: Vector2):
	var best = null
	var distance := 6.5
	for c in G.cars:
		if not is_instance_valid(c) or c.vel.length() > 0.1:
			continue
		var d: float = c.p.distance_to(point)
		if d < distance:
			distance = d
			best = c
	return best

func _comment() -> void:
	if n.away or n.walker or n.state != "idle" or G.time < _comment_at or G.player.p.distance_to(n.p) > 16.0 or G.dlg != null or G.cine_lock or running():
		return
	if n.is_barking():
		return
	if G.recadera != null:
		for bike in G.recadera.bikes:
			if bike.model in ["rula","apreta"] and bike.global_position.distance_squared_to(n.global_position) < 36.0:
				n.bark(Loc.t("xandro_bike"), 3.2)
				_comment_at = G.time + 45.0
				return
	var c = parked_near(n.p)
	if c == null:
		return
	var lines: Array = Loc.t("xandro_motor")
	var line: String = lines[0] if c.hp < 35.0 else (lines[1] if c.kind == "panda" else lines.slice(2).pick_random())
	n.bark(line, 3.2)
	_comment_at = G.time + 45.0

func use_stop() -> void:
	if not available() or not G.trabajos._free():
		return
	if G.coop:
		open_coop_menu()
	elif at_garage():
		G.talk_to(n)
	else:
		talk(n, true)

func place_npc() -> void:
	if n == null or not is_instance_valid(n):
		return
	var show: bool = unlocked() or G.chavisca
	n.away = not show
	n.visible = show

func restore() -> void:
	abort()
	_rung = false
	if G.stats.has("koke_ok") and not G.stats.has("koke_done_h"):
		G.stats["koke_done_h"] = now_h()
	place_npc()
	if G.paseos.on:
		sync_routine(true)

## Called from koke.gd when a taxi shift finishes
func on_koke_done() -> void:
	if G == null or G.chavisca:
		return
	if not G.stats.has("koke_done_h"):
		G.stats["koke_done_h"] = now_h()
	place_npc()

func givers(free_hands: bool) -> Array:
	if free_hands and not mission_won() and not met() and available() and n != null and is_instance_valid(n) and not n.away:
		return [n]
	return []

# ---------------- 4-hour phone call ----------------
func tick(dt: float) -> void:
	zone.update_marker(G, unlocked() and not running(), available())
	_t -= dt
	if _t > 0.0:
		return
	_t = 1.0
	if G != null and G.paseos.on and G.phase in ["play","free"] and (G.chavisca or unlocked()):
		sync_routine()
		if (G.chavisca or mission_won()) and G.phone_call == null:
			_comment()
	if G == null or G.chavisca:
		return
	if unlocked():
		if not G.stats.has("koke_done_h"):
			G.stats["koke_done_h"] = now_h()
		if n != null and is_instance_valid(n) and n.away and venue != "casa" and not running():
			place_npc()
	if unlocked() and not met() and not called() and not _rung and (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null:
		if now_h() >= float(G.stats["koke_done_h"]) + CALL_AFTER_H:
			_rung = true
			G.llamadas.ring({
				"npc": "xandro",
				"lines": "xandro_call",
				"plain": true,
				"free_hands": true,
				"valid": func(): return not met() and unlocked(),
				"after": _on_call_done,
			})

func _on_call_done() -> void:
	if G == null:
		return
	G.stats["xandro_called"] = true
	G.folk.meet("xandro")
	G.hud.toast(Loc.t("t_xandro_call"), 6.5)
	Sfx.jingle([392, 523, 659], 0.08)
	G._show_step()                               # ("Ve a ver a Xandro": game.gd _story_visit)

# ---------------- NPC interaction ----------------
func find_player_seta():
	if G.in_car != null and is_instance_valid(G.in_car) and String(G.in_car.kind) == "panda" and G.in_car != _loan_car:
		return G.in_car
	var pp: Vector2 = G.player.p
	var np: Vector2 = post
	var best = null
	var bd := 25.0
	for c in G.cars:
		if not is_instance_valid(c) or c == _loan_car or String(c.kind) != "panda":
			continue
		var d: float = minf(c.p.distance_to(pp), c.p.distance_to(np))
		if d < bd:
			bd = d
			best = c
	return best

func entry_fee() -> int:
	if bool(G.get("coop")) and G.get("coop_mgr") != null and bool(G.coop_mgr.cfg.get("free_money", true)):
		return 0
	if not mission_won() and bool(G.stats.get("xandro_paid", false)):
		return 0
	return ENTRY_FEE

func prize_for(pos: int, rented: bool) -> Dictionary:
	if pos < 1 or pos > PRIZES.size():
		return {"gross": 0, "commission": 0, "net": 0}
	var gross: int = int(PRIZES[pos - 1])
	var comm: int = int(round(float(gross) * LOAN_COMMISSION)) if rented else 0
	return {"gross": gross, "commission": comm, "net": gross - comm}

func talk(who, by_phone := false) -> bool:
	if who == null or who.id != "xandro":
		return false
	if G.chavisca and not G.coop:
		G.say(who.shown_name(), [Loc.t("xandro_motor").pick_random()], who.voice, null, who)
		return true
	if not unlocked():
		return false
	if running():
		G.say(who.shown_name(), Loc.t("xandro_busy"), who.voice)
		return true
	if bool(G.get("coop")):
		open_coop_menu()
		return true
	if mission_won() and int(G.stats.get("xandro_dia", -1)) == int(G.day_n):
		if not by_phone and G.folk.amistad.chat(who): return true
		var pool: Array = Loc.t("xandro_done_today")
		G.say(who.shown_name(), pool[_chat_i % pool.size()], who.voice)
		_chat_i += 1
		return true
	if not G.trabajos._free():
		G.say(who.shown_name(), Loc.t("xandro_other_job"), who.voice)
		return true
	var own_car = find_player_seta()
	var rented: bool = own_car == null
	var fee: int = entry_fee()
	var r_idx: int = current_route_idx()
	var route_name: String = Loc.t(String(ROUTES[r_idx]["name_key"]))
	var first_time: bool = not met() and not mission_won()
	var prev: String = G.phase if G.phase != "talking" else "play"
	if first_time:
		G.folk.meet("xandro")
		G.stats["xandro_intro"] = true
		var race := _offer_choice.bind(who, own_car, rented, fee, r_idx, route_name, true, prev)
		if by_phone or (G.stats.get("taller_reparado",false) and G.stats.get("taller_pintado",false)):
			G.say(who.shown_name(),Loc.t("xandro_intro"),who.voice,race,who)
		else:
			_workshop(prev,race)
	else:
		var note: String = Loc.t("xandro_loan_note") if rented else Loc.t("xandro_own_note")
		var key: String = "xandro_daily" if mission_won() else "xandro_retry"
		var lines: Array = (Loc.t(key) as Array).map(func(l):
			return String(l).replace("{ruta}", route_name).replace("{nota}", note))
		var offer := _offer_choice.bind(who, own_car, rented, fee, r_idx, route_name, false, prev, by_phone)
		if by_phone:
			lines.push_front(Loc.t("xandro_answer"))
			G.phone_call = {"npc":"xandro","say":lines,"plain":true,"question":offer}
			G._answer_call()
		else:
			G.say(who.shown_name(), lines, who.voice, offer, who)
	return true

# First visit only. The race and its entry fee still belong to the usual offer.
func _workshop(prev: String, race: Callable) -> void:
	var start := MapData.at(gar_pos + gar_out*13.0 - gar_right*5.2,3.8)
	var finish := MapData.at(gar_pos + gar_out*9.6 - gar_right*2.7,2.4)
	var door := MapData.at(gar_pos,2.0)
	G.escenas.talk(n.shown_name(),Loc.t("xandro_persiana"),n.voice,[[start,finish,door,door,4.2]],func():
		G.escenas.end()
		G.say(n.shown_name(),Loc.t("xandro_chapa"),n.voice,_shop_choice.bind(prev,race),n))

func _shop_choice(prev: String, race: Callable) -> void:
	G.ask(n,n.shown_name(),Loc.t("xandro_mirar"),[
		[Loc.t("xandro_ojo"),_shop_answer.bind(true,prev,race)],
		[Loc.t("xandro_trabajito"),_shop_answer.bind(false,prev,race)]])

func _shop_answer(look: bool, prev: String, race: Callable) -> void:
	G.phase = prev
	var intro := func():
		G.say(n.shown_name(),[Loc.t("xandro_legal")] + Loc.t("xandro_intro"),n.voice,race,n)
	if look:
		G.taller_panel.tour(intro)
	else:
		intro.call()

func _offer_choice(who, own_car, rented: bool, fee: int, r_idx: int, route_name: String, first_time: bool, prev: String, by_phone := false) -> void:
	if fee > 0 and G.money < fee:
		G.say(who.shown_name(), Loc.t("xandro_poor") % fee, who.voice, G._hang_up if by_phone else null, who)
		return
	var q_key: String = "xandro_q_daily" if mission_won() else ("xandro_q_retry" if fee == 0 else "xandro_q_mission")
	var q_text: String = String(Loc.t(q_key)).replace("{ruta}", route_name)
	var yes_lbl: String = Loc.t("xandro_opt_yes_free") if fee == 0 else (Loc.t("xandro_opt_yes_paid") % fee)
	G.ask(who, who.shown_name(), q_text, [
		[yes_lbl, func():
			if by_phone:
				G._hang_up()
			G.phase = prev
			if fee > 0:
				G.money -= fee
				G._refresh_counts()
			if not mission_won():
				G.stats["xandro_paid"] = true
			else:
				G.stats["xandro_dia"] = int(G.day_n)
			_start_sequence(r_idx, own_car, rented)],
		[Loc.t("xandro_opt_no"), func():
			G.phase = prev
			if not first_time:
				G.say(who.shown_name(), Loc.t("xandro_decline"), who.voice, G._hang_up if by_phone else null, who)],
	])

# ---------------- Graph routing on MapData ----------------
func _ensure_graph() -> void:
	if not _road_adj.is_empty():
		return
	for s in MapData.segs:
		if not MapData.drivable(s) or s.hw * 2.0 < 6.5:
			continue
		var h: String = String(s.road.get("h", ""))
		if h in ["motorway", "motorway_link", "footway", "path", "pedestrian", "cycleway", "steps"]:
			continue
		var d: float = s.a.distance_to(s.b)
		if not _road_adj.has(s.na):
			_road_adj[s.na] = []
		if not _road_adj.has(s.nb):
			_road_adj[s.nb] = []
		_road_adj[s.na].append([s.nb, d, s.hw])
		_road_adj[s.nb].append([s.na, d, s.hw])

## the road graph a route's leg goes over: "w" the wide asphalt (_road_adj), "n" any asphalt a Panda fits down (4 m and
## more), "t" and the farm tracks, "p" and the fairground's paths (pedestrian in the map, asphalt in the game: ferial.gd)
func _graph(mode: String) -> Dictionary:
	if mode == "w" or mode == "":
		_ensure_graph()
		return _road_adj
	if _adj.has(mode):
		return _adj[mode]
	var g := {}
	for s in MapData.segs:
		var k: int = int(s.road["k"])
		var h: String = String(s.road.get("h", ""))
		if h.begins_with("motorway") or h in ["footway", "path", "cycleway", "steps"] or MapData._blocked.has(s):
			continue
		if k == 2 and not (mode == "p" and h == "pedestrian"):
			continue
		if k == 1 and mode == "n":
			continue
		if k != 2 and MapData.main_comp[s.na] == 0:
			continue
		if k == 0 and s.hw * 2.0 < 4.0:
			continue
		var d: float = s.a.distance_to(s.b)
		if not g.has(s.na):
			g[s.na] = []
		if not g.has(s.nb):
			g[s.nb] = []
		g[s.na].append([s.nb, d, s.hw])
		g[s.nb].append([s.na, d, s.hw])
	_adj[mode] = g
	return g

func _nearest_graph_node(p: Vector2, mode := "w") -> int:
	var best := -1
	var bd := 1e12
	for node_id in _graph(mode):
		var d: float = (MapData.nodes[node_id] as Vector2).distance_squared_to(p)
		if d < bd:
			bd = d
			best = int(node_id)
	return best

## the shortest way from junction src to dst over the graph of `mode` (not against a one-way street; never along the
## stretch forbid_a-forbid_b)
func _shortest_path(src: int, dst: int, forbid_a := -1, forbid_b := -1, mode := "w") -> Array:
	if src < 0 or dst < 0:
		return []
	if src == dst:
		return [src]
	var adj: Dictionary = _graph(mode)
	var dist := {src: 0.0}
	var prev := {}
	var heap: Array = [[0.0, src]]
	while not heap.is_empty():
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			var sz := heap.size()
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var sm := i
				if l < sz and float(heap[l][0]) < float(heap[sm][0]):
					sm = l
				if r < sz and float(heap[r][0]) < float(heap[sm][0]):
					sm = r
				if sm == i:
					break
				var tmp: Array = heap[i]; heap[i] = heap[sm]; heap[sm] = tmp
				i = sm
		var c: float = float(top[0])
		var u: int = int(top[1])
		if c > float(dist.get(u, 1e18)):
			continue
		if u == dst:
			break
		for edge in adj.get(u, []):
			var v: int = int(edge[0])
			if forbid_a >= 0 and ((u == forbid_a and v == forbid_b) or (u == forbid_b and v == forbid_a)):
				continue
			if MapData.one_way_says(u, v) == -1:
				continue
			var mul: float = 0.9 if float(edge[2]) >= 4.5 else 1.0
			var nc: float = c + float(edge[1]) * mul
			if nc < float(dist.get(v, 1e18)):
				dist[v] = nc
				prev[v] = u
				heap.append([nc, v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if float(heap[par][0]) <= float(heap[j][0]):
						break
					var tmp2: Array = heap[par]; heap[par] = heap[j]; heap[j] = tmp2
					j = par
	if not prev.has(dst):
		return []
	var out: Array = [dst]
	var cur := dst
	while cur != src:
		cur = int(prev[cur])
		out.append(cur)
	out.reverse()
	return out

## (get_route) a point on the route, unless it is on top of the last one
func _b_add(q: Vector2, hw: float, dirt: int) -> void:
	if not _b_pts.is_empty() and (_b_pts[-1] as Vector2).distance_to(q) <= 2.0:
		return
	_b_pts.append(q)
	_b_hw.append(hw)
	_b_dirt.append(dirt)

## (get_route) the junctions of a way found, onto the route: each with the half width of the stretch that ends at it
func _b_path(sub: Array, first_hw: float) -> void:
	for idx in sub:
		var i := int(idx)
		var prev: int = int(_b_ids[-1]) if not _b_ids.is_empty() else -1
		if prev == i:
			continue
		_b_ids.append(i)
		var hw := first_hw
		var dirt := 0                                # (the kind of way: 0 asphalt, 1 a farm track, 2 a path paved for the fair)
		if prev >= 0:
			var sq = MapData.seg_between(prev, i)
			hw = MapData.fitted_hw(sq) if sq != null else 3.5
			dirt = int(sq.road["k"]) if sq != null else 0
		_b_add(MapData.nodes[i], hw, dirt)

func get_route(r_idx: int) -> Dictionary:
	r_idx = posmod(r_idx, ROUTES.size())
	if _route_cache.has(r_idx):
		return _route_cache[r_idx]
	var data := build_route(ROUTES[r_idx], r_idx)
	var town_n: int = (data["short"] as Array).filter(func(s): return (s as Dictionary).has("atajo")).size()
	if town_n >= (ROUTES[r_idx].get("atajos", []) as Array).size():
		_route_cache[r_idx] = data               # (not kept without the town's shortcuts: world.gd puts them up)
	return data

## one route built from its definition (as in ROUTES), not kept: get_route keeps ROUTES's own; the sheets for the
## races' redesign (xandro_hojas.gd, 14 Dec 2026) build proposals with it
func build_route(def: Dictionary, r_idx := -1) -> Dictionary:
	_ensure_graph()
	var closed: bool = bool(def["closed"])
	var yards: bool = def["id"] == "avenidas"
	var grid := Vendimia.GRID if yards else _start_proj
	var head := _nearest_graph_node(Vendimia.AHEAD) if yards else _start_ne
	var tail := _nearest_graph_node(Vendimia.BEHIND) if yards else _start_sw
	var heading := grid.direction_to(Vendimia.AHEAD) if yards else _start_u
	var start_hw := 3.5
	var s0 = MapData.seg_between(tail, head) if tail >= 0 and head >= 0 else null
	if s0 != null:
		start_hw = MapData.fitted_hw(s0)
	_b_pts = [grid]
	_b_hw = [start_hw]
	_b_dirt = [0]
	_b_ids = []
	var fa: int = head if closed else -1          # (a round route never goes back along the grid's own straight)
	var fb: int = tail if closed else -1
	var cur: int = head
	var farm_line: Array[Vector3] = []
	var farm_start := -1
	var aspas := false
	var snaps: Array = []                                # how far from each place asked for the junction it found is (-1: no way there)
	_b_path([head], start_hw)
	for v in def["via"]:
		var p := Vector2.ZERO
		var mode := "w"
		if v is Array:
			p = v[0]
			mode = String(v[1])
		else:
			p = v
		if mode == "r":
			_b_add(p, float(_b_hw[-1]), int(_b_dirt[-1]))
			cur = _nearest_graph_node(p, "n")
			snaps.append(0.0)
			continue
		var farm := mode == "bascula" or mode == "aspas"
		if farm:
			aspas = mode == "aspas"
			mode = "t" if aspas else "w"
		var dst := _nearest_graph_node(p, mode)
		var first: bool = cur == head and _b_ids.size() <= 1      # (off the grid: never straight back down it, past the cars on it)
		var sub := _shortest_path(cur, dst, head if first else fa, tail if first else fb, mode)
		if sub.is_empty():
			push_warning("xandro: no way to %s on route %s" % [str(p), def["id"]])
			snaps.append(-1.0)
			continue
		snaps.append((MapData.nodes[dst] as Vector2).distance_to(p))
		if farm:
			# Retain the public road edges for closures. Drivers use the yard.
			farm_line = Aspas.line() if aspas else Bascula.line()
			for i in range(1, sub.size() - 1):
				_b_ids.append(sub[i])
			for pt in farm_line:
				_b_add(Vector2(pt.x, pt.y), 1.85, 2)
			_b_path([dst], start_hw)
		else:
			_b_path(sub, start_hw)
		cur = dst
	if closed:
		_b_path(_shortest_path(cur, _start_sw, fa, fb, "w"), start_hw)
		if yards:
			# The road graph meets the far kerb at the dogleg back to
			# Villacañas. Start the turn before the Panda's nose hits it.
			var corner := _b_pts.find(Vector2(208, -534.7))
			if corner >= 0:
				_b_pts[corner] = Vector2(203.6, -536.4)
			for pt in Vendimia.LINE:
				# Paved loading yard (2), then the dirt track (1) beyond the rear gate.
				var kind := 0 if pt.x < 356 or pt.x > 682 else (2 if pt.x < 540 else 1)
				_b_add(Vector2(pt.x, pt.y), 1.85, kind)
		_b_add(grid, start_hw, 0)
	var ids := PackedInt32Array(_b_ids)
	var dn := _densify(_b_pts, _b_hw, _b_dirt)
	var dense: Array = dn[0]
	var dense_hw: PackedFloat32Array = dn[1]
	var dense_dirt: PackedByteArray = dn[2]
	if def["id"] == "estacion":
		Olvido.align_merge(dense)
	var cum := _cum_of(dense)
	var total: float = cum[cum.size() - 1]
	var yard_start := dense.find(Vector2(Vendimia.LINE[0].x, Vendimia.LINE[0].y)) if yards else -1
	if not farm_line.is_empty():
		farm_start = dense.find(Aspas.ENTRY if aspas else Bascula.ENTRY)
	var farm_end := farm_start + farm_line.size() - 1
	var vlim := _vlim_of(dense, cum, dense_hw, dense_dirt, 40.0, yard_start, farm_start, farm_line)
	var n_d := dense.size()
	# the jump: where along it the trailer is; the rivals go square up it (no line of their own across the road there)
	var lane := PackedFloat32Array()
	lane.resize(n_d)
	lane.fill(NAN)
	if yard_start >= 0:
		# The new grid sends the pack into a 3.8 m street after the
		# first right. Merge on the approach to tight urban turns too.
		for k in range(1, yard_start):
			if vlim[k] < 13.5 and dense_hw[k + 1] <= 3.0:
				for j in range(k, 0, -1):
					if cum[k] - cum[j] > 45.0:
						break
					lane[j] = 0.0
				lane[k + 1] = 0.0
		for k in range(yard_start, yard_start + Vendimia.LINE.size()):
			lane[k] = 0.0
	if aspas:
		Aspas.approaches(dense,lane,vlim)
	# the dirt shortcuts
	var shorts: Array = []
	if farm_start >= 0:
		for k in range(farm_end, 0, -1):
			if cum[k] < cum[farm_start] - 50.0:
				break
			lane[k] = 0.0
		if not aspas:
			shorts.append(Bascula.underpass(dense))
	for sh in def.get("short", []):
		var built := _build_short(sh, dense, cum, vlim)
		if not built.is_empty():
			shorts.append(built)
	for sa in def.get("atajos", []):                 # (and the town's)
		var built_a := _build_atajo_short(sa, dense, cum, vlim)
		if not built_a.is_empty():
			shorts.append(built_a)
	var olvido := {}
	if def["id"] == "estacion":
		olvido = Olvido.branch(dense,lane)
		if not olvido.is_empty():
			shorts.append(olvido)
	var jump := {}
	var jump_i := -1
	if def.has("jump"):
		var best_d := 420.0
		for k in range(2, n_d - 2):
			var sk: float = cum[k]
			if sk < 150.0 or sk > total - 120.0 or (dense[k] as Vector2).distance_to(def["jump"]) >= best_d:
				continue
			var cut := false                                 # (not on a stretch a shortcut cuts: everybody goes over it)
			for sh3 in shorts:
				if sk > cum[int(sh3["ia"])] - 40.0 and sk < cum[int(sh3["ib"])] + 30.0:
					cut = true
			if cut:
				continue
			var a0: Vector2 = _along(dense, cum, sk - 32.0)
			var b0: Vector2 = _along(dense, cum, sk + 42.0)      # (room to come down and get it straight before the next corner)
			var u0: Vector2 = ((dense[k] as Vector2) - a0).normalized()
			if u0.dot((b0 - (dense[k] as Vector2)).normalized()) < 0.996:
				continue
			var wide := true
			for k2 in range(n_d):
				if cum[k2] > sk - 34.0 and cum[k2] < sk + 44.0 and (dense_hw[k2] < 3.4 or dense_dirt[k2] != 0):
					wide = false
			if not wide:
				continue
			best_d = (dense[k] as Vector2).distance_to(def["jump"])
			jump_i = k
		if jump_i >= 0:
			var sj: float = cum[jump_i]
			jump = {"p": dense[jump_i], "u": ((dense[jump_i] as Vector2) - _along(dense, cum, sj - 20.0)).normalized(), "s": sj}
			for k in range(n_d):
				if cum[k] > sj - 55.0 and cum[k] < sj + 18.0:
					lane[k] = 0.0
					vlim[k] = maxf(vlim[k], 17.0)                 # (and at a speed that gets them off it)
	# Build evenly spaced checkpoints + key corner checkpoints along 1 lap (none inside a shortcut's stretch; one where
	# you come down off the trailer)
	var base_cps: Array = []
	var base_cp_idx: Array = []
	var last_cp_d := 0.0
	var last_dir: Vector2 = heading
	for k in range(2, n_d - 1):
		var d_here: float = cum[k]
		var seg_d: float = d_here - last_cp_d
		var dir_here := ((dense[k] as Vector2) - (dense[k - 1] as Vector2)).normalized()
		var turn := last_dir.dot(dir_here)
		var in_short := false
		for sh2 in shorts:
			if k > int(sh2["ia"]) and k <= int(sh2["ib"]):
				in_short = true
		# The second control lies on Bienvenida after the grey gate, before
		# the existing shortcut. Neither exit requires doubling back.
		var merge := not olvido.is_empty() and k == int(olvido["ib"])-1
		if in_short and not merge:
			continue
		var land: bool = jump_i >= 0 and k == jump_i + 1
		var control := seg_d >= 115.0 or (seg_d >= 55.0 and turn < 0.72) or (land and seg_d >= 30.0)
		if yards and d_here > cum[yard_start] - 25.0:
			control = dense[k] in Vendimia.CONTROLS
		elif farm_start >= 0 and k >= farm_start and k <= farm_end:
			control = dense[k] in (Aspas.CONTROLS if aspas else Bascula.CONTROLS)
		if control or merge or (not olvido.is_empty() and k == olvido["ia"]):
			base_cps.append(dense[k])
			base_cp_idx.append(k)
			last_cp_d = d_here
			last_dir = dir_here
	base_cps.append(dense[-1])
	base_cp_idx.append(n_d - 1)
	var data := {
		"idx": r_idx,
		"id": def["id"],
		"name_key": def["name_key"],
		"laps": int(def["laps"]),
		"closed": closed,
		"heading": heading,
		"grid_edge": Vector2i(tail, head),
		"yard_start": yard_start,
		"silo_start": -1 if aspas else farm_start,
		"silo_end": -1 if aspas else farm_end,
		"aspas_start": farm_start if aspas else -1,
		"aspas_end": farm_end if aspas else -1,
		"traffic": bool(def.get("traffic", false)),
		"guard": bool(def.get("guard", false)),
		"pts": PackedVector2Array(dense),
		"cum": cum,
		"lap_len": total,
		"base_cps": base_cps,
		"base_cp_idx": base_cp_idx,
		"nodes": ids,
		"hw": dense_hw,
		"dirt": dense_dirt,
		"lane": lane,
		"vlim": vlim,
		"jump": jump,
		"short": shorts,
		"snaps": snaps,
	}
	data["bends"] = _crowd_bends(data)
	data["tractor_i"] = _tractor_spot(data)
	return data

## points no more than ~22 m apart (for the rivals' look ahead and the minimap), with their half widths and dirt
static func _densify(raw_pts: Array, raw_hw: Array, raw_dirt: Array) -> Array:
	var dense: Array = []
	var dense_hw := PackedFloat32Array()
	var dense_dirt := PackedByteArray()
	for k in range(raw_pts.size()):
		var a: Vector2 = raw_pts[k]
		dense.append(a)
		dense_hw.append(float(raw_hw[k]))
		dense_dirt.append(int(raw_dirt[k]))
		if k + 1 < raw_pts.size():
			var b: Vector2 = raw_pts[k + 1]
			var d: float = a.distance_to(b)
			var steps := int(floor(d / 22.0))
			for s in range(1, steps):
				dense.append(a.lerp(b, float(s) / float(steps)))
				dense_hw.append(float(raw_hw[k + 1]))
				dense_dirt.append(int(raw_dirt[k + 1]))
	return [dense, dense_hw, dense_dirt]

static func _cum_of(pts: Array) -> PackedFloat32Array:
	var cum := PackedFloat32Array([0.0])
	var total := 0.0
	for k in range(1, pts.size()):
		total += (pts[k] as Vector2).distance_to(pts[k - 1] as Vector2)
		cum.append(total)
	return cum

## What each point lets a rival of skill 1.0 go at: a bend's speed by how sharp it is over CORNER_W either side (a corner
## of the streets as a curve of radius r: v = sqrt(A_LAT r)) -- tighter in a narrow street, where there is no cutting it,
## and with less grip on a farm track -- then from the end backwards what braking at A_BRAKE allows before the bends to
## come (v² = vc² + 2 a d). (The points are 2 to 44 m apart: by metres, not by points.)
func _vlim_of(dense: Array, cum: PackedFloat32Array, dense_hw: PackedFloat32Array, dense_dirt: PackedByteArray, end_v := 40.0, yard_start := -1, farm_start := -1, farm_line: Array[Vector3] = []) -> PackedFloat32Array:
	var n_d := dense.size()
	var vlim := PackedFloat32Array()
	vlim.resize(n_d)
	for k in range(n_d):
		var v := 40.0
		if k > 0 and k < n_d - 1:
			var din: Vector2 = (dense[k] as Vector2) - _along(dense, cum, cum[k] - CORNER_W)
			var dout: Vector2 = _along(dense, cum, cum[k] + CORNER_W) - (dense[k] as Vector2)
			if din.length() > 0.5 and dout.length() > 0.5:
				var th: float = absf(din.angle_to(dout))
				if th > 0.05:
					var room: float = clampf(0.62 + 0.07 * (dense_hw[k] * 2.0 - 4.0), 0.62, 1.0)
					var a_lat: float = A_LAT * (A_LAT_DIRT if dense_dirt[k] == 1 else 1.0)
					var rad: float = CORNER_W / tan(minf(th, 2.9) / 2.0)
					if th > 1.3:                       # (a street corner, square or sharper: round it no wider than the street lets you)
						rad = minf(rad, 2.4 * dense_hw[k])
					v = sqrt(a_lat * maxf(6.0, rad) * room)
		vlim[k] = minf(v, 40.0)
	if yard_start >= 0:
		# Don't accelerate into the house opposite a narrow junction.
		for k in range(1, yard_start):
			if vlim[k] < 13.5 and dense_hw[k + 1] <= 3.0:
				vlim[k] = minf(vlim[k], Vendimia.TURN_SPEED)
		for i in Vendimia.LINE.size():
			vlim[yard_start + i] = minf(vlim[yard_start + i], Vendimia.LINE[i].z)
	for i in farm_line.size():
		vlim[farm_start + i] = minf(vlim[farm_start + i], farm_line[i].z)
	vlim[n_d - 1] = minf(vlim[n_d - 1], end_v)
	for k in range(n_d - 2, -1, -1):
		vlim[k] = minf(vlim[k], sqrt(vlim[k + 1] * vlim[k + 1] + 2.0 * A_BRAKE * (cum[k + 1] - cum[k])))
	return vlim

## A dirt shortcut: from the route's point nearest sh.a to the one nearest sh.b over the farm tracks through sh.via, as
## a line of its own the rivals can follow ({ia, ib, pts, cum, hw, dirt, vlim, len}); {} if there is no way or it is
## not shorter.
func _build_short(sh: Dictionary, dense: Array, cum: PackedFloat32Array, vlim_main: PackedFloat32Array) -> Dictionary:
	var ia := -1
	var ib := -1
	var bd := INF
	for k in range(dense.size()):
		var d: float = (dense[k] as Vector2).distance_to(sh["a"])
		if d < bd:
			bd = d
			ia = k
	bd = INF
	for k in range(ia + 1, dense.size()):
		var d: float = (dense[k] as Vector2).distance_to(sh["b"])
		if d < bd:
			bd = d
			ib = k
	if ia < 0 or ib <= ia + 1:
		return {}
	_b_pts = [dense[ia]]
	_b_hw = [2.0]
	_b_dirt = [1]
	_b_ids = []
	var cur := _nearest_graph_node(dense[ia], "t")
	_b_ids.append(cur)
	for q in sh["via"] + [dense[ib]]:
		var dst := _nearest_graph_node(q, "t")
		var sub := _shortest_path(cur, dst, -1, -1, "t")
		if sub.is_empty():
			return {}
		_b_path(sub, 2.0)
		cur = dst
	_b_add(dense[ib], 2.0, 1)
	var dn := _densify(_b_pts, _b_hw, _b_dirt)
	var pts: Array = dn[0]
	var c2 := _cum_of(pts)
	var length: float = c2[c2.size() - 1]
	if length >= cum[ib] - cum[ia]:
		return {}
	return {"ia": ia, "ib": ib, "pts": PackedVector2Array(pts), "cum": c2, "hw": dn[1], "dirt": dn[2],
		"vlim": _vlim_of(pts, c2, dn[1], dn[2], vlim_main[ib]), "len": length, "lane": PackedFloat32Array()}

## A town's shortcut on the route (atajo.gd's lane through the yards, between two rusted gates): from the route's point
## ten metres or more before the gate it goes in by (ia), into it, along the lane's middle, out the other gate and, if the
## route is not right there, along the streets to where it is ("b"), to the route's point there (ib); as a line of its own
## like a dirt shortcut's ({ia, ib, pts, cum, hw, dirt, vlim, len, lane}), with "atajo" (its id), "s_in" (how far round
## the route its gate is) and "centre". The lane a car wide (single file), and no faster than 13 m/s along it. {} if the
## place is not up or its gate is not by the route.
func _build_atajo_short(sa: Dictionary, dense: Array, cum: PackedFloat32Array, vlim_main: PackedFloat32Array) -> Dictionary:
	var id: String = String(sa["id"])
	var lane := _atajo_lane(id)
	if lane.size() < 2:
		return {}
	if bool(sa.get("rev", false)):
		lane.reverse()
	var mouth: Vector2 = lane[0]
	var out_p: Vector2 = lane[-1]
	var s_in := _s_on(dense, cum, mouth, 1)
	if s_in < 0.0:
		return {}
	var ia := 0
	for k in range(dense.size()):
		if cum[k] <= s_in - 10.0:
			ia = k
	var s_out := _s_on(dense, cum, sa.get("b", out_p), ia + 1)
	if s_out <= s_in:
		return {}
	var past: float = 0.0 if sa.has("b") else 6.0      # (out onto the route itself: a little past where it meets it)
	var ib := -1
	for k in range(ia + 1, dense.size()):
		if cum[k] >= s_out + past - 0.5:
			ib = k
			break
	if ib <= ia + 1:
		return {}
	_b_pts = [dense[ia]]
	_b_hw = [2.0]
	_b_dirt = [0]
	_b_ids = []
	var u0: Vector2 = ((lane[mini(4, lane.size() - 1)] as Vector2) - mouth).normalized()
	_b_add(mouth - u0 * 4.0, 2.0, 0)                 # (square to its gate)
	var centre := Vector2.ZERO
	for q in lane:
		_b_add(q, 2.0, 0)
		centre += q
	centre /= float(lane.size())
	_b_add(out_p, 2.0, 0)
	if sa.has("b"):
		# out of its gate and along the streets to the route: from whichever end of the street it comes out on is the
		# shorter way (MapData's one-way streets kept)
		var u1: Vector2 = (out_p - (lane[maxi(0, lane.size() - 5)] as Vector2)).normalized()
		var lead: Vector2 = out_p + u1 * 3.0
		_b_add(lead, 2.0, 0)
		var dst := _nearest_graph_node(dense[ib], "n")
		var sg = MapData.nearest_road(lead).get("seg")
		var best: Array = []
		var best_l := INF
		if sg != null:
			for nd in [int(sg.na), int(sg.nb)]:
				var sub := _shortest_path(nd, dst, -1, -1, "n")
				if sub.is_empty():
					continue
				var l: float = lead.distance_to(MapData.nodes[nd])
				for j in range(1, sub.size()):
					l += (MapData.nodes[int(sub[j])] as Vector2).distance_to(MapData.nodes[int(sub[j - 1])])
				if l < best_l:
					best_l = l
					best = sub
		if best.is_empty():
			return {}
		_b_path(best, 3.0)
	_b_add(dense[ib], 2.0, 0)
	var dn := _densify(_b_pts, _b_hw, _b_dirt)
	var pts: Array = dn[0]
	var c2 := _cum_of(pts)
	var hw: PackedFloat32Array = dn[1]
	var vl := _vlim_of(pts, c2, hw, dn[2], vlim_main[ib])
	for k in range(vl.size()):
		if hw[k] <= 2.0:
			vl[k] = minf(vl[k], 13.0)
	for k in range(vl.size() - 2, -1, -1):
		vl[k] = minf(vl[k], sqrt(vl[k + 1] * vl[k + 1] + 2.0 * A_BRAKE * (c2[k + 1] - c2[k])))
	return {"ia": ia, "ib": ib, "pts": PackedVector2Array(pts), "cum": c2, "hw": hw, "dirt": dn[2], "vlim": vl,
		"len": c2[c2.size() - 1], "lane": PackedFloat32Array(), "atajo": id, "s_in": s_in, "centre": centre}

## how far round the route the point nearest p is, from point from_k on: the first stretch that goes within 3 m of it,
## or else the nearest within 18 m (-1: none)
static func _s_on(dense: Array, cum: PackedFloat32Array, p: Vector2, from_k: int) -> float:
	var best := -1.0
	var bd := 18.0
	for k in range(maxi(1, from_k), dense.size()):
		var a0: Vector2 = dense[k - 1]
		var b0: Vector2 = dense[k]
		var q := Geometry2D.get_closest_point_to_segment(p, a0, b0)
		var d := q.distance_to(p)
		if d < bd:
			bd = d
			best = cum[k - 1] + a0.distance_to(q)
			if d < 3.0:
				break
	return best

## a town's shortcut's lane, from its way in to its way out (atajo_*.gd's path, or its LANE), as the sheets read it
func _atajo_lane(id: String) -> Array:
	var out: Array = []
	var w = G.get("world") if G != null else null
	var a = w.get("atajo_" + id) if w != null else null
	if a == null or not is_instance_valid(a):
		return out
	var lane = a.get("path")
	if lane == null or (lane as Array).is_empty():
		lane = a.get_script().get_script_constant_map().get("LANE", [])
	for q in lane:
		out.append(q)
	return out

## its gates and things (atajo.gd), or null
func _atajo_kit(id: String):
	var w = G.get("world") if G != null else null
	var a = w.get("atajo_" + id) if w != null else null
	if a == null or not is_instance_valid(a):
		return null
	var sc = a.get("shortcut")
	return sc if sc != null and is_instance_valid(sc) else null

## a rival at a town's shortcut: it takes it only as one of the last two of the rivals, with you not last and near enough
## to see it go in (the user, 14 Dec 2026: «si el jugador no va último uno de los últimos coches usase el atajo para
## recortar distancias, así le daríamos información visual al jugador»); one car a shortcut a race, before its gate, and
## never in a race with other players
func _atajo_goes(r: Dictionary, sh: Dictionary, s_car: float) -> bool:
	if _coop_race or _player_car == null or not is_instance_valid(_player_car):
		return false
	if _atajo_used.has(int(sh["ia"])) or s_car > float(sh["s_in"]) - 4.0:
		return false
	if _player_car.p.distance_to(sh["centre"]) > ATAJO_SIGHT or _atajo_kit(String(sh["atajo"])) == null:
		return false
	var mine := float(r.get("progress", 0.0))
	var me := _player_progress()
	var behind_it := 0
	var behind_me := 0
	for o in _rivals:
		var op := float(o.get("progress", 0.0))
		if o != r and op < mine:
			behind_it += 1
		if op < me:
			behind_me += 1
	return behind_it <= 1 and behind_me >= 1

## ...and in it goes: the screen says so, the first time in a race
func _atajo_took(r: Dictionary, sh: Dictionary) -> void:
	_atajo_used[int(sh["ia"])] = true
	r["atajos"] = int(r.get("atajos", 0)) + 1
	if not _atajo_told:
		_atajo_told = true
		G.hud.toast(Loc.t("t_xandro_colao"), 2.6)

## a rival along a town's shortcut: what the place does for a car of the town's (atajo.gd's own look, which is at those
## only and only with you near), for it -- the gates it comes to burst, the garden's things fly (no heat: not yours)
func _atajo_burst(c, id: String) -> void:
	var kit = _atajo_kit(id)
	if kit == null:
		return
	var cp: Vector2 = c.p
	var v3: Vector3 = c.linear_velocity
	var v := Vector2(v3.x, v3.z)
	var speed := v.length()
	for gd in kit.gates:
		if bool(gd["broken"]):
			continue
		var rel: Vector2 = cp - (gd["mid"] as Vector2)
		var dn: float = rel.dot(gd["n"])
		if absf(rel.dot(gd["along"])) > float(gd["half"]) + 0.9 or absf(dn) > 2.6 + speed * 0.1:
			continue
		if dn * v.dot(gd["n"]) < 0.0 or speed < 1.0:     # (coming at it, or nosed up against it)
			kit.smash(gd, c)
	var fwd := Vector2(sin(float(c.h)), cos(float(c.h)))
	var front: Vector2 = cp + fwd * 1.6
	var back: Vector2 = cp - fwd * 1.6
	var things: Array = kit.things
	for i in range(things.size()):
		var t: Dictionary = things[i]
		if bool(t["gone"]):
			continue
		var tp: Vector2 = t["p"]
		if Geometry2D.get_closest_point_to_segment(tp, back, front).distance_to(tp) < float(t["r"]) + 0.95:
			kit.fling(i, c)

## the sharpest bends (the slowest points), at least 250 m apart and not by the line: where Xandro's crowd stands.
## [the bend's point, the way out of it (its outside), half width]
func _crowd_bends(rd: Dictionary) -> Array:
	var pts: PackedVector2Array = rd["pts"]
	var cum: PackedFloat32Array = rd["cum"]
	var vlim: PackedFloat32Array = rd["vlim"]
	var order: Array = []
	for k in range(1, pts.size() - 1):
		if rd["yard_start"] >= 0 and k >= rd["yard_start"]:
			break
		if (k >= rd["silo_start"] and k <= rd["silo_end"]) or (k >= rd["aspas_start"] and k <= rd["aspas_end"]):
			continue
		if vlim[k] < 15.0 and vlim[k] <= vlim[k - 1] and vlim[k] <= vlim[k + 1] and cum[k] > 150.0 and cum[k] < cum[cum.size() - 1] - 60.0:
			order.append(k)
	order.sort_custom(func(a, b): return vlim[a] < vlim[b])
	var out: Array = []
	var used: Array = []
	for k in order:
		if out.size() >= CROWD_BENDS:
			break
		var far := true
		for u in used:
			if absf(cum[k] - cum[u]) < 250.0 or pts[k].distance_to(pts[u]) < 60.0:
				far = false
		var near_b: Dictionary = MapData.nearest_road(pts[k])
		var sg_b = near_b.get("seg")
		if sg_b == null or float(MapData.clr[sg_b.na if sg_b.a.distance_to(pts[k]) < sg_b.b.distance_to(pts[k]) else sg_b.nb]) < float(rd["hw"][k]) + 1.6:
			far = false                                  # (a corner with room on its pavements for them)
		for sh in rd.get("short", []):
			if (sh as Dictionary).has("atajo") and pts[k].distance_to((sh["pts"] as PackedVector2Array)[1]) < 30.0:
				far = false                              # (not in front of a town's shortcut's gate: a back-marker goes in there)
		if not far:
			continue
		var din: Vector2 = (pts[k] - pts[k - 1]).normalized()
		var dout: Vector2 = (pts[k + 1] - pts[k]).normalized()
		var left := Vector2(din.y, -din.x)
		var outside: Vector2 = -left if din.cross(dout) < 0.0 else left      # (away from where it turns)
		var spots := _crowd_spots(pts[k], outside, float(rd["hw"][k]))
		if spots.size() < 2:
			continue                                     # (room for two of them at least: Las Avenidas, 14 Dec 2026)
		used.append(k)
		out.append([pts[k], outside, float(rd["hw"][k]), spots])
	return out

## where the tractor of the cameo goes: on the longest straight of wide asphalt between a quarter and four fifths of the
## way (narrow streets and the farm tracks are no place for it), or at 58 % as it was
func _tractor_spot(rd: Dictionary) -> int:
	var pts: PackedVector2Array = rd["pts"]
	var cum: PackedFloat32Array = rd["cum"]
	var hw: PackedFloat32Array = rd["hw"]
	var n_p := pts.size()
	if n_p < 12:
		return -1
	var total: float = cum[n_p - 1]
	var best := -1
	var best_len := 0.0
	var run_i := -1
	# On Ermitas use the wide outbound straight. After the silos the tractor
	# would reach the tight turn at San Cristóbal just as the pack caught it.
	# On Molino leave the bend before the trailer clear, too.
	var wide: bool = rd["silo_start"] >= 0 or rd["aspas_start"] >= 0
	var earliest := total * (0.105 if wide else 0.25)
	for k in range(1, n_p - 1):
		var ok: bool = hw[k] >= (5.0 if wide else 3.4) and rd["dirt"][k] == 0 and cum[k] > earliest and cum[k] < total * 0.8 			and absf(cum[k] - float((rd["jump"] as Dictionary).get("s", -999.0))) > 90.0      # (not by the trailer)
		if ok:
			var din: Vector2 = (pts[k] - pts[k - 1]).normalized()
			var dout: Vector2 = (pts[k + 1] - pts[k]).normalized()
			ok = din.dot(dout) > 0.97
		if ok:
			if run_i < 0:
				run_i = k
			if cum[k] - cum[run_i] > best_len:
				best_len = cum[k] - cum[run_i]
				best = run_i
		else:
			run_i = -1
	if best >= 0 and best_len > 80.0:
		return clampi(best + 1, 2, n_p - 3)
	return clampi(int(n_p * 0.58), 2, n_p - 3)

## the point `s` metres along a line of points whose running lengths are `cum`
static func _along(pts: Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var n := cum.size()
	if s <= 0.0:
		return pts[0]
	if s >= cum[n - 1]:
		return pts[n - 1]
	var i: int = clampi(cum.bsearch(s), 1, n - 1)
	var t: float = (s - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1])
	return (pts[i - 1] as Vector2).lerp(pts[i], t)

## the same on a packed line
static func _along_p(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var n := cum.size()
	if s <= 0.0:
		return pts[0]
	if s >= cum[n - 1]:
		return pts[n - 1]
	var i: int = clampi(cum.bsearch(s), 1, n - 1)
	var t: float = (s - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1])
	return pts[i - 1].lerp(pts[i], t)

# ---------------- The route closed, and what is on it ----------------
## The race's streets closed to the town's traffic while it lasts (traffic.gd closed: no car comes out on them or turns
## into them, and one left on them goes when nobody sees it), as the delivery lorry's are (sabotaje.gd _close_route), and
## no neighbour out driving at all (max_cars 0): they ran into them and made bottlenecks. The neighbours' cars still out
## go now, behind the black (the autopilot's and one on a job stay). Police chases are police.gd's, not the traffic's.
func _close_route() -> void:
	if _route["yard_start"] >= 0:
		Vendimia.gates(G.props, true)
	if _route["silo_start"] >= 0:
		Bascula.gate(G.props, true)
	if _route["aspas_start"] >= 0:
		Aspas.gate(G.props, true)
	if _route.get("id","") == "estacion":
		Olvido.gates(G.props, true)
	var T = G.traffic
	if T == null:
		return
	if bool(_route.get("traffic", false)):           # (a route left open: the town's cars about as ever, and they see the racers)
		var seen0: Array = []
		for r in _rivals:
			seen0.append(r["car"])
		if _tractor != null:
			seen0.append(_tractor)
		T.extra = seen0
		_find_parked()
		return
	var keys := {}
	var ids: PackedInt32Array = _route.get("nodes", PackedInt32Array())
	for i in range(ids.size() - 1):
		keys[T.closed_key(ids[i], ids[i + 1])] = true
	if _start_sw >= 0 and _start_ne >= 0:
		keys[T.closed_key(_start_sw, _start_ne)] = true      # Villacañas, including the entrance to the winery
	var edge: Vector2i = _route["grid_edge"]
	keys[T.closed_key(edge.x, edge.y)] = true
	if not _closed_on:
		_was_closed = T.closed
		_was_max_cars = T.max_cars
	T.closed = keys
	_closed_keys = keys
	_closed_on = true
	T.max_cars = 0
	for k in range(T.list.size() - 1, -1, -1):
		var te: Dictionary = T.list[k]
		if te.get("auto", false) or te.has("job"):
			continue
		var tc = te.get("car")
		T.list.remove_at(k)
		if tc != null and is_instance_valid(tc):
			tc.queue_free()
	var seen: Array = []                         # the rivals and the tractor, for the town's cars to see (traffic.gd _gather)
	for r in _rivals:
		seen.append(r["car"])
	if _tractor != null:
		seen.append(_tractor)
	T.extra = seen
	_find_parked()

func _open_route() -> void:
	if _route.get("yard_start", -1) >= 0:
		Vendimia.gates(G.props, false)
	if _route.get("silo_start", -1) >= 0:
		Bascula.gate(G.props, false)
	if _route.get("aspas_start", -1) >= 0:
		Aspas.gate(G.props, false)
	if _route.get("id","") == "estacion":
		Olvido.gates(G.props, false)
	var T = G.traffic
	if T == null:
		return
	if _closed_on:
		T.max_cars = _was_max_cars
		if is_same(T.closed, _closed_keys):      # (unless something else has closed or opened streets since)
			T.closed = _was_closed
	_closed_on = false
	_closed_keys = {}
	_was_closed = {}
	T.extra = []
	_parked_at.clear()
	_movers.clear()
	for c in _moved_away:                        # (their cars back where they were)
		if is_instance_valid(c) and c.has_meta("xandro_moved"):
			var was: Array = c.get_meta("xandro_moved")
			c.visible = bool(was[0])
			c.collision_layer = int(was[1])
			c.remove_meta("xandro_moved")
	_moved_away.clear()

## The cars parked on the route, by the stretch they are on (the one ending at point k): a rival only looks at those of
## the stretches just ahead of it. Worked out once, at the start (they do not move unless knocked).
func _find_parked() -> void:
	_parked_at.clear()
	var pts: PackedVector2Array = _route["pts"]
	var cell := 24.0
	var grid := {}
	for k in range(pts.size()):
		var key := Vector2i(int(floor(pts[k].x / cell)), int(floor(pts[k].y / cell)))
		if not grid.has(key):
			grid[key] = []
		grid[key].append(k)
	var racers: Array = [_player_car, _loan_car, _tractor] + _coop_human_cars.values()
	for r in _rivals:
		racers.append(r["car"])
	for c in G.cars:
		if not is_instance_valid(c) or c in racers or not c.visible:
			continue
		var cp: Vector2 = c.p
		var gx := int(floor(cp.x / cell))
		var gy := int(floor(cp.y / cell))
		var best := 81.0                         # (within 9 m of the line)
		var at := -1
		for ax in range(gx - 1, gx + 2):
			for ay in range(gy - 1, gy + 2):
				for k in grid.get(Vector2i(ax, ay), []):
					for j in [k, k + 1]:         # the stretches into and out of that point
						if j < 1 or j >= pts.size():
							continue
						var q: Vector2 = Geometry2D.get_closest_point_to_segment(cp, pts[j - 1], pts[j])
						var d2: float = q.distance_squared_to(cp)
						if d2 < best:
							best = d2
							at = j
		if at >= 0:
			# on a route closed for the race the neighbours have moved their cars off it (in the narrow streets there was no
			# getting past them, and in the wide ones a pack of seven had no room either: the rivals stood behind them till
			# they were put on past, 9 Dec 2026)
			var hws_p: PackedFloat32Array = _route.get("hw", PackedFloat32Array())
			if not bool(_route.get("traffic", false)) and at < hws_p.size() and sqrt(best) < hws_p[at] + 0.6 \
					and not c.has_meta("xandro_moved") and c != G.in_car and String(c.kind) not in ["tricornio", "pitufo"]:
				c.set_meta("xandro_moved", [c.visible, c.collision_layer])
				c.visible = false
				c.collision_layer = 0
				_moved_away.append(c)
				continue
			if not _parked_at.has(at):
				_parked_at[at] = []
			_parked_at[at].append(c)
	# and off the lanes and streets of the town's shortcuts (a back-marker's way: _atajo_goes), on a route shut for it
	if not bool(_route.get("traffic", false)):
		for sh in _route.get("short", []):
			if not (sh as Dictionary).has("atajo") and not sh.has("olvido"):
				continue
			var spts: PackedVector2Array = sh["pts"]
			var shw: PackedFloat32Array = sh["hw"]
			for c in G.cars:
				if not is_instance_valid(c) or c in racers or not c.visible or c.has_meta("xandro_moved") or c == G.in_car \
						or String(c.kind) in ["tricornio", "pitufo"] or (c.p as Vector2).distance_to(sh["centre"]) > 220.0:
					continue
				for k in range(1, spts.size()):
					if Geometry2D.get_closest_point_to_segment(c.p, spts[k - 1], spts[k]).distance_to(c.p) < shw[k] + 0.6:
						c.set_meta("xandro_moved", [c.visible, c.collision_layer])
						c.visible = false
						c.collision_layer = 0
						_moved_away.append(c)
						break

## what moves on the road this tick: the racers first (you, the other players, the rivals), then the tractor, the police
## and any car of the town's still about
func _gather_movers() -> void:
	_movers.clear()
	if _player_car != null and is_instance_valid(_player_car):
		_movers.append(_player_car)
	for hc in _coop_human_cars.values():
		if hc != _player_car and is_instance_valid(hc):
			_movers.append(hc)
	for r in _rivals:
		if is_instance_valid(r["car"]) and not r.has("parked"):      # (gone home: _park_finished)
			_movers.append(r["car"])
	_n_racers = _movers.size()
	if _tractor != null and is_instance_valid(_tractor):
		_movers.append(_tractor)
	if _guard != null and is_instance_valid(_guard) and not _chased:
		_movers.append(_guard)
	for e in G.police.cops:
		if is_instance_valid(e["car"]):
			_movers.append(e["car"])
	if G.traffic != null:
		for e in G.traffic.list:
			if is_instance_valid(e["car"]) and e["car"].visible:
				_movers.append(e["car"])

## How far across the road is really clear at each route point, left ("cl", the -lat side) and right ("cr"): rays level
## at a car's height (0,7 m) from the route's line, at the point and half way to each neighbour, past the cars (the
## rivals see those for themselves) but not the town's loose things, bins and the like, that stand in the road at the
## kerb. The route's line runs down the map's street, not always down the middle between the fronts: in the Rondas a
## wall 2,4 m off it where the half width is 3,8 m, and the two who keep out at 2,2 m went into it and stood there, and
## into a bin at the kerb further on (14 Dec 2026). At every race's start: the bins get knocked about.
func _measure_walls(rd: Dictionary) -> void:
	if G == null or not G.is_inside_tree():
		return
	var space: PhysicsDirectSpaceState3D = G.get_viewport().world_3d.direct_space_state
	var pts: PackedVector2Array = rd["pts"]
	var n_p := pts.size()
	var cl := PackedFloat32Array()
	var cr := PackedFloat32Array()
	cl.resize(n_p)
	cr.resize(n_p)
	for k in range(n_p):                         # (a point's: every 2 m of the stretch into it and the first 6 m out of it --
		var l_min := 9.0                         #  a bin is a car's width, and at the point and half way along one was missed)
		var r_min := 9.0
		for leg in [[maxi(k - 1, 0), k, 0.0, 1.0], [k, mini(k + 1, n_p - 1), 0.0, 6.0]]:
			var a: Vector2 = pts[leg[0]]
			var b: Vector2 = pts[leg[1]]
			var ln: float = a.distance_to(b)
			if ln < 0.5:
				continue
			var u: Vector2 = (b - a) / ln
			var right := Vector2(-u.y, u.x)
			var upto: float = ln if leg[3] == 1.0 else minf(ln, float(leg[3]))
			var d := 0.0
			while d <= upto:
				var at: Vector2 = a + u * d
				l_min = minf(l_min, minf(_wall_ray(space, at, -right), BulevarS.hasta(at, -right)))
				r_min = minf(r_min, minf(_wall_ray(space, at, right), BulevarS.hasta(at, right)))
				d += 2.0
		cl[k] = l_min
		cr[k] = r_min
	rd["cl"] = cl
	rd["cr"] = cr

## from p across the road along `side`: the distance to the first solid thing at 0,7 m that is not a car (9 m if none)
func _wall_ray(space: PhysicsDirectSpaceState3D, p: Vector2, side: Vector2) -> float:
	var y: float = MapData.height(p) + 0.7
	var ex: Array[RID] = []
	for _t in range(5):
		var e: Vector2 = p + side * 9.0
		var rq := PhysicsRayQueryParameters3D.create(Vector3(p.x, y, p.y), Vector3(e.x, y, e.y))
		rq.exclude = ex
		rq.hit_back_faces = true
		var hit: Dictionary = space.intersect_ray(rq)
		if hit.is_empty():
			return 9.0
		var co = hit.get("collider")
		if co is VehicleBody3D:
			ex.append((co as CollisionObject3D).get_rid())
			continue
		var hp: Vector3 = hit["position"]
		return Vector2(hp.x, hp.z).distance_to(p)
	return 9.0

## (the self-test's) what a car that crawls with the needle at the top is touching, by its own shapes
func _held_by(c) -> String:
	var out := "(%.1f, %.1f) %.2f m over the ground, up %.2f, v %s, %d wheels down" % [c.p.x, c.p.y, c.global_position.y - MapData.height(c.p), c.global_basis.y.y, str(c.linear_velocity),
		c.wheels.filter(func(w): return w.is_in_contact()).size()]
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	for cs in c.get_children():
		if not (cs is CollisionShape3D) or cs.disabled or cs.shape == null:
			continue
		var sq := PhysicsShapeQueryParameters3D.new()
		sq.shape = cs.shape
		sq.transform = cs.global_transform
		sq.collision_mask = c.collision_mask
		sq.margin = 0.05
		sq.exclude = [c.get_rid()]
		for h in space.intersect_shape(sq, 6):
			var co = h["collider"]
			var info: Dictionary = space.get_rest_info(sq)
			out += " | %s %s of %s layer %d at %s rest %s" % [co.get_class(), co.name, co.get_parent().name, co.collision_layer, str(co.global_position), str(info.get("normal", ""))]
			if co.has_meta("kind"):
				out += " kind " + str(co.get_meta("kind"))
	return out

## (the self-test's) a rival about to be put back: which rule, where across the road, what solid is round it and how
## near the others, the posted Tricornio, the tractor, your car, Xandro's crowd and the parked cars are
func _why_stuck(r: Dictionary, c, pts: PackedVector2Array, cum: PackedFloat32Array, hws: PackedFloat32Array, wp: int, on_short: bool) -> String:
	var trig := "flip" if c.flipped() else ("stuck%.1f" % float(r["stuck_t"]) if float(r["stuck_t"]) > 4.5 else "prog%.1f" % float(r["prog_t"]))
	var s_now: float = float(r.get("s", cum[clampi(wp - 1, 0, pts.size() - 1)]))
	var q: Vector2 = _along_p(pts, cum, s_now)
	var dv: Vector2 = (_along_p(pts, cum, s_now + 2.0) - _along_p(pts, cum, s_now - 2.0)).normalized()
	var lat: float = (c.p - q).dot(Vector2(-dv.y, dv.x))
	var hw: float = hws[clampi(cum.bsearch(s_now), 0, hws.size() - 1)]
	var space: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state
	var sq := PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 2.5
	sq.shape = sph
	sq.transform = Transform3D(Basis(), Vector3(c.p.x, MapData.height(c.p) + 0.7, c.p.y))
	sq.exclude = [c.get_rid()]
	var touch: Array = []
	for h in space.intersect_shape(sq, 8):
		var co = h.get("collider")
		if co is Node:
			touch.append("%s/%s" % [(co as Node).get_parent().name if (co as Node).get_parent() != null else "", (co as Node).name])
	var near_r := INF
	for j in range(_n_racers):
		var oc = _movers[j]
		if oc != c and is_instance_valid(oc):
			near_r = minf(near_r, c.p.distance_to(oc.p))
	var near_c := INF
	for e in _crowd:
		var fig = e[0]
		if is_instance_valid(fig) and fig.get("p") != null:
			near_c = minf(near_c, c.p.distance_to(fig.p))
	var near_p := INF
	for k in _parked_at:
		for o in _parked_at[k]:
			if is_instance_valid(o):
				near_p = minf(near_p, c.p.distance_to(o.p))
	var d_of := func(o) -> float: return c.p.distance_to(o.p) if o != null and is_instance_valid(o) else INF
	return "%s at (%.1f,%.1f) %.1f m/s wp %d%s, %.1f m across of hw %.1f; racer %.1f, guard %.1f, tractor %.1f, you %.1f, crowd %.1f, parked %.1f; %s; touching %s" % [
		trig, c.p.x, c.p.y, c.forward_speed(), wp, " (short)" if on_short else "", lat, hw, near_r, d_of.call(_guard), d_of.call(_tractor), d_of.call(_player_car), near_c, near_p, String(r.get("dbg", "")), str(touch)]

## one thing on the road, as a rival sees it: how far ahead along its stretch, how far across the road, how wide, how fast
## along it -- if it is near enough to matter (into _win)
func _see(o, c, a_pt: Vector2, dir: Vector2, perp: Vector2, look: float) -> void:
	var op: Vector2 = o.p
	var rel: Vector2 = op - c.p
	if rel.length_squared() > (look + 6.0) * (look + 6.0):
		return
	var ah: float = rel.dot(dir)
	if ah < -5.0 or ah > look:
		return
	var ol: float = (op - a_pt).dot(perp)
	if absf(ol) > 9.0:
		return
	_win.append(ah)
	_win.append(ol)
	_win.append(float(o.spec["wid"]) * 0.5 + 0.1)
	_win.append((o.vel as Vector2).dot(dir))

## is that line across the road free of anything slower than `spd`, from just behind to a little past `upto`?
func _lane_free(cand: float, upto: float, spd: float) -> bool:
	for j in range(0, _win.size(), 4):
		var ah: float = _win[j]
		if ah < -4.0 or ah > upto + 10.0:
			continue
		if absf(_win[j + 1] - cand) < _win[j + 2] + MY_HALF + 0.1 and _win[j + 3] < spd + 1.0:
			return false
	return true

## Over the line, out of your sight, a rival goes off home: out of the way of the ones still to come (they stood where
## they stopped, at the kerb or not, and the ones behind could not get to the line for them, 9 Dec 2026). Its place in
## the race stays (progress), for the podium.
func _park_finished(r: Dictionary) -> void:
	var c = r["car"]
	c.set_speed(Vector2.ZERO)
	c.visible = false
	c.collision_layer = 0
	c.collision_mask = 0
	c.doze(true)
	r["parked"] = true

## a rival's own entry (both kinds of race)
func _new_rival(rc, col: int, i: int, slot_pos: Vector2, look: Dictionary, voice: String, grid_lat: float) -> Dictionary:
	rc.speed_boost = AI_BOOST
	return {
		"car": rc,
		"col": col,
		"pace": float(AI_PACES[i % AI_PACES.size()]),
		"lane0": float(AI_LANES[i % AI_LANES.size()]),
		"lat": grid_lat,
		"dodge": 0.0,
		"dodge_t": 0.0,
		"boost": AI_BOOST,
		"wp": 1,
		"lap": 0,
		"stuck_t": 0.0,
		"stuck_p": slot_pos,
		"progress": 0.0,
		"look": look,
		"launch": float(i / 2) * 0.3,  # (off the line row by row, not the seven at once into the first corner)
		"voice": voice,
		"sh": null,                  # the dirt shortcut it is on, if any (the route's "short")
		"sh_wp": 1,
		"takes": i % 2 == 1,         # (three of the seven take the shortcuts, the others keep to the asphalt)
		"done_sh": {},               # ...those it has been past already
	}

# ---------------- Race lifecycle ----------------
## Yes to a race: to black, the night and the grid set up behind it. The story's race (not won yet) has Xandro's rules
## first (_briefing); a day's race goes straight to the countdown. The user, 28 Nov 2026: "De aceptar la misión de
## Xandro a empezar la carrera pasa todo muy rápido. Estaría bien un fundido a negro".
func _start_sequence(r_idx: int, own_car, rented: bool) -> void:
	var brief: bool = not mission_won()
	var E = G.escenas
	E.hold()
	E.fade(1.0, 0.5, func():
		if G.clock >= 5.0 and G.clock < 21.5:
			G.set_time(NIGHT_HOUR)
		_begin_race(r_idx, own_car, rented, brief)
		if brief and running():
			_briefing()
		else:
			E.fade(0.0, 0.5, func(): G.cine_lock = false))

## The story's race, on black: everybody out of the cars and stood at the line before Xandro, then his rules with the
## camera on its own -- the whole grid, him, a pan along the racers' faces, the beacons of light while he says not to
## miss one, him from below, the grid from the air (the user, 28 Nov 2026: "que Xandro explique las normas de la
## carrera a los corredores con cámara cinemática y paneos de cámara (un enfoque a los puntos de luz cuando explique
## no saltarse los puntos de control)"). Black again, and into the cars for the countdown (_after_briefing).
var _x_was := {}                   # where Xandro stood before a scene took him (_xandro_home)
func _briefing() -> void:
	var E = G.escenas
	var u: Vector2 = _route["heading"]
	var r := Vector2(-u.y, u.x)
	var o: Vector2 = _route["pts"][0]
	if G.in_car != null:
		G.in_car.set_speed(Vector2.ZERO)
		G._exit_car()
	var face_x: float = atan2(u.x, u.y)
	var spots: Array = []                        # two rows of four at the line, facing him
	for row in range(2):
		for k in range(4):
			spots.append(o - u * (1.2 + 1.5 * row) + r * (-3.0 + 2.0 * k))
	G.player.p = spots[2]
	G.player.h = face_x
	G.player.sync()
	var j := 0
	for i in range(spots.size()):
		if i == 2 or j >= _rivals.size():
			continue
		var rv: Dictionary = _rivals[j]
		j += 1
		if is_instance_valid(rv["car"]):
			rv["car"].seat({}, 0)                # (out of the car for the talk)
		E.extra(rv["look"], String(rv["voice"]), spots[i], face_x)
	var xp: Vector2 = o + u * 3.2
	_xandro_to(xp, atan2(-u.x, -u.y))
	if _hud_slot != null and is_instance_valid(_hud_slot):
		_hud_slot.visible = false                # (the race's board, after his talk)
	if _hud_banner != null and is_instance_valid(_hud_banner):
		_hud_banner.visible = false              # (the countdown's 3, after it too: it pops again then)
	var at3 := func(p2: Vector2, hh: float) -> Vector3:
		return Vector3(p2.x, MapData.foot(p2) + hh, p2.y)
	var cp0: Vector2 = _checkpoints[0] if not _checkpoints.is_empty() else o + u * 60.0
	var cdir: Vector2 = (cp0 - o).normalized() if cp0.distance_to(o) > 1.0 else u
	var cside := Vector2(-cdir.y, cdir.x)
	var shots: Array = [
		[at3.call(o + u * 13.0 + r * 7.0, 5.0), at3.call(o + u * 11.0 + r * 4.5, 4.2), at3.call(o - u * 4.0, 1.0), at3.call(o - u * 1.0, 1.2), 6.0],
		[at3.call(o - u * 0.2 + r * 1.6, 1.75), at3.call(o + u * 0.4 + r * 1.0, 1.7), at3.call(xp, 1.55), at3.call(xp, 1.55), 5.0],
		[at3.call(o + u * 1.2 - r * 4.5, 1.6), at3.call(o + u * 1.2 + r * 4.5, 1.6), at3.call(o - u * 1.6 - r * 3.5, 1.35), at3.call(o - u * 1.6 + r * 3.5, 1.35), 6.0],
		[at3.call(cp0 - cdir * 16.0 + cside * 4.0, 1.2), at3.call(cp0 - cdir * 11.0 + cside * 2.5, 1.8), at3.call(cp0, 2.0), at3.call(cp0, 16.0), 5.0],
		[at3.call(o - u * 0.2 + r * 1.6, 1.75), at3.call(o + u * 0.4 + r * 1.0, 1.7), at3.call(xp, 1.55), at3.call(xp, 1.55), 5.0],      # (the rusted gates: the town's shortcuts)
		[at3.call(xp - u * 2.4 - r * 1.4, 0.9), at3.call(xp - u * 2.8 - r * 0.8, 1.0), at3.call(xp, 1.7), at3.call(xp, 1.75), 4.0],
		[at3.call(o + u * 8.0 + r * 3.0, 12.0), at3.call(o - u * 6.0 + r * 10.0, 22.0), at3.call(o - u * 6.0, 0.5), at3.call(o - u * 10.0, 0.5), 6.0],
	]
	E.fade(0.0, 0.6)
	E.talk(n.shown_name(), Loc.t("xandro_brief"), n.voice, shots, func():
		E.fade(1.0, 0.5, _after_briefing))

## on black after his rules: the racers back at their wheels, you at yours, him back at his door; then the countdown
func _after_briefing() -> void:
	var E = G.escenas
	E.end()
	G.cine_lock = true                           # (still black)
	for rv in _rivals:
		if is_instance_valid(rv["car"]):
			rv["car"].seat(rv["look"], 0)
	_xandro_home()
	if _hud_slot != null and is_instance_valid(_hud_slot):
		_hud_slot.visible = true
	if _player_car != null and is_instance_valid(_player_car):
		if G.in_car != _player_car:
			G._enter_car(_player_car)
		G.cam_yaw = _player_car.h
	if running():
		G.side["stage"] = "countdown"
		_cd_t = COUNTDOWN_S
		_cd_last = 4
		G.hud.show_card(Loc.t("xandro_story_title"), Loc.t(String(_route["name_key"])))
		run_show()
	E.fade(0.0, 0.6, func(): G.cine_lock = false)

## Xandro taken somewhere for a scene, standing still there; and back where he was
func _xandro_to(at: Vector2, h: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	if _x_was.is_empty():
		_x_was = {"p": n.p, "h": n.h, "still": n.still, "home": n.home}
	n.p = at
	n.home = at
	n.h = h
	n.still = true
	n.sync()

func _xandro_home() -> void:
	if _x_was.is_empty() or n == null or not is_instance_valid(n):
		_x_was = {}
		return
	n.p = _x_was["p"]
	n.home = _x_was["home"]
	n.h = _x_was["h"]
	n.still = _x_was["still"]
	n.sync()
	_x_was = {}

func _grid_slots() -> Array:
	var u: Vector2 = _route["heading"]
	var origin: Vector2 = _route["pts"][0]
	var rightv := Vector2(-u.y, u.x)
	var slots: Array = []
	for i in 8:
		var col := -1.75 if i % 2 == 0 else 1.75
		slots.append(origin - u * (6.0 + float(i / 2) * 6.5) + rightv * col)
	return slots

func _begin_race(r_idx: int, own_car, rented: bool, brief := false) -> void:
	abort(true)
	_arrive("taller", post)
	_route = get_route(r_idx)
	_measure_walls(_route)
	var laps: int = int(_route["laps"])
	var pts: PackedVector2Array = _route["pts"]
	var n_pts := pts.size()
	_checkpoints.clear()
	_cp_path_idx.clear()
	_cp_s.clear()
	var cum_r: PackedFloat32Array = _route["cum"]
	for lap in range(laps):
		for j in range((_route["base_cps"] as Array).size()):
			_checkpoints.append(_route["base_cps"][j])
			_cp_path_idx.append(int(_route["base_cp_idx"][j]) + lap * (n_pts - 1))
			_cp_s.append(float(lap) * float(_route["lap_len"]) + cum_r[int(_route["base_cp_idx"][j])])
	_cp_i = 0
	_out_t = 0.0
	_cd_t = COUNTDOWN_S
	_cd_last = 4
	_revving = false
	_race_t = 0.0

	# Police off; the route closed to the town's traffic once the grid is set (_close_route, below)
	_was_muted = G.police.muted
	if G.police.chasing or G.police.heat > 0.0:
		G.police.reset()
	G.police.muted = true

	# Grid geometry: 2x4 behind this race's start line
	var grid_h := atan2(_route["heading"].x, _route["heading"].y)
	var grid_slots := _grid_slots()
	var colors := CAR_COLORS.duplicate()

	# Player Seta Panda (slot 7 = 8th on the grid)
	var p_pos: Vector2 = grid_slots[7]
	if rented or own_car == null or not is_instance_valid(own_car):
		_loan_car = CarS.new()
		G.add_child(_loan_car)
		_loan_car.setup("panda", int(colors[7]), p_pos, grid_h)
		G.cars.append(_loan_car)
		_player_car = _loan_car
	else:
		_loan_car = null
		_player_car = own_car
		_player_car.doze(false)
		_player_car.place(p_pos, grid_h)
	_player_car.unbreakable = true
	_player_car.repair()
	_player_car.set_speed(Vector2.ZERO)
	_player_car.set_lights(true, true)
	_p_boost0 = _player_car.speed_boost
	if G.in_car != _player_car:
		G._enter_car(_player_car)

	# 7 Rival Seta Pandas (slots 0..6, distinct colours)
	_rivals.clear()
	for i in range(7):
		var rc = CarS.new()
		G.add_child(rc)
		rc.setup("panda", int(colors[i]), grid_slots[i], grid_h)
		var r_voice: String = "adult_m" if i % 2 == 0 else "adult_f"
		var r_look: Dictionary = G._neighbour_look(r_voice)
		rc.seat(r_look, 0)
		rc.unbreakable = true
		rc.repair()
		rc.set_speed(Vector2.ZERO)
		rc.set_lights(true, true)
		_rivals.append(_new_rival(rc, int(colors[i]), i, grid_slots[i], r_look, r_voice, -1.75 if (i % 2) == 0 else 1.75))

	# Slow ITV-less tractor cameo along a straight stretch of the route
	_spawn_tractor_cameo(pts)
	_close_route()
	_race_fx(true)

	# 3D Checkpoint beacons & race HUD
	_make_beacons()
	_update_beacons()
	_make_hud()
	_update_minimap(true)

	G.side = {
		"id": "trabajo",
		"kind": "xandro",
		"stage": "briefing" if brief else "countdown",      # (the story's: Xandro's rules first, _briefing)
		"t": 0.0,
		"route": r_idx,
		"rented": rented,
		"pos": 8,
		"laps": laps,
	}
	if not brief:
		G.hud.show_card(Loc.t("faena_title_xandro" if mission_won() else "xandro_story_title"), Loc.t(String(_route["name_key"])))      # (the first race is the story's: Missions.AFTER)
	run_show()

func _spawn_tractor_cameo(pts: PackedVector2Array) -> void:
	if pts.size() < 12:
		return
	var idx: int = int(_route.get("tractor_i", -1))       # (on a long straight of wide asphalt: get_route _tractor_spot)
	if idx < 0:
		idx = int(pts.size() * 0.58)
	idx = clampi(idx, 2, pts.size() - 3)
	var p: Vector2 = pts[idx]
	var dir: Vector2 = (pts[idx + 1] - p).normalized()
	var h: float = atan2(dir.x, dir.y)
	_tractor = CarS.new()
	G.add_child(_tractor)
	_tractor.setup("tractor", 0x3f8fd0, p + Vector2(-dir.y, dir.x) * 1.9, h)
	_tractor.seat(G._neighbour_look("old_m"), 0)
	_tractor.unbreakable = true
	_tractor.set_lights(true, false)
	_tractor_wp = idx + 1

func _make_beacons() -> void:
	_lights.create(G)

func _update_beacons() -> void:
	_lights.show_point(_checkpoints, _cp_i)

func _clear_beacons() -> void:
	_lights.clear()

func _make_hud() -> void:
	_clear_hud()
	if G.hud == null or G.hud.play_ui == null:
		return
	var panel: PanelContainer = G.hud._skinned("slate")
	var font := MenuS.paint_font()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 5)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_pos = Label.new()
	_hud_pos.add_theme_font_override("font", font)
	_hud_pos.add_theme_font_size_override("font_size", 36)
	_hud_pos.add_theme_color_override("font_color", G.hud.GOLD)
	_hud_pos.add_theme_color_override("font_outline_color", Color("1a120c"))
	_hud_pos.add_theme_constant_override("outline_size", 6)
	var of_lbl := Label.new()
	of_lbl.text = "/ 8"
	of_lbl.size_flags_vertical = Control.SIZE_SHRINK_END
	of_lbl.add_theme_font_override("font", font)
	of_lbl.add_theme_font_size_override("font_size", 20)
	of_lbl.add_theme_color_override("font_color", Color("d8cbb4"))
	of_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_hud_pos)
	top.add_child(of_lbl)
	vb.add_child(top)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(148.0, 2.0)
	rule.color = Color(1.0, 0.96, 0.88, 0.28)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rule)
	_hud_lap = G.hud._label(14, Color("e6dac2"))
	_hud_time = G.hud._label(18, G.hud.CREAM)
	for lb in [_hud_pos, _hud_lap, _hud_time]:
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_hud_lap)
	vb.add_child(_hud_time)
	_hud_slip = G.hud._label(15, Color("8fd4ff"))
	_hud_slip.text = Loc.t("xandro_rebufo")
	_hud_slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_slip.visible = false
	vb.add_child(_hud_slip)
	panel.add_child(vb)
	panel.rotation = deg_to_rad(-1.2)
	_hud_box = panel
	_hud_slot = G.hud._slot(G.hud.play_ui, panel, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_BEGIN, 16, 16)
	Controls.device_changed.connect(_place_race_board)
	G.hud.obj_box.resized.connect(_place_race_board)
	_place_race_board()

	_hud_banner = Label.new()
	_hud_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hud_banner.offset_left = -260.0
	_hud_banner.offset_right = 260.0
	_hud_banner.offset_top = 246.0
	_hud_banner.offset_bottom = 358.0
	_hud_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hud_banner.add_theme_font_override("font", font)
	_hud_banner.add_theme_font_size_override("font_size", 82)
	_hud_banner.add_theme_color_override("font_color", Color("d94a2b"))
	_hud_banner.add_theme_color_override("font_outline_color", Color("2b1b11"))
	_hud_banner.add_theme_constant_override("outline_size", 14)
	_hud_banner.add_theme_color_override("font_shadow_color", Color(0.1, 0.06, 0.03, 0.65))
	_hud_banner.add_theme_constant_override("shadow_offset_x", 4)
	_hud_banner.add_theme_constant_override("shadow_offset_y", 5)
	_hud_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	G.hud.play_ui.add_child(_hud_banner)
	_pop_banner("3", Color("d94a2b"))

func _pop_banner(txt: String, col: Color, outline := Color("2b1b11")) -> void:
	if _hud_banner == null or not is_instance_valid(_hud_banner):
		return
	_hud_banner.text = txt
	_hud_banner.modulate.a = 1.0
	_hud_banner.visible = true
	_hud_banner.add_theme_color_override("font_color", col)
	_hud_banner.add_theme_color_override("font_outline_color", outline)
	_hud_banner.pivot_offset = _hud_banner.size * 0.5
	_hud_banner.scale = Vector2(1.28, 1.28)
	var tw: Tween = _hud_banner.create_tween()
	tw.tween_property(_hud_banner, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Leave the pedals, shortcuts and temporary resource strip clear on phones.
func _place_race_board() -> void:
	_hud_box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if Touch.on else Control.SIZE_SHRINK_END
	_hud_slot.add_theme_constant_override("margin_left", 24 if Touch.on else 16)
	var top := 16
	if Touch.on:
		top = G.hud.obj_slot.get_theme_constant("margin_top") + ceili(G.hud.obj_box.size.y) + 18
	_hud_slot.add_theme_constant_override("margin_top", top)

func _clear_hud() -> void:
	if Controls.device_changed.is_connected(_place_race_board):
		Controls.device_changed.disconnect(_place_race_board)
	if _hud_slot != null and is_instance_valid(_hud_slot):
		G.hud.obj_box.resized.disconnect(_place_race_board)
		_hud_slot.queue_free()
	if _hud_banner != null and is_instance_valid(_hud_banner):
		_hud_banner.queue_free()
	_hud_slot = null
	_hud_box = null
	_hud_banner = null
	_hud_pos = null
	_hud_lap = null
	_hud_time = null
	_hud_slip = null

func _update_hud(pos: int) -> void:
	if _hud_pos == null or not is_instance_valid(_hud_pos):
		return
	var ord_sfx: String = "º" if Loc.lang in ["es", "pt", "br", "it"] else ("位" if Loc.lang == "ja" else _en_ord(pos))
	if Loc.lang == "fr":
		ord_sfx = "er" if pos == 1 else "e"
	_hud_pos.text = "%d%s" % [pos, ord_sfx]
	_hud_pos.add_theme_color_override("font_color", G.hud.GOLD if pos <= 3 else G.hud.CREAM)
	var laps: int = int(_route.get("laps", 1))
	var per_lap: int = maxi(1, (_route.get("base_cps", []) as Array).size())
	var cur_lap: int = clampi(_cp_i / per_lap + 1, 1, laps)
	var cp_in_lap: int = (_cp_i % per_lap) + 1
	_hud_lap.text = ("%s %d/%d · %d/%d" % [Loc.t("xandro_lap"), cur_lap, laps, cp_in_lap, per_lap]) if laps > 1 else ("%s %d/%d" % [Loc.t("xandro_cp"), mini(_cp_i + 1, _checkpoints.size()), maxi(1, _checkpoints.size())])
	var mins := int(_race_t) / 60
	var secs := fmod(_race_t, 60.0)
	_hud_time.text = "%d:%04.1f" % [mins, secs]

static func _en_ord(pos: int) -> String:
	return "st" if pos == 1 else ("nd" if pos == 2 else ("rd" if pos == 3 else "th"))

func _update_minimap(with_route := false) -> void:
	if G.hud == null:
		return
	var rcars: Array = []
	for r in _rivals:
		var c = r["car"]
		if is_instance_valid(c):
			rcars.append([c.p, Color.hex((int(r["col"]) << 8) | 0xff)])
	if _coop_race:
		var my_pid: int = G.coop_mgr.my_id if (G.get("coop_mgr") != null and G.coop_mgr.connected) else 1
		for pid in _coop_human_cars:
			if int(pid) == my_pid:
				continue
			var hc = _coop_human_cars[pid]
			if hc != null and is_instance_valid(hc):
				rcars.append([hc.p, Color("38d64d")])
	G.hud.minimap.race_cars = rcars
	G.hud.bigmap.race_cars = rcars
	if with_route:
		var rpts: PackedVector2Array = _route.get("pts", PackedVector2Array())
		G.hud.minimap.race_route = rpts
		G.hud.bigmap.race_route = rpts

func countdown_hold(c, thr: float) -> bool:
	if not running() or G.side.get("stage", "") != "countdown":
		return false
	if c == _player_car:
		if thr > 0.35:
			_revving = true
		return true
	if _coop_race and G.get("coop_local") != null and G.coop_local.active and c in _coop_human_cars.values():
		return true
	return false

func _player_progress() -> float:
	if _player_car == null or not is_instance_valid(_player_car):
		return -1.0
	if _cp_i >= _checkpoints.size():
		return 1e9
	var cp_pos: Vector2 = _checkpoints[_cp_i]      # (in metres round the race, as the rivals' progress: _drive_ai)
	var next_d: float = _player_car.p.distance_to(cp_pos)
	return float(_cp_s[_cp_i]) - next_d

func _compute_pos() -> int:
	# At the final checkpoint the player's progress is a sentinel. Only
	# finishers count now, including cars already removed from the road.
	var finished := not _checkpoints.is_empty() and _cp_i >= _checkpoints.size()
	var my_prog := _player_progress()
	var pos := 1
	for r in _rivals:
		if r.has("fin_t") or (not finished and float(r.get("progress", -1.0)) > my_prog):
			pos += 1
	if _coop_race:
		var my_pid: int = G.coop_mgr.my_id if (G.get("coop_mgr") != null and G.coop_mgr.connected) else 1
		for pid in _coop_finishes:
			if int(pid) != my_pid and float(_coop_finishes[pid].time) <= _race_t:
				pos += 1
		if not finished:
			for pid in _coop_prog:
				if int(pid) != my_pid and not _coop_finishes.has(pid) and float(_coop_prog[pid]) > my_prog:
					pos += 1
	return pos

func _drive_ai(r: Dictionary, dt: float) -> void:
	var c = r["car"]
	if not is_instance_valid(c):
		return
	var closed: bool = bool(_route["closed"])
	var laps: int = int(_route["laps"])
	var lap: int = int(r["lap"])
	# The line it follows: the route's, or a dirt shortcut's while it is on one (its own points, from the route's point
	# ia to its point ib)
	var sh = r.get("sh")
	var in_olvido: bool = sh != null and sh.has("olvido")
	var P: Dictionary = _route if sh == null else sh
	var pts: PackedVector2Array = P["pts"]
	var cum: PackedFloat32Array = P["cum"]
	var vlim: PackedFloat32Array = P["vlim"]
	var hws: PackedFloat32Array = P["hw"]
	var dirts: PackedByteArray = P["dirt"]
	var lanes: PackedFloat32Array = P.get("lane", PackedFloat32Array())
	var n_pts := pts.size()
	var wp: int = int(r["wp"]) if sh == null else int(r["sh_wp"])
	if r.has("parked"):                          # (over the line: gone home, _park_finished)
		return
	if _race_t < float(r.get("launch", 0.0)):
		c.drive(0.0, 0.0, true, true, dt)
		return
	# Rescue if flipped or stuck > 3 s
	if c.p.distance_to(r["stuck_p"]) < 1.2:
		r["stuck_t"] = float(r["stuck_t"]) + dt
	else:
		r["stuck_t"] = 0.0
		r["stuck_p"] = c.p
	if float(r.get("progress", 0.0)) > float(r.get("prog_best", -1.0)) + 3.0:
		r["prog_best"] = float(r.get("progress", 0.0))
		r["prog_t"] = 0.0
	else:
		r["prog_t"] = float(r.get("prog_t", 0.0)) + dt      # (rocking to and fro at a wall, backing off and in again: no further round)
	# held by something it drags or scrapes along: the needle at the top and the car at a walk (25 Dec 2026, the last one in
	# the ferial: 25 m/s and 40 m in half a minute). It moves a little, so neither rule above sees it.
	r["crawl_t"] = float(r.get("crawl_t", 0.0)) + dt
	if float(r["crawl_t"]) >= 1.0:
		var going: float = c.forward_speed()
		var held_back: bool = going > 8.0 and c.p.distance_to(r.get("crawl_p", c.p)) < going * float(r["crawl_t"]) * 0.35 and r.has("crawl_p")
		r["crawl_n"] = int(r.get("crawl_n", 0)) + 1 if held_back else 0
		r["crawl_t"] = 0.0
		r["crawl_p"] = c.p
	var crawling: bool = int(r.get("crawl_n", 0)) >= 3
	if crawling:
		r["crawl_n"] = 0
		if r.has("resc_at"):
			print("ARRASTRE %s: %s" % [String(_route.get("id", "")), _held_by(c)])
	if c.flipped() or crawling or float(r["stuck_t"]) > 4.5 or float(r["prog_t"]) > 8.0:
		if r.has("resc_at"):                     # (the self-test's: what held it, before it is moved)
			if not r.has("resc_why"):
				r["resc_why"] = []
			r["resc_why"].append(_why_stuck(r, c, pts, cum, hws, wp, sh != null))
		# put back on its line a little further on than it got (past a hairpin it could not get round, past what held it
		# up with no side free -- you on the grid, a broken-down car --), square along the road, clear of the others
		var s_at: float = float(r.get("s", cum[clampi(wp - 1, 0, n_pts - 1)])) + 6.0
		var past: float = float(r.get("blk_s", -1.0))
		if past >= 0.0 and not c.flipped():
			s_at = maxf(s_at, past + 8.0)
		r["blk_s"] = -1.0
		var js: float = float((_route.get("jump", {}) as Dictionary).get("s", -999.0))
		if sh == null and s_at > js - 8.0 and s_at < js + 8.0:
			s_at = js + 12.0                         # (not on top of the trailer: past it)
		s_at = minf(s_at, cum[n_pts - 1] - 1.0)
		for _try in range(4):
			var clear := true
			var q0: Vector2 = _along_p(pts, cum, s_at)
			for j2 in range(_n_racers):
				var oc = _movers[j2]
				if oc != c and is_instance_valid(oc) and (oc.p as Vector2).distance_to(q0) < 4.5:
					clear = false
			if clear or s_at >= cum[n_pts - 1] - 8.0:
				break
			s_at = minf(s_at + 7.0, cum[n_pts - 1] - 1.0)
		var q: Vector2 = _along_p(pts, cum, s_at)
		var b_dir: Vector2 = (_along_p(pts, cum, s_at + 3.0) - _along_p(pts, cum, s_at - 3.0)).normalized()
		if b_dir.length_squared() < 0.5:
			b_dir = Vector2(sin(c.h), cos(c.h))
		var k_at: int = clampi(cum.bsearch(s_at), 1, n_pts - 1)
		var rightv := Vector2(-b_dir.y, b_dir.x)
		var lat0: float = clampf(float(r["lane0"]), -1.8, 1.8) if hws[k_at] > 2.9 else 0.0
		c.place(q + rightv * lat0, atan2(b_dir.x, b_dir.y))
		r["lat"] = lat0
		r["s"] = s_at
		r["rescues"] = int(r.get("rescues", 0)) + 1
		if r.has("resc_at"):                     # (the self-test's: where and why)
			r["resc_at"].append("%s(%.0f,%.0f)%s" % ["F" if c.flipped() else ("B" if past >= 0.0 else "S"), c.p.x, c.p.y, "" if sh == null else "sh"])
		c.set_speed(b_dir * 8.0)
		r["stuck_t"] = 0.0
		r["prog_t"] = 0.0
		r["stuck_p"] = c.p
		wp = k_at
		if sh == null:
			r["wp"] = wp
		else:
			r["sh_wp"] = wp
		return

	# Along the line: past a point once level with it (its stretch's end), or near it; then where it is, in metres
	wp = clampi(wp, 1, n_pts - 1)
	var fwd_c := Vector2(sin(c.h), cos(c.h))
	while wp < n_pts - 1:
		var seg: Vector2 = pts[wp] - pts[wp - 1]
		var sl: float = seg.length()
		if sl < 0.01 or (c.p - pts[wp - 1]).dot(seg / sl) >= sl - 0.5 or c.p.distance_to(pts[wp]) < 3.0:
			wp += 1
			continue
		# turned in early at a sharp corner (it aims round it): on the next stretch already, and going along it
		var nxt: Vector2 = pts[wp + 1] - pts[wp]
		var d_here: float = Geometry2D.get_closest_point_to_segment(c.p, pts[wp - 1], pts[wp]).distance_to(c.p)
		var d_next: float = Geometry2D.get_closest_point_to_segment(c.p, pts[wp], pts[wp + 1]).distance_to(c.p)
		if nxt.length_squared() > 0.01 and d_next < d_here and fwd_c.dot(nxt.normalized()) > 0.3:
			wp += 1
		else:
			break
	var a_i := wp - 1
	var b_i := wp
	var leg: Vector2 = pts[b_i] - pts[a_i]
	var dir: Vector2 = leg.normalized() if leg.length_squared() > 0.01 else Vector2(sin(c.h), cos(c.h))
	var perp := Vector2(-dir.y, dir.x)
	var s_car: float = clampf(cum[a_i] + (c.p - pts[a_i]).dot(dir), cum[a_i], cum[b_i])
	r["s"] = s_car
	var at_end: bool = wp >= n_pts - 1 and (c.p.distance_to(pts[n_pts - 1]) < 14.0 or s_car >= cum[n_pts - 1] - 1.0)
	var main_n: int = (_route["pts"] as PackedVector2Array).size()
	var main_cum: PackedFloat32Array = _route["cum"]
	var lap_len: float = float(_route["lap_len"])
	if sh != null:
		if at_end and (not in_olvido or c.p.distance_to(pts[-1]) < 2.8):
			r["sh"] = null
			r["done_sh"][int(sh["ia"])] = lap
			r["wp"] = mini(int(sh["ib"]) + 1, main_n - 1)
			r["progress"] = float(lap) * lap_len + main_cum[int(sh["ib"])]
			return
		r["sh_wp"] = wp
		if sh.has("atajo"):
			_atajo_burst(c, String(sh["atajo"]))
	else:
		if at_end:
			if closed and lap + 1 < laps:
				lap += 1
				wp = 1
				r["done_sh"] = {}
			else:
				lap = laps
		# onto a shortcut at its start: a dirt one if it is one that takes them, a town's as a back-marker (_atajo_goes)
		if lap < laps:
			for s2 in _route.get("short", []):
				var ia: int = int(s2["ia"])
				if wp > ia and wp <= ia + 3 and int((r["done_sh"] as Dictionary).get(ia, -1)) != lap:
					var town: bool = (s2 as Dictionary).has("atajo")
					if (town and _atajo_goes(r, s2, s_car)) or (not town and bool(r["takes"])):
						if town:
							_atajo_took(r, s2)
						r["sh"] = s2
						r["sh_wp"] = 1
						break
		r["wp"] = wp
	r["lap"] = lap
	var s_main: float = s_car
	if sh != null:
		var ia2: int = int(sh["ia"])
		s_main = main_cum[ia2] + (main_cum[int(sh["ib"])] - main_cum[ia2]) * s_car / maxf(1.0, float(sh["len"]))
	r["progress"] = float(lap) * lap_len + s_main

	if lap >= laps:
		if not r.has("fin_t"):
			r["fin_t"] = _race_t
		if _race_t - float(r["fin_t"]) < 1.2 or (_player_car != null and is_instance_valid(_player_car) and _player_car.p.distance_to(c.p) < 70.0):
			c.drive(0.0, 0.0, true, true, dt)    # (over the line first, braking; and where you can see it)
		else:
			_park_finished(r)
		return

	var my_lat: float = (c.p - pts[a_i]).dot(perp)
	var hw_here: float = hws[b_i]
	# as far across as it may go each way: the route's half width, or nearer where a wall stands (the route's line is
	# not always down the middle of the street: _measure_walls; on a shortcut, the half width)
	var w_l: PackedFloat32Array = P.get("cl", PackedFloat32Array())
	var w_r: PackedFloat32Array = P.get("cr", PackedFloat32Array())
	var b_l: float = maxf(0.3, (minf(hw_here, w_l[b_i]) if b_i < w_l.size() else hw_here) - 1.05)
	var b_r: float = maxf(0.3, (minf(hw_here, w_r[b_i]) if b_i < w_r.size() else hw_here) - 1.05)
	var bound: float = minf(b_l, b_r)
	var single: bool = b_l + b_r < 2.0                 # (a lane barely a car wide: in single file, no going round)
	var spd: float = c.forward_speed()
	var skill: float = float(r["pace"])
	var dirt: bool = dirts[b_i] == 1

	# The catch-up: on its car's speed_boost. You far ahead, more (up to AI_BOOST_MAX); it far ahead of you, a little
	# less (down to AI_BOOST_MIN), though not in the last stretch: there it races as it is. (Progress in metres.)
	var my_prog := float(r["progress"])
	var total_prog := float(laps) * lap_len
	var boost_to := AI_BOOST
	if _player_car != null:
		var gap: float = _player_progress() - my_prog
		if gap > 60.0:
			boost_to = lerpf(AI_BOOST, AI_BOOST_MAX, clampf((gap - 60.0) / 300.0, 0.0, 1.0))
		elif gap < -150.0 and my_prog < total_prog - 350.0:
			boost_to = lerpf(AI_BOOST, AI_BOOST_MIN, clampf((-gap - 150.0) / 300.0, 0.0, 1.0))
	r["boost"] = move_toward(float(r["boost"]), boost_to, 0.04 * dt)
	var boost: float = clampf(float(r["boost"]) * (1.0 + SLIP_MAX * float(_slip.get(c, 0.0))), AI_BOOST_MIN, AI_BOOST_MAX)      # (and a tow in another's slipstream)
	c.speed_boost = boost

	# The speed the road ahead allows: the bends' limits worked out with the route (get_route "vlim"), braking at
	# A_BRAKE from here; each rival's grip by its skill.
	var yard_start: int = _route["yard_start"]
	var in_silos := int(_route["silo_start"]) >= 0 and (sh != null or (wp >= int(_route["silo_start"]) and wp <= int(_route["silo_end"])))
	var in_aspas := sh == null and wp >= int(_route["aspas_start"]) and wp <= int(_route["aspas_end"])
	var run_up := false
	var takeoff := false
	if in_aspas:
		var along: float = (c.p - Aspas.Site.LIP).dot(Aspas.Site.F)
		run_up = along < -12.0
		takeoff = not run_up and along < 2.0
	if in_olvido:
		run_up = c.p.y < 460.0
		takeoff = not run_up and c.p.y < 472.0
	var approach: bool = (in_silos and c.p.y < -1114) or run_up
	var allow := 99.0
	for k in range(maxi(0, wp - 2), mini(n_pts, b_i + 2)):
		var d: float = cum[k] - s_car
		# Keep the slow speed until the rear wheels clear the corner.
		var tight := k < yard_start and sh == null and vlim[k] <= Vendimia.TURN_SPEED
		if d < (-3.0 if tight else -1.0):
			continue
		allow = minf(allow, sqrt(vlim[k] * vlim[k] + 2.0 * A_BRAKE * maxf(0.0, d - 3.0)))
	var want: float = minf(25.0 * CarS.pace * boost * skill * (0.9 if dirt else 1.0), allow * sqrt(skill) * (1.0 + (boost - AI_BOOST) * 0.5) * (1.0 - 0.1 * float(G.road_wet)))

	# What is ahead: the other racers, the tractor, the police and any car of the town's still about (this tick's
	# _movers), and the cars parked on the stretches just ahead (_parked_at)
	var look: float = AHEAD + maxf(0.0, spd) * 0.5
	var a_pt: Vector2 = pts[a_i]
	_win.resize(0)
	for o in _movers:
		if o != c and is_instance_valid(o):
			if (in_silos or in_aspas) and absf(o.global_position.y - c.global_position.y) > 2.0:
				continue # The other Panda is on the other floor of the shed.
			_see(o, c, a_pt, dir, perp, look)
	var moving_end := _win.size()    # A car parked beside a gate is not waiting to merge.
	if sh == null:
		for k in range(b_i, mini(n_pts, b_i + 3)):
			var here = _parked_at.get(k)
			if here != null:
				for o in here:
					if is_instance_valid(o):
						_see(o, c, a_pt, dir, perp, look)
	# its own line across the road, or the one it pulled out to for a while; square up a trailer (lane 0) and in single
	# file down a lane a car wide
	r["dodge_t"] = maxf(0.0, float(r["dodge_t"]) - dt)
	var fixed_lane: float = lanes[b_i] if b_i < lanes.size() else NAN
	var queue := sh == null and yard_start >= 0 and (not is_nan(fixed_lane) or (b_i < yard_start and s_car >= cum[yard_start] - 50.0))
	var farm_lane: bool = _route["silo_start"] >= 0 or (_route["aspas_start"] >= 0 and wp >= _route["aspas_start"] - 3 and wp <= _route["aspas_end"])
	if (farm_lane or (sh == null and _route["id"] == "estacion") or in_olvido) and not is_nan(fixed_lane):
		queue = true
	var keep_l: float = b_l                           # (its own line as narrow as the road gets a little ahead, in time to get
	var keep_r: float = b_r                           #  over: the two out at 2.2 m met the narrow street with the
	var s_keep: float = s_car + 8.0 + maxf(0.0, spd) * 1.2      #  corner of a house and were stuck there, the Rondas and the
	for k in range(b_i, n_pts):                       #  Avenidas, 14 Dec 2026)
		if cum[k] > s_keep:
			break
		keep_l = minf(keep_l, maxf(0.0, (minf(hws[k], w_l[k]) if k < w_l.size() else hws[k]) - 1.05))
		keep_r = minf(keep_r, maxf(0.0, (minf(hws[k], w_r[k]) if k < w_r.size() else hws[k]) - 1.05))
	var target_lat: float = clampf(float(r["lane0"]), -keep_l, keep_r) if keep_l + keep_r > 0.0 else 0.0
	if in_silos or in_aspas or in_olvido:
		target_lat = 0.0 # The wall rays run at ground level, even on the roof.
	elif single:
		target_lat = (b_r - b_l) * 0.5               # (the middle of what is clear)
	elif not is_nan(fixed_lane):
		target_lat = fixed_lane
	elif float(r["dodge_t"]) > 0.0:
		target_lat = clampf(float(r["dodge"]), -b_l, b_r)
	# the nearest thing slower than it in the line it is on or going to: round it on whichever side is free (nearer
	# where it is), or behind it at its speed if neither is
	var blk_d := INF
	var blk_v := 0.0
	var blk_lat := 0.0
	var blk_w := 0.0
	for j in range(0, _win.size(), 4):
		var ah: float = _win[j]
		# Leave the gap on the climb. Braking on the last sheet for
		# someone already on the far roof makes the jump too short.
		if takeoff and ah > 10.0 and _win[j + 3] > 3.0:
			continue
		if queue and j < moving_end:
			# Merge before steering into the gate. When level, the car on
			# the right (inside of the turn) goes first. Hold a gap even
			# at equal speeds, so two Pandas never aim for the same lip.
			var across := _win[j + 1] - my_lat
			if (ah > 0.8 or (ah >= -0.8 and across > 0.0)) and ah < 18.0 and absf(across) < 5.0:
				var space := ah - 5.0 - clampf(spd * 0.32, 0.0, 4.5)
				if approach:
					# Leave room for the drop and a run-up to the second jump.
					space = ah - 7.0 - clampf(spd * 0.65, 0.0, 8.0)
				elif (in_silos and c.p.y > -1090) or (in_aspas and c.p.x > -650):
					# Once down, clear the scale without queuing on the landing.
					space = ah - 4.2 - maxf(spd, 0.0) * 0.12
				want = minf(want, maxf(0.0, _win[j + 3] + space * 0.9))
				if ah < 4.5 and absf(across) > 1.0:
					target_lat = clampf(my_lat, -b_l, b_r)
		if ah < 0.5 or ah >= blk_d:
			continue
		var ol: float = _win[j + 1]
		var ow: float = _win[j + 2]
		if (_win[j + 3] < spd - 0.5 or absf(_win[j + 3]) < 0.8) and (absf(ol - my_lat) < ow + MY_HALF or absf(ol - target_lat) < ow + MY_HALF):      # (slower, or standing)
			blk_d = ah
			blk_v = _win[j + 3]
			blk_lat = ol
			blk_w = ow
	if blk_d < INF:
		var pick := INF
		var c_left: float = blk_lat - blk_w - MY_HALF - 0.55      # (round it with room: at 0,3 m they clipped the posted
		var c_right: float = blk_lat + blk_w + MY_HALF + 0.55     #  Tricornio's corner and stood there, 14 Dec 2026)
		if c_left >= -b_l and c_left <= b_r and _lane_free(c_left, blk_d, spd):
			pick = c_left
		if c_right <= b_r and c_right >= -b_l and _lane_free(c_right, blk_d, spd) and (pick == INF or absf(c_right - my_lat) < absf(pick - my_lat)):
			pick = c_right
		if pick != INF and is_nan(fixed_lane) and not queue:
			r["dodge"] = pick
			r["dodge_t"] = 2.5
			target_lat = pick
		else:
			want = minf(want, maxf(0.0, blk_v) + maxf(0.0, blk_d - 5.5) * 0.6)
			r["blk_s"] = s_car + blk_d if absf(blk_v) < 0.8 else -1.0
	else:
		r["blk_s"] = -1.0
	r["lat"] = move_toward(float(r["lat"]), target_lat, 3.0 * dt)

	# Steering: at a point a little ahead along the line (further at speed: round a roundabout's ring it no longer aims
	# across the island at a point past it), on its line across the road, and kept off a racer right beside it (gently
	# in a narrow street, or it is pushed into the fronts)
	var look_s: float = s_car + clampf(3.0 + maxf(0.0, spd) * 0.4, 4.5, 15.0) * (0.7 if hw_here < 3.0 else 1.0)      # (nearer in a narrow street: no cutting the corners of its houses)
	if in_olvido and c.p.y > 474.0:
		look_s = s_car + 2.9
	var aim_pt: Vector2 = _along_p(pts, cum, look_s)
	var fwd_seg: Vector2 = (_along_p(pts, cum, look_s + 2.0) - _along_p(pts, cum, look_s - 2.0)).normalized()
	var lane_pt: Vector2 = aim_pt + Vector2(-fwd_seg.y, fwd_seg.x) * float(r["lat"])
	var avoid := Vector2.ZERO
	for j in range(_n_racers):
		var oc = _movers[j]
		if oc != c and is_instance_valid(oc):
			if (in_silos or in_aspas) and absf(oc.global_position.y - c.global_position.y) > 2.0:
				continue
			var delta: Vector2 = c.p - oc.p
			var dist := delta.length()
			if dist > 0.1 and dist < 5.5:
				avoid += delta / dist * (5.5 - dist) * 0.7
	if single or not is_nan(fixed_lane):
		avoid = dir * avoid.dot(dir) * 0.3 + perp * avoid.dot(perp) * 0.15
	var av_lat: float = avoid.dot(perp)              # (kept off a racer beside it, but not pushed past the road's edge: with one
	var av_ok: float = clampf(float(r["lat"]) + av_lat, -b_l, b_r) - float(r["lat"])      #  2.4 m off it aimed 2.2 m
	avoid += perp * (av_ok - av_lat)                 #  across a 2.9 m street and stuck nose in to the kerb, the Rondas, 14 Dec 2026)
	var aim: Vector2 = lane_pt + avoid
	var to: Vector2 = aim - c.p
	var fwd := Vector2(sin(c.h), cos(c.h))
	var leftv2 := Vector2(cos(c.h), -sin(c.h))   # (the car's left: screen-right is (-f.y, f.x), game.gd; and a positive steer turns left, car.gd)
	var ang := atan2(leftv2.dot(to), fwd.dot(to))
	var steer := clampf(ang * 1.45, -1.0, 1.0)      # (it was -ang: they steered away from where they were going, the user's "no son capaces de llegar a casi ningún punto de control", 28 Nov 2026)

	# Throttle, a lift, or the footbrake (any negative throttle at speed is all of it, car.gd drive; the handbrake
	# only to hold it still: it breaks the back loose)
	# nose into a wall at a corner (it wants to go and does not move, with nothing in the way): back off a little,
	# turning the other way, and try again -- before it has to be put back on the road
	var rev_t: float = float(r.get("rev_t", 0.0))
	if rev_t > 0.0:
		r["rev_t"] = rev_t - dt
		c.drive(-1.0, -signf(ang) if absf(ang) > 0.15 else 0.0, false, true, dt, dirt)
		return
	if want > 3.0 and absf(spd) < 0.6 and blk_d == INF and float(r["stuck_t"]) > 1.2 and float(r.get("rev_last", -99.0)) < _race_t - 2.5:
		r["rev_t"] = 1.1
		r["rev_last"] = _race_t
	var thr := clampf((want - spd) * 0.45, -1.0, 1.0)
	if r.has("resc_at"):                         # (the self-test's: what it meant to do the tick before it was put back)
		r["dbg"] = "want %.1f allow %.1f, blocked %.1f m ahead at %.2f going %.1f, line %.2f->%.2f of %.2f, steer %.2f, thr %.2f, frozen %s" % [
			want, allow, blk_d, blk_lat, blk_v, float(r["lat"]), target_lat, b_l if target_lat < 0.0 else b_r, steer, thr, str(c.freeze)]
	if thr > 0.0:
		c.drive(thr, steer, false, true, dt, dirt)
	elif thr > -0.3:
		c.drive(0.0, steer, false, true, dt, dirt)
	elif spd > 1.0:
		c.drive(-1.0, steer, false, true, dt, dirt)
	else:
		c.drive(0.0, steer, true, true, dt, dirt)

func _drive_tractor(dt: float) -> void:
	if _tractor == null or not is_instance_valid(_tractor):
		return
	var pts: PackedVector2Array = _route.get("pts", PackedVector2Array())
	if pts.is_empty():
		return
	# where the route goes down a narrow street or a farm track, or ends, it turns off: gone, unless you are near enough
	# to see it go (then on it goes; it held everybody up in single file when it waited, 9 Dec 2026)
	var hws0: PackedFloat32Array = _route.get("hw", PackedFloat32Array())
	var dirt0: PackedByteArray = _route.get("dirt", PackedByteArray())
	if _tractor_wp >= pts.size() or (_tractor_wp < hws0.size() and (hws0[_tractor_wp] < 3.0 or dirt0[_tractor_wp] != 0)):
		var seen_by := false
		for c in [_player_car] + _coop_human_cars.values():
			if c != null and is_instance_valid(c) and (c.p as Vector2).distance_to(_tractor.p) < 70.0:
				seen_by = true
		if not seen_by:
			_tractor.queue_free()
			_tractor = null
			return
		if _tractor_wp >= pts.size():
			_tractor_wp = pts.size() - 1
		elif _route["silo_start"] >= 0 and _tractor_wp >= _route["silo_start"] and _tractor_wp <= _route["silo_end"]:
			# A late driver can still see the tractor. It continues along
			# Constitución instead of turning onto the roof with the racers.
			_tractor_wp = _route["silo_end"] + 1
	var target: Vector2 = pts[_tractor_wp]
	if _tractor.p.distance_to(target) < 12.0:
		_tractor_wp += 1
		return
	var leg: Vector2 = target - pts[maxi(0, _tractor_wp - 1)]      # (kept to the right of the road, where it was put: aiming at
	if leg.length_squared() > 0.01:                                  # the middle it went down the crown, one bottleneck more)
		var hws: PackedFloat32Array = _route.get("hw", PackedFloat32Array())
		var hw_t: float = hws[_tractor_wp] if _tractor_wp < hws.size() else 3.5
		var u: Vector2 = leg.normalized()
		target += Vector2(-u.y, u.x) * clampf(1.9, 0.0, maxf(0.0, hw_t - 1.2))
	var to: Vector2 = target - _tractor.p
	var fwd := Vector2(sin(_tractor.h), cos(_tractor.h))
	var leftv := Vector2(cos(_tractor.h), -sin(_tractor.h))     # (its left: see _drive_ai)
	var ang := atan2(leftv.dot(to), fwd.dot(to))
	var steer := clampf(ang * 1.4, -1.0, 1.0)
	var thr := clampf((7.5 - _tractor.forward_speed()) * 0.5, 0.0, 1.0)
	_tractor.drive(thr, steer, false, true, dt)

func run_tick(dt: float, _pp: Vector2) -> void:
	if not running():
		return
	if G.side.get("stage", "") in ["briefing", "over"]:      # (Xandro's rules: the grid waits, _briefing; over the line: black, _finish)
		return
	if G.side.get("stage", "") == "countdown":
		_cd_t -= dt
		var sec := int(ceil(_cd_t))
		if sec != _cd_last:
			_cd_last = sec
			if sec >= 1 and sec <= 3:
				_pop_banner(str(sec), G.hud.GOLD if sec == 1 else Color("d94a2b"))
				Sfx.beep(520.0, 0.12, 1, -12.0)
		if _cd_t <= 0.0:
			G.side["stage"] = "race"
			_pop_banner(Loc.t("xandro_go"), Color("46d85a"), Color("182914"))
			Sfx.beep(880.0, 0.28, 1, -8.0)
			if _revving and _player_car != null and is_instance_valid(_player_car):
				var fwd := Vector2(sin(_player_car.h), cos(_player_car.h))
				_player_car.set_speed(fwd * 4.5)
				G.hud.toast(Loc.t("t_xandro_launch"), 2.5)
			run_show()
		else:
			for r in _rivals:
				if is_instance_valid(r["car"]):
					r["car"].drive(0.0, 0.0, true, true, dt)
			_update_hud(8)
			_fx_tick(dt)
			return

	_race_t += dt
	_fx_tick(dt)
	# seen racing and caught (the Tricornios' arrest, game.gd busted): the race is lost there and then; shaken off, on
	if _chased and not G.police.chasing:
		_chased = false
		if G.in_car != _player_car:
			_finish(8, true)
			return
	if _hud_banner != null and is_instance_valid(_hud_banner) and _hud_banner.visible:
		if _race_t > 1.25:
			_hud_banner.visible = false
		elif _race_t > 0.8:
			_hud_banner.modulate.a = clampf(1.0 - (_race_t - 0.8) / 0.45, 0.0, 1.0)

	# Check player stayed in race car
	_slip_tick(dt)
	if not _coop_race:
		_watch_police(dt)
	if G.in_car != _player_car or _player_car == null or not is_instance_valid(_player_car):
		_out_t += dt
		if _out_t > OUT_OF_CAR:
			if _coop_race:
				_finish_coop(8, true)
			else:
				_finish(8, true)
			return
	else:
		_out_t = 0.0

	if _coop_race:
		var is_race_host: bool = G.get("coop_mgr") == null or G.coop_mgr.is_host or not G.coop_mgr.connected
		if is_race_host:
			_gather_movers()
			for r in _rivals:
				_drive_ai(r, dt)
			_drive_tractor(dt)
			_coop_ai_tx += dt
			if _coop_ai_tx >= 0.066 and G.get("coop_mgr") != null and G.coop_mgr.connected:
				_coop_ai_tx = 0.0
				var ai_arr: Array = []
				for r in _rivals:
					var rc = r["car"]
					if is_instance_valid(rc):
						ai_arr.append([
							snappedf(rc.global_position.x, 0.01), snappedf(rc.global_position.y, 0.01), snappedf(rc.global_position.z, 0.01),
							snappedf(rc.global_rotation.x, 0.002), snappedf(rc.global_rotation.y, 0.002), snappedf(rc.global_rotation.z, 0.002),
							snappedf(float(r.get("progress", 0.0)), 0.1),
						])
				G.coop_mgr.send_event("race_ai", {"id": _coop_race_id, "r": ai_arr})
		else:
			_interp_coop_ai(dt)
		_coop_prog_tx += dt
		if _coop_prog_tx >= 0.2 and G.get("coop_mgr") != null and G.coop_mgr.connected:
			_coop_prog_tx = 0.0
			G.coop_mgr.send_event("race_prog", {"id": _coop_race_id, "p": snappedf(_player_progress(), 0.1)})
		if G.get("coop_local") != null and G.coop_local.active and not _checkpoints.is_empty():
			for ls in G.coop_local.slots:
				var snum: int = int(ls["slot"])
				if bool(_local_done.get(snum, false)):
					continue
				var lcar = _coop_human_cars.get(snum)
				if lcar == null or not is_instance_valid(lcar):
					continue
				var lcp: int = int(_local_cp.get(snum, 0))
				if lcp < _checkpoints.size():
					if lcar.p.distance_to(_checkpoints[lcp]) <= CP_RADIUS:
						lcp += 1
						_local_cp[snum] = lcp
						Sfx.beep(988.0, 0.05, 1, -16.0)
					if lcp >= _checkpoints.size():
						_local_done[snum] = true
						_coop_prog[snum] = 1e9 - _race_t
						var lnm: String = String(G.coop_mgr.local_name(snum)) if G.get("coop_mgr") != null else ("J%d" % snum)
						_coop_finishes[snum] = {"name": lnm, "time": _race_t}
						Sfx.jingle([523, 659, 784, 1047], 0.08)
						G.hud.toast("%s · %.1fs" % [lnm, _race_t], 4.0)
					else:
						_coop_prog[snum] = float(_cp_s[lcp]) - lcar.p.distance_to(_checkpoints[lcp])
	else:
		# Drive 7 AI rivals & cameo tractor
		_gather_movers()
		for r in _rivals:
			_drive_ai(r, dt)
		_drive_tractor(dt)

	# Checkpoint progression
	if _player_car != null and is_instance_valid(_player_car) and _cp_i < _checkpoints.size():
		if _player_car.p.distance_to(_checkpoints[_cp_i]) <= CP_RADIUS:
			_cp_i += 1
			if _cp_i >= _checkpoints.size():
				var pos_done := _compute_pos()
				if _coop_race:
					_finish_coop(pos_done, false)
				else:
					_finish(pos_done, false)
				return
			Sfx.beep(988.0, 0.06, 1, -14.0)
			var per_lap: int = maxi(1, (_route.get("base_cps", []) as Array).size())
			if int(_route.get("laps", 1)) > 1 and _cp_i == per_lap:
				G.hud.toast(Loc.t("t_xandro_lap2"), 3.0)
			_update_beacons()
			run_show()

	var pos := _compute_pos()
	G.side["pos"] = pos
	_update_hud(pos)
	_minimap_t -= dt
	if _minimap_t <= 0.0:
		_minimap_t = 0.12
		_update_minimap(false)

# ---------------- What goes with a race: flares, the crowd, dust, the slipstream, the police ----------------
## Set up with the grid (both kinds of race): the flares at the line, Xandro's crowd at the sharpest bends, a cloud of
## dust behind each racer for the farm tracks, and (in your own race, not the story's) the Tricornio posted along it.
func _race_fx(solo: bool) -> void:
	_clear_fx()
	_make_flares()
	_make_crowd()
	var jp: Dictionary = _route.get("jump", {})
	if not jp.is_empty() and G.get("props") != null and G.props != null:
		var ju: Vector2 = jp["u"]
		_ramp = G.props._trailer(jp["p"], atan2(ju.x, ju.y))
		_ramp_rec = G.props.ramps.back()
	for c in [_player_car] + _rivals.map(func(r): return r["car"]) + _coop_human_cars.values():
		if c != null and is_instance_valid(c) and not _slip.has(c):
			_slip[c] = 0.0
			var dust := _puffs(Color(0.66, 0.53, 0.38, 0.55), 26, 1.5, 1.6, 1.5, 0.5)
			dust.position = Vector3(0.0, 0.25, -float(c.spec["len"]) * 0.45)
			dust.direction = Vector3(0.0, 0.4, -1.0)
			c.add_child(dust)
			_fx.append(dust)
			c.set_meta("xandro_dust", dust)
	if solo and mission_won() and bool(_route.get("guard", false)) and not G.police_off():
		_post_guard()

## a cloud of soft puffs left where they were let go (car.gd _emitter's kind), off until told
func _puffs(col: Color, amount: int, life: float, speed: float, puff: float, rise: float) -> CPUParticles3D:
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 8
	sm.rings = 4
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	sm.material = m
	var e := CPUParticles3D.new()
	e.mesh = sm
	e.amount = amount
	e.lifetime = life
	e.local_coords = false
	e.spread = 22.0
	e.gravity = Vector3(0.0, rise, 0.0)
	e.initial_velocity_min = speed * 0.6
	e.initial_velocity_max = speed * 1.3
	e.scale_amount_min = puff * 0.6
	e.scale_amount_max = puff * 1.2
	var swell := Curve.new()
	swell.add_point(Vector2(0.0, 0.35))
	swell.add_point(Vector2(1.0, 1.0))
	e.scale_amount_curve = swell
	var fade := Gradient.new()
	fade.set_color(0, col)
	fade.set_color(1, Color(col.r, col.g, col.b, 0.0))
	e.color_ramp = fade
	e.emitting = false
	Parts._puffs(e)                              # (as many as the graphics options allow)
	return e

## Two hand flares each side of the line, stuck in the ground: a red glare that flickers, and their smoke
func _make_flares() -> void:
	var u: Vector2 = _route["heading"]
	var rightv := Vector2(-u.y, u.x)
	var hw: float = float((_route.get("hw", PackedFloat32Array([3.5])) as PackedFloat32Array)[0])
	for side in [-1.0, 1.0]:
		for k in range(2):
			var at: Vector2 = _route["pts"][0] + u * (1.5 - float(k) * 9.0) + rightv * side * (hw + 0.9)
			var root := Node3D.new()
			G.add_child(root)
			root.global_position = MapData.at(at, 0.0)
			root.add_child(Parts.part("cyl", 0xb8322a, Vector3(0.0, 0.18, 0.0), Vector3(0.05, 0.36, 0.05)))
			var tip := Parts.part("ball", 0xffd0b0, Vector3(0.0, 0.4, 0.0), Vector3.ONE * 0.09)
			var tm := StandardMaterial3D.new()
			tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			tm.albedo_color = Color(1.0, 0.55, 0.45)
			tip.material_override = tm
			root.add_child(tip)
			var smoke := _puffs(Color(0.95, 0.45, 0.42, 0.42), 18, 3.2, 0.5, 1.1, 0.9)
			smoke.position = Vector3(0.0, 0.45, 0.0)
			smoke.direction = Vector3(0.0, 1.0, 0.0)
			smoke.spread = 30.0
			root.add_child(smoke)
			smoke.emitting = true
			if k == 0:                           # (one light a side)
				var lt := OmniLight3D.new()
				lt.light_color = Color(1.0, 0.28, 0.18)
				lt.omni_range = 9.0
				lt.light_energy = 2.2
				lt.shadow_enabled = false
				lt.position = Vector3(0.0, 0.6, 0.0)
				root.add_child(lt)
				_flares.append([lt, randf() * TAU])
			_fx.append(root)

## Xandro's crowd: some neighbours on the pavement on the outside of the sharpest bends (get_route "bends"), facing the
## road, who wave and jump as the cars go by
## where Xandro's crowd stands at a bend: up to CROWD_EACH spots in a row off the road on its outside (or its inside),
## free of the houses round the junction, or on the pavement the town's walkers use there (game.gd _pavement)
func _crowd_spots(bp: Vector2, outside: Vector2, hw: float) -> Array:
	var out: Array = []
	var along := Vector2(-outside.y, outside.x)
	var sg = MapData.nearest_road(bp).get("seg")
	if sg == null:
		return out
	var nd: Vector2 = sg.a if sg.a.distance_to(bp) < sg.b.distance_to(bp) else sg.b
	var room: float = float(MapData.clr[sg.na if nd == sg.a else sg.nb])      # (free of houses that far round the junction)
	for j in range(CROWD_EACH):
		var at := Vector2.INF
		for side in [1.0, -1.0]:                     # (the outside of the bend; if there is no room there, the inside)
			for d in [hw + 1.0, hw + 0.6, hw + 1.8]:
				var q: Vector2 = bp + outside * side * d + along * (float(j) - (CROWD_EACH - 1) * 0.5) * 0.95
				if q.distance_to(nd) < room - 0.3 and MapData.road_edge_dist(q) >= 0.25:
					at = q
					break
			if at != Vector2.INF:
				break
		if at == Vector2.INF and G != null:
			var want: Vector2 = bp + outside * (hw + 1.0) + along * (float(j) - (CROWD_EACH - 1) * 0.5) * 0.95
			var q2: Vector2 = G._pavement(want)
			if q2.distance_to(want) <= 6.0 and MapData.road_edge_dist(q2) >= 0.15:
				at = q2
		if at != Vector2.INF:
			out.append(at)
	return out

func _make_crowd() -> void:
	var voices := ["adult_m", "adult_f", "old_m", "kid", "adult_m", "adult_f", "old_f", "adult_m"]
	var vi := 0
	for b in _route.get("bends", []):
		var bp: Vector2 = b[0]
		var spots: Array = b[3] if (b as Array).size() > 3 else _crowd_spots(bp, b[1], float(b[2]))
		for at: Vector2 in spots:
			var voice: String = voices[vi % voices.size()]
			vi += 1
			var f = G._make_npc("", G._neighbour_look(voice), voice, at)
			f.still = true
			f.walker = false
			var to: Vector2 = bp - at
			f.h = atan2(to.x, to.y)
			f.home = at
			f.sync()
			_crowd.append([f, bp, randf() * TAU])

## The Tricornio posted along the route: parked at the kerb some way round it, lights off, waiting
func _post_guard() -> void:
	var pts: PackedVector2Array = _route["pts"]
	var hws: PackedFloat32Array = _route["hw"]
	var n_p := pts.size()
	var cum: PackedFloat32Array = _route["cum"]
	var k0 := clampi(int(n_p * 0.5), 2, n_p - 3)
	var at_k := -1
	for d in range(0, n_p / 3):
		for k in [k0 + d, k0 - d]:
			if at_k < 0 and k > 2 and k < n_p - 3 and hws[k] >= 3.4 and _route["dirt"][k] == 0:
				var din: Vector2 = (pts[k] - pts[k - 1]).normalized()
				var dout: Vector2 = (pts[k + 1] - pts[k]).normalized()
				var wide := true                     # (and the road as wide 30 m either side: not where the pack funnels into a
				for k2 in range(n_p):                #  narrow street -- the Rondas, 14 Dec 2026: at the Clavel's mouth they jammed)
					if absf(cum[k2] - cum[k]) < 30.0 and (hws[k2] < 3.4 or _route["dirt"][k2] != 0):
						wide = false
				if _tractor != null and is_instance_valid(_tractor) and pts[k].distance_to(_tractor.p) < 120.0:
					wide = false                     # (nor on the tractor's straight: the pack has that to get round already)
				var cl: PackedFloat32Array = _route.get("cl", PackedFloat32Array())
				if k < cl.size() and cl[k] < hws[k]:
					wide = false                     # (nor where a wall on its side makes the street narrower than it looks: _measure_walls)
				var u_k: Vector2 = (pts[k + 1] - pts[k]).normalized()
				for k2 in range(k):                  # (and the road straight for 30 m back, the way it faces: it sees them coming)
					if cum[k] - cum[k2] < 30.0 and absf((pts[k2] - pts[k]).cross(u_k)) > 3.0:
						wide = false
				if din.dot(dout) > 0.98 and wide:
					at_k = k
	if at_k < 0:
		return
	var u: Vector2 = (pts[at_k + 1] - pts[at_k]).normalized()
	var right := Vector2(-u.y, u.x)
	var spot: Vector2 = pts[at_k] - right * (hws[at_k] - 1.15)      # (at the kerb: not up on the pavement, whose kerb the map's
	#  heights do not have -- it would stand sunk in it)
	var c = CarS.new()
	G.add_child(c)
	c.setup("tricornio", 0x2456b8, spot, atan2(-u.x, -u.y))        # (facing the racers as they come)
	c.seat(G.officer_look("tricornio"))
	c.set_speed(Vector2.ZERO)
	c.doze(true)                                 # (still till it sees you: no rolling down a slope)
	_guard = c
	var cl: PackedFloat32Array = _route.get("cl", PackedFloat32Array())
	if cl.size() == n_p:                         # (and its side of the road a wall to the rivals there: the one out at
		for k2 in range(n_p):                    #  2,2 m on that side went into it and stood there, 14 Dec 2026)
			if cum[k2] > cum[at_k] - 30.0 and cum[k2] < cum[at_k] + 6.0:
				cl[k2] = minf(cl[k2], hws[k2] - 2.4)
		_route["cl"] = cl

## Every quarter of a second: does a patrol car see you racing? The Tricornio posted along the route, and on a route
## left open to traffic the town's own patrol cars too. Seen, it gives chase (police.gd, as with the turbo): the race is
## not legal. Muted or not -- the race mutes the heat, not a car that saw you.
func _watch_police(dt: float) -> void:
	if _chased or _player_car == null or not is_instance_valid(_player_car) or G.police_off() or G.in_car != _player_car:
		return
	_watch_t -= dt
	if _watch_t > 0.0:
		return
	_watch_t = 0.25
	var pp: Vector2 = _player_car.p
	if _guard != null and is_instance_valid(_guard) and _guard.p.distance_to(pp) < GUARD_SIGHT and G.police._can_see(_guard, pp, GUARD_SIGHT):
		var gc = _guard
		_guard = null
		_set_chase(gc, "tricornio")
		return
	if bool(_route.get("traffic", false)) and G.traffic != null:
		for e in G.traffic.list:
			var kind: String = String(e["car"].kind)
			if (kind == "pitufo" or kind == "tricornio") and (e["car"].p as Vector2).distance_to(pp) < PATROL_SIGHT and G.police._can_see(e["car"], pp, PATROL_SIGHT):
				G.traffic.list.erase(e)
				_set_chase(e["car"], kind)
				return

func _set_chase(c, kind: String) -> void:
	_chased = true
	c.doze(false)
	G.police.spotted(c, _player_car.p)
	if c.has_method("set_lights"):
		c.set_lights(true, true)
	G.hud.toast(Loc.t("t_xandro_tricornio" if kind == "tricornio" else "t_xandro_pitufo"), 4.5)

## How deep each racer is in the slipstream of the one in front of it (_slip, 0..1): close behind it, in its line, both
## at speed. The rivals take theirs in _drive_ai (speed_boost); yours goes on your car here.
func _slip_tick(dt: float) -> void:
	var cars: Array = []
	if _player_car != null and is_instance_valid(_player_car):
		cars.append(_player_car)
	for r in _rivals:
		if is_instance_valid(r["car"]) and not r.has("parked"):
			cars.append(r["car"])
	for hc in _coop_human_cars.values():
		if hc != _player_car and is_instance_valid(hc):
			cars.append(hc)
	for c in cars:
		var best := 0.0
		var spd: float = c.forward_speed()
		if spd > 11.0:
			var f := Vector2(sin(c.h), cos(c.h))
			var side := Vector2(-f.y, f.x)
			for o in cars:
				if o == c:
					continue
				var rel: Vector2 = o.p - c.p
				var ahead: float = rel.dot(f)
				if ahead < 2.5 or ahead > SLIP_REACH or absf(rel.dot(side)) > SLIP_HALF:
					continue
				if (o.vel as Vector2).dot(f) < 9.0:
					continue
				best = maxf(best, 1.0 - (ahead - 2.5) / (SLIP_REACH - 2.5) * 0.6)
		_slip[c] = move_toward(float(_slip.get(c, 0.0)), best, dt * (2.5 if best > float(_slip.get(c, 0.0)) else 1.5))
	if _player_car != null and is_instance_valid(_player_car):
		var ps: float = float(_slip.get(_player_car, 0.0))
		_player_car.speed_boost = _p_boost0 * (1.0 + SLIP_MAX * ps)
		if _hud_slip != null and is_instance_valid(_hud_slip):
			_hud_slip.visible = ps > 0.2
			_hud_slip.modulate.a = clampf(ps * 1.6, 0.0, 1.0)

## Each tick of the race (and the countdown): the flares flicker, the crowd cheers the cars past, the racers on a farm
## track raise dust and are shaken about (your camera too)
func _fx_tick(dt: float) -> void:
	for fl in _flares:
		var lt = fl[0]
		if is_instance_valid(lt):
			fl[1] = float(fl[1]) + dt * 23.0
			lt.light_energy = 1.7 + 0.5 * sin(float(fl[1])) + 0.35 * sin(float(fl[1]) * 2.7 + 1.3)
	var cars: Array = [_player_car] + _rivals.map(func(r): return r["car"])
	for cr in _crowd:
		var f = cr[0]
		if not is_instance_valid(f):
			continue
		var near := false
		for c in cars:
			if c != null and is_instance_valid(c) and (c.p as Vector2).distance_squared_to(cr[1]) < 1600.0:
				near = true
				break
		if near:
			cr[2] = float(cr[2]) + dt * 6.0
			f.hand_at = Vector3(0.42, 1.55 + absf(sin(float(cr[2]))) * 0.25, 0.12)
			f.inner.rotation.z = sin(float(cr[2]) * 0.5) * 0.08
			if sin(float(cr[2]) * 0.5) > 0.985:
				f.hop()
		elif f.hand_at != null:
			f.hand_at = null
			f.inner.rotation.z = 0.0
	_bump_t -= dt
	if _bump_t > 0.0:
		return
	_bump_t = 0.1
	for c in cars + _coop_human_cars.values():
		if c == null or not is_instance_valid(c) or not c.has_meta("xandro_dust"):
			continue
		var on_track: bool = G.on_dirt(c.p) and absf(c.forward_speed()) > 5.0 and not c.airborne()
		var dust = c.get_meta("xandro_dust")
		if is_instance_valid(dust):
			dust.emitting = on_track
		if on_track and randf() < 0.35:              # (the ruts: a jolt now and then)
			c.apply_impulse(Vector3(0.0, c.mass * randf_range(0.25, 0.6), 0.0), Vector3(randf_range(-0.6, 0.6), 0.0, randf_range(-1.0, 1.0)))
			if c == _player_car:
				G.shake = maxf(G.shake, 0.12)
		if on_track and c == _player_car and not _shortcut_told and _on_shortcut(c.p):
			_shortcut_told = true
			G.hud.toast(Loc.t("t_xandro_atajo"), 2.6)

## is that spot on one of the route's dirt shortcuts?
func _on_shortcut(p: Vector2) -> bool:
	for sh in _route.get("short", []):
		if (sh as Dictionary).has("atajo") or sh.has("silos") or sh.has("olvido"):
			continue                                 # not a farm track
		var spts: PackedVector2Array = sh["pts"]
		for k in range(1, spts.size()):
			if Geometry2D.get_closest_point_to_segment(p, spts[k - 1], spts[k]).distance_to(p) < 5.0:
				return true
	return false

## what the race put about, gone (and your car's pull as it was)
func _clear_fx() -> void:
	for e in _fx:
		if e != null and is_instance_valid(e):
			e.queue_free()
	_fx.clear()
	_flares.clear()
	for cr in _crowd:
		var f = cr[0]
		if is_instance_valid(f):
			G.npcs.erase(f)
			f.queue_free()
	_crowd.clear()
	for c in _slip.keys():
		if c != null and is_instance_valid(c) and c.has_meta("xandro_dust"):
			c.remove_meta("xandro_dust")
	_slip.clear()
	if _guard != null and is_instance_valid(_guard) and not G.police.cops.any(func(e): return e["car"] == _guard):
		_guard.queue_free()
	_guard = null
	_shortcut_told = false
	_atajo_used.clear()
	_atajo_told = false
	_watch_t = 0.0
	if _ramp != null and is_instance_valid(_ramp):
		_ramp.queue_free()
	if _ramp_rec != null and G.get("props") != null and G.props != null:
		G.props.ramps.erase(_ramp_rec)
	_ramp = null
	_ramp_rec = null

func run_show() -> void:
	if not running():
		return
	var rname: String = Loc.t(String(_route.get("name_key", "xandro_route_0")))
	if G.side.get("stage", "") == "countdown":
		G.hud.set_objective(G._tag(), "%s · %s" % [rname, Loc.t("xandro_wait_light")])
		if _cp_i < _checkpoints.size():
			G.set_target(_checkpoints[_cp_i], false)
		return
	var cp_pos = _checkpoints[_cp_i] if _cp_i < _checkpoints.size() else null
	G.hud.set_objective(G._tag(), Loc.t("obj_xandro") % [rname, mini(_cp_i + 1, _checkpoints.size()), maxi(1, _checkpoints.size())])
	G.set_target(cp_pos, false)

## Over the line. The car is stopped at once: game.gd will not let you out of one going faster than 3 m/s, and the
## lent one was freed with you still in it -- the car gone and you invisible until you got in and out of another
## (the user, 28 Nov 2026). Then black, the podium with the first three and the neighbours cheering, the town from
## the air, black, and Xandro telling you how it went (_podium, _result_talk); what you won is paid as he finishes.
func _finish(pos: int, abandoned: bool) -> void:
	var rented: bool = bool(G.side.get("rented", false)) if G.side != null else false
	var r_idx: int = int(G.side.get("route", 0)) if G.side != null else 0
	var was_mission: bool = not mission_won()
	var pcar = _player_car
	if pcar != null and is_instance_valid(pcar):
		pcar.set_speed(Vector2.ZERO)
	if abandoned:
		_chased = false                          # (out of the car with them after you: the chase goes on, the race is over)
		_cleanup_race()
		G.hud.toast_warning(Loc.t("t_xandro_aborted"), 5.0)
		Sfx.beep(196.0, 0.4, 2, -12.0)
		G._show_step()
		return
	var top: Array = _podium_order(pos)
	var E = G.escenas
	E.hold()
	if G.side != null:
		G.side["stage"] = "over"
	E.fade(1.0, 0.4, func():
		_cleanup_race()
		_return_player_to_garage(pcar, rented)
		G.cine_lock = true
		_podium(top, func(): _result_talk(pos, rented, r_idx, was_mission)))

## the first three: you where you came, the rivals by how far round they got
func _podium_order(pos: int) -> Array:
	var rv: Array = _rivals.filter(func(r): return is_instance_valid(r["car"]))
	rv.sort_custom(func(a, b):
		if a.has("fin_t") or b.has("fin_t"):
			return float(a.get("fin_t", INF)) < float(b.get("fin_t", INF))
		return float(a.get("progress", -1.0)) > float(b.get("progress", -1.0)))
	var out: Array = []
	for r in rv:
		out.append({"look": r["look"], "voice": String(r["voice"])})
	out.insert(clampi(pos - 1, 0, out.size()), {"you": true})
	return out.slice(0, 3)

## the podium before Talleres Xandro: three steps, the three on them, ten neighbours cheering, Xandro beside it; four
## shots, the last from the air (the user: "un fundido a negro y luego una pequeña cinemática con un podio con las tres
## primeras posiciones y NPCs celebrando para acabar con plano general aéreo")
func _podium(top: Array, then: Callable) -> void:
	var E = G.escenas
	var u: Vector2 = _route["heading"]
	var r := Vector2(-u.y, u.x)
	var c: Vector2 = _route["pts"][0] + u * 2.0
	var gy: float = MapData.foot(c)
	var face: float = atan2(u.x, u.y)
	var stand := Node3D.new()
	stand.name = "xandro_podio"
	G.add_child(stand)
	E.extras.append(stand)
	var steps := [[0.0, 1.0, 0xe6b422, "1"], [-1.3, 0.7, 0xc0c4c8, "2"], [1.3, 0.45, 0xc0783a, "3"]]
	var cheering: Array = []
	for k in range(3):
		var sk: Array = steps[k]
		var at: Vector2 = c + r * float(sk[0])
		var hgt: float = float(sk[1])
		var box := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.25, hgt, 1.1)
		box.mesh = bm
		box.material_override = Parts.mat(0xf2f0ea)
		stand.add_child(box)
		box.global_position = Vector3(at.x, gy + hgt / 2.0, at.y)
		box.rotation.y = face
		var lid := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(1.27, 0.07, 1.12)
		lid.mesh = lm
		lid.material_override = Parts.mat(int(sk[2]))
		stand.add_child(lid)
		lid.global_position = Vector3(at.x, gy + hgt - 0.03, at.y)
		lid.rotation.y = face
		var num := Label3D.new()
		num.text = String(sk[3])
		num.font_size = 120
		num.pixel_size = 0.005
		num.outline_size = 18
		num.modulate = Parts.col(int(sk[2]))
		num.outline_modulate = Color("2b1b11")
		stand.add_child(num)
		num.global_position = Vector3(at.x + u.x * 0.57, gy + hgt * 0.5, at.y + u.y * 0.57)
		num.rotation.y = face
		if k >= top.size():
			continue
		var who: Dictionary = top[k]
		if bool(who.get("you", false)):
			G.player.p = at
			G.player.h = face
			G.player.sync()
			E.pin_y(G.player, gy + hgt)
			cheering.append(G.player)
		else:
			var f = E.extra(who["look"], String(who["voice"]), at, face)
			E.pin_y(f, gy + hgt)
			cheering.append(f)
	var voices := ["adult_m", "adult_f", "old_m", "adult_m", "kid", "adult_f", "old_f", "adult_m", "adult_f", "kid"]
	for i in range(voices.size()):
		var at2: Vector2 = c + u * (3.6 + (0.9 if i % 2 == 0 else 0.0)) + r * (-4.5 + float(i))
		cheering.append(E.extra(G._neighbour_look(voices[i]), voices[i], at2, atan2(-u.x, -u.y)))
	var xp: Vector2 = c + r * 3.3 + u * 0.8
	var to_c: Vector2 = c + u * 2.0 - xp
	_xandro_to(xp, atan2(to_c.x, to_c.y))
	E.cheer(cheering)
	var at3 := func(p2: Vector2, hh: float) -> Vector3:
		return Vector3(p2.x, gy + hh, p2.y)
	var shots: Array = [
		[at3.call(c + u * 8.0, 3.7), at3.call(c + u * 6.6 + r * 0.5, 3.3), at3.call(c, 1.3), at3.call(c, 1.45), 3.2],      # (over the crowd's heads)
		[at3.call(c + u * 2.6 + r * 0.8, 2.3), at3.call(c + u * 2.1 + r * 0.3, 2.4), at3.call(c, 2.4), at3.call(c, 2.45), 2.6],
		[at3.call(c + u * 1.4 - r * 5.0, 1.5), at3.call(c + u * 1.4 + r * 5.0, 1.5), at3.call(c + u * 4.0 - r * 3.5, 1.3), at3.call(c + u * 4.0 + r * 3.5, 1.3), 3.0],
		[at3.call(c + u * 6.0, 6.0), at3.call(c + u * 22.0 + r * 12.0, 38.0), at3.call(c, 1.0), at3.call(c, 0.0), 4.5],
	]
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.1)
	E.fade(0.0, 0.6)
	E.play(shots, func():
		E.fade(1.0, 0.5, func():
			E.calm(cheering)
			E.end()
			_xandro_home()
			then.call()))

## on black after the podium: you before Xandro at his door, and he tells you how it went; what you won is paid as he
## finishes (_pay_out)
func _result_talk(pos: int, rented: bool, r_idx: int, was_mission: bool) -> void:
	if n == null or not is_instance_valid(n):
		G.escenas.fade(0.0, 0.6)
		_pay_out(pos, rented, r_idx, was_mission)
		G._show_step()
		return
	var fwd := Vector2(sin(n.h), cos(n.h))
	G.player.p = n.p + fwd * 1.7
	G.player.h = atan2(-fwd.x, -fwd.y)
	G.player.sync()
	G.cam_yaw = G.player.h
	G.cine_lock = false
	var key: String = "xandro_res_1" if pos == 1 else ("xandro_res_podio" if pos <= PRIZES.size() else ("xandro_res_mal" if was_mission else "xandro_res_mal_dia"))
	var lines: Array = (Loc.t(key) as Array).duplicate()
	if String(lines[0]).contains("%d"):
		lines[0] = String(lines[0]) % pos
	G.escenas.fade(0.0, 0.6)
	G.talk_npc = n                               # (shot as any talk with him: game.gd _talk_camera)
	G.say(n.shown_name(), lines, n.voice, func():
		_pay_out(pos, rented, r_idx, was_mission)
		G._show_step())

## what the race was worth: the prize (less his cut on a lent car), the story's Puntos, the next route; or what was lost
func _pay_out(pos: int, rented: bool, r_idx: int, was_mission: bool) -> void:
	if pos >= 1 and pos <= PRIZES.size():
		var pay := prize_for(pos, rented)
		var net: int = int(pay["net"])
		G.trabajos._earn("xandro", net)
		if was_mission:
			G.stats["xandro_won"] = true
			G.stats["xandro_dia"] = int(G.day_n)
			G.stats["xandro_route"] = 1
			G.folk.add("xandro", 10)
			G.add_pc(STORY_PC, true)             # (the story's mission: its Puntos Cívicos)
			G.chismes.mission_over("xandro")
			G.diario.publish("xandro")
			var msg_key := "t_xandro_won_comm" if rented else "t_xandro_won_mission"
			var msg: String = Loc.t(msg_key) % [pos, G.trabajos._eur(net)] if not rented else (Loc.t(msg_key) % [pos, G.trabajos._eur(net), G.trabajos._eur(int(pay["commission"]))])
			G.hud.toast(msg, 6.5)
		else:
			G.stats["xandro_route"] = (r_idx + 1) % ROUTES.size()
			G.folk.played("xandro")
			G.diario.publish("carrera")
			if rented:
				G.hud.toast(Loc.t("t_xandro_won_daily_comm") % [pos, G.trabajos._eur(net), G.trabajos._eur(int(pay["commission"]))], 6.0)
			else:
				G.hud.toast(Loc.t("t_xandro_won_daily") % [pos, G.trabajos._eur(net)], 6.0)
		G.garaje_casa.podium(r_idx,ROUTES.size())
		Sfx.jingle([523, 659, 784, 1047], 0.09)
	else:
		if was_mission:
			G.hud.toast_warning(Loc.t("t_xandro_lost_mission") % pos, 6.5)
		else:
			G.stats["xandro_route"] = (r_idx + 1) % ROUTES.size()
			G.hud.toast_warning(Loc.t("t_xandro_lost_daily") % pos, 6.0)
		Sfx.beep(196.0, 0.45, 3, -10.0, -80.0)

# Leave the repair lane, the showroom door and the flag circle clear.
func _return_bay(pcar) -> Vector2:
	for distance in [6.8, 9.6, 12.4, 4.0, 15.2]:
		var place: Vector2 = gar_pos + gar_out * distance + gar_right * 6.25
		var free := true
		for c in G.cars:
			if not is_instance_valid(c) or c == pcar or c.is_queued_for_deletion():
				continue
			var rel: Vector2 = c.p - place
			if absf(rel.dot(gar_right)) < 4.6 and absf(rel.dot(gar_out)) < 2.55:
				free = false
				break
		if free:
			return place
	return gar_pos - gar_right * 5.6 + gar_out * 7.6

func _return_player_to_garage(pcar, rented: bool) -> void:
	if G.player == null:
		return
	var stand_spot: Vector2 = post + gar_out * 2.2
	if rented:
		if G.in_car != null:
			G._exit_car()
		G.player.p = stand_spot
		if _loan_car != null and is_instance_valid(_loan_car):
			G.cars.erase(_loan_car)
			_loan_car.queue_free()
		_loan_car = null
	elif pcar != null and is_instance_valid(pcar):
		if G.in_car == pcar:
			G._exit_car()
		pcar.place(_return_bay(pcar), atan2(-gar_right.x, -gar_right.y))
		pcar.park()
		pcar.set_speed(Vector2.ZERO)
		G.player.p = stand_spot

func _cleanup_race() -> void:
	G.side = null
	G.set_target(null, false)
	_clear_beacons()
	_clear_hud()
	if G.hud != null:
		G.hud.minimap.race_route = PackedVector2Array()
		G.hud.minimap.race_cars = []
		G.hud.bigmap.race_route = PackedVector2Array()
		G.hud.bigmap.race_cars = []
	G.police.muted = _was_muted
	if _chased:                                  # (over the line, or out of it, with them after you: they lose you in the crowd)
		_chased = false
		G.police.reset()
	_clear_fx()
	_open_route()                                # (the town's traffic back as it was)
	if _player_car != null and is_instance_valid(_player_car):
		_player_car.unbreakable = false
		_player_car.speed_boost = _p_boost0
	for r in _rivals:
		var rc = r.get("car")
		if rc != null and is_instance_valid(rc):
			if G.in_car == rc:
				G._exit_car()
			rc.queue_free()
	_rivals.clear()
	if _tractor != null and is_instance_valid(_tractor):
		if G.in_car == _tractor:
			G._exit_car()
		_tractor.queue_free()
	_tractor = null
	for pid in _coop_human_cars:
		var hc = _coop_human_cars[pid]
		if hc != null and is_instance_valid(hc):
			if G.get("coop_local") != null and G.coop_local.active:
				G.coop_local.eject_from_car(hc)
			if G.in_car == hc:
				G._exit_car()
			if G.cars.has(hc):
				G.cars.erase(hc)
			hc.queue_free()
	_coop_human_cars.clear()
	_coop_ai_targets.clear()
	_coop_prog.clear()
	_coop_humans.clear()
	_local_cp.clear()
	_local_done.clear()
	if G.get("coop_mgr") != null:
		G.coop_mgr.unregister_cars_prefix("race_")
	_coop_race = false
	_player_car = null

# ---------------- Co-op Multiplayer Races ----------------

func open_coop_menu() -> void:
	if not bool(G.get("coop")) or running():
		G.hud.toast(Loc.t("log_not_now"), 3.0)
		return
	var prev: String = G.phase if G.phase in ["play", "free"] else "free"
	var opts: Array = []
	for i in range(ROUTES.size()):
		var rname := String(Loc.t(String(ROUTES[i]["name_key"])))
		opts.append([Loc.t("xandro_coop_route") % rname, func():
			G.phase = prev
			request_coop_race(i)])
	opts.append([Loc.t("aj_later"), func(): G.phase = prev])
	G._choice = {"title": Loc.t("xandro_coop_title"), "options": opts}
	G.phase = "talking"
	G.menu.open("choice")

func request_coop_race(r_idx: int) -> void:
	if not bool(G.get("coop")) or G.get("coop_mgr") == null:
		return
	var cm = G.coop_mgr
	if not cm.connected:
		var lhumans: Array = [1]
		if G.get("coop_local") != null and G.coop_local.active:
			for ls in G.coop_local.slots:
				lhumans.append(int(ls["slot"]))
		begin_coop_race((randi() & 0x7fffffff) + 1, r_idx, lhumans)
		return
	if cm.is_host:
		var humans: Array = [cm.my_id]
		for pid in cm.peers:
			humans.append(int(pid))
		humans.sort()
		var rid := (randi() & 0x7fffffff) + 1
		cm.send_event("race_start", {"id": rid, "route": r_idx, "humans": humans})
		begin_coop_race(rid, r_idx, humans)
	else:
		cm.send_event("race_req", {"route": r_idx}, 1)
		G.hud.toast(Loc.t("xandro_coop_req_sent"), 3.5)

func on_coop_event(ev: String, from_id: int, d: Dictionary) -> void:
	if not bool(G.get("coop")) or G.get("coop_mgr") == null:
		return
	var cm = G.coop_mgr
	match ev:
		"race_req":
			if cm.is_host and not running():
				request_coop_race(clampi(int(d.get("route", 0)), 0, ROUTES.size() - 1))
		"race_start":
			var humans: Array = []
			for h_id in (d.get("humans", []) as Array):
				humans.append(int(h_id))
			if humans.is_empty():
				humans = [cm.my_id]
			begin_coop_race(int(d.get("id", 1)), clampi(int(d.get("route", 0)), 0, ROUTES.size() - 1), humans)
		"race_ai":
			if _coop_race and not cm.is_host and int(d.get("id", 0)) == _coop_race_id:
				var arr: Array = d.get("r", [])
				_coop_ai_targets = arr
				for i in range(mini(arr.size(), _rivals.size())):
					var row: Array = arr[i]
					if row.size() >= 7:
						_rivals[i]["progress"] = float(row[6])
		"race_prog":
			if _coop_race and int(d.get("id", 0)) == _coop_race_id:
				_coop_prog[from_id] = float(d.get("p", -1.0))
		"race_done":
			if _coop_race and int(d.get("id", 0)) == _coop_race_id:
				var nm := String(cm.peers.get(from_id, {}).get("name", "Vecino %d" % from_id))
				var tm := float(d.get("t", 0.0))
				_coop_finishes[from_id] = {"name": nm, "time": tm}
				if cm.is_host:
					_check_coop_all_done()
		"race_result":
			if int(d.get("id", 0)) == _coop_race_id:
				var msg := String(d.get("msg", ""))
				if msg != "":
					G.hud.toast(msg, 6.0)

func on_coop_peer_left(pid: int) -> void:
	if not _coop_race:
		return
	_coop_prog.erase(pid)
	var hc = _coop_human_cars.get(pid)
	if hc != null and is_instance_valid(hc):
		if G.cars.has(hc):
			G.cars.erase(hc)
		hc.queue_free()
	_coop_human_cars.erase(pid)

func begin_coop_race(race_id: int, r_idx: int, humans: Array) -> void:
	abort(true)
	if G.in_car != null:
		G._exit_car()
	if G.get("coop_local") != null and G.coop_local.active:
		G.coop_local.exit_all_vehicles()
	if G.get("coop_mgr") != null and G.coop_mgr.riding_as_passenger != null:
		G.coop_mgr.exit_passenger()
	_arrive("taller", post)
	_coop_race = true
	_coop_race_id = race_id
	_coop_humans = humans.duplicate()
	_coop_prog.clear()
	_coop_finishes.clear()
	_local_cp.clear()
	_local_done.clear()
	_coop_ai_targets.clear()
	_coop_ai_tx = 0.0
	_coop_prog_tx = 0.0

	_route = get_route(r_idx)
	_measure_walls(_route)
	var laps: int = int(_route["laps"])
	var pts: PackedVector2Array = _route["pts"]
	var n_pts := pts.size()
	_checkpoints.clear()
	_cp_path_idx.clear()
	_cp_s.clear()
	var cum_r: PackedFloat32Array = _route["cum"]
	for lap in range(laps):
		for j in range((_route["base_cps"] as Array).size()):
			_checkpoints.append(_route["base_cps"][j])
			_cp_path_idx.append(int(_route["base_cp_idx"][j]) + lap * (n_pts - 1))
			_cp_s.append(float(lap) * float(_route["lap_len"]) + cum_r[int(_route["base_cp_idx"][j])])
	_cp_i = 0
	_out_t = 0.0
	_cd_t = COUNTDOWN_S
	_cd_last = 4
	_revving = false
	_race_t = 0.0

	_was_muted = G.police.muted
	G.police.muted = true

	var grid_h := atan2(_route["heading"].x, _route["heading"].y)
	var grid_slots := _grid_slots()
	var colors := CAR_COLORS.duplicate()

	var cm = G.get("coop_mgr")
	var my_pid: int = cm.my_id if (cm != null and cm.connected) else 1
	var my_slot := maxi(0, _coop_humans.find(my_pid))
	var night_now: bool = G.clock < 7.0 or G.clock >= 20.5

	_coop_human_cars.clear()
	for hi in range(mini(_coop_humans.size(), 8)):
		var pid: int = int(_coop_humans[hi])
		var hc = CarS.new()
		G.add_child(hc)
		hc.setup("panda", int(colors[hi % colors.size()]), grid_slots[hi], grid_h)
		hc.unbreakable = true
		hc.repair()
		hc.set_speed(Vector2.ZERO)
		hc.set_lights(night_now, true)
		G.cars.append(hc)
		_coop_human_cars[pid] = hc
		_coop_prog[pid] = 0.0
		if cm != null:
			cm.register_car_id("race_%d_%d" % [race_id, pid], hc)

	_loan_car = null
	_player_car = _coop_human_cars.get(my_pid)
	_p_boost0 = 1.0
	if _player_car != null and G.in_car != _player_car:
		G._enter_car(_player_car)
	if G.get("coop_local") != null and G.coop_local.active:
		for ls in G.coop_local.slots:
			var snum: int = int(ls["slot"])
			var lcar = _coop_human_cars.get(snum)
			if lcar != null and is_instance_valid(lcar):
				G.coop_local.force_enter_car(ls, lcar)
				_local_cp[snum] = 0
				_local_done[snum] = false

	var is_race_host: bool = cm == null or cm.is_host or not cm.connected
	_rivals.clear()
	for slot_ai in range(_coop_humans.size(), 8):
		var ai_i := slot_ai - _coop_humans.size()
		var rc = CarS.new()
		G.add_child(rc)
		rc.setup("panda", int(colors[slot_ai % colors.size()]), grid_slots[slot_ai], grid_h)
		var r_voice: String = "adult_m" if ai_i % 2 == 0 else "adult_f"
		var r_look: Dictionary = G._neighbour_look(r_voice)
		rc.seat(r_look, 0)
		rc.unbreakable = true
		rc.repair()
		rc.set_speed(Vector2.ZERO)
		rc.set_lights(night_now, true)
		if not is_race_host:
			rc.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rc.freeze = true
			rc.set_physics_process(false)
		_rivals.append(_new_rival(rc, int(colors[slot_ai % colors.size()]), ai_i, grid_slots[slot_ai], r_look, r_voice, -1.75 if (slot_ai % 2) == 0 else 1.75))

	if is_race_host:
		_spawn_tractor_cameo(pts)
	_close_route()                               # (on every machine: the town's traffic is each one's own)
	_race_fx(false)

	_make_beacons()
	_update_beacons()
	_make_hud()
	_update_minimap(true)

	G.side = {
		"id": "trabajo",
		"kind": "xandro",
		"stage": "countdown",
		"t": 0.0,
		"route": r_idx,
		"rented": true,
		"pos": my_slot + 1,
		"laps": laps,
		"coop": true,
	}
	G.hud.show_card(Loc.t("xandro_coop_title"), Loc.t(String(_route["name_key"])))
	run_show()

func _interp_coop_ai(dt: float) -> void:
	var k := 1.0 - exp(-15.0 * dt)
	for i in range(mini(_coop_ai_targets.size(), _rivals.size())):
		var row: Array = _coop_ai_targets[i]
		if row.size() < 7:
			continue
		var rc = _rivals[i]["car"]
		if rc == null or not is_instance_valid(rc):
			continue
		var tgt_pos := Vector3(float(row[0]), float(row[1]), float(row[2]))
		var tgt_rot := Vector3(float(row[3]), float(row[4]), float(row[5]))
		rc.global_position = rc.global_position.lerp(tgt_pos, k)
		var qc := Quaternion.from_euler(rc.global_rotation)
		var qt := Quaternion.from_euler(tgt_rot)
		rc.global_rotation = qc.slerp(qt, k).get_euler()
		rc.p = Vector2(rc.global_position.x, rc.global_position.z)
		rc.h = rc.global_rotation.y

func _finish_coop(pos: int, abandoned: bool) -> void:
	var cm = G.get("coop_mgr")
	var my_pid: int = cm.my_id if (cm != null and cm.connected) else 1
	var my_nm: String = cm.profile_name if cm != null else "Jugador"
	var rid := _coop_race_id
	var tm := _race_t
	var pcar = _player_car
	if pcar != null and is_instance_valid(pcar):
		pcar.set_speed(Vector2.ZERO)
	if G.in_car != null:
		G._exit_car()
	if not abandoned and cm != null and cm.connected:
		_coop_finishes[my_pid] = {"name": my_nm, "time": tm}
		cm.send_event("race_done", {"id": rid, "t": snappedf(tm, 0.1)})
	elif not abandoned and G.get("coop_local") != null and G.coop_local.active:
		_coop_finishes[my_pid] = {"name": my_nm, "time": tm}
	var had_local: bool = G.get("coop_local") != null and G.coop_local.active
	var local_standings: String = ""
	if had_local and not abandoned and _coop_finishes.size() >= 2:
		var lrows: Array = _coop_finishes.values()
		lrows.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
		var lparts: Array = []
		for li in range(lrows.size()):
			lparts.append("%d.º %s (%.1fs)" % [li + 1, String(lrows[li]["name"]), float(lrows[li]["time"])])
		local_standings = " · ".join(lparts)
	_cleanup_race()
	var stand_spot: Vector2 = post + gar_out * 2.2
	if G.player != null:
		G.player.p = stand_spot
		G.player.sync()
	if had_local:
		for li2 in range(G.coop_local.slots.size()):
			var lch = G.coop_local.slots[li2].get("chara")
			if lch != null and is_instance_valid(lch):
				lch.p = stand_spot - gar_right * (1.55 * float(li2 + 1))
				lch.sync()
	G._show_step()
	if abandoned:
		G.hud.toast_warning(Loc.t("t_xandro_aborted"), 4.0)
		Sfx.beep(196.0, 0.4, 2, -12.0)
	else:
		G.hud.toast(local_standings if local_standings != "" else (Loc.t("xandro_coop_finish") % [pos, tm]), 5.5)
		if pos <= 3:
			Sfx.jingle([523, 659, 784, 1047], 0.09)
		else:
			Sfx.beep(330.0, 0.3, 1, -12.0)
		if cm != null and cm.is_host:
			_check_coop_all_done()

func _check_coop_all_done() -> void:
	if _coop_finishes.is_empty() or G.get("coop_mgr") == null:
		return
	var rows: Array = _coop_finishes.values()
	rows.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
	var parts: Array = []
	for i in range(rows.size()):
		parts.append("%d.º %s (%.1fs)" % [i + 1, String(rows[i]["name"]), float(rows[i]["time"])])
	var msg := " · ".join(parts)
	G.coop_mgr.send_event("race_result", {"id": _coop_race_id, "msg": msg})

func abort(silent := false) -> void:
	if G.escenas != null and G.escenas.on and (running() or not _x_was.is_empty()):
		G.escenas.end()                          # (a game loaded in the middle of his rules or the podium)
		G.hud.fade.modulate.a = 0.0
	_xandro_home()
	if not running() and _rivals.is_empty() and _coop_human_cars.is_empty() and _loan_car == null and _tractor == null:
		return
	var pcar = _player_car
	var had_loan := (_loan_car != null and is_instance_valid(_loan_car))
	_cleanup_race()
	if had_loan:
		if G.in_car == pcar:
			G._exit_car()
		if G.cars.has(pcar):
			G.cars.erase(pcar)
		if pcar != null and is_instance_valid(pcar):
			pcar.queue_free()
		_loan_car = null
	if not silent:
		G.hud.toast_warning(Loc.t("t_xandro_aborted"), 4.0)
