extends RefCounted
## Constitution avenue at Covadonga and the entrance to Calle Real, November 2024.
## Keep the road graph, house origins and delivery points intact.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const Turn = preload("res://scripts/zaragoza_toledo.gd")
const WEST := [Vector2(52.4,-410.34),Vector2(51.26,-402.55),Vector2(49.66,-395.07),
	Vector2(46.43,-386.13),Vector2(42.59,-379.16)]
const EAST := [Vector2(58.78,-443.09),Vector2(58.83,-439.93),Vector2(59.52,-433.38),
	Vector2(59.88,-424.21),Vector2(60.04,-412.1),Vector2(60.19,-408.5),Vector2(60.52,-407.97),
	Vector2(60.94,-407.41),Vector2(61.57,-407.03),Vector2(62.29,-406.66),Vector2(74.65,-407.5)]
const BAY := [Vector2(73.16,-404.02),Vector2(60.74,-402.13),Vector2(59.78,-401.49),
	Vector2(58.99,-400.97),Vector2(58.65,-400.11),Vector2(58.76,-398.48),Vector2(61.16,-378.6)]
const TIP := [Vector2(37.69,-356.0),Vector2(48.65,-378.53),Vector2(49.21,-379.15),
	Vector2(49.81,-379.29),Vector2(53.76,-379.08),Vector2(54.42,-378.77),Vector2(54.87,-378.16),
	Vector2(57.16,-368.85),Vector2(59.61,-364.0)]
const LINES := [WEST,EAST,BAY,TIP]
const PIT := [Vector2(59.73,-435.72),Vector2(60.27,-429.91),Vector2(60.45,-425.91),
	Vector2(60.43,-420.6),Vector2(60.53,-415.34),Vector2(60.58,-410.14)]
const FOOTWAYS := ["constitucion_79","real_93","real_91","real_89","constitucion_106",
	"constitucion_104","cov_c102","constitucion_100","constitucion_98","real_80","real_87","real_85","real_83","real_78"]
const SIGNS := [
	[Vector2(51.38,-405.13),Vector2(.16,-.98),"real_crossing"],
	[Vector2(60.92,-407.93),Vector2(.99,-.12),"stop"]]

# Lay the kerbs and tree pits in the same static mesh as Arroyuelo.
static func pave(f) -> void:
	var west := WEST + [Vector2(41.47,-379.75),Vector2(45.03,-386.68),Vector2(48.21,-395.41),
		Vector2(49.57,-402.64),Vector2(51.07,-410.34)]
	var east := EAST + [Vector2(74.65,-408.36),Vector2(62.27,-407.42),Vector2(62.1,-420.16),
		Vector2(62.41,-425.75),Vector2(62.63,-429.55),Vector2(59.95,-443.25)]
	var bay := BAY + [Vector2(62.35,-378.73),Vector2(60.88,-391.57),Vector2(60.02,-400.48),
		Vector2(60.63,-401.18),Vector2(73.16,-403.26)]
	var tip := TIP + [Vector2(56.71,-364.0),Vector2(55.94,-368.62),Vector2(53.67,-377.67),Vector2(49.72,-378.03),Vector2(38.69,-355.5)]
	f._sheet("AcerasReal",[west,tip]+preload("res://scripts/real_parra.gd").corners(f),f._paving(true,153),.037)
	f._sheet("AcerasCovadonga",[east,bay],f._paving(true,248),.037)
	# The two road ribbons leave a long tiled triangle in the middle of the junction.
	f._sheet("CalzadaReal",[[Vector2(46.3,-377.28),Vector2(51.34,-397.56),Vector2(58.5,-397.56),
		Vector2(61.32,-378.7),Vector2(63,-364),Vector2(56.78,-364),Vector2(55.8,-367),Vector2(53.35,-377.98),
		Vector2(50.15,-378.1),Vector2(39.6,-355.9),Vector2(36.8,-357.6)],
		[Vector2(59.04,-413.64),Vector2(61.57,-409.65),Vector2(74.2,-408.03),
		Vector2(74.5,-405.98),Vector2(60.63,-405.8),Vector2(59.12,-407.55)],
		# Cover the strip of recessed map tiles left outside both kerbs on Real.
		[Vector2(42.32,-379.15),Vector2(43.48,-378.92),Vector2(33.66,-358.15),
		Vector2(32.66,-358.47),Vector2(38.56,-371.28)],
		[Vector2(30.42,-354.42),Vector2(31.57,-353.74),Vector2(26.69,-343.1),
		Vector2(26.12,-344.45),Vector2(30.39,-353.78)]],
		f.world._tmat(0x77727a,"asphalt",3.0),.015)
	f._kerb(WEST,false,-1.0)
	f._kerb(EAST,false,1.0,4,8)
	f._kerb(BAY,false,1.0)
	f._kerb(TIP,false,-1.0,6,6)
	var slim := CylinderShape3D.new()
	slim.height = 4.0
	slim.radius = .21
	var u := Vector2(.098,.995).normalized()
	for i in PIT.size():
		var p: Vector2 = PIT[i]
		f._square(p,u,u.orthogonal(),.405,.047,0xad6a54)
		f._square(p,u,u.orthogonal(),.302,.052,0x68402d)
		f.world._tree_add(p.x,p.y,4,[.72,.8,.69,.76,.93,.74][i],.10)
		var tree: Dictionary = f.world.tree_info.back()
		# Only these young pollards have slim trunks. Do not edit the shared shape.
		tree.shape.shape = slim
		var stem: Transform3D = tree.xf_t
		stem.basis.x *= .59
		stem.basis.z *= .59
		tree.xf_t = stem

# A continuous run of pale blocks either side of the window, not a painted frame.
static func _blocks(c,w: float) -> void:
	for frac in [.025,.283,.59,.979]:
		var x: float = w*frac
		for i in 12:
			c.box(x-.231,.65+i*.699,.003,.462,.59,.036,0xe4d8c6)
	for i in 4:
		c.box(.01,.012+i*.137,.005,w-.02,.012,.02,0x908679)
	Street._ribs(c,.795*w,3.16,.1,2.4,0x815e44)
	c.box(.795*w-1.54,2.33,-.141,3.08,.23,.034,0x503b30)
	for i in 22:
		c.box(.795*w-1.52+i*.142,2.33,-.1,.022,.23,.016,0xad8459)

static func _posters(c,w: float) -> void:
	# Several overlapping runs of faded bills. No real ads or phone numbers.
	var inks := [0x9ca7a4,0x424454,0xad6862,0xd78c9c,0x56728b,0x965340]
	for i in 15:
		var col := i%8
		var x: float = .24+col*.712+(.27 if i>=8 else 0)
		var y := (1.36 if i<8 else .65)+.12*sin(3.9*i)
		var z := .009+(0.034 if i>=8 else 0.0)+.004*(i%2)
		var ink: int = inks[(i*5)%inks.size()]
		c.box(x,y,z,.77,.94,.006,0xdacdb8 if i%3 else 0xd8d9d3)
		c.box(x+.03,y+.714,z+.007,.708,.18,.009,ink)
		c.box(x+.08,y+.28,z+.007,.58,.346,.009,ink if i%2 else 0x686061)
		for j in 2:
			c.box(x+.05,y+.08+j*.076,z+.008,.54+.105*j,.029,.008,0x514b46)
		for j in 5:
			c.box(x+.076+j*.122,y+.75,z+.018,.081,.072+.031*(j%2),.009,0xede2c9)
		if i%2==0:
			c.box(x+.175,y+.33,z+.019,.27,.25,.009,ink)
		else:
			c.box(x+.15,y+.437,z+.019,.43,.037,.009,0xe6d4c0)
	c.box(-.03,2.54,.014,w+.065,.12,.17,0x884735)
	# Fresh bills and the enamel plate are drawn by carteles_real.gd.

# Wooden ribs behind the shopfront on the narrow end of the red house.
static func _shop(c,w: float) -> void:
	for x in [.093,.357,.643,.907]:
		c.box(x*w-.039,.02,.025,.078,2.58,.073,0x52352e)
	for y in [.08,.44,2.23,2.62,3.32]:
		c.box(.25,y,.032,w-.5,.077,.095,0x5f3b32)
	c.box(.23,2.74,.026,w-.46,.48,.085,0xd1ae94)
	c.box(w*.36,.07,.008,w*.28,.36,.013,0x4c4946)
	c.box(w*.54,.94,.096,.04,.32,.068,0xc5ac87)
	for x in [.06,.94]:
		c.box(x*w,2.28,.085,.043,1.02,.08,0x513e36)
		c._bar(Vector2(x*w,2.66),Vector2(x*w+(.3 if x<.5 else -.3),3.29),.18,.041,0x513e36)
	c.box(-.03,6.37,0,w+.06,.117,.156,0xe9c8a9)

# Five glass panes across the chamfer above Covadonga, with a matching brick apron.
static func _bay(c) -> void:
	var pts := [Vector2(62.15,-401.45),Vector2(61.85,-401.94),Vector2(60.34,-401.69),
		Vector2(59.43,-400.69),Vector2(59.65,-398.85),Vector2(60.22,-398.56)]
	for i in pts.size()-1:
		var w: float = Turn._turn(c,pts[i],pts[i+1])
		c.box(-.04,3.15,-.29,w+.08,.73,.32,"brick_orange")
		c.box(-.04,3.79,-.08,w+.08,.104,.168,0xe3ceb3)
		c.box(0,3.89,-.067,w,1.91,.083,0x74828a)
		c.box(.015,3.95,.019,w-.03,1.29,.013,0xb5b8af)
		for t in [0,.5,1]:
			c.box(t*w-.028,3.86,.037,.056,1.95,.053,0xf0e3ce)
		c.box(-.045,5.75,-.29,w+.09,.63,.36,"brick_orange")
		c.box(-.09,6.26,-.46,w+.18,.156,.656,0xe6d0ad)

static func finish(c) -> void:
	var w: float = c.length
	var old: Transform3D = c._xf
	Street._wire(c,w,2.68 if c.id=="real_93" else 2.89)
	match c.id:
		"real_80":
			for x in [.105,.30,.485]:
				var at: float = x*w
				c.box(at-1.96,2.58,.033,3.92,.1,.135,0x5f4338)
				for s in [-1,1]:
					c.box(at+s*1.86,2.04,.05,.032,.57,.047,0x49332c)
			c.box(0,6.41,.03,w,.105,.099,0xe6c6a9)
			_shop(c,Turn._turn(c,Vector2(53.75,-377.77),Vector2(49.63,-378.12)))
		"real_93":
			_posters(c,w)
		"constitucion_81":
			_blocks(c,w)
			Trim._meter(c,.39,2.47)
		"constitucion_83":
			Trim._meter(c,.141*w,1.81)
			Street._pipe(c,w-.15,6.31)
			for i in 9:
				c.box(.01,.25+i*.293,.006,w*.079,.012,.008,0x91857c)
		"constitucion_79":
			Trim._meter(c,.38*w,1.41)
			c.box(.01,3.14,.015,w-.02,.147,.45,0x99533d)
			for s in [-1,1]:
				c.box(.492*w+s*.883,0,.03,.164,2.79,.16,"brick_orange")
			c.box(.492*w-.963,2.71,0,1.93,.11,.214,0xd29d7e)
			c.box(.367*w,0,.04,.34,.47,.27,0x855840)
			for i in 4:
				c.box(.354*w+i*.081,.44,.065,.201,.55+.51*sin(.9+i*.83),.198,0x536e37)
		"constitucion_100":
			Trim._cooler(c,6.4,5.53)
			_bay(c)
		"cov_c102":
			Trim._meter(c,.69,2.36)
			var length: float = Turn._turn(c,Vector2(62.01,-420.16),Vector2(62.21,-407.33))
			Street._wire(c,length,2.65)
		"constitucion_106":
			Street._pipe(c,w-.12,6.2)
		"real_91":
			c.box(.09,3.035,.001,w-.18,.127,.162,0xbd845f)
			c.box(.567*w,2.66,.05,.09,3.9,.13,0x824832)
	c._xf = old
