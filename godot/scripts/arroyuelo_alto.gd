extends RefCounted
## Arroyuelo Alto, El Palo to Constitución. Static detail in the existing house batches.
const Trim = preload("res://scripts/calle_palma.gd")
const Street = preload("res://scripts/zaragoza_alameda.gd")

# The cadastral recess is inside the building. At street level the red
# frontage and its collision run straight from the garage to the brick wall.
static func avenida(data) -> void:
	for house: Dictionary in data.houses:
		if house.id != "alto_50":
			continue
		var pc: Dictionary = house.pieces[0]
		if pc.ring.slice(0,4)!=[31.1,-486.14,33.0,-480.96] or pc.ring.slice(12,14)!=[38.9,-464.79]:
			return
		for i in data.outlines.size():
			var ring: PackedVector2Array = data.outlines[i]
			var j := ring.find(Vector2(38.95,-464.79))
			if j<0 or j+6>=ring.size() or ring[j+6]!=Vector2(31.12,-486.19):
				continue
			pc.ring = pc.ring.slice(0,2)+pc.ring.slice(12)
			pc.edges = [[31.1,-486.14,38.9,-464.79,0,1]]+pc.edges.slice(6)
			data.outlines[i] = ring.slice(0,j+1)+ring.slice(j+6)
			return
		return

static func finish(c) -> void:
	var w: float = c.length
	match c.id:
		"alto_1":
			_bay(c)
			Trim._meter(c,.51,1.35)
			Trim._cooler(c,4.52,2.38)
			Street._ribs(c,.32*w,2.85,.19,2.42,0x697973)
		"alto_3","alto_5","alto_7","alto_9","alto_13","alto_15","alto_17","alto_21","alto_23","alto_25","alto_55":
			Street._wire(c,w,2.82)
			if c.id in ["alto_3","alto_9","alto_13","alto_17","alto_25"]:
				Street._pipe(c,.09,c.top-.16)
		"alto_11":
			Street._pipe(c,w-.15,6.21)
			# Double-sided projecting board between the awning and the timber doors.
			var x := w*.557
			c.box(x-.045,2.26,0,.09,.92,1.09,0xb28b4e)
			c.box(x-.055,2.31,.09,.11,.82,.95,0x453533)
			for i in 7:
				c.box(x-.065,2.34,.145+i*.121,.13,.22,.123,0xd1a66e if i%2 else 0xfbdeb0)
			for y in [2.77,2.86,2.95]:
				c.box(x-.065,y,.25,.13,.028,.65,0xecc88a)
			Trim._valance(c,.77*w-1.83,2.85,3.66,.44,0x925236,0xc58254)
		"alto_28","alto_29","alto_37","alto_49","alto_51":
			Street._wire(c,w,2.88)
			Street._pipe(c,w-.16,c.top-.15)
			if c.id == "alto_37":
				Trim._cooler(c,w*.67,3.72)
				Trim._meter(c,.48,1.36)
			elif c.id == "alto_51":
				Trim._cooler(c,w*.352,3.68)
				Trim._cooler(c,w*.792,3.68)
			elif c.id == "alto_29":
				Trim._cooler(c,w*.652,3.71)
			elif c.id == "alto_49":
				Trim._cooler(c,.89,3.9)
		"alto_30","alto_32","alto_38","alto_57":
			Street._wire(c,w,2.89)
			for y in [.85,2.68,3.13,3.65,5.63,6.11]:
				c.box(0,y,0,w,.066 if y == 3.13 else .025,.019,0xf4e7cd)
			if c.id == "alto_57":
				_transom(c,w*.841,3.12,2.68)
		"alto_43":
			Street._wire(c,w,2.87)
			for xx in [.273*w,.734*w]:
				c.box(xx-.54,3.08,.24,1.08,.21,.23,0xa5573a)
				for i in 5:
					var x: float = xx-.41+i*.2
					c.box(x-.09,3.28,.25,.18,.16+.052*(i%2),.2,0x54683b)
					c.box(x-.05,3.42+.052*(i%2),.36,.1,.082,.08,0xcb554f)
			c.box(w-.6,2.31,.03,.3,.38,.23,0x403431)
			c.box(w-.56,2.36,.19,.22,.25,.091,0xf6e5bb)
		"alto_61":
			_transom(c,.38*w,3.62,3.04)
			Street._wire(c,w,3.45)
			Street._pipe(c,w-.14,c.top-.17)

static func _transom(c,x: float,w: float,h: float) -> void:
	for i in 4:
		c.box(x-w*.5+.066+i*w*.25,h-.465,-.16,w*.25-.132,.367,.037,0x51483f)
	for i in range(1,4):
		c.box(x-w*.5+i*w*.25-.015,.09,-.16,.03,h-.56,.033,0xada99d)

# Work in the long flank's local frame while Casas still has it set.
static func basement(c,w: float) -> void:
	for at in [.51,.64,.77,.9]:
		var x: float = at*w
		var y: float = c._ground(x,.1,.17).y
		c.box(x-.92,y,.041,1.84,.416,.062,0xefe1ce)
		c.box(x-.865,y+.047,.1,1.73,.322,.016,0x302b2a)
		for j in 12:
			c.box(x-.781+j*.142,y+.047,.114,.018,.322,.012,0x665956)
	Street._ribs(c,w*.36,2.93,.11,2.63,0x402c23)
	Street._wire(c,w,2.94)
	Street._pipe(c,w*.435,9.12)

# The upper floors turn together over the chamfer. The ground floor keeps
# the original footprint clear of the landing and the Calasanz crossing.
static func _bay(c) -> void:
	var saved: Transform3D = c._xf
	var curve := PackedVector2Array([Vector2(.11,-1.98)])
	for i in 9:
		var angle := (i-8)*.25
		curve.append(Vector2(.85,-1.25)+Vector2(sin(angle),cos(angle))*1.84)
	curve.append(Vector2(2.2,.59))
	curve.append(Vector2(2.2,.32))
	for i in curve.size()-1:
		var p := curve[i]
		var d := curve[i+1]-p
		var w := d.length()
		var u := d/w
		c._xf = saved*Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(p.x,0,p.y))
		c.box(-.008,2.96,-.74,w+.016,6.36,.74,0xf2d59b)
		c.box(-.018,2.92,-.76,w+.036,.082,.815,0x744830)
		c.box(-.023,9.28,-.75,w+.046,.14,.87,0x935736)
		if i >= 2 and i <= 8:
			for y in [3.84,6.99]:
				c.box(-.015,y-.09,0,w+.03,1.76,.065,0x54382e)
				c.box(.018,y,.065,w-.036,1.59,.015,0x445667)
				c.box(.018,y+(.28 if i in [3,6] else .02),.08,w-.036,1.57 if i not in [3,6] else 1.31,.021,0x795141)
				c.box(-.027,y-.13,.02,w+.054,.09,.139,0x583929)
				c.box(-.027,y+1.66,.016,w+.054,.13,.204,0x67432e)
	c._xf = saved
