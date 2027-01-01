extends "res://scripts/rampa_patio.gd"
## Villacañas. The receiving hopper sits lower than the truck apron. Both
## routes use the same physical surface, including the driveable grate.
const ID := "salto_vendimia"
const LIP := Vector2(454,-542.6)
const RUN := 7.0
const RISE := 1.36
const TOE_Y := 13.82
const HALF := 3.04
const AIR := 6.7
const GRATE := 8.0
const STEEL := 0x525b60
const EDGE := 0xd4a74b
const WINE := 0x783c43

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "SaltoVendimia"
	props.add_child(self)
	for part in W.traseras_bodega:
		if part.parte in ["frente","callejon"] and not part.loading_gate.is_empty():
			gates.append(part.loading_gate)
	_mats["losa"] = W._tmat(0xb7ae9c,"asphalt",2.4)
	_mats["marca"] = W._tmat(0x736d67,"asphalt",2.0)
	home()
	_hopper()
	_yard()
	_commit()
	_air_flower(ID,LIP+Vector2.RIGHT*AIR,TOE_Y+RISE+.29)

func _hopper() -> void:
	var rows := [Vector2(440,13.61),Vector2(444,13.76),Vector2(LIP.x-RUN,TOE_Y),
		Vector2(LIP.x,TOE_Y+RISE),Vector2(LIP.x+GRATE,13.66),Vector2(466,13.04),
		Vector2(470,12.49),Vector2(476,11.86)]
	var slope := PackedVector3Array()
	var floor_faces := PackedVector3Array()
	for i in range(1,rows.size()):
		var a: Vector2 = rows[i-1]
		var b: Vector2 = rows[i]
		var left := LIP.y-HALF
		var right := LIP.y+HALF
		var p := Vector3(a.x,a.y,left)
		var q := Vector3(b.x,b.y,left)
		var r := Vector3(b.x,b.y,right)
		var s := Vector3(a.x,a.y,right)
		var faces := slope if b.x==LIP.x else floor_faces
		var mat = 0x332c31 if a.x==LIP.x else "losa"
		_facet(p,q,r,mat,faces)
		_facet(p,r,s,mat,faces)
		for side: int in [-1,1]:
			var u := p if side<0 else s
			var v := q if side<0 else r
			var down := Vector3.DOWN*4
			var outward := Vector3.BACK*side
			quad(u,v,v+down,u+down,"losa",outward)
			if side>0:
				floor_faces.append_array(PackedVector3Array([u,v,v+down,u,v+down,u+down]))
			else:
				floor_faces.append_array(PackedVector3Array([u,v+down,v,u,u+down,v+down]))
			if i>1 and i<rows.size()-1:
				var inset := outward*.09
				bar(u-inset,v-inset,.18,.13,STEEL)
				bar(u-inset+Vector3.UP*.075,v-inset+Vector3.UP*.075,.11,.022,EDGE)
	var centre := Vector3(LIP.x-RUN*.5,TOE_Y,LIP.y)
	_collision(floor_faces,centre,PI*.5)
	var lip_body := _collision(slope,centre,PI*.5)
	props.ramps.append({"p":LIP-Vector2.RIGHT*(RUN*.5),"width":HALF*2,"length":RUN,
		"h":PI*.5,"height":RISE,"body":lip_body,"vendimia":true})
	_grille()

func _grille() -> void:
	# Flush runners over the grate. Keep individual slats out of wheel rays.
	var a := Vector3(LIP.x,TOE_Y+RISE,LIP.y)
	var b := Vector3(LIP.x+GRATE,13.66,LIP.y)
	for i in 41:
		var m := a.lerp(b,i/40.0)
		var edge := Vector3.BACK*(HALF-.17)
		bar(m-edge,m+edge,.093,.035,0x899093 if i%5 else 0xc1bdb1)
	for side in [-1,1]:
		for z in [.63,1.08,2.1,2.78]:
			var bias := Vector3(0,.026,z*side)
			bar(a+bias,b+bias,.095,.028,STEEL)
		# Galvanised cheeks, bump stops and the two handrails. The grate
		# remains the same width all the way down, even for the van.
		var prev := Vector3.ZERO
		for x: float in [444,447,450.5,454,456,458,460,462,466,470]:
			var q := Vector2(x,LIP.y+side*(HALF-.1))
			var p := Vector3(x,MapData.foot(q),q.y)
			var high := 1.06 if x>=454 and x<=462 else .68
			bar(p,p+Vector3.UP*high,.095,.095,EDGE)
			if x>=454 and x<=462:
				box(x-.095,p.y-.17,p.z-.095,.19,.28,.19,STEEL)
			if prev!=Vector3.ZERO:
				for h in [.38,.67]:
					bar(prev+Vector3.UP*h,p+Vector3.UP*h,.064,.067,EDGE)
				if x>454 and x<=462:
					bar(prev+Vector3.UP*1.04,p+Vector3.UP*1.04,.066,.066,EDGE)
					bar(prev+Vector3.UP*.18,p+Vector3.UP*.18,.12,.32,WINE)
				var middle := (p+prev)*.5
				solid(middle+Vector3.UP*.34,Vector3(p.x-prev.x+.025,high+.32,.105))
			prev = p
	# Pump beneath the mouth, feed pipe and starter cabinet on the nave side.
	face(Vector2(452,-545.86),Vector2(452,-546.86),MapData.height(Vector2(452,-546)))
	box(-.36,0,-.12,.72,2.7,.26,STEEL)
	box(-.49,1.48,.13,.98,1.18,.27,0xd3cfc6)
	box(-.39,2.17,.4,.78,.28,.045,0x293d39)
	for i in 3:
		box(-.35+i*.26,1.77,.4,.14,.13,.07,[0x41865c,EDGE,0xb03d2d][i])
	solid(_xf*Vector3(0,1.35,.14),Vector3(.58,2.7,.98))
	home()
	var bend := Vector3(458,14.14,-546.31)
	bar(bend,Vector3(458,14.14,-545.4),.26,.26,STEEL)
	bar(bend,Vector3(458,17.09,-546.31),.24,.24,0x9a9d97)
	bar(Vector3(458,17.09,-546.31),Vector3(458,17.09,-549.7),.24,.24,0xbcc1bf)
	solid(Vector3(458,14.9,-546.31),Vector3(.25,4.6,.25))

func _yard() -> void:
	# The paired rubber marks follow the truck line, fading at the street.
	_wheel_marks([Vector2(355.85,-578.74),Vector2(361,-573),Vector2(375,-565),Vector2(386,-558.5),
		Vector2(390,-555),Vector2(394,-550.4),Vector2(400,-544.5),Vector2(409,-542.6),
		Vector2(426,-542.6),Vector2(440,-542.6),Vector2(444,-542.6),Vector2(447,-542.6),LIP])
	_wheel_marks([LIP+Vector2.RIGHT*GRATE,Vector2(466,-542.6),Vector2(470,-542.6),Vector2(476,-542.6),
		Vector2(489,-542.6),Vector2(499,-541),Vector2(506,-536),Vector2(508.6,-529),
		Vector2(508.6,-517),Vector2(509.7,-509),Vector2(514,-502),Vector2(519,-500),
		Vector2(524,-498.8),Vector2(532,-495.35),Vector2(538.7,-494.32)])
	for q in [Vector2(509.5,-502.58),Vector2(518,-501.56)]:
		var base := MapData.at(q)
		for i in 6:
			bar(base+Vector3.UP*(.25*i),base+Vector3.UP*(.25*i+.25),.21,.21,EDGE if i%2 else STEEL)
		bar(base+Vector3.UP*4.29,base+Vector3.UP*4.36,.22,1.08,STEEL)
		for side in [-1,1]:
			bar(base+Vector3.UP*3.25,base+Vector3(1.05*side,4.25,.126*side),.093,.093,STEEL)
	# Patio furniture stays inside the walls, off the through lane.
	_fittings()
	home()

func _fittings() -> void:
	# Fruit bins on timber skids and a pair of parked harvest trailers.
	_cart(Vector2(442.6,-550.2),-.8,0x446958,true)
	_cart(Vector2(495.2,-549.7),.12,0x964533,false)
	_cart(Vector2(403.3,-535.1),-.28,0x57717e,false)
	for pile in [[393,-541.4,.1,2],[394.4,-541.2,.1,1],[440,-536,-.14,2],[441.5,-536,-.12,2],
			[446,-550,.2,1],[447.4,-550,.2,2],[488,-549,-.2,2],[489.5,-549,-.2,1],
			[516,-534,.62,3],[517.3,-534.8,.62,2],[521,-504,.15,2],[522.5,-504.2,.15,1]]:
		_bins(Vector2(pile[0],pile[1]),pile[2],pile[3])
	home()
	for m in [[443,-547.1,1.3],[449,-544.5,.76],[439,-539.8,1.4],[468,-540.3,.74],
			[474,-542.8,.64],[490.8,-548.5,1.32],[398,-538.6,1.15]]:
		_must(Vector2(m[0],m[1]),m[2])
	# The red and grey discharge heads break up the bare lower sheet courses.
	var layout = preload("res://scripts/traseras_trazo.gd")
	for tank: Array in layout.GRANDES+layout.FRENTE+layout.BATERIA+layout.VERDE:
		if tank in layout.BATERIA and tank[0]<501:
			continue
		var angle := -PI*.5
		if tank in layout.FRENTE:
			angle = 2.27
		elif tank in layout.BATERIA:
			angle = 0.0
		elif tank in layout.VERDE:
			angle = PI
		var normal := Vector2.from_angle(angle)
		var q: Vector2 = Vector2(tank[0],tank[1])+normal*tank[2]
		face(q,q+normal.orthogonal(),MapData.height(q))
		box(-.28,.6,-.06,.56,.58,.13,STEEL)
		box(-.19,.67,.07,.38,.42,.07,0xcbc8ba)
		box(-.085,.76,.14,.17,.19,.26,STEEL)
		box(-.13,.73,.4,.26,.25,.07,0x464844)
		bar(Vector3(0,.84,.29),Vector3(0,1.19,.29),.045,.05,STEEL)
		bar(Vector3(-.2,1.18,.29),Vector3(.2,1.18,.29),.048,.052,0xb53127)
	# Identification plates, well below the roofline.
	face(Vector2(450,-549.38),Vector2(473.7,-546.7),MapData.height(Vector2(452,-549)))
	box(.55,3.98,.12,6.6,1,.11,WINE)
	box(.59,4.03,.23,6.52,.9,.03,0xe5dac1)
	var plate := _sign("RECEPCIÓN DE UVA",Vector3(3.84,4.49,.272),64,WINE,.009)
	plate.visibility_range_end = 72
	plate.visibility_range_end_margin = 5
	for x in [.9,6.8]:
		box(x,5.08,.12,.08,.28,.44,STEEL)
		box(x-.15,5.03,.46,.39,.09,.21,0x353538)
	home()

func _bins(q: Vector2,angle: float,count: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP,angle),MapData.at(q))
	var wood := 0xb48c5e
	for i in 3:
		box(-.63+.565*i,-.05,-.54,.13,.18,1.08,0x785337)
	for i in 6:
		box(-.66,.13,-.54+.18*i,1.32,.06,.153,wood)
	for k in count:
		var y := .19+k*.76
		box(-.6,y,-.49,1.2,.69,.98,0x845d43 if k%2 else 0x7d483d)
		box(-.64,y+.69,-.53,1.28,.07,1.06,wood)
		for side in [-1,1]:
			for j in 3:
				box(-.61,y+.04+.225*j,side*.5-.014,1.22,.16,.028,wood)
			for x in [-.6,.55]:
				box(x,y,side*.5-.046,.065,.69,.092,0xc0986b)
	solid(_xf*Vector3(0,count*.38,0),Vector3(1.28,count*.76+.36,1.06),angle)

func _cart(q: Vector2,angle: float,colour: int,loaded: bool) -> void:
	var tf := Transform3D(Basis(Vector3.UP,angle),MapData.at(q))
	_xf = tf
	box(-2.39,.69,-.65,4.76,.29,1.3,STEEL)
	box(-2.46,.98,-1.05,4.92,.1,2.1,0x473b30)
	for side: int in [-1,1]:
		var z := side*1.03
		box(-2.48,1.08,z-.045,4.96,1.05,.09,colour)
		box(-2.51,2.13,z-.065,5.02,.08,.13,STEEL)
		for j in 6:
			box(-2.48+.97*j,1.05,z-.08,.09,1.1,.16,colour+0x101010)
		box(-2.52,1.08,z*.7-.1,.04,.14,.2,0xdf5138)
		for x in [-1.14,.91]:
			_xf = tf*Transform3D(Basis(Vector3.RIGHT,side*PI*.5),Vector3(x,.48,z*.78))
			drum(Vector3.ZERO,.495,.495,.32,0x302d2a,12)
			drum(Vector3.UP*.32,.265,.265,.055,0xadada1,10)
			drum(Vector3.UP*.375,.1,.1,.05,colour,8)
			_xf = tf
		box(side*2.445-.04,1.08,-1.04,.08,1.07,2.08,colour)
		bar(Vector3(2.31,.8,side*.67),Vector3(3.78,.53,0),.105,.12,STEEL)
	box(3.45,0,-.045,.095,.58,.09,STEEL)
	if loaded:
		for i in 6:
			ball(Vector3(-1.56+i*.624,2.05,.14*sin(i*3.4)),.82,0x5c3244 if i%2 else 0x693948,.46,8,4)
	solid(tf*Vector3(0,1.11,0),Vector3(5,2.24,2.21),angle)
	solid(tf*Vector3(3.05,.6,0),Vector3(1.51,.33,.72),angle)
	home()

func _must(q: Vector2,r: float) -> void:
	# Irregular marks following the slab, with small drops around the puddle.
	for j in 6:
		var centre := q if not j else q+Vector2.from_angle(j*2.4)*r
		var size := r if not j else r*.12
		var last: Vector3
		for i in 11:
			var dir := Vector2.from_angle(i*TAU/10)
			var p := centre+dir*Vector2(1,.56)*size*(.84+.16*cos(3*i*TAU/10))
			var edge := Vector3(p.x,MapData.foot(p)+.043,p.y)
			if i:
				tri(Vector3(centre.x,MapData.foot(centre)+.044,centre.y),last,edge,0x77444b if j else 0x875653,Vector3.UP)
			last = edge

# Anticipate both the pipe rack and the lintel. The camera may still be
# inside after the front axle has reached the road.
static func camera_clearance(p: Vector2,yaw: float) -> float:
	if p.x<380:
		# Only while facing into the loading entrance. Leave the opposite
		# pavement and the race traffic along Villacañas alone.
		var rel := p-Vector2(356.15,-578.36)
		var inward := Vector2(.607,.795)
		var facing := Vector2(sin(yaw),cos(yaw)).dot(inward)
		return smoothstep(.72,.96,facing)*(1-smoothstep(2.6,5.6,absf(rel.cross(inward))))*(1-smoothstep(7,12,rel.length()))
	var pipes := 1.0-smoothstep(8.0,16.0,p.distance_to(Vector2(514,-502.1)))
	var gate := 1.0-smoothstep(6.6,12.5,p.distance_to(Vector2(538.4,-494.4)))
	return maxf(pipes*.76,gate)

func _physics_process(dt: float) -> void:
	var g = props.game
	if g.player==null or gates.size()!=2:
		return
	var car = g.in_car
	var pos: Vector3 = g.player.global_position if car==null else car.global_position
	if (pos.x<328 or pos.x>570 or pos.z< -608 or pos.z> -463) and not race_open and gates[0].slide==0 and gates[1].slide==0:
		reveal.hide()
		return
	var p := Vector2(pos.x,pos.z)
	for door in gates:
		_slide(door,p,car,dt)
	_check_air_flower(g,car,pos,p,LIP,Vector2.RIGHT,AIR,"vendimia")
