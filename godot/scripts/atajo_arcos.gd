extends "res://scripts/atajo_patio.gd"

# Calle de los Arcos. Number 38 has its own courtyard. Only the two chained
# gates, in the brick plot and at Extremadura 25, belong to the shortcut.
const BAYS := [Vector2(111.84,309.9), Vector2(116.23,337.7)]
var next_bay := 0
var cooldown := 0.0

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_arcos.gd").new()
	e.build(world)
	return e

# Same centre and two 15 m bends as tools/atajos/arcos.json, clipped at the facades.
func _lane_def() -> Array:
	return [Vector2(115.27485,318.18125),3.2976174965908447,
		[[17.0,0.0],[18.406077,-1.0/15.0],[15.177954,1.0/15.0],[11.995054,0.0]]]

func _half_at(run: float, _total: float) -> float:
	return HALF-0.34*(1.0-smoothstep(1.0,7.0,run))

func _left_kinds() -> Array:
	return [[9.5,"cal",2.92,"macetas"],[7.5,"ladrillo",3.3,"ventana_reja"],
		[7.0,"ocre",2.75,"contraventanas"],[10.0,"cal",2.3,"macetas"],[99.0,"bloque",2.85,"puerta_verde"]]

func _right_kinds() -> Array:
	return [[8.0,"ladrillo",2.46,""],[11.0,"cal",2.82,"ventana_reja"],
		[6.0,"rosa",3.3,"persiana"],[8.0,"viejo",2.6,"puerta_azul"],[99.0,"cal",2.7,"macetas"]]

func _floors() -> Array:
	return ["suelo_c","suelo_c","suelo_b","suelo_a","suelo_d"]

func build(world) -> void:
	W = world
	name = "AtajoArcos"
	W.add_child(self)
	fin_a = Vector2(106.35,322.69)
	fin_b = Vector2(104.53,311.12)
	fout_a = Vector2(64.11,324.96)
	fout_b = Vector2(63.46,335.9)
	_lane()
	_patios()
	home()
	shortcut = Atajo.make(W,"arcos")
	var into := Vector2(fin_b.y-fin_a.y,fin_a.x-fin_b.x).normalized()
	var out := Vector2(fout_a.y-fout_b.y,fout_b.x-fout_a.x).normalized()
	var l: Array = sides[0]
	var r: Array = sides[1]
	gate_in = shortcut.gate(r[0]+into*0.14,l[0]+into*0.14,into)
	gate_out = shortcut.gate(r[-1]-out*0.14,l[-1]-out*0.14,out,true)
	_arcos()
	_terrace()
	_extremadura()
	_street()
	home()
	_commit()
	_garden()
	keep_mouths_free()
	W.sin_muebles.append(Rect2(105,299,13,38))

func _garden() -> void:
	for s in [12.5,35.0]:
		var f := _at(s)
		shortcut.tendedero(f[0]+f[1]*HALF,f[0]-f[1]*HALF,2.1)
	var table := _at(22.5)
	shortcut.mesa(table[0],0.42)
	shortcut.silla(table[0]+table[1]*1.08,1.73,true)
	shortcut.silla(table[0]-table[1]*1.08,-1.12)
	for s in [6.5,15.0,28.5,39.0]:
		var f := _at(s)
		shortcut.maceta(f[0]+f[1]*1.84)
		shortcut.cubo(f[0]-f[1]*1.76,s<20)

func _arcos() -> void:
	var gap := span_on(fin_a,fin_b,false)
	var u := fin_a.direction_to(fin_b)
	var y: float = gate_in.root.position.y
	var w := face(fin_a,fin_b,y)
	var a := gap.x
	var b := gap.y
	# Separate, permanently closed studded garage under the terrace.
	box(0,-0.36,-0.23,a,2.74,0.14,0x743c2a)
	for i in 13:
		var x := 0.22+(a-0.44)*i/12.0
		box(x,0.05,-0.095,0.022,2.56,0.038,0x482c23)
		for j in 4:
			box(x-0.015,0.29+j*0.58,-0.058,0.05,0.05,0.021,IRON)
	box(0,2.58,-0.11,a,0.035,0.064,IRON)
	box(a*0.50,0,-0.08,0.05,2.4,0.04,0x4b2c21)
	for x in [0.0,a-0.34]:
		box(x,-0.42,-0.32,0.34,3.98,0.39,"cal")
		box(x,-0.42,-0.34,0.34,0.91,0.43,0xbd7655)
		box(x-0.04,3.56,-0.38,0.42,0.12,0.51,0x9a5034)
	_text("38",Vector3(0.17,2.88,0.083),44,0x43332a)
	_vado(a-0.165,2.66,0.074)
	box(b,-0.35,-0.25,w-b,2.99,0.26,"ladrillo")
	box(b,2.64,-0.3,w-b,0.10,0.36,"remate")
	# The open fanlight above the leaves stays attached to the jambs.
	box(a,2.4,-0.17,b-a,0.07,0.08,0x503428)
	for i in 11:
		box(a+i*(b-a)/10,2.16,-0.16,0.029,0.25,0.041,IRON)
	box(b,0,-0.04,0.095,4.87,0.11,0x675346)
	_wire(0,3.52,b,4.86,0.54)
	_wire(b,4.86,w,3.68,0.20)
	home()
	for segment: Vector2 in [Vector2(0,a),Vector2(b,w)]:
		var p := fin_a+u*(segment.x+segment.y)*0.5
		solid(Vector3(p.x,y+1.12,p.y),Vector3(segment.y-segment.x,3.02,0.26),-u.angle())

func _wire(x:float, y:float, end:float, high:float, sag:float) -> void:
	var prev := Vector3(x,y,0.13)
	for j in range(1,9):
		var t := j/8.0
		var point := Vector3(lerpf(x,end,t),lerpf(y,high,t)-4*t*(1-t)*sag,0.13)
		bar(prev,point,0.027,0.027,0x342d2a)
		prev = point

func _terrace() -> void:
	var p := Vector2(96.08,323.5)
	var w := face(p,Vector2(96.22,318.5),MapData.height(p))
	box(0,-0.8,-0.65,w,7.6,0.82,"cal")
	box(0,-0.6,0.15,w,0.68,9.42,"suelo_b")
	for i in 2:
		var x := 0.55+i*2.35
		for j in 2:
			var y := 0.13+3.1*j
			box(x-0.07,y,0.16,1.58,2.35,0.09,0x6a4835)
			box(x,y,0.25,1.44,2.25,0.03,0x303a41)
			box(x+0.69,y,0.28,0.06,2.25,0.035,0xb49675)
			box(x,y+1.4-i*0.6,0.29,1.44,0.85+i*0.6,0.05,0x654332)
	box(0,2.88,0.14,w,0.22,1.25,"cal")
	box(0,5.75,0.14,w,0.30,1.25,"cal")
	for i in 28:
		var x := 0.06+i*(w-0.12)/27.0
		box(x,3.1,1.23,0.056,0.88,0.064,0x462e23)
		box(x-0.016,3.34,1.21,0.088,0.32,0.1,0x462e23)
	box(0,3.98,1.18,w,0.095,0.17,0x402a21)
	for x in [0.0,w-0.25]:
		box(x,2.94,1.09,0.25,4.06,0.31,"cal")
	for i in 16:
		for side in [0,1]:
			bar(Vector3(0.25+i*0.28,6.08+side*0.43,1.26),Vector3(0.53+i*0.28,6.51-side*0.43,1.26),0.045,0.065,0xa35834)
	box(0,6.51,1.16,w,0.09,0.22,0xa15030)
	for x in [0.0,w]:
		bar(Vector3(x,6.7,1.22),Vector3(w/2,7.38,1.22),0.36,0.25,"cal")
		bar(Vector3(x,6.84,1.22),Vector3(w/2,7.52,1.22),0.41,0.08,0x9d5436)

	# Roof returns and a shaded canopy tie the balcony back into the existing house.
	for x in [0.0,w]:
		roof([Vector3(x,6.83,-0.6),Vector3(x,6.83,1.42),Vector3(w/2,7.51,1.42),Vector3(w/2,7.51,-0.6)])
	box(0,6.53,0.12,w,0.22,0.17,"cal")
	tri(Vector3(0,6.75,0.28),Vector3(w,6.75,0.28),Vector3(w/2,7.42,0.28),"cal",Vector3.BACK)
	for i in 9:
		box(0.13+i*0.57,5.63,0.14,0.115,0.14,1.27,0x523420)
	for x in [0.35,3.8]:
		box(x,3.12,0.76,0.78,0.23,0.31,0xb4603b)
		for j in 3:
			box(x+0.03+0.24*j,3.35,0.79,0.2,0.14,0.24,0x547239)
			box(x+0.07+0.24*j,3.46,0.86,0.09,0.09,0.08,0xc73134)

func _extremadura() -> void:
	var gap := span_on(fout_a,fout_b,true)
	var y: float = gate_out.root.position.y
	face(fout_a,fout_b,y)
	var a := gap.x
	var b := gap.y
	for x in [a-0.48,b]:
		box(x,-0.43,-0.42,0.48,3.02,0.45,"cal")
	box(a-0.48,2.58,-0.42,b-a+0.96,0.78,0.46,"cal")
	box(a-0.56,3.36,-0.49,b-a+1.12,0.1,0.64,0xb9603e)
	for j in 18:
		box(a+(b-a)*j/17,2.15,-0.155,0.032,0.45,0.038,0x6f7473)
	_text("25",Vector3((a+b)*0.5,2.83,0.057),52,0x362e28)
	_wire(0,4.18,10.96,4.28,0.27)

func _vado(x: float, y: float, z: float) -> void:
	box(x-0.14,y-0.19,z,0.28,0.38,0.018,0xf6efd7)
	for i in 12:
		var angle := TAU*i/12.0
		var point := Vector2.from_angle(angle)*0.103
		var next := Vector2.from_angle(angle+TAU/12)*0.103
		var v := Vector3(x+point.x,y+0.045+point.y,z+0.022)
		var u := Vector3(x+next.x,y+0.045+next.y,z+0.022)
		tri(Vector3(x,y+0.045,z+0.022),v,u,0x294675,Vector3.BACK)
		bar(v,u,0.014,0.019,0xc63325)
	bar(Vector3(x-0.073,y+0.118,z+0.034),Vector3(x+0.073,y-0.028,z+0.034),0.015,0.022,0xd33223)
	_text("VADO",Vector3(x,y-0.114,z+0.024),34,0x2f2922,0.0025)

func _street() -> void:
	for pair in [[fin_b,Vector2(102.59,298.76),-7.76],[Vector2(108.30,335.05),fin_a,-8.96]]:
		var width := face(pair[0],pair[1],pair[2])
		_wire(0,3.25,width,3.22,0.11)
		box(0.22,3.09,0.01,0.22,0.23,0.14,0x655a52)

		if pair[0]==fin_b:
			_text("34",Vector3(width*0.5,2.77,0.039),46,0x412d22)
		else:
			# White metal grille outside the door, and the ribbed sheet of the garage.
			# The openings follow the 11.94 m frontage in casas_calles, not the longer party wall.
			var door := 11.94*0.585
			for i in 10:
				box(door-0.74+0.162*i,0.19,0.065,0.031,2.52,0.032,0xf2eee6)
			for y in [0.22,0.91,2.31,2.68]:
				box(door-0.74,y,0.063,1.49,0.033,0.038,0xf2eee6)
			var gar := 11.94*0.84
			box(gar-1.46,0.06,0.01,2.92,2.66,0.044,0xb1aba3)
			for i in 26:
				box(gar-1.39+i*0.11,0.06,0.052,0.024,2.66,0.023,0xc8c6c1)
			box(gar-1.4,2.38,0.079,2.8,0.27,0.012,0x534b44)
			for i in 19:
				box(gar-1.37+i*0.15,2.38,0.09,0.034,0.27,0.028,0xd3cfc6)
			box(gar-0.025,0.06,0.078,0.05,2.67,0.04,0xd4d0c9)
			_vado(gar-0.65,2.06,0.094)
			_text("40",Vector3(door,2.89,0.043),45,0x59372c)
	var trees := []
	for z in [300.6,308.7,313.1,321.6,328.2,336.65]:
		var p := Vector2(108.04+(z-300.7)*0.152,z)
		face(p,p+Vector2(0.152,1),MapData.height(p))
		box(-0.49,0.033,-0.49,0.98,0.02,0.98,0x71503c)
		for edge in [-0.51,0.46]:
			box(-0.51,0.03,edge,1.02,0.04,0.05,0x968470)
			box(edge,0.03,-0.46,0.05,0.04,0.92,0x968470)
		trees.append([p.x,p.y,4,0.78+0.045*(trees.size()%3),z])
	W.add_trees(trees)

# Spawn only on the first visit. A stolen car leaves its space empty.
func _process(dt: float) -> void:
	cooldown -= dt
	if cooldown>0:
		return
	cooldown = 0.35
	var g = W.get_parent()
	if g.get("player")==null or g.get("props")==null or g.menu==null or g.menu.visible or g.paused or g.indoors:
		return
	if g.player.p.distance_squared_to(fin_a)>14400:
		return
	var p: Vector2 = BAYS[next_bay]
	next_bay += 1
	if next_bay==BAYS.size():
		set_process(false)
	if g.player.p.distance_to(p)<3.0 or g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(p)<4.8):
		return
	var car = preload("res://scripts/car.gd").new()
	g.add_child(car)
	car.setup("panda",0xd2d1c9 if next_bay==1 else 0x8c2824,p,0.15 if next_bay==1 else 0.106)
	car.park()
	g.cars.append(car)
