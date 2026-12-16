extends Node
## Felipe El Perchos and the perchos of the station's park (the user, 9 Dec 2026: «Contra un nuevo NPC: Felipe El
## Perchos. Más de 30 años de experiencia de jubilado (Tendrá sobre 90). Desde que se jubiló no hacía más que discutir
## con su mujer así que se fue al parque a jugar a los perchos por no oírla gritar. Le gustó y lleva jugando 10 horas al
## día 30 años. Metele frases graciosas con este contexto»; and before, through Pretil: «podremos desbloquear jugar a los
## perchos en el parque ... cuando arreglemos la estación»).
##
## The game, as the Castilian school plays it (the catalogue of traditional games of Castilla-La Mancha, 2026, p. 53):
## a disc of iron, the percho, slid along tamped earth without bouncing at the tángana, a stick of wood with a coin on
## top, from the line 18 m off. Knocked over, the throw is good («jugada buena») if a percho of yours lies nearer the
## coin than the fallen tángana. Of old it was played for the coins put on the tángana, three perchos each.
## What is mine (the sources give no points): Felipe throws his three first, then you yours, each at a tángana set up
## afresh; good for one of you only, that one takes both coins; good for both, the one whose percho lies nearer the
## coin; for neither, «tablas» and each keeps theirs. A coin of 1 € or 2 €, or «a honrilla» for nothing (a bottle cap
## on top then).
##
## Where: the run of tamped earth across the park behind the bus station (Pretil's estacion_parque.gd: perchos_raya,
## perchos_tangana, perchos_ok and its PERCHOS_* sizes; nothing of it changed here). Felipe is there fourteen hours a
## day (first ten, then the user: «a 14»), 7:00 to 21:00, every day (the Modo Golismeo: always), in both states of the park: abandoned he plays on his own and
## only talks (a game only with the station restored, perchos_ok); out of his hours he walks the town as the others
## (paseos.gd take/back). While you are near he plays alone: three perchos, a walk up the run to pick them up and set
## the tángana again, back to the line.
##
## The throw (one button, for keys, pads and fingers alike): the line of aim sways across the tángana, a press holds
## it; the strength bar goes up and down, a second press throws. A game is the phase "perchos": the town waits as for
## the chess (game.gd), the camera and the HUD are this script's.
## His look is mine and not approved.

const Parts = preload("res://scripts/parts.gd")

const HOURS := Vector2(7.0, 21.0)            # fourteen hours a day, every day (the user, 9 Dec 2026: «cambiar lo de 10 horas al día a 14»)
const LOOK := {"top": 6, "shirt": 0xe4dccb, "skin": 0xe0ad8a, "hair": 0xe9e7e1, "hair_style": 10, "canas": 3, "face": 1,
	"brows": 1, "brow_color": 0xdedbd2, "eyes": 2, "glasses": 2, "nose": 2, "build": 0.9, "scale": 0.93, "shoe_type": 2,
	"shoes": 0x2b2724, "hat": "beret", "hat_color": 0x1b1b20}
const PER := 3                               # perchos each
const MU := 3.0                              # the earth's drag on a percho (m/s²)
const D_MIN := 4.0                           # how far a throw goes, the bar empty...
const D_MAX := 22.0                          # ...and full
const AIM_MAX := 0.05                        # the line of aim sways this far either way (radians: 0.9 m at the tángana)
const AIM_PERIOD := 2.6
const POWER_PERIOD := 1.6
const HIT_R := 0.2                           # a percho this near the tángana's foot knocks it over
const R_PERCHO := 0.045                      # 9 cm across
const TANGANA_H := 0.22
const NEAR := 55.0                           # he plays alone while you are this near
const WALK := 0.7                            # an old man's pace
const BETS := [1, 2]

var G
var n                                        # Felipe (npc.gd)
var rng := RandomNumberGenerator.new()
var force := ""                              # the self-test: "buena" Felipe throws true, "nada" he falls short
var speed := 1.0                             # the self-test: time runs this much faster in a game
var _t := 0.0

# ---- the run, from the park (estacion_parque.gd)
var raya := Vector2.ZERO
var tang0 := Vector2.ZERO
var dir := Vector2.RIGHT
var side := Vector2.DOWN
var half := 1.15                             # how far either side of the middle a percho can go (the kerb)
var end_s := 19.9                            # how far on the run ends

# ---- what lies on it
var perchos: Array = []                      # {"node", "p", "v", "mine", "moving"}
var tangana := {}                            # {"node", "coin", "p", "up", "dir", "t", "from", "to"}
var coin := {}                               # {"p", "t", "from", "to", "flying"}
var _ring: MeshInstance3D                    # under the coin, once it is down
var _knocked_by_mine := false

# ---- alone
var _solo := "rest"
var _solo_t := 3.0
var _solo_k := 0
var _bark_t := 20.0

# ---- a game
var active := false
var bet := 0
var who := "felipe"                          # whose three it is
var thrown := 0
var stage := ""                              # aim | power | anim | fly | look | end
var _st := 0.0
var aim := 0.0
var power := 0.0
var _aim_clock := 0.0
var _pow_clock := 0.0
var scores := {}                             # who -> {"knocked", "best", "tdist", "good"}
var result := ""                             # "tu" | "felipe" | "tablas" ("" under way)
var _was := {}
var _press_cool := 0.0
var _swing := -1.0                           # Felipe's throw, 0..1 (-1 none)
var _swing_launch := {}
var _cam_p := Vector3.ZERO
var _cam_l := Vector3.ZERO
var _layer: CanvasLayer
var _top: RichTextLabel
var _hint: RichTextLabel
var _res: RichTextLabel
var _bar: ColorRect
var _fill: ColorRect
var _line: MeshInstance3D
var _paid := false
var _lines: Array = []                       # how each turn went, under the result

func setup(game) -> void:
	G = game
	rng.randomize()
	var pq = park()
	var at: Vector2 = G._pavement(MapData.poi("Ayuntamiento"))
	if pq != null and (pq.perchos_raya as Vector2) != Vector2.ZERO:
		_read_run(pq)
		at = spot_throw()
	n = G._make_npc("felipe", LOOK.duplicate(), "old_m", at)
	n.still = true
	n.walker = false
	n.home = at
	n.h = _hd(dir)
	n.state = "busy"                              # (game.gd leaves him be: this script moves him)
	_sync(true)

func park():
	return G.world.get("estacion_parque") if G != null and G.get("world") != null and G.world != null else null

func _read_run(pq) -> void:
	raya = pq.perchos_raya
	tang0 = pq.perchos_tangana
	dir = (tang0 - raya).normalized()
	side = Vector2(-dir.y, dir.x)
	half = float(pq.PERCHOS_WIDE) / 2.0 - 0.05 - R_PERCHO
	end_s = float(pq.PERCHOS_THROW) / 2.0 + float(pq.PERCHOS_LONG) / 2.0 - 0.05 - R_PERCHO

## a game can be played: the run is there and the park restored with the station
func can_play() -> bool:
	var pq = park()
	return pq != null and bool(pq.get("perchos_ok"))

static func open_at(hour: float) -> bool:
	return hour >= HOURS.x and hour < HOURS.y

func is_open() -> bool:
	return bool(G.chavisca) or open_at(float(G.clock))

# ---------------- the run's frame ----------------
func at(s: float, l: float) -> Vector2:
	return raya + dir * s + side * l

func s_of(p: Vector2) -> float:
	return (p - raya).dot(dir)

func l_of(p: Vector2) -> float:
	return (p - raya).dot(side)

func gy(p: Vector2) -> float:
	var pq = park()
	return MapData.height(p) + (float(pq.LIFT) if pq != null else 0.0)

func spot_throw() -> Vector2:
	return at(-0.45, 0.0)

## beside the run, a little past the line: where the one not throwing watches from (out of the camera's way)
func spot_aside(l_sign: float) -> Vector2:
	return at(5.5, l_sign * (half + 1.3))

static func _hd(d: Vector2) -> float:
	return atan2(d.x, d.y)

# ---------------- the pieces ----------------
func _percho_node(mine: bool) -> Node3D:
	var root := Node3D.new()
	root.add_child(Parts.part("cyl", 0x9aa1aa if mine else 0x45484d, Vector3(0, 0.005, 0), Vector3(R_PERCHO, 0.01, R_PERCHO)))
	if mine:                                      # (yours with a red dab, to tell them from his)
		root.add_child(Parts.part("cyl", 0xc8322a, Vector3(0, 0.0105, 0), Vector3(0.016, 0.002, 0.016)))
	G.add_child(root)
	return root

func _set_tangana() -> void:
	if tangana.is_empty() or not is_instance_valid(tangana["node"]):
		var root := Node3D.new()
		root.name = "Tangana"
		root.add_child(Parts.part("cyl", 0x9a6a3a, Vector3(0, TANGANA_H / 2.0, 0), Vector3(0.018, TANGANA_H, 0.018)))
		G.add_child(root)
		var c := Node3D.new()
		c.name = "Moneda"
		G.add_child(c)
		tangana = {"node": root, "coin": c}
	var c2: Node3D = tangana["coin"]
	for k in c2.get_children():
		k.queue_free()
	if bet > 0 or not active:                     # (a coin; a bottle cap «a honrilla»)
		c2.add_child(Parts.part("cyl", 0xd8b440, Vector3(0, 0.0012, 0), Vector3(0.013, 0.0024, 0.013)))
	else:
		c2.add_child(Parts.part("cyl", 0xc0392b, Vector3(0, 0.0016, 0), Vector3(0.0145, 0.0032, 0.0145)))
	tangana["p"] = tang0
	tangana["up"] = true
	tangana["t"] = 1.0
	tangana["dir"] = dir
	tangana["from"] = tang0
	tangana["to"] = tang0
	coin = {"p": tang0, "t": 1.0, "flying": false, "from": Vector3.ZERO, "to": Vector3.ZERO}
	_knocked_by_mine = false
	_place_tangana()
	if _ring != null and is_instance_valid(_ring):
		_ring.visible = false

func _clear_perchos() -> void:
	for pc in perchos:
		if is_instance_valid(pc["node"]):
			pc["node"].queue_free()
	perchos.clear()

func _clear_all() -> void:
	_clear_perchos()
	if not tangana.is_empty():
		for k in ["node", "coin"]:
			if is_instance_valid(tangana[k]):
				tangana[k].queue_free()
	tangana = {}
	coin = {}
	if _ring != null and is_instance_valid(_ring):
		_ring.queue_free()
	_ring = null

func _place_tangana() -> void:
	var root: Node3D = tangana["node"]
	var k: float = clampf(float(tangana["t"]) / 0.4, 0.0, 1.0)
	var p: Vector2 = (tangana["from"] as Vector2).lerp(tangana["to"], clampf(float(tangana["t"]) / 0.6, 0.0, 1.0))
	if bool(tangana["up"]):
		root.basis = Basis()
		root.position = Vector3(p.x, gy(p), p.y)
	else:
		var fd: Vector2 = tangana["dir"]
		var axis := Vector3.UP.cross(Vector3(fd.x, 0, fd.y)).normalized()
		root.basis = Basis(axis, k * PI / 2.0)
		root.position = Vector3(p.x, gy(p) + 0.018 * k, p.y)
	var c: Node3D = tangana["coin"]
	if bool(tangana["up"]) and not bool(coin["flying"]):
		c.position = Vector3(p.x, gy(p) + TANGANA_H, p.y)
	elif bool(coin["flying"]):
		var q: float = clampf(float(coin["t"]) / 0.55, 0.0, 1.0)
		var a: Vector3 = coin["from"]
		var b: Vector3 = coin["to"]
		c.position = a.lerp(b, q) + Vector3(0, sin(q * PI) * 0.6, 0)
		c.rotation = Vector3(q * 9.0, 0, q * 5.0)
	else:
		var cp: Vector2 = coin["p"]
		c.position = Vector3(cp.x, gy(cp), cp.y)
		c.rotation = Vector3.ZERO

func _show_ring() -> void:
	if _ring == null or not is_instance_valid(_ring):
		_ring = Parts.part("ring_thin", 0xf2c230, Vector3.ZERO, Vector3(0.11, 0.02, 0.11))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.82, 0.2)
		_ring.material_override = m
		G.add_child(_ring)
	var cp: Vector2 = coin["p"]
	_ring.position = Vector3(cp.x, gy(cp) + 0.01, cp.y)
	_ring.visible = true

# ---------------- a throw, and what it does ----------------
## the strength for a throw that stops `d` m on (the bar from 0 to 1)
static func power_for(d: float) -> float:
	return clampf((d - D_MIN) / (D_MAX - D_MIN), 0.0, 1.0)

## a percho off from the line, `a` radians from straight up the run, with strength `pw` (0..1)
func throw(a: float, pw: float, mine: bool) -> void:
	var d := D_MIN + clampf(pw, 0.0, 1.0) * (D_MAX - D_MIN)
	var v0 := sqrt(2.0 * MU * d)
	var p0: Vector2 = raya + dir * 0.05
	var pc := {"node": _percho_node(mine), "p": p0, "v": dir.rotated(a) * v0, "mine": mine, "moving": true, "out": false}
	perchos.append(pc)
	_put(pc)
	Sfx.noise(0.25, -22.0)

func _put(pc: Dictionary) -> void:
	var p: Vector2 = pc["p"]
	var nd: Node3D = pc["node"]
	nd.position = Vector3(p.x, gy(p) + 0.002, p.y)

func moving() -> bool:
	for pc in perchos:
		if bool(pc["moving"]):
			return true
	return bool(coin.get("flying", false)) or (not tangana.is_empty() and not bool(tangana["up"]) and float(tangana["t"]) < 0.6)

func _step(dt: float) -> void:
	for pc in perchos:
		if not bool(pc["moving"]):
			continue
		var v: Vector2 = pc["v"]
		var sp := v.length()
		var p: Vector2 = pc["p"]
		var tm := minf(dt, sp / MU)                 # (the slide worked out exactly: it stops where its strength says)
		var q: Vector2 = p + v.normalized() * (sp * tm - 0.5 * MU * tm * tm)
		if not tangana.is_empty() and bool(tangana["up"]):
			var foot: Vector2 = tangana["p"]
			if Geometry2D.get_closest_point_to_segment(foot, p, q).distance_to(foot) < HIT_R:
				_knock(pc)
				v = pc["v"]
				sp = v.length()
				tm = minf(dt, sp / MU)
				q = p + v.normalized() * (sp * tm - 0.5 * MU * tm * tm)
		var sp2 := maxf(sp - MU * tm, 0.0) if tm < dt else 0.0
		if tm >= dt:
			sp2 = maxf(sp - MU * dt, 0.0)
		pc["v"] = v.normalized() * sp2 if sp > 0.0 else Vector2.ZERO
		var s := s_of(q)
		var l := l_of(q)
		if absf(l) > half or s > end_s:            # (the kerb: there it stays)
			q = at(minf(s, end_s), clampf(l, -half, half))
			sp2 = 0.0
			pc["out"] = absf(l) > half
		pc["p"] = q
		var nd: Node3D = pc["node"]
		nd.rotation.y += sp * dt * 2.5
		_put(pc)
		if sp2 <= 0.0:
			pc["moving"] = false
			pc["v"] = Vector2.ZERO
			Sfx.beep(180.0, 0.05, 1, -24.0)
			_stopped(pc)
	if not tangana.is_empty():
		if not bool(tangana["up"]) and float(tangana["t"]) < 0.6:
			tangana["t"] = float(tangana["t"]) + dt
		if bool(coin["flying"]):
			coin["t"] = float(coin["t"]) + dt
			if float(coin["t"]) >= 0.55:
				coin["flying"] = false
				Sfx.beep(1760.0, 0.06, 2, -18.0)
				_show_ring()
		_place_tangana()

func _inside(p: Vector2) -> Vector2:
	return at(clampf(s_of(p), 0.3, end_s), clampf(l_of(p), -half, half))

func _knock(pc: Dictionary) -> void:
	var v: Vector2 = pc["v"]
	var go := v.normalized()
	tangana["up"] = false
	tangana["t"] = 0.0
	tangana["dir"] = go.rotated(rng.randf_range(-0.5, 0.5))
	tangana["from"] = tangana["p"]
	tangana["to"] = _inside((tangana["p"] as Vector2) + (tangana["dir"] as Vector2) * rng.randf_range(0.35, 1.1))
	tangana["p"] = tangana["to"]
	var cp: Vector2 = _inside((tangana["from"] as Vector2) + go.rotated(rng.randf_range(-0.7, 0.7)) * rng.randf_range(0.6, 2.6))
	var f: Vector2 = tangana["from"]
	coin = {"p": cp, "t": 0.0, "flying": true, "from": Vector3(f.x, gy(f) + TANGANA_H, f.y), "to": Vector3(cp.x, gy(cp), cp.y)}
	pc["v"] = v * 0.45
	_knocked_by_mine = bool(pc["mine"])
	Sfx.noise(0.12, -10.0)
	Sfx.beep(520.0, 0.08, 1, -14.0)
	if active:
		_bark(("pch_b_tu_tumba" if bool(pc["mine"]) else "pch_b_f_bien"), 0.8)

func _stopped(pc: Dictionary) -> void:
	if not active:
		return
	if bool(pc["mine"]):
		if bool(pc["out"]):
			_bark("pch_b_fuera", 0.7)
		elif bool(tangana.get("up", false)) and s_of(pc["p"]) < s_of(tang0) - 0.3:
			_bark("pch_b_tu_flojo", 0.6)
	elif bool(tangana.get("up", false)) or bool(pc["out"]):
		_bark("pch_b_f_mal", 0.6)

## how a turn ended: knocked or not, the nearest of its perchos to the coin, the fallen tángana's
func score(mine: bool) -> Dictionary:
	var knocked: bool = not tangana.is_empty() and not bool(tangana["up"])
	var cp: Vector2 = coin.get("p", tang0)
	var best := INF
	for pc in perchos:
		if bool(pc["mine"]) == mine:
			best = minf(best, (pc["p"] as Vector2).distance_to(cp))
	var td: float = (tangana["p"] as Vector2).distance_to(cp) if knocked else INF
	return {"knocked": knocked, "best": best, "tdist": td, "good": knocked and best < td}

static func verdict(f: Dictionary, t: Dictionary) -> String:
	if bool(f["good"]) and bool(t["good"]):
		return "tu" if float(t["best"]) < float(f["best"]) else "felipe"
	if bool(t["good"]):
		return "tu"
	if bool(f["good"]):
		return "felipe"
	return "tablas"

## Felipe's aim and strength for his next percho: at the tángana while it stands, at the coin once it is down; thirty
## years in the hand, ninety in the pulse
func felipe_throw() -> Array:
	var up: bool = tangana.is_empty() or bool(tangana["up"])
	var target: Vector2 = tang0 if up else coin["p"]
	var rel: Vector2 = target - raya
	var a: float = dir.angle_to(rel)
	var d: float = rel.length() + (rng.randf_range(0.6, 1.8) if up else 0.0)
	if force == "nada":
		return [0.0, power_for(9.0)]
	if force == "buena":
		return [a, power_for(d if up else rel.length())]
	var shaky: bool = rng.randf() < 0.15
	var sa: float = (0.019 if up else 0.014) * (2.5 if shaky else 1.0)
	var sd: float = (1.0 if up else 0.8) * (2.0 if shaky else 1.0)
	return [a + rng.randfn(0.0, sa), power_for(d + rng.randfn(0.0, sd))]

# ---------------- the clock ----------------
func _process(dt: float) -> void:
	if G == null or n == null or not is_instance_valid(n):
		return
	if active:
		if G.paused or G.menu.visible:
			return
		_game(dt * speed)
		return
	_t -= dt
	if _t <= 0.0:
		_t = 2.0
		_sync(false)
	if n.away or G.paseos.out(n) or raya == Vector2.ZERO:
		return
	if G.phase == "ajedrez" or G.phase == "tokken" or G.phase == "boxing" or G.paused:
		return
	_alone(dt)

## there in his hours, out walking (unseen) out of them
func _sync(force_it: bool) -> void:
	var fresh := false
	if raya == Vector2.ZERO and park() != null and (park().perchos_raya as Vector2) != Vector2.ZERO:
		_read_run(park())                         # (the park laid its run after he was made: to it now)
		fresh = true
	var want: bool = is_open() and raya != Vector2.ZERO
	if fresh and want and not n.away and not G.paseos.out(n):
		_home()
	if not want:
		if not force_it and raya != Vector2.ZERO and G.paseos.take(n, spot_throw()):
			_tidy()
			return                               # (off for a walk round the town: paseos.gd)
		if not n.away and (force_it or not G.sees(n.p)):
			n.away = true
			n.visible = false
			_tidy()
		return
	if G.paseos.out(n) and not G.paseos.back(n):
		return
	if n.away and (force_it or not G.sees(n.p)):
		n.away = false
		n.visible = true
		_home()
	n.state = "busy"

func _home() -> void:
	n.p = spot_throw()
	n.home = n.p
	n.h = _hd(dir)
	n.rotation.y = n.h
	n.hand_at = null
	n.sync()
	_solo = "rest"
	_solo_t = rng.randf_range(2.0, 5.0)

func _tidy() -> void:
	_clear_all()
	_solo = "rest"
	n.hand_at = null

func _talking() -> bool:
	return G.get("talk_npc") == n and (G.dlg != null or G._ask != null)

## alone: three perchos, up the run for them, back to the line
func _alone(dt: float) -> void:
	var near: bool = G.player.p.distance_to(raya) < NEAR and not G.indoors
	if not near:
		if not tangana.is_empty() or not perchos.is_empty():
			if not G.sees(n.p):
				_tidy()
				_home()
		return
	if tangana.is_empty():
		_set_tangana()
	if _talking():
		var pp: Vector2 = G.player.p
		n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * dt))
		n.rotation.y = n.h
		n.hand_at = null
		n.anim(false, dt, 0.0)
		return
	_step(dt)
	_bark_t -= dt
	if _bark_t <= 0.0:
		_bark_t = rng.randf_range(25.0, 40.0)
		if G.player.p.distance_to(n.p) < 14.0 and not n.is_barking():
			n.bark(Loc.t("pch_solo").pick_random(), 3.5)
	match _solo:
		"rest":
			n.anim(false, dt, 0.0)
			_solo_t -= dt
			if _solo_t <= 0.0:
				_solo = "throw"
				_solo_k = 0
				_swing = 0.0
		"throw":
			if _swing >= 0.0:
				_swing_tick(dt, false)
			elif not moving():
				_solo_t -= dt
				if _solo_t <= 0.0:
					if _solo_k >= PER:
						_solo = "up"
					else:
						_swing = 0.0
			else:
				_solo_t = 1.2
		"up":
			if _walk_to(at(s_of(tang0) - 0.5, 0.35), dt):
				_solo = "pick"
				_solo_t = 2.5
		"pick":
			n.anim(false, dt, 0.0)
			n.hand_at = Vector3(0.3, 0.35, 0.45)
			_solo_t -= dt
			if _solo_t <= 0.0:
				n.hand_at = null
				_clear_perchos()
				_set_tangana()
				_solo = "back"
		"back":
			if _walk_to(spot_throw(), dt):
				n.h = _hd(dir)
				n.rotation.y = n.h
				_solo = "rest"
				_solo_t = rng.randf_range(4.0, 8.0)

func _walk_to(p: Vector2, dt: float) -> bool:
	var d: Vector2 = p - n.p
	if d.length() < 0.08:
		n.anim(false, dt, 0.0)
		return true
	var stepl: float = minf(WALK * dt, d.length())
	n.p = n.p + d.normalized() * stepl
	n.h = lerp_angle(n.h, _hd(d), 1.0 - exp(-5.0 * dt))
	n.rotation.y = n.h
	n.anim(true, dt, WALK)
	return false

## his throw: the hand back, down low and forward, the percho off at the low point
const SWING := [[0.0, Vector3(0.35, 0.75, 0.05)], [0.45, Vector3(0.35, 0.5, -0.45)], [0.72, Vector3(0.3, 0.28, 0.5)], [1.0, Vector3(0.35, 0.6, 0.3)]]
func _swing_tick(dt: float, in_game: bool) -> void:
	var was := _swing
	_swing = minf(_swing + dt / 0.9, 1.0)
	for i in range(SWING.size() - 1):
		if _swing <= float(SWING[i + 1][0]):
			var k := (_swing - float(SWING[i][0])) / (float(SWING[i + 1][0]) - float(SWING[i][0]))
			n.hand_at = (SWING[i][1] as Vector3).lerp(SWING[i + 1][1], k)
			break
	n.anim(false, dt, 0.0)
	if was < 0.72 and _swing >= 0.72:
		var t: Array = felipe_throw()
		throw(float(t[0]), float(t[1]), false)
		if in_game:
			thrown += 1
		else:
			_solo_k += 1
			_solo_t = 1.2
	if _swing >= 1.0:
		_swing = -1.0
		n.hand_at = null

func _bark(key: String, chance: float) -> void:
	if n != null and rng.randf() < chance:
		n.bark(Loc.t(key).pick_random(), 3.0)

# ---------------- his talk ----------------
## talked to: a game if the run can be played, his piece otherwise (game.gd talk_to); true if it was his
func talk(who_n) -> bool:
	if who_n != n or active:
		return false
	if not can_play():
		G.say(n.shown_name(), Loc.t("felipe_cerrao").pick_random(), n.voice)
		return true
	var before: String = G.phase
	var opts: Array = []
	for b in BETS:
		opts.append([Loc.t("pch_a_%d" % b), _choose.bind(b, before)])
	opts.append([Loc.t("pch_a_0"), _choose.bind(0, before)])
	opts.append([Loc.t("pch_a_no"), _no.bind(before)])
	G.ask(n, n.shown_name(), String(Loc.t("pch_q").pick_random()), opts)
	return true

func _back_phase(before: String) -> String:
	return before if before != "talking" and before != "" else "play"

func _no(before: String) -> void:
	G.phase = _back_phase(before)
	G._chat(n, {})

func _choose(b: int, before: String) -> void:
	G.phase = _back_phase(before)
	if int(G.money) < b:
		G.say(n.shown_name(), [Loc.t("pch_sin") % b], n.voice)
		return
	bet = b
	if not G.stats.has("perchos_reglas"):
		G.stats["perchos_reglas"] = true
		G.say(n.shown_name(), Loc.t("pch_reglas"), n.voice, begin)
	else:
		begin()

# ---------------- a game ----------------
## to the line: the town waits, the camera and the HUD are the game's
func begin() -> void:
	if active:
		return
	_was = {"phase": G.phase if G.phase in ["play", "free"] else "play", "p": G.player.p, "h": G.player.h}
	active = true
	_paid = false
	G.cine_lock = true
	G.escenas.fade(1.0, 0.35, _set_up)

func _set_up() -> void:
	G.cine_lock = false
	G.phase = "perchos"
	G.hud.set_prompt("")
	G.hud.play_ui.visible = false
	G.set_target(null, false)
	if G.in_car != null:
		G._exit_car()
	_swing = -1.0
	n.hand_at = null
	n.away = false
	n.visible = true
	n.state = "busy"
	_make_hud()
	_new_game()
	G.escenas.fade(0.0, 0.5)

func _new_game() -> void:
	scores = {}
	result = ""
	_lines.clear()
	_res.text = ""
	_start_turn("felipe")

func _start_turn(w: String) -> void:
	who = w
	thrown = 0
	_clear_perchos()
	_set_tangana()
	if _ring != null and is_instance_valid(_ring):
		_ring.visible = false
	var mine := w == "tu"
	n.p = spot_aside(1.0) if mine else spot_throw()
	n.h = _hd(raya + dir * 9.0 - n.p) if mine else _hd(dir)
	n.rotation.y = n.h
	n.sync()
	G.player.p = spot_throw() if mine else spot_aside(-1.0)
	G.player.h = _hd(dir) if mine else _hd(raya + dir * 9.0 - G.player.p)
	G.player.sync()
	_next_throw()
	_aim_cam(true)

func _next_throw() -> void:
	_st = 0.0
	if who == "tu":
		stage = "aim"
		_aim_clock = rng.randf() * AIM_PERIOD
	else:
		stage = "anim"
		_swing = 0.0
	_hud()

func _game(dt: float) -> void:
	_press_cool = maxf(_press_cool - dt, 0.0)
	_st += dt
	_step(dt)
	n.anim(false, dt, 0.0)
	match stage:
		"aim":
			_aim_clock += dt
			aim = AIM_MAX * sin(_aim_clock * TAU / AIM_PERIOD)
			_draw_line()
		"power":
			_pow_clock += dt
			var ph: float = fmod(_pow_clock, POWER_PERIOD) / POWER_PERIOD
			power = 1.0 - absf(ph * 2.0 - 1.0)
			_draw_line()
			_draw_bar()
		"anim":
			if _swing >= 0.0:
				_swing_tick(dt, true)
			if _swing < 0.0 and thrown > 0 and not perchos.is_empty():
				stage = "fly"
				_st = 0.0
		"fly":
			if not moving():
				if _st > 0.5:
					if thrown < PER:
						_next_throw()
					else:
						stage = "look"
						_st = 0.0
						_hud()
			else:
				_st = 0.0
		"look":
			if _st > 2.4:
				_turn_over()
	_camera(dt)

func _turn_over() -> void:
	var sc: Dictionary = score(who == "tu")
	scores[who] = sc
	var nm: String = Loc.t("pch_tu") if who == "tu" else short()
	var line: String
	if bool(sc["good"]):
		line = Loc.t("pch_res_buena") % [nm, maxi(int(round(float(sc["best"]) * 100.0)), 1)]
	elif bool(sc["knocked"]):
		line = Loc.t("pch_res_mala") % nm
	else:
		line = Loc.t("pch_res_nada") % nm
	_lines.append(line)
	_res.text = "[center]" + "\n".join(_lines) + "[/center]"
	if who == "felipe":
		_start_turn("tu")
		return
	_finish()

func _finish() -> void:
	result = verdict(scores["felipe"], scores["tu"])
	stage = "end"
	_st = 0.0
	G.stats["perchos_partidas"] = int(G.stats.get("perchos_partidas", 0)) + 1
	var big: String
	match result:
		"tu":
			big = Loc.t("pch_fin_tu")
			G.stats["perchos_ganadas"] = int(G.stats.get("perchos_ganadas", 0)) + 1
			G.diario.publish("perchos")
			if bet > 0:
				G.money += bet
				G.hud.toast(Loc.t("t_pch_ganas") % bet, 3.5)
			Sfx.jingle([523, 659, 784], 0.1)
			n.bark(Loc.t("pch_gana_tu").pick_random(), 5.0)
		"felipe":
			big = Loc.t("pch_fin_felipe")
			if bet > 0:
				G.money -= bet
				G.hud.toast(Loc.t("t_pch_pierdes") % bet, 3.5)
			Sfx.jingle([392, 330, 262], 0.12)
			n.bark(Loc.t("pch_gana_felipe").pick_random(), 5.0)
		_:
			big = Loc.t("pch_fin_tablas")
			n.bark(Loc.t("pch_tablas").pick_random(), 5.0)
	_paid = true
	G._refresh_counts()
	_res.text = "[center][font_size=40]" + big + "[/font_size]\n" + "\n".join(_lines) + "[/center]"
	_hud()

## one more, the same coin
func again() -> void:
	if stage != "end":
		return
	if int(G.money) < bet:
		n.bark(Loc.t("pch_sin") % bet, 3.5)
		return
	_paid = false
	_new_game()

## off the run: as you were (gone before the end with a coin on the tángana, the coin is his)
func leave() -> void:
	if not active:
		return
	if not _paid and bet > 0 and (thrown > 0 or who == "tu"):
		G.money -= bet
		G._refresh_counts()
		G.hud.toast(Loc.t("t_pch_pierdes") % bet, 3.5)
		n.bark(Loc.t("pch_te_vas").pick_random(), 4.0)
	active = false
	stage = ""
	_swing = -1.0
	n.hand_at = null
	_clear_all()
	if _line != null and is_instance_valid(_line):
		_line.queue_free()
	_line = null
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
	_layer = null
	G.phase = String(_was.get("phase", "play"))
	G.cam_fixed = null
	G.cam.fov = 55.0
	var p: Vector2 = spot_aside(-1.0)
	G.player.p = p
	G.player.h = _hd(n.p - p)
	G.player.sync()
	G.cam_yaw = G.player.h + PI
	G.cam_pos = Vector3(p.x - sin(G.player.h) * 2.5, MapData.height(p) + 2.2, p.y - cos(G.player.h) * 2.5)
	G.cam_look = MapData.at(p, 1.5)
	G.hud.play_ui.visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	n.p = spot_throw()
	n.h = _hd(dir)
	n.rotation.y = n.h
	n.sync()
	_solo = "rest"
	_solo_t = 6.0
	G._refresh_counts()

func short() -> String:
	return String(Loc.t("n_felipe")).split(" ")[0]

# ---------------- keys, buttons, fingers ----------------
func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		leave()
		return
	var pressed: bool = e.is_action_pressed("interact") or e.is_action_pressed("m_accept") or e.is_action_pressed("jump") \
		or (not Touch.on and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if pressed and _press_cool <= 0.0:
		_press_cool = 0.18
		press()

## the one button: hold the aim, throw, one more
func press() -> void:
	match stage:
		"aim":
			stage = "power"
			_pow_clock = 0.0
			_hud()
		"power":
			throw(aim, power, true)
			thrown += 1
			stage = "fly"
			_st = 0.0
			if _line != null:
				_line.visible = false
			_hud()
		"end":
			again()

func touch_buttons() -> Array:
	return [[Loc.t("pch_tch_otra") if stage == "end" else Loc.t("pch_tch_tirar"), "interact", "big"], [Loc.t("tch_back"), "m_back", ""]]

# ---------------- the camera ----------------
func _aim_cam(snap: bool) -> void:
	var from2: Vector2 = raya - dir * 3.2 + side * 0.9         # (over the thrower's shoulder, not through the head)
	_cam_p = Vector3(from2.x, gy(from2) + 2.3, from2.y)
	_cam_l = Vector3(tang0.x, gy(tang0) + 0.1, tang0.y)
	G.cam.fov = 30.0
	if snap:
		_put_cam(_cam_p, _cam_l)

func _put_cam(p: Vector3, l: Vector3) -> void:
	G.cam_fixed = [p, l]
	G.cam_pos = p
	G.cam_look = l
	G.cam.position = p
	G.cam.look_at(l)

func _camera(dt: float) -> void:
	var want_p: Vector3
	var want_l: Vector3
	var fov := 30.0
	var lead = null
	for pc in perchos:
		if bool(pc["moving"]):
			lead = pc
	if stage == "look" or stage == "end":
		var cp: Vector2 = coin.get("p", tang0)
		var mid: Vector2 = (cp + (tangana.get("p", tang0) as Vector2)) / 2.0
		var from2: Vector2 = mid - dir * 2.8 + side * 1.4
		want_p = Vector3(from2.x, gy(from2) + 2.3, from2.y)
		want_l = Vector3(mid.x, gy(mid), mid.y)
		fov = 45.0
	elif lead != null and s_of(lead["p"]) > 7.0:
		var lp: Vector2 = lead["p"]
		var go: Vector2 = (lead["v"] as Vector2).normalized() if (lead["v"] as Vector2).length() > 0.1 else dir
		var from3: Vector2 = lp - go * 3.2
		want_p = Vector3(from3.x, gy(from3) + 1.3, from3.y)
		var ahead: Vector2 = lp + go * 2.5
		want_l = Vector3(ahead.x, gy(ahead), ahead.y)
		fov = 42.0
	else:
		var from4: Vector2 = raya - dir * 3.2 + side * 0.9
		want_p = Vector3(from4.x, gy(from4) + 2.3, from4.y)
		want_l = Vector3(tang0.x, gy(tang0) + 0.1, tang0.y)
	var k := 1.0 - exp(-4.0 * dt)
	_cam_p = _cam_p.lerp(want_p, k)
	_cam_l = _cam_l.lerp(want_l, k)
	G.cam.fov = lerpf(G.cam.fov, fov, k)
	_put_cam(_cam_p, _cam_l)

# ---------------- the HUD ----------------
func _make_hud() -> void:
	if _layer != null and is_instance_valid(_layer):
		return
	_layer = CanvasLayer.new()
	_layer.layer = 6
	G.add_child(_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)
	_top = _label(root, 30, Rect2(0.0, 0.0, 1.0, 0.0), Rect2(0.0, 18.0, 0.0, 66.0))
	_hint = _label(root, 26, Rect2(0.0, 1.0, 1.0, 1.0), Rect2(0.0, -66.0, 0.0, -16.0))
	_res = _label(root, 30, Rect2(0.0, 0.0, 1.0, 0.0), Rect2(0.0, 72.0, 0.0, 260.0))
	_bar = ColorRect.new()
	_bar.color = Color(0.08, 0.08, 0.08, 0.75)
	_bar.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_bar.offset_left = -90.0
	_bar.offset_right = -56.0
	_bar.offset_top = -160.0
	_bar.offset_bottom = 160.0
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_bar)
	_fill = ColorRect.new()
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_fill)
	_bar.visible = false
	_line = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.035, 0.004, 1.0)
	_line.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.85, 0.2, 0.75)
	_line.material_override = m
	G.add_child(_line)
	_line.visible = false

## a line of text over the game: anchors (left, top, right, bottom) and offsets the same way
func _label(root: Control, px: int, anchors: Rect2, offsets: Rect2) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.anchor_left = anchors.position.x
	l.anchor_top = anchors.position.y
	l.anchor_right = anchors.size.x
	l.anchor_bottom = anchors.size.y
	l.offset_left = offsets.position.x
	l.offset_top = offsets.position.y
	l.offset_right = offsets.size.x
	l.offset_bottom = offsets.size.y
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("normal_font_size", px)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	root.add_child(l)
	return l

func _hud() -> void:
	if _top == null:
		return
	var pot: String = Loc.t("pch_bote") % (bet * 2) if bet > 0 else Loc.t("pch_bote_0")
	var turn: String = Loc.t("pch_turno_tu" if who == "tu" else "pch_turno_felipe") % mini(thrown + (1 if stage in ["aim", "power", "anim"] else 0), PER)
	_top.text = "[center]%s  ·  %s[/center]" % [turn, pot]
	var keys: Array = []
	match stage:
		"aim":
			keys.append(Controls.fill(Loc.t("pch_h_aim")))
		"power":
			keys.append(Controls.fill(Loc.t("pch_h_pow")))
		"end":
			keys.append(Controls.fill(Loc.t("pch_h_otra")))
	keys.append(Controls.fill(Loc.t("pch_h_back")))
	_hint.text = "[center]" + "     ".join(keys) + "[/center]"
	_bar.visible = stage == "power"
	if _line != null:
		_line.visible = stage == "aim" or stage == "power"

func _draw_line() -> void:
	if _line == null:
		return
	var a: Vector2 = dir.rotated(aim)
	var len := s_of(tang0) + 1.0
	var mid: Vector2 = raya + a * (len / 2.0)
	_line.scale = Vector3(1.0, 1.0, len)
	_line.position = Vector3(mid.x, gy(mid) + 0.02, mid.y)
	_line.rotation = Vector3(0.0, _hd(a), 0.0)
	_line.visible = true

func _draw_bar() -> void:
	var h := 320.0 * power
	_fill.position = Vector2(4.0, 320.0 - h)
	_fill.size = Vector2(26.0, h)
	_fill.color = Color(0.3, 0.85, 0.35).lerp(Color(0.95, 0.3, 0.2), power)
