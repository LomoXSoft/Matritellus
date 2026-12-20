extends Node
## Residents of the duck park. Visitors are ordinary neighbours, with a
## small reusable cast per visit. Saturnino is always the same named NPC.
const Parts = preload("res://scripts/parts.gd")
const HIDE := Vector2(-181.62,-1489.31)
const LOOK := {"hat":"cap","hat_color":0x53612c,"shirt":0xc37232,"top":3,"hair":0x89847a,
	"hair_style":10,"brows":1,"face":4,"skin":0xe4aa74,"build":1.19,"eyes":2,
	"eye_color":0x5c4823,"shoe_type":1,"shoes":0x453526}
const VOICES := ["adult_m","old_m","adult_f","old_f","adult_m","adult_f","kid","old_f","adult_f","old_m"]
const SHIRTS := [0x348e96,0x885a36,0xd86060,0x9367be,0x5373ae,0xce4563,0xf5b230,0x6099ba,0x4c897c,0x7e632c]
# Use paths, not road kerbs. Two of these visitors use the picnic seats.
const CIRCUIT := [
	Vector2(-179.1,-1485.4),Vector2(-178.4,-1489.5),Vector2(-176.8,-1497.3),
	Vector2(-174.2,-1500.5),Vector2(-171.2,-1501.4),Vector2(-168,-1500.7),
	Vector2(-165.5,-1495.5),Vector2(-164.3,-1487),Vector2(-164.3,-1477.1),
	Vector2(-166.2,-1472.8),Vector2(-168.7,-1469.8),Vector2(-172.9,-1469.1),
	Vector2(-176.5,-1471.7),Vector2(-178.6,-1476.2),Vector2(-179.5,-1483.1)]
const MAIN := [Vector2(-21,-1496.6),Vector2(-38.9,-1498.9),Vector2(-65.3,-1501.8),
	Vector2(-88.3,-1505.5),Vector2(-109.7,-1510.1),Vector2(-88.3,-1505.5),
	Vector2(-65.3,-1501.8),Vector2(-38.9,-1498.9)]
const PLAY := [Vector2(-113,-1541.3),Vector2(-112.7,-1545.8),Vector2(-109,-1547.3),
	Vector2(-105,-1546.6),Vector2(-105,-1541.4)]
const SEATS := {1:Vector2(-181.6,-1483.5),7:Vector2(-162.15,-1482)}
const PICNIC := {2:-2,9:-1}
const PLAY_PARENT := Vector2(-117.65,-1542.9)
var G
var lake
var hunter
var guests := {}
var _call: Node3D
var _sound: AudioStreamWAV
var _cycle := 0.0
var _quip := 0
var _reply := 0.0
var _near := false
var _wait := 0.0
var _throw := 0.0
var _round := 0.0

func setup(game) -> void:
	G = game
	name = "VecinosPatos"
	process_priority = 115
	lake = G.world.parque_patos.lake
	hunter = G._make_npc("saturnino",LOOK.duplicate(),"old_m",HIDE)
	hunter.state = "busy"
	hunter.still = true
	hunter.h = PI*0.5
	hunter.sync()
	_call = dress(hunter)
	_hold(0)

static func dress(n) -> Node3D:
	# Canvas vest over a check shirt. Leather utility pockets and a feather.
	n._band(0x505432,0.32,0.18,0.02)
	for s: int in [-1,1]:
		for i in 6:
			n._strip(0x596331,s*(0.47+0.38*i),0.34,0.93,0.172,0.029,0.028)
		n._strip(0x342e23,s*0.293,0.34,0.93,0.038,0.049,0.027)
		n._strip(0x806041,s*0.65,0.395,0.605,0.208,0.068,0.062)
		n._strip(0xac8753,s*0.65,0.54,0.61,0.217,0.107)
		n._dot(0xf8d784,s*0.65,0.56,0.02,0.6,0.126)
		var cord = n._acc("box",0x352d23,Vector3(s*0.114,0.78,0.401),Vector3(0.019,0.45,0.019))
		cord.rotation = Vector3(-0.2,0,-s*0.46)
	var feather = n._acc("ball",0xc98d40,Vector3(0.413,1.959,-0.05),Vector3(0.073,0.255,0.039))
	feather.rotation.z = -0.44
	var stem = n._acc("box",0xe5ca84,Vector3(0.409,1.95,-0.008),Vector3(0.016,0.44,0.012))
	stem.rotation.z = -0.44
	var reed := Node3D.new()
	reed.name = "Reclamo"
	n.inner.add_child(reed)
	for v in [[0.065,0.043,0.13,0x4c3021],[0.174,0.076,0.143,0xb36a2d],[0.239,0.082,0.032,0xf2bc59],
			[0.306,0.071,0.11,0x804728],[0.36,0.085,0.036,0xe29d43],[0.38,0.058,0.01,0x2d1f17]]:
		var part := Parts.part("cyl",v[3],Vector3(0,0,v[0]),Vector3(v[1],v[2],v[1]))
		part.rotation.x = PI/2
		reed.add_child(part)
	reed.position = Vector3(0,0.71,0.423)
	reed.rotation.x = 1.11
	n.FigureLight.dress(n.inner)
	return reed

func _hold(k: float) -> void:
	_call.position = Vector3(0,0.71,0.423).lerp(Vector3(0,1.214,0.465),k)
	_call.rotation.x = lerpf(1.11,0.08,k)
	hunter.box_hands(Vector3(-0.54,0.53,0.15).lerp(Vector3(-0.149,1.14,0.695),k),
		Vector3(0.54,0.53,0.15).lerp(Vector3(0.131,1.153,0.607),k))

# Short breath through a buzzing reed, with a wavering pitch and air noise.
func _quack() -> void:
	if _sound==null:
		var noise := RandomNumberGenerator.new()
		noise.seed = 1979
		var bytes := PackedByteArray()
		var count := 4700
		bytes.resize(count*2)
		var phase := 0.0
		for i in count:
			var k := float(i)/count
			phase += TAU*(362-177*k+52*sin(5*k)+noise.randf_range(-18,18))/22050
			var reed := tanh(2.7*sin(phase))+0.55*sin(phase*3.0)+0.4*sin(phase*5.0)+noise.randf_range(-0.23,0.23)
			var envelope := minf(1,k*18)*pow(1-k,0.69)
			bytes.encode_s16(i*2,int(10300*reed*envelope))
		_sound = AudioStreamWAV.new()
		_sound.format = AudioStreamWAV.FORMAT_16_BITS
		_sound.mix_rate = 22050
		_sound.data = bytes
	Sfx._play(_sound,-11.0-minf(16.0,hunter.p.distance_to(G.player.p)),1.0 if _cycle<1.6 else 0.86)

func _watch(dt: float) -> void:
	var n = hunter
	if n.away or n.state in ["fly","down"] or n.p.distance_squared_to(G.player.p)>38*38:
		return
	if n.state=="idle" and n.p.distance_to(HIDE)<0.65:
		n.state = "busy"
	if n.state!="busy":
		return
	var talking: bool = G.dlg!=null and G.dlg.get("from")==n
	n.anim(false,dt,0)
	if talking:
		_hold(0)
		return
	var last := _cycle
	_cycle = fmod(_cycle+dt,21.0)
	var k := smoothstep(0.3,1.1,_cycle)*(1-smoothstep(2.14,2.77,_cycle))
	if (last<1.19 and _cycle>=1.19) or (last<1.74 and _cycle>=1.74):
		_quack()
	if _reply>0:
		_reply -= dt
		if _reply<=0:
			var replies: Array = Loc.t("patos_reaccion")
			n.bark(replies[_quip%replies.size()],3.9)
			_quip += 1
	elif last<3.65 and _cycle>=3.65 and not lake.feeding and G.dlg==null and not n.is_barking() and n.p.distance_to(G.player.p)<13:
		var lines: Array = Loc.t("patos_reclamo")
		n.bark(lines[_quip%lines.size()],3.4)
		_quip += 1
	n.h = lerp_angle(n.h,PI*0.5+0.26*sin(_cycle*0.83),minf(1,dt*4))
	n.neck.rotation.y = 0.43*sin(_cycle*1.38)*(1-k)
	n.y = -0.19*(1-k)
	_hold(k)
	n.sync()

func can_feed() -> bool:
	if G.indoors or G.in_car!=null or not G.sitting.is_empty() or G.phase not in ["free","play"] or G.dlg!=null or G._ask!=null:
		return false
	return not lake.feeding and lake.shore(G.player.p).is_finite()

func feed() -> void:
	if not can_feed() or not lake.scatter(G.player.p):
		return
	var dir: Vector2 = lake.center+lake._meal-G.player.p
	G.player.h = atan2(dir.x,dir.y)
	G.player.sync()
	_throw = 0.54
	_cycle = 5.0
	if hunter.p.distance_to(G.player.p)<18 and not hunter.away:
		_reply = 2.15

func count_wanted() -> int:
	var h: float = G.clock
	if G.indoors or h<7.5 or h>=22.5:
		return 0
	if G.raining or G.rain>0.35:
		return 1
	if h<9 or h>=21:
		return 2
	if h>=14.5 and h<16.5:
		return 4
	var count := 10 if G.weekday>=5 or (h>=17 and h<20.5) else 7
	return mini(5,count) if Settings.lean() else count

func _station(i: int) -> Vector2:
	if i in SEATS:
		return SEATS[i]
	if i in PICNIC:
		return G.world.parque_patos.picnic_seats[PICNIC[i]].p
	if i==5:
		return PLAY_PARENT
	if i==4:
		return Vector2(-104.1,-1487)+Vector2.from_angle(0.57)*7.5
	var path := _path(i)
	return _waypoint(i,path,_first(i))

func _first(i: int) -> int:
	return [7,0,0,1,0,0,2,0,1,0][i]

# Keep clockwise and anticlockwise walkers on opposite sides of the path.
func _waypoint(i: int, path: Array, step: int) -> Vector2:
	var p: Vector2 = path[step]
	if i==0 or i==8:
		var tangent: Vector2 = path[(step+1)%path.size()]-path[step-1]
		p += tangent.orthogonal().normalized()*(0.54 if i==0 else -0.54)
	return p

func _path(i: int) -> Array:
	match i:
		3: return MAIN
		6: return PLAY
		_: return CIRCUIT

func _bench(i: int):
	for b in G.props.get_children():
		if b is Node3D and b.get_meta("kind","")=="bench" and b.global_position.distance_to(MapData.at(SEATS[i]))<0.92 and b.global_basis.y.y>0.94:
			return b
	return null

func _arrive(i: int, p: Vector2) -> bool:
	var bench = _bench(i) if i in SEATS else null
	if i in SEATS and bench==null:
		return false
	if not guests.has(i):
		var voice: String = VOICES[i]
		var look: Dictionary = G._neighbour_look(voice)
		for key in ["carro","panuelo","toquilla","mandil","smoke"]:
			look.erase(key)
		look.merge({"voice_i":G.NEIGHBOUR_VOICES.find(voice),"hat":"cap" if i==0 else "",
			"shirt":SHIRTS[i],"scale":0.74 if voice=="kid" else 0.96+0.021*(i%4)},true)
		var fresh = G.spawn_neighbour(p,true,look)
		fresh.set_meta("park_guest",true)
		fresh.lines_key = "patos_chico" if i==6 else "patos_visita"
		fresh.scene_idle = false
		guests[i] = {"n":fresh,"bench":null,"next":0,"hold":0.0,"angle":0.57}
	var v: Dictionary = guests[i]
	v.bench = bench
	v.next = posmod(_first(i)+(-1 if i==8 else 1),_path(i).size())
	v.hold = 0
	v.angle = 0.57
	var n = v.n
	n.p = p
	n.home = p
	n.state = "busy"
	n.away = false
	n.visible = true
	n.y = 0
	n.h = 0
	_move(i,v,0)
	n.reset_physics_interpolation()
	return true

func _hide(n) -> void:
	if G.near_npc==n:
		G.near_npc = null
	n.away = true
	n.visible = false
	n.tick_bark(30)

func sync_visit(immediate := false) -> void:
	var total := count_wanted()
	_near = not G.indoors and Rect2(-271,-1640,329,264).has_point(G.player.p)
	if not _near:
		total = 0
	_wait = 1.4
	for i in VOICES.size():
		var n = guests[i].n if guests.has(i) else null
		if n!=null and not n.away:
			if i>=total and n.state not in ["down","fly"] and (immediate or not _near or not G.watching_spawn(n.p)):
				_hide(n)
			continue
		if i>=total:
			continue
		var p := _station(i)
		if p.distance_to(G.player.p)<1.17 or (not immediate and G.watching_spawn(p)):
			continue
		if _arrive(i,p) and not immediate:
			_wait = 0.13
			break

func _move(i: int, v: Dictionary, dt: float) -> void:
	var n = v.n
	if n.away or n.state in ["down","fly"] or (G.dlg!=null and G.dlg.get("from")==n):
		return
	if i in SEATS:
		var b = v.bench
		if not is_instance_valid(b) or b.global_basis.y.y<0.94 or b.global_position.distance_to(MapData.at(SEATS[i]))>0.92:
			if n.p.distance_to(SEATS[i])<0.45:
				n.home = SEATS[i]+Vector2(0.9 if i==1 else -0.9,0.5)
				n.p = n.home
			n.y = 0
			n.anim(false,dt,0)
			n.sync()
			return
		if n.home!=SEATS[i]:
			if G.watching_spawn(n.p) or G.player.p.distance_to(SEATS[i])<1.17:
				return
			n.home = SEATS[i]
			n.p = n.home
	if n.state!="busy":
		if n.p.distance_to(n.home)>0.62:
			return
		n.state = "busy"
	var seated: bool = i in SEATS or i in PICNIC
	if seated or i==5:
		if i in PICNIC:
			n.h = G.world.parque_patos.picnic_seats[PICNIC[i]].h
		elif i==5:
			var child: Vector2 = guests[6].n.p if guests.has(6) and not guests[6].n.away else PLAY[0]
			n.h = atan2(child.x-n.p.x,child.y-n.p.y)
		else:
			n.h = v.bench.rotation.y
		n.y = 0.51-0.263*n.size if seated else 0
		n.anim(false,dt,0)
		if seated:
			for foot in [n._fl,n._fr]:
				foot.position = Vector3(signf(foot.position.x)*0.167,0.156,0.409)
				foot.rotation.x = -0.29
			n.box_hands(Vector3(-0.31,0.61,0.34),Vector3(0.3,0.63+0.085*sin(_round+i),0.34))
		n.neck.rotation.y = 0.46*sin(_round*0.71+i)
		n.sync()
		return
	var pace := 2.68 if i in [0,6] else 1.16
	var path := _path(i)
	var to := _waypoint(i,path,v.next)
	if i==4:
		to = Vector2(-104.1,-1487)+Vector2.from_angle(v.angle+0.1)*7.5
	var d: Vector2 = n.p.direction_to(to)
	var blocked: bool = n.p.distance_to(G.player.p)<1.08 and (G.player.p-n.p).dot(d)>0
	v.hold = maxf(0,v.hold-dt)
	var walking: bool = not blocked and v.hold<=0
	if walking:
		n.h = lerp_angle(n.h,atan2(d.x,d.y),minf(1,dt*11))
		n.p = n.p.move_toward(to,dt*pace)
		n.home = n.p
		if i==4:
			v.angle += pace*dt/7.5
		elif n.p.distance_to(to)<0.02:
			if i==8 and v.next in [0,7]:
				v.hold = 4.7
			if i==3 and v.next in [0,4]:
				v.hold = 2.0
			v.next = posmod(v.next+(-1 if i==8 else 1),path.size())
	elif i==8:
		var face: Vector2 = lake.center-n.p
		n.h = lerp_angle(n.h,atan2(face.x,face.y),minf(1,dt*5))
	n.anim(walking,dt,pace)
	n.sync()

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.phase not in ["free","play","talking"] or G.menu.visible or G.in_cutscene():
		return
	_wait -= dt
	if _wait<=0 and G.dlg==null and G._ask==null:
		sync_visit()
	if not _near:
		return
	if G.indoors or G.map_open or (G.inventario!=null and G.inventario.open):
		return
	if _throw>0:
		_throw = maxf(0,_throw-dt)
		if _throw>0 and G.in_car==null and G.sitting.is_empty():
			var k := sin(_throw*PI/0.54)
			G.player._hr.position = Vector3(0.45,0.6+0.49*k,0.53*k)
	_round += dt
	_watch(dt)
	for i in guests:
		var v: Dictionary = guests[i]
		if not v.n.away and v.n.p.distance_squared_to(G.player.p)<68*68:
			_move(i,v,minf(dt,0.1))
