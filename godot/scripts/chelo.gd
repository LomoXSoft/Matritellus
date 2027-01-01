extends RefCounted
## La Celestina. Mostrador lleva el turno y el trayecto. Los dos fruteros
## conservan sus propios cuerpos, incluso en el banco y en los corrillos.
const Seats = preload("res://scripts/asientos.gd")
const Parts = preload("res://scripts/parts.gd")
var G
var n
var _seat := {}
var _until := 0.0
var _sat := false
var _watch = null
var _scan := 0.0
var _next := {}
var _quiet := 0.0
var _mode := ""
var _t := 0.0
var _pear: Node3D
var _posed = null
var _line := ""

func _init(game,actor) -> void:
	G = game
	n = actor

func bench_approach() -> Vector2:
	_seat = {}
	for q in [Vector2(26.6,31),Vector2(27.2,22),Vector2(24.4,35.4)]:
		var at: Vector2 = G.world.plaza.spot(q.x,q.y)
		for s in Seats.list:
			if at.distance_squared_to(s.c)<0.04 and _free(s.c):
				_seat = s
				return s.c+s.f*0.88
	return G.world.plaza.spot(23.0,29.0)

func _free(at: Vector2) -> bool:
	return (G.sitting.is_empty() or G.sitting.p.distance_to(at)>1.1) and not Seats._taken(at,G,n)

func leave_bench() -> void:
	if _sat:
		n.remove_meta("whole_bench")
		n.inner.position.y = 0
		for shoe in [n._fl,n._fr]: shoe.rotation.x = 0
		if n.state=="idle" and n.p.distance_squared_to(_seat.c)<0.25 and n.still:
			n.home = _seat.c+_seat.f*0.88
			G.paseos._put(n,n.home)
			n.anim(false,0,0)
	_sat = false
	_seat = {}

func _bench() -> void:
	var m = G.mostrador
	if m.outing.get(n.id)!="banco_chelo" or not m._arrived.has(n.id) or n.away or not n.still or n.state in ["down","fly"]:
		if _sat: leave_bench()
		return
	if _sat:
		if G.paseos.horarios.seconds()>=_until and n.state=="idle" and not G.paseos._in_dialogue(n):
			leave_bench()
			G.paseos.stroll(n,n.p,85)
		return
	if n.state!="idle" or G.paseos._in_dialogue(n) or n.p.distance_squared_to(n.home)>0.36: return
	if _seat.is_empty() or not _free(_seat.c):
		G.paseos.stroll(n,n.p,85)
		return
	_sat = true
	_until = G.paseos.horarios.seconds()+65.0
	n.set_meta("whole_bench",true)
	n.home = _seat.c
	G.paseos._put(n,n.home)

func _sit() -> void:
	n.h = atan2(_seat.f.x,_seat.f.y)
	n.sync()
	n.inner.position.y = (_seat.y-n.global_position.y-n.vis.position.y)/n.size-0.26
	for shoe in [n._fl,n._fr]:
		shoe.position = Vector3(shoe.get_meta("x0",shoe.position.x),0.29,0.43)
		shoe.rotation.x = -0.43
	n._hl.position = Vector3(-0.2,0.5,0.39)
	n._hr.position = Vector3(0.2,0.5,0.39)

func _look(actor,turn: float,pitch: float,lean := 0.0) -> void:
	var basis := Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,lean)
	var pivot := Vector3.UP*1.14
	actor.neck.transform = Transform3D(basis,pivot-basis*pivot)

# Una sola pera para pesar en la mano o para el intento de declaración de Basilio.
func _fruit(actor,at: Vector3,lift: float) -> void:
	if not is_instance_valid(_pear):
		_pear = Node3D.new()
		_pear.name = "Pera"
		_pear.add_child(Parts.part("ball",0xc6ce44,Vector3.ZERO,Vector3(0.123,0.125,0.12)))
		_pear.add_child(Parts.part("ball",0xd3d74a,Vector3.UP*0.083,Vector3(0.084,0.114,0.08)))
		var stem := Parts.part("box",0x634128,Vector3(0.008,0.21,0),Vector3(0.019,0.076,0.019))
		stem.rotation.z = -0.23
		_pear.add_child(stem)
		var leaf := Parts.part("ball",0x447f30,Vector3(0.07,0.21,0),Vector3(0.079,0.03,0.04))
		leaf.rotation.z = -0.4
		_pear.add_child(leaf)
		actor.inner.add_child(_pear)
	elif _pear.get_parent()!=actor.inner:
		_pear.reparent(actor.inner,false)
	_pear.visible = lift>0.02
	_pear.scale = Vector3.ONE*maxf(0.01,lift)
	_pear.position = at+Vector3(-0.049,0.178,0.059)
	_pear.rotation.z = 0.15*sin(_t*3.0)

func _clear_pose() -> void:
	if _posed==null: return
	if is_instance_valid(_pear): _pear.hide()
	if _posed!=n: _relax(_posed)
	_relax(n)
	_posed = null

func _relax(actor) -> void:
	actor.neck.transform = Transform3D.IDENTITY
	if actor.state in ["idle","walk","busy"] and not actor.phone and not actor.guard:
		actor.anim(false,0,0)
	if actor==n and _sat: _sit()

func _say(key: String) -> void:
	var rows: Array = Loc.t("chelo_"+key)
	var i: int = _next.get(key,randi_range(0,rows.size()-1))
	_next[key] = (i+1)%rows.size()
	_line = rows[i]
	n.bark(_line,3.8)
	_quiet = G.time+randf_range(24,38)

func _available() -> bool:
	return G.phase in ["free","play"] and not G.indoors and not G.cine_lock and G.paseos.on and not G.paused \
		and G.dlg==null and G._ask==null and G.phone_call==null and not n.away and n.visible \
		and n.p.distance_squared_to(G.player.p)<16*16 and not n.guard and not n.phone and n.wave_left<=0 \
		and n.hand_at==null and not G.paseos._in_dialogue(n) and not G.eventos.keeper_at(n.id)

# Espera al remate de los otros dos. No les pisa un murmullo ni los saca de su ruta.
func overheard(a,b) -> void:
	if n==a or n==b or n.state not in ["idle","walk"] or n.is_barking() or G.time<_quiet or not _available(): return
	if a.is_minor() or b.is_minor() or G.paseos.horarios.walking(n): return
	if maxf(a.p.distance_squared_to(n.p),b.p.distance_squared_to(n.p))>5.5*5.5: return
	var target: Vector2 = (a.p+b.p)*0.5
	if not _can_see(target): return
	_watch = target
	_scan = G.time+3.6
	_say("pareja" if G.paseos._pair(a,b) in ["chiki|gachitas","divorciado|viuda","bego|manolo","alcalde|alcaldesa","mariajo|sinai_padre","ruz_madre|ruz_padre"] else "oido")

func _can_see(to: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(n.global_position+Vector3.UP*1.2,MapData.at(to,1.2),1)
	return G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func _watch_street() -> float:
	if G.time>=_scan:
		_scan = G.time+1.6
		_watch = null
		var closest := 6.5*6.5
		for other in G.npcs:
			if other==n or other.away or not other.visible or other.state not in ["walk","idle"] or other.is_minor(): continue
			var d: Vector2 = other.p-n.p
			if d.length_squared()<closest and d.dot(Vector2(sin(n.h),cos(n.h)))>0.2:
				closest = d.length_squared()
				_watch = other.p
		if _watch!=null and not _can_see(_watch): _watch = null
	if _watch==null: return sin(_t*1.3)*0.42
	var dir: Vector2 = _watch-n.p
	return clampf(angle_difference(n.h,atan2(dir.x,dir.y)),-0.83,0.83)

func _exchange(c: Dictionary) -> void:
	var other = c.b if c.a==n else c.a
	var basil: bool = other.id=="frutero_zaragoza"
	var turn: float = c.t/G.paseos.CORRO_GAP
	var active: float = smoothstep(0,0.19,fmod(turn,1.0))*(1-smoothstep(0.65,0.96,fmod(turn,1.0)))
	var answers: bool = (int(turn)%2==0)==(c.a==n)
	_posed = other if basil else n
	if answers:
		n._hl.position = n._hl.position.lerp(Vector3(-0.48,0.92,0.42),active)
		n._hr.position = n._hr.position.lerp(Vector3(0.39,0.51,0.12),active)
	var head := 0.0
	if _sat:
		var dir: Vector2 = other.p-n.p
		head = clampf(angle_difference(n.h,atan2(dir.x,dir.y)),-0.9,0.9)
	_look(n,head,0.08*sin(c.t*5)*active,(-0.08 if answers else 0.16)*active)
	if not basil: return
	# Ofrece la pera. Al ver que ella vuelve a buscarle novia, agacha la cabeza.
	if c.get("topic")=="che_pera":
		var lift := smoothstep(0.08,0.45,turn)*(1.0-smoothstep(2.7,3.1,turn))
		other._hr.position = other._hr.position.lerp(Vector3(0.26,0.73,0.62),lift)
		_fruit(other,other._hr.position,lift)
	if turn>=2.0 and String(c.get("topic","")).begins_with("che_"):
		var despair := smoothstep(2.0,2.4,turn)*(1.0-smoothstep(3.55,4,turn))
		other._hl.position = other._hl.position.lerp(Vector3(-0.435,1.55,0.537),despair)
		_look(other,0.17*sin(8*c.t)*despair,0.24*despair)
	else:
		_look(other,0.0,0.09*active,0.0)

func tick(dt: float) -> void:
	if G.paused: return
	if _sat or G.mostrador.outing.get(n.id)=="banco_chelo": _bench()
	if _sat: _sit()
	if not _available() or n.state not in ["idle","walk","busy"] or G.paseos._wanted(n):
		_clear_pose()
		if _line!="" and n.is_barking() and n._label.text==_line: n.tick_bark(30)
		_line = ""
		_mode = ""
		return
	if n.state=="busy":
		for c in G.paseos._talks:
			if c.a==n or c.b==n:
				if _mode!="": _clear_pose()
				_mode = ""
				_exchange(c)
				return
		_clear_pose()
		return
	var outside: bool = G.paseos.out(n)
	var place: String = G.mostrador.outing.get(n.id,"")
	if outside and (place in ["volver",""] or not G.mostrador._arrived.has(n.id) or (place=="fruteros" and n.still)):
		_clear_pose()
		return
	var mode := "puesto" if not outside else ("banco" if _sat else ("bar" if place=="bar" else "paseo"))
	if mode!=_mode:
		_clear_pose()
		_mode = mode
		_t = 0.0
	_t += dt
	_posed = n
	var turn := _watch_street()
	var lift := 0.0
	var weigh := 0.0
	if mode=="puesto":
		var u := fmod(_t,10.5)
		lift = smoothstep(0.15,0.85,u)*(1-smoothstep(4.35,5.1,u))
		weigh = lift*(0.5+0.5*sin(5.5*u))
		n._hr.position = n._hr.position.lerp(Vector3(0.36,0.56+0.086*weigh,0.59),lift)
		n._hl.position = n._hl.position.lerp(Vector3(-0.2,0.69,0.47),lift)
		_fruit(n,n._hr.position,lift)
		turn = lerpf(turn,0.31,lift)
	var peek := (1-lift)*smoothstep(0.13,0.78,absf(turn))
	if not n.walker:
		n._hl.position = n._hl.position.lerp(Vector3(-0.51,1.16,0.21),peek)
	_look(n,turn,0.24*lift+0.045*weigh,-0.16*turn)
	if G.time>=_quiet and _t>1.3 and n.p.distance_squared_to(G.player.p)<100 and not n.is_barking():
		for c in G.paseos._talks:
			if n.p.distance_squared_to(c.a.p)<49: return
		_say(mode)
