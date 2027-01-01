extends "res://scripts/rampa_patio.gd"
## Camino Hondo. The upper wheel tracks run along a compacted earth bank,
## descend to a loading lip and cross the yard above the lower pair of ruts.
const ID := "descenso_hondo"
const LIP := Vector2(410.6,-379.7)
const F := Vector2(-.4472136,.8944272)
const R := Vector2(.8944272,.4472136)
const RUN := 6.4
const RISE := 1.42
const HALF := 3.15
const AIR := 6.75
const TOE := LIP-F*RUN
const LOW := [Vector2(371,-383.4),Vector2(377,-382.1),Vector2(384,-377.6),
	Vector2(390,-373),Vector2(396,-371.3),Vector2(403,-372.3),Vector2(409.5,-372.5),
	Vector2(413.2,-370),Vector2(413.8,-365.2),Vector2(411.4,-359),Vector2(406,-349)]
const LAND := [Vector2(407.2,-372.9),Vector2(405,-368.5),Vector2(402,-362),
	Vector2(401.7,-357),Vector2(403.5,-352.8),Vector2(406,-349)]
const OUT := [Vector2(406,-349),Vector2(408.8,-343),Vector2(409.55,-336.5),Vector2(410.14,-329.2),
	Vector2(410.9,-324.8),Vector2(412.6,-321.4)]
var base_y: float
var high: Array[Vector2] = []
var rng := RandomNumberGenerator.new()

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "DescensoHondo"
	props.add_child(self)
	gates = W.camino_hondo.gates
	rng.seed = 312164
	_mats["firme"] = W._tmat(0xc0a580,"tierra",3.3)
	_mats["grava"] = W._tmat(0xb59b78,"tierra",2.3)
	_mats["surco"] = W._tmat(0xa48a6b,"tierra",2.0)
	_mats["corte"] = W._tmat(0xb38b65,"tierra",2.4)
	home()
	# The working area stops short of the house, the outer walls and the track.
	_yard(PackedVector2Array([Vector2(364.3,-385.5),Vector2(376,-386),Vector2(386,-391),
		Vector2(396,-389),Vector2(408,-386),Vector2(416,-387),Vector2(421,-376),Vector2(409.6,-342),Vector2(412.9,-336),
		Vector2(412,-329),Vector2(408,-328.9),Vector2(394,-352),Vector2(391,-366),
		Vector2(380,-372),Vector2(364.5,-381)]))
	_embankment()
	_tracks([Vector2(358.5,-383.5),Vector2(361,-383.3),Vector2(365,-383.3),Vector2(371,-383.4)],.036)
	_tracks(LOW,.043)
	_tracks(LAND,.064)
	_tracks(OUT.slice(0,4),.043)
	_tracks([Vector2(371,-383.4)]+high,.044)
	_details()
	_commit()
	_air_flower(ID,LIP+F*AIR,base_y+RISE+.29)

# The fields are drawn 18 cm below the driving surface. Let a ragged
# shoulder of loose gravel sink into them instead of leaving a sharp step.
func _yard(ring: PackedVector2Array) -> void:
	_lay_map(ring,.012,"grava")
	var border := PackedVector2Array()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i+1)%ring.size()]
		var count := ceili(a.distance_to(b)/1.2)
		for j in count:
			border.append(a.lerp(b,float(j)/count))
	var last: Vector3
	var toe: Vector3
	for i in border.size()+1:
		var p := border[i%border.size()]
		var n := border[(i-1)%border.size()].direction_to(border[(i+1)%border.size()]).orthogonal()
		var q := p+n*(1.22+.33*sin(p.x*3.1+p.y*.8))
		var a := MapData.at(p,.012)
		var b := MapData.at(q,-.22)
		if i>0:
			quad(last,a,b,toe,"grava",Vector3.UP)
		last = a
		toe = b

func _embankment() -> void:
	# Two tangent curves, then a straight approach. On the outer rim the
	# scraper has left a higher bank. Ease out the camber before the take-off.
	var a := Vector2(375,-384)
	var b := Vector2(394,-405)
	var c := LIP-F*13.5
	base_y = MapData.height(TOE)+.43
	var rows: Array = []
	for i in 14:
		var u := i/14.0
		var p := a.bezier_interpolate(Vector2(382,-387),Vector2(382,-404),b,u)
		var dy := smoothstep(.0,1.0,u)
		rows.append([p,lerpf(15.97,17.26,dy),dy*.115])
	for i in 19:
		var u := i/18.0
		var p := b.bezier_interpolate(b+Vector2(15,-1.25),c-F*12,c,u)
		rows.append([p,17.26-2.27*smoothstep(.04,1.16,u),.115+.068*sin(u*PI)-.115*smoothstep(.52,1,u)])
	rows.append([TOE,base_y,0.0])
	rows.append([LIP,base_y+RISE,0.0])
	rows.append([LIP+F*4.3,0.0,0.0])
	var earth := PackedVector3Array()
	var takeoff := PackedVector3Array()
	var prev := PackedVector3Array()
	for i in rows.size():
		var p: Vector2 = rows[i][0]
		var normal := F.orthogonal()
		if i<rows.size()-4:
			normal = (rows[i+1][0]-rows[maxi(i-1,0)][0]).normalized().orthogonal()
		var row := PackedVector3Array()
		for sign_x: int in [-1,1]:
			var q := p+normal*HALF*sign_x
			var edge := p+normal*sign_x*(HALF+rng.randf_range(2.55,3.55))
			var top := Vector3(q.x,rows[i][1]+sign_x*HALF*rows[i][2],q.y)
			if i==rows.size()-1:
				top = MapData.at(q,-.17)
			var bottom := MapData.at(edge,-.17)
			row.append(bottom if sign_x<0 else top)
			row.append(top if sign_x<0 else bottom)
		if i>0:
			var faces := takeoff if i==rows.size()-2 else earth
			for j in 3:
				var key := "firme" if j==1 else "corte"
				_facet(prev[j],prev[j+1],row[j+1],key,faces)
				_facet(prev[j],row[j+1],row[j],key,faces)
		prev = row
		if i<rows.size()-1:
			high.append(p)
	# Keep both colliders in the same frame so that neighbouring triangles
	# share their exact edge, even on a wheel ray right across the seam.
	var mid := (TOE+LIP)*.5
	var yaw := atan2(F.x,F.y)
	var origin := Vector3(mid.x,base_y,mid.y)
	_collision(earth,origin,yaw)
	var wedge := _collision(takeoff,origin,yaw)
	props.ramps.append({"p":mid,"h":yaw,"width":HALF*2,"length":RUN,"height":RISE,"body":wedge,"hondo":true})

func _tracks(path: Array,lift: float) -> void:
	var prev := PackedVector3Array()
	for i in path.size()-1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i+1]
		var back: Vector2 = path[maxi(i-1,0)]
		var next: Vector2 = path[mini(i+2,path.size()-1)]
		var count := ceili(a.distance_to(b)/1.15)
		for j in count+int(i==path.size()-2):
			var u := float(j)/count
			var p := a.cubic_interpolate(b,back,next,u)
			var right := a.cubic_interpolate(b,back,next,u+.005).direction_to(a.cubic_interpolate(b,back,next,u-.005)).orthogonal()
			var w := rng.randf_range(.13,.25)
			var row := PackedVector3Array()
			var side := rng.randf_range(1.43,1.81)
			for x in [-side,-.83-w,-.83+w,.83-w,.83+w,side]:
				var q: Vector2 = p+right*x
				row.append(Vector3(q.x,MapData.foot(q)+lift,q.y))
			if not prev.is_empty():
				for k in 5:
					quad(prev[k],prev[k+1],row[k+1],row[k],"surco" if k%2 else "firme",Vector3.UP)
			prev = row

func _details() -> void:
	# Two sliding doors on the inside faces. The rails disappear into the
	# shadow of the eaves. Do not put anything on the road-facing gables.
	_bays(Vector2(392.1,-418.87),Vector2(425.94,-406.3),19.2,0x687569)
	_bays(Vector2(420.1,-371.6),Vector2(409.75,-341.75),15.55,0x82766c)
	home()
	# Yellowed piles of crushed block and the coarser fragments left behind.
	for q in [Vector2(376.4,-399),Vector2(378.2,-403.6),Vector2(388.4,-389),
			Vector2(394,-391.2),Vector2(423,-387),Vector2(392.1,-351),Vector2(385,-370)]:
		var foot := MapData.at(q,-.19)
		var size := rng.randf_range(1.38,2.1)
		ball(foot,size,"corte",.69,8,4)
		_hull([foot+Vector3.UP*(size*.63),foot+Vector3.RIGHT*size,foot+Vector3.LEFT*size,
			foot+Vector3.FORWARD*size,foot+Vector3.BACK*size,foot+Vector3.DOWN])
		for i in 16:
			var dir := Vector2.from_angle(rng.randf()*TAU)
			var r := rng.randf_range(.2,1.14)
			var p: Vector2 = q+dir*size*r
			var h := size*.61*sqrt(maxf(0,1.0-r*r))
			ball(MapData.at(p,h-.05),rng.randf_range(.18,.47),[0xad8a66,0xbb9269,0xc0ad8e,0x967456][i%4],.75,5,3)
	# Along the outer rim, old timber sleepers follow the slope in short
	# groups. Isolated stakes mark both sides of the break in the bank.
	for i in range(10,31,2):
		var n := high[i-1].direction_to(high[i+1]).orthogonal()
		var p := high[i]+n*3.23
		var foot := Vector3(p.x,MapData.foot(p)-.14,p.y)
		bar(foot,foot+Vector3.UP*.89,.13,.14,0x725039)
		bar(foot+Vector3.UP*.68,foot+Vector3.UP*.82,.14,.15,0xe2c69a)
		if i<30 and i%6!=0:
			var q := high[i+2]+high[i+1].direction_to(high[i+3]).orthogonal()*3.24
			bar(foot+Vector3.UP*.31,Vector3(q.x,MapData.foot(q)+.15,q.y),.12,.28,0x866347)
	for sign_x in [-1,1]:
		var p: Vector2 = LIP+R*sign_x*3.03-F*.64
		var foot := Vector3(p.x,MapData.foot(p)-.16,p.y)
		for j in 4:
			bar(foot+Vector3.UP*(.27*j),foot+Vector3.UP*(.27*j+.27),.11,.12,0xdfd7bd if j%2 else 0xad4f29)
	for i in range(4,high.size()-1):
		var p := high[i]
		var side := high[i-1].direction_to(high[i+1]).orthogonal()
		for sign_x in [-1,1]:
			for j in 3:
				var pos: Vector2 = p+side*sign_x*rng.randf_range(3.35,6.65)+side.orthogonal()*rng.randf()
				var spot := Vector3(pos.x,MapData.foot(pos)-.045,pos.y)
				ball(spot,rng.randf_range(.10,.34),0x926e50 if j==0 else 0xb59a78,.7,5,3)
				if j==1:
					_grass(spot)
	for i in 38:
		var p := Vector2(382,-373).lerp(Vector2(415,-334),rng.randf())
		if p.x<390 or p.x>412.8:
			_grass(MapData.at(p,-.04))
	for group in [[Vector2(391,-382.8),.12,4],[Vector2(390,-381),-.1,2],
			[Vector2(422,-396),-.24,5],[Vector2(420.2,-396),-.14,3],[Vector2(398.2,-345),.7,3]]:
		_pallets(group[0],group[1],group[2])
	home()

func _bays(a: Vector2,b: Vector2,eave: float,colour: int) -> void:
	var length := face(a,b)
	for j in 2:
		var x := length*(.24+j*.52)
		var h := MapData.height(a.lerp(b,x/length))-.23
		var top := minf(h+3.46,eave-.32)
		box(x-2.53,h,.02,5.06,top-h,.14,0x433d36)
		for i in 2:
			var left := x-2.45+i*2.47
			box(left,h,.155,2.43,top-h-.1,.058,colour)
			for k in 10:
				box(left+.06+k*.25,h,.211,.039,top-h-.1,.038,colour-0x0d0d0d)
			box(left+.89 if i else left+2.18,h+1.04,.26,.055,.35,.04,0xc5c0ae)
		box(x-3.85,top,.08,7.7,.105,.23,0x4c4941)
		box(x-2.62,top+.11,.0,5.24,.07,.45,0x79624e)
		for k in [-1,1]:
			box(x+k*2.63,h,.01,.16,eave-h,.16,0xa6957c)
			box(x+k*2.63,h,.173,.16,.9,.025,0x847465)
			box(x+k*2.63,h+.92,.173,.16,.22,.025,0xc3a053)
	# Drainpipe and a weathered strip of translucent panes.
	box(.45,MapData.height(a)-.1,.05,.13,eave-MapData.height(a)+.11,.12,0x807d72)
	for i in 4:
		var x := length*.5-1.42+i*.73
		box(x,eave-1.21,.02,.72,.68,.09,0x736c58)
		box(x+.05,eave-1.14,.11,.62,.56,.05,0x526476 if i%2 else 0x667484)

func _grass(p: Vector3) -> void:
	for i in 6:
		var dir := Vector2.from_angle(i*2.4)
		var m := Vector3(dir.x,0,dir.y)*rng.randf_range(.16,.29)
		var edge := Vector3(-dir.y,0,dir.x)*.052
		var tip := p+m+Vector3.UP*rng.randf_range(.17,.53)
		tri(p-edge,p+edge,tip,0x827238 if i%2 else 0x999050,Vector3.UP)
		tri(p+edge,p-edge,tip,0xac9852,Vector3.DOWN)

func _pallets(p: Vector2,yaw: float,count: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP,yaw),MapData.at(p))
	for i in count:
		for j in 3:
			box(-.71+j*.64,i*.215,-.57,.14,.15,1.14,0x785034)
		for k in 6:
			box(-.72,i*.215+.15,k*.2-.58,1.44,.065,.17,0xab7950 if (k+i)%3 else 0xc8925a)
	solid(_xf*Vector3(0,count*.11,0),Vector3(1.44,count*.22,1.16),yaw)

func _physics_process(dt: float) -> void:
	var g = props.game
	if g.player==null:
		return
	var car = g.in_car
	var pos: Vector3 = g.player.global_position if car==null else car.global_position
	if not race_open and (pos.x<335 or pos.x>450 or pos.z< -427 or pos.z> -300) and gates[0].angle==0 and gates[1].angle==0:
		reveal.hide()
		return
	var p := Vector2(pos.x,pos.z)
	for gate in gates:
		_swing(gate,p,car,dt)
	_check_air_flower(g,car,pos,p,LIP,F,AIR,"hondo")

func _swing(door: Dictionary,p: Vector2,car,dt: float) -> void:
	var rel: Vector2 = p-door.p
	if not race_open and rel.length_squared()>22*22 and door.angle==0:
		return
	var out := Vector2(door.basis.z.x,door.basis.z.z)
	var along := rel.dot(out)
	var near := race_open or (absf(rel.cross(out))<4.2 and along<4.4 and along> -12)
	if car!=null:
		var v := Vector2(car.linear_velocity.x,car.linear_velocity.z)
		near = near or (absf(v.dot(out))>2 and (rel+v*.83).length_squared()<32)
	if door.angle>0.0 and rel.length_squared()<10*10:
		near = true
	var angle := move_toward(door.angle,PI*.5 if near else 0.0,dt*(3.25 if near else 1.55))
	if angle==door.angle:
		return
	if not near and not get_world_3d().direct_space_state.intersect_shape(door.check,1).is_empty():
		return
	door.angle = angle
	for i in 2:
		door.leaves[i].basis = door.basis*Basis(Vector3.UP,angle if i==0 else -angle)
