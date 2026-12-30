extends RefCounted
## Two neighbours playing tennis on one of the courts of the campo nuevo (the user, 29 Nov 2026: «pondría un par de NPCs
## jugando al tenis en una de las pistas, que sean Solterón y Futuro Divorciado y hablen de los tópicos por los que
## juegan al tenis según su situación»; his: no talking to the wife at home, nobody shouts at him here, the quiet above
## all; the other's: a busy mind, who needs women with tennis, «tuve un susto hace un año y ahora hago tenis tres veces
## a la semana, ya casi no me drogo»).
##
## On the court by the door in the wall between the pitch and the courts (camponuevo.gd `_east`, Pretil's: its sizes are
## read from there, nothing of it is changed here), in the ground you walk in (camponuevo_dentro.gd, as futbol.gd).
##   - During either session, while you are in the ground: a rally from baseline to baseline, the ball over the net, a bounce, the
##     other one runs to it and hits it back; now and then a point is lost (the net, or long), and the one who won it
##     serves the next.
##   - While you are near the court, they talk to each other between shots (Loc "tenis_charla", a bubble each).
##   - Spoken to, they stop and say their piece (game.gd's _chat with their own Loc lists, "solteron" and "divorciado").
## Each neighbour keeps his face and build when he changes for the court.

const Clothing = preload("res://scripts/confeccion.gd")
const Parts = preload("res://scripts/parts.gd")

const DOUBLE_DAYS := [0,2,4] # Monday, Wednesday and Friday
const MORNING := Vector2(9.0,13.0)
const DAILY := Vector2(16.5,20.5)
var activity := {} # only after arrival
var _street_in := 0.0
const C_U := 53.8                            # the court: its middle, in the ground's frame (camponuevo.gd _east)...
const C_V := -2.0                            # ...the one beside the door in the wall
const BASE := 11.6                           # the baselines (the court is 23.77 m long): where each one plays from
const SIDE := 3.6                            # how far either way of the middle a shot goes (the singles court is 8.23 m wide)
const FLOOR := 0.09                          # the court's top over the ground's floor (camponuevo.gd lays it at 0.09)
const RUN := 4.6                             # how fast they run to the ball
const SWING := 0.5                           # a swing, seconds
const NEAR := 34.0                           # how near the court you hear them talk
# Clothes for their walks and portraits. Only the kit changes at the gate.
const LOOKS := {
	"solteron": {
		"skin":0xe9b58c, "hair":0x301c17, "hair_style":46, "barba3":1, "brows":9,
		"eyes":8, "eye_color":0x846026, "nose":3, "mark":3, "build":0.91, "scale":1.055,
		"earrings":3, "pendant":1, "top":Clothing.SOBRECAMISA, "shirt":0xa93235,
		"bottom":1, "shoe_type":22, "shoes":0xf8f2e8},
	"divorciado": {
		"skin":0xf0c09a, "hair":0x635046, "hair_style":48, "canas":2, "face":12,
		"brows":7, "eyes":6, "eye_color":0x4a615c, "bags":2, "nose":4, "build":1.22, "scale":0.96,
		"top":3, "shirt":0x7199ba, "shirt2":0x324764, "bottom":2, "shoe_type":15, "shoes":0x634331}}
const Creator = preload("res://scripts/creator.gd")
const KIT_WINS := 3
const IDS := ["solteron", "divorciado"]      # 0 plays from the north baseline, 1 from the south

## the swing, as chara.gd's bat: [k, where the hand is, the racket's turn (x, y, z)]
const KEYS := [[0.0, Vector3(0.42, 0.78, 0.3), Vector3(0.32, 0.0, -0.53)], [0.35, Vector3(0.78, 0.95, -0.3), Vector3(0.2, 0.9, -1.2)],
	[0.55, Vector3(0.55, 0.95, 0.65), Vector3(0.0, 0.0, -1.45)], [0.8, Vector3(-0.45, 1.15, 0.4), Vector3(0.3, -0.9, -0.6)],
	[1.0, Vector3(0.42, 0.78, 0.3), Vector3(0.32, 0.0, -0.53)]]

var G
var panel
var campo                                    # the ground you walk in (camponuevo_dentro.gd), or null
var vecinas := preload("res://scripts/vecinas_padel.gd").new()
var soltero := preload("res://scripts/solteron.gd").new()
var viuda := preload("res://scripts/futura_viuda.gd").new()
var men: Array = []                          # npc.gd: [Solterón, Futuro Divorciado]
var rackets: Array = []
var on := false                              # playing (you are in the ground, at their hours)
var ball: Node3D
var _u := [C_U, C_U]                         # where each one stands across the court...
var _go := [C_U, C_U]                        # ...and where each is running to
var _swing := [0.0, 0.0]                     # seconds left of a swing
var _fly = null                              # {"a", "b" (Vector3 u, y, v), "t", "dur", "peak", "to" (who gets it), "bounce" (Vector3 or null), "out"}
var _wait := 0.0                             # between two points
var _server := 0
var _shots := 0                              # in this point
var _point_len := 6
var _last_hitter := 0                        # who hit it last (the one who loses the point if it goes in the net or out)
var shots_hit := 0                           # (the tests)
var points := 0
var _chat: Array = []                        # the exchange being said: [who, line]
var _chat_t := 6.0
var _chat_i := 0
var said := 0                                # (the tests: lines said to each other)

func setup(game) -> void:
	G = game
	var cn = G.world.get("camponuevo") if G.world != null else null
	campo = cn.dentro if cn != null and cn.get("dentro") != null else null
	if campo == null:
		return
	for i in range(2):
		var id: String = IDS[i]
		var n = G._make_npc(id, (LOOKS[id] as Dictionary).duplicate(), "adult_m", campo.map_at(C_U, _base_v(i)))
		n.still = true
		n.walker = false
		n.away = true
		n.visible = false
		n.line_i = 0
		men.append(n)
	viuda.setup(G)
	vecinas.setup(G)

static func court_look(id: String) -> Dictionary:
	return LOOKS[id].merged(Creator.tennis_kit(IDS.find(id)),true)

# One settlement per completed match. Keep the two rivals' win counts in the save slot.
func reward(i: int, won: bool) -> Dictionary:
	var id: String = IDS[i]
	var key := "tenis_victorias_"+id
	var wins := int(G.stats.get(key,0))
	var friendship: int = G.folk.trust(id)
	G.folk.played(id)
	# A full session can still reduce excess at maximum stamina. Show only the actual gain.
	var stamina: int = G.fisico.level("stamina")
	G.fisico.train(2)
	var trained: int = G.fisico.level("stamina")-stamina
	var kit := -1
	var money := 0
	var pc := 0
	if won:
		wins += 1
		G.stats[key] = wins
		money = 10 if i==0 else 15
		pc = 0 if G.chavisca else i+1
		G.money += money
		G.add_pc(pc,true)
		if wins>=KIT_WINS:
			var tops: Array = G.armario_owned()["15"]
			var index: int = Creator.OPTIONS[15].values.find(Creator.TENNIS[i])
			if index not in tops:
				tops.append(index)
				kit = index
		G._refresh_counts()
	G._save(G.save_si)
	return {"money":money,"pc":pc,"wins":wins,"kit":kit,"trained":trained,
		"friendship":G.folk.trust(id)-friendship}

func padel_reward(with_viuda: bool, won: bool) -> Dictionary:
	var partner := "viuda" if with_viuda else "maite"
	var key := "padel_victorias_"+partner
	var wins := int(G.stats.get(key,0))
	var friendship: int = G.folk.trust(partner)
	for id in ["maite","nuria","viuda"]: G.folk.meet(id)
	G.folk.played(partner)
	var stamina: int = G.fisico.level("stamina")
	G.fisico.train(2)
	var kit := -1
	var cup := false
	var pc := 2 if won and not G.chavisca else 0
	if won:
		wins += 1
		G.stats[key] = wins
		G.money += 15
		G.add_pc(pc,true)
		if wins>=KIT_WINS:
			var tops: Array = G.armario_owned()["15"]
			var index: int = Creator.OPTIONS[15].values.find(Creator.TENNIS[2 if with_viuda else 3])
			if index not in tops:
				tops.append(index)
				kit = index
			var other := "maite" if with_viuda else "viuda"
			if int(G.stats.get("padel_victorias_"+other,0))>=KIT_WINS and not G.stats.get("padel_copa",false):
				if G.muebles.owned("copa_padel")==0:
					var store: Dictionary = G.muebles.state
					store.items.append({"uid":int(store.next),"sku":"copa_padel","room":"","x":0,"z":0,"turn":0})
					store.next = int(store.next)+1
					cup = true
				G.stats.padel_copa = true
		G._refresh_counts()
	G._save(G.save_si)
	return {"money":15 if won else 0,"pc":pc,"wins":wins,"kit":kit,"cup":cup,
		"trained":G.fisico.level("stamina")-stamina,"friendship":G.folk.trust(partner)-friendship}

static func racket(colour: int) -> Node3D:
	var r := Node3D.new()
	r.name = "Raqueta"
	var rim := Parts.part("ring_thin",colour,Vector3(0,0.52,0),Vector3(0.242,0.21,0.293))
	rim.rotation.x = PI/2.0
	r.add_child(rim)
	# Clip the two sets of strings to the inside of the oval.
	for i in range(-5,6):
		var t := i/6.0
		var span := sqrt(1.0-t*t)
		r.add_child(Parts.part("box",0xefe9d9,Vector3(t*0.215,0.52,0),Vector3(0.007,0.53*span,0.006)))
		r.add_child(Parts.part("box",0xefe9d9,Vector3(0,0.52+t*0.26,0),Vector3(0.438*span,0.007,0.006)))
	for side in [-1,1]:
		var arm := Parts.part("cyl",colour,Vector3(side*0.056,0.215,0),Vector3(0.015,0.2,0.015))
		arm.rotation.z = -side*0.59
		r.add_child(arm)
	r.add_child(Parts.part("cyl",0x252436,Vector3(0,0.01,0),Vector3(0.034,0.30,0.034)))
	r.add_child(Parts.part("cyl",colour,Vector3(0,-0.14,0),Vector3(0.042,0.026,0.042)))
	Parts.merge_under(r,[],true)
	r.scale = Vector3.ONE / 0.12 # child of the hand
	return r

func _base_v(i: int) -> float:
	return C_V - BASE if i == 0 else C_V + BASE

# First session still to finish today. Use the same slot for the walk back
# to the gate and for the match inside the ground.
func _session() -> Vector2:
	if G.weekday in DOUBLE_DAYS and G.clock < MORNING.y:
		return MORNING
	return DAILY

func playing_hour() -> bool:
	var slot := _session()
	return G.clock >= slot.x and G.clock < slot.y

## you are in the ground (by either gate)
func inside() -> bool:
	if campo == null or not campo.shown or not G.indoors:
		return false
	var io = G.get("inside_of")
	return io != null and (io == campo or io == campo.get("camino"))

func _w3(u: float, y: float, v: float) -> Vector3:
	var m: Vector2 = campo.map_at(u, v)
	return Vector3(m.x, float(campo.level) + FLOOR + y, m.y)

func _hd(d: Vector2) -> float:
	var wd: Vector2 = campo.EU * d.x + campo.EV * d.y
	return atan2(wd.x, wd.y)

## one of them is being spoken to (or is speaking to you)
func talking() -> bool:
	var tn = G.get("talk_npc")
	return (G.dlg != null or G._ask != null) and tn != null and tn in men

func tick(dt: float) -> void:
	if men.is_empty():
		return
	vecinas.tick(self,dt)
	if G.hipoteca!=null and G.hipoteca.active(): return
	viuda.tick(self,dt)
	# Finish an open dialogue before recolouring or moving either speaker.
	if on and talking():
		_face_player(dt)
		return
	var want: bool = inside() and playing_hour()
	if want and not on:
		for n in men:
			if _reserved(n):
				want = false
				break
	if want != on:
		if want:
			_start()
		else:
			clear()
	if not on:
		_street_in -= dt
		if _street_in <= 0.0 and G.paseos.on and G.phase in ["play","free"] and not G.cine_lock:
			_street_in = G.paseos.EVERY
			for i in men.size():
				_street(i)
			for n in men:
				_coffee(n)
			if G.ultima==null or not G.ultima.active():
				soltero.outside(G,men[0],activity.get("solteron",""))
		return
	_play(dt)
	soltero.freshen(men[0],_wait,men[0].p.distance_squared_to(G.player.p)<NEAR*NEAR)
	_talk_tick(dt)

func _face_player(dt: float) -> void:
	var pp: Vector2 = G.player.p
	for i in men.size():
		var n = men[i]
		n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * dt))
		n.rotation.y = n.h
		_pose(i,0.0)
		n.anim(false, dt, 0.0)

func _reserved(n) -> bool:
	var p = G.paseos
	return n.state not in ["idle","walk"] or p._in_dialogue(n) or p._wanted(n) or p._fetch.has(n.id) \
		or G.eventos.keeper_at(n.id) or n.has_meta("pool_guest") or n.has_meta("park_guest") \
		or n.has_meta("trasgo_guest") or n.has_meta("deluxe_diner") or n.has_meta("natacion")

# One outing on a free morning. On double days they share coffee between sets.
# Their other plans, including event invitations, come from the normal walks.
func plan(i: int) -> Array:
	if i==0:
		var night := soltero.outing(G)
		if not night.is_empty(): return night
	var h: float = G.clock
	if G.weekday in DOUBLE_DAYS:
		if h >= MORNING.y and h < DAILY.x:
			return ["tercero",DAILY.x]
	elif h >= 10.0 and h < 13.0:
		if i == 0:
			return ["paseo",13.0]
		if G.rufiano.is_open():
			return ["cupon",13.0]
	elif i == 1 and G.weekday in [1,3] and h >= DAILY.y and h < 22.5:
		return ["espera",22.5]
	return ["barrio",24.0]

func _goal(i: int, kind: String) -> Vector2:
	match kind:
		"paseo":
			return G._pavement(G.world.ferial._paseo(34.0,5.0))
		"cupon":
			var k = G.rufiano.kiosk()
			if k != null:
				var front: Vector2 = (k.buyer_spot-k.seller_spot).normalized()
				return k.buyer_spot + front.orthogonal()*1.7
		"tercero","espera":
			# Public paving just outside the striped awnings. Leave the chairs free.
			return G.world.plaza.spot(-6.1,50.7+1.85*i)
	return G.paseos.walk_spot(men[i])

func _street(i: int) -> void:
	var n = men[i]
	var p = G.paseos
	var h = p.horarios
	if _reserved(n):
		if G.eventos.keeper_at(n.id) or not p.out(n):
			activity.erase(n.id)
			h.clear(n.id)
		return
	# Cuando lo acabamos de acompañar, deja la noche por terminada.
	if i==0 and G.stats.has("una_descanso") and G.mostrador.now_h()<float(G.stats.una_descanso):
		if p.out(n) and not G.sees(n.p):
			p.release(n)
			n.visible = false
			n.away = true
		return
	if i==0 and not soltero.dance.is_empty():
		if not p.out(n):
			soltero.stop_dance()
		elif plan(i)[0]==soltero.CLUB:
			return
		elif not soltero.leave(G,n):
			return
		activity.erase(n.id)
	var gate: Vector2 = p.door_of(campo)
	if playing_hour():
		# The courts are a separate set. Only withdraw a street actor out
		# of sight, or when he reaches the entrance under his own steam.
		if p.out(n):
			if p.back(n) or n.p.distance_to(gate)<h.ARRIVAL:
				p.release(n)
				n.visible = false
				n.away = true
				h.clear(n.id)
				activity.erase(n.id)
			else:
				_visit(i,"pista",gate,_session().y)
		return
	if not p.out(n):
		activity.erase(n.id)
		h.clear(n.id)
		if not n.away or not p.take(n,gate,false) or not p.out(n):
			return
	var slot := plan(i)
	var start := _session().x
	if G.clock < start and h.return_due(n,gate,start):
		slot = ["pista",start]
	var kind: String = slot[0]
	if activity.get(n.id)==kind:
		return
	if kind=="barrio":
		h.cancel(n)
		# Resume near the actual last stop, without crossing town in one step.
		if not p.stroll(n,n.p,p.SHOP_R):
			n.still = false
		activity[n.id] = kind
		return
	var dest: Vector2 = gate if kind=="pista" else _goal(i,kind)
	if kind in [soltero.BAR,soltero.CLUB]:
		dest = soltero.destination(G,kind)
		if not dest.is_finite(): return
	_visit(i,kind,dest,slot[1])

func _visit(i: int, kind: String, dest: Vector2, until: float) -> void:
	var n = men[i]
	var p = G.paseos
	var h = p.horarios
	activity.erase(n.id)
	var move: int = h.trip(n,"tenis_"+kind,dest,until,kind=="pista",Vector2.INF,[],kind==soltero.CLUB)
	if move == h.WAIT:
		return
	p.settle(n)
	if move == h.PLACE:
		p._put(n,dest)
	n.home = dest
	n.still = true
	activity[n.id] = kind
	if kind in [soltero.BAR,soltero.CLUB]:
		soltero.arrive(G,n,kind)
	elif kind=="paseo":
		p.stroll(n,dest,85.0)
	elif kind=="cupon" and G.rufiano.kiosk()!=null:
		var d: Vector2 = G.rufiano.kiosk().seller_spot-dest
		n.h = atan2(d.x,d.y)
	elif kind in ["espera","tercero"]:
		var d: Vector2 = G.world.plaza.spot(-10,51.4)-dest
		n.h = atan2(d.x,d.y)

func _together() -> bool:
	for n in men:
		if activity.get(n.id)!="tercero" or n.away or not n.still or G.eventos.keeper_at(n.id):
			return false
	return men[0].p.distance_to(men[1].p)<4.0

func _coffee(n) -> void:
	var cup = n._hr.get_node_or_null("CafeTenis")
	if activity.get(n.id)!="tercero" or n.away or not n.still or n.phone or G.eventos.keeper_at(n.id) or n.state in ["fly","down"]:
		if cup != null:
			cup.queue_free()
		return
	if cup == null:
		cup = preload("res://scripts/trasgo_servicio.gd").cups(true)
		cup.name = "CafeTenis"
		cup.scale = Vector3.ONE / 0.12
		cup.position = Vector3(-0.035,-0.06,0.19) / 0.12
		cup.rotation.y = 1.39
		n._hr.add_child(cup)
	if _together() and not _reserved(n):
		var other = men[1] if n==men[0] else men[0]
		var d: Vector2 = other.p-n.p
		n.h = atan2(d.x,d.y)
		n.sync()

func chat_key(n) -> String:
	if G.stats.has("hip_fin") and n.id in ["viuda","divorciado"] and randf()<0.35:
		return "hip_post_"+n.id+"_"+str(G.stats.hip_fin)
	if n==viuda.n: return viuda.chat_key(self)
	if n==men[1] and viuda.together(self): return "divorciado_terraza"
	if on:
		return n.id
	var kind: String = activity.get(n.id,"")
	if n==men[0] and not G.eventos.keeper_at(n.id):
		if kind in [soltero.BAR,soltero.CLUB]: return "solteron_"+kind
		if kind=="paseo" and soltero.morning(G): return "solteron_manana"
	if kind=="tercero" and not _together():
		return n.id+"_calle"
	if kind in ["paseo","cupon","tercero","espera"] and not G.eventos.keeper_at(n.id):
		return n.id+"_"+kind
	return n.id+"_calle"

func _start() -> void:
	soltero.clear()
	on = true
	activity.clear()
	for i in range(2):
		var n = men[i]
		G.paseos.horarios.clear(n.id)
		G.paseos.release(n)
		var outfit := court_look(n.id)
		n.set_look(outfit)
		var r := racket(outfit.tennis_trim)
		n._hr.add_child(r)
		rackets.append(r)
		n.away = false
		n.visible = true
		n.state = "busy"                         # (game.gd leaves them be: this script moves them)
		_u[i] = C_U
		_go[i] = C_U
		_swing[i] = 0.0
		n.global_position = _w3(C_U, 0.0, _base_v(i))
		n.h = _hd(Vector2(0.0, 1.0 if i == 0 else -1.0))
		n.rotation.y = n.h
	if ball == null or not is_instance_valid(ball):
		ball = Node3D.new()
		ball.name = "PelotaTenis"
		ball.add_child(Parts.part("ball", 0xd8e830, Vector3.ZERO, Vector3.ONE * 0.13))
		G.add_child(ball)
	_server = randi() % 2
	_serve()
	_chat_t = 3.0

## out of the ground, or past their hours: gone till next time
func clear() -> void:
	soltero.clear()
	_street_in = 0.0
	var dressed := on
	on = false
	_fly = null
	rackets.clear()
	for n in men:
		if is_instance_valid(n):
			n.state = "idle"
			n.hand_at = null
			if dressed:
				# set_look frees the previous hands and their rackets with them.
				n.set_look(n.look_data)
			if n.is_barking():
				n.bark("", 0.01)
			n.away = true
			n.visible = false
	if ball != null and is_instance_valid(ball):
		ball.queue_free()
	ball = null
	_chat = []

# ---------------- the rally ----------------
func _serve() -> void:
	_shots = 0
	_point_len = randi_range(3, 11)
	var s: int = _server
	_u[s] = C_U + (0.8 if randf() < 0.5 else -0.8)
	_go[s] = _u[s]
	_go[1 - s] = C_U
	_wait = 0.0
	var a := Vector3(_u[s] + 0.4, 2.4, _base_v(s) + (0.3 if s == 0 else -0.3))
	_hit_from(s, a)

## the one at `who` hits it from `a`: over the net, a bounce in the other half, to where the other one will be
func _hit_from(who: int, a: Vector3) -> void:
	var to: int = 1 - who
	var lost: bool = _shots >= _point_len
	var land_u: float = C_U + randf_range(-SIDE, SIDE)
	var dir: float = 1.0 if who == 0 else -1.0
	var land_v: float = C_V + dir * randf_range(5.5, 10.0)
	var out := ""
	if lost:
		out = "net" if randf() < 0.5 else "long"
		if out == "net":
			land_v = C_V - dir * 0.3
		else:
			land_v = C_V + dir * randf_range(12.6, 14.0)
	var b := Vector3(land_u, 0.0, land_v)
	var dur: float = clampf(Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) / 15.0, 0.7, 1.3)
	_fly = {"a": a, "b": b, "t": 0.0, "dur": dur, "peak": 1.3 if out != "net" else 0.5, "to": to, "stage": 0, "out": out}
	if _swing[who] <= 0.0:                       # (a serve; a return's swing began as the ball came)
		_swing[who] = SWING
	_last_hitter = who
	_shots += 1
	shots_hit += 1
	if out == "":                                # (the other one runs to where it will come up to them)
		_go[to] = clampf(land_u + (land_u - a.x) * 0.35, C_U - SIDE - 0.8, C_U + SIDE + 0.8)
	_go[who] = C_U

func _play(dt: float) -> void:
	if _wait > 0.0:
		_wait -= dt
		if _wait <= 0.0:
			_serve()
	if _fly != null and ball != null and is_instance_valid(ball):
		_fly["t"] = float(_fly["t"]) + dt
		var k: float = clampf(float(_fly["t"]) / float(_fly["dur"]), 0.0, 1.0)
		var a: Vector3 = _fly["a"]
		var b: Vector3 = _fly["b"]
		var at := a.lerp(b, k)
		at.y += 4.0 * float(_fly["peak"]) * k * (1.0 - k)
		ball.global_position = _w3(at.x, at.y + 0.065, at.z)
		var to: int = int(_fly["to"])
		if k >= 1.0:
			if int(_fly["stage"]) == 0 and String(_fly["out"]) == "":       # bounced: up to the one who gets it
				var hv: float = _base_v(to) + (0.35 if to == 0 else -0.35)
				var meet := Vector3(_go[to] + 0.45 * (1.0 if to == 0 else -1.0), 0.95, hv)
				_fly = {"a": b, "b": meet, "t": 0.0, "dur": clampf(absf(hv - b.z) / 11.0, 0.35, 0.8), "peak": 0.75, "to": to, "stage": 1, "out": ""}
			elif int(_fly["stage"]) == 1:                                     # met: back it goes
				_hit_from(to, _fly["b"])
			else:                                                             # the point is over: in the net, or out
				_fly = null
				_server = 1 - _last_hitter                                    # (the one who won it serves)
				points += 1
				_wait = 2.4
		elif int(_fly["stage"]) == 1 and float(_fly["dur"]) - float(_fly["t"]) < SWING * 0.55 and _swing[to] <= 0.0:
			_swing[to] = SWING                                                # (the swing starts before the ball is there)
	for i in range(2):
		var n = men[i]
		var gap: float = float(_go[i]) - float(_u[i])
		var step: float = clampf(gap, -RUN * dt, RUN * dt)
		_u[i] = float(_u[i]) + step
		var moving: bool = absf(step) > 0.0005
		n.global_position = _w3(float(_u[i]), 0.0, _base_v(i))
		var face := Vector2(0.0, 1.0 if i == 0 else -1.0)
		if ball != null and is_instance_valid(ball) and _fly != null:
			var bp: Vector3 = ball.global_position
			var fwd: Vector2 = Vector2(bp.x - n.global_position.x, bp.z - n.global_position.z)
			if fwd.length() > 0.5:
				n.h = lerp_angle(n.h, atan2(fwd.x, fwd.y), 1.0 - exp(-5.0 * dt))
		else:
			n.h = lerp_angle(n.h, _hd(face), 1.0 - exp(-5.0 * dt))
		n.rotation.y = n.h
		if _swing[i] > 0.0:
			_swing[i] = maxf(0.0, float(_swing[i]) - dt)
		_pose(i, 1.0 - float(_swing[i]) / SWING if _swing[i] > 0.0 else 0.0)
		n.anim(moving, dt, absf(step) / maxf(dt, 0.0001))

func _pose(i: int, k: float) -> void:
	pose(men[i],rackets[i],k)

static func pose(n,r: Node3D,k: float,side := 1.0) -> void:
	for j in range(KEYS.size() - 1):
		var a: Array = KEYS[j]
		var b: Array = KEYS[j + 1]
		if k <= float(b[0]):
			var t := smoothstep(float(a[0]), float(b[0]), k)
			var hand: Vector3 = (a[1] as Vector3).lerp(b[1], t)
			# Keep the grip clear of the wider player's waist at rest.
			hand.x += (n._hx-0.42)*absf(2.0*k-1.0)
			var across := smoothstep(0.0,0.3,k)*(1.0-smoothstep(0.7,1.0,k))
			hand.x *= lerpf(1.0,side,across)
			n.hand_at = hand
			r.rotation = (a[2] as Vector3).lerp(b[2], t)
			r.rotation.z *= lerpf(1.0,side,across)
			return

# ---------------- what they say to each other ----------------
func _talk_tick(dt: float) -> void:
	var mid: Vector2 = campo.map_at(C_U, C_V)
	if G.player.p.distance_to(mid) > NEAR:
		return
	_chat_t -= dt
	if _chat_t > 0.0:
		return
	if _chat.is_empty():
		var pool = Loc.t("tenis_charla")
		if not (pool is Array) or pool.is_empty():
			_chat_t = 30.0
			return
		var ex: Array = pool[_chat_i % pool.size()]
		if G.stats.get("una_tenis",false):
			ex = Loc.t("una_tenis")
			G.stats.erase("una_tenis")
		_chat_i += 1
		for line in ex:
			var s := String(line)
			_chat.append([0 if s.begins_with("S|") else 1, s.substr(2)])
	var next: Array = _chat.pop_front()
	var n = men[int(next[0])]
	n.bark(String(next[1]), 3.8)
	said += 1
	_chat_t = 4.2 if not _chat.is_empty() else randf_range(9.0, 15.0)

## spoken to: they stop (tick) and say their piece, the town's way (game.gd _chat: their own lists, a new one each time)
func talk(who,chat_only := false) -> bool:
	if who == null or not (who in men):
		return false
	if not G.stats.has("tenis_" + String(who.id)):
		G.stats["tenis_" + String(who.id)] = int(G.day_n)
		G.folk.meet(String(who.id))
	if not on or chat_only or G.coop:
		G._chat(who,{})
		return true
	var choice := _choose.bind(who,G.phase)
	G.ask(who,who.shown_name(),Loc.t("tenis_oferta")[men.find(who)],[
		[Loc.t("jg_jugar"),_choose.bind(who,G.phase,0)],
		[Loc.t("jg_charlar"),_choose.bind(who,G.phase,1)],
		[Loc.t("jg_adios"),choice]])
	return true

func _choose(who, previous: String, option := 2) -> void:
	G.phase = previous
	if option==1:
		G._chat(who,{})
	elif option==0 and on:
		if panel==null:
			panel = preload("res://scripts/tenis_panel.gd").new()
			G.hud.root.add_child(panel)
		panel.open(self,who)
