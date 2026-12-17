extends RefCounted
## Only active while the player is in the open-air set. The regulars have
## their own controllers. These are additional patrons and one town guest.
const Food := preload("res://scripts/chiringuito.gd")
const Parts := preload("res://scripts/parts.gd")
const NAMES := ["maruja","paca","josefa","alberto","chiki","eusebio"]
const GUEST := Vector2(-25.08,-18.48)
# Seating is matched to the terrace chairs. Keep the boy, both windows, shower
# gates, ladders, Julito's path and the children's running track clear.
const PLACES := [
	["table",Vector2(-23.66,-17.64),"adult_f",2],
	["table",Vector2(-23.66,-20.51),"old_m",4],
	["grass",Vector2(23.05,2.52),"adult_m",0],
	["float",Vector2(51.96,-13.7),"kid",0],
	["walk",Vector2(-18.86,-20.5),"adult_f",1],
	["table",Vector2(-23.66,-15.56),"adult_m",3],
	["grass",Vector2(35.14,19.82),"adult_f",1],
	["float",Vector2(6.6,-4.75),"adult_f",1],
	["walk",Vector2(-6.5,31.16),"kid",0],
	["table",Vector2(-23.66,-7.52),"old_f",1],
	["grass",Vector2(26.55,26.45),"old_m",2],
	["float",Vector2(-4.2,17.2),"kid",2]]
const COLORS := [0x16a8a6,0xf16a4d,0x697ada,0xffbb33,0xe2759c]
var G
var pool
var patrons := {}
var active := {}
var playing := []
var guest
var _resume := {}
var _check := 0.0
var _clock := 0.0
var _next_guest := 0.0
var _last_guest := ""

func begin(game,site) -> void:
	G = game
	pool = site
	_next_guest = 0
	_sync(true)

func finish() -> void:
	_release()
	for i in active.keys():
		_hide(i)
	G = null
	pool = null

func _spot(q: Vector2) -> Vector2:
	return pool.spot(q.x,q.y)

func _rain() -> bool:
	return G.raining or G.rain>0.25

func wanted() -> Array:
	if not pool.taquilla.bathing(G):
		return []
	var h: float = G.clock
	var weekend: bool = G.weekday>=5
	var meal: bool = pool.taquilla.night(G) or (h>=13.5 and h<15.5) or (h>=16.5 and h<18.75)
	if _rain():
		return [0,1,5] if meal else [0,1]
	var ids := [0,2,3]
	if h>=13.0:
		ids.append_array([1,4,7])
	if meal:
		ids.append_array([5,6,9])
	if weekend:
		ids.append_array([8,10,11])
	if G.verano!=null and G.verano.available() and G.verano.step("rey_bomba") in [4,5]:
		ids.erase(7)
		ids.erase(11)
	if h>=pool.taquilla.hours(G.weekday).y-0.75:
		ids = [0,4]
	return ids.slice(0,6) if Settings.lean() else ids

func _seen(at: Vector2) -> bool:
	if G.dev_blind:
		return false
	var eye := Vector3(at.x,pool.level+1.0,at.y)
	return G.player.p.distance_to(at)<3.0 or G.cam.is_position_in_frustum(eye)

func _talking(n) -> bool:
	return (G.dlg!=null and G.dlg.get("from")==n) or (G._ask!=null and G._ask.get("from")==n)

func _free(n) -> bool:
	if not is_instance_valid(n) or n.id not in NAMES or n.state not in ["idle","walk"] or n.away or n.pending_look:
		return false
	if n==G.target_npc or G.rondas.wanted(n) or G.paseos._wanted(n) or G.paseos.out(n) or G.paseos.corrillo_with(n):
		return false
	if G.rondas.at_centre(n) or G.rondas._visitor==n.id or G.rondas._at.get(n.id,{}).get("walk",false):
		return false
	if G.eventos!=null and (G.eventos.calls(n.id) or G.eventos.guest_at(n.id) or G.eventos.keeper_at(n.id)):
		return false
	if G.motin!=null and G.motin.has(n):
		return false
	return n.aparte==null and not _talking(n) and not G.rondas.cementerio(n.id)

func _invite() -> void:
	var start := posmod(int(G.day_n)+int(G.clock/2.0),NAMES.size())
	# Offer a returning neighbour the spot only if everyone else is busy.
	for i in NAMES.size()+1:
		var id: String = NAMES[(start+i)%NAMES.size()] if i<NAMES.size() else _last_guest
		if id.is_empty() or (id==_last_guest and i<NAMES.size()):
			continue
		var n = G.named.get(id)
		if not _free(n) or G.sees(n.p):
			continue
		if not G.rondas.base.has(n.id):
			G.rondas.base[n.id] = [n.home,n.still]
		guest = n
		_last_guest = n.id
		_resume = {"p":n.p,"h":n.h,"home":n.home,"still":n.still,"walker":n.walker,"beat":n.beat,
			"speed":n.wspeed,"path":n.wpts,"wi":n.wi,"wa":n.wa,"wb":n.wb,"state":n.state,"goal":n.tgt}
		G.paseos.untether(n)
		G.paseos.settle(n)
		n.set_meta("pool_guest",true)
		n.state = "idle"
		n.still = true
		n.home = _spot(GUEST)
		n.p = n.home
		n.h = pool.in_h-0.4
		n.sync()
		n.reset_physics_interpolation()
		_next_guest = G.time+105
		return

func _release() -> void:
	if not is_instance_valid(guest):
		guest = null
		return
	var n = guest
	guest = null
	n.remove_meta("pool_guest")
	# A cutscene or an event may already have taken over this actor.
	if pool.contains(n.p) and n.home.distance_to(_spot(GUEST))<0.2 and not n.away:
		if n.state in ["down","fly"]:
			n.on_feet()
		n.p = _resume.p
		n.home = _resume.home
		n.h = _resume.h
		n.still = _resume.still
		n.walker = _resume.walker
		n.beat = _resume.beat
		n.wspeed = _resume.speed
		n.wpts = _resume.path
		n.wi = _resume.wi
		n.wa = _resume.wa
		n.wb = _resume.wb
		n.state = _resume.state
		n.tgt = _resume.goal
		n.sync()
		n.reset_physics_interpolation()
	_resume.clear()

func reserved(q: Vector2) -> bool:
	for i in [2,6,10]:
		if active.has(i):
			var d: Vector2 = (q-PLACES[i][1]).abs()
			if d.x<2.6 and d.y<1.38:
				return true
	return false

func quiet_terrace() -> void:
	# A nearby aside in a large 3D label can obscure the menu.
	if guest!=null:
		guest.tick_bark(30)
	for v in active.values():
		if v.npc.p.distance_to(_spot(GUEST))<14:
			v.npc.tick_bark(30)

# Use the actual terrace / lawn extras in the games. Their usual places and
# props are vacant until the round ends, including on a change of weather.
func borrow(ids: Array) -> Array:
	var actors := []
	for i in ids:
		if active.has(i):
			_hide(i)
		if not patrons.has(i):
			_make(i,_spot(PLACES[i][1]))
		var v: Dictionary = patrons[i]
		v.props.visible = false
		var n = v.npc
		n.away = false
		n.visible = true
		n.still = true
		n.aparte = null
		n.state = "busy"
		_upright(n)
		playing.append(i)
		actors.append(n)
	return actors

func _upright(n) -> void:
	n.y = 0
	n.inner.transform = Transform3D.IDENTITY
	n.neck.transform = Transform3D.IDENTITY
	n.set_blink(0)
	n.anim(false,0,0)
	n.sync()

func give_back() -> void:
	for i in playing:
		_upright(patrons[i].npc)
		_hide(i)
	playing.clear()
	_check = 0

func _sync(first := false) -> void:
	var ids := wanted()
	var want_guest: bool = G.paseos.on and not ids.is_empty() and G.clock>=13 and not G.coop
	if guest!=null and not _talking(guest):
		if not _free(guest) or not pool.contains(guest.p) or ((not want_guest or G.time>=_next_guest) and not _seen(guest.p)):
			_release()
			_next_guest = G.time+12.0
	if want_guest and guest==null and G.time>=_next_guest and (first or not _seen(_spot(GUEST))):
		_invite()
	for i in active.keys():
		var n = patrons[i].npc
		if not ids.has(i) and not _talking(n) and not _seen(n.p):
			_hide(i)
	for i in ids:
		if active.has(i) or i in playing:
			continue
		var q: Vector2 = PLACES[i][1]
		var at := _spot(q)
		if (not first and _seen(at)) or at.distance_to(G.player.p)<1.55:
			continue
		if pool.bath.towel!=null and pool.bath.towel.global_position.distance_to(Vector3(at.x,pool.level,at.y))<3:
			continue
		_show(i,at)
		if not first:
			break  # stagger arrivals as time and weather change

func _show(i: int,at: Vector2) -> void:
	if not patrons.has(i):
		_make(i,at)
	var v: Dictionary = patrons[i]
	var n = v.npc
	v.step = 0.0
	n.away = false
	n.visible = true
	n.state = "busy"
	n.still = true
	n.aparte = null
	n.home = at
	n.p = at
	n.h = pool.out_h
	n.anim(false,0,0)
	v.props.visible = true
	active[i] = v
	_pose(i,v,0)
	n.reset_physics_interpolation()

func _hide(i: int) -> void:
	var v: Dictionary = patrons[i]
	var n = v.npc
	n.away = true
	n.visible = false
	n.tick_bark(30.0)
	v.props.visible = false
	active.erase(i)

func _make(i: int,at: Vector2) -> void:
	var row: Array = PLACES[i]
	var lk: Dictionary = G._neighbour_look(row[2])
	lk["voice_i"] = G.NEIGHBOUR_VOICES.find(row[2])
	for key in ["carro","panuelo","toquilla","mandil","pendant","smoke"]:
		lk.erase(key)
	lk.merge({"top":0,"shirt":COLORS[(i+int(i>=5))%5],"shoe_type":3,"hat":"","bottom":0},true)
	var n = G.spawn_neighbour(at,true,lk)
	n.lines_key = "pool_"+row[0]
	var props := Node3D.new()
	pool.add_child(props)
	var q: Vector2 = row[1]
	props.position = Vector3(q.x,0,q.y)
	var v := {"npc":n,"props":props,"step":0.0}
	patrons[i] = v
	if row[0]=="table":
		var food := Food.model(row[3])
		props.add_child(food)
		food.position = Vector3(0,0.84,-0.68 if i in [1,5] else 0.68)
	elif row[0]=="grass":
		props.add_child(Parts.part("box",COLORS[(i+2)%5],Vector3(0,0.019,0),Vector3(2.46,0.03,1.14)))
		for side in [-1,1]:
			props.add_child(Parts.part("box",0xfff9df,Vector3(side*0.99,0.038,0),Vector3(0.126,0.012,1.14)))
	elif row[0]=="float":
		var col: int = [0xffc326,0x38c6c0,0xff8ea8][row[3]]
		props.add_child(Parts.part("ring",col,Vector3.ZERO,Vector3(0.89,0.98,0.89)))
		for k in 6:
			var a := k*PI/3
			var patch := Parts.part("ball",0xfff5e1,Vector3(0.745*cos(a),0,0.745*sin(a)),Vector3(0.153,0.168,0.09))
			patch.rotation.y = -a
			props.add_child(patch)
		if row[2]=="kid":
			props.add_child(Parts.part("ball",col,Vector3(0,0.22,0.75),Vector3(0.144,0.245,0.136)))
			props.add_child(Parts.part("ball",col,Vector3(0,0.45,0.76),Vector3.ONE*0.226))
			props.add_child(Parts.part("ball",0xff7822,Vector3(0,0.41,0.958),Vector3(0.14,0.066,0.116)))
			for s in [-1,1]:
				props.add_child(Parts.part("ball",0x33231c,Vector3(s*0.135,0.488,0.934),Vector3.ONE*0.034))
	elif row[0]=="walk":
		var food := Food.model(row[3])
		n.inner.add_child(food)
		food.position = Vector3(0.43,0.72,0.36)
	Parts.merge_under(props,[],true)

func tick(dt: float) -> void:
	if G.paused or G.menu.visible or G.in_cutscene() or G.phase not in ["free","play","talking"]:
		return
	_clock += dt
	_check -= dt
	if _check<=0 and G.dlg==null and G._ask==null:
		_check = 1.0
		_sync()
	for i in active:
		var v: Dictionary = active[i]
		var n = v.npc
		if n.state in ["down","fly"] or not n.visible:
			continue
		n.state = "busy"
		_pose(i,v,dt)

func _pose(i: int,v: Dictionary,dt: float) -> void:
	var n = v.npc
	var row: Array = PLACES[i]
	var q: Vector2 = row[1]
	var t := _clock+i
	var chatting := _talking(n)
	match row[0]:
		"table":
			n.h = pool.in_h+(PI/2 if i in [1,5] else -PI/2)
			n.p = _spot(q+Vector2(0,-0.17 if i in [1,5] else 0.17))
			n.y = 0.52-0.25*n.size
			n.anim(false,dt,0)
			for foot in [n._fl,n._fr]:
				foot.position = Vector3(signf(foot.position.x)*0.17,0.12,0.39)
				foot.rotation.x = -0.25
			n.box_hands(Vector3(-0.3,0.64,0.4),Vector3(0.32,0.64+0.055*sin(t*2),0.38))
		"grass":
			n.h = pool.in_h
			n.p = _spot(q+Vector2(0.65,0))
			n.inner.rotation.x = -PI/2
			n.inner.position.y = 0.52+0.014*sin(t*2.7)
			n.set_blink(0.0 if chatting else 1.0)
		"walk":
			var axis := Vector2.DOWN if i==4 else Vector2.RIGHT
			var speed := 1.08 if i==4 else 1.45
			if not chatting and n.p.distance_squared_to(G.player.p)>1.4:
				v.step = fposmod(v.step+dt*speed,20.0)
			n.p = _spot(q+axis*(10.0-absf(v.step-10.0)))
			if not chatting:
				n.h = pool.in_h+(-PI/2 if i==4 else 0.0)+(PI if v.step>10.0 else 0.0)
			n.anim(not chatting,dt,speed)
			n._hr.position = Vector3(0.45,0.72,0.31)
		"float":
			var pos := q+Vector2(0.34*sin(t*0.71),0.57*cos(t*0.53))
			n.p = _spot(pos)
			n.h = pool.out_h+0.48*sin(t*0.51)
			var bob := sin(2.17*t)*0.027
			var child: bool = row[2]=="kid"
			n.y = (0.72 if child else 0.61)+bob-1.29*n.size
			n.anim(false,dt,0)
			n.box_hands(Vector3(-0.56,0.88,0.19),Vector3(0.56,0.88,0.19))
			v.props.position = Vector3(pos.x,0.168+bob,pos.y)
			v.props.rotation = Vector3(0.031*sin(t),n.h-pool.rotation.y+(0.85 if child else 0.0),0.029*cos(t))
	n.sync()
