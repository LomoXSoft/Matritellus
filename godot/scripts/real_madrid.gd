extends RefCounted
## Calle Real between the travesías and Madrid / Alameda. November 2024.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const Turn = preload("res://scripts/zaragoza_toledo.gd")
const FRONTS := ["real_59","real_57","real_55","real_53","real_58","real_56","real_54",
	"real_52","real_49","real_47","madrid_2","real_48"]
const A := Vector2(-46.26,-225.09)
const B := Vector2(-34.54,-214.31)
const C := Vector2(-28.85,-226.92)
const FRAME := [A,B,C,Vector2(-39.78,-231.39),Vector2(-40.87,-228.7),Vector2(-44.47,-230.35)]
const SITE := [Vector2(-15.53,-251.75),Vector2(-19.1,-242.43),Vector2(-25.61,-228.67),
	Vector2(-32.68,-213.74),Vector2(-33.13,-213.35),Vector2(-33.88,-213.1),
	Vector2(-34.87,-213.32),Vector2(-46.98,-224.17),Vector2(-54,-229.8)]
const SALMON := [Vector2(-10.14,-250.64),Vector2(-14.44,-240.68),Vector2(-19.18,-232.98),
	Vector2(-21.87,-226.14),Vector2(-20.98,-225.37),Vector2(-24.59,-217.21),
	Vector2(-28.0,-209.37),Vector2(-28.01,-208.99),Vector2(-27.8,-208.57),
	Vector2(-18.87,-202.01)]
const FLATS := [Vector2(-46.58,-217.81),Vector2(-35.96,-209.69),Vector2(-35.59,-209.04),
	Vector2(-35.59,-208.41),Vector2(-39.1,-199.57),Vector2(-40.77,-193.56)]
const CEMENT := [Vector2(-18.13,-196.83),Vector2(-29.53,-204.34),Vector2(-30.02,-204.41),
	Vector2(-30.45,-204.21),Vector2(-30.73,-203.84),Vector2(-36.48,-189.69)]

static func pave(f) -> void:
	var tile: Material = f._paving(true,162)
	if tile is ShaderMaterial:
		tile.set_shader_parameter("origin",Vector2(-60,-357))
	f._sheet("DameroMadrid",[
		SITE+[Vector2(-54,-230.09),Vector2(-46.65,-224.96),A,B,C,Vector2(-23.56,-239.16),Vector2(-20.87,-246.74),Vector2(-18.55,-253.28)],
		SALMON+[Vector2(-18.21,-202.91),Vector2(-26.88,-209.06),Vector2(-19.59,-226.13),
			Vector2(-20.68,-226.52),Vector2(-17.77,-233.31),Vector2(-16.51,-233.4),Vector2(-9.13,-250.21)],
		FLATS+[Vector2(-43.26,-193.43),Vector2(-36.71,-209.09),Vector2(-47.11,-217.12)],
		CEMENT+[Vector2(-35.56,-189.32),Vector2(-29.83,-203.36),Vector2(-18.62,-195.99)]],tile,.037)
	# The flat street atlas leaves a tongue of checkered tiles beyond
	# the scaffold kerb and the old garage apron in front of the skip.
	f._sheet("FirmeMadrid",[
		[SITE[1],SITE[2],SITE[3],SITE[4],SITE[5],SITE[6],Vector2(-34.2,-210.98),
			Vector2(-31.52,-211.31),Vector2(-23.91,-228.42),Vector2(-18.27,-242.12)],
		[SALMON[2],SALMON[3],SALMON[4],SALMON[5],SALMON[6],Vector2(-29.53,-209.87),
			Vector2(-20.36,-233.47)],
		[FLATS[2],FLATS[3],FLATS[4],FLATS[5],Vector2(-38.39,-192.59),
			Vector2(-32.68,-207.85),Vector2(-34.2,-209.55)],
		[SALMON[7],SALMON[8],Vector2(-19.73,-200.55),Vector2(-28.36,-206.91)]],f.world._tmat(0x77727a,"asphalt",3.0),.015)
	for line in [SITE,FLATS]:
		f._kerb(line,false,-1.0,-1,-1,false)
	for line in [SALMON,CEMENT]:
		f._kerb(line,false,1.0,-1,-1,false)

# The bases of the frames follow the slope. The slab and the courses of
# hollow brick meet at the same height on both sides of the scaffold.
static func _scaffold(c,a: Vector2,b: Vector2,mesh_left: bool) -> void:
	var w := Turn._turn(c,a,b)
	var bays := 5
	var step := w/bays
	var brick := "brick_orange"
	var tube := 0xc06c2b
	c.box(.28,-2.27,-.92,w-.56,3.01,.29,brick)
	c.box(.37,.74,-.92,w-.74,.18,.32,0xc3b9a6)
	c.box(.37,2.77,-.92,w-.74,.23,.33,0xb7ac9a)
	c.box(.37,3,-.92,w-.74,.53,.26,brick)
	for i in bays:
		var x := step*i
		var gap := .52 if i%2==0 else .24
		c.box(x+(.37 if i==0 else 0),.92,-.92,step*gap-(.37 if i==0 else 0),1.85,.29,brick)
		c.box(x+step-(.61 if i==bays-1 else .23),.92,-.92,.23,1.85,.29,brick)
		if i%2==0:
			c.box(x+step*gap,.92,-.92,step*(1-gap)-(.61 if i==bays-1 else .23),.66,.29,brick)
		c.box(clampf(x-.08,.41,w-.6),-2.27,-.94,.19,5.28,.37,0xaa9b88)
		var bar_y := .22 if i%2==0 else 2.26
		c._bar(Vector2(x,bar_y),Vector2(x+step,2.48-bar_y),.037,.048,0xc38650)
		c.box(x+.008,1.77,-.54,step-.018,.079,.53,0xa68868)
		if (mesh_left and i==0) or (not mesh_left and i>=bays-2):
			for j in 6:
				var u := x+j*step/6
				var high := 1.77-.097*sin(PI*j/6.0)
				var low: float = c._ground(u,.04,-.04).y
				c.box(u,low,.062,step/6+.002,high-low,.028,[0x23684e,0x2d7359,0x2c7556][j%3])
	for i in bays+1:
		var x := i*step
		var foot: float = c._ground(x,0,-.08).y
		c.box(x-.029,foot,-.029,.058,4.44-foot,.058,tube)
		c.box(x-.1,foot,-.12,.2,.17,.24,0x827a6a)
		for y in [1.71,3.8]:
			c.box(x-.027,y,-.68,.054,.047,.71,tube)
	for y in [.21,1.69,2.32,2.94,3.91]:
		c.box(0,y,-.024,w,.047,.048,tube if y>1.8 else 0xb5ab96)

static func _works(c) -> void:
	_scaffold(c,A,B,false)
	_scaffold(c,B,C,true)
	c.box(.21,-2.14,-1.31,.84,5.66,.47,"brick_orange")
	c.box(.59,-.34,-.16,.145,5.81,.145,0x886141)
	c.box(.41,4.73,-.19,.47,.088,.19,0x5c4d42)
	# Recessed safety board and a small stack of unused bricks.
	c.box(3.43,1.91,.039,.86,.61,.038,0xf6f2dd)
	c.box(3.46,2.36,.08,.8,.125,.014,0x276086)
	for j in 3:
		c.box(3.511+.253*j,2.088,.08,.183,.182,.014,0x357191)
		c.box(3.54+.253*j,2.143,.096,.126,.055,.013,0xf8f2ed)
	for i in 3:
		c.box(5.77+i*.12,.91+i*.183,-.52,1.28-i*.25,.174,.37,0xb05235)
	# Rear party walls close the yard without blocking the two street fronts.
	for i in range(2,FRAME.size()):
		var w := Turn._turn(c,FRAME[i],FRAME[(i+1)%FRAME.size()])
		c.box(-.035,-2.27,-.27,w+.07,6.29,.27,"brick_red")
		c.box(-.054,4.02,-.31,w+.108,.094,.36,0xbca48c)

# A continuous gallery wrapped around a convex corner. Points follow the
# wall in the house frame. The rounded end has its own rail and soffit.
static func _gallery(c,w: float,other: Vector2,left: float,right: float,radius: float,y: float,iron: int) -> void:
	var origin := Vector2(w,0)
	var dir: Vector2 = origin.direction_to(c._local(other))
	var angle := dir.angle()
	var pts := [origin+Vector2(-left,0),origin+Vector2(-left,radius)]
	for i in 9:
		pts.append(origin+Vector2(0,radius).rotated(angle*i/8))
	pts.append(origin+dir*right-dir.orthogonal()*radius)
	pts.append(origin+dir*right)
	for i in pts.size()-1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i+1]
		var u := a.direction_to(b)
		var length := a.distance_to(b)
		c._xf = Transform3D.IDENTITY
		for h in [y,y-.148]:
			c.tri(Vector3(w,h,0),Vector3(a.x,h,a.y),Vector3(b.x,h,b.y),0xe2c0a3,Vector3.UP if h==y else Vector3.DOWN)
		c._xf = Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(a.x,0,a.y))
		c.box(-.007,y-.15,-.062,length+.014,.16,.069,iron)
		for h in [.084,.857,.99]:
			c.box(-.01,y+h,-.022,length+.02,.034,.036,iron)
		var count := ceili(length/.154)
		for j in count:
			c.box(j*length/count-.012,y,-.015,.026,.99,.028,iron)
	c._xf = Transform3D.IDENTITY

static func finish(c) -> void:
	var w: float = c.length
	var old: Transform3D = c._xf
	Street._wire(c,w,3.23 if c.id=="real_58" else 2.88)
	match c.id:
		"real_53":
			Trim._meter(c,w-.32,1.52)
			_works(c)
		"real_55":
			for x in [.384,.641,.868]:
				for i in 10:
					c.box(w*x-.6+i*.132,.8,.046,.024,1.72,.026,0xe9e0ca)
				for y in [.804,.93,2.35,2.49]:
					c.box(w*x-.659,y,.034,1.318,.032,.04,0xeee3cc)
			c._xf.origin.z = .43
			for i in 6:
				c.box(.01,3.37+i*.515,.004,w-.02,.029,.012,0xf2deb9)
			for i in 8:
				var x := .41+i*1.25
				for j in 6:
					var at := fmod(x+.625*(j%2),w)
					c.box(at,3.4+j*.515,.004,.03,.484,.014,0xedd7b5)
		"real_57":
			Street._pipe(c,.129,6.32)
		"real_59":
			Trim._cooler(c,w*.682,3.89)
			c.box(0,2.59,.004,w,.192,.033,0x837563)
		"real_58":
			# The recessed window, lettering and shutter belong to peluqueria_garaje.gd.
			Trim._cooler(c,w-.765,3.81)
			Street._pipe(c,w-.103,6.26)
			Street._ribs(c,w*.831,2.03,.02,2.55,0x656567)
		"real_56":
			Trim._meter(c,w*.5,1.47)
			c.box(.008,2.67,0,w-.016,.077,.08,0xd3cdbc)
		"real_54":
			Trim._valance(c,.026,2.72,w*.54,.485,0xe0d3ab,0x879b71)
			c.box(0,3,-.02,w,.12,.476,0xb48d76)
			# The blue-grey gate is set back at the change in alignment.
			var gate := Turn._turn(c,Vector2(-19.53,-226.12),Vector2(-21,-222.7))
			c.box(.095,-.51,.017,gate-.19,3.16,.048,0x929eaa)
			for i in 22:
				c.box(.143+i*(gate-.286)/21.0,-.51,.065,.021,3.15,.016,0x7d8b97)
			c.box(.1,2.59,.061,gate-.2,.079,.049,0x677381)
			c.box(.101,.072,.082,gate-.202,.048,.036,0x677381)
			c.box(gate*.5-.024,.04,.081,.048,2.55,.026,0x677381)
			Street._wire(c,gate,2.88)
		"real_52":
			Trim._cooler(c,w*.719,5.21)
			var corner := Vector2(-26.8,-209.09)
			var end := Vector2(-18.28,-202.84)
			_gallery(c,w,end,3.04,2.033,.81,3.04,0x393133)
			var side := Turn._turn(c,corner,end)
			Street._wire(c,side,2.86)
			Street._pipe(c,.283,2.85)
			for x in [3.8,4.73]:
				Trim._cooler(c,x,3.52)
			Trim._meter(c,4.646,1.49)
		"real_49":
			for y in [3.02,6.17]:
				_gallery(c,w,Vector2(-47.17,-217.01),3.12,.8,1.02,y,0x5c4034)
			for x in [2.41,3.32]:
				Trim._cooler(c,x,2.595)
			c._xf.origin.z = .39
			Trim._cooler(c,w*.367,7.99)
			c.box(0,6.045,.001,w,.06,.025,0xae7350)
			var side := Turn._turn(c,Vector2(-36.69,-209),Vector2(-47.17,-217.01))
			Street._wire(c,side,2.78)
		"madrid_2":
			_gallery(c,w,Vector2(-32.62,-196.77),2.27,2.23,1.1,3.02,0x353031)
			Trim._cooler(c,w*.295,2.55)
			Street._ribs(c,w*.17,2.55,.005,2.39,0xbdb6a9)
			var side := Turn._turn(c,Vector2(-29.88,-203.5),Vector2(-32.62,-196.77))
			Street._wire(c,side,2.79)
			c.box(side*.5-.405,.234,.015,.81,.41,.031,0x37302d)
			for i in 6:
				c.box(side*.5-.38+i*.146,.227,.046,.026,.429,.016,0x756964)
		"real_47","real_48":
			Street._pipe(c,.142,6.35)
	c._xf = old
