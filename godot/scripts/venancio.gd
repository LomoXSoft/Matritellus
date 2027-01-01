## Venancio uses his existing round and the actual parked Fiambre. A gesture
## borrows a few seconds of walking, never the NPC's route or his destination.
extends RefCounted

const Parts = preload("res://scripts/parts.gd")
const LENGTH := {"metro":4.3,"pulso":4.2,"tarjeta":3.8,"cera":7.4,"caida":4.8}
const PLACES := ["comida","salud","church","pub","cementerio"]
var G
var n
var action := ""
var washing := false
var _target
var _face := Vector2.ZERO
var _elapsed := 0.0
var _scan := 0.0
var _pause := 2.5
var _alarm := 0.0
var _next := {}
var _round := 0
var _day := -1
var _last_car := -1
var _kit := {}
var _posing := false
var _line := ""

func _init(game,actor) -> void:
	G = game
	n = actor

func reset() -> void:
	interrupt()
	washing = false
	_last_car = -1
	_day = -1
	_round = 0
	_alarm = 0.0
	_next.clear()

func _place() -> String:
	var zone: String = G.rondas._at.get("venancio",{}).get("kind","home")
	if zone in PLACES: return zone
	return "tanatorio" if n.p.distance_squared_to(G.fiambre.tan_door()[1]) < 18.0*18.0 else "calle"

func _pick(key: String) -> Variant:
	var pool: Array = Loc.t(key)
	if not _next.has(key): _next[key] = randi_range(0,pool.size()-1)
	var i: int = _next[key]%pool.size()
	_next[key] = i+1
	return pool[i]

func chat(base: Array) -> Array:
	if G.comida.faint!=null: return _pick("ven_charla_mareo")
	# Keep his old jokes. The better he knows you, the better his sales pitch.
	var visit: int = _next.get("visit",0)
	_next.visit = visit+1
	var level: int = G.folk.amistad.level(n.id)
	if level>0 and visit%3==0:
		return _pick("ven_charla_familia" if level>=3 else "ven_charla_amigo")
	if visit%3==2: return base
	return _pick("ven_charla_"+_place())

func _ready() -> bool:
	return G.phase in ["play","free"] and G.paseos.on and not G.cine_lock and not G.indoors \
		and G.dlg==null and G._ask==null and not n.away and n.visible and n.state in ["idle","walk"] \
		and n.p.distance_squared_to(G.player.p)<22.0*22.0 and not n.phone and not n.guard and n.wave_left<=0 \
		and n.hand_at==null and not G.paseos._in_dialogue(n) and not G.paseos.horarios.walking(n) \
		and not G.paseos._wanted(n) and not G.eventos.keeper_at(n.id)

func _parked() -> bool:
	return is_instance_valid(_target) and G.fiambre.cars.get("tanatorio")==_target \
		and G.in_car!=_target and _target.p.distance_squared_to(n.p)<2.55*2.55

func _down(who) -> bool:
	return is_instance_valid(who) and who.visible and not who.away and who.state in ["fly","down"] \
		and n.p.distance_squared_to(who.p)<36.0

func _start(what: String,topic: String,who=null) -> void:
	_elapsed = 0.0
	action = what
	_target = who
	_face = n.p+Vector2(sin(n.h),cos(n.h))*2.0
	_pause = randf_range(17.0,26.0)
	if not n.is_barking() and n.p.distance_squared_to(G.player.p)<14.0*14.0:
		_line = _pick("ven_dice_"+topic)
		n.bark(_line,3.8)

func tick(dt: float) -> void:
	if _day!=G.day_n:
		interrupt()
		_last_car = -1
		_day = G.day_n
		_pause = 2.5
		_alarm = 0.0
	_pause -= dt
	_alarm -= dt
	_scan -= dt
	if action!="":
		_elapsed += dt
		if not _ready() or _elapsed>=LENGTH[action] or (action=="cera" and (not washing or not _parked())) \
				or (action=="caida" and not _down(_target)):
			interrupt()
		return
	if _scan>0: return
	_scan = 0.45
	if not _ready() or n.is_barking(): return
	if washing and _last_car!=G.day_n:
		var hearse = G.fiambre.cars.get("tanatorio")
		if is_instance_valid(hearse) and hearse.p.distance_squared_to(n.p)<2.55*2.55:
			_start("cera","cera",hearse)
			_last_car = G.day_n
			return
	var near: bool = n.p.distance_squared_to(G.player.p)<4.5*4.5 and G.in_car==null
	if _alarm<=0.0:
		if near and G.comida.faint!=null and G.paseos._clear(n.p,G.player.p):
			_start("tarjeta","mareo",G.player)
			_alarm = 42.0
			return
		for other in G.npcs:
			if other!=n and other.voice!="goat" and _down(other) and G.paseos._clear(n.p,other.p):
				_start("caida","caida",other)
				_alarm = 32.0
				return
	if _pause>0.0 or (n.still and n.p.distance_squared_to(n.home)>0.64): return
	# Don't stop a passer-by, only turn towards them. Take the player's
	# measurements if there is no other prospect at hand.
	var spot := _place()
	var prospect = null
	var distance := 4.5*4.5
	for other in G.npcs:
		if other==n or other.away or not other.visible or other.voice=="goat" or other.state not in ["idle","walk"]: continue
		var d: float = n.p.distance_squared_to(other.p)
		if d<distance and d>0.85 and G.paseos._clear(n.p,other.p):
			distance = d
			prospect = other
	if prospect==null and near and G.paseos._clear(n.p,G.player.p): prospect = G.player
	var acts: Array = ["metro","tarjeta","pulso"]
	if spot=="salud": acts = ["pulso","tarjeta","pulso","metro"]
	elif spot=="pub": acts = ["tarjeta","pulso","metro"]
	var what: String = acts[_round%acts.size()]
	if prospect==null and what=="metro": what = "pulso"
	var topic: String = spot if _round%2==0 else what
	if prospect==null and what=="tarjeta": topic = spot
	if what=="tarjeta" and prospect==G.player and G.folk.amistad.level(n.id)>0: topic = "amigo"
	_round += 1
	_start(what,topic,prospect if what!="pulso" else null)

func interrupt() -> void:
	if action=="" and not _posing: return
	for prop in _kit.values():
		if is_instance_valid(prop): prop.hide()
	if _posing and is_instance_valid(n.neck):
		n.neck.transform = Transform3D.IDENTITY
		if n.state in ["idle","walk","busy"] and not n.phone and not n.guard:
			n.anim(false,0.0,0.0)
	if _line!="" and n.is_barking() and n._label!=null and n._label.text==_line: n.tick_bark(30.0)
	_line = ""
	_target = null
	_posing = false
	action = ""

# Called instead of normal locomotion, after player conversations and falls.
func move(dt: float,far: bool) -> bool:
	if action=="": return false
	var at := _face
	if is_instance_valid(_target): at = _target.p
	var walking := false
	if action=="cera" and _parked():
		var axis := Vector2(sin(_target.h),cos(_target.h))
		var side := axis.orthogonal()
		if side.dot(n.p-at)<0: side = -side
		at += axis*clampf((n.p-at).dot(axis),-1.6,1.6)
		var aim: Vector2 = at+side*1.63-n.p
		if aim.length()>0.05:
			G._step(n,aim.normalized(),minf(1.45,aim.length()/maxf(dt,0.001)),far,dt)
			walking = true
	var dir: Vector2 = at-n.p
	if action=="caida" and _elapsed<1.6 and _down(_target) and dir.length_squared()>2.9 and G.paseos._clear(n.p,at):
		G._step(n,dir.normalized(),1.7,far,dt)
		walking = true
	if dir.length_squared()>0.05:
		n.h = lerp_angle(n.h,atan2(dir.x,dir.y),1.0-exp(-8.0*dt))
	return walking

# All three props live in the same space as the hands. Build only on first use.
func _part(parent: Node3D,col: int,at: Vector3,dims: Vector3) -> void:
	parent.add_child(Parts.part("box",col,at,dims))

func _prop(kind: String) -> Node3D:
	if _kit.has(kind): return _kit[kind]
	var node := Node3D.new()
	node.name = "ven_"+kind
	n.inner.add_child(node)
	match kind:
		"tarjeta":
			_part(node,0x211d2b,Vector3.ZERO,Vector3(0.39,0.225,0.025))
			_part(node,0xffefcf,Vector3(0,0,0.014),Vector3(0.365,0.20,0.01))
			_part(node,0x70442c,Vector3(-0.109,0,0.023),Vector3(0.021,0.136,0.009))
			_part(node,0x70442c,Vector3(-0.109,0.027,0.023),Vector3(0.085,0.02,0.009))
			for j in 3:
				_part(node,0x463537,Vector3(0.052,0.046-j*0.046,0.022),Vector3(0.185-j*0.028,0.016,0.006))
		"metro":
			_part(node,0xffcb38,Vector3.ZERO,Vector3(1,0.074,0.022))
			_part(node,0x353037,Vector3(-0.49,-0.01,0.006),Vector3(0.028,0.10,0.035))
			for j in 20:
				var big := j%5==0
				_part(node,0x292124,Vector3(j*0.05-0.479,0.009 if big else 0.02,0.013),Vector3(0.012 if big else 0.008,0.055 if big else 0.029,0.007))
		"carrete":
			_part(node,0x252437,Vector3.ZERO,Vector3(0.22,0.21,0.13))
			_part(node,0xf08519,Vector3(0,0,0.067),Vector3(0.18,0.16,0.018))
			_part(node,0x211f28,Vector3(0,0,0.078),Vector3(0.098,0.052,0.012))
		"cera":
			_part(node,0x83dbc9,Vector3.ZERO,Vector3(0.315,0.255,0.062))
			_part(node,0x36a5a3,Vector3(0,-0.151,-0.018),Vector3(0.312,0.093,0.046))
			_part(node,0xddfdf4,Vector3(0,-0.126,-0.045),Vector3(0.315,0.021,0.009))
			_part(node,0x5bc3ba,Vector3(-0.035,-0.19,-0.025),Vector3(0.215,0.117,0.029))
	Parts.merge_under(node)
	_kit[kind] = node
	return node

func pose() -> void:
	if action=="": return
	if n.state not in ["idle","walk"] or n.wave_left>0 or n.phone:
		interrupt()
		return
	_posing = true
	var t := _elapsed
	var ease := smoothstep(0.0,0.53,t)*smoothstep(0.0,0.51,float(LENGTH[action])-t)
	var tilt := 0.14
	var turn := 0.0
	var left := Vector3(-0.4,0.69,0.14)
	var right := Vector3(0.4,0.69,0.14)
	match action:
		"metro":
			var pull := smoothstep(0.5,1.55,t)*(1.0-smoothstep(3.35,3.8,t))
			var span := 0.14+0.423*pull
			var lift := 0.16*pull*sin(2.4*t)
			left = Vector3(-span,0.81+lift,0.56)
			right = Vector3(span,0.81-lift,0.56)
			var ribbon := _prop("metro")
			var reel := _prop("carrete")
			for part in [ribbon,reel]: part.visible = ease>0.88
			ribbon.position = (left+right)*0.5+Vector3.BACK*0.128
			ribbon.rotation.z = atan2(-lift,span)
			ribbon.scale.x = left.distance_to(right)
			reel.position = right+Vector3.BACK*0.12
			reel.rotation.z = ribbon.rotation.z
			tilt = 0.24-0.27*pull
			turn = sin(t*2.7)*0.18
		"tarjeta":
			var offer := smoothstep(0.5,1.05,t)
			right = Vector3(0.34-0.13*offer,0.74+0.09*offer,0.39+0.34*offer)
			var card := _prop("tarjeta")
			card.position = right+Vector3(-0.13,0.079,0.144)
			card.rotation = Vector3(-0.19,0.1,-0.09+0.07*sin(6.0*t))
			card.visible = ease>0.84
			tilt = 0.12*sin(5.2*t)
		"pulso":
			var beat := maxf(0.0,sin(t*(8.0+0.86*t)))
			left = Vector3(-0.09,0.68,0.47)
			right = left+Vector3(0.175,0.154-0.028*beat,0.027)
			tilt = 0.36-0.43*smoothstep(2.6,3.0,t)
			turn = -0.12+0.3*smoothstep(2.7,3.1,t)
		"cera":
			if not _parked(): interrupt(); return
			var cloth := _prop("cera")
			var reach := clampf(n.p.distance_to(_target.p)-1.04,0.39,0.74)
			right = Vector3(0.18+0.27*sin(4.6*t),0.79+0.136*cos(4.6*t),reach)
			cloth.position = right+Vector3.BACK*0.105
			cloth.rotation.z = sin(4.6*t)*0.34
			cloth.visible = ease>0.88
			turn = 0.19*sin(t*4.6)
		"caida":
			tilt = 0.37
			right = Vector3(0.32,1.18,0.5)
			left = Vector3(-0.38,0.55,0.3)
	n._hl.position = n._hl.position.lerp(left,ease)
	n._hr.position = n._hr.position.lerp(right,ease)
	var head := Basis(Vector3.UP,turn*ease)*Basis(Vector3.RIGHT,tilt*ease)
	var pivot := Vector3.UP*1.14
	n.neck.transform = Transform3D(head,pivot-head*pivot)
