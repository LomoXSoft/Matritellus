extends "res://scripts/obra.gd"
## Belén del barrio. El muro del solar queda detrás del portal.
## La fachada mira al sur, hacia Silos de la Magdalena y la calle del Florido.
const Plaza = preload("res://scripts/frentes_urbanos.gd")
const SITE := Vector2(-518.4,-400.65)
const OCHRE := 0xd79c62
const SANDSTONE := 0xf3cb8b
const WOOD := 0x7f442b
const HAY := 0xe7b655
const IVORY := 0xffefcf
const BLUE := Color("71bfff")

func build(lights) -> void:
	global_transform = Transform3D(Basis.IDENTITY,MapData.at(SITE,0.10))
	body = StaticBody3D.new()
	add_child(body)
	var wires = lights._group(self,Vector3.ZERO)
	_facade(lights)
	_backdrop()
	_mystery()
	_oven(lights)
	_stall()
	_sky(lights)
	# El brocal y la polea son los de la plaza durante todo el año.
	var rim := to_local(MapData.at(Plaza.MAG_WELL,0.905))
	_jug(rim+Vector3(0,0,0.67),0.17)
	lights._finish(wires,74)
	_commit()
	for m in get_children():
		if m is MeshInstance3D:
			m.visibility_range_end = 68
			m.visibility_range_end_margin = 5
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

func _block(mid: Vector3,size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	shape.position = mid
	body.add_child(shape)

# No dejar al jugador dentro del decorado si comienza la fiesta aquí.
func clear_entry(player) -> void:
	var at := to_local(MapData.at(player.p))
	for shape in body.get_children():
		var delta: Vector3 = (at-shape.position).abs()
		var half: Vector3 = shape.shape.size*0.5
		if delta.x<half.x+0.4 and delta.z<half.z+0.4:
			var front := to_global(Vector3(0,0,3.65))
			player.p = Vector2(front.x,front.z)
			player.sync()
			return

func _facade(lights) -> void:
	# Losas pintadas y almenas del decorado de los vecinos.
	box(-3.43,-0.23,-1.62,6.86,3.54,0.23,OCHRE)
	box(-2.01,2.81,-1.43,4.02,0.15,1.63,WOOD)
	box(-1.97,2.88,-0.16,3.94,0.44,0.32,SANDSTONE)
	for i in 11:
		box(-1.89+0.36*i,3.31,-0.16,0.18,0.23,0.32,SANDSTONE)
	for side in [-1,1]:
		var x: float = side*2.68
		cbox(Vector3(x,1.81,-0.58),Vector3(1.62,4.1,2.06),OCHRE)
		for j in 10:
			var start := -0.8
			for i in 4:
				var end := minf(0.8,start+(0.31 if i==0 and j%2 else 0.62))
				if end>start:
					box(x+start,0.36*j,0.439,end-start-0.012,0.349,0.023,SANDSTONE if (i+j)%3 else 0xecc086)
				start = end
		cbox(Vector3(x,3.75,-0.58),Vector3(1.79,0.28,2.21),SANDSTONE)
		for i in 5:
			for z in [-1.57,0.41]:
				cbox(Vector3(x+(i-2)*0.396,4.01,z),Vector3(0.205,0.27,0.22),SANDSTONE)
			if i in [1,2,3]:
				for dx in [-0.77,0.77]:
					cbox(Vector3(x+dx,4.01,-1.57+i*0.495),Vector3(0.22,0.27,0.22),SANDSTONE)
		# Ventanucos de celofán con celosía de rombos.
		var p := Vector3(x,2.63,0.477)
		for k in 13:
			var a := PI*k/13
			var b := PI*(k+1)/13
			var u := Vector3(cos(a),sin(a),0)
			var v := Vector3(cos(b),sin(b),0)
			bar(p+u*0.405,p+v*0.405,0.09,0.105,WOOD)
			lights._face(1,p+u*0.38,p+v*0.38,p+Vector3(v.x*0.38,-0.65,0),p+Vector3(u.x*0.38,-0.65,0),Color("bf85ff"))
		for dx in [-0.4,0.4]:
			cbox(p+Vector3(dx,-0.34,0),Vector3(0.08,0.7,0.09),WOOD)
		cbox(p+Vector3(0,-0.69,0),Vector3(1,0.1,0.18),WOOD)
		for s in [-1,1]:
			for h in [-0.9,-0.5,-0.1,0.3]:
				var lo := maxf(-0.38,-0.66-h)
				var hi := minf(0.38,(sqrt(2*0.38*0.38-h*h)-h)/2) if h>-0.38 else 0.38
				bar(p+Vector3(lo*s,lo+h,0.04),p+Vector3(hi*s,hi+h,0.04),0.034,0.034,0x542e39)
		# Arco de entrada, con el nacimiento a la vista.
		cbox(Vector3(side*1.72,1.44,0),Vector3(0.56,2.89,0.32),SANDSTONE)
		for j in 6:
			cbox(Vector3(side*1.47,0.26*j+0.12,0.172),Vector3(0.24,0.249,0.15),0xa15a36)
	for i in 20:
		var a := PI*i/20
		var b := PI*(i+1)/20
		var p := Vector3(1.46*cos(a),1.55+1.29*sin(a),0.18)
		var q := Vector3(1.46*cos(b),1.55+1.29*sin(b),0.18)
		quad(p,q,Vector3(q.x,2.98,0.18),Vector3(p.x,2.98,0.18),SANDSTONE,Vector3.BACK)
		bar(p,q,0.18,0.24,0xc17a45 if i%2 else 0xaa5831)
	_block(Vector3(0,1.76,-0.54),Vector3(6.96,4.05,2.16))

# Un cielo de papel pintado y dos filas de casitas recortadas en cartón.
func _backdrop() -> void:
	box(-1.9,0,-1.38,3.8,2.88,0.045,0x25325b)
	for i in 36:
		var p := Vector3(1.7*sin(i*7.9),1.2+1.57*fposmod(i*0.618,1.0),-1.32)
		var r := 0.049 if i%5==1 else 0.022
		cbox(p,Vector3(0.017,r*2,0.011),IVORY)
		cbox(p,Vector3(r*1.52,0.017,0.011),IVORY)
	for row in 2:
		for i in 11:
			var x := (i-5)*0.346+row*0.092
			var h := 0.84+0.33*sin(i*8+row)+absf(x)*0.24-0.38*row
			var z := -1.27+0.094*row
			var color := 0x6a5877 if row==0 else 0x433147
			box(x-0.178,0,z,0.356,h,0.077,color)
			if i%3==row: ball(Vector3(x,h,z+0.047),0.166,color,0.93,8,4)
			for j in 2:
				box(x-0.109+j*0.148,h-0.176,z+0.079,0.052,0.092,0.012,0xf5bd69 if (i+j)%3 else 0x221f36)

func _mystery() -> void:
	box(-1.86,-0.16,-1.41,3.72,0.25,2.06,0xc39142)
	for i in 104:
		var a := Vector3(sin(i*2.41)*1.61,0.099,cos(i*5.2)*0.85-0.37)
		bar(a,a+Vector3(cos(i),0,sin(i))*0.17,0.029,0.014,HAY if i%3 else IVORY)
	_figure(Vector3(-0.61,0.09,-0.49),0x3574af,IVORY,0.89,false)
	_figure(Vector3(0.62,0.09,-0.59),0x45786a,0xc66934,1.09,true)
	bar(Vector3(1.06,0.1,-0.25),Vector3(1.15,1.74,-0.27),0.048,0.048,WOOD)
	for x in [-0.27,0.27]:
		for s in [-1,1]:
			bar(Vector3(x,0.09,0.2+s*0.22),Vector3(x,0.48,0.2-s*0.22),0.053,0.058,WOOD)
	cbox(Vector3(0,0.39,0.2),Vector3(0.81,0.15,0.45),0xa45e32)
	ball(Vector3(0,0.47,0.2),0.36,HAY,0.24)
	_xf = Transform3D(Basis.IDENTITY.scaled(Vector3(1.59,1,1)),Vector3(0.068,0.59,0.2))
	ball(Vector3.ZERO,0.149,IVORY)
	_xf = Transform3D.IDENTITY
	ball(Vector3(-0.19,0.62,0.21),0.145,0xffc798)
	for s in [-1,1]:
		ball(Vector3(-0.19+s*0.049,0.65,0.346),0.016,0x372336,1,6,4)
		_sheep(Vector3(s*1.18,0.09,0.19),-s)

func _figure(p: Vector3,robe: int,cloth: int,k: float,beard: bool) -> void:
	_xf = Transform3D(Basis(Vector3.UP,-signf(p.x)*0.39).scaled(Vector3.ONE*k),p)
	drum(Vector3.ZERO,0.363,0.203,0.86,robe)
	drum(Vector3.UP*0.07,0.361,0.35,0.05,HAY)
	drum(Vector3.UP*0.54,0.279,0.27,0.061,WOOD)
	ball(Vector3(0,1.13,-0.06),0.345,cloth,1.09)
	ball(Vector3(0,1.12,0.078),0.287,0xffc695)
	if beard: ball(Vector3(0,0.98,0.106),0.271,0x633626,0.74)
	for s in [-1,1]:
		bar(Vector3(s*0.24,0.86,0),Vector3(s*0.14,0.65,0.36),0.166,0.18,robe)
		ball(Vector3(s*0.115,0.65,0.378),0.091,0xffc695)
		ball(Vector3(s*0.105,1.134,0.347),0.041,0x321f2a,1.32,8,5)
		ball(Vector3(s*0.098,1.154,0.381),0.012,IVORY,1,6,4)
		bar(Vector3(s*0.269,1.26,0.16),Vector3(s*0.32,0.82,0.105),0.13,0.19,cloth)
	drum(Vector3.UP*1.297,0.349,0.31,0.084,HAY)
	_xf = Transform3D.IDENTITY

func _sheep(p: Vector3,s: int) -> void:
	for x in [-0.12,0.12]:
		for z in [-0.11,0.11]:
			cbox(p+Vector3(x,0.12,z),Vector3(0.063,0.24,0.065),WOOD)
	ball(p+Vector3.UP*0.316,0.253,IVORY,0.88)
	var head := p+Vector3(0.146*s,0.39,0.17)
	ball(head,0.157,0x654438,1.12)
	for dx in [-1,1]:
		ball(head+Vector3(dx*0.148,0.05,0),0.074,WOOD,0.6)
		ball(head+Vector3(dx*0.059,0.02,0.144),0.031,IVORY,1,7,5)
		ball(head+Vector3(dx*0.059+s*0.007,0.02,0.166),0.019,0x23182a,1,7,5)
	ball(head+Vector3.UP*0.136,0.139,IVORY,0.63)

func _jug(p: Vector3,r: float) -> void:
	ball(p+Vector3.UP*r, r,0xb45630,1.08)
	drum(p+Vector3.UP*r*1.6,r*0.52,r*0.38,r*0.82,0xdd733b,9)
	drum(p+Vector3.UP*r*2.36,r*0.54,r*0.54,r*0.16,OCHRE,9)
	drum(p+Vector3.UP*r*2.51,r*0.32,r*0.32,0.008,WOOD,9)
	for s in [-1,1]:
		bar(p+Vector3(s*0.39,2.18,0)*r,p+Vector3(s*0.94,1.19,0)*r,0.04,0.039,OCHRE)

func _table(p: Vector3,w: float) -> void:
	for s in [-1,1]:
		for z in [-0.39,0.39]:
			cbox(p+Vector3(s*(w/2-0.1),0.38,z),Vector3(0.09,1.09,0.09),WOOD)
		cbox(p+Vector3(0,0.24,s*0.39),Vector3(w,0.082,0.04),WOOD)
	cbox(p+Vector3.UP*0.91,Vector3(w,0.093,0.97),OCHRE)

func _oven(lights) -> void:
	var p := Vector3(-4.83,0,1.39)
	_table(p,1.83)
	var base := p+Vector3(-0.2,0.957,0)
	# Sólo la cúpula queda por encima del tablero.
	for i in 6:
		var a := PI*i/12
		var b := PI*(i+1)/12
		drum(base+Vector3.UP*(0.62*sin(a)),0.51*cos(a),0.51*maxf(0,cos(b)),0.62*(sin(b)-sin(a)),IVORY,16)
	for i in 5:
		var log_start := p+Vector3(-0.49+i*0.22,0.32,-0.41)
		bar(log_start,log_start+Vector3(0.06,0.01,0.88),0.195,0.14,WOOD if i%2 else 0x9b5631,0.19)
		bar(log_start+Vector3(0.06,0.01,0.88),log_start+Vector3(0.06,0.01,0.89),0.15,0.105,0xc3894e,0.19)
	drum(base+Vector3.UP*0.45,0.096,0.096,0.76,IVORY)
	drum(base+Vector3.UP*1.19,0.134,0.134,0.073,0xb75236)
	var mouth := base+Vector3(0,0.11,0.485)
	cbox(mouth,Vector3(0.58,0.21,0.065),0x38222a)
	for i in 12:
		var a := PI*i/12
		var b := PI*(i+1)/12
		var u := mouth+Vector3(cos(a),sin(a),0)*0.303
		var v := mouth+Vector3(cos(b),sin(b),0)*0.303
		tri(mouth,u,v,0x38222a,Vector3.BACK)
		bar(u,v,0.116,0.091,0xbe613a if i%2 else 0xe5894e)
	for j in 5:
		var q := mouth+Vector3((j-2)*0.072,-0.047,0.05)
		lights._line(q,q+Vector3(0.024,0.12+0.07*(j%3),0),0.043,Color("ff6022"))
		lights._line(q,q+Vector3(-0.01,0.087,0.01),0.026,lights.AMBER)
	_jug(p+Vector3(0.55,0.965,0.15),0.143)
	_block(p+Vector3.UP,Vector3(1.86,2.2,1.16))

func _stall() -> void:
	var p := Vector3(5.33,0,0.14)
	_table(p,2.78)
	cbox(p+Vector3(0,0.54,0.491),Vector3(2.78,0.86,0.045),0xeecf9e)
	for i in 17:
		cbox(p+Vector3((i-8)*0.16,0.54,0.519),Vector3(0.036,0.86,0.01),0xc99365)
	for s in [-1,1]:
		cbox(p+Vector3(1.33*s,1.16,0),Vector3(0.08,2.71,0.085),WOOD)
		bar(p+Vector3(-1.61,2.19,0.82*s),p+Vector3(1.61,2.19,0.82*s),0.064,0.17,IVORY)
		for i in 13:
			var a := p+Vector3((i-6)*0.25,2.52,0)
			bar(a,a+Vector3(0,-0.28,s*0.84),0.25,0.05,0xba5241 if i%2 else IVORY)
	for j in 4:
		var tray := p+Vector3((j-1.5)*0.62,0.96,0)
		drum(tray,0.195,0.278,0.122,WOOD,10)
		for i in 7:
			var a := TAU*i/7
			ball(tray+Vector3(0.162*cos(a),0.156,0.162*sin(a)),0.089,[0xc3412a,0xe89c31,0x80a542,0xffdb91][j],1,7,4)
		ball(tray+Vector3.UP*0.212,0.115,[0xcf492a,0xf5ae43,0x95bf53,0xf2bc69][j])
	_block(p+Vector3.UP*1.1,Vector3(2.8,2.52,1.02))

func _sky(lights) -> void:
	# Los dos mástiles sujetan las guirnaldas a las torres.
	for s in [-1,1]:
		cbox(Vector3(s*3.22,3.98,0),Vector3(0.06,2.5,0.06),WOOD)
		var prev := Vector3(3.22*s,5.21,0)
		var end := Vector3(-s*3.22,5.08,0.02)
		for i in range(1,27):
			var t := i/26.0
			var q := Vector3(3.22*s,5.21,0).lerp(end,t)-Vector3.UP*(1.7*t*(1-t))
			lights._line(prev,q,0.009,lights.WIRE,false)
			lights._line(q,q-Vector3.UP*0.057,0.027,BLUE if s==1 else lights.WARM)
			prev = q
	var star := Vector3(-0.49,4.13,0.49)
	lights._star(star,0.78,BLUE,0.032)
	for i in 3:
		var prev := star+Vector3(0.46,0.13*i-0.14,0)
		for j in range(1,10):
			var t := j/9.0
			var q := star+Vector3(0.46+1.79*t,0.13*i-0.14+0.69*t-(0.52+i*0.24)*t*t,0)
			lights._line(prev,q,0.018,BLUE)
			prev = q
