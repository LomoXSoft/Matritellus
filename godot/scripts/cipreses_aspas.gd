extends RefCounted
## Cipreses, Las Aspas. The footprint includes the office vestibule
## (0–16–15–14). Only the balcony slabs, fascia and eaves bridge it.
const BRICK := "brick_brown"
const IRON := 0x302d2c
const IVORY := 0xf6f1dc
const FIRST := 3.55
const SECOND := 6.46
const PLINTH := 0.62
const STREET := [3,2,1,0,14,13]
var house
var ring: PackedVector2Array
var recess := "r"+str(0xb39374)
var render := "r"+str(0xf7cd9f)

func draw(h) -> void:
	house = h
	ring = h.pieces[0].ring
	for i in STREET.size()-1:
		var w := _frame(STREET[i],STREET[i+1])
		# The junction already has its kerb. A second one would form a V across the drive.
		h._acera(w,[],STREET[i]!=2)
		match STREET[i]:
			3:
				_base(w,[])
				_upper(w,[1.58,4.35,7.18,10.05,12.85],1.18,[0.25,0.82,0.36,0.97,0.16])
			2:
				_garage(w)
				_upper(w,[w*0.302,w*0.698],1.48,[0.24,0.87])
			1:
				_portal(w)
				_upper(w,[2.52],1.26,[0.38])
			0:
				_loggia(w)
			14:
				_office(w)
				_upper(w,[1.34,3.83,6.32],1.26,[0.18,0.63,0.93])
		for y in [FIRST,SECOND,h.top]:
			h.box(-0.012,y-0.21,-0.05,w+0.024,0.21,0.105,BRICK)
		# Service cable and the dark timber ends beneath the tiled soffit.
		h.box(-0.03,FIRST-0.27,0.043,w+0.06,0.035,0.046,IRON)
		for j in ceili(w/3):
			h.box(j*3+0.12,FIRST-0.31,0.03,0.038,0.115,0.08,IRON)
		var count := ceili(w/0.55)
		for j in count:
			h.box(w*(j+0.5)/count-0.044,h.top-0.105,0,0.088,0.105,0.425,0x684634)
	_sign()
	for i in range(13,3,-1):
		var w := _frame(i,i-1)
		h.box(0,h.FOOT,-0.24,w,h.top-h.FOOT,0.24,render)
	h._xf = Transform3D.IDENTITY
	_roof()

func _frame(i: int,j: int) -> float:
	var d := ring[j]-ring[i]
	house._xf = Transform3D(Basis(Vector3.UP,atan2(-d.y,d.x)),Vector3(ring[i].x,0,ring[i].y))
	return d.length()

func _base(w: float,holes: Array) -> void:
	house.wall(0,w,house.FOOT,PLINTH,0.027,0.33,holes,"stone")
	house.wall(0,w,PLINTH,FIRST,0,0.30,holes,render)

func _upper(w: float,centres: Array,width: float,drops: Array) -> void:
	for level in 2:
		var y := FIRST if level==0 else SECOND
		var holes := []
		var start := 0.0
		for i in centres.size():
			var x: float = centres[i]-width*0.5
			var hole := Rect2(x,y+0.12,width,2.08)
			holes.append(hole)
			house.surround(hole,0,BRICK,0.19)
			var drop: float = drops[i] if level==0 else 0.12+0.67*drops[(i+1)%drops.size()]
			house.window(x,y+0.12,width,2.08,0,drop,IVORY,0xede6d9)
			# Narrow glazing bars below the lowered roller.
			for j in 4:
				var bar_y := 0.41+j*0.41
				if bar_y < 1.94*(1-drop):
					house.box(x+0.064,y+0.12+bar_y,-0.23,width-0.128,0.014,0.012,0xbfb8ab)
			house.balcony(centres[i],y+0.12,width+0.09,0,0.215,IRON)
			_bands(start,x-0.19,y)
			start = x+width+0.19
		_bands(start,w,y)
		house.wall(0,w,y,SECOND if level==0 else house.top,0,0.28,holes,render)

func _bands(a: float,b: float,y: float) -> void:
	for dy in [0.87,1.77]:
		house.box(a,y+dy,-0.02,b-a,0.088,0.038,BRICK)

func _garage(w: float) -> void:
	var x := 0.68
	var width := w-2*x
	_base(w,[Rect2(x,house.FOOT,width,3.24-house.FOOT)])
	house.box(x,house.FOOT,-0.125,width,3.24-house.FOOT,0.06,0x505054)
	for i in range(1,48):
		house.box(x+width*i/48,house.FOOT,-0.068,0.019,2.72-house.FOOT,0.024,0x676668)
	house.box(x,2.72,-0.063,width,0.52,0.016,0x948a77)
	for i in 25:
		house.box(x+(width-0.033)*i/24,2.72,-0.047,0.033,0.52,0.035,IRON)
	for y in [2.695,3.19]:
		house.box(x,y,-0.052,width,0.05,0.048,IRON)
	house.box(w/2-0.018,house.FOOT,-0.04,0.036,2.72-house.FOOT,0.033,0x39383a)
	var left := w*0.605
	for side in [left,left+0.91]:
		house.box(side,house.FOOT,-0.04,0.035,1.82-house.FOOT,0.03,0x94918b)
	house.box(left,1.82,-0.04,0.945,0.04,0.03,0x94918b)
	house.box(left+0.71,0.78,-0.013,0.15,0.035,0.07,0xc0b8a6)

func _portal(w: float) -> void:
	var y: float = house._ground(1.64,0,0.135).y
	_base(w,[Rect2(0.94,y,1.4,2.43-y)])
	house.surround(Rect2(0.94,y,1.4,2.43-y),0,"brick",0.125,true)
	house.box(0.9,y-0.1,-0.31,1.48,0.1,0.405,0xb58a6b)
	house.box(0.94,y,-0.29,1.4,2.43-y,0.06,0x34201d)
	for x in [0.99,1.67]:
		for r in [Rect2(x,y+0.09,0.62,0.7),Rect2(x,y+0.87,0.62,1.45-y)]:
			house.box(r.position.x,r.position.y,-0.234,r.size.x,r.size.y,0.039,"w"+str(0x623728))
			house.box(r.position.x+0.056,r.position.y+0.06,-0.2,r.size.x-0.112,r.size.y-0.12,0.021,0x472a22)
	house.box(1.71,0.75,-0.18,0.035,0.3,0.067,0xc79d62)
	house.box(2.69,1.09,0,0.192,0.34,0.047,0xc0b8a6)
	for i in 4:
		house.box(2.73,1.14+i*0.05,0.046,0.095,0.015,0.012,IRON)
	house.box(0.21,2.75,0,0.27,0.29,0.04,IVORY)
	_text("9",0.345,2.9,0.048,0.0038,0.2,0x2d4759)

func _office(w: float) -> void:
	var holes := [Rect2(0.52,0.8,3.64,1.56),Rect2(5.1,0.8,1.89,1.56)]
	_base(w,holes)
	for r in holes:
		_glass(r,2 if r.size.x>2 else 1)
		house.box(r.position.x-0.05,0.73,-0.23,r.size.x+0.1,0.07,0.32,IVORY)
		house.box(r.position.x-0.08,2.4,0,r.size.x+0.16,0.135,0.17,0xe6cc9a)
		for j in int(r.size.x/0.18):
			house.box(r.position.x+j*0.18,2.41,0.165,0.068,0.12,0.012,0xc49365)

func _glass(r: Rect2,n: int) -> void:
	var a := r.position
	var b := r.end
	house.box(a.x,a.y,-0.193,r.size.x,r.size.y,0.03,0x313d44)
	for y in [a.y,b.y-0.072]:
		house.box(a.x,y,-0.163,r.size.x,0.072,0.063,IVORY)
	for j in n+1:
		house.box(a.x+(r.size.x-0.063)*j/n,a.y,-0.163,0.063,r.size.y,0.07,IVORY)
	# Pale reflections in the dark glass.
	for j in n:
		var x := a.x+0.08+r.size.x*j/n
		var span := r.size.x/n-0.16
		var v := Vector3(x,a.y+0.085,-0.148)
		var lean := Vector3(span*0.48,r.size.y-0.17,0)
		var stripe := Vector3(span*0.235,0,0)
		house.quad(v,v+lean,v+lean+stripe,v+stripe,0x43505a,Vector3.BACK)
		v.x += span*0.31
		house.quad(v,v+lean,v+lean+stripe*0.24,v+stripe*0.24,0x43505a,Vector3.BACK)

func _loggia(w: float) -> void:
	for y in [FIRST,SECOND,house.top]:
		house.box(0,y-0.18,-1.34,w,0.18,1.34,recess)
		if y!=house.top:
			house.balcony(w/2,y,w,-0.13,0.155,IRON)
	for x in [0,w-0.085]:
		house.box(x,FIRST,0,0.085,house.top-FIRST,0.036,BRICK)
	for y in [FIRST,SECOND]:
		house.box(0,y+2.42,-0.17,w,0.16,0.18,0xd3b586)
		house.box(0,y+2.39,-0.135,w,0.04,0.135,0x966f4d)
	var y0: float = house._ground(w/2,0,0.082).y
	house.box(0,house.FOOT,-1.35,w,y0-house.FOOT,1.35,"slab")
	for edge in [[0,16],[15,14]]:
		var depth := _frame(edge[0],edge[1])
		house.box(-0.02,house.FOOT,-0.21,depth+0.04,house.top-house.FOOT,0.21,recess)
	var width := _frame(16,15)
	var entrance := Rect2((width-1.6)/2,y0,1.6,2.35-y0)
	var holes := [entrance]
	_glass(entrance,2)
	house.box(entrance.position.x,y0,-0.098,1.6,0.48,0.02,IVORY)
	house.box(width/2+0.11,0.81,-0.126,0.038,0.3,0.121,0xb9b4a1)
	# Opening hours taped to the inside of the left pane.
	var paper := width/2-0.62
	house.box(paper,1.25,-0.14,0.24,0.32,0.01,IVORY)
	for i in 4:
		house.box(paper+0.025,1.31+i*0.057,-0.129,0.19,0.016,0.005,0x526561)
	for y in [FIRST,SECOND]:
		holes.append(Rect2((width-1.6)/2,y,1.6,2.12))
		house.window((width-1.6)/2,y,1.6,2.12,0,0.27 if y==FIRST else 0.77)
	house.wall(0,width,house.FOOT,house.top,0,0.28,holes,recess)
	_frame(0,14)

func _text(s: String,x: float,y: float,z: float,size: float,fit: float,ink := IVORY,stretch := 1.0) -> void:
	var holder := Node3D.new()
	holder.transform = house._xf
	house.add_child(holder)
	house._words(holder,s,Vector3(x,y,z),64,ink,size,fit)
	holder.get_child(0).scale.x = stretch
	holder.get_child(0).visibility_range_end = 62.0

func _sign() -> void:
	var end := _frame(1,13)-0.25
	var x := 3.12
	house.box(x,2.6,-0.06,end-x,0.66,0.24,0xab977c)
	house.box(x+0.05,2.65,0.177,end-x-0.1,0.56,0.016,0x686f63)
	var hub := Vector3(x+0.51,2.93,0.207)
	for i in 4:
		var arm := Vector3(0.156,0.156,0).rotated(Vector3.BACK,i*PI/2)
		house.tri(hub,hub+arm,hub+arm*0.72+arm.rotated(Vector3.BACK,PI/2)*0.46,IVORY,Vector3.BACK)
	_text("A S E S O R Í A   L A S   A S P A S",(x+1+end)/2,3.018,0.21,0.0059,(end-x-1.4)/1.62,IVORY,1.62)
	_text("FISCAL     ·     LABORAL     ·     CONTABLE",(x+1+end)/2,2.77,0.21,0.0026,end-x-1.4,IVORY,1.28)

# Offset the shared corners once, so the mitres close on both sides of the garage.
func _roof() -> void:
	var path := STREET+[12,11,10,9,8,7,6,5,4]
	var edge := []
	var y: float = house.top
	for i in path.size():
		var p := ring[path[i]]
		var left := -ring[path[i-1]].direction_to(p).orthogonal()
		var right := -p.direction_to(ring[path[(i+1)%path.size()]]).orthogonal()
		var q := p+(left+right)*(0.48 if i<6 else 0.055)/(1+left.dot(right))
		edge.append(Vector3(q.x,y+0.135,q.y))
	var a := Vector3(4.5,y+1.79,-5.7)
	var b := Vector3(10.6,y+1.79,-5.7)
	var c := Vector3(7.1,y+1.79,-11.1)
	var ridge := [a,b,b,b,b,c,c,c,c,c,c,a,a,a,a]
	for i in path.size():
		var j := (i+1)%path.size()
		var u: Vector3 = edge[i]
		var v: Vector3 = edge[j]
		var start := Vector3(ring[path[i]].x,y,ring[path[i]].y)
		var end := Vector3(ring[path[j]].x,y,ring[path[j]].y)
		var down := Vector3.DOWN*0.135
		house.quad(start,end,v+down,u+down,0x986443,Vector3.DOWN)
		house.quad(u+down,v+down,v,u,0xa15531,(v-u).cross(Vector3.UP))
		var dir := (v-u).normalized()
		_tile(u,v,ridge[j],dir)
		if ridge[i]!=ridge[j]:
			_tile(u,ridge[j],ridge[i],dir)
	_tile(a,b,c,Vector3.RIGHT)

func _tile(a: Vector3,b: Vector3,c: Vector3,axis: Vector3) -> void:
	var uv := []
	for p in [a,b,c]:
		uv.append(Vector2(axis.dot(p),axis.cross(Vector3.UP).dot(p))/1.6)
	var n := (b-a).cross(c-a).normalized()
	house.tri(a,b,c,"tiles",n if n.y>0 else -n,uv)
