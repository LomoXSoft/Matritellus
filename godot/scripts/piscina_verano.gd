extends "res://scripts/parcela.gd"
## Street side of the summer pool, Camino Viejo de Tembleque. From the
## parking aisle +z is to the right, towards the north wall of the stadium.
const Dentro := preload("res://scripts/piscina_verano_dentro.gd")
const CENTRE := Vector2(13.125,-1230.50)
const AXIS := Dentro.AXIS
const SAND := 0xc7a06b
const RED := 0x984b37
const PLINTH := 0xb7aa96
const COPING := 0xeee9dd
const METAL := 0x707472
const DARK := 0x402c28
const DOOR_Z := 10.36
var dentro: Dentro

func build(world) -> void:
	W = world
	name = "PiscinaVerano"
	W.add_child(self)
	_frame(CENTRE,AXIS.normalized(),MapData.height(CENTRE)+0.65)
	_mats["lot"] = W._tmat(0xbdb4a8,"asphalt",3.9)
	_mats["lawn"] = W._tmat(0x699947,"grass",3.7)
	_mats["ramp"] = Tex.mat("granular_concrete",Color(0.94,0.86,0.72))
	_grounds()
	_front()
	_parking()
	_commit()
	dentro = Dentro.new()
	dentro.setup(W,spot(-32.68,DOOR_Z),spot(-34.68,DOOR_Z))

# Keep the surveyed footprint and the silhouettes seen above the wall. Only
# the far set has the animated pools, furniture, changing rooms and their physics.
func _grounds() -> void:
	var garden := PackedVector2Array(Dentro.GARDEN)
	_no_furniture(_poly_deck(garden,level).poly)
	flat(garden,-0.064,"lawn")
	for i in garden.size()-1:
		var w := face(garden[i],garden[i+1])
		var h := 3.05 if i==3 else 2.48
		box(-0.02,-2,-0.12,w+0.04,h+2,0.24,"white")
		box(-0.03,h,-0.16,w+0.06,0.08,0.32,COPING)
		solid(_xf*Vector3(w/2,h/2-1,0),Vector3(w+0.04,h+2,0.24),_xf.basis.get_euler().y)
		home()
	for b in [Rect2(-10.8,-25,21.6,50),Rect2(Dentro.SMALL-Vector2(4.25,8.15),Vector2(8.5,16.3))]:
		var r: Rect2 = b.grow(3.2)
		box(r.position.x,-0.067,r.position.y,r.size.x,0.112,r.size.y,0xe6d7b6)
		box(b.position.x,0.044,b.position.y,b.size.x,0.02,b.size.y,0x33b5cb)
	for i in 8:
		box(-9.45+2.7*i,0.064,-24,0.19,0.01,48,0x2384a8)
	for i in 9:
		for s: int in [-1,1]:
			var v := Vector3(-23+i*8.6,4.76+sin(i),s*39+cos(i)*1.8)
			drum(Vector3(v.x,0,v.z),0.29,0.15,4,0x655137,6)
			ball(v,3.54,0x577c39 if (i+s)%3 else 0x81a04c,1.14,7,4)
	for z in [0.87,19.13]:
		_palm(-22.07,z)
	for i in 5:
		ball(Vector3(-20+i*3.1,4.4+i%2,27+i*3.5),3.7,0x467039,1.33,8,4)

func _palm(x: float,z: float) -> void:
	drum(Vector3(x,0,z),0.48,0.31,4.59,0x715031,8)
	for i in 21:
		var a := i*2.4
		var d := Vector3(cos(a),0,sin(a))
		var side := Vector3(-d.z,0,d.x)
		var prev := Vector3(x,4.52,z)
		var width := 0.06
		for j in 5:
			var u := 0.2*(j+1)
			var tip := Vector3(x,4.52,z)+d*(3.73-i%3)*u+Vector3.UP*u*(4.94+i%3*0.72-3.85*u)
			var w := 0.27*sin(PI*u)+0.015
			var col: int = [0x385b2c,0x547b31,0x62893c][i%3]
			quad(prev-side*width,prev+side*width,tip+side*w,tip-side*w,col,Vector3.UP)
			quad(prev-side*width,prev+side*width,tip+side*w,tip-side*w,col,Vector3.DOWN)
			prev = tip
			width = w

# Across the facade x runs left to right and positive depth faces the street.
func _front() -> void:
	face(Vector2(-34,0),Vector2(-34,1))
	_screen(-37,-15)
	_screen(23,48)
	# The blank return at the far end meets Campo Nuevo's existing north wall.
	box(48,-1.7,-0.12,2.44,4.18,0.24,"white")
	box(48,2.48,-0.16,2.44,0.08,0.32,COPING)
	for ends in [Vector2(-37,7.7),Vector2(12.3,50.44)]:
		solid(Vector3(-34,0.4,(ends.x+ends.y)/2),Vector3(0.24,4.3,ends.y-ends.x))
	# Lower service range at the north end.
	box(-15,-1.9,-6,12,4.54,6,"white")
	box(-15,2.64,-6.04,12,0.10,6.12,COPING)
	box(-14.97,1.93,0,9.52,0.10,0.07,RED)
	_louvres(-4.9,-0.39,1.18,2.38)
	for x in [-3.0,12.30]:
		_wing(x)
	# Door set back between the wings, inside the arc of the canopy.
	box(7.7,-1.7,-8,4.6,4.55,6.56,0xb88e55)
	box(7.7,0,-1.45,0.12,2.94,1.46,SAND)
	box(12.18,0,-1.45,0.12,2.94,1.46,SAND)
	box(8.08,2.31,-1.45,3.29,0.105,0.16,0x783c28)
	box(9.43,0.0,-1.45,1.86,2.32,0.12,0x552f26)
	for i in 12:
		box(9.47+i*0.15,0.04,-1.343,0.142,2.21,0.057,0x883c2a if i%3 else 0x7f3629)
	for s: int in [-1,1]:
		var x := DOOR_Z+s*0.106
		box(x-0.017,0.98,-1.215,0.034,0.36,0.035,0xb7aa87)
		for y in [0.99,1.31]:
			box(x-0.018,y,-1.30,0.036,0.035,0.11,0x736144)
		box(DOOR_Z+s*0.44-0.43,1.67,-1.29,0.86,0.067,0.03,0x6f3022)
	box(8.73,1.39,-1.448,0.32,0.38,0.043,0xba8a3d)
	for i in 4:
		box(8.78,1.66-i*0.043,-1.403,0.22,0.012,0.01,0x755331)
	box(10.88,1.65,-1.293,0.19,0.25,0.022,0xd1cbb8)
	box(-3,2.75,-8,26,0.26,7.99,COPING)
	box(-3,3.01,-8,26,0.10,8.02,0xc0ad8e)
	box(3.58,3.10,-8,12.84,0.68,8.14,SAND)
	box(3.58,3.78,-8.04,12.84,0.07,8.23,COPING)
	drum(Vector3(10,2.72,-4.21),5.58,5.58,0.52,SAND,48)
	drum(Vector3(10,3.24,-4.21),5.62,5.62,0.086,0x927c62,48)
	home()
	solid(Vector3(-32.54,1.22,10),Vector3(0.36,3.4,4.64))
	for z in [7.73,12.27]:
		solid(Vector3(-33.34,1.21,z),Vector3(1.39,3.6,0.2))

func _screen(a: float,b: float) -> void:
	var count := roundi((b-a)/0.55)
	var pitch := (b-a)/count
	box(a,-2,-0.12,b-a,3.89,0.24,"white")
	for i in count:
		box(a+i*pitch,1.89,-0.12,pitch-0.209,0.39,0.24,"white")
	box(a,2.28,-0.12,b-a,0.21,0.24,"white")
	box(a,2.49,-0.15,b-a,0.068,0.30,COPING)

func _louvres(x: float,y: float,w: float,h: float) -> void:
	box(x,y,-0.08,w,h,0.114,DARK)
	var n := roundi(h/0.084)
	for i in n:
		box(x+0.038,y+0.026+i*(h-0.04)/n,0.035,w-0.076,0.058,0.043,0x823623)

func _wing(x: float) -> void:
	# Deep reveals, high barred openings and the smaller grilles by the porch.
	box(x,-1.9,-8,10.7,4.66,7.64,"white")
	box(x,-1.91,-0.36,10.7,3.45,0.36,"white")
	box(x,-1.92,-0.02,10.7,1.72,0.13,PLINTH)
	box(x,2.61,-0.36,10.7,0.21,0.36,"white")
	var start := x+(0.62 if x<0 else 1.48)
	var edge := x
	for i in 6:
		var u := start+1.50*i
		box(edge,1.54,-0.36,u-edge,1.07,0.36,"white")
		box(u,1.54,-0.36,1.10,1.07,0.07,DARK)
		box(u+0.05,1.59,-0.29,1,0.96,0.03,0x453e38 if i%3 else 0x56493d)
		box(u-0.02,1.54,-0.36,1.14,0.05,0.407,PLINTH)
		for j in 6:
			box(u+0.072+0.19*j,1.56,-0.20,0.021,1.04,0.025,0x403633)
		for y in [1.77,2.32]:
			box(u,y,-0.195,1.1,0.023,0.024,DARK)
		edge = u+1.1
	box(edge,1.54,-0.36,x+10.7-edge,1.07,0.36,"white")
	_louvres(6.32 if x<0 else 12.77,1.66,0.66,0.93)
	box(x-0.08,2.72,-0.38,10.86,0.46,1.28,"white")
	box(x-0.09,3.18,-0.4,10.88,0.063,1.34,COPING)
	# Two courses of open vents across the outer part of each parapet.
	var left := x if x<0 else 16.42
	box(left,3.1,-0.2,6.58,0.18,0.34,SAND)
	for j in 2:
		var y := 3.28+0.25*j
		var last := left
		for i in 4:
			var u := left+0.76+1.38*i+0.28*j
			box(last,y,-0.2,u-last,0.16,0.34,SAND)
			last = u+0.48
		box(last,y,-0.2,left+6.58-last,0.16,0.34,SAND)
		box(left,y+0.16,-0.2,6.58,0.09,0.34,SAND)
	box(left,3.78,-0.25,6.58,0.07,0.44,COPING)

func _parking() -> void:
	var lot := PackedVector2Array([spot(-51.5,-38),spot(-34,-38),spot(-34,50.37),spot(-53.5,50.37)])
	_lay_map(lot,0.035,"lot")
	_no_furniture(lot)
	for i in 34:
		var z := -36.8+i*2.6
		var x := -51.0-(z+36.8)*0.023
		_stripe(x,z)
		if absf(z-10)>3.4:
			_stripe(-39.52,z)
	for i in 8:
		var z := -34.2+i*10.4
		_tree(-50.3-(z+34.2)*0.023,z,i)
	for z in [-22.5,20.4,41.2]:
		_lamp(-34.67,z)
	_access()

func _stripe(x: float,z: float) -> void:
	_lay_map(PackedVector2Array([spot(x,z),spot(x+4.9,z),spot(x+4.9,z+0.082),spot(x,z+0.082)]),0.055,COPING)

func _access() -> void:
	var low := ground(-39.85,10)+0.066
	var ramp := _poly_deck(PackedVector2Array([Vector2(-39.85,7.74),Vector2(-35.42,7.74),Vector2(-35.42,12.26),Vector2(-39.85,12.26)]),level+low/2)
	ramp.grad = AXIS.normalized()*(-low/4.43)
	MapData.decks.append(ramp)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-35.42,7.74),Vector2(-32.45,7.74),Vector2(-32.45,12.26),Vector2(-35.42,12.26)]),level))
	box(-35.42,-1,7.74,2.97,1,4.52,"ramp")
	quad(Vector3(-39.85,low,7.74),Vector3(-35.42,0,7.74),Vector3(-35.42,0,12.26),Vector3(-39.85,low,12.26),"ramp",Vector3.UP)
	for i in 8:
		var t := i/8.0
		box(-39.85+4.43*t,low*(1-t),7.74,0.023,0.016,4.52,0xc3b89f)
	for s: int in [-1,1]:
		var z := 10.0+2.25*s
		var a := Vector3(-39.85,low,z)
		var b := Vector3(-35.42,0,z)
		var c := Vector3(-35.42,0,z+1.3*s)
		bar(a-Vector3.UP*0.24,b-Vector3.UP*0.24,0.17,0.71,"white")
		for y in [0.47,0.92]:
			bar(a+Vector3.UP*y,b+Vector3.UP*y,0.047,0.047,RED)
			bar(b+Vector3.UP*y,c+Vector3.UP*(y+low),0.047,0.047,RED)
		for i in 4:
			drum(a.lerp(b,i/3.0),0.026,0.026,0.94,RED,7)
		drum(c+Vector3.UP*low,0.026,0.026,0.94,RED,7)
		solid(Vector3(-37.63,0.1,z),Vector3(4.48,1.58,0.15))
		solid(Vector3(-35.42,0.1,z+0.65*s),Vector3(0.1,1.58,1.35))
		# Three side treads alongside the landing.
		for i in 3:
			var start := z+i*0.4*s
			var end := start+0.4*s
			var y := (ground(-34.74,end)+0.04)*(i+1)/4.0
			box(-35.42,-1,minf(start,end),1.42,1+y,0.4,"ramp")
			MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-35.42,start),Vector2(-34,start),Vector2(-34,end),Vector2(-35.42,end)]),level+y))

func _lamp(x: float,z: float) -> void:
	var p := Vector3(x,ground(x,z)+0.03,z)
	drum(p,0.118,0.083,0.62,METAL,9)
	drum(p,0.072,0.046,5.6,METAL,8)
	solid(p+Vector3.UP*2.7,Vector3(0.16,5.5,0.16))
	var last := p+Vector3.UP*5.6
	for i in 7:
		var a := PI*(i+1)/14
		var tip := p+Vector3(cos(a)-1,5.6+sin(a),0)
		bar(last,tip,0.078,0.076,METAL)
		last = tip
	ball(last+Vector3.LEFT*0.24,0.34,METAL,0.36,8,4)
	ball(last+Vector3(-0.24,-0.076,0),0.29,COPING,0.3,8,4)

func _tree(x: float,z: float,i: int) -> void:
	var p := Vector3(x,ground(x,z),z)
	drum(p,0.72,0.68,0.137,"bordillo",18)
	drum(p+Vector3.UP*0.137,0.58,0.58,0.006,0x765336,18)
	drum(p,0.217,0.15,2.4,0x70604a,8)
	solid(p+Vector3.UP*1.27,Vector3(0.4,2.55,0.4))
	for j in 5:
		var a := j*2.4+i
		var d := Vector3(cos(a),0,sin(a))
		var fork := p+d*0.87+Vector3.UP*(2.88+0.35*sin(a))
		var top := fork+d*0.62+Vector3.UP*(1.33+0.63*cos(a))
		bar(p+Vector3.UP*1.98,fork,0.21,0.23,0x70604a)
		bar(fork,top,0.094,0.097,0x70604a)
		ball(top,1.68,[0x658237,0x769046,0x849b45,0x6a913b][(i+j)%4],1.08,7,5)

# Like the supermarket, use real, driveable cars. Let the town's existing
# parked-car budget reclaim these as the player travels elsewhere.
const BAYS := [[-37.1,-14.7,"z15"],[-37.1,-9.5,"panda"],[-37.1,24.3,"julietta"],[-37.1,26.9,"panda"],[-49.32,21.7,"cuatrolatas"]]
var _visited := false
var _check_in := 0.0

func _process(dt: float) -> void:
	_check_in -= dt
	if _check_in>0:
		return
	_check_in = 0.8
	var g = W.get_parent()
	if g==null or g.get("player")==null or g.get("coop")==null:
		return
	_visit_kiosk(g)
	if g.coop or g.indoors or not g.phase in ["free","play"]:
		return
	var dist: float = g.player.p.distance_to(dentro.door_out)
	if dist>220:
		_visited = false
	if _visited or dist>145:
		return
	_visited = true
	for bay in BAYS:
		if g._park_extra.size()>=g.PARK_EXTRA_MAX:
			break
		var at := spot(bay[0],bay[1])
		if g.player.p.distance_to(at)<4 or g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(at)<3.1):
			continue
		var car = preload("res://scripts/car.gd").new()
		g.add_child(car)
		car.setup(bay[2],0,at,dentro.in_h if bay[0]>-45 else dentro.out_h)
		car.park()
		g.cars.append(car)
		g._park_extra.append(car)

# The playground's regular keeps the same identity, conversations and errands.
# Both moves happen out of sight. Never wake the far set just for his visit.
var _playground := {}
var _snack_line := 0

func _visit_kiosk(g) -> void:
	var kid = g.named.get("nino_negro")
	if kid==null or g.ninos==null or g.paused or g.dlg!=null or not g.phase in ["play","free"]:
		return
	var here := not _playground.is_empty()
	var due: bool = g.day_n%2==1 and g.clock>=15 and g.clock<19 and g.ninos.street_time() and dentro.open
	if due and g.rondas!=null and g.rondas.wanted(kid):
		due = false
	if here==due or kid.away or kid.state in ["down","fly","busy"] or g.paseos.corrillo_with(kid):
		return
	var dest: Vector2 = _playground.home if here else dentro.spot(-26.1,-9.1)
	if g.sees(kid.p) or g.sees(dest):
		return
	if due:
		if kid.walker or g.paseos.out(kid):
			return
		g.paseos.untether(kid)
		_playground = {"home":kid.home,"h":kid.h,"key":kid.lines_key,"line":kid.line_i}
		kid.h = dentro.out_h
		kid.lines_key = "verano_nino"
		kid.line_i = _snack_line
	else:
		_snack_line = kid.line_i
		kid.h = _playground.h
		kid.lines_key = _playground.key
		kid.line_i = _playground.line
		_playground.clear()
	kid.aparte = null
	kid.state = "idle"
	kid.home = dest
	kid.p = dest
	kid.sync()
	kid.reset_physics_interpolation()
