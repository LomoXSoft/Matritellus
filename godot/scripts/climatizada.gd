extends "res://scripts/parcela.gd"
## Folded roof on Camino Viejo de Tembleque. Metres from the break in the
## front roof, x towards the pool hall, z towards the summer entrance.
const Sala := preload("res://scripts/climatizada_dentro.gd")
const ORIGIN := Vector2(-9.875,-1322.25)
const AXIS := Vector2(0.995,0.10)
const RED := 0x9c3030
const EDGE := 0xc34a42
const POST := 0x65262a
const OAK := 0xab7848
const CAP := 0xdcdad1
const DOOR := -9.1
const BORDER := [Vector2(0,-17.5),Vector2(34,-9.6),Vector2(42,-9.4),Vector2(89.4,-8.1),Vector2(73.6,21.2),Vector2(42.4,37.8),Vector2(0,14.1)]
var dentro: Sala
var gate := Node3D.new()
var foyer: StandardMaterial3D

func build(world) -> void:
	W = world
	name = "Climatizada"
	W.add_child(self)
	_frame(ORIGIN,AXIS.normalized(),MapData.height(ORIGIN + Vector2(-AXIS.y,AXIS.x).normalized()*DOOR)+0.14)
	_no_furniture(_poly_deck(PackedVector2Array(BORDER),level).poly)
	_mats["cement"] = Tex.mat("granular_concrete",Color(0.78,0.74,0.68))
	foyer = StandardMaterial3D.new()
	foyer.albedo_color = Parts.col(0x274251)
	foyer.emission_enabled = true
	foyer.emission = Parts.col(0xffcb82)
	_mats["lobby"] = foyer
	_shell()
	_front()
	_forecourt()
	_link()
	_commit()
	dentro = Sala.new()
	dentro.setup(W,spot(1.63,DOOR),spot(-0.74,DOOR))
	_process(0)

func _process(_dt: float) -> void:
	if dentro!=null and W.get_parent().get("clock")!=null:
		var closed := not dentro.open
		if gate.visible!=closed or foyer.emission_energy_multiplier==1.0:
			gate.visible = closed
			foyer.emission_energy_multiplier = 0.0 if closed else 0.091

func _sheet(a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	quad(a,b,c,d,CAP,Vector3.UP)
	quad(a,b,c,d,0xb7aa96,Vector3.DOWN)
	for pair in [[a,b],[b,c],[c,d],[d,a]]:
		var extra: Vector3 = pair[0].direction_to(pair[1])*0.028
		bar(pair[0]-extra,pair[1]+extra,0.19,0.25,0xbbbab0)

func _shell() -> void:
	for i in BORDER.size()-1:
		var w := face(BORDER[i],BORDER[i+1])
		var h := 7.6 if i==2 else 4.5
		box(0,-3,-0.23,w,h+3,0.25,"cement")
		# The ring is clockwise in map coordinates, so the outside is -z.
		if i>=3:
			for j in int(w/2.5):
				box(j*2.5+0.12,0.52,-0.26,2.38,3.54,0.07,"vidrio")
				box(j*2.5+0.05,0.44,-0.3,0.095,3.96,0.15,RED)
				box(j*2.5+0.12,3.22,-0.32,2.38,0.07,0.11,RED)
		solid(_xf*Vector3(w/2,2,0),Vector3(w,10,0.32),_xf.basis.get_euler().y)
		home()
	# The three planes wrap a triangular light well. A clerestory steps up
	# between the low southern wing and the taller six-lane hall.
	var a := Vector3(0,4.52,-17.5)
	var b := Vector3(34,4.52,-9.6)
	var c := Vector3(42,4.52,-9.4)
	var d := Vector3(89.4,4.52,-8.1)
	var e := Vector3(78.9,4.52,14.1)
	var f := Vector3(73.6,4.52,21.2)
	var g := Vector3(42.4,4.52,37.8)
	var h := Vector3(0,4.52,14.1)
	var r := Vector3(0,6.64,-1.2)
	var m := Vector3(14.5,6.64,8.3)
	var n := Vector3(33.4,6.64,9)
	var t := Vector3(44.5,4.52,12.5)
	var u := Vector3(39.7,4.52,21)
	var v := Vector3(55.2,4.52,12.8)
	_sheet(a,b,m,r)
	_sheet(b,c,n,m)
	_sheet(r,m,g,h)
	_sheet(m,n,u,g)
	_sheet(n,c,t,u)
	_sheet(u,v,f,g)
	_sheet(v,e,f,f)
	var lift := Vector3.UP*3.1
	_sheet(c+lift,d+lift,e,t)
	quad(c+lift,c,t,t,"cement",Vector3.LEFT)
	quad(d+lift,d,e,e,"cement",Vector3.RIGHT)
	for pair in [[u,v],[v,t],[t,u]]:
		bar(pair[0]-Vector3.UP*2.3,pair[1]-Vector3.UP*2.3,0.17,4.65,"vidrio")
	for pair in [[m,n],[n,c],[r,m]]:
		var end: Vector3 = pair[1]
		var start: Vector3 = pair[0]
		for i in 12:
			var p := start.lerp(end,i/12.0)
			var q := start.lerp(end,(i+1)/12.0)
			var dy := p.y-4.39
			bar(p-Vector3.UP*dy/2,q-Vector3.UP*dy/2,0.21,dy,0x927c65)

func _screen(from: float,to: float) -> void:
	var w := to-from
	box(from+0.015,0.04,-0.016,w-0.03,2.77,0.106,POST)
	for j in 17:
		box(from,0.12+j*0.158,0.088,w,0.106,0.102,RED)
	for j in int(w/1.82)+1:
		box(from+0.018+j*1.82,0,0.17,0.065,2.91,0.085,EDGE)
	box(from-0.017,2.79,-0.032,w+0.034,0.105,0.252,EDGE)
	box(from,-1.7,-0.04,w,1.8,0.28,"cement")

func _front() -> void:
	face(Vector2.ZERO,Vector2.DOWN)
	# Concrete jamb and deep shadow below the visible timber trusses.
	box(-17.48,-1.8,-2.36,31.54,6.25,0.18,"cement")
	tri(Vector3(-17.48,4.43,-2.35),Vector3(-1.2,6.45,-2.35),Vector3(14.06,4.43,-2.35),0x6a5544,Vector3.BACK)
	for z in [-2.08,-0.22,0.06]:
		for side in [-17.43,14.04]:
			bar(Vector3(side,4.4,z),Vector3(-1.2,6.5,z),0.17,0.33,OAK)
	for x in [-1.76,-1.2]:
		box(x-0.1,0,-0.45,0.2,6.33,0.52,OAK)
	for j in 21:
		var x := -16.9+1.5*j
		var height := 6.36-absf(x+1.2)*0.136
		box(x,height,-2.14,0.116,0.183,2.2,0x835336)
	box(-17.55,-2,-2.5,0.79,6.6,2.73,"cement")
	_screen(-16.76,-11.07)
	_screen(-7.12,24)
	solid(Vector3(0,1.2,-14.22),Vector3(0.4,5.5,6.7))
	solid(Vector3(0,1.2,8.44),Vector3(0.4,5.5,31.12))
	solid(Vector3(1.89,1.2,DOOR),Vector3(0.22,5.5,4.3))
	for x in [-11.08,-7.21]:
		box(x,-1,-2.23,0.15,4.12,2.25,POST)
		solid(Vector3(1,1,x),Vector3(2.15,5,0.16))
	box(-11.1,0,-1.88,4,3.02,0.1,"lobby")
	for i in 5:
		box(-11.05+0.964*i,0,-1.77,0.072,2.9,0.1,POST)
	for y in [0.05,1.04,2.38,2.87]:
		box(-11.03,y,-1.745,3.92,0.073,0.099,RED)
	for i in 12:
		box(-10.86+i*0.306,1.41,-1.741,0.185,0.04,0.025,CAP)
	for x in [-10.54,-7.77]:
		box(x-0.16,1.31,-1.68,0.32,0.48,0.025,0xe5e2d8)
		for j in 4:
			box(x-0.12,1.66-j*0.073,-1.645,0.211,0.016,0.02,POST if j>0 else RED)
	for x in [-9.26,-8.96]:
		box(x,0.78,-1.68,0.034,0.76,0.078,CAP)
	box(-11.12,2.77,-1.9,4.04,0.64,2.08,RED)
	_sign("PISCINA CUBIERTA",Vector3(DOOR,3.09,0.19),64,0xfff6df,0.005)
	box(-12.72,1.06,0.22,1.16,0.92,0.06,POST)
	box(-12.66,1.12,0.26,1.04,0.8,0.03,CAP)
	_sign("L–V   10–22\nS   10–18\nD   10–14",Vector3(-12.15,1.53,0.3),48,0x87262d,0.0026)
	home()
	gate.name = "Cierre"
	add_child(gate)
	_commit()
	for i in 18:
		box(-0.06,0.06+i*0.151,DOOR-1.94,0.09,0.106,3.88,RED)
	_commit_merged(gate)

# Follow the exact northern boundary of the existing parking deck. The
# return behind the red fence closes off the planted buffer, not the aisle.
func _link() -> void:
	var summer = W.piscina_verano
	var a: Vector2 = summer.spot(-51.5,-38)
	var b: Vector2 = summer.spot(-34,-38)
	var c: Vector2 = summer.spot(-34,-37)
	var join := PackedVector2Array([spot(-15,24),spot(0,24),b,a])
	_lay_map(join,0.035,"hormigon")
	_no_furniture(join)
	var end := _to_frame(c)
	var w := face(Vector2(0,24),end)
	box(0,-2,-0.13,w,4.42,0.25,"white")
	box(0,2.42,-0.18,w,0.083,0.36,CAP)
	for i in 5:
		box(0.06+i*0.58,0.02,0.13,0.57,2.13,0.12,0x59666b)
	for i in range(3,int(w)):
		box(i,1.87,0.125,0.32,0.34,0.023,0x545047)
	solid(_xf*Vector3(w/2,0.55,0),Vector3(w,4.55,0.27),_xf.basis.get_euler().y)
	home()
	for i in 8:
		var z := 27.1+2.61*i
		_lay_map(PackedVector2Array([spot(-5.3,z),spot(0.04,z),spot(0.04,z+0.079),spot(-5.3,z+0.079)]),0.055,CAP)
	for i in 2:
		var z := 22.4+i*11
		var p := Vector3(-1.04,ground(-1.04,z),z)
		drum(p,0.094,0.061,5.63,0x707472,8)
		bar(p+Vector3.UP*5.58,p+Vector3(-0.88,5.9,0),0.089,0.09,0x707472)
		ball(p+Vector3(-1.04,5.91,0),0.32,CAP,0.33,9,5)
		solid(p+Vector3.UP*2.7,Vector3(0.16,5.5,0.16))
	var yard := PackedVector2Array([spot(0.2,14.2),spot(42.4,37.8),spot(74,21.2),spot(78,47),spot(9.4,43),spot(8.7,50),c])
	_lay_map(yard,0.05,"tierra")
	_no_furniture(yard)
	for i in 10:
		var x := 11.6+6.6*i
		var z := 39.9+i*0.43
		var p := Vector3(x,ground(x,z),z)
		drum(p,0.27,0.17,3.37,0x785643,7)
		ball(p+Vector3.UP*4.52,3.01,0x51763e if i%2 else 0x476637,1.28,8,6)
		solid(p+Vector3.UP*1.52,Vector3(0.48,3.06,0.48))
	for i in 16:
		var x := 3.2+i%4*3.06
		var z := 22.0+floorf(i/4.0)*3.94
		ball(Vector3(x,ground(x,z)+0.4,z),0.88,0x779050 if i%2 else 0x637c40,0.84,8,5)

func _forecourt() -> void:
	var lot := PackedVector2Array([spot(-13,-19),spot(0,-19),spot(0,24),spot(-15,24)])
	_lay_map(lot,0.035,"hormigon")
	_no_furniture(lot)
	for z in [-15.6,-4.1,4.7,12.9,21.2,30.6,39.3]:
		var x: float = -10.52-(z+14)*0.062
		var p := Vector3(x,ground(x,z),z)
		drum(p,0.71,0.69,0.116,"bordillo",15)
		drum(p+Vector3.UP*0.06,0.2,0.14,2.88,0x614831,8)
		solid(p+Vector3.UP*1.5,Vector3(0.39,3,0.39))
		for j in 4:
			var branch := Vector3(cos(j*1.58),0.65,sin(j*1.58))
			bar(p+Vector3.UP*2.35,p+Vector3.UP*2.74+branch,0.16,0.17,0x604731)
			ball(p+Vector3.UP*(3.52+sin(z+j)*0.36)+branch,1.64,0x698640 if j%2 else 0x588044,1.21,8,5)
	for i in 10:
		var z := -5.8+i*3.11
		_lay_map(PackedVector2Array([spot(-6,z),spot(-0.86,z),spot(-0.86,z+0.079),spot(-6,z+0.079)]),0.058,CAP)
	for z in [-4.25,-1.14]:
		_lay_map(PackedVector2Array([spot(-4,z-0.71),spot(-2.58,z-0.71),spot(-2.58,z+0.71),spot(-4,z+0.71)]),0.061,0x3680af)
	# Threshold with a shallow continuous approach over the existing relief.
	var low := ground(-4,DOOR)+0.063
	var edge := PackedVector2Array([Vector2(-4,DOOR-2),Vector2(0,DOOR-2),Vector2(0,DOOR+2),Vector2(-4,DOOR+2)])
	var ramp := _poly_deck(edge,level+low/2)
	ramp.grad = AXIS.normalized()*(-low/4)
	MapData.decks.append(ramp)
	quad(Vector3(-4,low,DOOR-2),Vector3(0,0,DOOR-2),Vector3(0,0,DOOR+2),Vector3(-4,low,DOOR+2),"acera",Vector3.UP)
	box(0,-0.33,DOOR-2,2,0.33,4,"acera")
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(0,DOOR-2),Vector2(2,DOOR-2),Vector2(2,DOOR+2),Vector2(0,DOOR+2)]),level))
