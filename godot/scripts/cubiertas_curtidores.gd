extends "res://scripts/obra.gd"
## Rear service yards. Local X follows the row of warehouses eastwards.
## Z points back towards Curtidores. Y is absolute throughout.
const ORIGIN := Vector2(330,-1882)
const E := Vector2(.99756405,-.06975647)
const S := Vector2(-E.y,E.x)
const TURN := 115.55
const BRIDGE := 27.1
const HIGH := 28.64
const LOW := 27.55
const FLOOR := 25.72
const NORTH := -6.5
const SOUTH := 6.45
const SPLIT := -1.65
const JUMP := 78.0
const LAND := 84.5
const RISE := 1.03
const CENTRE := 1.65
const LIP := Vector2(133.00,21.38)
const OUT := Vector2(.205,.978762)
const WIDTH := 6.8
const FINAL := 5.9
const DROP := .71
const ID := "cubiertas_curtidores"
var props
var canopy: Node3D
var reveal: Node3D
var bloom: Dictionary
var bay: Transform3D

static func at(u: float,z: float) -> Vector2:
	return ORIGIN+E*u+S*z

static func local(p: Vector2) -> Vector2:
	return Vector2((p-ORIGIN).dot(E),(p-ORIGIN).dot(S))

static func exit_dir() -> Vector2:
	return E*OUT.x+S*OUT.y

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "CubiertasCurtidores"
	props.add_child(self)
	face(ORIGIN,ORIGIN+E*100)
	bay = _xf
	_mats["bridge"] = W._tmat(0x69787c,"asphalt",2.4)
	var light := StandardMaterial3D.new()
	light.albedo_color = Color(1,.92,.72)
	_mats["strip_light"] = _glow(light,.75)
	_profile()
	_warehouse()
	_high_side()
	_landings()
	_industria()
	_commit()
	# Upper shell can be cut away while looking down into the warehouse.
	canopy = Node3D.new()
	add_child(canopy)
	_canopy()
	_commit_merged(canopy)
	_flower()

func _profile() -> void:
	# Entrance from the existing dock, then the service ramp and its side entry.
	_run(6,13,NORTH,SOUTH,24.78,FLOOR,true)
	_run(13,33,NORTH,SOUTH,FLOOR,FLOOR)
	_run(33,38,NORTH,SOUTH,FLOOR,26.06)
	_run(38,54,NORTH,SOUTH,26.06,28.30)
	_run(54,59,NORTH,SOUTH,28.30,HIGH)
	_run(59,72,NORTH,SOUTH,HIGH,HIGH)
	# Behind the open plot the second entrance meets the same sloping plane.
	# Two triangles with a shared diagonal make the apron meet both end heights.
	var a := Vector3(47,27.32,SOUTH)
	var b := Vector3(54,28.30,SOUTH)
	var c := Vector3(54,23.98,30)
	var d := Vector3(47,23.98,30)
	_piece([a,b,c],true)
	_piece([a,c,d],true)
	# Left-hand link stays continuous. The recessed loading bridge in the
	# middle catches short jumps. Leave the abrupt edge of the launch intact.
	_run(72,JUMP,NORTH,SPLIT,HIGH,28.22)
	_run(JUMP,LAND,NORTH,SPLIT,28.22,LOW)
	_run(72,JUMP,SPLIT,4.95,HIGH,HIGH,false,false)
	_run(72,JUMP,4.95,SOUTH,HIGH,HIGH)
	_plate(Vector2(JUMP,CENTRE),Vector2.RIGHT,HIGH,RISE,6.0,6.6,"patio")
	_run(JUMP,LAND,SPLIT,SOUTH,BRIDGE,LOW,false,true,"bridge")
	_run(LAND,TURN,NORTH,SOUTH,LOW,LOW)
	# The second canopy widens into a turning yard, with a splayed inside corner.
	var foot := LIP-OUT*FINAL
	var right := Vector2(OUT.y,-OUT.x)
	var lo := foot-right*WIDTH*.5
	var hi := foot+right*WIDTH*.5
	var ring := [Vector2(TURN,NORTH),Vector2(124.55,NORTH),Vector2(131.55,-4.25),
		Vector2(135.9,2.4),Vector2(135.96,9.5),hi,lo,Vector2(123.92,SOUTH),Vector2(TURN,SOUTH)]
	var deck := []
	for p: Vector2 in ring:
		deck.append(Vector3(p.x,LOW,p.y))
	# Two convex roofs along the inside of the bend.
	_piece([deck[0],deck[1],deck[2],deck[3],deck[7],deck[8]])
	_piece([deck[3],deck[4],deck[5],deck[6],deck[7]])
	_piece([Vector3(lo.x,LOW,lo.y),Vector3(hi.x,LOW,hi.y),
		Vector3(hi.x+OUT.x*FINAL,LOW,hi.y+OUT.y*FINAL),Vector3(lo.x+OUT.x*FINAL,LOW,lo.y+OUT.y*FINAL)],false,false)
	_plate(LIP,OUT,LOW,DROP,FINAL,WIDTH,"industria")
	for i in 5:
		_rail(ring[i],ring[i+1],LOW)
	_rail(ring[6],ring[7],LOW)
	_rail(ring[7],Vector2(TURN-.11,SOUTH-.17),LOW)
	box(hi.x-.06,LOW,hi.y-.06,.12,1.04,.12,STEEL)
	for pair in [[ring[3],ring[4]],[ring[4],hi],[hi,LIP+right*WIDTH*.5]]:
		var p: Vector2 = pair[0]
		var q: Vector2 = pair[1]
		for y in [24.42,27.41]:
			bar(Vector3(p.x,y,p.y),Vector3(q.x,y,q.y),.16,1.63 if y<26 else .22,TRIM)

# Extend collision only, by a few millimetres at butt joints, to keep
# tyre rays from slipping between adjacent convex bodies at world scale.
func _run(a: float,b: float,l: float,r: float,y0: float,y1: float,toe:=false,walk:=true,key:="granite") -> void:
	_piece([Vector3(a,y0,l),Vector3(b,y1,l),Vector3(b,y1,r),Vector3(a,y0,r)],toe,walk,key)

static func _toe(d: Dictionary,p: Vector2) -> float:
	return maxf(MapData.height(p),d.top+(p-d.o).dot(d.grad))

func _piece(points: Array,toe:=false,walk:=true,key:="granite") -> void:
	var a: Vector3 = points[0]
	var n: Vector3 = (points[2]-a).cross(points[1]-a).normalized()
	if n.y<0:
		n = -n
	var poly := PackedVector2Array()
	var hull := []
	var mid := Vector3.ZERO
	for p: Vector3 in points:
		mid += p/points.size()
	for i in points.size():
		var p: Vector3 = points[i]
		var q: Vector3 = points[(i+1)%points.size()]
		var base := Vector3(p.x,23,p.z)
		var d := q-p
		quad(p,q,Vector3(q.x,23,q.z),base,0xb4aea1,Vector3(d.z,0,-d.x).normalized())
		if i>=2:
			tri(a,points[i-1],p,key,n)
		var pad := (p-mid).normalized()*.014
		hull.append(bay*(p+pad))
		hull.append(bay*(base+pad))
		poly.append(at(p.x,p.z))
	_hull(hull)
	if walk:
		var centre := at(mid.x,mid.z)
		var r2 := 0.0
		for p in poly:
			r2 = maxf(r2,p.distance_squared_to(centre))
		var deck := {"o":centre,"top":mid.y,"poly":poly,"r2":r2+.1,"grad":-(n.x*E+n.z*S)/n.y}
		if toe:
			deck["pisa"] = _toe
		MapData.decks.append(deck)

func _plate(tip: Vector2,axis: Vector2,y: float,rise: float,len_m: float,w: float,which: String) -> void:
	var centre := tip-axis*len_m*.5
	var p := at(centre.x,centre.y)
	var f := E*axis.x+S*axis.y
	var yaw := atan2(f.x,f.y)
	var wedge: StaticBody3D = props._wedge(w,len_m,rise)
	wedge.transform = Transform3D(Basis(Vector3.UP,yaw),Vector3(p.x,y,p.y))
	add_child(wedge)
	props.ramps.append({"p":p,"h":yaw,"width":w,"length":len_m,"height":rise,"body":wedge,"cubiertas":which})
	var crosswise := Vector2(f.y,-f.x)
	var poly := PackedVector2Array()
	for sign_x: float in [-1,1]:
		var side := crosswise*(w*.5*sign_x)
		poly.append(p+side-f*(len_m*.5*sign_x))
		poly.append(p+side+f*(len_m*.5*sign_x))
	MapData.decks.append({"o":p,"poly":poly,"r2":.25*(w*w+len_m*len_m)+.1,"top":y+rise*.5,"grad":f*rise/len_m})
	_xf = wedge.transform.translated_local(Vector3(0,0,-len_m*.5)).rotated_local(Vector3.RIGHT,-atan2(rise,len_m))
	var span := Vector2(rise,len_m).length()
	box(-w*.5,-.15,0,w,.15,span,0x596e73)
	for i in 20:
		box(-w*.5,.002,(i+.35)*span/20,w,.014,.032,0x95a4a3)
	for sign_x in [-1,1]:
		var edge: float = sign_x*(w*.5-.105)
		box(edge-.10,-.18,0,.2,.20,span,0x343f42)
		for j in 3:
			box(edge-.072,.033,(j+.36)*span/3,.144,.012,.09,"strip_light")
		box(sign_x*.79-.31,.003,.02,.62,.007,span-.04,0x809293)
		for j in 8:
			box(edge-.097,.025,(j+.16)*span/8,.194,.006,.39,0xe5ab49)
	_xf = wedge.transform.translated_local(Vector3(0,0,-len_m*.5))
	for sign_x in [-1,1]:
		var x: float = sign_x*(w*.5-.12)
		for k in range(2,6):
			box(x-.08,0,k-.1,.16,maxf(.05,rise*k/len_m-.12),.2,0x49585f)
	box(-w*.5,0,len_m-.14,w,rise-.11,.14,0x344c50)
	_xf = bay

const STEEL := 0x42545b
const TRIM := 0x456977
const PAINT := 0xe0b05a
const WHITE := 0xe6e1d3
const ZINC := 0x9ca9a8

func _block(x: float,y: float,z: float,w: float,h: float,d: float,key) -> void:
	box(x,y,z,w,h,d,key)
	solid(bay*Vector3(x+w*.5,y+h*.5,z+d*.5),Vector3(w,h,d),bay.basis.get_euler().y)

func _rail(a: Vector2,b: Vector2,y: float) -> void:
	var p := Vector3(a.x,y,a.y)
	var q := Vector3(b.x,y,b.y)
	var count := ceili(p.distance_to(q)/2.75)
	for j in count:
		var post := p.lerp(q,float(j)/count)
		box(post.x-.06,y-.06,post.z-.06,.12,1.10,.12,STEEL)
	bar(p,q,.24,.25,0x939287)
	for h in [.49,.99]:
		bar(p+Vector3.UP*h,q+Vector3.UP*h,.078,.075,ZINC)
	var d := bay.basis*(q-p)
	solid(bay*((p+q)*.5+Vector3.UP*.48),Vector3(d.length(),1.18,.15),atan2(-d.z,d.x))

func _warehouse() -> void:
	# Two open roller doors, blue base to match the workshop, stocked cantilever racks.
	for side: int in [-1,1]:
		var z := 6.32*side
		_block(13,24.3,z-.12,20,7.35,.24,"granite")
		box(13,FLOOR,z-.13,20,.89,.26,TRIM)
		for j in 5:
			var x := 13.15+4.92*j
			box(x-.1,FLOOR,z-.235,.2,6.03,.47,STEEL)
			box(x-.116,FLOOR,z-.25,.232,.97,.50,PAINT)
		for end in [13.05,32.95]:
			var edge := 3.94*side
			_block(end-.14,FLOOR,minf(z,edge),.28,5.9,2.38,0xcacbc3)
			box(end-.16,FLOOR,minf(z,edge),.32,.90,2.38,TRIM)
			box(end-.20,FLOOR,edge-.09,.4,5.86,.18,STEEL)
			for i in 4:
				box(end-.22,FLOOR+i*.34,edge-.11,.44,.17,.22,PAINT)
		var rear := 5.18*side
		solid(bay*Vector3(23,FLOOR+1.86,rear),Vector3(16,3.72,1.73),bay.basis.get_euler().y)
		for i in 5:
			for s: float in [-.79,.79]:
				box(14.98+3.99*i,FLOOR,rear+s-.045,.095,3.94,.09,TRIM)
		for tier in 3:
			var y := FLOOR+tier*1.28
			box(14.94,y,rear-.85,16.15,.12,1.70,0xb05f35)
			for i in 8:
				if (i+side+tier*4)%7==0:
					continue
				var x := 15.18+1.99*i
				box(x,y+.13,rear-.75,1.67,.14,1.50,0x966437)
				for k in 3:
					box(x+k*.58,y+.14,rear-.765,.28,.09,1.53,0x4c3928)
				var tint: int = [0xba875d,0xc59b6d,0x839791,0xd7b781,0x708087][(i+tier*3+side+1)%5]
				var h := .68+.09*((i+1+tier*2)%4)
				box(x+.04,y+.27,rear-.705,1.60,h,1.41,tint)
				for k in [.32,1.28]:
					box(x+k,y+.27,rear-.715,.045,h+.01,1.43,0x554634)
				box(x+.7,y+.45,rear-.72,.34,.22,1.44,WHITE)
		var line := 3.52*side
		box(13,FLOOR+.005,line,20,.008,.105,PAINT)
	# Low tyre marks are visible from the landing at the original dock.
	_mats["track"] = W._tmat(0x986941,"tierra",3.3)
	for s: float in [-.84,.84]:
		var trail := []
		for j in 13:
			var angle := j*PI/24
			trail.append(Vector2(10.3-(9.6+s)*cos(angle),9.6-(9.6+s)*sin(angle)))
		_strip(trail,.32,"track",-.156)

func _canopy() -> void:
	for s: int in [-1,1]:
		var z := 6.75*s
		var col := 0x748688 if s<0 else 0x889390
		bar(Vector3(23,31.72,z),Vector3(23,32.70,0),20.78,.13,col)
		for i in 32:
			var x := 12.8+i*.65
			bar(Vector3(x,31.8,z),Vector3(x,32.78,0),.059,.063,0xa0aaa6)
		for i in 5:
			var x := 13.15+4.92*i
			bar(Vector3(x,31.51,z),Vector3(x,32.50,0),.21,.28,STEEL)
			bar(Vector3(x,31.5,z),Vector3(x,31.5,0),.15,.15,STEEL)
			bar(Vector3(x,31.55,z*.6),Vector3(x,32.45,0),.08,.085,STEEL)
		box(12.6,31.53,z-.07,20.8,.24,.14,TRIM)
	for x in [13.05,32.95]:
		for normal in [Vector3.LEFT,Vector3.RIGHT]:
			tri(Vector3(x,31.61,-6.32),Vector3(x,32.71,0),Vector3(x,31.61,6.32),ZINC,normal)
		box(x-.14,30.77,-6.32,.28,.89,12.64,0xa0aaa6)
		box(x-.23,30.62,-4.04,.46,.39,8.08,STEEL)
	for j in 4:
		box(15.5+j*4.92,31.12,-1.34,.30,.15,2.68,"strip_light")
	box(12.5,32.72,-.16,21,.11,.32,ZINC)

func _strip(path: Array,width: float,key,h: float) -> void:
	var a: Vector3
	var b: Vector3
	for i in path.size():
		var p: Vector2 = path[i]
		var side: Vector2 = (path[mini(path.size()-1,i+1)]-path[maxi(0,i-1)]).normalized().orthogonal()*width*.5
		var c := Vector3(p.x+side.x,0,p.y+side.y)
		var d := Vector3(p.x-side.x,0,p.y-side.y)
		# Cross the pre-existing kerb at the mouth, easing back to street level.
		var lift := .062*smoothstep(46,48,p.y)*(1-smoothstep(51.5,52.86,p.y)) if key=="lane" else 0.0
		c.y = lift+MapData.height(at(c.x,c.z))+h
		d.y = lift+MapData.height(at(d.x,d.z))+h
		if i>0:
			quad(a,b,d,c,key,Vector3.UP,[Vector2(0,i-1),Vector2(width,i-1),Vector2(width,i),Vector2(0,i)])
		a=c
		b=d

func _high_side() -> void:
	# Sawn joints and tyre-worn tracks on the climb.
	for row in [[33,FLOOR,38,26.06],[38,26.06,54,28.30],[54,28.30,59,HIGH]]:
		for z in [-6.15,6.1]:
			if z>0 and row[0]==38:
				continue
			bar(Vector3(row[0],row[1]+.014,z),Vector3(row[2],row[3]+.014,z),.14,.017,PAINT)
		for z in [CENTRE-.84,CENTRE+.84]:
			bar(Vector3(row[0],row[1]+.008,z),Vector3(row[2],row[3]+.008,z),.49,.012,0xaaa799)
	for i in 12:
		var x := 38.6+i*1.35
		var y := 26.06+(x-38)*.14
		box(x,y+.012,-6.28,.071,.016,12.58,0x80827a)
	for x in [47.16,53.84]:
		bar(Vector3(x,27.32+(x-47)*.14+.025,SOUTH),Vector3(x,24.01,30),.11,.018,PAINT)
	# Ribbed panel walls of the first store, the roller door and the second store.
	for row in [[54,78,HIGH],[LAND,TURN,LOW]]:
		var span: float = row[1]-row[0]
		var y: float = row[2]
		for z in [NORTH,SOUTH]:
			var s := signf(z)
			box(row[0],23.5,z-.065,span,y-23.64,.13,0xc0c0b9)
			box(row[0],23.5,z-.077,span,1.52,.154,TRIM)
			box(row[0],y-.23,z-.118,span,.22,.236,STEEL)
			for j in ceili(span/3.6):
				box(row[0]+j*3.6,23.5,z-.11,.14,y-23.55,.22,0x979e99)
			for j in 3:
				box(row[0],25.65+j*.76,z-.08,span,.037,.16,0x8c938f)
			_rail(Vector2(row[0]+.4,z-s*.17),Vector2(row[1]-.1,z-s*.17),y)
		for j in range(1,ceili(span/4.5)):
			box(row[0]+4.5*j,y+.003,NORTH,.021,.005,SOUTH-NORTH,0x79796e)
	# The plant above the machine room leaves the middle of both lanes clear.
	for x in [61.1,66.4]:
		_vent(x,HIGH,-5.31)
	for x in [92,96.7,101.4]:
		_skylight(x,LOW,5.29)
	for x in [99,110]:
		_vent(x,LOW,-5.31)
	# Tanks, service pipes and ladder hoops on the far side of the northern wall.
	for x in [58.0,62.4,66.8,71.2,75.6]:
		var y := 23.65
		var z := -10.14
		drum(Vector3(x,y,z),1.85,1.85,7.23,0xaab5b7,20)
		drum(Vector3(x,y+7.23,z),1.88,.51,.52,0xc5cacc,20)
		for h in [1.73,3.54,5.35,7.19]:
			drum(Vector3(x,y+h,z),1.91,1.91,.083,0x707c81,20)
		drum(Vector3(x,y+7.72,z),.5,.5,.21,STEEL)
		bar(Vector3(x,30.96,z+.6),Vector3(x,32.04,z+.6),.115,.115,ZINC)
		solid(bay*Vector3(x,y+3.68,z),Vector3(3.46,7.65,3.46),bay.basis.get_euler().y)
	for y in [31.74,32.04]:
		box(56.2,y,-9.62,21,.11,.14,0x768284)
	for x in [59.24,59.94]:
		box(x,24,-8.12,.071,7.5,.07,0x6a6960)
	for j in 21:
		box(59.24,24.4+j*.34,-8.12,.7,.045,.055,0x768284)
	for z in [-1.56,4.90]:
		for i in 4:
			box(60+i*2.85,HIGH+.007,z,1.53,.014,.101,PAINT)
	for z in [-6.29,-1.89]:
		bar(Vector3(72,HIGH+.01,z),Vector3(JUMP,28.23,z),.13,.012,WHITE)
		bar(Vector3(JUMP,28.23,z),Vector3(LAND,LOW+.01,z),.13,.012,WHITE)
	for i in 13:
		var x := JUMP+.22+i*.49
		var y := BRIDGE+(x-JUMP)*(LOW-BRIDGE)/(LAND-JUMP)
		box(x,y+.015,SPLIT,.08,.019,SOUTH-SPLIT,0x91a0a1)
	# Guard the exposed edge of the continuous lane between the two warehouses.
	var edge := NORTH+.17
	for pair in [[Vector3(JUMP-.12,HIGH,edge),Vector3(JUMP,28.22,edge)],
			[Vector3(JUMP,28.22,edge),Vector3(LAND+.4,LOW,edge)]]:
		var a: Vector3 = pair[0]
		var b: Vector3 = pair[1]
		for y in [.49,.99]:
			bar(a+Vector3.UP*y,b+Vector3.UP*y,.078,.075,ZINC)
		if a.x==JUMP:
			for i in 3:
				var p := a.lerp(b,i/3.0)
				box(p.x-.06,p.y-.03,p.z-.06,.12,1.07,.12,STEEL)
			solid(bay*((a+b)*.5+Vector3.UP*.43),Vector3(b.x-a.x,1.64,.15),bay.basis.get_euler().y)
	for x in [LAND,LAND+.26]:
		box(x,LOW+.007,SPLIT,.13,.011,SOUTH-SPLIT,PAINT)

func _vent(x: float,y: float,z: float) -> void:
	_block(x-1.08,y,z-.86,2.16,.22,1.72,STEEL)
	_block(x-.96,y+.22,z-.79,1.92,1.14,1.58,0x90a5a9)
	for i in 7:
		box(x-.89,y+.35+i*.123,z+.79,1.78,.057,.06,0x36464d)
	drum(Vector3(x,y+1.36,z),.71,.71,.043,0x384d53)
	drum(Vector3(x,y+1.404,z),.18,.18,.04,ZINC)
	for i in 5:
		var d := Vector3(cos(i*PI*.4),0,sin(i*PI*.4))
		bar(Vector3(x,y+1.422,z)+d*.18,Vector3(x,y+1.422,z)+d*.62,.15,.025,ZINC)

func _skylight(x: float,y: float,z: float) -> void:
	_block(x-1.72,y,z-.73,3.44,.32,1.46,0x6e7877)
	for s in [-1,1]:
		bar(Vector3(x,y+.32,z+.72*s),Vector3(x,y+.8,z),3.38,.05,0x86a5ab)
		for i in 5:
			var u := x-1.69+i*.846
			bar(Vector3(u,y+.32,z+.72*s),Vector3(u,y+.84,z),.073,.07,0xc7d1cd)

func _landings() -> void:
	# Round the corner on the canopy. The parapet and the tyre lines both turn
	# before the second lip, visible well in advance from the landing.
	for side in [-1,1]:
		var z: float = .85+side*3.35
		for i in 7:
			box(87+i*4.15,LOW+.007,z,2.03,.011,.13,0xd1ae67)
		var a := Vector2(TURN,z)
		var b: Vector2 = LIP-OUT*FINAL-Vector2(OUT.y,-OUT.x)*(side*3.13)
		var reach := .74 if side>0 else .51
		var prev := Vector3(a.x,LOW+.011,a.y)
		for j in range(1,17):
			var p := a.bezier_interpolate(a+Vector2.RIGHT*((b.x-a.x)*reach),b-OUT*((b.y-a.y)*reach),b,j/16.0)
			var next := Vector3(p.x,LOW+.011,p.y)
			bar(prev,next,.142,.017,PAINT)
			prev = next
	for row in [[115.7,-6.27,124.4,-6.27],[124.55,-6.27,131.33,-4.06],[131.55,-4.05,135.65,2.48]]:
		var a := Vector3(row[0],LOW+.71,row[1])
		var b := Vector3(row[2],LOW+.71,row[3])
		bar(a,b,.12,.43,0x384043)
		for j in 5:
			var c := a.lerp(b,(j+.18)/5.0)
			var d := a.lerp(b,(j+.55)/5.0)
			bar(c,d,.14,.42,0xe6b457)
			bar(c+Vector3.UP*.13,d+Vector3.UP*.13,.15,.06,"strip_light")
	# Shutters along the old loading yard, then the blue and white workshop.
	for j in 3:
		box(116.25+j*1.92,24.18,SOUTH,1.87,2.75,.15,0x778383)
		for k in 9:
			box(116.25+j*1.92,24.37+k*.303,SOUTH+.15,1.87,.043,.018,STEEL)
	box(TURN,26.92,SOUTH,7.3,.25,.48,TRIM)

	var f := exit_dir()
	var p := at(LIP.x,LIP.y)
	_xf = Transform3D(Basis(Vector3.UP,atan2(f.x,f.y)),Vector3(p.x,LOW,p.y))
	box(-3.4,-3.84,.005,6.8,3.83,.07,0xd4d3c9)
	box(-3.4,-3.84,.07,6.8,1.44,.05,0x34527c)
	box(-2.87,-3.67,.08,4.86,3.21,.06,0x333f46)
	box(-2.75,-3.6,.14,4.62,3.04,.046,0x869098)
	for i in 16:
		box(-2.75,-.66-i*.18,.18,4.62,.023,.02,0x53636b)
	box(-2.99,-.48,.06,5.08,.16,.33,TRIM)
	for x in [-2.89,1.91]:
		box(x-.083,-3.68,.145,.16,3.2,.09,STEEL)
		for j in 4:
			box(x-.084,-3.07+.24*j,.235,.17,.12,.02,PAINT)
	box(2.27,-1.98,.12,.69,.8,.15,ZINC)
	box(2.37,-1.75,.27,.46,.34,.02,STEEL)
	box(2.64,-3.5,.11,.08,1.59,.07,STEEL)
	box(-.93,-.26,.08,.92,.16,.17,"strip_light")
	_xf = bay

func _industria() -> void:
	# Continue the existing street to the boundary, at terrain level. Its
	# centre stays clear to the east of the loading bay.
	_mats["lane"] = W._tmat(0x77727a,"asphalt",3.0)
	_mats["apron"] = W._tmat(0xc1b9a7,"asphalt",3.0)
	_mats["walk"] = W._tmat(0xcec9bf,"pavement",1.65)
	for row in [[136.15,143.74,-6.8,52.86,"lane",.014],
			[143.74,146.26,-6.8,50.98,"apron",.014],[146.26,152.55,-6.8,50.98,"walk",.018],
			[131.55,136.15,21.5,50.92,"apron",.013],[126.6,131.55,21.5,50.92,"walk",.018],
			[129.79,135.98,7,21.5,"apron",.012]]:
		var path := []
		for i in ceili((row[3]-row[2])/1.5)+1:
			path.append(Vector2((row[0]+row[1])*.5,minf(row[3],row[2]+i*1.5)))
		_strip(path,row[1]-row[0],row[4],row[5])
	for x in [146.25,131.55]:
		for i in 12:
			var z := 26.0+i*2.0
			var y := MapData.height(at(x,z))+.028
			var end := MapData.height(at(x,z+2))+.028
			bar(Vector3(x,y,z),Vector3(x,end,z+2),.15,.048,WHITE)
	# Continue the side panels of the two warehouses along the dirt yard.
	for edge in [[Vector2(376.53,-1839.73),Vector2(373.42,-1868.79)],
			[Vector2(405.7,-1870.82),Vector2(408.84,-1843.0)]]:
		var span := face(edge[0],edge[1],24.12)
		for j in 8:
			box(.24+j*(span-.6)/7,0,-.12,.19,5.48,.24,0xc0bfb6)
		box(.1,0,-.07,span-.2,.61,.14,0xb6b0a1)
	var length := face(Vector2(481.44,-1876.98),Vector2(483.5,-1856.55),preload("res://scripts/curtidores.gd")._piso_de("cur_6"))
	box(0,5.62,-.13,length,.38,.26,0x823538)
	box(0,3.54,0,length,.44,.08,0xb14238)
	for i in 4:
		var x := i*4.86+1
		box(x,4.32,.03,3.67,.75,.064,STEEL)
		for j in 4:
			box(x+.06+j*.9,4.38,.094,.838,.62,.042,0x303a44)
		box(x-.55,0,.01,.16,5.61,.14,0x969da0)
	_xf = bay
	# The vacant plot retains its open frontage and dry ground.
	for sign_x in [-1,1]:
		var rut := []
		for j in 17:
			rut.append(Vector2(50.5+sign_x*.84+.018*j*j,26.8+j*1.35))
		_strip(rut,.39,"track",-MapData.DRAWN_EARTH+.023)
	# Concrete joints and edge markers make this a service access.
	for j in 8:
		var z := 8.15+j*2.35
		var r := (z-SOUTH)/(30-SOUTH)
		var x := 47+7*r
		var y := lerpf(27.32,23.98,r)+.012
		bar(Vector3(47,y,z),Vector3(x,y,z),.053,.019,0x939184)
		bar(Vector3(x,y,z),Vector3(54,lerpf(28.30,23.98,r)+.012,z),.053,.019,0x939184)
	for i in 3:
		var x := 59+i*1.35
		var z := 39+i*.44
		var h := MapData.height(at(x,z))
		for j in 3+i:
			box(x,h-.16+j*.166,z,1.24,.093,1.0,0x94714a)
			for k in 5:
				box(x,h-.067+j*.166,z+k*.2,1.24,.06,.142,0xc39c6c)
		solid(bay*Vector3(x+.62,h+.14,z+.5),Vector3(1.24,.60,1.0),bay.basis.get_euler().y)

# Reuse the two batches of vegetation at the original dock.
static func plot_verge(rng: RandomNumberGenerator,grass: Array,bushes: Array) -> void:
	for i in 126:
		var u := rng.randf_range(57.5,72.0) if i<89 else rng.randf_range(44,46)
		var z := rng.randf_range(21,46)
		if u<64 and z>38:
			continue
		var scrub := i%14==0
		var size := rng.randf_range(.8,1.4) if scrub else rng.randf_range(.32,.68)
		var p := MapData.at(at(u,z),-.24 if scrub else -.20)
		var pile := bushes if scrub else grass
		pile.append(Transform3D(Basis(Vector3.UP,i).scaled(Vector3.ONE*size),p))

func _flower() -> void:
	reveal = Node3D.new()
	reveal.hide()
	add_child(reveal)
	var flower := preload("res://scripts/pickups.gd").saffron_mesh()
	var p := at(JUMP+4.4,CENTRE)
	flower.position = Vector3(p.x,HIGH+RISE+.31,p.y)
	flower.scale *= 1.18
	reveal.add_child(flower)
	if props.game.pickups!=null:
		props.game.pickups.dress(flower)
	bloom = {"node":flower,"p":p,"id":ID,"hidden":true,"air_only":true}
	props.game.flowers.append(bloom)

func _physics_process(_dt: float) -> void:
	var g = props.game
	if g.player==null:
		return
	var car = g.in_car
	var p: Vector3 = car.global_position if car!=null else g.player.global_position
	if p.z> -1790 or p.x<290 or p.x>515:
		if reveal.visible:
			reveal.hide()
		if not canopy.visible:
			canopy.show()
		return
	var q := local(Vector2(p.x,p.z))
	# Keep the vehicle in sight under the canopy, also on the return trip.
	var cut: bool = q.x>11.8 and q.x<44 and absf(q.y)<7 and g.cam!=null and g.cam.global_position.y>30.1
	if cut==canopy.visible:
		canopy.visible = not cut
	if bloom.get("gone",false):
		return
	var motor: bool = car==null and g.recadera!=null and g.recadera.on_motorbike()
	if (car==null and not motor) or q.x<40 or q.x>LAND+1 or absf(q.y)>7:
		if reveal.visible:
			reveal.hide()
		return
	if q.x<JUMP and p.y>HIGH-.8:
		reveal.show()
	if not reveal.visible or (q-Vector2(JUMP+4.4,CENTRE)).length_squared()>1.55:
		return
	var flying: bool = (g.recadera.jump.flying and g.recadera.jump.ramp.get("cubiertas","")=="patio") if motor else car.airborne()
	if flying and absf(p.y+.82-(bloom.node.position.y+.93))<1.0:
		g._take_flower(g.flowers.find(bloom))
