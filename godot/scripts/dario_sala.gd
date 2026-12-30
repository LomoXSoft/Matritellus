extends RefCounted
## Industrial studio. The only moving pieces of furniture are the two chairs.
const Salon = preload("res://scripts/pelu_sala.gd")
const INK := 0x1e2228
const BLACK := 0x111419
const LEATHER := 0x99512f
const COPPER := 0xd99560
const LIGHT := 0xfff1cc
const STEEL := 0x8c9395
const SLATE := 0x3b4146

static func furnish(s) -> void:
	s.probador_spot = s.in_door+Vector2(.86,4.85)
	# Large concrete flagstones. The joints do not add any collision.
	for i in 7:
		s.box(-2.85+.95*i,0,0,.009,.002,8.6,0x646469)
	for i in 9:
		s.box(-3.8,0,.89+i*.95,7.6,.002,.009,0x646469)
	# Dark ceiling with a suspended hexagonal strip fixture.
	s.box(-3.79,3.319,.01,7.58,.075,8.58,INK)
	for x in [-2.96,2.96]:
		s.box(x,3.222,0,.091,.092,8.585,BLACK)
		for z in [1.32,3.49,5.66,7.83]:
			s.drum(Vector3(x,3.048,z),.087,.087,.184,BLACK)
			s.drum(Vector3(x,3.041,z),.074,.074,.011,LIGHT)
	for i in 5:
		var centre := Vector3((i%2)*1.6-.8,3.153,1.51+i*1.35)
		for j in 6:
			var a := centre+Vector3(cos(j*PI/3),0,sin(j*PI/3))*.866
			var b := centre+Vector3(cos((j+1)*PI/3),0,sin((j+1)*PI/3))*.866
			s.bar(a,b,.071,.071,BLACK)
			s.bar(a-Vector3.UP*.044,b-Vector3.UP*.044,.039,.037,LIGHT)
		s.drum(centre+Vector3(.866,0,0),.012,.012,.185,BLACK)
	# Rear wall with oak battens, copper conduits and two barber stations.
	for i in 9:
		s.box(-3.752+i*.17,.01,8.433,.09,3.28,.116,0x825239)
	for i in 2:
		s.box(-2.039+i*.091,0,8.472,.042,3.316,.043,COPPER)
		s.box(-1.951,2.979+i*.089,8.506,5.75,.034,.043,COPPER)
	for x in [-.42,2.34]:
		Salon.station(s,x,true,0x383433)
		_mirror(s,x)
		_desk(s,x)
	# A compact trolley between chairs.
	s._wall(Vector3(.97,.47,7.508),Vector3(.58,.842,.535),BLACK)
	for j in 4:
		s.box(.701,.17+j*.18,7.209,.535,.158,.043,SLATE)
		s.box(.907,.269+j*.18,7.177,.142,.017,.041,STEEL)
	for j in 3:
		s.drum(Vector3(.8+j*.17,.892,7.416),.072,.072,.089,[LEATHER,STEEL,INK][j])
	# Reception, slatted front, appointment tablet and pomade tins.
	for i in 20:
		s.box(-1.778,.028,2.404+i*.114,.048,.899,.058,0x72452d)
	s.box(-2.362,1.035,2.655,.397,.039,.549,BLACK)
	s.box(-2.339,1.075,2.677,.347,.007,.506,0x8baaaa)
	for i in 3:
		s.drum(Vector3(-2.167,1.037,3.368+i*.176),.082,.082,.107,INK)
		s.drum(Vector3(-2.167,1.134,3.368+i*.176),.085,.085,.025,COPPER)
	_waiting(s)
	_shelves(s)

static func _mirror(s,x: float) -> void:
	for layer in 4:
		var r: float = [.913,.882,.835,.806][layer]
		var col: int = [BLACK,LIGHT,COPPER,0x79949b][layer]
		var p := Vector3(x,1.915,8.463-.022*layer)
		for j in 36:
			var a := TAU*j/36.0
			var b := TAU*(j+1)/36.0
			s.tri(p,p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(b),sin(b),0)*r,col,Vector3.FORWARD)
	for j in 2:
		s.bar(Vector3(x-.62+j*.153,1.59,8.376),Vector3(x-.102+j*.153,2.572,8.376),.087 if j==0 else .024,.011,0xbad0cf)
	for side in [-1,1]:
		var a: float = x+side*1.019
		s.box(a-.04,2.295,8.221,.084,1.026,.082,BLACK)
		s.drum(Vector3(a,2.17,8.26),.086,.075,.169,COPPER)
		s.drum(Vector3(a,1.824,8.26),.058,.061,.346,LIGHT)

static func _desk(s,x: float) -> void:
	s._wall(Vector3(x,.567,8.237),Vector3(2.28,.583,.583),BLACK)
	s.box(x-1.189,.859,7.893,2.378,.095,.674,0x98603f)
	for side in [-1,1]:
		var a: float = x+side*.56
		s.box(a-.542,.301,7.915,1.084,.514,.035,SLATE)
		s.box(a-.133,.747,7.873,.266,.03,.046,COPPER)
	for i in 3:
		Salon._product(s,Vector3(x-.925+i*.163,.956,8.139),i+1)
	# A clipper with a steel blade, combs and a terry towel.
	s.box(x-.276,.96,8.024,.36,.069,.353,0xece2d2)
	s.box(x-.24,1.029,8.059,.279,.067,.265,0xd1cbbc)
	s.box(x+.26,.958,7.957,.109,.068,.229,BLACK)
	s.box(x+.249,1.003,7.932,.131,.047,.068,STEEL)
	s.drum(Vector3(x+.774,.954,8.126),.081,.095,.187,INK)
	for j in 4:
		s.bar(Vector3(x+.774,1.05,8.126),Vector3(x+.665+j*.073,1.327,8.126),.024,.026,STEEL)

static func _waiting(s) -> void:
	s._wall(Vector3(3.256,.203,2.628),Vector3(.932,.394,3.202),BLACK)
	for j in 4:
		var z := 1.069+j*.783
		s.box(2.738,.402,z,.972,.17,.771,LEATHER)
		s.box(3.505,.571,z,.198,.671,.771,LEATHER)
		for k in 4:
			s.box(3.479,.617,z+.026+k*.186,.051,.572,.164,0xb6653b)
	for z in [1.017,4.134]:
		s.box(2.747,.3,z,.956,.498,.121,INK)
	# Backlit studio emblem, made of concentric angular arches.
	s.box(3.675,1.404,1.018,.092,1.365,3.237,INK)
	for i in 3:
		var p := Vector3(3.634,1.635,2.634)
		var path := [Vector2(-1.28,0),Vector2(-.827,.639),Vector2(-.346,.921),Vector2(.384,.879),Vector2(.962,.541),Vector2(1.28,0)]
		var scale := .99-i*.217
		for j in path.size()-1:
			var a: Vector2 = path[j]*scale
			var b: Vector2 = path[j+1]*scale
			s.bar(p+Vector3(0,a.y,a.x),p+Vector3(0,b.y,b.x),.053,.045,LIGHT if i==1 else COPPER)
	s._text("D A R Í O",Vector3(3.6,1.762,2.634),64,LIGHT,.00266).rotation.y = -PI/2
	# Stained steel planter.
	s.solid(Vector3(3.353,.46,4.851),Vector3(.644,.92,.644))
	s.drum(Vector3(3.353,0,4.851),.259,.356,.695,INK,16)
	for j in 12:
		var a := TAU*j/12.0
		var b := Vector3(3.353,.671,4.851)
		var tip := b+Vector3(.38*cos(a),.654+.114*(j%4),.38*sin(a))
		s.bar(b,tip,.074,.091,0x537655 if j%2 else 0x365445)

static func _shelves(s) -> void:
	for j in 4:
		var y := .76+j*.438
		s.box(-3.727,y,8.031,1.365,.044,.405,INK)
		for i in 6:
			var x := -3.584+i*.209
			var h := .159+.06*(j%3)
			s.drum(Vector3(x,y+.046,8.182),.066,.062,h,[SLATE,LIGHT,BLACK,INK][j],8)
			s.drum(Vector3(x,y+.046+h,8.182),.051,.051,.041,BLACK,8)
			s.box(x-.049,y+.12,8.122,.096,.041,.018,COPPER)
