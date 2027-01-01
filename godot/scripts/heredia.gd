extends Node
## Six neighbours, one family. They keep the same NPC and trust record when
## moving between their street walk and their patch of grass by the big pool.
const Parts := preload("res://scripts/parts.gd")
const IDS := ["sinai_padre","mariajo","sinai_hijo","miriam","abraham","victoria_heredia"]
const VOICES := ["adult_m","adult_f","kid","kid","kid","adult_f"]
const LOOKS := [
	{"shirt":0x27898f,"top":4,"hair_style":3,"hair":0x443329,"build":1.32,"brows":1,"face":4,"shoes":0x243b51},
	{"shirt":0xda4f41,"top":5,"hair_style":11,"hair":0x4d3023,"earrings":2,"build":1.07,"brows":3,"shoes":0xf0bc53},
	{"shirt":0xffb629,"top":0,"hair_style":3,"hair":0x382a23,"hat":"beisbol_atras","hat_color":0x277e87,"scale":0.65,"shoes":0xf6f1dc},
	{"shirt":0xd44b81,"top":4,"hair_style":25,"nina":true,"hair":0x573321,"scale":0.68,"shoes":0xffcc48},
	{"shirt":0x5368bf,"top":0,"hair_style":6,"hair":0x3e2e24,"scale":0.81,"glasses":1,"shoes":0x272d43},
	{"shirt":0x8c65be,"top":0,"hair_style":2,"hair":0x743f2a,"scale":0.96,"glasses":4,"earrings":1,"shoes":0xf7e6ec}]
const CENTRE := Vector2(28.6,14.4)
const SPOTS := [Vector2(-0.88,0.65),Vector2(0.38,-0.83),Vector2(-2.54,0),Vector2(2.54,0),Vector2(0.15,-3.18),Vector2(-0.9,3.37)]
var G
var people := []
var street := []
var pool
var visiting := false
var _next := 0.0
var _elapsed := 0.0
var _lap := 0.0
# Julito's interruption leaves the rest of the family in their normal poses.
var guard_call := false
var wave := 0.0
var son_wait := 0.0
var look_up := 0.0
var _lag := 0.0
var _line := 0
var _speech := 4.0
var _console: Node3D
var _kit: Node3D
var _z: Label3D

func setup(game) -> void:
	G = game
	name = "Heredia"
	process_priority = 110
	for i in IDS.size():
		var look: Dictionary = LOOKS[i].duplicate()
		look.skin = 0xd69565 if i in [0,2,4] else 0xe7ab78
		var n = G._add_npc(IDS[i],look,VOICES[i],Vector2(-43,-1221),i*2.15-4.9)
		people.append(n)
		street.append(n.home)
	_next = 0.0

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.world==null or G.world.piscina_verano==null:
		return
	pool = G.world.piscina_verano.dentro
	if pool==null or not G.phase in ["play","free","talking","selfshot"]:
		return
	_next -= dt
	if _next<=0:
		_next = 0.55
		_schedule()
	if not visiting or not pool.shown:
		return
	if _kit==null:
		_make_kit()
	if not _kit.visible:
		_kit.visible = true
		_console.visible = true
	_elapsed += dt
	var talking: bool = G.dlg!=null or G.phase=="talking"
	if not talking:
		_lap = fposmod(_lap+dt*1.52,TAU*6.0)
		wave = maxf(0,wave-dt)
		look_up = maxf(0,look_up-dt)
		_lag = _lag+dt*1.52 if son_wait>0 else move_toward(_lag,0,dt*0.52)
		son_wait = maxf(0,son_wait-dt)
	for i in people.size():
		var n = people[i]
		if n.state in ["down","fly"]:
			continue
		if n.state!="busy":
			_move(n,i)
		if i in [2,3]:
			_run(n,i,dt,talking)
		else:
			_rest(n,i,dt)
		n.sync()
	_shout(dt,talking)

func _schedule() -> void:
	# Golismeo keeps the door open, but the family still goes home at night.
	var want: bool = pool.taquilla.bathing(G)
	if G.dlg!=null or G.in_cutscene() or not G.phase in ["play","free"]:
		return
	if visiting!=want:
		if people.any(func(n): return n.state in ["down","fly"] or G.paseos.corrillo_with(n)):
			return
		# Never take somebody away mid-conversation or off the pavement in view.
		if want and people.any(func(n): return not n.away and G.sees(n.p)):
			return
		if not want and street.any(func(pt): return G.sees(pt)):
			return
		visiting = want
		for i in people.size():
			_move(people[i],i)
		if _kit!=null:
			_kit.visible = visiting and pool.shown
			_console.visible = _kit.visible
			_z.visible = false
		_speech = 4.0
	if not visiting:
		for i in people.size():
			var n = people[i]
			if n.state in ["down","fly","busy"]:
				continue
			var home: bool = n.is_minor() and G.ninos!=null and not G.ninos.street_time()
			if n.away!=home and not G.sees(n.p):
				n.away = home
				n.visible = not home
			if not home and not n.walker and not n.away and G.paseos.on:
				# The adjacent road segment alone is over 280 m long.
				G.paseos.stroll(n,street[i],450.0)

func _move(n,i: int) -> void:
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.aparte = null
	n.away = false
	n.still = visiting
	n.state = "busy" if visiting else "idle"
	if visiting:
		n.set_meta("heredia_pool",true)
	else:
		n.remove_meta("heredia_pool")
	if n.is_barking():
		n.tick_bark(30.0)
	n.lines_key = ("piscina_" if visiting else "")+IDS[i]
	n.h = pool.out_h
	n.inner.rotation = Vector3.ZERO
	n.inner.position = Vector3.ZERO
	n.neck.transform = Transform3D.IDENTITY
	n.set_blink(0.0)
	n.anim(false,0.0,0.0)
	n.home = _at(SPOTS[i]) if visiting else street[i]
	n.p = n.home
	n.sync()
	n.reset_physics_interpolation()
	if G.near_npc==n:
		G.near_npc = null

func _at(offset: Vector2) -> Vector2:
	return pool.spot(CENTRE.x+offset.x,CENTRE.y+offset.y)

func _run(n,i: int,dt: float,talking: bool) -> void:
	var lap := fposmod(_lap-_lag,TAU*6.0) if i==2 else _lap
	var turn := lap if lap<TAU*3.0 else TAU*6.0-lap
	var angle := turn+(PI if i==2 else 0.0)
	var pos := _at(Vector2(2.54*cos(angle),2.16*sin(angle)))
	var ahead := _at(Vector2(2.54*cos(angle+0.04),2.16*sin(angle+0.04)))
	var dir := pos.direction_to(ahead)*(1.0 if lap<TAU*3.0 else -1.0)
	n.p = pos
	if not talking:
		n.h = atan2(dir.x,dir.y)
	var moving := not talking and not (i==2 and son_wait>0)
	n.anim(moving,dt,3.8 if moving else 0.0)
	if i==3 and wave>0:
		n._hr.position = Vector3(0.52,1.27+0.12*sin(14*wave),0.28)

func _rest(n,i: int,dt: float) -> void:
	var t := _elapsed
	if absf(n.global_position.y-pool.level)>0.02:
		n.p = n.home
	n.h = pool.out_h
	if i==0 or i==5:
		n.inner.rotation.x = -PI/2
		n.inner.position.y = 0.48+0.013*sin(t*2.4+i)
		n.neck.rotation.y = 0.27*sin(t*0.49) if i==0 else -0.21
		n.set_blink(1.0)
		if i==0:
			n._hr.position = Vector3(0.23,1.71,0.48)
			_z.visible = fmod(t,3.0)<2.35
			_z.position = Vector3(0,1.01+fmod(t,3.0)*0.22,-1.34)
		return
	n.anim(false,dt,0.0)
	n.inner.position.y = -0.18
	n.inner.rotation.x = -0.16
	for foot in [n._fl,n._fr]:
		foot.position = Vector3(signf(foot.position.x)*0.16,0.29,0.49)
		foot.rotation.x = -0.32
	if i==1:
		n.h += 0.86
		n.neck.rotation.y = 0.24*sin(t*1.5)
		var gesture := maxf(0,sin(t*6.0)) if n.is_barking() else 0.0
		n._hr.position = Vector3(0.39,0.59+gesture*0.45,0.41)
		if people[2].p.distance_to(n.p)<1.56 or people[3].p.distance_to(n.p)<1.56:
			n._fl.position.y += 0.16
			n._fr.position.y += 0.16
	else:
		# The model's neck node is at the feet. Pitch the head about its
		# own centre so looking down never pushes the chin into the screen.
		var centre := Vector3(0,1.38,0)
		var tilt := Basis(Vector3.RIGHT,0.12 if look_up>0 else 0.89)
		n.neck.transform = Transform3D(tilt,centre-tilt*centre+Vector3(0,0,0.16))
		n.inner.rotation.z = 0.095*sin(1.87*t)
		# Both hands follow the grips in the handheld's local frame.
		n.box_hands(_console.transform*Vector3(-0.318,-0.025,0.012),
			_console.transform*Vector3(0.318,-0.025+0.013*sin(17*t),0.012))

func _shout(dt: float,talking: bool) -> void:
	var mum = people[1]
	if guard_call:
		return
	if talking or G.phase=="selfshot" or G.player.p.distance_to(mum.p)>12.0:
		if mum.is_barking():
			mum.tick_bark(30.0)
		return
	_speech -= dt
	if _speech>0 or mum.is_barking():
		return
	var lines: Array = Loc.t("piscina_mariajo")
	var line: String = lines[floori(_line/3.0)][_line%3]
	var duration := clampf(1.0+line.length()*0.055,3.1,6.0)
	mum.bark(line,duration)
	_line = (_line+1)%(lines.size()*3)
	_speech = duration+(14.0 if _line%3==0 else 0.45)

func _make_kit() -> void:
	# The towels and cooler are batched into the pool's meshes only on a visit.
	_kit = Node3D.new()
	pool.add_child(_kit)
	_kit.name = "ToallasHeredia"
	for i in SPOTS.size():
		var p: Vector2 = CENTRE+SPOTS[i]
		var col: int = LOOKS[i].shirt
		if i in [2,3]:
			p = CENTRE+Vector2(3.66,0.64 if i==2 else -0.64)
		var x := p.x-(0.27 if i in [0,5] else 1.17)
		pool.box(x,0.017,p.y-0.545,2.38,0.03,1.09,col)
		for edge in [0.09,2.11]:
			pool.box(x+edge,0.048,p.y-0.545,0.16,0.006,1.09,0xfff4df)
			pool.box(x+edge+0.07,0.055,p.y-0.545,0.028,0.004,1.09,col)
	var c := Vector3(CENTRE.x+1.41,0.26,CENTRE.y-0.69)
	pool.cbox(c,Vector3(0.52,0.47,0.8),0x298cb0)
	pool.cbox(c+Vector3.UP*0.25,Vector3(0.57,0.105,0.85),0xfcf3d9)
	pool.cbox(c+Vector3.UP*0.35,Vector3(0.085,0.095,0.4),0xffbd51)
	for z in [-0.32,0.32]:
		pool.drum(c+Vector3(-0.2,0.305,z),0.065,0.065,0.20,0xd95639,10)
	pool._commit_merged(_kit)
	_console = handheld()
	people[4].inner.add_child(_console)
	_console.position = Vector3(0,0.619,0.71)
	_console.rotation.x = 0.77
	_z = Label3D.new()
	people[0].add_child(_z)
	_z.text = "Zzz"
	_z.font_size = 46
	_z.pixel_size = 0.005
	_z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_z.outline_size = 9
	_z.outline_modulate = Color("304267")

static func handheld() -> Node3D:
	var device := Node3D.new()
	device.add_child(Parts.part("box",0x29354a,Vector3.ZERO,Vector3(0.52,0.275,0.071)))
	device.add_child(Parts.part("box",0x82c9be,Vector3(0,0,-0.038),Vector3(0.35,0.21,0.012)))
	for side: int in [-1,1]:
		device.add_child(Parts.part("box",0xf55239 if side==1 else 0x28b2e0,Vector3(0.24*side,0,0),Vector3(0.1,0.28,0.08)))
	return device
