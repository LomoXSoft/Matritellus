extends RefCounted
## Edmundo Monedero. El banco conserva el puesto, las obras y los préstamos.
## Al cerrar sigue siendo el mismo vecino, incluso cuando lo invita el mercao.
const Parts = preload("res://scripts/parts.gd")
var G
var n
var activity := ""
var arrived := false
var _wander := INF
var _mode := ""
var _t := 0.0
var _quiet := 0.0
var _last_chant := -INF
var _chant := 0.0
var _line := ""
var _next := {}
var _props := {}

func _init(game,actor) -> void:
	G = game
	n = actor

func reset() -> void:
	leave()
	_quiet = 0.0
	_last_chant = -INF
	_next.clear()

func leave() -> void:
	if G.paseos!=null: G.paseos.horarios.clear(n.id)
	activity = ""
	arrived = false
	_clear()

func visit() -> Array:
	var day: int = G.weekday
	var h: float = G.clock
	if day<5 and h<8.5: return ["barrio",8.5]
	if day>=5 and h<9: return ["barrio",9.0]
	# Dos salidas largas como máximo. El martes se reserva la primera al mercao.
	if day==1 and h<17: return ["barrio",17.0]
	if day in [2,3] and h<17 and G.world.rize!=null and G.world.rize.open_at(day,h):
		return ["cafe",17.0]
	if day==6 and h<14.5: return ["plaza",14.5]
	if h<21.0:
		if day in [0,6]: return ["tasar",21.0]
		return ["barrio" if day==2 else "plaza",21.0]
	if day in [2,4,5] and G.world.salv_bar!=null and G.world.salv_bar.open_at(day,h):
		return ["bar",24.0]
	return ["barrio",24.0]

func _destination(kind: String) -> Vector2:
	match kind:
		"cafe":
			var cafe = G.world.rize
			var d: Vector2 = cafe.CN.direction_to(cafe.CS)
			return cafe.CN+d*7.9+Vector2(-d.y,d.x)*2.12
		"bar": return G.world.salv_bar.spot(5.35,1.8)
		"tasar": return G._pavement(G.HOME_DOOR)
		"plaza": return G.rondas.zones.square.front()
	return G.paseos.walk_spot(n)

# Una parada larga por franja. Un destino al que no da tiempo a llegar
# se queda en paseo. Nunca se traza una ruta desde el decorado del banco.
func outside() -> void:
	var p = G.paseos
	if not p.out(n) or not p.on or G.phase not in ["free","play"] or G.cine_lock: return
	if n.state not in ["idle","walk"] or p._in_dialogue(n) or p.corrillo_with(n): return
	if G.eventos!=null and G.eventos.keeper_at(n.id):
		var guest := "mercao" if G.eventos.get_event("mercao").open() else "evento"
		if activity!=guest:
			leave()
			activity = guest
			arrived = true
		return
	var h = p.horarios
	var plan := visit()
	var kind: String = plan[0]
	var end: float = plan[1]
	var home: Vector2 = p.walk_spot(n)
	if end==8.5 and h.return_due(n,home,end): kind = "volver"
	if kind!=activity:
		h.cancel(n)
		activity = kind
		arrived = false
		_wander = INF
	if not arrived:
		var to: Vector2 = h.destination(n,kind,_destination)
		var result: int = h.trip(n,kind,to,end,kind in ["volver","barrio"])
		if result==h.WAIT: return
		p.settle(n)
		if result==h.PLACE: p._put(n,to)
		n.home = n.p
		n.still = true
		arrived = true
		if kind in ["cafe","tasar","bar"]:
			var dir: Vector2 = G.HOME_DOOR-n.p
			if kind=="bar":
				var bar = G.world.salv_bar
				dir = bar.spot(3.9,3.8)-n.p
			elif kind=="cafe":
				var cafe = G.world.rize
				var along: Vector2 = cafe.CN.direction_to(cafe.CS)
				dir = Vector2(-along.y,along.x)+along*0.49
			n.h = atan2(dir.x,dir.y)
			n.sync()
			_wander = h.seconds()+75.0
		elif kind!="volver":
			p.stroll(n,to,65.0)
	elif h.seconds()>=_wander:
		_wander = INF
		p.stroll(n,n.p,46.0)

func chapter() -> int:
	return G.folk.amistad.level(n.id)

# Los invitados del mercao se mueven unos pasos entre puestos (stand_at
# deja still en falso). Al pararse también pueden contar y regatear.
func _at_stop() -> bool:
	return arrived and (activity=="mercao" or (n.still and activity in ["bar","cafe","tasar"]))

func street_key() -> String:
	if _at_stop():
		return "ed_charla_"+activity
	return "ed_charla_"+str(chapter())

func _box(node: Node3D,col: int,at: Vector3,dims: Vector3) -> void:
	node.add_child(Parts.part("box",col,at,dims))

# Se construye cada objeto una sola vez, al verlo de cerca.
func _prop(id: String) -> Node3D:
	if _props.has(id) and is_instance_valid(_props[id]): return _props[id]
	var prop := Node3D.new()
	prop.name = id
	n.inner.add_child(prop)
	_props[id] = prop
	match id:
		"taco","suelto":
			var depth := 0.076 if id=="taco" else 0.009
			_box(prop,0x45966a,Vector3.ZERO,Vector3(0.35,0.17,depth))
			_box(prop,0xadde93,Vector3(0,0,depth*0.5),Vector3(0.326,0.144,0.006))
			_box(prop,0x48835e,Vector3(-0.109,0,depth*0.5+0.006),Vector3(0.072,0.119,0.006))
			_box(prop,0xfcf1ce,Vector3.ZERO,Vector3(0.067,0.176,depth+0.016))
		"carpeta":
			_box(prop,0x703732,Vector3.ZERO,Vector3(0.395,0.43,0.029))
			_box(prop,0xfff6df,Vector3(0,0,0.016),Vector3(0.352,0.391,0.009))
			for j in 5:
				_box(prop,0x854039 if j==0 else 0x777677,Vector3(-0.034 if j==0 else 0.0,0.119-j*0.049,0.023),Vector3(0.19 if j==0 else 0.263,0.012,0.006))
			_box(prop,0xd7b471,Vector3(0,0.184,0.023),Vector3(0.14,0.043,0.044))
		"cafe":
			var cup := preload("res://scripts/trasgo_servicio.gd").cups(true)
			cup.position.y = -0.084
			cup.scale = Vector3.ONE*1.14
			prop.add_child(cup)
		"regla":
			_box(prop,0xedbe6c,Vector3.ZERO,Vector3(0.94,0.077,0.029))
			for j in 30:
				_box(prop,0x443329,Vector3(-0.435+j*0.03,0.019,0.016),Vector3(0.005,0.034 if j%5==0 else 0.015,0.005))
		"panuelo":
			_box(prop,0xc0e2e8,Vector3.ZERO,Vector3(0.163,0.182,0.027))
			_box(prop,0x538097,Vector3(0,-0.064,0.016),Vector3(0.163,0.016,0.005))
	return prop

func _show(id: String,at: Vector3,rot: Vector3,lift: float) -> void:
	if lift<0.015: return
	var obj := _prop(id)
	obj.position = at
	obj.rotation = rot
	obj.scale = Vector3.ONE*lift
	obj.show()

func _clear() -> void:
	if _mode!="":
		for obj in _props.values():
			if is_instance_valid(obj): obj.hide()
		n.neck.transform = Transform3D.IDENTITY
		if n.state in ["idle","walk"] and not n.phone and not n.guard and n.hand_at==null and n.wave_left<=0:
			n.anim(false,0,0)
		_mode = ""
	if _line!="" and n.is_barking() and n._label.text==_line: n.tick_bark(30)
	_line = ""
	_chant = 0.0

func _look(turn: float,pitch: float,lean := 0.0) -> void:
	var basis := Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,lean)
	var pivot := Vector3.UP*1.14
	n.neck.transform = Transform3D(basis,pivot-basis*pivot)

func _near_strike() -> bool:
	if not G._protest_over and not G.protesters.is_empty() and n.p.distance_squared_to(G.bridge.p)<30*30:
		for m in G.protesters:
			if is_instance_valid(m) and not m.away and m.p.distance_squared_to(n.p)<81: return true
	var worker = G.multiusos
	return worker!=null and worker.striking() and is_instance_valid(worker.n) and not worker.n.away and worker.n.p.distance_squared_to(n.p)<64

func _say(key: String) -> void:
	var rows: Array = Loc.t("ed_voz_"+key)
	var i: int = _next.get(key,randi_range(0,rows.size()-1))
	_next[key] = (i+1)%rows.size()
	_line = rows[i]
	n.bark(_line,3.8)
	_quiet = G.time+randf_range(24,36)

func tick(dt: float) -> void:
	if G.paused: return
	if G.dlg!=null and G.dlg.get("eddy",false) and G.dlg.i<2 and G.dlg.from==n and not n.away:
		if _mode!="regla":
			_clear()
			_mode = "regla"
			_t = 0.0
		_t += dt
		var beat := sin(_t*10.9)
		_look(0.05,0.16+0.07*beat,0.05*beat)
		_show("regla",Vector3(-0.062,0.96,0.46),Vector3(0,0,-0.36),1.0)
		n.box_hands(Vector3(-0.37,1.08,0.47),Vector3(0.155,0.88+0.045*sin(_t*21.8),0.50))
		return
	if n.away or not n.visible or n.p.distance_squared_to(G.player.p)>16*16 or G.phase not in ["free","play"] or G.cine_lock \
			or n.state not in ["idle","walk"] or n.phone or n.guard or n.hand_at!=null or n.wave_left>0 \
			or G.dlg!=null or G._ask!=null or G.phone_call!=null or G.paseos._in_dialogue(n):
		_clear()
		return
	var outside_now: bool = G.paseos.out(n)
	var mode := "banco"
	if outside_now:
		if G.indoors or not G.paseos.on:
			_clear()
			return
		mode = activity if _at_stop() and n.state=="idle" else "calle"
	elif not G.indoors or G.inside_of!=G.world.bancosancho.banco:
		_clear()
		return
	if mode!=_mode:
		_clear()
		_mode = mode
		_t = 0.0
	_t += dt
	if outside_now and G.time-_last_chant>60 and not n.is_barking() and _near_strike():
		_last_chant = G.time
		_chant = 3.6
		_say("puno" if chapter()>=2 else "disimulo")
	if _chant>0:
		_pose("puno",3.6-_chant)
		_chant = maxf(0,_chant-dt)
	else:
		_pose(mode,_t)
		if _t>1.3 and G.time>=_quiet and not n.is_barking() and n.p.distance_squared_to(G.player.p)<100:
			_say("recuerdo_"+str(chapter()) if chapter()>0 and randf()<0.35 else mode)

func _pose(mode: String,t: float) -> void:
	for obj in _props.values():
		if is_instance_valid(obj) and obj.visible: obj.hide()
	var left := Vector3(-0.45,0.65,0)
	var right := Vector3(0.45,0.65,0)
	var turn := 0.0
	var pitch := 0.0
	var lean := 0.0
	var cycle := fmod(t,18.0)
	if mode=="banco":
		if cycle<5.5: mode = "contar"
		elif cycle<9.0: mode = "frotar"
		elif cycle<14.5: mode = "leer"
		else: mode = "gafas"
	elif mode=="tasar":
		mode = "leer" if cycle<8 else "mirar"
	elif mode=="mercao":
		mode = "contar" if cycle<5.5 else "regatear"
	match mode:
		"contar":
			var k := smoothstep(0,0.45,cycle)*smoothstep(0,0.45,5.5-cycle)
			var beat := 0.5-0.5*cos(t*9.0)
			left = left.lerp(Vector3(-0.27,0.864,0.538),k)
			right = right.lerp(Vector3(0.126+0.29*beat,0.894+0.07*beat,0.579),k)
			_show("taco",left+Vector3(0.116,0.063,0.089),Vector3(-0.24,0.12,0.11),k)
			_show("suelto",right+Vector3(-0.115,0.071,0.116),Vector3(-0.3,-0.22,-0.24*beat),k)
			turn = 0.12*(beat-0.5)
			pitch = 0.21*k
		"frotar":
			var k := smoothstep(5.5,6.0,cycle)*smoothstep(0,0.4,9.0-cycle)
			var pace := 0.065*sin(t*16.0)
			left = left.lerp(Vector3(-0.091,0.775+pace,0.461),k)
			right = right.lerp(Vector3(0.091,0.775-pace,0.461),k)
			turn = 0.33*sin(t*2.7)*k
		"leer":
			var a := cycle-9.0 if cycle>=9 else cycle
			var k := smoothstep(0,0.42,a)*smoothstep(0,0.42,(5.5 if cycle>=9 else 8.0)-a)
			left = left.lerp(Vector3(-0.244,0.84,0.554),k)
			right = right.lerp(Vector3(0.214,0.96-fmod(a*0.12,0.16),0.555),k)
			_show("carpeta",left+Vector3(0.189,0.036,0.082),Vector3(-0.51,0.05,0.07),k)
			pitch = 0.26*k
			turn = 0.105*sin(t*3)*k
		"gafas":
			var k := smoothstep(14.5,15.2,cycle)*smoothstep(0,0.55,18.0-cycle)
			right = right.lerp(Vector3(0.208+0.049*sin(t*11),1.39+0.046*cos(t*11),0.636),k)
			_show("panuelo",right+Vector3(-0.02,-0.029,-0.09),Vector3(0,0.25,0.2*sin(11*t)),k)
			lean = -0.07*k
		"mirar":
			pitch = -0.22
			turn = 0.47*sin(t*1.6)
			right = Vector3(0.45,1.56,0.34)
		"cafe":
			var sip := smoothstep(0.68,0.99,sin(t*0.86))
			right = Vector3(0.324-0.19*sip,0.67+0.42*sip,0.41+0.11*sip)
			_show("cafe",right+Vector3(-0.11,0.092,0.049),Vector3(-0.56*sip,0,0),1.0)
			pitch = -0.13*sip
			turn = 0.2*cos(t)*(1.0-sip)
		"regatear":
			right = Vector3(0.4,0.81+0.13*sin(t*5.0),0.31)
			turn = 0.21*sin(t*5.0)
		"bar":
			# Dos dedos a contratiempo sobre un bajo imaginario.
			var beat := sin(8.7*t)
			lean = 0.095*beat
			pitch = 0.09+0.13*beat
			left = Vector3(-0.398+0.08*sin(t*2),0.926,0.377)
			right = Vector3(0.157,0.628+0.057*sin(t*17.4),0.397)
		"puno":
			var fist := smoothstep(0,0.4,t)*smoothstep(0,0.53,2.1-t)
			var tie := smoothstep(1.7,2.15,t)*smoothstep(0,0.5,3.55-t)
			right = right.lerp(Vector3(0.64,1.62+0.115*sin(t*10),0.06),fist)
			right = right.lerp(Vector3(0.036,0.804+0.044*sin(t*11),0.37),tie)
			pitch = -0.135*fist
			turn = 0.44*sin(t*5)*tie
		"calle":
			# El balanceo de manos pertenece a la marcha.
			turn = 0.24*sin(t*1.7)
	_look(turn,pitch,lean)
	if mode!="calle":
		n._hl.position = left
		n._hr.position = right
