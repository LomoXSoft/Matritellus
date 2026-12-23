extends "res://scripts/obra.gd"

# El extremo de la tapia contiguo a Zaragoza 60. El resto de la finca da a la travesía.
const Indoor = preload("res://scripts/boyo_dentro.gd")
const ALU := 0xc3c6c3
const GREEN := 0x126455
const RED := 0xab3344
const GOLD := 0xe9b52d
var tienda
var door: Vector2
var is_open := false
var daytime := Node3D.new()
var closed := Node3D.new()
var letters: Label3D
var legend: Label3D

func build(world, hd: Dictionary) -> void:
	W = world
	name = "Boyo"
	var axis := Vector2(hd.u[0],hd.u[1]).normalized()
	var out := Vector2(-axis.y,axis.x)
	var origin := Vector2(hd.o[0],hd.o[1])
	door = origin+axis*2.59+out*.27
	level = MapData.height(door)
	transform = Transform3D(Basis(Vector3.UP,-axis.angle()),Vector3(origin.x,level,origin.y))
	W.add_child(self)
	var top: float = hd.base+hd.h-level
	# El mismo cerramiento y tejado de la casa siguen detrás del escaparate.
	_mats["brick"] = Tex.mat("red_brick_03",Color(1.16,.9,.79))
	_mats["acera"] = W._tmat(0xe4e0d7,"pavement",1.56)
	# El bordillo queda a ras de la calle y sigue su pendiente en el umbral.
	# Desde la esquina del 60 hasta la junta con la siguiente tapia.
	for i in 32:
		var step := (12.37+6.66)/32.0
		var x := -12.37+i*step
		for strip in [[-.03,1.04,"acera"],[1.04,1.15,"granite"]]:
			var a: float = strip[0]
			var b: float = strip[1]
			quad(Vector3(x,ground(x,a)+.025,a),Vector3(x,ground(x,b)+.025,b),
				Vector3(x+step,ground(x+step,b)+.025,b),Vector3(x+step,ground(x+step,a)+.025,a),strip[2],Vector3.UP)
	box(.01,-.55,.006,5.17,top+.51,.075,"brick")
	box(.01,-.55,.082,5.17,1.19,.051,"granite")
	box(0,top-.14,.03,5.2,.15,.37,0xaa9580)
	for i in 32:
		bar(Vector3(.08+i*.162,top+.05,.03),Vector3(.08+i*.162,top-.02,.42),.145,.112,0xa44b2e if i%3 else 0xc36537)
	# Acometida a la unidad de aire y sardinel sobre el escaparate.
	for i in 40:
		box(.75+i*.092,2.52,.083,.086,.21,.019,[0xb65938,0xc1643e,0x9e4d32][i%3])
	bar(Vector3(.0,top-.24,.106),Vector3(2.74,top-.37,.106),.023,.024,0x393435)
	bar(Vector3(2.74,top-.37,.106),Vector3(5.04,top-.26,.106),.023,.024,0x393435)
	box(5.02,3.18,.096,.043,top-3.43,.05,0x413b32)
	box(4.99,3.07,.088,.106,.157,.068,ALU)
	box(.96,.0,.135,3.26,2.52,.045,0x243239)
	box(.93,-.21,.12,3.32,.306,.27,"granite")
	for x in [.95,1.77,2.56,3.35,4.16]:
		box(x,.085,.19,.055,2.46,.06,ALU)
	for y in [.08,.44,2.23,2.47]:
		box(.95,y,.19,3.26,.055,.06,ALU)
	box(.97,.1,.18,3.2,.35,.025,ALU)
	for x in [1.01,3.43]:
		for i in 4:
			box(x,.52+.38*i,.19,.7,.033,.062,0xe7d2ab)
			for j in 4:
				box(x+.025+.167*j,.56+.38*i,.184,.128,.145+.045*((i+j)%4),.051,[0xe0b424,0xbd4538,0x39938d,0xddddc2,0x53789a][(j+2*i)%5])
	box(1.34,2.79,.084,2.51,.61,.145,GOLD)
	box(1.37,2.82,.228,2.45,.55,.013,0x1e2022)
	letters = _sign("B O Y O",3.197,76,.0052,0xe33532)
	legend = _sign("ARTÍCULOS DE 100, 300 Y MÁS",2.932,38,.00375,0xffdb53)
	ball(Vector3(3.57,3.19,.25),.127,0xeee9cf,1.0,12,8)
	for ij in [Vector2.ZERO,Vector2(.079,.067),Vector2(-.076,.069),Vector2(.076,-.073),Vector2(-.079,-.067)]:
		ball(Vector3(3.57+ij.x,3.19+ij.y,.36-ij.length()*.38),.038,0x1c2426,1,6,4)
	ball(Vector3(1.61,3.28,.27),.055,0xf5c299)
	drum(Vector3(1.61,3.056,.27),.095,.035,.18,0xed8d9b)
	# Condensador en las dos escuadras de la esquina.
	box(4.21,2.7,.095,.85,.66,.35,0xebe6d9)
	_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(4.53,3.025,.446))
	drum(Vector3.ZERO,.248,.248,.025,0x24262a,24)
	_xf = Transform3D.IDENTITY
	for i in 14:
		var theta := i*PI/14
		var d := Vector3(cos(theta),sin(theta),0)*.24
		var c := Vector3(4.53,3.025,.491)
		bar(c-d,c+d,.011,.012,0x797d80)
	for i in 5:
		var d := Vector3(cos(i*TAU/5),sin(i*TAU/5),0)*.17
		ball(Vector3(4.53,3.025,.425)+d*.74,.061,0x55595a,.94,12,6)
	box(4.85,3.03,.446,.14,.048,.009,0x287796)
	for x in [4.38,4.95]:
		box(x,2.65,.08,.04,.05,.4,ALU)
		bar(Vector3(x,2.31,.1),Vector3(x,2.66,.434),.04,.04,ALU)
	_commit()
	add_child(closed)
	add_child(daytime)
	_grate(1.0,3.16,18)
	box(2.62,1.07,.26,.04,.26,.043,0x8e9293)
	_awning(.26)
	_commit_merged(closed)
	_grate(.89,.17,4)
	_grate(4.12,.17,4)
	_awning(.83)
	box(1.835,.105,.251,1.51,2.12,.012,0x533627)
	box(1.84,.126,.266,1.50,1.98,.01,0x63554a)
	# Mostrador y estantes al fondo, vistos entre las hojas de cristal.
	box(1.84,1.61,.278,1.50,.49,.01,0x9b8063)
	box(2.04,1.907,.294,1.10,.055,.018,0xffedb5)
	for j in 3:
		box(1.89,.88+j*.227,.283,1.4,.035,.02,0xb38a5b)
		for i in 12:
			box(1.89+i*.117,.925+j*.227,.284,.094,.084+.024*((i+j)%4),.022,[0x9d4240,0x486658,0xd1a350,0x948b72,0x575778][(i+j*3)%5])
	box(1.84,.12,.287,1.50,.5,.022,0xaf9270)
	box(1.86,.52,.313,.76,.35,.017,0x226052)
	box(1.84,.86,.314,.81,.043,.032,0xf2cc82)
	box(1.96,.904,.315,.29,.145,.023,ALU)
	for x in [1.84,3.299]:
		box(x,.13,.345,.043,2.05,.049,ALU)
	_commit_merged(daytime)
	tienda = Indoor.new()
	tienda.build(W,"Boyo",door,spot(2.59,1.35),atan2(out.x,out.y),Vector2(3850,2450))
	set_open(false)
	_process(0.0)

func _sign(s: String, y: float, px: int, scale_px: float, tint: int) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = px
	l.pixel_size = scale_px
	l.modulate = Parts.col(tint)
	l.outline_size = 0
	l.double_sided = false
	l.position = Vector3(2.59,y,.25)
	l.visibility_range_end = 48
	add_child(l)
	return l

func _grate(x: float,w: float,count: int) -> void:
	var step := w/count
	for i in count+1:
		box(x+step*i,.095,.314,.021,2.39,.025,ALU)
		if i==count: break
		for j in 4:
			for flip in [0,1]:
				bar(Vector3(x+step*(i+flip),.11+.59*j,.336),Vector3(x+step*(i+1-flip),.69+.59*j,.336),.014,.015,ALU)

func _awning(depth: float) -> void:
	for i in 20:
		var x := .75+i*.184
		var col := RED if i%2 else GREEN
		quad(Vector3(x,2.74,.092),Vector3(x+.184,2.74,.092),Vector3(x+.184,2.56,depth),Vector3(x,2.56,depth),col,Vector3.UP)
		box(x,2.44,depth,.184,.125,.014,col)
		ball(Vector3(x+.092,2.44,depth),.092,col,.42,8,4)
	box(.72,2.555,depth,3.74,.025,.025,ALU)
	for x in [.86,4.32]:
		bar(Vector3(x,1.98,.13),Vector3(x,2.55,depth),.025,.026,ALU)

func open_at(day: int,hour: float) -> bool:
	return golismeo() or (day!=6 and ((hour>=9 and hour<14) or (hour>=17 and hour<21)))

func set_open(on: bool) -> void:
	is_open = on
	tienda.open = on
	closed.visible = not on
	daytime.visible = on
	letters.no_depth_test = false
	letters.shaded = not on
	legend.shaded = not on

func _process(_dt: float) -> void:
	var game = W.get_parent()
	if game!=null and "clock" in game and "weekday" in game:
		var now := open_at(game.weekday,game.clock)
		if now!=is_open: set_open(now)
