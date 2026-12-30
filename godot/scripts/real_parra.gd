extends RefCounted
## Calle Real from the fork to the old houses below La Parra and Las Delicias.
## Detail built with the houses, in each front's local coordinates.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const Turn = preload("res://scripts/zaragoza_toledo.gd")
const FRONTS := ["real_87","real_85","real_83","real_81","real_79","real_73",
	"real_78","real_76","real_74","real_72","real_70"]
# Continue the same checker mesh and kerbs across the four corners. The
# map's two road ribbons overlap the foot of the houses at this junction.
const MIRADOR := [Vector2(42.59,-379.16),Vector2(38.74,-371.19),Vector2(33.05,-358.67),Vector2(32.62,-358.36),
	Vector2(31.99,-358.31),Vector2(31.41,-358.5),Vector2(20.98,-365.11)]
const PARRA := [Vector2(4.9,-369.49),Vector2(29.49,-355.45),Vector2(30.22,-355.03),
	Vector2(30.62,-354.42),Vector2(30.58,-353.76),Vector2(26.28,-344.45)]
const RED := [Vector2(37.69,-356),Vector2(37.63,-355.46),Vector2(37.88,-355.05),
	Vector2(38.26,-354.78),Vector2(45.98,-350.88)]
const DELICIAS := [Vector2(41.1,-347.85),Vector2(35.92,-350.66),Vector2(35.39,-350.78),
	Vector2(34.99,-350.64),Vector2(34.77,-350.33),Vector2(30.11,-340.19)]

static func corners(f) -> Array:
	for line in [MIRADOR,PARRA]:
		f._kerb(line,false,-1.0)
	for line in [RED,DELICIAS]:
		f._kerb(line,false,1.0)
	return [
		MIRADOR+[Vector2(21.42,-365.82),Vector2(31.69,-359.24),Vector2(37.38,-371.81),Vector2(41.47,-379.75)],
		PARRA+[Vector2(24.23,-345.49),Vector2(29.05,-354.74),Vector2(4.5,-368.76)],
		RED+[Vector2(46.35,-351.6),Vector2(38.69,-355.5)],
		DELICIAS+[Vector2(30.93,-339.81),Vector2(35.6,-349.94),Vector2(40.71,-347.12)]]

# The short opening between the white house and the rear of the brick
# house is a garage, closed at the back by the existing shed.
const LEFT := Vector2(11.84,-321.55)
const RIGHT := Vector2(13.9,-325.44)

static func garage_plot() -> PackedVector2Array:
	var back := LEFT.direction_to(RIGHT).orthogonal()*5.24
	return PackedVector2Array([LEFT,RIGHT,RIGHT+back,LEFT+back])

static func _garage(c) -> void:
	var a := LEFT
	var b := RIGHT
	var w := a.distance_to(b)
	c._tapia(c._local(a),c._local(b),3.49,[[.28,w-.28,0,2.96]],null,false,false,.22)
	Turn._turn(c,a,b)
	var y: float = c._ground(w*.5,0,0).y
	c.sheet_door(.26,c.FOOT,w-.52,y+3.06-c.FOOT,.18,0x848786,.237)
	c.box(.23,y+2.91,-.09,w-.46,.116,.224,0x5c5145)
	c.box(-.023,y+3.34,-5.24,w+.046,.21,5.51,0xb7aa8e)
	c.box(-.023,y+3.55,-5.24,w+.046,.063,5.52,0x876049)
	c.box(w*.5-.174,y+1.01,.012,.135,.032,.048,0x302a29)
	Street._wire(c,w,y+3.197)

# The corner bedroom projects beyond both walls, with a third shutter on the bevel.
static func _bay(c) -> void:
	var pts := [Vector2(-1.04,-1.92),Vector2(-.76,.04),Vector2(.16,.88),Vector2(2.42,.88),Vector2(2.42,.18)]
	for i in pts.size()-1:
		var u: Vector2 = pts[i].direction_to(pts[i+1])
		var w: float = pts[i].distance_to(pts[i+1])
		c._xf = Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(pts[i].x,0,pts[i].y))
		c.box(-.003,3.13,-.24,w+.006,3.21,.24,"brick_salmon")
		c.box(-.014,2.964,-.34,w+.028,.172,.37,0xf5ebd6)
		c.box(-.08,6.32,-.32,w+.16,.135,.48,0x76513a)
		if i<3:
			var width: float = w-.422
			c.box(.184,3.77,.002,width+.054,1.91,.042,0x895841)
			c.box(.211,3.81,.043,width,1.82,.024,0xf4eee2)
			for j in 17:
				c._bar(Vector2(.211,3.9+j*.102),Vector2(w-.211,3.9+j*.102),.069,.012,0xc0ad98)
			c.box(.16,3.735,.017,width+.102,.064,.125,0xede0c6)
	c._xf = Transform3D.IDENTITY
	for i in 3:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i+1]
		for y in [2.97,6.4]:
			c.tri(Vector3(1,y,-1.1),Vector3(a.x,y,a.y),Vector3(b.x,y,b.y),
				0xf3e6cf if y<3 else 0xa45530,Vector3.DOWN if y<3 else Vector3.UP)

static func _low(c,w: float,vents: Array,grilles: Array) -> void:
	for f in vents:
		var x: float = w*f
		c.box(x-.415,4.76,.003,.83,.088,.063,0x815538)
		c.box(x-.027,3.93,-.079,.054,.83,.093,0x694633)
	for f in grilles:
		var x: float = w*f
		for i in 6:
			c._bar(Vector2(x-.53,.78+i*.208),Vector2(x+.53,.78+i*.208),.123,.028,0x37422b)
	for i in int(w/.256):
		c.box(.04+i*.256,c.top-.092,.003,.13,.099,.216,0x805034)

static func finish(c) -> void:
	var w: float = c.length
	var old: Transform3D = c._xf
	Street._wire(c,w,2.84)
	match c.id:
		"real_87":
			Street._pipe(c,w-.117,5.73)
			for f in [.201,.506,.817]:
				c.box(f*w-.55,4.98,.004,1.1,.089,.056,0xb88961)
			c.box(.506*w-.661,2.37,0,1.322,.121,.084,0xac7452)
		"real_85":
			_bay(c)
			Street._pipe(c,w-.138,6.37)
			c.box(.608*w-.34,.28,.007,.68,.39,.042,0x694b39)
			for i in 7:
				c.box(.608*w-.32+i*.1,.28,.048,.024,.39,.023,0xb5876a)
			var side := Turn._turn(c,Vector2(21.4,-365.77),Vector2(31.72,-359.22))
			Street._wire(c,side,2.87)
		"real_83":
			Trim._meter(c,w*.67,2.2)
			Street._pipe(c,w-.16,6.37)
			var side := Turn._turn(c,Vector2(29.11,-354.77),Vector2(4.51,-368.81))
			Street._wire(c,side,4.63)
			c.box(.09,2.69,.003,.045,2.04,.044,0x55403a)
		"real_81":
			Trim._meter(c,.548*w,1.48)
			for f in [.148,.486,.828]:
				c.box(w*f-1.026,3.029,-.015,2.052,.114,.49,0x987754)
				c.box(w*f-.822,5.442,.001,1.644,.087,.113,0x855539)
		"real_79":
			Trim._cooler(c,w*.746,5.16)
			Street._pipe(c,w-.126,6.3)
			for y in [2.7,3.64]:
				c.box(0,y,.001,w,.046,.039,0xbc8f52)
			for i in 28:
				c.box(.172+i*.437,6.18,0,.099,.156,.284,0xf7eed9)
			_garage(c)
		"real_73":
			_low(c,w,[.423,.715,.94],[.403,.811])
		"real_78":
			Street._ribs(c,w*.757,3.08,.1,2.44,0x596568)
			Street._pipe(c,.116,6.33)
			for f in [.123,.46,.766]:
				c.box(w*f-.762,5.448,.005,1.524,.093,.083,0x756459)
			var side := Turn._turn(c,Vector2(40.73,-347.16),Vector2(35.55,-349.97))
			Street._wire(c,side,2.84)
			c.box(side-.256,2.58,.028,.049,3.37,.043,0x4a3e39)
		"real_76":
			Trim._meter(c,w*.248,1.49)
			Street._pipe(c,.057,9.23)
			for f in [.252,.739]:
				var x: float = f*w
				c.box(x-.749,5.43,.004,1.497,.15,.115,0x755941)
				# Two openings temporarily screened during the work beside the skip.
				c.box(x-.651,3.792,.01,1.302,1.591,.019,0xc3b9ab)
				for y in [3.97,5.204]:
					c._bar(Vector2(x-.788,y),Vector2(x+.784,y+.086),.047,.047,0x665954)
		"real_74":
			Street._pipe(c,w-.122,6.33)
			c.box(0,6.246,.02,w,.087,.33,0x673c32)
		"real_72":
			c.box(0,6.118,.41,w,.129,.15,0x7d4631)
			c.box(0,3.0,.432,w,.12,.048,"brick_salmon")
			for i in 4:
				c.box(w*.841-.83+i*.524,2.493,.03,.046,.123,.082,0x41332d)
		"real_70":
			_low(c,w,[.134,.427],[.134,.44])
			Trim._meter(c,.337*w,1.387)
	c._xf = old

