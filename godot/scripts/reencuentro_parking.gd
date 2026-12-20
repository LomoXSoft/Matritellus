extends "res://scripts/trasgo_mesas.gd"
## Front court of the Viñas restaurant. Positions are in frontage metres.
const Automobile = preload("res://scripts/car.gd")
const FENCE := 0x285244
const METAL := 0x183932
const GATE_Z := 12.62
const BAYS := [[5.08,"cuatrolatas",0xc82220],[21.55,"panda",0x6fb7e6],[18.80,"z15",0xf4f4f0]]
var parked: Array = []
var _traffic_timer := 0.0
var leaves: Array = []
var aperture := 0.0
var _gate_ready := false
var pavement_edge := PackedVector2Array()

func _paving() -> void:
	# Leave the existing outdoor cafe in the street furniture generator.
	_no_furniture(PackedVector2Array([spot(0,-0.05),spot(26.63,-0.05),spot(26.63,11.9),spot(0,12.95)]))
	# Offset of the Viñas centreline at the three road segments (5.35 m).
	# Overlap the paving slightly and bevel the exposed 10 cm of concrete.
	pavement_edge = PackedVector2Array([Vector2(0,15.03),Vector2(3.21,15.29),Vector2(12.04,16.09),Vector2(26.69,15.02)])
	var lot := PackedVector2Array([spot(0,-0.05),spot(26.69,-0.05)])
	for i in range(pavement_edge.size()-1,-1,-1):
		var q := pavement_edge[i]
		lot.append(spot(q.x,q.y))
	_lay_map(lot,0.043,"hormigon")
	for i in range(1,pavement_edge.size()):
		var a := pavement_edge[i-1]
		var b := pavement_edge[i]
		var count := ceili((b.x-a.x)/0.82)
		for j in count:
			var u := a.lerp(b,float(j)/count)
			var v := a.lerp(b,float(j+1)/count)
			var p := _on(spot(u.x,u.y),0.044)
			var q := _on(spot(v.x,v.y),0.044)
			quad(p,q,_on(spot(v.x,v.y+0.19),-0.082),_on(spot(u.x,u.y+0.19),-0.082),0xb2afa5,Vector3(0,1,0.6))
	for i in [0,1,2,3,6,7,8,9]:
		var x: float = 0.89+i*2.75
		_lay_map(PackedVector2Array([spot(x,4.24),spot(x+0.084,4.24),spot(x+0.084,8.94),spot(x,8.94)]),0.065,0xe9e5d7)
	# Vehicle apron and pedestrian path. The table awning stays outside the rail.
	for x in [7.85,12.46,14.61]:
		_lay_map(PackedVector2Array([spot(x,12.39),spot(x+0.049,12.39),spot(x+0.049,15.62),spot(x,15.62)]),0.063,0x928e84)
	_tree_island()
	_rail(Vector2(0.13,0.18),Vector2(0.13,GATE_Z-0.074))
	_rail(Vector2(26.55,GATE_Z-0.074),Vector2(26.55,0.18))
	_rail(Vector2(0.13,GATE_Z),Vector2(7.92,GATE_Z))
	_rail(Vector2(14.55,GATE_Z),Vector2(26.55,GATE_Z))
	for x in [0.13,7.92,12.42,14.55,26.55]:
		var y := ground(x,GATE_Z)
		box(x-0.152,y-0.11,GATE_Z-0.163,0.304,1.719,0.326,"white")
		box(x-0.184,y+1.609,GATE_Z-0.19,0.368,0.069,0.38,0xc0ad91)
		box(x-0.129,y+1.681,GATE_Z-0.126,0.258,0.052,0.252,FENCE)
		solid(Vector3(x,y+0.83,GATE_Z),Vector3(0.32,1.73,0.34))
	var base := ground(7.92,GATE_Z)
	box(7.53,base+1.07,GATE_Z+0.18,0.762,0.76,0.045,0xf6f0dc)
	box(7.566,base+1.104,GATE_Z+0.216,0.69,0.691,0.022,0x245994)
	_sign("P",Vector3(7.91,base+1.45,GATE_Z+0.26),96,0xffffff,0.0068)

func _tree_island() -> void:
	var y := ground(1.74,7.23)
	drum(Vector3(1.74,y+0.021,7.23),0.97,0.941,0.148,"granite",12)
	drum(Vector3(1.74,y+0.17,7.23),0.824,0.823,0.017,0x836044,12)
	var root := Vector3(1.74,y+0.18,7.23)
	drum(root,0.181,0.124,2.52,0x715741,10)
	for j in 6:
		var dir := Vector3(cos(j*2.4),0,sin(j*2.4))
		var centre := root+dir*(0.89-0.16*(j%3))+Vector3.UP*(2.99+j*0.191)
		bar(root+Vector3.UP*2.05,centre,0.142,0.152,0x735640)
		ball(centre,1.227,[0x355d38,0x517442,0x678442,0x61843d,0x709646,0x739449][j],0.84,10,6)
	solid(root+Vector3.UP*1.52,Vector3(0.36,3.04,0.36))
	solid(root,Vector3(1.47,0.37,1.47))

func _rail(a: Vector2,b: Vector2) -> void:
	var n := ceili(a.distance_to(b)/2.45)
	for i in n:
		var p := a.lerp(b,float(i)/n)
		var q := a.lerp(b,float(i+1)/n)
		var y := ground(p.x,p.y)
		var top := maxf(y,ground(q.x,q.y))+0.324
		var w := face(p,q)
		box(0,y-0.24,-0.099,w,top-y+0.24,0.198,"white")
		box(0,top,-0.116,w,0.054,0.232,0xc6b79f)
		_bars(w,top+0.058,1.072,false)
		home()
		solid(Vector3((p.x+q.x)/2,y+0.684,(p.y+q.y)/2),Vector3(w,1.535,0.199),-atan2(q.y-p.y,q.x-p.x))

func _bars(w: float,y: float,h: float,gate: bool) -> void:
	var count := ceili(w/0.152)
	for j in count:
		var x := j*w/count
		var size := 0.054 if j==0 else 0.022
		box(x-size/2,y,-size/2,size,h,size,FENCE)
	if not gate:
		box(0.031,y+0.081,-0.023,w-0.072,0.047,0.046,METAL)
	box(0.031,y+h-0.141,-0.023,w-0.072,0.047,0.046,METAL)
	if gate:
		box(w-0.035,y,-0.035,0.07,h,0.07,METAL)
		box(0.032,y+0.011,-0.036,w-0.074,0.242,0.072,FENCE)
		box(0.006,y+h-0.036,-0.055,w-0.012,0.067,0.11,METAL)

func _make_gates() -> void:
	# Sliding leaves on separate tracks, inside the wall, clear of the pavement.
	for specs in [[7.94,12.35,-4.55],[12.49,14.53,2.22]]:
		var x: float = specs[0]
		var w: float = specs[1]-x
		var y := maxf(ground(x,GATE_Z),ground(x+w,GATE_Z))+0.137
		var leaf := Node3D.new()
		add_child(leaf)
		face(Vector2(x,GATE_Z-0.36),Vector2(x+w,GATE_Z-0.36))
		_bars(w,y,1.356,true)
		if w<3:
			box(0.146,y+0.733,0.049,0.046,0.32,0.07,0xd4c4a1)
		home()
		_commit_merged(leaf)
		var mid := Vector3(x+w/2,y+0.636,GATE_Z-0.36)
		solid(mid,Vector3(w,1.51,0.112))
		leaves.append([leaf,body.get_child(-1),mid,specs[2]])

func _in_court(p: Vector2,margin: float) -> bool:
	var q := _to_frame(p)
	return q.x>=-margin and q.x<=26.69+margin and q.y>=-margin and q.y<GATE_Z+margin

func _hold_gate(g) -> bool:
	if g.player!=null and _in_court(g.player.p,0.85):
		return true
	if g.in_car!=null and _in_court(g.in_car.p,3.2):
		return true
	if g.coop_local!=null and g.coop_local.active:
		for slot in g.coop_local.slots:
			if _in_court(slot.chara.p,0.85):
				return true
	for car in g.cars:
		if is_instance_valid(car) and car.p.distance_squared_to(spot(10.98,GATE_Z))<108:
			var local := _to_frame(car.p)
			if absf(local.y-(GATE_Z-0.36))<2.6 and local.x>5.3 and local.x<17.15:
				return true
	return false

func _gate_tick(g,on: bool,dt: float) -> void:
	var target := 1.0 if on else 0.0
	if _gate_ready and aperture==target:
		# A save can resume in the yard after the last customer left.
		if on or _traffic_timer>0 or g.player==null or not _in_court(g.player.p,-0.5):
			return
	if not on and _hold_gate(g):
		target = 1.0
	if _gate_ready and aperture==target:
		return
	aperture = move_toward(aperture,target,dt*0.73) if _gate_ready else target
	_gate_ready = true
	for entry in leaves:
		var shift := Vector3(float(entry[3])*smoothstep(0,1,aperture),0,0)
		entry[0].position = shift
		entry[1].position = transform*(entry[2]+shift)

func _parking_tick(g,on: bool,dt: float) -> void:
	_gate_tick(g,on,dt)
	_traffic_timer -= dt
	if _traffic_timer>0 or g.player==null or g.coop or g.phase not in ["play","free"]:
		return
	_traffic_timer = 0.85
	_tend_vehicles(g,on)

func _tend_vehicles(g,on: bool,now := false) -> void:
	# As at Merkocarry, let the player drive any of these away. Never reclaim
	# one that has been taken, moved or replaced in a saved game.
	for i in range(parked.size()-1,-1,-1):
		var e: Dictionary = parked[i]
		var car = e.car
		if not is_instance_valid(car) or car==g.in_car or car.running or car.p.distance_to(e.at)>1.7 or not g.cars.has(car):
			parked.remove_at(i)
	var peak: bool = (g.clock>=13 and g.clock<16) or (g.clock>=20 and g.clock<23)
	var want := (3 if peak else 2) if on else 0
	if parked.size()>want:
		for e in parked:
			var car = e.car
			if now or (g.player.p.distance_to(car.p)>32 and not g.sees(car.p)):
				g.cars.erase(car)
				car.queue_free()
				parked.erase(e)
				return
	if parked.size()>=want:
		return
	for bay in BAYS:
		var at := spot(bay[0],6.34)
		if not now and (g.player.p.distance_to(at)<32 or g.sees(at)):
			continue
		if g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(at)<2.57):
			continue
		var car := Automobile.new()
		g.add_child(car)
		var dir := spot(bay[0],5.34)-at
		car.setup(bay[1],bay[2],at,atan2(dir.x,dir.y))
		car.park()
		g.cars.append(car)
		parked.append({"at":at,"car":car})
		return
