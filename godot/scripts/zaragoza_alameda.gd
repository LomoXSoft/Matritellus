extends RefCounted
## Zaragoza from Toledo to the Alameda. Street View, November 2024.
## All the detail belongs to the house meshes, including the two rear
## elevations of Calle Real. No separate physics bodies or process callbacks.
const Trim = preload("res://scripts/calle_palma.gd")
const Street = preload("res://scripts/zaragoza_toledo.gd")
const HOUSES := ["toledo_2","zaragoza_9","zaragoza_32","real_43","real_45","zaragoza_11","zaragoza_44"]
const FRONTS := ["zaragoza_9","zaragoza_11","zaragoza_44"]
const IRON := 0x332c28
const BRONZE := 0x624a35

# Use the actual party walls for the strips. Two of the nominal elevations
# stop short, and the automatic pavement disappears on the narrow carriageway.
const T := Vector2(-97.22,-146.18)
const WEST := Vector2(-92.30,-159.85)
const PALO := Vector2(-87.09,-174.38)
const A := Vector2(-60.95,-227.11)
const B := Vector2(-69.12,-207.03)
const C := Vector2(-72.5,-198.48)
const D := Vector2(-78.1,-184.3)
# The two road edges meet 2.92 m out from the recessed wall.
const TIP := Vector2(-82.22,-171.74)
const SHOP_SIDE := Vector2(-79.81,-169.29)
const BEND := Vector2(-82.6,-168.6)
const EAST := Vector2(-80.21,-178.6)
const YARD := Vector2(-75.97,-207.88)
const END := Vector2(-67.8,-227.42)
const T_SIDE := Vector2(-101.24,-145.96)
const A_SIDE := Vector2(-47.17,-217.01)
const ROWS := {
	"toledo_2":[T,WEST,.78,.76],
	"zaragoza_9":[WEST,PALO,.76,.81],
	"zaragoza_11":[YARD,END,1.12,.84],
	"zaragoza_44":[A,B,.83,.76],
	"real_45":[B,C,.76,.75],
	"real_43":[C,D,.75,.81],
	"east":[D,EAST,.81,.76],
	"bend":[BEND,Vector2(-88.17,-152.89),.81,.79]
}

# Toledo's covered front and the street wall remain. The red gate used
# to close a single collision polygon spanning both sides of the yard.
static func open_yard(data) -> void:
	for i in data.outlines.size():
		var ring: PackedVector2Array = data.outlines[i]
		if ring.size()!=24 or ring[2].distance_to(T_SIDE)>.12 or ring[3].distance_to(T)>.12:
			continue
		var west := ring.slice(0,3)
		west.append_array(ring.slice(12,16))
		west.append_array(ring.slice(18))
		data.outlines[i] = west
		data.outlines.append(ring.slice(3,12))
		break
	for house: Dictionary in data.houses:
		if house.id=="toledo_2":
			var pc: Dictionary = house.pieces[0]
			pc.ring = pc.ring.slice(0,14)+pc.ring.slice(-2)
			pc.edges = pc.edges.slice(0,6)+[pc.edges[9],pc.edges[11]]
			break
	# Remove the three walls and roof of the prefab shed, keeping the
	# parallel foundation heights in step with the remaining wall runs.
	var row: Array = data.walls[4]
	for j in range(0,row.size()-20,7):
		if Vector2(row[j],row[j+1]).distance_to(Vector2(-118.74,-176.88))<.01 and is_equal_approx(row[j+2],-109.56):
			data.walls[4] = row.slice(0,j)+row.slice(j+21)
			var bases: Array = data.wall_y[4]
			var k := j / 7
			data.wall_y[4] = bases.slice(0,k)+bases.slice(k+3)
			break
	for roof: Array in data.roofs_flat:
		if roof.size()==10 and Vector2(roof[2],roof[3]).distance_to(Vector2(-118.74,-176.88))<.01:
			data.roofs_flat.erase(roof)
			break

static func _normal(id: String) -> Vector2:
	if id in ["zaragoza_9","toledo_2"]:
		return (T-PALO).normalized().orthogonal()
	if id == "bend":
		return (BEND-Vector2(-101.59,-115.15)).normalized().orthogonal()
	if id == "zaragoza_11":
		return (YARD-END).normalized().orthogonal()
	return (A-D).normalized().orthogonal()

static func front(c) -> void:
	Street.ribbon(c,ROWS[c.id],_normal(c.id))

static func _return(c,side: Vector2,depth: float) -> void:
	var row: Array = ROWS[c.id]
	var turn: Vector2 = row[0]
	var n := (side-turn).normalized().orthogonal()
	Street.ribbon(c,[side,turn,depth,depth],n)
	var u := n*depth
	var v := _normal(c.id)*float(row[2])
	Street._join(c,turn,PackedVector2Array([side+u,turn+u,turn+v,row[1]+v]))


# The old corner mesh resumes at the first full stretch of kerb on Palo.
# Fan the paving out to it, keeping a narrow bevel for turning traffic.
static func _elbow(c,corner: Vector2,offset: Vector2,along: Vector2,stop: float,width: float) -> void:
	var n := -along.orthogonal()
	var end := corner+along*stop
	var rim := corner+offset
	var bend := corner+n*(1.54 if corner==PALO else .74)
	var outer := end+n*width
	var a := rim-offset.normalized()*Street.LIP
	var b := bend-n*Street.LIP
	var d := outer-n*.20
	c._acera_tool()
	c.tri(Street._floor(c,corner,.03),Street._floor(c,a,.03),Street._floor(c,b,.03),"acera",Vector3.UP)
	c.quad(Street._floor(c,corner,.03),Street._floor(c,b,.03),Street._floor(c,d,.03),Street._floor(c,end,.03),"acera",Vector3.UP)
	Street._rim(c,a,b,rim,bend)
	Street._rim(c,b,d,bend,outer)

static func _shop_corner(c) -> void:
	var a := SHOP_SIDE
	var b := Vector2(-81.42,-168.58)
	var n := (a-BEND).normalized().orthogonal()
	var normal := _normal("bend")
	var left := a+n*.66
	var right := BEND+normal*.81
	var l := left-n*Street.LIP
	var r := right-normal*Street.LIP
	var m := TIP+TIP.direction_to(b)*.36
	for v in [[a,b,m,l],[b,BEND,r,m]]:
		c.quad(Street._floor(c,v[0],.03),Street._floor(c,v[1],.03),Street._floor(c,v[2],.03),Street._floor(c,v[3],.03),"acera",Vector3.UP)
	Street._rim(c,l,m,left,TIP)
	Street._rim(c,m,r,TIP,right)

static func paint(z) -> void:
	z.avoid_wall(SHOP_SIDE+(SHOP_SIDE-BEND).normalized().orthogonal()*.66,TIP)
	z.avoid_wall(TIP,BEND+_normal("bend")*.81)
	for id: String in ROWS:
		var row: Array = ROWS[id]
		var n := _normal(id)
		z.avoid_wall(row[0]+n*row[2],row[1]+n*row[3])
	for pair in [[T_SIDE,T,.77],[A_SIDE,A,.82]]:
		var v: Vector2 = (pair[0]-pair[1]).normalized().orthogonal()*pair[2]
		z.avoid_wall(pair[0]+v,pair[1]+v)

static func finish(c) -> void:
	var w: float = c.length
	match c.id:
		"toledo_2":
			front(c)
			_return(c,T_SIDE,.77)
			var span := Street._turn(c,T,WEST)
			_wire(c,span,2.65)
			c.box(0,2.95,-.14,span,.13,.29,0x927057)
			for i in 6:
				c.box(i*span/6,.438,.005,span/6-.02,.026,.057,0xcfc3ab)
			# The short return now belongs to the breakaway gate in atajo_arroyuelo.
		"zaragoza_32":
			# Public walk outside the greengrocer. Keep the shop, its sill
			# and all its interactions on their original plot.
			Street.ribbon(c,ROWS.bend,_normal("bend"))
			_shop_corner(c)
			Trim._service(c,w)
			Trim._meter(c,.23,1.58)
			c.box(0,3.08,.005,w,.047,.045,0xf6ebd8)
			for x in [.095,.308,.508]:
				c.box(x*w-.7,.786,.015,1.4,.065,.132,0xc5b297)
			for x in [.707,.89]:
				c.box(x*w-.68,2.49,.004,1.36,.1,.13,BRONZE)
			_pipe(c,.11,6.42)
		"zaragoza_9":
			# Half a metre of return behind the fly of the upper storey.
			c.box(-.5,-.35,-.28,.5,3.4,.28,0xcdae82)
			c.box(-.5,-.35,0,.5,1.17,.035,c._mat("stone"))
			c.box(-.5,3.05,-.28,.5,3.35,.65,c._mat("brick"))
			c.box(-.5,2.84,.01,w+.5,.18,.39,0xc49b75)
			Trim._meter(c,w*.373,1.48)
			_elbow(c,PALO,_normal(c.id)*.81,PALO.direction_to(Vector2(-92.03,-178.09)),1.10,1.773)
			_terrace(c,w)
		"real_43","real_45":
			front(c)
			if c.id == "real_43":
				Street.ribbon(c,ROWS.east,_normal(c.id))
				_elbow(c,EAST,_normal(c.id)*.76,EAST.direction_to(Vector2(-67.21,-166.22)),3.0,.573)
			var row: Array = ROWS[c.id]
			var span := Street._turn(c,row[0],row[1])
			_wire(c,span,1.39)
			_pipe(c,.09,6.4)
			if c.id == "real_43":
				c.box(0,1.54,0,span,.11,.14,0xd7bd99)
				for i in 7:
					c.box(span*.69-1.21+i*.4,.65,.028,.03,.37,.045,IRON)
			else:
				_ribs(c,span*.727,2.75,-1.93,.79,0x545353)
				c.box(span*.727-1.37,.51,-.153,2.74,.045,.03,0x4a4240)
				Trim._meter(c,span*.535,-.48)
				for x in [.266,.716]:
					c.box(span*x-.67,2.27,.005,1.34,.058,.114,0xb4846e)
		"zaragoza_11":
			_old_wall(c,w)
		"zaragoza_44":
			_return(c,A_SIDE,.82)
			_shed(c,w)
	c._xf = Transform3D.IDENTITY

static func _ribs(c,x: float,w: float,low: float,high: float,key: int) -> void:
	# Set the corrugation on the sheet itself, 18 cm behind the reveal.
	var n := roundi(w/.16)
	for i in range(1,n):
		var at := x-w*.5+w*i/n
		c._bar(Vector2(at,low),Vector2(at,high),-.157,.022,key)

static func _wire(c,w: float,y: float,start := 0.0) -> void:
	var n := ceili((w-start)/4.2)
	for i in n:
		var a := start+(w-start)*i/n
		var b := start+(w-start)*(i+1)/n
		var m := Vector2((a+b)*.5,y-.1)
		c._bar(Vector2(a,y),m,.096,.027,IRON)
		c._bar(m,Vector2(b,y),.096,.027,IRON)
		c.box(a,y-.075,.005,.047,.104,.104,0x63554a)

static func _pipe(c,x: float,y: float) -> void:
	var floor_y: float = c._ground(x,.1,.04).y
	c.box(x,floor_y,.04,.074,y-floor_y,.075,0x705349)
	for dy in [.48,2.54,4.62]:
		c.box(x-.015,floor_y+dy,.012,.104,.042,.122,0x453b35)

# Two leaves of the same slab meet at the mitre. The inner corner is obtuse.
static func _terrace(c,w: float) -> void:
	var turn := Vector2(-92.03,-178.09)
	var dir: Vector2 = c._local(turn)-Vector2(w,0)
	var over := .94
	var extra := over*(dir.length()-dir.x)/absf(dir.y)
	for side in [false,true]:
		if side:
			Street._turn(c,PALO,turn)
		var left := -extra if side else w-4.91
		var right := 3.04 if side else w+extra
		var x := 0.0 if side else left
		var end := right if side else w
		var u := Vector3(x,3.07,0)
		var v := Vector3(end,3.07,0)
		var r := Vector3(right,3.07,over)
		var l := Vector3(left,3.07,over)
		var drop := Vector3.DOWN*.32
		c.quad(u,v,r,l,0xb39373,Vector3.UP)
		c.quad(l+drop,r+drop,v+drop,u+drop,0xdfc396,Vector3.DOWN)
		c.quad(l,r,r+drop,l+drop,c._mat("brick"),Vector3.BACK)
		c.box(left,3.02,over-.046,right-left,.06,.085,0xe3c6a2)
		for y in [3.16,3.69,3.82]:
			c.box(left,y,over-.03,right-left,.031,.034,IRON)
		var count := ceili((right-left)/.143)
		for j in count+1:
			c.box(lerpf(left,right,float(j)/count),3.07,over-.019,.023,.765,.026,IRON)
		var stop := right if side else left
		c.box(stop,2.73,-.04,.105,3.69,over+.094,c._mat("brick"))
		c.box(left,6.29,-.04,right-left,.15,over+.16,0xdfc299)
		c.box(left,6.44,over+.04,right-left,.092,.11,0x985434)

static func _old_wall(c,w: float) -> void:
	var x := w*.888
	_ribs(c,x,3.57,-.06,2.54,0xada99c)
	c.box(x-1.8,2.542,-.147,3.6,.47,.03,0x322d29)
	for j in 23:
		c.box(x-1.76+j*.16,2.54,-.111,.028,.48,.034,0xbcb8b1)
	c.box(x-.04,-.08,-.126,.08,3.1,.05,0xb5b0a7)
	c.box(x-.145,1.04,-.074,.098,.033,.055,IRON)
	for a in [3.14,8.52,13.43]:
		c.box(a,2.71,.003,.43,.18,.026,0x786855)
		for j in 4:
			c.box(a,2.71+.05*j,.031,.43,.023,.02,0xc3b9a2)
		c.box(a+.21,2.71,.031,.018,.18,.025,0xd4cab5)
	c.box(.08,.0,.003,.15,3.6,.063,0xa69a87)
	c.box(0,3.5,.008,w,.098,.115,0x877661)
	for i in 12:
		var x0 := 1.397*i
		var y := .59+.062*sin(i*2.7)
		c.box(x0,-.41,.006,1.395,y,.012,c._mat(0xb7a58d))

static func _shed(c,w: float) -> void:
	# Two bays, a high pitched roof at Alameda and a lower corrugated one.
	var e: float = c.top+.083
	var left := Vector3(0,e,.065)
	var right := Vector3(13.52,e,.065)
	var ridge := Vector3(6.76,6.0,.065)
	var back := Vector3(0,0,-13.1)
	var far := Vector3(3.43,e,back.z+.065)
	var peak := ridge+back
	c.tri(left,right,ridge,c._mat(0xb6a894),Vector3.BACK)
	c.tri(far,peak,right+back,c._mat(0xb3a38c),Vector3.FORWARD)
	c.quad(left,ridge,peak,far,"uralita",Vector3(-.25,1,0).normalized(),[Vector2.ZERO,Vector2(0,4.23),Vector2(8.19,4.23),Vector2(8.19,2.14)])
	c.quad(ridge,right,right+back,peak,"uralita",Vector3(.25,1,0).normalized(),[Vector2(0,4.23),Vector2.ZERO,Vector2(8.19,0),Vector2(8.19,4.23)])
	for p: Vector3 in [left,right]:
		c._bar(Vector2(p.x,p.y),Vector2(ridge.x,ridge.y),.08,.088,0x796a59)
	c.quad(Vector3(13.52,e,.16),Vector3(w,e,.16),Vector3(w,e,-6.02),Vector3(13.52,e,-6.02),
		"uralita",Vector3.UP,[Vector2.ZERO,Vector2(5.13,0),Vector2(5.13,3.86),Vector2(0,3.86)])
	for j in 41:
		c.box(13.54+j*.202,e,.05,.064,.08,.15,0x8c877f)
	_ribs(c,w*.126,3.42,-.68,2.74,0x898581)
	c.box(w*.126-1.87,2.87,.002,3.74,.178,.117,0x9e8d77)
	for px in [.294,.477,.805]:
		var width := 1.77 if px>.6 else 1.25
		var y := 2.38 if px>.6 else 2.86
		c.box(px*w-width*.5-.06,y-.09,.011,width+.12,.083,.101,0xb29b7a)
	# The wire runs over the lintel before dropping between the gate and the first window.
	c._bar(Vector2(.01,3.24),Vector2(4.88,3.14),.125,.03,IRON)
	c._bar(Vector2(4.88,3.14),Vector2(4.92,2.08),.125,.03,IRON)
	_wire(c,w,2.08,4.92)
	_pipe(c,13.53,e)
	Trim._meter(c,.44,1.7)
	Street._turn(c,A_SIDE,A)
	var path := [Vector2(7.82,4.16),Vector2(7.74,3.66),Vector2(7.92,3.28),Vector2(7.81,2.83),Vector2(8.04,2.42),Vector2(8.09,1.52),Vector2(8.36,.98),Vector2(8.29,.49)]
	for j in path.size()-1:
		c._bar(path[j],path[j+1],.012,.025,0x766452)
	_wire(c,A_SIDE.distance_to(A),2.77)
