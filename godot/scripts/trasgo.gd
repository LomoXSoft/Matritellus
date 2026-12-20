extends "res://scripts/trasgo_mesas.gd"
## East elevation of cons_164. Its Constitución side, roof base and map
## collisions are still provided by the house. Local +X points north.
const Sala = preload("res://scripts/trasgo_sala.gd")
const CURSIVE := preload("res://assets/fuentes/KaushanScript-Regular.ttf")
const SOUTH := Vector2(266.49,-1454.6)
const NORTH := Vector2(261.1,-1484.37)
const DOOR := 14.32
const EDGE := 7.35
const IVORY := 0xeee9d9
const LIMESTONE := 0xb7aa97
const SILVER := 0xd7d8d2
const FRONT := 0.19
const NAME := "El Trasgo"
var dentro: Sala
var axis: Vector2
var normal: Vector2
var closed := Node3D.new()
var lettering: Array[Label3D] = []
var screens := Node3D.new()
var lit := false

func build(world,hd: Dictionary) -> void:
	W = world
	name = "HotelRestaurante"
	W.add_child(self)
	axis = SOUTH.direction_to(NORTH)
	normal = Vector2(-axis.y,axis.x)
	_frame(SOUTH,axis,float(hd.base)+0.085)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Parts.col(0x536d78)
	glass.emission_enabled = true
	glass.emission = Parts.col(0xffcd86)
	_mats["bar"] = glass
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Parts.col(0xece0bd)
	_mats["light"] = _glow(glow,0.0)
	_forecourt()
	_building()
	_terrace()
	_commit()
	add_child(closed)
	for i in 12:
		box(DOOR-1.04,0.007+0.211*i,0.454,2.08,0.203,0.043,0x646e74)
	_commit_merged(closed)
	add_child(screens)
	for i in 3:
		box(17.94+3.26*i,0.19,7.208,3.126,2.71,0.038,0xc0ad8e)
		box(18.14+3.26*i,0.86,7.253,2.726,1.58,0.02,0x596675)
	_commit_merged(screens)
	dentro = Sala.new()
	dentro.build(W,spot(DOOR,0.54),normal,self)
	service.setup(W.get_parent(),self,dentro)
	_process(0)

func _process(_dt: float) -> void:
	var g = W.get_parent()
	if dentro==null or g==null or g.get("clock")==null:
		return
	var on: bool = golismeo() or (g.clock>=7 and g.clock<23.5)
	var dusk: bool = on and (g.clock>=19 or g.clock<8)
	var changed: bool = on!=dentro.open or closed.visible==on or dusk!=lit
	dentro.open = on
	dentro.update_service(_dt)
	if not changed:
		return
	lit = dusk
	closed.visible = not on
	screens.visible = not on
	_mats["bar"].emission_energy_multiplier = 0.31 if dusk else (0.009 if on else 0.0)
	_mats["light"].emission_energy_multiplier = 1.65 if on else 0
	for label in lettering:
		label.modulate = Parts.col(0xfff9e9 if on else 0xa2a6ad)

func _building() -> void:
	# Return wing of the hotel, and the long cream front facing the old N-IV.
	box(0.032,-1.34,0.024,30.18,7.91,0.164,"white")
	box(0.01,6.52,-0.43,30.24,0.167,0.78,IRONWORK)
	# Cap the junction of the existing flat roof and the raised east fascia.
	var a := Vector2(30.247,0)
	var b := _to_frame(Vector2(254.61,-1485.53))
	var c := _to_frame(Vector2(249.8,-1458.86))
	var rim := [Vector2(0,0),a,b,c]
	flat(PackedVector2Array(rim),6.556,0xcacdd0)
	ring_walls(rim,4.821,6.556,"white",[],0.033)
	var span := face(a,b)
	box(-0.02,6.532,-0.066,span+0.082,0.14,0.159,IRONWORK)
	box(0.07,3.124,-0.022,span-0.09,0.308,0.125,IRONWORK)
	box(0.24,-0.814,0.042,0.103,7.36,0.129,SLATE)
	home()
	box(0.044,0,FRONT,30.11,0.582,0.043,"granite")
	box(0.035,3.115,0.178,30.17,0.34,0.161,IRONWORK)
	box(0.048,3.264,0.34,30.14,0.039,0.018,SLATE)
	box(0.114,-1.37,0.145,6.63,8.48,5.668,"white")
	box(0.031,7.096,0.062,6.796,0.198,5.84,IRONWORK)
	box(0.107,3.117,5.792,6.648,0.339,0.146,IRONWORK)
	box(6.738,3.121,0.347,0.14,0.333,5.431,IRONWORK)
	solid(Vector3(3.43,2.74,2.965),Vector3(6.63,8.5,5.724))
	for x in [1.73,4.98]:
		_window(x,4.43,1.49,1.36,5.828,true)
		_window(x,1.23,1.69,1.55,5.828,false)
	for x in [8.14,11.37,14.61,17.85,21.09,24.33,27.57]:
		_window(x,4.337,1.51,1.349,FRONT,true)
	for x in [10.64,17.87,21.1,24.33,27.56]:
		_window(x,0.745,1.96,1.617,0.239,false)
	_door(7.92,1.166,false)
	_door(DOOR,2.095,true)
	box(6.887,-0.1,0.267,0.102,6.74,0.111,0x644d43)
	box(8.736,1.15,0.247,0.115,0.43,0.07,SLATE)
	box(8.751,1.367,0.324,0.082,0.089,0.028,SILVER)
	for x in [9.58,12.57,16.33,19.51,22.94,26.06,29.52]:
		box(x-0.052,2.922,0.193,0.104,0.137,0.269,SLATE)
		box(x-0.111,2.865,0.264,0.222,0.052,0.165,"light")
	box(DOOR-2.139,2.914,0.37,4.278,0.752,0.135,SILVER)
	box(DOOR-2.079,2.976,0.517,4.158,0.628,0.042,IRONWORK)
	lettering.append(_sign("CAFÉ RESTAURANTE",Vector3(DOOR,3.296,0.576),64,LINEN,0.00515))
	# Both faces of the sign are legible, from the road and from the terrace.
	_hotel_sign(0.09,6.042,6.67,6.088)
	face(Vector2(6.746,5.82),Vector2(6.746,0))
	_hotel_sign(-0.057,0.08,5.857,6.342)
	for x in [1.68,4.51]:
		box(x-0.05,2.922,0.092,0.1,0.128,0.18,IRONWORK)
		box(x-0.108,2.864,0.127,0.216,0.05,0.136,"light")
	home()

func _hotel_sign(x: float,z: float,w: float,y: float) -> void:
	box(x,y,z,w,0.884,0.143,IRONWORK)
	lettering.append(_sign("HOTEL",Vector3(x+w*0.244,y+0.458,z+0.161),66,LINEN,0.00945))
	lettering.append(_sign(NAME,Vector3(x+w*0.719,y+0.477,z+0.162),77,LINEN,0.00805,false,CURSIVE))

func _window(x: float,y: float,w: float,h: float,z: float,upper: bool) -> void:
	box(x-w/2-0.093,y-0.079,z,w+0.186,h+0.16,0.067,LIMESTONE)
	box(x-w/2,y,z+0.074,w,h,0.079,SILVER)
	for s in [-1,1]:
		var px: float = x+w*0.25*s
		box(px-w*0.25+0.047,y+0.069,z+0.161,w*0.5-0.094,h-0.139,0.032,0x8cabbc if upper else "bar")
		if upper:
			box(px-w*0.25+0.06,y+0.08,z+0.201,w*0.5-0.12,h-0.343,0.017,0xadc2c9)
			box(px-0.074,y+0.095,z+0.225,0.064,h-0.379,0.011,0xa0b9c3)
	box(x-w/2-0.113,y-0.129,z+0.015,w+0.226,0.072,0.245,LIMESTONE)

func _door(x: float,w: float,restaurant: bool) -> void:
	box(x-w/2-0.102,-0.021,0.244,w+0.204,2.668,0.056,LIMESTONE)
	box(x-w/2,0.014,0.314,w,2.52,0.055,SILVER)
	for i in 2:
		var px := x-w*0.5+w*0.5*i
		box(px+0.068,0.131,0.384,w*0.5-0.136,2.301,0.035,"bar" if restaurant else "vidrio")
		box(px+(0.099 if i else w*0.5-0.145),0.88,0.426,0.046,0.621,0.022,0xbca678)
	box(x-w*0.6,0.009,0.51,w*1.2,0.014,1.05,0x1b724d)
	if restaurant:
		for s in [-1,1]:
			var monogram: float = x+s*0.529
			slab(oval(monogram,1.46,0.269,0.269,24),0.424,0.007,0x899a9c)
			slab(oval(monogram,1.46,0.244,0.244,24),0.433,0.006,"bar")
			_sign("ET",Vector3(monogram,1.469,0.447),46,0xcecec0,0.00473,false,CURSIVE)
			var p := Vector3(x+1.631*s,0,0.909)
			drum(p,0.195,0.298,0.51,0x90503a,12)
			drum(p+Vector3.UP*0.309,0.266,0.279,0.073,IRONWORK,12)
			drum(p+Vector3.UP*0.49,0.052,0.04,0.66,0x664332,9)
			ball(p+Vector3.UP*1.22,0.337,0x395b35,1.06,11,7)
			solid(p+Vector3.UP*0.47,Vector3(0.45,0.94,0.45))

func _plane(coords: Array,y: float,key) -> void:
	var poly := PackedVector2Array()
	for q in coords:
		poly.append(spot(q[0],q[1]))
	_lay_map(poly,y,key)

func _forecourt() -> void:
	# Parking tapers between the two approach roads, clear of the roundabout.
	var lot := PackedVector2Array()
	for q in [[0,0],[0,14.4],[32,15.4],[62.5,17.1],[69,13],[68,4.8],[34,-8.66],[30.4,-7],[30.4,0]]:
		lot.append(spot(q[0],q[1]))
	_no_furniture(lot)
	_lay_map(lot,0.046,"hormigon")
	for i in 11:
		var x := 33.65+i*2.7
		var z := 10.36+i*0.126
		_plane([[x,z],[x+0.103,z],[x+0.103,z+4.81],[x,z+4.81]],0.071,LINEN)
	for i in 9:
		var x := 35.2+2.55*i
		var z := -6.94+i*0.988
		_plane([[x,z],[x+0.092,z+0.035],[x-1.59,z+4.39],[x-1.682,z+4.355]],0.073,LINEN)
	for i in [35,49,61]:
		var p := Vector3(i,ground(i,9.48),9.48)
		drum(p,0.153,0.112,2.69,0x69543e,9)
		for j in 4:
			var dir := Vector3(cos(j*1.9),0,sin(j*1.9))
			var mid := p+dir*1.081+Vector3.UP*(3.25+j*0.431)
			bar(p+Vector3.UP*2.08,mid,0.114,0.129,0x6a503c)
			ball(mid,1.54,[0x557039,0x618742,0x7d9745,0x809848][j],0.92,9,6)
		solid(p+Vector3.UP*1.1,Vector3(0.31,2.43,0.31))

func terrace_pairs(wet: bool) -> Array:
	return [3,5,6,2] if wet else [2,1,6,3,7,5,4]

func terrace_count(amount: int,_weekend: bool,_rush: bool,_wet: bool) -> int:
	return amount

func _terrace() -> void:
	var slab := PackedVector2Array([Vector2(6.75,0),Vector2(30.22,0),Vector2(30.22,EDGE),Vector2(6.75,EDGE)])
	box(6.75,-1.63,0,23.47,1.63,EDGE,"acera")
	MapData.decks.append(_poly_deck(slab,level))
	var lo := DOOR-1.706
	var hi := DOOR+1.706
	var end := 14.05
	var bottom := ground(DOOR,end)+0.052
	var ramp := PackedVector2Array([Vector2(lo,EDGE-0.002),Vector2(hi,EDGE-0.002),Vector2(hi,end),Vector2(lo,end)])
	var slope := _poly_deck(ramp,level+bottom*0.5)
	slope.grad = normal*bottom/(end-EDGE)
	MapData.decks.append(slope)
	quad(Vector3(lo,0,EDGE),Vector3(hi,0,EDGE),Vector3(hi,bottom,end),Vector3(lo,bottom,end),"granite",Vector3.UP)
	for x in [lo,hi]:
		var p := Vector3(x,0,EDGE)
		var q := Vector3(x,bottom,end)
		quad(p,q,q-Vector3.UP*0.35,p-Vector3.UP*1.32,LIMESTONE,Vector3.LEFT if x==lo else Vector3.RIGHT)
		for i in 5:
			var post := p.lerp(q,i*0.25)
			bar(post,post+Vector3.UP*0.893,0.053,0.06,SLATE)
		bar(p+Vector3.UP*0.89,q+Vector3.UP*0.89,0.067,0.076,SLATE)
		solid((p+q)/2+Vector3.UP*0.19,Vector3(0.082,2.34,end-EDGE))
	_lattice(6.78,lo-0.063,EDGE-0.081)
	_lattice(hi+0.063,30.17,EDGE-0.081)
	face(Vector2(30.13,7.232),Vector2(30.13,0.217))
	_lattice(0,7.01,0)
	home()
	box(6.794,0,5.91,0.085,1.031,1.285,IRONWORK)
	solid(Vector3(6.84,0.46,6.552),Vector3(0.101,1.28,1.311))
	for x in [8.42,11.11,18.84,22.71,26.57]:
		_dining_table(x,4.84,false)
	for x in [20.52,24.49,28.28]:
		_dining_table(x,1.994,false)
	# Retractable canopy on the north terrace.
	for i in 4:
		var x := 17.87+i*3.262
		box(x-0.059,0.027,7.011,0.118,2.948,0.118,SLATE)
		bar(Vector3(x,2.973,7.112),Vector3(x,3.507,0.291),0.115,0.1,SLATE)
		solid(Vector3(x,1.51,7.071),Vector3(0.144,3.02,0.144))
	for i in 12:
		var x := 17.71+0.842*i
		quad(Vector3(x,3.592,0.304),Vector3(x+0.842,3.592,0.304),Vector3(x+0.842,3.031,7.26),Vector3(x,3.031,7.26),0xebe4cd if i%2 else IVORY,Vector3.UP)
		quad(Vector3(x,3.574,0.304),Vector3(x+0.842,3.574,0.304),Vector3(x+0.842,3.013,7.26),Vector3(x,3.013,7.26),IVORY,Vector3.DOWN)
	box(17.683,2.753,7.251,10.156,0.302,0.061,IVORY)

func _lattice(a: float,b: float,z: float) -> void:
	var count := ceili((b-a)/1.63)
	var step := (b-a)/count
	var width := b-a
	solid(_xf*Vector3((a+b)/2,0.12,z),Vector3(width,1.93,0.105),_xf.basis.get_euler().y)
	box(a,0.983,z-0.038,width,0.056,0.076,IRONWORK)
	for i in count:
		var x := a+i*step
		box(x,0,z-0.04,0.06,0.971,0.08,SLATE)
		for k in range(1,10):
			box(x+step*k/10,0.082,z-0.014,0.046,0.782,0.028,0x583a31)
		for k in 9:
			box(x+0.061,0.089+0.092*k,z-0.022,step-0.074,0.044,0.044,0x603e30)
