extends Node
## Residents keep their real identities. Extras and water props belong to
## the isolated indoor set and only animate while the player is visiting.
const Parts := preload("res://scripts/parts.gd")
const IDS := ["toni_pato","felisa_tesorera"]
const STREET := [
	{"skin":0xd79060,"hair":0x4b3225,"hair_style":10,"brows":1,"face":5,"build":1.32,
		"shirt":0x4080ae,"top":5,"shoe_type":1,"shoes":0x664737},
	{"skin":0xffc7a6,"hair":0xdad7d0,"hair_style":1,"glasses":1,"lashes":1,"eyes":2,
		"shirt":0x8255a0,"top":7,"shoes":0x483958,"pendant":4,"build":1.08}]
# A negative lane means a member of the water aerobics group.
const LANES := [2,-1,-1,4,-1,1,-1]
const CLASS := {1:Vector2(41.6,15.38),2:Vector2(39.1,17.92),4:Vector2(44.1,17.92),6:Vector2(41.6,19.87)}
const VOICES := ["adult_m","old_f","old_f","adult_m","adult_f","adult_f","old_m"]
const COLOURS := [0xff8327,0xd64680,0x7655bd,0x208fa8,0x20b191,0xf25647,0x3764ba]
const TURNS := [8.8,0.0,0.0,18.3,0.0,4.8,0.0]
var G
var pool
var people := {}
var active := {}
var _check := 0.0
var _clock := 0.0
var _in_room := false

func setup(game) -> void:
	G = game
	name = "Natacion"
	process_priority = 113
	pool = G.world.climatizada.dentro
	pool.swimmers = self
	for i in IDS.size():
		var n = G._add_npc(IDS[i],STREET[i].duplicate(),VOICES[i],pool.out_spawn,-6.0-i*3.0)
		_register(i,n)

func _register(i: int,n) -> void:
	people[i] = {"n":n,"home":n.home,"inside":false,"dressed":false,"gear":[],
		"distance":TURNS[i],"sign":-1 if i==3 else 1,"rest":0.0,"laps":0,
		"voice":i*2.0+4.0,"line":0,"stroke":0.0,"offset":0.0,"pace":0.0}

func _hours() -> bool:
	return G.clock>=10 and G.clock<pool.closing(G.weekday)

func count_wanted() -> int:
	if not _hours():
		return 0
	if G.clock>=pool.closing(G.weekday)-0.5:
		return 2
	var busy: bool = G.weekday>=5 or G.clock<12.5 or (G.clock>=17 and G.clock<20.5)
	var count := 7 if busy else (3 if G.clock>=14 and G.clock<16 else 5)
	return mini(4,count) if Settings.lean() else count

func _at(i: int,m: Dictionary) -> Vector2:
	if LANES[i]<0:
		return CLASS[i]+Vector2(m.offset,0)
	var r: Rect2 = pool.LAP
	return r.position+Vector2(0.94+m.distance,(LANES[i]+0.5)*pool.LANE+m.offset)

func _world(q: Vector2) -> Vector2:
	return pool.spot(q.x,q.y)

func _seen(q: Vector2) -> bool:
	if G.dev_blind:
		return false
	var p := _world(q)
	return p.distance_to(G.player.p)<3 or G.cam.is_position_in_frustum(Vector3(p.x,pool.level+0.7,p.y))

func _schedule(i: int,on: bool) -> void:
	var m: Dictionary = people[i]
	var n = m.n
	if n.away or n.state in ["fly","down"] or G.paseos.corrillo_with(n) or G.rondas.at_centre(n) or n.has_meta("pool_guest"):
		return
	if m.inside!=on:
		if on and (n.state not in ["idle","walk"] or G.sees(n.p) or G.rondas.wanted(n) or n==G.target_npc):
			return
		if not on and G.sees(m.home):
			return
		if not on:
			_hide(i)
		G.paseos.untether(n)
		G.paseos.settle(n)
		n.tick_bark(30)
		m.inside = on
		n.aparte = null
		n.still = on
		n.state = "busy" if on else "idle"
		n.home = _world(_at(i,m)) if on else m.home
		n.p = n.home
		n.lines_key = ("agua_" if on else "")+IDS[i]
		n.set_meta("natacion",true if on else null)
		if not on:
			if m.dressed:
				n.set_look(n.look_data)
				n.FigureLight.dress(n.inner)
				m.dressed = false
			if n._label!=null:
				n._label.position.y = 2.5*n.size
				n._label.pixel_size = 0.011
				n._label.width = 420
			n.anim(false,0,0)
		n.sync()
		n.reset_physics_interpolation()
		if G.near_npc==n:
			G.near_npc = null
	if not on and not n.walker and n.state in ["idle","walk"] and G.paseos.on:
		G.paseos.stroll(n,m.home,450.0)

func sync(first := false) -> void:
	if G.rondas==null or G.indoors_busy() or G.in_cutscene() or G.menu.visible:
		return
	var count := count_wanted()
	for i in IDS.size():
		_schedule(i,count>0)
	if not _in_room:
		return
	for i in active.keys():
		if i>=count and (i<2 or not _seen(_at(i,people[i]))):
			_hide(i)
	for i in count:
		if active.has(i) or (i<2 and not people[i].inside):
			continue
		var point := _at(i,people.get(i,{"distance":TURNS[i],"offset":0.0}))
		if not first and i>=2 and _seen(point):
			continue
		if not people.has(i):
			var look: Dictionary = G._neighbour_look(VOICES[i])
			look.voice_i = G.NEIGHBOUR_VOICES.find(VOICES[i])
			for key in ["carro","panuelo","toquilla","pendant","mandil","smoke"]:
				look.erase(key)
			var n = G.spawn_neighbour(_world(point),true,look)
			n.lines_key = "agua_grupo" if LANES[i]<0 else "agua_calles"
			_register(i,n)
		_show(i)
		if not first and i>=2:
			break

func visit(on: bool) -> void:
	_in_room = on
	_check = 0
	if on:
		sync(true)
	else:
		for i in active.keys():
			_hide(i)

func _show(i: int) -> void:
	var m: Dictionary = people[i]
	var n = m.n
	if not m.dressed:
		_dress(i,n)
		m.dressed = true
	n.away = false
	n.visible = true
	n.still = true
	n.state = "busy"
	n.set_meta("natacion",true)
	n.p = _world(_at(i,m))
	n.home = n.p
	n.anim(false,0,0,false)
	active[i] = m
	if LANES[i]>=0:
		var ripple := Parts.part("ring_thin",0x87e1f4,Vector3.ZERO,Vector3.ONE)
		ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ripple.layers = 1<<10
		pool.add_child(ripple)
		m.gear.append(ripple)
	if i==1:
		for side in 2:
			m.gear.append(_dumbbell())
	_pose(i,m,0)
	n.reset_physics_interpolation()

func _hide(i: int) -> void:
	if not active.has(i):
		return
	var m: Dictionary = active[i]
	var n = m.n
	for item in m.gear:
		item.hide()
		item.queue_free()
	m.gear.clear()
	n.tick_bark(30)
	if i>=2:
		n.away = true
		n.visible = false
	if G.near_npc==n:
		G.near_npc = null
	active.erase(i)

func _dress(i: int,n) -> void:
	var suit: Dictionary = n.look_data.duplicate(true)
	suit.merge({"top":0,"bottom":0,"shirt":COLOURS[i],"hair":null,"hat":"","shoe_type":n.BAREFOOT,
		"glasses":1 if i==1 else 0,"pendant":0,"earrings":0},true)
	for k in ["toquilla","panuelo","mandil","carro","kerchief","careta","barba3"]:
		suit.erase(k)
	n.set_look(suit)
	n._band(0x244069,0.36,0.226,0.016)
	n._band(0xfff9df,0.78,0.052,0.012)
	var cap: int = COLOURS[i]
	n.neck.add_child(Parts.part("dome",cap,Vector3(0,1.56,0),Vector3(0.505,0.369,0.51)))
	n.neck.add_child(Parts.part("cyl",cap,Vector3(0,1.56,0),Vector3(0.506,0.06,0.512)))
	if i==0:
		# Flat mirrored racing lenses and a flexible nose bridge.
		n._acc("cyl",0x193354,Vector3(0,1.411,0),Vector3(0.512,0.041,0.513))
		n._acc("box",0x1d3d5a,Vector3(0,1.42,0.516),Vector3(0.14,0.033,0.036))
		for s in [-1,1]:
			var x: float = s*0.172
			n._acc("ball",0x152947,Vector3(x,1.411,0.482),Vector3(0.164,0.124,0.078)).rotation.y = s*0.26
			var lens = n._acc("ball",0x1daadd,Vector3(x,1.411,0.524),Vector3(0.139,0.098,0.051))
			lens.name = "LenteIzq" if s<0 else "LenteDer"
			lens.rotation.y = s*0.26
			n._acc("ball",0xbff5ff,Vector3(x-0.037,1.448,0.573+s*0.012),Vector3(0.052,0.018,0.011)).rotation.z = 0.34
	if i==1:
		for j in 6:
			var a := j*TAU/6
			n.neck.add_child(Parts.part("ball",0xfffae7,Vector3(0.26+0.079*cos(a),1.724+0.074*sin(a),0.351-0.058*cos(a)-0.045*sin(a)),Vector3.ONE*0.058))
		n.neck.add_child(Parts.part("ball",0xffc638,Vector3(0.28,1.75,0.385),Vector3.ONE*0.068))
	n.FigureLight.dress(n.inner)

func _dumbbell() -> Node3D:
	var root := Node3D.new()
	pool.add_child(root)
	for entry in [[0,0.04,0.57,0xfffcdd],[-1,0.136,0.13,0x28cfc0],[1,0.136,0.13,0x28cfc0]]:
		var disk := Parts.part("cyl",entry[3],Vector3(entry[0]*0.236,0,0),Vector3(entry[1],entry[2],entry[1]))
		disk.layers = 1<<10
		disk.rotation.z = PI/2
		root.add_child(disk)
	return root

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.world==null or G.phase not in ["free","play","talking"]:
		return
	_check -= dt
	if _check<=0:
		sync()
		_check = 0.75
	if not _in_room or G.inside_of!=pool or G.map_open or G.in_cutscene() or G.inventario.open:
		return
	if pool.bath._at().x<16:
		return
	step(minf(dt,0.1) if not G.indoors_busy() else 0.0)

func step(dt: float) -> void:
	_clock += dt
	for i in active:
		var m: Dictionary = active[i]
		if m.n.state in ["down","fly"]:
			for item in m.gear:
				item.hide()
			continue
		m.n.state = "busy"
		_pose(i,m,dt)
		if i<2 and dt>0 and G.player.p.distance_to(m.n.p)<8.5:
			_quip(i,m,dt)

func _quip(i: int,m: Dictionary,dt: float) -> void:
	m.voice -= dt
	if m.voice>0 or m.n.is_barking() or (i==0 and m.rest<=0):
		return
	var lines: Array = Loc.t("gritos_"+IDS[i])
	m.n.bark(lines[m.line%lines.size()],3.45)
	m.n._label.width = 550
	m.n._label.pixel_size = 0.0065
	m.n._label.position.y = 1.94 if i==0 else 2.3
	m.voice = 13.0
	m.line += 1

func _pose(i: int,m: Dictionary,dt: float) -> void:
	var n = m.n
	var q := _at(i,m)
	var delta: Vector2 = pool.bath._at()-q
	if LANES[i]>=0:
		_lap(i,m,dt,delta)
		pool.bath.swimmer_pose(n,1,0.038,m.pace,m.stroke,0)
		q = _at(i,m)
		n.p = _world(q)
		n.sync()
		var ripple = m.gear[0]
		ripple.visible = true
		ripple.position = Vector3(q.x-0.45*m.sign*m.pace,pool.bath.SURFACE+0.006,q.y)
		ripple.scale = Vector3(0.62+0.55*m.pace,0.08,0.55+0.061*sin(m.stroke))
	else:
		_class(i,m,dt,delta)

func _lap(i: int,m: Dictionary,dt: float,delta: Vector2) -> void:
	var span: float = pool.LAP.size.x-1.88
	var speed := 2.32 if i==0 else (1.32 if i==3 else 1.58)
	# Compare with the fixed lane centre. Reconstructing it from the bobbing
	# swimmer's offset can reverse the chosen side on each frame.
	var pass_by := 0.0
	var across: float = pool.bath._at().y-(pool.LAP.position.y+(LANES[i]+0.5)*pool.LANE)
	if pool.bath.basin==0 and absf(delta.x)<3.0 and absf(across)<1.17:
		pass_by = 0.59 if across<0 else -0.59
	m.offset = move_toward(m.offset,pass_by,dt*1.35)
	var blocked: bool = pass_by!=0 and absf(delta.x)<1.18 and absf(delta.y)<0.88 and delta.x*m.sign>0 and pool.bath._depth<0.7
	if m.rest>0:
		m.rest = maxf(0,m.rest-dt)
		if m.rest==0:
			m.sign *= -1
	elif not blocked:
		m.distance = clampf(m.distance+m.sign*dt*speed,0,span)
		if m.distance>=span or m.distance<=0:
			m.rest = 4.2 if i==0 else 2.25
			m.laps += 1
	m.pace = move_toward(m.pace,0.0 if blocked or m.rest>0 else 1.0,dt*3.4)
	m.stroke += dt*lerpf(1.7,9.3 if i==0 else 6.1,m.pace)
	m.n.h = pool.rotation.y+m.sign*PI/2
	if m.rest>0 and delta.length()<3.2:
		m.n.h = pool.rotation.y+delta.angle_to(Vector2.DOWN)

func _class(i: int,m: Dictionary,dt: float,delta: Vector2) -> void:
	var n = m.n
	var aside := 0.0
	var across: float = pool.bath._at().x-CLASS[i].x
	if pool.bath.basin==1 and absf(delta.y)<1.55 and absf(across)<1.1:
		aside = 1.04 if across<0 else -1.04
	m.offset = move_toward(m.offset,aside,dt*2.15)
	var phase := _clock*3.55-i*0.11
	var raised := 0.5-0.5*cos(phase)
	var wide := int(phase/TAU)%4>=2
	n.h = pool.rotation.y+PI
	n.p = _world(_at(i,m))
	n.sync()
	n.inner.position = Vector3(0,-0.58+0.14*raised,0)
	n.inner.rotation = Vector3(0,0,0.075*sin(phase))
	n.neck.rotation.z = -n.inner.rotation.z
	for k in 2:
		var s := -1.0 if k==0 else 1.0
		var hand = n._hl if k==0 else n._hr
		var amount := (0.5+s*0.5*sin(phase)) if wide else raised
		hand.position = Vector3(s*(0.66+0.22*sin(PI*amount)),0.68+0.96*amount,0.34)
		if i==1:
			m.gear[k].visible = true
			m.gear[k].global_transform = Transform3D(n.global_basis*Basis(Vector3.UP,s*1.1),hand.global_position)
