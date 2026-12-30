extends RefCounted
## Calle de la Palma, Real to Arroyuelo. All trim goes into the existing
## house batches, in the same frame and at the same grade as its openings.

# The map shows the projection of two upper floors. Only the block collider
# needs the street-level line. Keep the six surveyed points for the building.
static func ground_outlines(outlines: Array) -> Array:
	for i in outlines.size():
		var ring: PackedVector2Array = outlines[i]
		var j := ring.find(Vector2(-81.17,-65.0))
		if j < 1 or j+2 >= ring.size() or ring[j+1] != Vector2(-86.13,-69.98):
			continue
		if ring[j-1] != Vector2(-81.56,-64.55) or ring[j+2] != Vector2(-86.56,-69.57):
			continue
		var ground := outlines.duplicate()
		ring = ring.duplicate()
		ring.remove_at(j+1)
		ring.remove_at(j)
		ground[i] = ring
		return ground
	return outlines

const INK := 0x332929
const CHALK := 0xf6e2c3

# The baked 7.5 m road is wider than the fitted asphalt. Where it runs
# right into the walls, give the front (never the returns) a narrow footway.
static func set_kerb(id: String, spec: Dictionary) -> void:
	match id:
		"palma_7","palma_9","palma_10","palma_11","palma_12","palma_13","palma_14","palma_15","palma_16","palma_18":
			spec.min_pavement = .76

static func finish(c, spec: Dictionary) -> void:
	var w: float = c.length
	if spec.has("min_pavement") or c.id in ["palma_5","palma_5d"]:
		_service(c,w)
	match c.id:
		"palma_3":
			for at: float in [.17,.5,.83]:
				_diamonds(c,at*w,3.69,.29)
		"palma_4":
			c._sillares(spec,3.27,0xf5e4ce,.54,1.15)
			_cooler(c,.534*w,2.88)
		"palma_5":
			c._sillares(spec,.7,0xf6ede1,.78,1.45)
			for at: float in [.24,.735]:
				_diamonds(c,at*w,3.76,0)
			_meter(c,.65*w,1.5)
		"palma_5d":
			c.box(0,.95,0,w,.066,.048,0x84472c)
			for i in 16:
				_diamond(c,(i+.5)*w/16.0,.982,.065,.028,.052,0xf7cb84)
		"palma_6":
			c.box(0,6.12,0,w,.17,.12,0xffefd9)
			c.rail(.502*w,3.13,.176*w,.53,.73)
			for at: float in [.072,.665,.89]:
				for i in 5:
					_ring(c,at*w+(i-2)*.265,.84,.111,.115,.016,INK)
		"palma_7":
			c.box(.038*w,3.12,0,.522*w,.044,.14,0xbba683)
		"palma_8":
			_valance(c,.025*w,5.83,.372*w,.62,0x952f42,0xe29d88)
			_meter(c,.551*w,1.42)
		"palma_10":
			c.box(.025*w,2.82,0,.36*w,.15,.47,0xdfcfb5)
			c.box(.584*w,2.82,0,.41*w,.15,.47,0xdfcfb5)
			_meter(c,.558*w,1.82)
		"palma_11":
			_medallions(c,w)
			_cooler(c,.244*w,5.14)
		"palma_12":
			_meter(c,.64*w,1.27)
			for i in 7:
				_ring(c,.437*w+(i-3)*.21,1.8,.092,.116,.016,0x433e37)
		"palma_13":
			c._sillares(spec,3.18,0xedcfaa,.94,1.5)
		"palma_14":
			c._sillares(spec,.82,0xeddcc4,.69,1.05)
		"palma_16":
			_petals(c,w,spec)
			for at: float in [.274,.73]:
				_valance(c,at*w-.91,5.53,1.82,.38,0xc9a67d,0xf7e4c4)
			_meter(c,.57*w,1.25)
		"palma_18":
			# The drawn curtains of the disused shop sit inside the window reveal.
			for i in 44:
				var x := .443*w+(i-22)*.117
				c.box(x,.46,-.229,.115,1.9,.012,0xf2eee3 if i%2 else 0xded7c7)
			c.box(.167*w,2.62,0,.549*w,.32,.16,0x514f50)
			_valance(c,.17*w,2.6,.544*w,.57,0x1657b4,0x1e62c6)
			for at: float in [.259,.74]:
				var x := at*w-1.23
				c.box(x,3.75,0,2.46,.07,.19,0xe9ded1)
				for i in 2:
					c.box(x,3.82+i*.46,.11,2.46,.035,.04,INK)
				for i in 6:
					_ring(c,x+(i+.5)*.41,4.07,.196,.134,.023,INK)
					c.box(x+i*.41,3.82,.11,.022,.49,.034,INK)
				c.box(x+2.44,3.82,.11,.022,.49,.034,INK)

static func _service(c,w: float) -> void:
	var y := 2.85
	if c.id == "palma_7" or c.id == "palma_18":
		y = 3.19
	elif c.id == "palma_10":
		y = 2.73
	elif c.id == "palma_11":
		y = 2.84
	var spans := ceili(w/4.0)
	for i in spans:
		var x := w*i/spans
		var b := w*(i+1)/spans
		var m := (x+b)*.5
		c.box(x,y,.044,b-x,.031,.035,0x443936)
		c._bar(Vector2(x,y),Vector2(m,y-.056),.067,.023,INK)
		c._bar(Vector2(m,y-.056),Vector2(b,y),.067,.023,INK)
		c.box(x,y-.035,.027,.049,.112,.069,0x645d54)

static func _medallions(c,w: float) -> void:
	# Leave each window free between the coloured panels.
	for level in 3:
		var y := 2.71+3.1*level
		for dh: float in [.1,1.07,2.12]:
			var edge := 0.0
			for at: float in [.115,.37,.615,.864]:
				var x := w*at
				c.box(edge,y+dh,0,x-.92-edge,.034,.019,0xcdb396)
				edge = x+.92
			c.box(edge,y+dh,0,w-edge,.034,.019,0xcdb396)
		for at: float in [.115,.37,.615,.864]:
			var x := w*at
			c.box(x-.92,y,0,1.84,1.02,.024,0xc8936f)
			for dx: float in [-.91,-.56,.56,.91]:
				c.box(x+dx-.018,y,.022,.036,1.02,.012,CHALK)
			for dh: float in [.07,.93]:
				c.box(x-.92,y+dh,.023,1.84,.041,.013,CHALK)
			_ring(c,x,y+.52,.333,.04,.05,CHALK,20)

static func _petals(c,w: float,spec: Dictionary) -> void:
	var keep: Array = c._holes_of(spec)
	for ix in 11:
		for iy in 9:
			var p := Vector2(ix*w/11.0,.94+iy*.585)
			var rect := Rect2(p,Vector2(w/11.0,.585))
			if not c._sillar_clear(keep,p.x,rect.end.x,p.y,rect.end.y):
				continue
			_diamond(c,rect.get_center().x,p.y,.301,.052,.016,CHALK)
			if ix>0:
				_diamond(c,p.x,rect.get_center().y,.052,.282,.016,CHALK)

static func _diamond(c,x: float,y: float,rx: float,ry: float,z: float,key: int) -> void:
	c.quad(Vector3(x-rx,y,z),Vector3(x,y-ry,z),Vector3(x+rx,y,z),Vector3(x,y+ry,z),key,Vector3.BACK)

static func _diamonds(c,x: float,y: float,z: float) -> void:
	c.box(x-.87,y-.07,z,1.74,.07,.2,0xe7d2b2)
	for dy: float in [0,.48]:
		c.box(x-.86,y+dy,z+.116,1.72,.03,.035,INK)
	for i in 4:
		var a := x-.86+.43*i
		c.box(a,y,z+.12,.021,.5,.024,INK)
		for dy: float in [.02,.48]:
			c._bar(Vector2(a,y+.25),Vector2(a+.215,y+dy),z+.138,.019,INK)
			c._bar(Vector2(a+.215,y+dy),Vector2(a+.43,y+.25),z+.138,.019,INK)
	c.box(x+.85,y,z+.12,.021,.5,.024,INK)

static func _ring(c,x: float,y: float,r: float,z: float,t: float,key: int,n := 12) -> void:
	var origin := Vector2(x,y)
	for i in n:
		c._bar(origin+Vector2.from_angle(i*TAU/n)*r,origin+Vector2.from_angle((i+1)*TAU/n)*r,z,t,key)

static func _meter(c,x: float,y: float) -> void:
	c.box(x-.144,y-.19,0,.288,.38,.09,0xe0d4c2)
	c.box(x-.084,y-.02,.088,.168,.126,.012,0x605b52)
	c.box(x+.115,y+.19,0,.036,2.77-y,.037,0x887563)

static func _cooler(c,x: float,y: float) -> void:
	c.box(x-.41,y-.29,0,.82,.58,.34,0xe9e5d7)
	c.box(x-.347,y-.225,.335,.47,.45,.023,0x454849)
	for i in 8:
		c.box(x-.35,y-.19+i*.055,.358,.48,.016,.018,0xc7c5bc)
	c.box(x+.209,y+.068,.336,.13,.057,.014,0x477793)

static func _valance(c,x: float,y: float,w: float,d: float,a: int,b: int) -> void:
	c.box(x,y,0,w,.082,d,0x72594b)
	var n := ceili(w/.155)
	for i in n:
		var colour := a if i%2==0 else b
		c.box(x+i*w/n,y-.16,d-.027,w/n,.25,.041,colour)
		c.box(x+(i+.14)*w/n,y-.19,d-.026,w*.72/n,.036,.038,colour)
