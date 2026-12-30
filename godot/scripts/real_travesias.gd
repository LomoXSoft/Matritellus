extends RefCounted
## Real at the two travesías. The kerbs turn into the side streets before
## the road centre lines meet. Keep the four walks independent of the plots.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const Turn = preload("res://scripts/zaragoza_toledo.gd")
const FRONTS := ["real_71","real_69d","real_69","real_67","real_65","real_63",
	"real_68","real_66","real_64","tralemania_1","real_62","real_60"]
const NORTH := [Vector2(6.7,-303.4),Vector2(4.29,-300.58),Vector2(-4.46,-281.59),
	Vector2(-4.89,-281.15),Vector2(-5.46,-281.03),Vector2(-6.07,-281.22),Vector2(-6.79,-281.68),Vector2(-14.21,-288.13)]
const SOUTH := [Vector2(-11.93,-280.03),Vector2(-6.88,-273.51),Vector2(-6.48,-272.96),
	Vector2(-6.4,-272.39),Vector2(-6.59,-271.78),Vector2(-14.83,-254.07),Vector2(-15.53,-251.75)]
const PHOTO := [Vector2(13.23,-303.74),Vector2(8.22,-292.93),Vector2(1.09,-276.31),
	Vector2(1.07,-275.81),Vector2(1.32,-275.42),Vector2(1.76,-275.09),Vector2(22.39,-263.12),Vector2(23.91,-261.6),Vector2(26.99,-260.42)]
const STONE := [Vector2(6.02,-265.73),Vector2(-1.48,-268.55),Vector2(-1.99,-268.63),
	Vector2(-2.44,-268.42),Vector2(-2.71,-268.01),Vector2(-10.14,-250.64)]

static func pave(f) -> void:
	var mat: Material = f._paving(true,162)
	if mat is ShaderMaterial:
		mat.set_shader_parameter("origin",Vector2(-36,-390))
	f._sheet("AcerasTravesias",[
		NORTH+[Vector2(-13.57,-288.81),Vector2(-6.38,-282.43),Vector2(3.42,-304.84)],
		SOUTH+[Vector2(-18.55,-253.28),Vector2(-13.94,-262.47),Vector2(-13.28,-262.86),Vector2(-8.1,-273.14),Vector2(-14.44,-278.16)],
		PHOTO+[Vector2(27.32,-261.31),Vector2(24.23,-262.48),Vector2(22.84,-263.88),Vector2(2.07,-275.95),Vector2(5.71,-284.58),Vector2(9.38,-292.77),Vector2(14.23,-303.29)],
		STONE+[Vector2(-9.13,-250.21),Vector2(-1.72,-267.62),Vector2(6.28,-262.59)]],mat,.037)
	# Hide the underlying map ribbon on the carriageway side of the new curves.
	f._sheet("FirmeTravesias",[[Vector2(6.49,-303.49),Vector2(10.43,-301.68),
		Vector2(-12.15,-250.02),Vector2(-15.78,-251.84),Vector2(-7.49,-272.69),
		Vector2(-13.91,-278.74),Vector2(-12.78,-280.49),Vector2(-5.27,-276.28),
		Vector2(-4.95,-281.54)],
		[Vector2(1.02,-275.36),Vector2(6.58,-272.33),Vector2(6.0,-265.57),
		Vector2(-1.97,-268.31),Vector2(-3.81,-265.92),Vector2(-4.15,-266.7)]],f.world._tmat(0x77727a,"asphalt",3.0),.015)
	for line in [NORTH,SOUTH]:
		f._kerb(line,false,-1.0)
	for line in [PHOTO,STONE]:
		f._kerb(line,false,1.0)

static func _courses(c,w: float,ys: Array) -> void:
	for y in ys:
		c.box(.01,y,.002,w-.02,.041,.013,0xf2e5ce)

# Recess the shutter behind an iron gallery. Sweep the rail round the chamfer.
static func _gallery(c,w: float) -> void:
	var pts := [Vector2(w-2.65,.36),Vector2(w-2.65,1.45),Vector2(w-.38,1.45),
		Vector2(w+1.59,-.34),Vector2(w+1.78,-2.62),Vector2(w+.67,-2.72)]
	for i in pts.size()-1:
		var u: Vector2 = pts[i].direction_to(pts[i+1])
		var span: float = pts[i].distance_to(pts[i+1])
		c._xf = Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(pts[i].x,0,pts[i].y))
		c.box(-.012,2.966,-.81,span+.024,.209,.857,0xeee2cf)
		c.box(-.02,6.295,-.76,span+.04,.139,.884,0x965431)
		if i==1 or i==3:
			c.box(0,3.17,-1.24,span,3.17,.68,"brick")
		if i==2:
			c.box(-.008,3.17,-1.34,span+.016,3.17,.8,"brick")
			c.box(.407,3.2,-.54,span-.814,2.43,.043,0x604536)
			c.box(.453,3.22,-.49,span-.906,2.36,.017,0xefe9dc)
			for j in 22:
				c.box(.452,3.28+j*.102,-.471,span-.904,.011,.01,0xc3b9ab)
		if i==0 or i==4:
			c.box(-.003 if i==0 else span*.48,3.17,-.18,span*.52,3.17,.19,"brick")
		for y in [3.219,3.49,4.104]:
			c.box(-.016,y,-.021,span+.032,.036,.042,0x2d2626)
		var bays := ceili(span/1.05)
		for j in bays:
			var a := j*span/bays
			var b := (j+1)*span/bays
			c.box(a-.019,3.17,-.024,.038,.961,.046,0x2d2626)
			c._bar(Vector2(a,3.49),Vector2(b,4.11),0,.022,0x302728)
			c._bar(Vector2(a,4.11),Vector2(b,3.49),0,.022,0x302728)
	c._xf = Transform3D.IDENTITY
	for i in pts.size()-1:
		for y in [2.967,3.168,6.384]:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i+1]
			c.tri(Vector3(w-.86,y,-1.05),Vector3(a.x,y,a.y),Vector3(b.x,y,b.y),
				0xf2e5cf if y<4 else 0x984f2b,Vector3.DOWN if y<3 else Vector3.UP)

# Each photograph is one quad in the street batch. The studio portraits
# are rendered offline by tools/calle_real/reportajes.gd.
static func _print(c, index: int, x: float, y: float, side: float) -> void:
	var rim := 0xb48b51 if index in [0,3] else 0x835b42
	c.box(x,y,-.132,side,side,.058,rim)
	c.box(x+.016,y+.016,-.075,side-.032,side-.032,.008,0xfff6df)
	var left := x+.052
	var bottom := y+.052
	var right := x+side-.052
	var top := y+side-.052
	var corner := Vector2(index%2,index>>1)*.5
	# Keep the edge pixels of neighbouring prints out of the filtered image.
	var uv := [corner+Vector2(.003,.497),corner+Vector2(.497,.497),
		corner+Vector2(.497,.003),corner+Vector2(.003,.003)]
	c.quad(Vector3(left,bottom,-.062),Vector3(right,bottom,-.062),
		Vector3(right,top,-.062),Vector3(left,top,-.062),"reportajes",Vector3.BACK,uv)

static func _display(c,x: float) -> void:
	# Two stepped white plinths inside the dark reveal. The left shelf
	# carries the wedding prints, the right the christenings.
	c.box(x-.93,.518,-.154,1.86,1.87,.015,0x292527)
	for edge in [x-1.071,x+1.0]:
		c.box(edge,.45,-.012,.071,2.1,.075,0xf5ebd6)
	c.box(x-1.071,2.475,-.012,2.142,.075,.075,0xf5ebd6)
	c.box(x-1.105,.38,-.035,2.21,.084,.173,0xa52d30)
	c.box(x-1.085,.464,-.034,2.17,.019,.167,0xd6443b)
	for i in 2:
		var start := x-.907+i*.928
		var shelf := 1.306 if i==0 else 1.567
		c.box(start,.519,-.138,.886,.042,.113,0xe4ded3)
		c.box(start,shelf,-.138,.886,.042,.113,0xf5f2e9)
		for edge in [start,start+.847]:
			c.box(edge,.561,-.138,.039,shelf-.561,.105,0xe4ded3)
	_print(c,0,x-.906,1.348,.886)
	_print(c,2,x-.798,.561,.666)
	_print(c,1,x+.118,1.609,.694)
	_print(c,3,x+.081,.561,.765)

static func _photo(c,w: float) -> void:
	_courses(c,w,[2.58])
	var door := .304*w
	for i in 9:
		c.box(door-.56+.136*i,.025,.02,.026,2.22,.034,0xb64446)
	for y in [.81,1.91]:
		c.box(door-.6,y,.017,1.2,.049,.043,0x962c2d)
	# Painted chess rook beside the old studio.
	var x := door+1.6
	for rect in [[.65,.82,.087],[.747,.66,.118],[.871,.49,.79],[1.68,.64,.097],[1.79,.79,.153]]:
		c.box(x-rect[1]*.5,rect[0],.024,rect[1],rect[2],.013,0x322c2a)
		c.box(x-rect[1]*.5+.039,rect[0]+.022,.038,rect[1]-.078,rect[2]-.044,.01,0xeee4cd)
	for i in 4:
		c.box(x-.395+i*.227,1.94,.026,.109,.11,.015,0x302c28)
	for i in 3:
		c.box(x-.089,1.049+i*.18,.05,.18,.046,.014,0x302c28)
	_display(c,.443*w)
	Street._pipe(c,.501*w,6.26)
	var side := Turn._turn(c,Vector2(5.62,-284.59),Vector2(1.96,-275.9))
	_courses(c,side,[.808,2.58])
	_courses(c,side*.48,[3.53,5.76])
	Street._wire(c,side,2.84)

static func finish(c) -> void:
	var w: float = c.length
	var old: Transform3D = c._xf
	if c.id=="tralemania_1":
		# Take the cable above the lettering and back down at the corner.
		Street._wire(c,w,3.32)
		c._bar(Vector2(.018,2.84),Vector2(.018,3.32),.096,.027,Street.IRON)
	else:
		Street._wire(c,w,3.05 if c.id=="real_64" else 2.84)
	match c.id:
		"real_71":
			_courses(c,w,[2.6,5.73])
			for x in [.351,.594,.981]:
				c.box(x*w,.04,.003,.067,2.53,.022,0xf0dfc8)
			Street._pipe(c,w-.103,6.34)
		"real_69d","real_69":
			Trim._meter(c,w-.42,2.48)
			for i in int(w/.24):
				c.box(.064+i*.24,c.top-.152,.005,.107,.116,.184,0x76513a)
		"real_67":
			Street._pipe(c,w-.152,6.27)
			Trim._meter(c,w-.481,2.43)
			var side := Turn._turn(c,Vector2(-13.63,-288.74),Vector2(-6.31,-282.27))
			Street._wire(c,side,2.84)
		"real_65":
			Street._ribs(c,w*.758,3.78,.07,2.55,0x35312f)
			Trim._cooler(c,w*.556,2.69)
			c.box(.01,2.98,.001,w-.02,.18,.406,0xe9dfca)
			_gallery(c,w)
			var side := Turn._turn(c,Vector2(-7.97,-273.17),Vector2(-14.38,-278.23))
			c.box(.01,2.98,.001,side-.02,.18,.36,0xe9dfca)
			Street._wire(c,side,2.84)
		"real_63":
			_courses(c,w,[2.58,5.51])
			for x in [.167,.798]:
				for i in 6:
					c.box(w*x-.652,.83+i*.293,.117,1.304,.027,.03,0xddd4c6)
			Street._pipe(c,w-.134,6.36)
		"real_68":
			Street._ribs(c,w*.824,1.16,.13,2.48,0x151515)
			c.box(0,3.02,0,w,.079,.551,0x935334)
		"real_66","real_60":
			for floor in (2 if c.id=="real_66" else 1):
				for x in ([.039,.504,.957] if c.id=="real_66" else [.027,.251,.49,.962]):
					for j in 5:
						c.box(w*x-.155,3.386+floor*3.1+j*.49,.002,.31,.294,.062,0xd4bdab)
			Street._pipe(c,.123,c.top-.09)
		"real_64":
			Street._ribs(c,w*.687,3.49,.045,2.87,0x454442)
			c.box(w*.687-1.819,2.96,0,3.638,.115,.126,0x786357)
			Trim._meter(c,w*.39,1.88)
		"tralemania_1":
			_photo(c,w)
		"real_62":
			Street._pipe(c,w-.117,9.21)
			var side := Turn._turn(c,Vector2(6.33,-262.68),Vector2(-1.78,-267.75))
			Street._wire(c,side,2.84)
	c._xf = old
