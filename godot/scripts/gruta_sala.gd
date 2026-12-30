extends RefCounted
## Mirasierra. Two workstations along the left wall when looking out at the street.
const Salon = preload("res://scripts/pelu_sala.gd")
const WHITE := 0xfffcf4
const INK := 0x17181c
const RED := 0xa82d2c
const CHROME := 0xbfc4c6
const OAK := 0xb78459
const BONE := 0xead6ac
const CENTRE := 4.25
const GAP := 1.94

static func furnish(s) -> void:
	var origin: Vector2 = s.in_door-Vector2(0,.45)
	s.clerk_spot = origin+Vector2(-2.20,CENTRE-GAP-1.22)
	s.clerk_h = 1.04
	s.client_spot = origin+Vector2(-.83,CENTRE-GAP)
	s.probador_spot = origin+Vector2(-.83,CENTRE+GAP)
	s.box(-3.8,-.12,0,7.6,.12,8.6,0xe0d5c3)
	for j in 9:
		s.box(-3.4+j*.85,.0,0,.009,.002,8.6,0x998e7e)
		s.box(-3.8,.0,.85+j*.85,7.6,.002,.009,0x998e7e)
	s.box(-3.8,3.4,0,7.6,.1,8.6,0xf5f2e9)
	for j in 8:
		s.box(-3.8,3.382,.53+j*1.08,7.6,.018,.016,CHROME)
	for j in 7:
		s.box(-3.24+j*1.08,3.382,0,.016,.018,8.6,CHROME)
	for x in [-1.62,1.62]:
		for z in [1.62,3.78,5.94,8.10]:
			s.cbox(Vector3(x,3.367,z),Vector3(1.07,.041,1.07),CHROME)
			s.cbox(Vector3(x,3.34,z),Vector3(.986,.018,.986),WHITE)
	for side in [-1,1]:
		s._wall(Vector3(3.87*side,1.7,4.3),Vector3(.14,3.4,8.6),WHITE)
		s.cbox(Vector3(3.78*side,.062,4.3),Vector3(.048,.124,8.6),0xccc6ba)
	s._wall(Vector3(0,1.7,8.68),Vector3(7.6,3.4,.16),WHITE)
	s._wall(Vector3(0,1.7,-.08),Vector3(7.6,3.4,.16),WHITE)
	_front(s)
	_wait(s)
	for i in [-1,1]:
		Salon.station(s,CENTRE+i*GAP,true,INK,true)
	# Work wall in elevation, with the doorway to the right.
	s.face(Vector2(-3.8,CENTRE),Vector2(-3.8,CENTRE-1))
	for i in [-1,1]:
		_mirror(s,i*GAP,0xff6589 if i==-1 else 0xec64ff)
		_stock(s,i*3.35,1.23)
	_stock(s,0,1.50)
	_tools(s)
	_trophy(s)
	s.home()
	s.solid(Vector3(-3.36,.63,CENTRE),Vector3(.88,1.26,1.18))

static func _front(s) -> void:
	s.box(-2.15,0,.019,4.3,2.95,.072,0x45535d)
	for x in [-2.15,-.74,.65,2.06]:
		s.box(x,0,.092,.09,2.97,.077,WHITE)
	for y in [0,2.38,2.89]:
		s.box(-2.15,y,.096,4.3,.092,.089,WHITE)
	s.box(-2.14,0,.093,4.28,.389,.036,WHITE)
	s.box(.506,.877,.167,.172,.04,.108,CHROME)
	s.box(.477,.846,.221,.209,.041,.045,WHITE)
	s.box(-2.66,1.72,.016,.316,.428,.03,RED)
	s._text("EXTINTOR",Vector3(-2.5,1.793,.056),32,WHITE,.00157)
	s.box(-2.544,1.864,.049,.079,.186,.018,WHITE)
	s.drum(Vector3(-2.51,.231,.215),.128,.128,.541,RED)
	s.drum(Vector3(-2.51,.771,.215),.128,.051,.056,RED)
	s.drum(Vector3(-2.51,.22,.215),.136,.136,.076,INK)
	s.box(-2.581,.813,.176,.198,.067,.067,INK)
	s.box(-2.592,.401,.335,.16,.178,.018,WHITE)
	s.bar(Vector3(-2.582,.837,.20),Vector3(-2.68,.371,.21),.029,.029,INK)

static func _wait(s) -> void:
	s._wall(Vector3(3.31,.223,4.1),Vector3(.91,.446,3.37),INK)
	for i in 3:
		s.box(2.84,.443,2.44+i*1.11,.89,.103,1.081,0x32353a)
		s.box(3.56,.544,2.44+i*1.11,.18,.643,1.081,INK)
	s.box(3.69,1.99,2.49,.066,.094,3.1,OAK)
	for i in 5:
		var z := 2.71+i*.628
		s.box(3.592,2.015,z,.128,.028,.029,INK)
		if i in [0,1,4]:
			var cloth := 0xcacdd0 if i==1 else 0x28272a
			s.box(3.53,1.235,z-.19,.092,.767,.398,cloth)
			s.box(3.51,1.319,z-.19,.018,.029,.398,WHITE)
	# Back wall with a slim row of cupboards and a folded stack of capes.
	s._wall(Vector3(0,.45,8.221),Vector3(5.15,.88,.724),0xe3ded3)
	s.box(-2.62,.89,7.8,5.24,.072,.781,OAK)
	for j in 8:
		s.box(-2.534+j*.637,.097,7.82,.617,.78,.043,WHITE)
		s.box(-2.358+j*.637,.761,7.776,.261,.026,.057,INK)
	for j in 4:
		s.box(-1.785,.965+j*.066,7.965,.74,.064,.441,INK if j%2 else CHROME)
	for i in 6:
		Salon._product(s,Vector3(1.07+i*.187,.967,8.1),i%4)
	s._text("L A   G R U T A",Vector3(0,2.231,8.546),92,INK,.0057).rotation.y = PI
	s._text("H A I R   S T U D I O",Vector3(0,1.883,8.542),54,RED,.0036).rotation.y = PI

static func _mirror(s,x: float,colour: int) -> void:
	s.box(x-.945,.219,.012,1.89,2.422,.038,colour)
	s.box(x-.914,.247,.05,1.828,2.375,.081,INK)
	s.box(x-.833,.33,.132,1.666,2.205,.013,0xa6bac2)
	for i in 2:
		var a := Vector3(x-.75+i*.17,.582,.15)
		s.bar(a,a+Vector3(.824,1.87,0),.075 if i==0 else .024,.006,0xd4e1e2)
	s.box(x-.91,2.554,.027,.41,.162,.26,0x47372d)
	for i in 7:
		var p := Vector3(x-1.011+.078*i,2.737,.199)
		var prev := p
		for j in (5+i*3%7):
			var q := p+Vector3(.046*sin(i+1.6*j),-.091*j,.038*cos(i*j))
			s.bar(prev,q,.018,.018,0x405832)
			var tip := q+Vector3(.093 if j%2 else -.094,-.126,.04)
			s.bar(q,tip,.071,.044,[0x548637,0x39602a,0x749e43][(i+j)%3])
			prev = q

static func _stock(s,x: float,y: float) -> void:
	s.box(x-.42,y,.075,.84,.042,.28,OAK)
	for j in 5:
		var b := Vector3(x-.243+j*.14,y+.043,.218)
		var h := .219+(j%3)*.06
		s.drum(b,.058,.058,h,[INK,CHROME,0x729abb,WHITE,INK][j],8)
		s.drum(b+Vector3.UP*h,.056,.055,.049,INK,8)
		s.box(b.x-.046,b.y+.065,.272,.092,.058,.008,0xe9e5d7)
	s.drum(Vector3(x-.366,y+.042,.236),.082,.096,.244,0xffcb22,8)
	s.drum(Vector3(x-.366,y+.286,.236),.101,.101,.034,RED,8)

static func _tools(s) -> void:
	s.box(-.556,.096,.11,1.112,1.012,.616,INK)
	s.box(-.554,1.108,.104,1.108,.321,.068,INK)
	for side in [-1,1]:
		s.drum(Vector3(.451*side,.0,.595),.066,.066,.114,INK,8)
	for j in 6:
		var y := .165+j*.152
		var extension := .29 if j==1 else (.154 if j==4 else 0.0)
		s.box(-.503,y,.721,1.006,.131,.039+extension,RED)
		s.box(-.454,y+.089,.757+extension,.908,.027,.035,CHROME)
		if extension>0:
			s.box(-.476,y+.131,.723,.952,.009,extension,INK)
			for k in 6:
				s.box(-.383+k*.14,y+.14,.729,.076,.026,extension*.87,CHROME if k%2 else 0x423e47)
	for i in 6:
		s.box(-.473+.167*i,1.109,.249,.109,.061,.298,CHROME if i%2 else RED)
		s.box(-.482+.167*i,1.112,.548,.123,.051,.037,INK)
		s.box(-.477+.171*i,1.157+(i%2)*.116,.174,.112,.098,.012,[RED,WHITE,0x37aabd][i%3])
	s.bar(Vector3(.507,1.041,.499),Vector3(.74,.417,.33),.022,.022,INK)
	s.bar(Vector3(.74,.417,.33),Vector3(.85,1.112,.061),.022,.022,INK)
	s.box(.781,1.071,.009,.131,.154,.051,CHROME)

static func _trophy(s) -> void:
	# Oval backing, long muzzle and paired antlers. Tines fork off the main beams.
	var center := Vector3(0,2.214,.061)
	for i in 28:
		var a := TAU*i/28.0
		var b := TAU*(i+1)/28.0
		s.tri(center,center+Vector3(.269*cos(a),.413*sin(a),0),center+Vector3(.269*cos(b),.413*sin(b),0),0x38241e,Vector3.BACK)
	s.drum(Vector3(0,1.906,.279),.082,.175,.397,BONE,8)
	s.drum(Vector3(0,2.302,.279),.183,.128,.145,0xf5dfbd,8)
	for side in [-1,1]:
		s.bar(Vector3(side*.081,2.317,.387),Vector3(side*.139,2.21,.376),.079,.062,0x44332e)
		s.bar(Vector3(side*.029,1.913,.363),Vector3(side*.048,2.021,.39),.024,.029,0x745a40)
		var root := Vector3(0,0,.26)
		var paths := [
			[Vector2(.089,2.36),Vector2(.314,2.506),Vector2(.551,2.784),Vector2(.67,3.073),Vector2(.631,3.302)],
			[Vector2(.292,2.49),Vector2(.581,2.444),Vector2(.813,2.506)],
			[Vector2(.532,2.772),Vector2(.803,2.776),Vector2(.981,2.915)],
			[Vector2(.67,3.067),Vector2(.852,3.176),Vector2(.927,3.31)]]
		for k in paths.size():
			var points: Array = paths[k]
			for j in points.size()-1:
				var p: Vector2 = points[j]
				var q: Vector2 = points[j+1]
				var f := .082-j*.014 if k==0 else .049-j*.023
				var a := root+Vector3(p.x*side,p.y,.054*j)
				var b := root+Vector3(q.x*side,q.y,.054*(j+1))
				var join := a.direction_to(b)*.012
				s.bar(a-join,b+join,f,f,0x4d3525)
				if j==points.size()-2:
					s.bar(b,b+join*5,.014,.014,0xbb976a)
