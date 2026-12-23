extends "res://scripts/atajo_patio.gd"
## Travesía del Rollo 4 to Calle del Rollo 23b. Keep the garage apron
## and the little door in the white wall on either side of the block.
const Rollo = preload("res://scripts/travesia_rollo.gd")
const WOOD := 0x925434
const TRIM := 0x603824
const WIRE := 0x93918a
const RED := 0xb54224

var flock: Node3D
var perches: Array = []
var fright := 0.0
var quiet := 0.0
var clock := 0.0
var clucks := 0
var next_call := 0.0

static func levantar(world) -> Node3D:
	var e = load("res://scripts/atajo_gallinero.gd").new()
	e.build(world)
	return e

func _lane_def() -> Array:
	# Two 20 m arcs, with the straight approaches beyond both facades.
	return [Vector2(-557.638156, 113.727121), -0.34906585,
		[[9.35, 0.0], [14.060343, -0.05], [13.161533, 0.0], [4.635565, 0.05], [8.0, 0.0]]]

func _half_at(run: float, total: float) -> float:
	return HALF - 0.06 * (1.0 - smoothstep(3.0, 7.0, run)) - 0.27 * (1.0 - smoothstep(3.0, 7.0, total - run))

func _left_kinds() -> Array:
	return [[7.0,"cal",2.5,"puerta_verde"], [7.0,"viejo",2.35,"macetas"],
		[8.0,"tapial",2.2,""], [99.0,"ladrillo",2.65,"ventana_reja"]]

func _right_kinds() -> Array:
	return [[6.0,"bloque",2.3,"persiana"], [7.0,"ocre",2.5,"contraventanas"],
		[8.0,"cal",2.4,""], [99.0,"cal",2.7,"puerta_azul"]]

func _floors() -> Array:
	return ["suelo_c","suelo_b","suelo_a","suelo_d","suelo_c"]

func build(world) -> void:
	W = world
	name = "AtajoGallinero"
	W.add_child(self)
	fin_a = Rollo.A
	fin_b = Rollo.B
	fout_a = Vector2(-527.0,89.50)
	fout_b = Vector2(-528.22,82.14)
	house_run = 5.4
	house_g = MapData.height(fin_a.lerp(fin_b, 0.5))
	pass_h = 3.06
	_lane()
	_patios()
	_workshop()
	_henhouse()
	home()
	shortcut = Atajo.make(W, "gallinero")
	var into := Vector2(fin_b.y-fin_a.y,fin_a.x-fin_b.x).normalized()
	var out := Vector2(fout_a.y-fout_b.y,fout_b.x-fout_a.x).normalized()
	var l: Array = sides[0]
	var r: Array = sides[1]
	gate_in = shortcut.gate(r[0] + into * 0.15, l[0] + into * 0.15, into)
	gate_out = shortcut.gate(r[-1] - out * 0.13, l[-1] - out * 0.13, out)
	# Thresholds and tall piers are on the same line as the breakable leaves.
	for gt in [gate_in,gate_out]:
		var axis: Vector2 = gt.along
		var m: Vector2 = gt.mid
		var w: float = gt.half
		face(m,m+axis,gt.root.position.y)
		for edge in [-w-0.09,w]:
			box(edge,-0.23,-0.13,0.09,2.77,0.26,0x776b59)
		box(-w,2.18,-0.11,2*w,0.37,0.22,0x655a4e)
		for j in 9:
			box(-w+0.12+j*(2*w-0.24)/8,2.19,-0.125,0.045,0.36,0.25,IRON)
		if is_same(gt,gate_out):
			box(-w-0.13,2.55,-0.15,2*w+0.26,0.67,0.28,"cal")
			box(-w-0.16,3.22,-0.19,2*w+0.32,0.085,0.36,"remate")
	home()
	_commit()
	_garden()
	_flock()
	keep_mouths_free()

func _workshop() -> void:
	# Lean-to roof turning with the garage, above the suspended tools.
	var a: Vector2 = sides[0][0]
	var b: Vector2 = sides[1][0]
	var y := house_g+pass_h
	for s in [1.0,2.5,4.0,5.55]:
		var q := _at(s)
		var c: Vector2 = q[0]+q[1]*2.48
		var d: Vector2 = q[0]-q[1]*2.48
		var v := Vector3(a.x,y,a.y)
		var w := Vector3(b.x,y,b.y)
		var u := Vector3(c.x,y,c.y)
		var t := Vector3(d.x,y,d.y)
		quad(v,w,t,u,0x746657,Vector3.DOWN)
		quad(v,w,t,u,"remate",Vector3.UP)
		bar(u-Vector3.UP*0.08,t-Vector3.UP*0.08,0.14,0.16,TRIM)
		a = c
		b = d
	# A bike leaning against the left wall, with spokes, chain and rack.
	_wall_frame(2.9,1)
	for x in [-0.62,0.62]:
		var hub := Vector3(x,0.37,0.18)
		for j in 16:
			var u := Vector3(cos(j*PI/8),sin(j*PI/8),0)
			var v := Vector3(cos((j+1)*PI/8),sin((j+1)*PI/8),0)
			bar(hub+u*0.325,hub+v*0.325,0.05,0.052,IRON)
			bar(hub,hub+u*0.305,0.011,0.011,WIRE)
	var pedal := Vector3(-0.15,0.34,0.19)
	var seat := Vector3(-0.29,0.92,0.19)
	var fork := Vector3(0.43,0.83,0.19)
	var rear := Vector3(-0.62,0.37,0.19)
	for pair in [[rear,pedal],[rear,seat],[pedal,seat],[seat,fork],[pedal,fork],[Vector3(0.62,0.37,0.19),fork]]:
		bar(pair[0],pair[1],0.046,0.046,0x247573)
	bar(fork,Vector3(0.38,1.08,0.19),0.032,0.032,WIRE)
	box(0.35,1.06,0.0,0.05,0.05,0.46,IRON)
	box(-0.45,0.92,0.12,0.27,0.065,0.15,IRON)
	ball(pedal,0.086,IRON)
	box(-0.97,0.74,0.09,0.6,0.03,0.18,IRON)
	_wall_frame(2.85,-1)
	box(-1.0,0.96,0,2.0,0.95,0.06,WOOD)
	for j in 6:
		var x := -0.8+j*0.31
		var h := 0.37+0.07*(j%3)
		box(x,1.76-h,0.07,0.055,h,0.06,0xd09c5f if j%2 else RED)
		box(x-0.074,1.71,0.066,0.205,0.09,0.078,IRON)
		if j%2:
			box(x-0.025,1.77,0.07,0.1,0.046,0.08,WOOD)
	for j in 3:
		drum(Vector3(-0.55,0.045+j*0.205,0.38),0.36,0.36,0.195,0x272525,16)
	drum(Vector3(-0.55,0.65,0.38),0.19,0.19,0.007,0x100f10)
	home()

# The wall's +z points into the yard. All fittings stay outside the car's path.
func _wall_frame(run: float, side: int) -> void:
	var q := _at(run)
	var p: Vector2 = q[0]+q[1]*_half_at(run,runs[-1])*side
	face(p,p+q[2]*side,MapData.height(p))

func _henhouse() -> void:
	_wall_frame(22.5,-1)
	for j in 13:
		box(-1.56+j*0.24,-0.15,0.04,0.235,1.8,0.07,WOOD if j%2 else 0xa96437)
	for x in [-1.57,-0.19,1.48]:
		box(x,-0.18,0.55,0.10,1.68,0.10,TRIM)
	for y in [0.19,1.34]:
		box(-1.59,y,0.56,3.2,0.10,0.1,TRIM)
	for j in 6:
		box(-1.53+0.23*j,0.26,0.555,0.223,1.08,0.06,0xc0864c)
	box(-1.22,0.3,0.62,0.68,0.71,0.02,0x302117)
	bar(Vector3(-0.88,0.30,0.61),Vector3(-0.88,0.03,1.12),0.58,0.045,WOOD)
	for j in 5:
		box(-1.17,0.29-j*0.048,0.62+j*0.095,0.58,0.035,0.04,TRIM)
	# Welded wire, straw and eggs behind the mesh.
	for j in 13:
		box(-0.1+j*0.13,0.28,0.61,0.012,1.07,0.012,WIRE)
	for j in 8:
		box(-0.1,0.35+j*0.13,0.61,1.6,0.012,0.012,WIRE)
	box(-0.14,0.21,0.12,1.71,0.11,0.48,0xb9853d)
	for x in [0.25,0.98]:
		ball(Vector3(x,0.36,0.38),0.27,0xdead57,0.35)
		for i in 3:
			ball(Vector3(x-0.093+i*0.093,0.46,0.42),0.058,0xffefd0,1.25,8,4)
	for j in 20:
		var x := -1.7+j*0.175
		bar(Vector3(x,1.74,0),Vector3(x,1.49,0.87),0.18,0.09,0xa13d28 if j%2 else 0xbf5334)
	bar(Vector3(-1.78,1.44,0.86),Vector3(1.78,1.44,0.86),0.09,0.12,TRIM)
	drum(Vector3(1.78,0.06,0.44),0.26,0.27,0.09,RED)
	drum(Vector3(1.78,0.15,0.44),0.17,0.14,0.29,0xe8e5ce)
	ball(Vector3(1.78,0.44,0.44),0.14,0xe8e5ce,0.56)
	home()

func _garden() -> void:
	var s = shortcut
	for at in [8.5,29.3]:
		var q := _at(at)
		s.tendedero(q[0]+q[1]*2.26,q[0]-q[1]*2.26,2.0)
	var t := _at(14.0)
	var mc: Vector2 = t[0]
	var ms: Vector2 = t[1]
	var mt: Vector2 = t[2]
	s.mesa(mc,atan2(mt.x,mt.y))
	s.silla(mc+ms*0.95,atan2(-ms.x,-ms.y))
	s.silla(mc-ms*0.95,atan2(ms.x,ms.y))
	s.silla(mc+mt*0.95,atan2(-mt.x,-mt.y),true)
	for k in [6.2,9.7,11.5,16.3,18.1,26.8,30.7,32.8]:
		var q := _at(k)
		var by: Vector2 = q[0]+q[1]*(1.82 if int(k)%2 else -1.82)
		if k == 6.2 or k == 30.7:
			s.cubo(by,true)
		else:
			s.maceta(by)

# The hens have no physics bodies. One update for the whole flock, only
# near the coop. Each has a clear patch of wall to run to in either rush.
func _flock() -> void:
	flock = Node3D.new()
	flock.name = "Gallinas"
	add_child(flock)
	var q := _at(22.5)
	var p: Vector2 = q[0]
	flock.position = Vector3(p.x,MapData.height(p),p.y)
	var colours := [[0xfff0ce,0xd8ad76],[0xcc6523,0x793418],[0x453533,0x252631],
		[0xfffaf0,0xe7d2ab],[0xb34824,0x49271c]]
	for i in colours.size():
		var hen := Node3D.new()
		flock.add_child(hen)
		var base: int = colours[i][0]
		var dark: int = colours[i][1]
		for part in [
			[base,0,0.26,0,0.16,0.16,0.22],
			[dark,0,0.37,-0.18,0.105,0.115,0.09],
			[base,0,0.434,0.14,0.116,0.14,0.116],
			[0xdb2417,0,0.581,0.138,0.032,0.05,0.083],
			[0xd52718,0,0.393,0.235,0.032,0.054,0.032],
			[0xffad25,0,0.452,0.266,0.045,0.032,0.059]]:
			hen.add_child(Parts.part("ball",part[0],Vector3(part[1],part[2],part[3]),Vector3(part[4],part[5],part[6])))
		for sign_ in [-1,1]:
			hen.add_child(Parts.part("ball",dark,Vector3(sign_*0.13,0.275,-0.025),Vector3(0.055,0.09,0.135)))
			hen.add_child(Parts.part("ball",0x211c19,Vector3(sign_*0.092,0.484,0.193),Vector3.ONE*0.02))
			hen.add_child(Parts.part("box",0xe59428,Vector3(sign_*0.061,0.086,0),Vector3(0.025,0.166,0.026)))
			hen.add_child(Parts.part("box",0xe59428,Vector3(sign_*0.061,0.012,0.027),Vector3(0.05,0.024,0.093)))
		Parts.merge_under(hen,[],true)
		var home_p: Vector2 = p+q[2]*(i-2)*0.82+q[1]*[0.28,-0.57,0.88,-0.22,0.48][i]
		var safe: Vector2 = p+q[2]*[ -2.55,-1.0,0.28,2.38,1.66 ][i]+q[1]*[1.92,1.94,1.88,-1.89,1.99][i]
		perches.append([home_p,safe])
	_animate_hens(0.0)
	flock.visible = false

func _process(dt: float) -> void:
	if shortcut == null or shortcut.game == null or shortcut.game.get("player") == null:
		return
	var me: Vector2 = shortcut._player_p()
	var d := me.distance_squared_to(Vector2(flock.position.x,flock.position.z))
	if d > 32*32:
		if flock.visible:
			flock.visible = false
			quiet = 0.0
			fright = 0.0
			clucks = 0
		return
	flock.visible = true
	var rush: bool = shortcut.game.in_car != null or shortcut.game.get("recadera") != null and shortcut.game.recadera.on_motorbike()
	if d < (13*13 if rush else 5*5):
		if quiet <= 0.0 and fright < 0.2:
			clucks = 5
			next_call = 0.0
		quiet = 1.65
	quiet = maxf(0.0,quiet-dt)
	if clucks > 0:
		next_call -= dt
		if next_call <= 0.0:
			clucks -= 1
			Sfx.beep(810.0 if clucks%2 else 675.0,0.09,1,-14.0,-365.0)
			Sfx.beep(1620.0 if clucks%2 else 1350.0,0.071,2,-20.0,-730.0)
			next_call = 0.23 if clucks == 2 else 0.104
	_animate_hens(dt)

func _animate_hens(dt: float) -> void:
	clock += dt
	fright = move_toward(fright,1.0 if quiet > 0 else 0.0,dt*(3.25 if quiet > 0 else 0.65))
	for i in perches.size():
		var hen := flock.get_child(i) as Node3D
		var a: Vector2 = perches[i][0]
		var b: Vector2 = perches[i][1]
		var p := a.lerp(b,fright)
		var flight := sin(fright*PI)
		var wave := clock*3.1+i*3.6
		var peck := pow(maxf(0.0,sin(wave)),6)*(1.0-fright)
		var hop := flight*(0.14+0.12*absf(sin(clock*24+i)))
		hen.position = Vector3(p.x,MapData.height(p)+0.04+hop,p.y)-flock.position
		hen.rotation = Vector3(0.85*peck,atan2(b.x-a.x,b.y-a.y)+(PI if quiet<=0.0 else 0.0)+sin(wave*0.38)*0.47,flight*0.23*sin(clock*34.0+i))
