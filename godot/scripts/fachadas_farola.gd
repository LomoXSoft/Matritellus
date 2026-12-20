extends "res://scripts/esquina.gd"
## Four corners seen from the little lamp on San Agustin (Street View, Nov 2024).
## Keep the baked plots and use Casas for the real openings and the pavements.
const CREAM := 0xfff9e9
const WIRE := 0x463c36
const CURVE := [Vector2(529.75,333.73),Vector2(529.59,333.25),Vector2(529.52,332.74),
	Vector2(529.52,332.23),Vector2(529.62,331.73),Vector2(529.79,331.24),Vector2(530.05,330.80),
	Vector2(530.38,330.41),Vector2(530.77,330.07),Vector2(531.21,329.81),Vector2(531.70,329.62),
	Vector2(532.19,329.52),Vector2(532.70,329.50),Vector2(533.21,329.57)]
var house
var rail_posts := 0

## The map has a second, generic one-storey building covering the rounded part
## of paz_18. Replace only its four painted strips and cap, never its collision.
static func reserve() -> void:
	if MapData.town!="" or MapData.walls.is_empty():
		return
	var walls: Array = MapData.walls[0]
	var levels: Array = MapData.wall_y[0]
	var arc := [CURVE[0],CURVE[3],CURVE[6],CURVE[10],Vector2(533.02,329.80)]
	for i in range(levels.size()-1,-1,-1):
		var j := i*7
		if walls[j]<529 or walls[j]>533 or walls[j+1]<329 or walls[j+1]>334:
			continue
		var k := arc.find(Vector2(walls[j],walls[j+1]))
		if k>=0 and k<4 and arc[k+1]==Vector2(walls[j+2],walls[j+3]):
			levels.remove_at(i)
			for n in 7:
				walls.remove_at(j)
	for i in range(MapData.roofs_flat.size()-1,-1,-1):
		var cap: Array = MapData.roofs_flat[i]
		if cap.size()==12 and Vector2(cap[2],cap[3])==arc[4] and Vector2(cap[4],cap[5])==arc[0]:
			MapData.roofs_flat.remove_at(i)

func build(h) -> void:
	house = h
	W = h.W
	name = "FachadaFarola"
	h.add_child(self)
	var ring: Array = Array(h.pieces[0].ring)
	match h.id:
		"nav_14": _navas(ring)
		"paz_18": _ochre(ring)
		"paz_sa8": _peach(ring)
		"paz_25": _stone()
	h._xf = Transform3D.IDENTITY
	home()
	_commit_merged(self)

func _front(a: Vector2,b: Vector2,floors: Array,y := 0.0,cap := 6.4,pave := true) -> float:
	var w := face(a,b)
	house._xf = _xf
	if pave:
		house._acera(w)
	_xf.origin.y = y
	house._xf = _xf
	var saved: float = house.top
	house.top = cap-y
	house._facade(w,house._unpack(floors))
	house.top = saved
	house._xf = Transform3D.IDENTITY
	return w

# The stock pavements end square at each change of direction.
func _pave_turn(a: Vector2,b: Vector2,c: Vector2,depth: float) -> void:
	house._xf = Transform3D.IDENTITY
	var n := _outward(a,b)
	var angle := n.angle_to(_outward(b,c))
	var start: Vector3 = house._ground(b.x,b.y,0.041)
	var last := Vector3.ZERO
	for j in 13:
		var v := b+depth*n.rotated(angle*j/12.0)
		var end: Vector3 = house._ground(v.x,v.y,0.041)
		if j>0:
			house.tri(start,last,end,"acera",Vector3.UP)
		last = end

func _cable(w: float,y: float) -> void:
	box(0,y,-0.01,w,0.038,0.046,WIRE)
	var n := ceili(w/3.5)
	for i in n:
		var x := w*i/n
		var mid := Vector3(x+w*0.5/n,y-0.09,0.048)
		bar(Vector3(x,y,0.048),mid,0.017,0.017,WIRE)
		bar(mid,Vector3(x+w/n,y,0.048),0.017,0.017,WIRE)

## Hipped tiled roofs with a deep continuous soffit round the exposed sides.
func _cover(r: Array,fronts: Array,paint: int,rafters := false) -> void:
	home()
	var offsets := []
	roof_pitch = 0.245
	roof_rise0 = 0.16
	for i in r.size():
		var a: Vector2 = r[i]
		var b: Vector2 = r[(i+1)%r.size()]
		var n := _outward(b,a)
		if i in fronts:
			_planes.append([n,n.dot(a)])
		offsets.append(-0.49 if i in fronts else 0.0)
	_roof_over(r,offsets)
	var e := _inset(r,offsets)
	for i in r.size():
		var j := (i+1)%r.size()
		if not i in fronts:
			_party_wall(r[i],r[j],paint)
			continue
		var w := face(e[j],e[i])
		box(0,wall_top-0.12,-0.59,w,0.142,0.59,0x71442b if rafters else 0xeee3cc)
		box(0,wall_top+0.02,-0.073,w,0.082,0.084,0xa95633)
		if rafters:
			for k in int(w/0.49):
				box(0.13+0.49*k,wall_top-0.234,-0.58,0.10,0.12,0.55,0x543529)
		home()
		quad(Vector3(r[i].x,wall_top-0.04,r[i].y),Vector3(r[j].x,wall_top-0.04,r[j].y),
			Vector3(r[j].x,wall_top+0.16,r[j].y),Vector3(r[i].x,wall_top+0.16,r[i].y),paint,Vector3((r[j]-r[i]).y,0,-(r[j]-r[i]).x).normalized())
	home()

## The two curved balconies have quite different rails. Their paths run
## left to right as seen from the street, with the pavement on their +z side.
func _terrace(path: Array,back: Array,y: float,stucco: int,white: bool) -> void:
	home()
	var poly := PackedVector2Array(path+back)
	var thick := 0.435 if white else 0.245
	flat(poly,y,0xdac7ac)
	_flat_down(poly,y-thick,0xcab798)
	for i in path.size()-1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i+1]
		var w := face(a,b)
		box(-0.006,y-thick,-0.107,w+0.012,thick-0.024,0.11,stucco)
		box(-0.006,y-thick+0.035,-0.1,w+0.012,0.049,0.13,0xe5cfaa)
		if white:
			box(-0.008,y-0.04,-0.13,w+0.016,0.105,0.155,CREAM)
			box(-0.008,y+0.74,-0.148,w+0.016,0.094,0.193,CREAM)
			var n := maxi(1,roundi(w/0.225))
			for j in n:
				var pos := Vector3((j+0.5)*w/n,y+0.057,-0.051)
				drum(pos,0.083,0.06,0.11,CREAM,8)
				drum(pos+Vector3.UP*0.105,0.06,0.038,0.204,CREAM,8)
				drum(pos+Vector3.UP*0.304,0.04,0.088,0.125,CREAM,8)
				drum(pos+Vector3.UP*0.422,0.088,0.041,0.168,CREAM,8)
				drum(pos+Vector3.UP*0.586,0.042,0.079,0.102,CREAM,8)
				rail_posts += 1
		else:
			box(-0.008,y-0.04,-0.135,w+0.016,0.084,0.154,0xece1cf)
			for high in [0.07,0.60,0.76]:
				box(-0.012,y+high,-0.066,w+0.024,0.027,0.041,WIRE)
			box(-0.013,y,-0.063,0.026,0.78,0.028,WIRE)
			if i==path.size()-2:
				box(w-0.02,y,-0.063,0.027,0.78,0.028,WIRE)
			box(w/2-0.01,y+0.08,-0.063,0.02,0.54,0.026,WIRE)
			for s in [-1,1]:
				var c := w*0.5
				var prev := Vector3(c,y+0.35,-0.053)
				for j in range(1,11):
					var angle := j*TAU/10
					var pt := Vector3(c+s*0.087*(1-cos(angle)),y+0.35+0.129*sin(angle),-0.053)
					bar(prev,pt,0.014,0.014,WIRE)
					prev = pt
			rail_posts += 2
	home()

func _navas(r: Array) -> void:
	# The garage faces the lamp on the cut, a full metre lower than
	# the level assigned to the far end of this long house by the map.
	var a: Vector2 = r[6]
	var b: Vector2 = r[5]
	var c := Vector2.ZERO
	var d := Vector2(2.04,0)
	var e := Vector2(2.04,-3.56)
	var plain := ["tiles","wall=e5bd8a plinth=1.03:b19376"]
	var y := 2.26
	_front(a,b,plain,-1.07,y)
	var w := _front(b,c,["tiles","wall=e5bd8a plinth=1.03:b19376 | gar .52 2.64 2.63 k=metal c=e9e8dd s=d4b68e sb=0.135"],-1.0,y)
	box(w*0.52-1.57,2.73,-0.01,3.14,0.07,0.065,0xeed8b2)
	for j in 25:
		box(w*0.52-1.25+j*0.104,0.012,-0.148,0.021,2.59,0.023,0xd1cdbf)
	slab(PackedVector2Array([Vector2(0.31,2.792),Vector2(w-0.19,2.792),Vector2(w*0.52,2.94)]),0.053,0.03,0xeed8b2)
	# Short, sloped threshold to the street.
	home()
	face(b,c)
	house._xf = _xf
	quad(Vector3(0.39,-0.94,0.115),Vector3(w-0.28,-0.94,0.115),house._ground(w-0.19,1.12,0.067),house._ground(0.30,1.12,0.067),0xcebc9d,Vector3.UP)
	_front(c,d,plain,-0.96,y)
	_pave_turn(a,b,c,1.46)
	_pave_turn(b,c,d,1.49)
	_front(e,a,plain,-1.06,y,false)
	wall_top = 5.34
	_front(e,d,["tiles","wall=e5bd8a | bal .51 1.36 2.21 nb=1 d=.73 s=eed7ac"],y,wall_top,false)
	box(1.64,2.51,0,0.23,0.14,0.11,0xf2eee6)
	w = _front(d,r[3],house.Short.HOUSES[house.id],-0.59,wall_top)
	_cable(w,2.64)
	# Privacy wall returning into the tiled roof above the silo.
	home()
	face(e,a)
	box(0,1.98,-0.13,e.distance_to(a),1.69,0.17,0xe6bf91)
	box(0,3.67,-0.15,e.distance_to(a),0.077,0.225,0xb3623c)
	home()
	var path := []
	for i in 25:
		path.append(a.bezier_interpolate(Vector2(-3.43,-1.42),Vector2(-1.28,1.04),Vector2(2.04,0.41),i/24.0))
	_terrace(path,[d,e],y,0xd3ac77,true)
	for j in [7,18]:
		var f: Vector2 = path[j]
		box(f.x-0.078,y-0.266,f.y-0.10,0.156,0.082,0.226,0xece7da)
	_cover([r[0],r[1],r[2],r[3],d,e],[2,3,4],0xe2be8b)

func _ochre(r: Array) -> void:
	r[0] = Vector2.ZERO
	r[6] = Vector2(house.length,0)
	wall_top = 5.99
	var w := _front(r[0],r[6],house.Short.HOUSES[house.id],-0.07,wall_top,false)
	_cable(w,3.01)
	# The outer arc has a narrow pavement even along the tightly fitted road.
	house._acera_tool()
	home()
	for j in 10:
		var x0 := w*j/10.0
		var x1 := w*(j+1)/10.0
		var p0: Vector3 = house._ground(x0,0.92,0.047)
		var p1: Vector3 = house._ground(x1,0.92,0.047)
		house.quad(house._ground(x0,0,0.047),house._ground(x1,0,0.047),p1,p0,"acera",Vector3.UP)
		bar(p0,p1,0.115,0.061,0xe6b040 if j>6 else 0xb9b4a8)
	w = _front(r[5],r[4],["tiles","wall=daa75c plinth=.87:b7966e h=3.24 | win .15 1.42 .98 1.29 g=bars s=c6b99f | win .39 .64 1.14 1.12 g=bars s=c6b99f | gar .78 2.15 2.47 k=planks c=a26935 s=bbaa92","wall=daa75c | win .38 .75 .82 1.25 d=.87 s=cbb89a | win .78 1.48 .82 1.25 d=.68 s=cbb89a"],-0.33,wall_top)
	_cable(w,3.27)
	# Above the arc the wall is straight, cut back behind an iron balcony.
	w = _front(r[6],r[5],["tiles","wall=daa75c | bal .50 1.74 2.15 nb=1 d=.92 s=c7bba7"],2.94,wall_top,false)
	var path := []
	for p in CURVE:
		path.push_front(house._local(p))
	for i in path.size()-1:
		w = face(path[i],path[i+1])
		# Shared vertices at the ends avoid cracks between the curved panels.
		house._xf = _xf
		for band in [[-1.4,0.54,0xb7966e],[0.54,2.86,0xdaa75c]]:
			house.quad(Vector3(0,band[0],0),Vector3(w,band[0],0),Vector3(w,band[1],0),Vector3(0,band[1],0),house._mat(band[2]),Vector3.BACK)
		box(-0.017,0.522,-0.055,w+0.034,0.039,0.092,0xd2ba95)
		box(-0.016,2.525,-0.02,w+0.032,0.047,0.059,WIRE)
		# Follow the curve rather than drawing a pavement through the house.
		var sa: Vector2 = path[i]
		var sb: Vector2 = path[i+1]
		var centre: Vector2 = house._local(Vector2(532.54,332.55))
		var na := centre.direction_to(sa) if i>0 else Vector2.DOWN
		var nb := centre.direction_to(sb) if i<path.size()-2 else _outward(r[5],r[4])
		house._xf = Transform3D.IDENTITY
		var a: Vector3 = house._ground(sa.x,sa.y,0.047)
		var b: Vector3 = house._ground(sb.x,sb.y,0.047)
		var qa := sa+na*0.92
		var qb := sb+nb*0.92
		var ta: Vector3 = house._ground(qa.x,qa.y,0.047)
		var tb: Vector3 = house._ground(qb.x,qb.y,0.047)
		house.quad(a,b,tb,ta,"acera",Vector3.UP)
		home()
		bar(ta,tb,0.115,0.06,0xe6b040)
	_terrace(path,[],2.93,0xd39b53,false)
	_cover(r,[4,5,6],0xdaa75c)
	box(6.6,5.75,-1.3,0.48,1.78,0.41,0xd5a257)
	box(6.55,7.53,-1.36,0.58,0.1,0.53,0xab5532)

func _peach(r: Array) -> void:
	var a: Vector2 = r[8]
	var b := Vector2.ZERO
	var width := _front(a,b,["brackets","wall=e3a17e h=3.19 plinth=.56:dac7ae | arc .13 2.58 .04 2.56 sq=1 d=.87 gh=1.73 c=ae7354 | gar .486 2.68 2.56 k=metal c=66402e | win .801 1.35 .81 1.43 g=bars b=744532 d=.98","wall=e3a17e | arc .097 1.69 .07 2.29 sq=1 gh=.90 d=.75 c=9c644a | win .381 .81 .9 1.4 d=1 b=714737 s=f3ddbf | arc .55 2.54 .06 2.41 sq=1 d=.94 gh=.90 c=be805d | win .813 2.28 .91 1.41 b=704533 d=.98 s=f1dabc"])
	_cable(width,2.96)
	for x in [0.13,0.486]:
		box(width*x-1.51,2.58,-0.01,3.02,0.17,0.12,0x744d38)
	for i in 18:
		box(width*0.486-1.28+i*0.15,2.15,-0.099,0.027,0.39,0.03,0xb9987b)
	house._xf = _xf
	house.curtain_door(width*.13-1.15,.079,1.13,2.08,-.62,{"c":0xe2d6c9})
	house.grille(width*.13+.176,.68,.863,1.46,-.84)
	for x in [.097,.55]:
		var z := -.74 if x<.2 else -.922
		house.window(width*x-.65,3.28,1.21,2.06,z+.245,.87,0x56372e,0x69402f)
	for y in [4.51,5.13]:
		var x := width*.55+.39
		box(x,y,-.9,.76,.53,.42,0xd4ccc1)
		slab(oval(x+.36,y+.261,.21,.21),-.464,.017,0x565654)
		for j in 7:
			box(x+.088,y+.08+.061*j,-.461,.56,.019,.013,0xb8b4ad)
	box(width-.19,0.18,.01,.063,6.1,.066,0x694330)
	# The party wall stops just short of the house around the corner.
	box(-0.87,-0.44,-0.37,0.89,6.75,0.299,0xada599)
	box(-0.84,2.82,-0.105,0.84,0.085,0.09,0x877b72)
	box(-0.09,-0.12,0,0.08,6.41,0.076,0x614d43)
	# Where the two strips meet there is a sliver of soil between their
	# square ends. Fill only that patch, short of the pedestrian crossing.
	house._xf = Transform3D.IDENTITY
	var patch := []
	for p in [Vector2(515.6,329.35),Vector2(519.32,330.17),Vector2(519.41,332.29),Vector2(515.6,330.55)]:
		var q: Vector2 = house._local(p)
		patch.append(house._ground(q.x,q.y,0.038))
	house.quad(patch[0],patch[1],patch[2],patch[3],"acera",Vector3.UP)
	var w := _front(b,r[0],house.Short.HOUSES[house.id])
	_cable(w,2.96)
	wall_top = 6.4
	_cover([r[0],b,a,r[9]],[0,1],0xe3a17e,true)

func _stone() -> void:
	house._from_spec(house._unpack(house.Short.HOUSES[house.id]))
	box(4.275,1.23,0.001,0.33,0.29,0.20,0x25543b)
	box(4.26,1.47,0.19,0.36,0.055,0.024,0x17402b)
	_cable(house.length,3.1)
	box(.15,2.905,.03,.245,.37,.12,0x978e7c)
	# Perforated concrete distribution pole set against the corner.
	box(-.14,-.61,.14,.245,7.31,.24,0xb4a38d)
	for i in 13:
		box(-.092,.1+.49*i,.377,.14,.33,.014,0x6a6259)
