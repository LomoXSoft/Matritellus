extends RefCounted
## Calle Zaragoza at La Palma, up to Toledo. Street View, November 2024.
## All detail is baked with the house. The surveyed outlines stay in place.
const Trim = preload("res://scripts/calle_palma.gd")
const IRON := 0x352724
const WOOD := 0x74422a

# At Toledo the house has a long flank and a short return. The street paint
# uses the same outside edges as the two pavements, including their 2 cm lip.
const TURN := Vector2(-99.78,-138.84)
const START := Vector2(-105.73,-120.82)
const END := Vector2(-104.74,-141)
const FLANK := .76
const RETURN := .78

static func kerbs() -> PackedVector2Array:
	var a := (START-TURN).normalized().orthogonal()*(FLANK+.02)
	var b := (TURN-END).normalized().orthogonal()*(RETURN+.02)
	return PackedVector2Array([START+a,TURN+a,TURN+b,END+b])

# Follow the ground-level party walls rather than the width of the elevation.
# The long house's elevation starts 25 cm short of the adjoining curtain.
const OCT := Vector2(-115.05,-98.34)
const OCT_FRONT := Vector2(-122.17,-83.17)
const OCT_RETURN := Vector2(-125.35,-105.62)
const OCT_DEPTH := 1.06
const FRONTS := {
	"zaragoza_5": [OCT_FRONT,OCT,.82,OCT_DEPTH],
	"zaragoza_32": [Vector2(-88.17,-152.89),Vector2(-92.95,-139.46),.79,.9],
	"zaragoza_30": [Vector2(-92.95,-139.46),Vector2(-95.02,-133.63),.9,.88],
	"zaragoza_26": [Vector2(-95.02,-133.63),Vector2(-101.59,-115.15),.88,.84],
}
const LIP := .22

static func _floor(c,at: Vector2,y: float) -> Vector3:
	var p: Vector2 = c._local(at)
	return c._ground(p.x,p.y,y)

static func _rim(c,a: Vector2,b: Vector2,outer_a: Vector2,outer_b: Vector2) -> void:
	var l := _floor(c,outer_a,.05)
	var r := _floor(c,outer_b,.05)
	c.quad(_floor(c,a,.05),_floor(c,b,.05),r,l,0xb9b4a8,Vector3.UP)
	# Close the edge down to the flat map pavement, also visible at grazing angles.
	var down := Vector3.DOWN*.125
	var face := (r-l).cross(Vector3.UP).normalized()
	c.quad(l,r,r+down,l+down,0xb9b4a8,face)

static func pavement(c) -> void:
	var row: Array = FRONTS[c.id]
	var a: Vector2 = row[0]
	var b: Vector2 = row[1]
	var n := (a-b).normalized().orthogonal()
	# The three fronts at Toledo share one normal, so the end sections
	# meet exactly even where successive walls have slightly different angles.
	if c.id!="zaragoza_5":
		n = Vector2(FRONTS.zaragoza_32[0]-FRONTS.zaragoza_26[1]).normalized().orthogonal()
	ribbon(c,row,n)

static func ribbon(c,row: Array,n: Vector2) -> void:
	c._acera_tool()
	var a: Vector2 = row[0]
	var b: Vector2 = row[1]
	var count := ceili(a.distance_to(b)/1.25)
	var p := a
	var d: float = row[2]
	for i in count:
		var t := float(i+1)/count
		var q := a.lerp(b,t)
		var e := lerpf(row[2],row[3],t)
		var left := p+n*(d-LIP)
		var right := q+n*(e-LIP)
		c.quad(_floor(c,p-n*.02,.03),_floor(c,q-n*.02,.03),_floor(c,right,.03),_floor(c,left,.03),"acera",Vector3.UP)
		_rim(c,left,right,p+n*d,q+n*e)
		c.pavement += 1
		p = q
		d = e

static func _join(c,corner: Vector2,edge: PackedVector2Array) -> void:
	var u := edge[1]-corner
	var v := edge[2]-corner
	var a := edge[1]-u.normalized()*LIP
	var b := edge[2]-v.normalized()*LIP
	var before := edge[1]-edge[0]
	var after := edge[3]-edge[2]
	var m: Vector2 = Geometry2D.line_intersects_line(a,before,b,after)
	var outer: Vector2 = Geometry2D.line_intersects_line(edge[1],before,edge[2],after)
	c._xf = Transform3D.IDENTITY
	c.quad(_floor(c,corner,.03),_floor(c,a,.03),_floor(c,m,.03),_floor(c,b,.03),"acera",Vector3.UP)
	_rim(c,a,m,edge[1],outer)
	_rim(c,m,b,outer,edge[2])

# The continuous corner mesh already paves the white house from wall to
# kerb. Preserve the exact inside edge for feet between the 25 cm samples
# of the corner mask. MapData adds its own SLAB_EDGE allowance for the lip.
static func support_white_corner() -> void:
	var a := Vector2(-110.87,-89.38)
	var b := Vector2(-115.94,-79.07)
	var n := (a-b).normalized().orthogonal()
	var left := a+n*.526
	var right := b+n*.211
	var grow := MapData.SLAB_EDGE+MapData.SUNK_RAMP
	MapData._slab_one(a,b,right,grow)
	MapData._slab_one(a,right,left,grow)

static func finish(c,spec: Dictionary) -> void:
	var w: float = c.length
	match c.id:
		"zaragoza_5":
			_stamps(c,w,spec.floors)
			_corner(c,w-2.85,w+.496,false)
			Trim._meter(c,w*.574,1.52)
			Trim._service(c,w)
			var approach := (OCT_FRONT-OCT).normalized().orthogonal()*OCT_DEPTH
			var across := (OCT-OCT_RETURN).normalized().orthogonal()*(FLANK+.02)
			_join(c,OCT,PackedVector2Array([OCT_FRONT+approach,OCT+approach,OCT+across,OCT_RETURN+across]))
			var side := _turn(c,OCT,OCT_RETURN)
			_stamps(c,side,spec.flank)
			_corner(c,-.496,2.77,true)
			Trim._service(c,side)
		"zaragoza_7":
			_shutters(c,w,.53,[.254,.498,.741])
			_entry(c,w)
			var cut := _turn(c,Vector2(-112.55,-106.76),Vector2(-110.39,-106.72))
			c.box(0,0,0,cut,3.2,.03,0xcab799)
			for i in 6:
				c.box(0,.52*i+.1,.029,cut,.014,.006,0xa18b70)
				c.box(.52+(i%2)*.94,.52*i-.42,.029,.012,.52,.006,0xa18b70)
			c.box(.16,1.27,.03,.24,.31,.06,0xddd2bb)
			c.box(.19,1.48,.09,.18,.04,.01,0x735e4b)
			c.box(0,3.2,0,cut,3.2,.045,c._mat("brick_pale"))
			_lattice(c,.08,cut-.16,.045)
			c.box(0,3.13,0,cut,.1,.11,WOOD)
			var side := _turn(c,Vector2(-116.65,-109.48),Vector2(-112.55,-106.76))
			_shutters(c,side,0,[])
		"zaragoza_24":
			_skirt(c,w,c._holes_of(spec))
			for at: float in [.14,.4,.62,.86]:
				Trim._diamonds(c,w*at,3.8,0)
			Trim._service(c,w)
			var cut := _turn(c,Vector2(-107.59,-89.24),Vector2(-110.87,-89.38))
			c._acera(cut) # The corner mesh continues the paving past the garage.
			_skirt(c,cut,[Rect2(cut*.5-1.185,0,2.37,2.45)])
			c.box(.08,1.19,.01,.29,.2,.08,0x8a4837)
			c.box(.1,1.33,.09,.25,.021,.01,IRON)
		"zaragoza_26":
			_balconies(c,w)
		"palma_10":
			# Only its blind return to Zaragoza and the shutter facing Toledo.
			var side := _turn(c,START,TURN)
			Trim._service(c,side)
			c.box(0,3.21,0,side,.046,.039,0xa49788)
			c.box(0,4.87,0,side,.046,.039,0xa49788)
			var cut := _turn(c,TURN,END)
			c._acera(cut,[],true,RETURN)
			Trim._service(c,cut)
			c.box(cut*.5-.53,4.53,0,1.06,.092,.11,0x8d7b69)
			for i in 6:
				c.box(cut*.5-.45+i*.15,3.4,.03,.146,1.12,.036,0xcac0a6 if i%2==0 else 0xc3b89e)
			c.box(cut*.5-.455,3.86,.066,.91,.071,.036,0x9a8b76)
			_join(c,TURN,kerbs())
		"zaragoza_30":
			Trim._service(c,w)
			for at: float in [.295,.744]:
				c.box(w*at-.89,5.25,0,1.78,.21,.17,0xe3c598)
				c.box(w*at-.94,5.44,0,1.88,.055,.22,0xffefd6)
	c._xf = Transform3D.IDENTITY

# Frame of a return as seen from the street. Endpoints are in map coordinates.
static func _turn(c,p: Vector2,q: Vector2) -> float:
	var a: Vector2 = c._local(p)
	var b: Vector2 = c._local(q)
	var u := a.direction_to(b)
	c._xf = Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(a.x,0,a.y))
	return a.distance_to(b)

static func _stamps(c,w: float,floors: Array) -> void:
	var holes := []
	for i in 2:
		for op in floors[i].open:
			var win: bool = op[0]=="win"
			var width: float = op[2]
			var low: float = op[3] if win else 0
			holes.append(Rect2(w*op[1]-width*.5,3*i+low,width,op[4] if win else op[3]).grow(.045))
	var count := roundi(w/.61)
	var step := w/count
	for row in 9:
		var y := 1.17+.59*row
		for col in count:
			var x := step*(.5+col)
			var r := step*.48
			if not c._sillar_clear(holes,x-r,x+r,y-.28,y+.28):
				continue
			var key := 0xdbc49e if (col+row*3)%7==0 else 0xe1cba5
			# One central band, two bevelled ends. Mortar shows through the cut corners.
			for j in 3:
				var lo: float = y+[-.282,-.12,.12][j]
				var hi: float = y+[-.12,.12,.282][j]
				var a := r*.42 if j==0 else r
				var b := r*.42 if j==2 else r
				c.quad(Vector3(x-a,lo,.009),Vector3(x+a,lo,.009),Vector3(x+b,hi,.009),Vector3(x-b,hi,.009),key,Vector3.BACK)
	for i in ceili(w/.49):
		c.box(.07+i*.49,6.12,0,.097,.18,.49,WOOD)
	c.box(0,6.28,0,w,.115,.54,0x985032)

static func _corner(c,x: float,end: float,side: bool) -> void:
	var w := end-x
	var edge := end-.496-.23 if not side else 0.0
	c.box(edge,.86,0,.23,5.4,.061,c._mat("brick_orange"))
	c.box(x,2.88,-.01,w,.142,.62,0xb9895f)
	c.box(x,2.984,.01,w,.055,.62,0xf6e2b9)
	for y: float in [3.1,3.43,3.61,4.0]:
		c.box(x,y,.55,w,.036,.047,IRON)
	var n := roundi(w/.194)
	for i in n+1:
		var px := x+i*w/n
		c.box(px,3.03,.557,.024,.98,.026,IRON)
		if i<n:
			Trim._ring(c,px+w/n*.5,3.536,.085,.585,.018,IRON,8)
	var stop := end-.024 if side else x
	for i in 4:
		c.box(stop,3.03,.137*i,.025,.97,.027,IRON)
	c.box(stop,4,0,.04,.036,.58,IRON)

# Clip both sets of diagonal mortar joints to the base and to each jamb.
static func _skirt(c,w: float,holes: Array) -> void:
	var spans := [Vector2(0,w)]
	for r: Rect2 in holes:
		if r.position.y>=1.05:
			continue
		for span: Vector2 in spans.duplicate():
			if span.y <= r.position.x or span.x >= r.end.x:
				continue
			spans.erase(span)
			if span.x<r.position.x:
				spans.append(Vector2(span.x,r.position.x))
			if span.y>r.end.x:
				spans.append(Vector2(r.end.x,span.y))
	for span: Vector2 in spans:
		c.box(span.x,1.015,.034,span.y-span.x,.039,.025,0x85482d)
		for j in range(-3,ceili(w/.358)+4):
			for slope: float in [-1,1]:
				var x := j*.358
				var a := maxf(span.x,x+minf(0,1.02*slope))
				var b := minf(span.y,x+maxf(0,1.02*slope))
				if b>a+.008:
					c._bar(Vector2(a,(a-x)*slope),Vector2(b,(b-x)*slope),.047,.012,0xd39872)
	c.box(0,6.07,0,w,.1,.14,0xfff9ef)

static func _lattice(c,x: float,w: float,z: float) -> void:
	var count := maxi(2,roundi(w/.215))
	var step := w/count
	c.box(x,3.46,z,w,2.74,.026,0xb89871)
	for i in 13:
		for j in count-i%2:
			var px := x+step*(.5+j+.5*(i%2))
			var py := 3.58+i*.21
			var l := Vector3(px-step*.51,py,z+.03)
			var r := Vector3(px+step*.51,py,z+.03)
			var tip := Vector3(px,py,z+.103)
			c.quad(l,tip,r,Vector3(px,py+.136,z+.03),0xffedcb,Vector3(0,.5,1).normalized())
			c.quad(l,Vector3(px,py-.135,z+.03),r,tip,0xd3b990,Vector3(0,-.5,1).normalized())

static func _shutters(c,w: float,z: float,panels: Array) -> void:
	c.box(0,3.17,0,w,.11,z+.114,0xf2e5d0)
	c.box(0,6.16,0,w,.086,z+.094,0xffefcf)
	c.box(0,3.08,0,w,.09,z+.06,WOOD)
	if z>0:
		for i in int(w/.2):
			c.box(i*.2,3.066,0,.016,.018,z,0x462e23)
		for at: float in [.135,.391,.646,.928]:
			c.box(w*at-.07,3.016,.26,.14,.057,.14,0xfff5df)
		for at in panels:
			_lattice(c,w*at-.44,.88,z)
		_lattice(c,.055,.58,z)
		_lattice(c,w-.635,.58,z)
	else:
		_lattice(c,w-.52,.46,z)

static func _entry(c,w: float) -> void:
	var x := w*.928
	c.box(x-.77,2.32,0,1.54,.41,.068,0x3e3734)
	for j in 12:
		c.box(x-.73+j*.13,2.32,.068,.025,.41,.024,0x92867e)
	for j in [-1,1]:
		var left: float = x+.369*j-.306
		for y: float in [.18,.87,1.56]:
			c.box(left,y,0,.612,.58,.065,0x797574)
			c.box(left+.045,y+.05,.065,.522,.48,.026,0xbfbcb6)
	c.box(w*.816-.42,.15,0,.84,.29,.048,0x513f36)
	for i in 4:
		c.box(w*.816-.42,.17+.072*i,.048,.84,.026,.018,0xa79a8a)

static func _balconies(c,w: float) -> void:
	Trim._service(c,w)
	Trim._cooler(c,.52,5.21)
	var door := .098*w
	for s in [-1,1]:
		var x: float = door+.89*s
		c.box(x-.13,0,0,.26,2.67,.185,0xcba888)
		c.box(x-.173,2.42,0,.346,.13,.235,0xe2c59d)
		c.box(x-.18,0,0,.36,.4,.218,0xb6967a)
		c.box(x-.057,.5,.18,.114,1.84,.022,0xe6c79f)
	c.box(door-1.095,2.61,0,2.19,.16,.28,0xe3c7a6)
	c.box(door-.16,2.54,0,.32,.28,.31,0xb99474)
	for i in 14:
		c.box(.252*w-.85+i*.13,.68,.01,.023,1.96,.05,0x493932)
	for i in 5:
		var x := w*(.098+.199*i)
		if i>0:
			Trim._valance(c,x-.824,5.37,1.648,.31,0xc59769,0xf3dcad)
			for s in [-1,1]:
				c.box(x+s*.747,4.05,.112,.032,1.26,.051,0x544036)
		for j in 3:
			Trim._ring(c,x+(j-1)*.43,3.51,.111,.374,.019,IRON,10)
	for i in 32:
		var x := i*w/32.0
		c.box(x,6.115,0,.115,.2,.52,WOOD)
		c.box(x-.025,6.04,0,.165,.086,.26,0x996145)
	c.box(0,6.3,0,w,.09,.59,0x593522)
