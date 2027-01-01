extends "res://scripts/obra.gd"
## La ruta de la báscula. The frontage and its two gates belong to silos.gd.
## These are real load-bearing surfaces. No launch impulse or steering here.
const S := preload("res://scripts/silos.gd")
const LIP := Vector2(82.36,-1101.3)
const F := Vector2(-0.23337295,0.9723873)
const TOP := 26.66
const END := -1141.0
const STEEL := 0x4b5357
const RUST := 0x8c5637
const EDGE := 0xc99747
var props
var gate: AnimatableBody3D
var slide := 0.0
var race_open := false
var display: Label3D
var reading := 0
const SCALE := Vector2(77.9,-1072.9)
const BEAM := Vector2(.9486833,.31622777)
var along := (S.B_SI-S.A_SI).normalized()
var centre := S.si(130.1,S.MURO_N+.35)
var safety := PhysicsShapeQueryParameters3D.new()

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "RutaBascula"
	props.add_child(self)
	for part in W.silos:
		if part.parte=="campo":
			gate = part.corredera
	var sensor := BoxShape3D.new()
	sensor.size = Vector3(1.6,3.8,16.2)
	safety.shape = sensor
	safety.collision_mask = 2
	safety.transform = Transform3D(Basis(Vector3.UP,atan2(along.x,along.y)),MapData.at(centre+along*4,1.4))
	_mats["soil"] = W._tmat(0xc69d6e,"tierra",2.5)
	_mats["rut"] = W._tmat(0xab8865,"tierra",2.1)
	_mats["grit"] = W._tmat(0xd0b185,"tierra",3.0)
	_mats["plate"] = W._tmat(0x687278,"asphalt",2.4)
	home()
	_tracks()
	_bank()
	_hopper()
	_scale()
	_arch()
	_platform()
	_commit()

func _physics_process(dt: float) -> void:
	var g = props.game
	if g.player==null:
		return
	var pos: Vector3 = g.in_car.global_position if g.in_car!=null else g.player.global_position
	if reading!=0 or (pos.z> -1082 and pos.z< -1065 and pos.x>68 and pos.x<88):
		var q := Vector2(pos.x,pos.z)-SCALE
		var loaded := absf(q.dot(BEAM))<6.85 and absf(q.cross(BEAM))<1.46
		var kg := roundi(g.in_car.mass) if loaded and g.in_car!=null and not g.in_car.airborne() else 0
		if reading!=kg:
			reading = kg
			display.text = "%d kg"%reading
	if not race_open and (pos.z< -1242 or pos.z> -1110 or pos.x<58 or pos.x>165) and slide==0.0:
		return
	var p := Vector2(pos.x,pos.z)
	var delta_p := p-centre
	# Don't open for passing traffic. Allow a run-up from the road and hold
	# the opening while the player is manoeuvring or has left a vehicle in it.
	var approach := absf(delta_p.dot(along))<8 and absf(delta_p.cross(along))<6.6
	if g.in_car!=null:
		var v: Vector3 = g.in_car.linear_velocity
		approach = approach or (absf(Vector2(v.x,v.z).cross(along))>2 and delta_p.length_squared()<22*22 and (delta_p+Vector2(v.x,v.z)*.85).length_squared()<9*9)
	if slide>0 and delta_p.length_squared()<14*14:
		approach = true
	approach = approach or race_open
	var next := move_toward(slide,8.0 if approach else 0.0,(9.0 if approach else 3.5)*dt)
	if next!=slide:
		if next>slide or get_world_3d().direct_space_state.intersect_shape(safety,1).is_empty():
			slide = next
			gate.position = Vector3(along.x,0,along.y)*slide

# Entering from the south needs more lead than leaving it. A vehicle
# dropping from the crown is already past the exit by the time it lands.
static func under_roof(p: Vector2,y: float,yaw: float) -> float:
	var south := cos(yaw)>0
	var low := 1.0-smoothstep(TOP-2.0,TOP-1.0,y)
	var lane := 1.0-smoothstep(3.2,6.6,absf(p.x-82))
	var start := smoothstep(-1188,-1176,p.y)
	var finish := 1.0-smoothstep(END+5,END+9 if south else END+16,p.y)
	return low*lane*start*finish

static func _pt(p: Vector2,y: float) -> Vector3:
	return Vector3(p.x,y,p.y)

# Return the plane to the feet only for solid banks. Over the tunnel, the
# height-aware standing rays in game.car_floor_at select the correct level.
static func _floor(d: Dictionary,p: Vector2) -> float:
	return maxf(MapData.height(p),d.top+(p-d.o).dot(d.grad))

func _surface(a: Vector2,b: Vector2,w: float,ya: float,yb: float,key,bank:=false,jump:=false) -> void:
	var f := a.direction_to(b)
	var n := f.orthogonal()
	var d := a.distance_to(b)
	var o := (a+b)*.5
	var yaw := atan2(f.x,f.y)
	var rise := yb-ya
	var side := n*w*.5
	var poly := PackedVector2Array([a-side,b-side,b+side,a+side])
	var normal := _pt(-f*rise,d).normalized()
	var lt := _pt(a-side,ya)
	var lb := _pt(b-side,yb)
	var rb := _pt(b+side,yb)
	var rt := _pt(a+side,ya)
	quad(lt,lb,rb,rt,key,normal)
	if jump:
		var wedge = props._wedge(w,d,rise)
		wedge.transform = Transform3D(Basis(Vector3.UP,yaw),_pt(o,ya))
		add_child(wedge)
		props.ramps.append({"p":o,"h":yaw,"width":w,"length":d,"height":rise,"body":wedge,"bascula":true})
	else:
		var h := Vector3.DOWN*(.18 if not bank else 2.95)
		_hull([lt,lb,rb,rt,lt+h,lb+h,rb+h,rt+h])
	if bank:
		MapData.decks.append({"o":o,"top":(ya+yb)*.5,"poly":poly,"r2":.25*(w*w+d*d)+.1,"grad":f*rise/d,"pisa":_floor})
	for k: float in [-1,1]:
		var c := k*side
		var m := _pt(k*n,0)
		var x := _pt(a+c,ya)
		var y := _pt(b+c,yb)
		if bank:
			var run := 3.25 if key=="soil" else .05
			var xl := MapData.at(a+c+n*k*run,-.23)
			var yl := MapData.at(b+c+n*k*run,-.23)
			tri(x,y,yl,key,(m+Vector3.UP).normalized())
			tri(x,yl,xl,key,(m+Vector3.UP).normalized())
			if run>1:
				_hull([x,y,yl,xl,x+Vector3.DOWN*3,y+Vector3.DOWN*3])
		else:
			bar(x-Vector3.UP*.1,y-Vector3.UP*.1,.14,.21,STEEL)
		if key!="soil":
			continue
		var offset := k*n*.79
		quad(_pt(a+offset-n*.19,ya+.016),_pt(b+offset-n*.19,yb+.016),_pt(b+offset+n*.19,yb+.016),_pt(a+offset+n*.19,ya+.016),
			"rut",normal)

func _bank() -> void:
	var b := S.HEAD-S.UPHILL*6.10
	var a := b-S.UPHILL*14.6
	var y := MapData.height(a)-.02
	_surface(a,b,6.6,y,26.38,"soil",true)
	_surface(b,S.HEAD,7.35,26.38,26.46,"plate")
	for side: int in [-1,1]:
		var shift := S.UPHILL.orthogonal()*side
		for i in 4:
			var u := .36+i*.16
			var m := a.lerp(b,u)+shift*3.35
			bar(MapData.at(m,0),_pt(m,lerpf(y,26.38,u)+.18),.13,.13,0x806447)
		bar(_pt(b+shift*3.58,26.45),_pt(S.HEAD+shift*3.58,26.53),.14,.16,EDGE)
	# Ribbed joints across the container tops.
	for i in 5:
		var mid := _pt(b+S.UPHILL*(.12+i*1.46),26.41+.02*i)
		var edge := _pt(S.UPHILL.orthogonal()*3.52,0)
		bar(mid-edge,mid+edge,.06,.035,STEEL)

# A rolled sheet shed with vertical feet, steel hoops and open gable ends.
func _arch() -> void:
	var a := -1166.0
	for k: int in [-1,1]:
		var x := 82+k*3.48
		box(x-.1,23.32,a,.2,1.56,END-a,0x41494d)
		solid(Vector3(x,24.08,(END+a)*.5),Vector3(.24,1.6,END-a))
		for j in 9:
			var z := lerpf(a,END-.12,j/8.0)
			box(x-.13,23.4,z,.26,1.5,.12,STEEL)
			box(x-.17,23.58,z,.34,.49,.15,EDGE if j%2==0 else 0x242623)
	for k: int in [-1,1]:
		for i in 6:
			var profile := []
			for j in [i,i+1]:
				var angle: float = j*PI/12
				profile.append(Vector3(82+k*3.48*cos(angle),24.85+1.54*sin(angle),a))
			var d := Vector3.BACK*(END-a)
			var p: Vector3 = profile[0]
			var q: Vector3 = profile[1]
			var n := Vector3(k*cos((i+.5)*PI/12),sin((i+.5)*PI/12),0).normalized()
			quad(p,p+d,q+d,q,0x30363b if i%2 else 0x373d41,n)
			var off := n*.09
			quad(p-off,p+d-off,q+d-off,q-off,0x636a6b,-n)
			_hull([p,p+d,q+d,q,p-off,p+d-off,q+d-off,q-off])
			for j in 9:
				var h := d*(j/8.0)
				bar(p+h-off*.55,q+h-off*.55,.14,.16,0x777878)
	# Straight crown doubles as the run-out. The unassisted drop rejoins
	# the lower lane a little before the fork of the ruts through the grass.
	_surface(S.STAGE,Vector2(82,END),5.65,TOP,TOP,"plate")
	for k: int in [-1,1]:
		var x := 82+k*2.7
		box(x-.07,TOP,-1159,.14,.08,18,0x9d6943)
		for j in 6:
			box(x-.077,TOP+.075,-1158.6+j*3,.154,.02,.71,EDGE)
			box(x-.08,25.64,-1159+j*3,.16,.99,.14,STEEL)
	box(79.2,TOP-.23,END-.1,5.6,.24,.1,STEEL)
	for j in 8:
		var z := -1156.95+2.21*j
		_joint(Vector3(79.35,TOP,z),Vector3(84.65,TOP,z),j)
	for k: float in [-1.76,-.22,1.76]:
		box(82+k,TOP+.012,-1159,.032,.012,17.92,0x484c4a)

# Overlapping steel sheets with dark seams, bolt heads and small repair plates.
func _joint(a: Vector3,b: Vector3,id: int) -> void:
	var lift := Vector3.UP*.029
	bar(a+lift,b+lift,.052,.025,STEEL)
	for t in [.06,.30,.71,.94]:
		cbox(a.lerp(b,t)+lift*1.6,Vector3(.06,.03,.06),0x382f2a)
	if id%3==1:
		var f := a.direction_to(b)
		var d := Vector3.UP.cross(f)
		var start := a.lerp(b,.12 if id%2 else .67)+Vector3.UP*.016+d*.17
		quad(start,start+f*.9,start+f*.9+d*.48,start+d*.48,0x825c43,Vector3.UP)

func _platform() -> void:
	var prev := S.HEAD
	var side := S.UPHILL.orthogonal()
	var width := 3.64
	for j in range(1,10):
		var angle := (1-j/9.0)*PI*.25
		var m := Vector2(cos(angle),sin(angle))
		var p := S.STAGE+(Vector2.RIGHT-m)*S.RADIO
		var w := lerpf(3.64,2.825,j/9.0)
		var ya := 26.46+(j-1)*.2/9
		var yb := 26.46+j*.2/9
		var l := _pt(prev-side*width,ya)
		var r := _pt(prev+side*width,ya)
		var a := _pt(p-m*w,yb)
		var b := _pt(p+m*w,yb)
		var h := Vector3.DOWN*.18
		quad(l,r,b,a,"plate",Vector3.UP)
		quad(l+h,r+h,b+h,a+h,STEEL,Vector3.DOWN)
		_hull([l,r,b,a,l+h,r+h,b+h,a+h])
		bar(l,a,.14,.19,EDGE)
		bar(r,b,.14,.19,RUST)
		bar(a+h,b+h,.16,.15,STEEL)
		_joint(a,b,j)
		for k: int in [-1,1]:
			var x := l if k<0 else r
			var y := a if k<0 else b
			# Angled braces on the outside of the steel frame.
			bar(x-Vector3.UP*.43,y-Vector3.UP*.43,.10,.10,STEEL)
			bar(x-Vector3.UP*.12,y-Vector3.UP*.45,.09,.07,0x76513e)
			if k<0 and j<9:
				var up := Vector3.UP*.64
				bar(x,x+up,.06,.06,RUST)
				bar(x+up,y+up,.068,.07,0xb87e43)
				if j==8:
					bar(y,y+up,.06,.06,RUST)
				_hull([x,x+up,y,y+up,x+_pt(side*.07,0),y+_pt(m*.07,0)])
			if j%2==1 and j<8:
				var foot := p+m*(w-.24)*k
				if absf(foot.x-82)<3.15:
					continue
				var head := _pt(foot,yb-.2)
				bar(MapData.at(foot,-.12),head,.24,.24,STEEL)
				bar(head-Vector3.UP*1.35,head-_pt(m*k*1.05,0),.12,.12,RUST)
				solid(head-Vector3.UP*1.35,Vector3(.26,2.85,.26))
		prev = p
		width = w
		side = m

func _hopper() -> void:
	# Leave the sheet fence intact. The chute on the other side catches a
	# slow vehicle too, without needing a minimum speed, teleport or impulse.
	var a := LIP-F*7.7
	var b := LIP+F*14.1
	var top := MapData.height(LIP)+2.28
	_surface(a,LIP,5.75,MapData.height(a)-.022,top,"soil",true,true)
	_surface(LIP,b,4.78,top-.035,MapData.height(b)-.02,"plate",true)
	for j in 8:
		var u := (j+.35)/8.0
		var centreline := _pt(LIP.lerp(b,u),lerpf(top-.035,MapData.height(b)-.02,u))
		var edge := _pt(F.orthogonal()*2.23,0)
		bar(centreline-edge,centreline+edge,.09,.052,0x55514b if j%3 else 0x80563c)
	for k: int in [-1,1]:
		var edge := F.orthogonal()*2.34*k
		bar(_pt(LIP+edge,top),MapData.at(b+edge,.025),.15,.17,RUST)
		for j in 6:
			var p := LIP.lerp(b,j/6.0)+edge
			var y := lerpf(top,MapData.height(b),j/6.0)
			bar(MapData.at(p,-.04),_pt(p,y),.13,.14,STEEL)
			box(p.x-.08,y+.01,p.y-.08,.16,.10,.16,EDGE)
		edge = F.orthogonal()*2.79*k
		var c := LIP-F*3.6+edge
		bar(MapData.at(c,1.25),_pt(LIP+edge,top+.035),.13,.12,0x85674d)
	var m := _pt(LIP,top)
	var across := _pt(F.orthogonal()*2.9,0)
	bar(m-across,m+across,.21,.08,0x865f3f)

func _tracks() -> void:
	# Two passing tracks through the yard, and the strip of hardstanding.
	_pair([centre,Vector2(128,-1207.5),Vector2(120,-1203.6),Vector2(109,-1198),Vector2(103,-1192),S.HEAD-S.UPHILL*20.7])
	_pair([Vector2(120,-1203.6),Vector2(108,-1199.8),Vector2(96,-1196),Vector2(88,-1191),Vector2(83,-1184),Vector2(82,-1178),Vector2(82,-1142)])
	var path := [Vector2(82,-1143),Vector2(82,-1135),Vector2(83,-1128),Vector2(85.1,-1119),Vector2(85,-1113),LIP-F*7.7]
	# Spread the loose shoulder irregularly down to the actual field (-.18).
	var rng := RandomNumberGenerator.new()
	rng.seed = 5963
	var prev: Array = []
	for i in path.size()-1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i+1]
		for j in 6:
			if j==0 and i>0:
				continue
			var p := a.lerp(b,j*.2)
			var axis := Vector2.RIGHT
			if i==path.size()-2:
				axis = axis.lerp(F.orthogonal(),j*.2)
				p += F*j*.11
			var row := []
			for k: int in [-1,1]:
				var w := k*rng.randf_range(2.85,3.8)
				row.append(MapData.at(p+axis*w,.038))
				row.append(MapData.at(p+axis*(w+k*rng.randf_range(.8,2.1)),-.22))
			if not prev.is_empty():
				for ix in [0,2]:
					quad(prev[ix],row[ix],row[ix+1],prev[ix+1],"soil",Vector3.UP)
				quad(prev[0],prev[2],row[2],row[0],"grit",Vector3.UP)
			prev = row
	path[-1] += F*.31
	_pair(path,.057)

func _pair(path: Array,h:=.058) -> void:
	for k: int in [-1,1]:
		_ribbon(path,k*.78,.36,h,"rut")

func _ribbon(path: Array,off: float,w: float,h: float,key) -> void:
	var a: Vector3
	var b: Vector3
	for i in path.size():
		var p: Vector2 = path[i]
		var side := (path[mini(i+1,path.size()-1)] as Vector2).direction_to(path[maxi(i-1,0)]).orthogonal()
		var c := MapData.at(p+side*(off-w*.5),h)
		var d := MapData.at(p+side*(off+w*.5),h)
		if i>0:
			quad(a,b,d,c,key,Vector3.UP)
		a = c
		b = d

func _scale() -> void:
	# Old inset weighbridge. Leave the existing rail perimeter flush.
	# Small weight repeater on the yard side of the existing gatepost.
	var post := S.si(-13.61,S.CARA+.66)
	_xf = Transform3D(Basis(Vector3.UP,atan2(-BEAM.x,-BEAM.y)),MapData.at(post,0))
	box(-.065,0,-.065,.13,2.19,.13,STEEL)
	box(-.56,1.73,-.125,1.12,.54,.25,0x616668)
	box(-.515,1.79,.125,1.03,.42,.032,0x171f20)
	box(-.605,2.27,-.16,1.21,.055,.52,0x64473b)
	display = _text("0 kg",Vector3(0,2,.178),64,0xa9f682,.0048)
	display.double_sided = false
	display.visibility_range_end = 32
	home()
	solid(MapData.at(post,1.04),Vector3(.16,2.12,.16))
	var a := Vector2(70.85,-1075.25)
	var b := Vector2(84.95,-1070.55)
	var side := a.direction_to(b).orthogonal()
	for k: int in [-1,1]:
		for i in 12:
			var p := a.lerp(b,(i+.08)/12.0)+side*(1.28*k)
			var q := a.lerp(b,(i+.88)/12.0)+side*(1.28*k)
			bar(MapData.at(p,.056),MapData.at(q,.056),.13,.017,EDGE if i%2 else STEEL)
	for j in 5:
		var p := a.lerp(b,(j+1)/6.0)
		bar(MapData.at(p-side*1.17,.052),MapData.at(p+side*1.17,.052),.046,.012,0x776b5e)
