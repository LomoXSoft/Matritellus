extends RefCounted
## The two chairs face the mirrors on the back wall. Local +Z points into the salon.
const JADE := 0x28514d
const OAK := 0x95573d
const VINYL := 0x883d33
const BRASS := 0xe7bd7b
const STEEL := 0xa39d97
const INK := 0x352931
const MILK := 0xfff0d7
const PRODUCTS := [0xd48a54,0x458880,0xffedde,0x944244,0xaac7b7]

static func furnish(s) -> void:
	s.probador_spot = s.in_door+Vector2(.86,4.85)
	# Walnut slats under the counter, card terminal, appointments book.
	for i in 3:
		_product(s,Vector3(-2.25,1.035,2.484+i*.175),i+1)
	for i in 17:
		s.box(-1.799,.046,2.485+i*.128,.036,.823,.076,OAK)
	s.box(-2.219,1.036,3.073,.32,.034,.442,JADE)
	for i in 2:
		s.box(-2.205,1.072,3.092+i*.207,.295,.009,.195,MILK)
		for j in 4:
			s.box(-2.17,1.084,3.112+i*.207+j*.04,.196,.004,.009,STEEL)
	# A pair of lit, arch-topped mirrors with gold trim, one continuous shelf.
	for i in 32:
		s.box(-1.706+i*.171,.054,8.483,.109,2.946,.072,0x36645a)
	s._wall(Vector3(1,.838,8.218),Vector3(5.42,.156,.605),OAK)
	s.box(-1.715,.866,7.898,5.439,.069,.635,BRASS)
	for x in [-.42,2.34]:
		for layer in 3:
			var r := .798-layer*.049
			var z := 8.44-layer*.026
			var col: int = [BRASS,MILK,0x91b3b8][layer]
			s.box(x-r,.93,z,2*r,1.103,.024,col)
			for i in 20:
				var a := PI*i/20.0
				var b := PI*(i+1)/20.0
				s.tri(Vector3(x,2.03,z),Vector3(x+r*cos(a),2.03+r*sin(a),z),Vector3(x+r*cos(b),2.03+r*sin(b),z),col,Vector3.FORWARD)
		for j in 2:
			s.bar(Vector3(x-.62+j*.175,1.4,8.37),Vector3(x-.108+j*.175,2.476,8.37),.064 if j==0 else .024,.012,0xc0d7d2)
		for side in [-1,1]:
			s.box(x+side*.946-.059,1.17,8.398,.118,1.3,.09,BRASS)
			s.box(x+side*.946-.044,1.195,8.381,.088,1.25,.027,0xfff6d2)
		for i in 4:
			_product(s,Vector3(x-.914+i*.132,.938,8.05),i)
		s.drum(Vector3(x+.71,.94,8.07),.098,.124,.198,INK)
		for j in 4:
			s.bar(Vector3(x+.71,1.04,8.07),Vector3(x+.61+j*.061,1.326,8.09),.021,.025,STEEL)
		station(s,x)
	# Shampoo station, ceramic rim with a dark bowl and a gooseneck tap.
	s.solid(Vector3(-2.61,.52,6.21),Vector3(1.03,1.04,1.144))
	s.face(Vector2(-2.61,6.21),Vector2(-3.61,6.21))
	_seat(s,0,0)
	s.home()
	s._wall(Vector3(-2.61,.426,7.29),Vector3(.723,.84,.69),INK)
	s.drum(Vector3(-2.61,.786,7.29),.367,.637,.397,MILK,20)
	s.drum(Vector3(-2.61,1.18,7.29),.543,.536,.018,0x65746f,20)
	s.drum(Vector3(-2.61,1.198,7.29),.317,.33,.011,0x434945)
	s.drum(Vector3(-2.61,1.198,7.78),.037,.037,.254,STEEL)
	s.bar(Vector3(-2.61,1.46,7.78),Vector3(-2.61,1.409,7.51),.056,.059,STEEL)
	for j in 3:
		s.box(-3.55,1.4+j*.44,8.015,1.52,.053,.51,OAK)
		for i in 3:
			s.box(-3.404,1.455+j*.44+i*.094,8.071,.782,.083,.392,[MILK,0x9ac4b2,0xecad87][j])
			_product(s,Vector3(-2.48+i*.153,1.461+j*.44,8.2),i+j)
	# Waiting bench, framed colour samples and a low table with magazines.
	s._wall(Vector3(3.233,.208,2.21),Vector3(.898,.408,2.415),JADE)
	for i in 3:
		s.box(2.748,.407,1.019+i*.803,.932,.17,.779,0xc66a46)
		s.box(3.557,.564,1.019+i*.803,.158,.58,.779,0xab553d)
		s.box(3.715,1.374,1.109+i*.803,.063,1.036,.67,OAK)
		s.box(3.698,1.41,1.145+i*.803,.022,.96,.596,MILK)
		for j in 5:
			s.box(3.679,1.56,1.193+i*.803+j*.104,.027,.46+j*.039,.087,[INK,OAK,0xab4c2b,0xcd864b,BRASS][(j+i)%5])
	s.drum(Vector3(1.966,0,2.15),.19,.12,.43,INK)
	s.drum(Vector3(1.966,.43,2.15),.458,.458,.064,OAK,18)
	s.solid(Vector3(1.966,.261,2.15),Vector3(.744,.52,.744))
	for j in 2:
		s.box(1.794+j*.057,.497+.03*j,1.93+j*.09,.279,.027,.348,PRODUCTS[j])
	s.box(1.87,.556,2.055,.231,.009,.052,MILK)
	s._wall(Vector3(3.51,1.12,4.796),Vector3(.51,2.24,2.033),OAK)
	for j in 4:
		s.box(3.12,.421+.451*j,3.857,.399,.051,1.874,BRASS)
		for i in 9:
			_product(s,Vector3(3.217,.477+.451*j,4.012+i*.192),j*3+i/3)

static func _product(s,p: Vector3,i: int) -> void:
	var h := .159+.036*(i%4)
	s.drum(p,.057,.052,h,PRODUCTS[i%5],8)
	s.drum(p+Vector3.UP*.044,.059,.058,.068,MILK,8)
	s.drum(p+Vector3.UP*h,.029,.029,.049,INK,8)

static func station(s,x: float,classic := false,armrest := 0xa52b26,side_wall := false) -> void:
	# The shell turns with the customer. Its collision stays on the floor.
	var chair := preload("res://scripts/obra.gd").new()
	s.add_child(chair)
	chair.position = Vector3(-1.85,0,x) if side_wall else Vector3(x,0,6.51)
	if side_wall:
		chair.rotation.y = -PI/2
	s.chairs.append(chair)
	s.solid(chair.position+Vector3.UP*.52,Vector3(1.03,1.04,1.144),chair.rotation.y)
	_seat(chair,0,0,classic,armrest)
	if side_wall:
		for side in [-1,1]:
			chair.box(.457*side-.077,.869,-.34,.154,.018,.754,0xf6f1e4)
			chair.box(.442*side-.009,.692,-.461,.018,.51,.019,0xf6f1e4)
		chair.box(-.445,1.203,-.461,.89,.018,.019,0xf6f1e4)
		chair.box(-.45,.651,.414,.9,.018,.022,0xf6f1e4)
	chair._commit()
	for mesh in chair.get_children():
		if mesh is VisualInstance3D:
			mesh.layers = 1 << 10

static func _seat(s,x: float,z: float,classic := false,armrest := 0xa52b26) -> void:
	var leather := 0x221f23 if classic else VINYL
	s.drum(Vector3(x,0,z),.472,.401,.071,STEEL,16)
	s.drum(Vector3(x,.071,z),.109,.109,.471,STEEL)
	s.box(x-.453,.504,z-.425,.906,.183,.84,leather)
	s.box(x-.453,.676,z-.452,.906,.552,.179,leather)
	s.box(x-.297,.72,z-.476,.594,.082,.041,BRASS)
	s.box(x-.065,1.22,z-.394,.13,.099,.062,STEEL)
	s.box(x-.264,1.27,z-.42,.528,.173,.169,leather)
	for side in [-1,1]:
		var a: float = x+side*.457
		s.box(a-.043,.579,z-.184,.086,.319,.436,STEEL)
		s.box(a-.075,.857,z-.342,.15,.113,.752,armrest if classic else INK)
		s.bar(Vector3(x+side*.27,.598,z+.339),Vector3(x+side*.27,.224,z+.743),.036,.036,STEEL)
	s.box(x-.32,.194,z+.642,.64,.057,.23,INK)
	if classic:
		for i in 7:
			s.box(x-.39+i*.113,.702,z-.288,.103,.486,.028,0x353037)
			s.box(x-.28+i*.087,.251,z+.66,.033,.009,.184,STEEL)
		s.box(x-.45,.503,z+.414,.9,.038,.019,STEEL)
