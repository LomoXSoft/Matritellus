extends RefCounted
## Calle Real, from Palo down to the corner of La Palma. The east walk ends
## at the first plot built by farmacia.gd, which supplies its own pavement.
const Street = preload("res://scripts/zaragoza_alameda.gd")
const Trim = preload("res://scripts/calle_palma.gd")
const FRONTS := ["real_37","real_35","real_33","real_31","real_25","real_23","real_21","real_36","real_34","real_32"]

static func pave(f) -> void:
	var west := [Vector2(-55.49,-143.32),Vector2(-54.59,-142.17),Vector2(-54.49,-141.72),
		Vector2(-54.56,-141.21),Vector2(-63.85,-103.37),Vector2(-65.61,-96.66),
		Vector2(-69.46,-82.25),Vector2(-72.52,-70.13),Vector2(-72.76,-69.57),
		Vector2(-73.06,-69.38),Vector2(-73.39,-69.53),Vector2(-74.12,-70.25)]
	# One outer edge around the chamfer, all the way to the side wall's
	# far end. The former straight apron on Palo used to stick past it.
	var east := [Vector2(-29.587,-117.291),Vector2(-48.41,-135.33),
		Vector2(-48.87,-135.62),Vector2(-49.28,-135.67),Vector2(-49.69,-135.55),
		Vector2(-51.18,-134.31),Vector2(-51.76,-133.71),Vector2(-52.13,-132.98),
		Vector2(-59.73,-102.72),Vector2(-60.61,-98.91),Vector2(-62.85,-89.4)]
	var tiles: Material = f.paving_at(f.world,true,148,Vector2(-86,-160))
	f._sheet("RealColon",[
		west+[Vector2(-71.09,-82.61),Vector2(-70.24,-83.12),Vector2(-67.91,-92.1),
			Vector2(-68.47,-92.88),Vector2(-65.67,-103.76),Vector2(-58.23,-133.3)],
		east+[Vector2(-61.1,-89.08),Vector2(-58.6,-102.47),Vector2(-50.93,-133.14),
			Vector2(-48.50,-134.01),Vector2(-38.95,-122.82),Vector2(-35.7,-119.63),
			Vector2(-31.39,-115.46)]],tiles,.037)
	# The map's continuous pavement ribbon still has a square tip under
	# the bend. Bring the carriageway up to the kerb, below the tiles.
	f._sheet("PaloCalzada",[[Vector2(-50.54,-137.41),Vector2(-47.89,-136.55),
		Vector2(-47.45,-134.05),Vector2(-49.26,-134.83),Vector2(-51.18,-134.15)]],
		f.world._tmat(0x77727a,"asphalt",3.0),.012)
	f._kerb(west,false,-1,-1,-1,false)
	f._kerb(east,false,1,-1,-1,false)

# The blue dado follows the fall of the street, stopping at both doorposts.
static func _lime(c,w: float) -> void:
	for span in [[0.0,w*.62-.725],[w*.62+.725,w]]:
		var count := ceili((span[1]-span[0])/1.5)
		for j in count:
			var a: Vector3 = c._ground(lerpf(span[0],span[1],j/float(count)),.026,-.14)
			var b: Vector3 = c._ground(lerpf(span[0],span[1],(j+1.0)/count),.026,-.14)
			var rise := Vector3.UP*1.04
			c.quad(a,b,b+rise,a+rise,0x446e86,Vector3.BACK)
			c.quad(a+rise,b+rise,b+rise+Vector3.FORWARD*.03,a+rise+Vector3.FORWARD*.03,0x375469,Vector3.UP)
	for u in [.35,.62]:
		for i in 2:
			c.box(w*u-.72+1.39*i,3.04,.495,.046,.99,.052,0x587362)
		c.box(w*u-.74,4.01,.488,1.48,.053,.062,0x587362)
	for u in [.025,.477,.976]:
		Street._pipe(c,u*w,6.37)
	Street._wire(c,w,2.77)
	Trim._meter(c,w*.676,.39)

static func _gallery(c,w: float) -> void:
	var x := w*.119
	var span := w*.757
	for y in [2.91,5.51]:
		c.box(x,y,0,span,.76,.648,c._mat("brick_brown"))
		for i in 3:
			c.box(x+span*(i+.5)/3-.41,y+.216,.646,.82,.328,.017,0xdbcdb2)
		c.box(x-.04,y+.73,0,span+.08,.074,.72,0x917456)
	c.box(x+.047,3.707,.536,span-.094,1.81,.027,0x9ca8a3)
	for i in 5:
		c.box(x+(span-.06)*i/4,3.708,.544,.06,1.805,.061,0xe6e1d3)
	for u in [x,x+span-.041]:
		c.box(u,3.7,0,.041,1.82,.558,0x788786)
	for y in [3.71,5.46]:
		c.box(x,y,.554,span,.052,.054,0xe6e1d3)
	Trim._meter(c,w*.638,1.26)
	Street._wire(c,w,2.79)

static func finish(c) -> void:
	var w: float = c.length
	match c.id:
		"real_37":
			Street._wire(c,w,2.87)
			Street._pipe(c,w*.375,6.36)
			Trim._meter(c,w-.31,1.87)
		"real_35":
			for y in [2.62,5.76,6.06]:
				c.box(.01,y,.003,w-.02,.067,.067,0xeee0bf)
			for u in [.225,.846]:
				c.box(w*u-.743,5.394,.004,1.486,.116,.107,0xe8dbbc)
			Street._wire(c,w,2.82)
			Trim._meter(c,w*.686,1.52)
		"real_33":
			Trim._valance(c,.14,5.69,w-.28,.495,0x415344,0xe8debf)
			for i in 5:
				var x := .86+i*1.26
				c.box(x-.18,3.13,.328,.36,.226,.25,0xaa5033)
				c.box(x-.21,3.323,.307,.42,.072,.296,0xd58455)
				for k in 3:
					var h := .146+.056*((i+2*k)%4)
					var a := x-.247+.161*k
					c.box(a,3.392,.318,.178,h,.22,0x476237 if k==1 else 0x607e43)
					c.box(a+.038,3.367+h,.372,.095,.075,.082,0xc43247 if i%2 else 0xffdb9c)
			Street._wire(c,w,2.74)
		"real_31":
			c.box(-.04,6.205,0,w+.08,.136,1.16,0xccab84)
			c.box(0,2.946,.174,w,.108,.11,0x87694d)
			for u in [.024,.202,.771,.97]:
				c.box(u*w,3.05,.184,.174,3.16,.128,c._mat("brick"))
			Street._wire(c,w,2.83)
			Trim._meter(c,w*.767,1.57)
		"real_36":
			_lime(c,w)
		"real_34":
			_gallery(c,w)
		"real_32","real_25":
			var paint := 0x514339 if c.id=="real_32" else 0xe7dcd1
			var y := 6.37 if c.id=="real_25" else 6.67
			for i in 17:
				c.box(.09+(w-.2)*i/16,y,-.101,.031,.554,.036,paint)
			for dy in [.087,.526]:
				c.box(.08,y+dy,-.106,w-.15,.032,.045,paint)
			Street._wire(c,w,2.81)
		"real_23":
			for y in [3.02,6.154]:
				c.box(.015,y,.351,w-.03,.096,.061,0x9b6343)
				for u in [.158,.469,.81]:
					c.box(w*u-.839,y+2.403,.352,1.678,.388,.038,0xc7b68c)
			Street._wire(c,w,2.87)
		"real_21":
			Street._wire(c,w,2.72)
			Street._pipe(c,w*.671,6.36)
			for y in [5.94,6.087]:
				c.box(.02,y,0,w-.04,.085,.089,0xe4d3aa)
			Trim._meter(c,w*.449,1.47)
