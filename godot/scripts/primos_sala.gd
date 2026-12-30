extends RefCounted
## The room behind the chequered window on Teniente Infante.
const Salon = preload("res://scripts/pelu_sala.gd")
const WOOD := 0x78442f
const DARK := 0x472924
const INK := 0x203841
const GOLD := 0xe6be83
const MILK := 0xfff1de
const RED := 0xa62b31
const BLUE := 0x2d5690
const STEEL := 0xb8c3c4

static func furnish(s) -> void:
	s.probador_spot = s.in_door+Vector2(.86,4.85)
	# Quads in one batch, coplanar with each other, just above the solid deck.
	for i in 16:
		for j in 18:
			if (i+j)%2:
				continue
			var a := Vector3(-3.8+i*.475,.002,j*8.6/18)
			var b := a+Vector3(.475,0,8.6/18)
			s.quad(a,Vector3(b.x,a.y,a.z),b,Vector3(a.x,a.y,b.z),MILK,Vector3.UP)
	for side in [-1,1]:
		var x: float = side*3.761
		s.box(x-.034,.013,0,.068,.965,8.6,WOOD)
		for j in 22:
			s.box(x-.049,.043,.073+j*.39,.098,.918,.042,DARK)
		s.box(x-.068,.945,0,.136,.07,8.6,GOLD)
		s.box(x-.056,2.795,0,.112,.037,8.6,RED)
		s.box(x-.056,3.045,0,.112,.037,8.6,BLUE)
	# One long silvered mirror. Brass light fittings and the shop name above it.
	s.box(-1.86,.89,8.48,5.55,1.718,.108,WOOD)
	s.box(-1.79,.925,8.432,5.41,1.629,.061,GOLD)
	s.box(-1.743,.974,8.411,5.316,1.54,.034,0x88aaaf)
	for x in [-1.57,.79,2.38]:
		for i in 2:
			s.bar(Vector3(x+i*.19,1.106,8.397),Vector3(x+.64+i*.19,2.419,8.397),.12 if i==0 else .04,.009,0xbfd6d6)
	for i in 5:
		var x := -1.32+1.12*i
		s.box(x-.25,2.58,8.34,.5,.132,.231,GOLD)
		s.drum(Vector3(x,2.488,8.336),.122,.145,.164,0xfff5cc,12)
		s.drum(Vector3(x,2.448,8.336),.059,.122,.04,0xfff5cc,12)
	s._text("L O S   P R I M O S",Vector3(.915,3.045,8.55),78,GOLD,.0044).rotation.y = PI
	for x in [-1.57,3.4]:
		s.box(x-.29,3.028,8.534,.58,.035,.048,GOLD)
	# Continuous counter and four banks of drawers.
	s._wall(Vector3(.915,.43,8.222),Vector3(5.45,.86,.682),DARK)
	s.box(-1.855,.86,7.815,5.54,.1,.76,MILK)
	for i in 4:
		for j in 3:
			var x := -1.783+1.355*i
			var y := .099+j*.248
			s.box(x,y,7.85,1.322,.222,.045,WOOD)
			s.box(x+.515,y+.087,7.804,.29,.041,.06,GOLD)
	for x in [-.42,2.34]:
		Salon.station(s,x,true)
		for i in 4:
			Salon._product(s,Vector3(x-.954+i*.142,.96,8.117),i)
		# Lather bowl, brush and chrome clipper.
		s.drum(Vector3(x+.78,.96,8.06),.091,.152,.118,STEEL)
		s.drum(Vector3(x+.78,1.078,8.06),.139,.123,.02,MILK)
		s.drum(Vector3(x+.535,.96,8.02),.066,.045,.112,DARK)
		s.drum(Vector3(x+.535,1.072,8.02),.045,.082,.084,GOLD)
		s.box(x-.071,.961,7.92,.109,.065,.25,INK)
		s.box(x-.079,1.011,7.907,.126,.041,.06,STEEL)
	_towels(s)
	_waiting(s)
	for i in 2:
		var z := 2.696+i*.981
		s.box(-1.79,.253,z,.018,.532,.723,GOLD)
		s.box(-1.771,.27,z+.017,.015,.498,.69,INK)
	# Ledger, a stack of cards and the little brass service bell.
	s.box(-2.362,1.036,2.54,.413,.041,.566,DARK)
	s.box(-2.338,1.077,2.565,.364,.01,.51,MILK)
	for i in 6:
		s.box(-2.29,1.089,2.651+i*.062,.254,.005,.009,INK)
	s.box(-2.348,1.036,3.26,.136,.074,.21,MILK)
	s.drum(Vector3(-2,1.036,3.63),.135,.135,.044,DARK)
	s.drum(Vector3(-2,1.08,3.63),.129,.069,.08,GOLD)
	s.drum(Vector3(-2,1.16,3.63),.026,.041,.041,STEEL)

static func _towels(s) -> void:
	s._wall(Vector3(-2.764,1.33,8.326),Vector3(1.619,2.66,.47),DARK)
	for j in 5:
		var y := .146+j*.502
		s.box(-3.576,y,7.964,1.62,.075,.556,WOOD)
		for i in 3:
			s.box(-3.514,y+.075+i*.106,7.975,.788,.094,.36,[MILK,RED,STEEL][j%3])
			Salon._product(s,Vector3(-2.552+i*.178,y+.075,8.018),j)
	# The traditional barber colours in a framed panel beside the till.
	s.box(-3.788,1.12,5.968,.092,1.544,.789,DARK)
	s.box(-3.695,1.161,6.009,.024,1.462,.707,MILK)
	for i in 6:
		var y := 1.24+i*.2
		s.bar(Vector3(-3.658,y,6.071),Vector3(-3.658,y+.3,6.657),.03,.044,RED if i%2 else BLUE)
	for z in [6.071,6.657]:
		s.box(-3.639,1.16,z-.017,.022,1.465,.034,GOLD)

static func _waiting(s) -> void:
	s._wall(Vector3(3.256,.19,2.854),Vector3(.906,.38,3.246),DARK)
	for i in 4:
		var z := 1.262+i*.797
		s.box(2.77,.38,z,.943,.184,.782,RED)
		s.box(3.509,.558,z,.196,.632,.782,RED)
		for j in 3:
			s.box(3.49,.862,z+.122+j*.25,.026,.043,.044,GOLD)
	for z in [1.209,4.375]:
		s.box(2.78,.384,z,.918,.392,.145,WOOD)
	# Framed barber's tools, facing the till.
	for i in 3:
		var z := 1.84+i*1.04
		s.box(3.706,1.473,z-.442,.076,1.087,.884,DARK)
		s.box(3.69,1.512,z-.404,.029,1.011,.808,MILK)
		s.box(3.671,1.562,z-.354,.024,.91,.708,[RED,INK,BLUE][i])
		var p := Vector3(3.643,1.992,z)
		if i==1:
			for side in [-1,1]:
				s.bar(p+Vector3(0,-.224,-side*.113),p+Vector3(0,.302,side*.19),.037,.041,MILK)
				for k in 12:
					var a := TAU*k/12
					var b := TAU*(k+1)/12
					var c := p+Vector3(0,-.258,side*.126)
					s.bar(c+Vector3(0,.086*sin(a),.086*cos(a)),c+Vector3(0,.086*sin(b),.086*cos(b)),.024,.023,GOLD)
		else:
			for j in 3:
				s.bar(p+Vector3(0,-.316+j*.198,-.23),p+Vector3(0,-.051+j*.198,.23),.056,.059,MILK)
	s.box(2.911,.566,1.568,.362,.057,.43,MILK)
	s.box(2.943,.624,1.6,.37,.025,.421,BLUE)
	s.box(2.986,.651,1.647,.05,.004,.316,MILK)
