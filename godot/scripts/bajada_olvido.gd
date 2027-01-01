extends "res://scripts/rampa_patio.gd"
## La bajada del Olvido. From the green gate under the tiled lintel
## down the two terraces to the corrugated doors opposite Bienvenida.
const Plot := preload("res://scripts/solar_olvido.gd")
const ID := "bajada_olvido"
const LIP := Vector2(492.8,470.6)
const F := Vector2(-.155,.9879145)
const RUN := 4.1
const RISE := .23
const WIDTH := 4.38
const LEVEL := -9.14
const AIR := 3.8
const MARKS := [Vector2(493.66,465.1),LIP,LIP+F*7.0,Vector2(489.3,480.7),
	Vector2(482.4,483.9),Vector2(479.5,486.2),Vector2(478.65,488.46)]
const TILE := 0xab5532
const LIME := 0xe7d9bb

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "BajadaOlvido"
	props.add_child(self)
	_mats["barro"] = W._tmat(0xc3a17c,"tierra",2.4)
	_mats["arena"] = W._tmat(0xd0b088,"tierra",2.1)
	_mats["marca"] = W._tmat(0x937759,"tierra",1.3)
	_mats["ladrillo"] = Tex.mat("red_brick_03")
	home()
	_lay_map(PackedVector2Array([Plot.TOP_W,Vector2(502.9,468.2),Vector2(498.2,486.8),
		Vector2(487.4,484.3),Vector2(481.18,488.79),Vector2(481,489.44),Vector2(471,487.35),
		Vector2(476,475.3),Vector2(488.68,478.58),Vector2(490.58,470.23)]),.024,"barro")
	# Apron of the garage. End the ruts before the transverse drain.
	_lay_map(PackedVector2Array([Vector2(471.34,486.95),Vector2(481.16,489.03),
		Plot.LOW_E,Plot.CORNER]),.038,"granite")
	_terrace()
	_fronts()
	_yard()
	_wheel_marks(MARKS)
	_commit()
	_gate(Plot.TOP_E,Plot.TOP_W,3.04,0x346641,0x2a5535)
	_gate(Plot.LOW_W,Plot.LOW_E,2.77,0x999e9d,0x747979)
	_air_flower(ID,LIP+F*AIR,LEVEL+RISE-.52)

func _gate(a: Vector2,b: Vector2,h: float,panel: int,rib: int) -> void:
	var w := face(a,b)
	var y := minf(MapData.height(a),MapData.height(b))-.17
	var rail := _xf.basis
	var mid := _xf*Vector3(w*.5,y,-.4)
	home()
	_sliding_gate(rail,mid,w,h,panel,rib,IRON)

# Continuous backing down the bank, including for a player who crawls
# over the edge or returns on foot. Only the raised lip is a bike ramp.
func _terrace() -> void:
	var ground := PackedVector3Array()
	var ramp_faces := PackedVector3Array()
	var prev := PackedVector3Array()
	var side := Vector2(F.y,-F.x)
	var distances := [-5.25,-RUN,0.0,2.15,5.25,7.3]
	for i in distances.size():
		var p := LIP+F*float(distances[i])
		var row := PackedVector3Array()
		for s in [-1,1]:
			var q: Vector2 = p+side*(WIDTH*.5*s)
			var y := MapData.height(q)+.031
			match i:
				1: y=LEVEL
				2: y=LEVEL+RISE
				3: y+=.56
				4: y+=.12
			row.append(Vector3(q.x,y,q.y))
		if i>0:
			var faces := ramp_faces if i==2 else ground
			_facet(prev[0],prev[1],row[1],"arena",faces)
			_facet(prev[0],row[1],row[0],"arena",faces)
			for k in 2:
				var spread := side*(.85 if k else -.85)
				var a := MapData.at(Vector2(prev[k].x,prev[k].z)+spread,.026)
				var b := MapData.at(Vector2(row[k].x,row[k].z)+spread,.026)
				_facet(prev[k],row[k],b,"barro",ground)
				_facet(prev[k],b,a,"barro",ground)
		prev=row
	var mid := LIP-F*(RUN*.5)
	var origin := Vector3(mid.x,LEVEL,mid.y)
	var yaw := atan2(F.x,F.y)
	_collision(ground,origin,yaw)
	var launch := _collision(ramp_faces,origin,yaw)
	props.ramps.append({"p":mid,"h":yaw,"width":WIDTH,"length":RUN,"height":RISE,"body":launch,"olvido":true})

func _physics_process(dt: float) -> void:
	var g=props.game
	if g.player==null:
		return
	var car=g.in_car
	var pos: Vector3 = g.player.global_position if car==null else car.global_position
	if not race_open and gates[0].slide==0 and gates[1].slide==0 and (pos.x<448 or pos.x>520 or pos.z<435 or pos.z>524):
		reveal.hide()
		return
	var p := Vector2(pos.x,pos.z)
	for gate in gates:
		_slide(gate,p,car,dt)
	_check_air_flower(g,car,pos,p,LIP,F,AIR,"olvido")


func _fronts() -> void:
	# Blocked openings in the orange brickwork from Montera.
	var w := face(Vector2(503.19,467.75),Plot.TOP_E)
	box(0,-11,-.68,w,5.28,.65,"ladrillo")
	for i in 2:
		var x := .55+3.13*i
		box(x,-9.6,-.032,2.1,3.04,.046,0xac9988)
		for j in 2:
			box(x+.7+j*.68,-9.45,.006,.087,2.89,.034,0xc0ad9a)
	box(0,-5.76,-.77,w,.12,.85,0xb79579)
	# Thin lintel and two slopes of old tiles over the entrance.
	w=face(Plot.TOP_E,Plot.TOP_W)
	for x in [-.23,w]:
		box(x,-10.65,-1.84,.23,4.84,1.9,LIME)
	box(-.21,-6.27,-1.86,w+.44,.47,1.94,0xdbcab5)
	for j in 28:
		var x := -.21+.194*j
		for z in [-2.1,.35]:
			bar(Vector3(x,-5.81,z),Vector3(x,-5.45,-.88),.197,.124,TILE if j%3 else 0xc3794b)
	box(-.3,-5.46,-.99,w+.6,.14,.21,TILE)
	w=face(Plot.CORNER,Plot.LOW_W)
	box(0,-16.52,-.81,w,3.94,.83,"brick")
	for j in 2:
		box(.17+j*2.7,-13.31,.014,2.13,.14,.05,0xb2a28f)
	box(.01,-12.63,-.9,w,.1,.97,0x995538)
	w=face(Plot.LOW_W,Plot.LOW_E)
	for x in [-.22,w]:
		box(x,-16.15,-.84,.22,3.71,.89,"brick")
	box(-.22,-12.9,-.85,w+.44,.45,.9,"brick")
	box(-.33,-12.47,-.92,w+.64,.1,1.06,0x995538)
	home()

func _yard() -> void:
	# The blank rear ends of the neighbours are party walls.
	var w := face(Vector2(481.18,488.79),Vector2(487.22,484.3))
	box(0,-16.25,-.21,w,5.5,.28,0xd1c1a6)
	box(-.05,-10.8,-.25,w+.1,.12,.4,TILE)
	for x in [.12,w-.32]:
		box(x,-15.58,-.22,.21,4.88,.4,"brick")
	w=face(Vector2(498.34,486.8),Vector2(500.82,477.47))
	box(0,-15.2,-.25,w,6,.34,0xd4c4a8)
	box(-.1,-9.26,-.33,w+.2,.14,.49,0x9a5945)
	home()
	# Cap the seam between the two rear facades at the lip.
	face(Vector2(490.79,470.33),Vector2(488.68,478.58))
	box(-.53,-10.65,-.04,.89,7.53,.39,"brick")
	box(-.56,-3.15,-.08,.96,.095,.46,TILE)
	drum(Vector3(.23,-10.2,-.12),.071,.071,7.04,0x855235,8)
	for y in [-9.48,-7.56,-5.64,-3.72]:
		drum(Vector3(.23,y,-.12),.09,.09,.062,IRON,8)
	_shed()
	_wash()
	_pots()
	home()
	# Narrow iron grating let into the concrete, down to the sill.
	for i in 36:
		var q := Vector2(473.98,494.03)+Vector2(.153,.032)*i
		var h := MapData.height(q)
		bar(Vector3(q.x,h+.073,q.y),Vector3(q.x+.052,h+.073,q.y-.24),.146,.018,0x645f55)
		for j in 2:
			var a := Vector3(q.x+.023+j*.065,h+.084,q.y-.025)
			bar(a,a+Vector3(.04,0,-.18),.034,.009,0x292a25)

func _shed() -> void:
	# Tiled lean-to against the low wall, timber doors and a little
	# ventilated opening. The outside edge stops well short of the turn.
	face(Vector2(498.5,486.3),Vector2(487.42,483.5))
	box(.06,-14.5,0,4.96,4.48,3.55,LIME)
	solid(_xf * Vector3(2.54,-12.26,1.77),Vector3(4.96,4.48,3.55),_xf.basis.get_euler().y)
	box(.01,-14.48,.02,5.04,2.77,3.57,0x7f7363)
	box(.45,-12.45,3.55,2.55,2.01,.07,0x302a1e)
	for j in 12:
		box(.49+j*.206,-12.43,3.61,.192,1.92,.057,0x3c574a if j%3 else 0x4c6551)
	for x in [.68,2.72]:
		for y in [-12.03,-10.77]:
			box(x-.21,y,3.65,.43,.06,.044,0x33302c)
	box(1.59,-11.67,3.67,.31,.06,.087,IRON)
	box(3.54,-11.36,3.55,1,.6,.05,0x37332a)
	for i in 5:
		box(3.59+.21*i,-11.36,3.6,.035,.61,.037,IRON)
	box(3.46,-11.44,3.51,1.16,.09,.22,0xc0ad8e)
	for j in 28:
		var x := -.03+.19*j
		bar(Vector3(x,-9.6,-.21),Vector3(x,-10.12,3.89),.192,.134,TILE if j%4 else 0xba6b44)
	box(-.11,-9.64,-.25,5.35,.17,.22,TILE)
	box(.04,-10.13,-.02,4.99,.53,.26,0xccbfa9)
	for i in 2:
		var k := .058+i*4.86
		bar(Vector3(k,-9.66,0),Vector3(k,-10.08,3.51),.112,.76,LIME)
	# Blue water butt with a lid, against the short end wall.
	var at := Vector3(5.57,-12.92,1.92)
	drum(at,.43,.43,1.28,0x356385,12)
	for y in [.42,1.02,1.26]:
		drum(at+Vector3.UP*y,.455,.455,.056,0x25445d,12)
	solid(_xf*(at+Vector3.UP*.66),Vector3(.8,1.32,.8),_xf.basis.get_euler().y)
	home()

func _wash() -> void:
	# The neighbours' back wall at the elbow of the two yards.
	face(Vector2(488.68,478.58),Vector2(476.56,475.58))
	# This side faces negative local z.
	box(.07,-13.2,-.12,11.98,2.11,.16,0x987052)
	drum(Vector3(.56,-11.94,-.21),.074,.074,5.54,0x7d563c,8)
	for y in [-11.4,-9.8,-7.2]:
		drum(Vector3(.56,y,-.21),.09,.09,.07,IRON,8)
	for x in [2.4,7.36]:
		box(x,-8.12,-.11,1.12,1.22,.13,0x4b4030)
		box(x+.06,-8.06,-.128,1,1.08,.054,0x647984)
		box(x+.53,-8.06,-.15,.055,1.08,.06,0xddd4bd)
		box(x-.12,-8.2,-.26,1.36,.1,.3,LIME)
		for i in 4:
			box(x+.045,-7.04-i*.091,-.17,1.03,.086,.049,0xeee7d4)
	var rope := Vector3(1.41,-8.73,-.84)
	for x in [1.41,9.3]:
		bar(Vector3(x,-8.73,.02),Vector3(x,-8.73,-.91),.046,.05,IRON)
	for i in 10:
		var point := Vector3(1.41+.789*(i+1),-8.73-.24*sin(PI*(i+1)/10),-.84)
		bar(rope,point,.016,.016,IRON)
		if i in [1,2,4,5,6,8]:
			var h := .68 if i in [2,8] else 1.03
			var key: int = [0xe3d7bd,0x8c4f43,0x93aeb3][i%3]
			bar(rope-Vector3.UP*(h*.5),point-Vector3(.05,h*.5,0),.035,h,key)
			for j in [.06,.65]:
				box(rope.x+j,rope.y-.07,-.875,.032,.13,.06,0xb99864)
		rope=point
	home()

func _pots() -> void:
	# Pots on the low wall to the west. A stack of firewood under a
	# tin cover occupies the blind corner, clear of the second gate.
	face(Vector2(469.36,495.33),Vector2(476.56,475.58))
	box(1.56,-15.57,.04,4.46,2.15,1.21,0x674936)
	solid(_xf*Vector3(3.79,-14.46,.63),Vector3(4.46,2.13,1.24),_xf.basis.get_euler().y)
	for i in 19:
		for j in 5:
			var x := 1.69+i*.227+.047*(j%2)
			var y := -14.55+j*.225
			var r := .103-.009*((i+2*j)%3)
			var wood: int = [0x815e42,0x926546,0x996c49,0x775134][(i+j*i+2*j)%4]
			var keep := _xf
			_xf = keep * Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(x,y,1.18))
			drum(Vector3.ZERO,r,r,.09+.013*((i+j)%4),wood,6)
			_xf = keep
	for x in [1.54,3.74,5.94]:
		box(x,-15.57,1.29,.105,2.27,.12,0x493423)
	for j in 22:
		var x := 1.5+j*.216
		bar(Vector3(x,-13.08,.04),Vector3(x,-13.37,1.61),.218,.072,0x717470 if j%2 else 0x838682)
	for i in 4:
		var q := Vector3(7.5+i*1.65,-13.6+i*.36,.08)
		drum(q,.13,.195,.32,TILE,9)
		drum(q+Vector3.UP*.29,.21,.21,.058,0x93492e,9)
		ball(q+Vector3.UP*.4,.26,0x487038,.65,7,4)
		for j in 3:
			ball(q+Vector3((j-1)*.12,.52+.025*(j%2),.09),.068,0xc73725,1,6,4)
	home()
