extends "res://scripts/atajo_patio.gd"
## El salto del Arroyuelo. One entrance, no return gate: the far wall
## belongs to Palo and retains its full collision and its street furniture.
const Road = preload("res://scripts/zaragoza_alameda.gd")
const Wall = preload("res://scripts/palo_muro.gd")
const FLOWER_SPEED := 12.0
# First straight of Arroyuelo Alto, from the junction with El Palo.
const CROSS := Vector2(-124.9,-218.6)
const ALTO := Vector2(-97.1,-260.3)
const RUN := 5.55
const WIDTH := 3.8
const ID := "salto_arroyuelo"
var lip: Vector2
var axis: Vector2
var top: float
var low: float
var cap: PackedVector2Array
var bloom: Dictionary
var reveal := Node3D.new()
var rider
var entered := false
var took_off := false
var in_flight := false
var fast := false
var elapsed := 0.0

static func levantar(world) -> Node3D:
	var yard_node = load("res://scripts/atajo_arroyuelo.gd").new()
	yard_node.build(world)
	return yard_node

func _lane_def() -> Array:
	var heading := -1.98
	return [(fin_a+fin_b)*.5-Vector2.from_angle(heading)*5.0,heading,
		[[25.8,0.0],[15.62749,-1.0/18.0],[22.31836,1.0/14.5],[20.0,0.0]]]

func _half_at(s: float,_total: float) -> float:
	return 1.77+.93*smoothstep(0.0,11.0,s)-.76*smoothstep(48.0,57.0,s)

func _left_kinds() -> Array:
	return [[17.0,"bloque",3.1,""],[9.0,"viejo",3.7,"ventana_reja"],
		[21.0,"cal",2.08,"puerta_verde"],[99.0,"ladrillo",1.73,""]]

func _right_kinds() -> Array:
	return [[8.0,"cal",2.98,""],[16.0,"ladrillo",3.7,""],
		[10.0,"bloque",2.7,""],[16.0,"viejo",2.15,""],[99.0,"ladrillo",1.73,""]]

func _floors() -> Array:
	return ["suelo_c","suelo_c","suelo_c","suelo_c"]

func build(world) -> void:
	W = world
	name = "AtajoArroyuelo"
	W.add_child(self)
	fin_a = Road.T_SIDE
	fin_b = Road.T
	# The ramp ends inside the corner. Cut the two sides at the lip,
	# then close the triangle against both existing walls.
	var end := Vector2(-125.64,-203.38)
	var lateral := Vector2.from_angle(deg_to_rad(15.0))
	fout_a = end-lateral*4.0
	fout_b = end+lateral*4.0
	_lane()
	axis = path[-2].direction_to(path[-1])
	lip = path[-1]
	for i in 2:
		var side: Array = sides[i]
		# End inside the masonry, including the thickness of the return.
		var leg := Wall.T4 if i==0 else Wall.P8
		var inward := Wall.KC.direction_to(leg).orthogonal()*(1.0 if i==0 else -1.0)
		var inset := inward*Wall.THICK
		var post := _onto_line(side[-1],axis,Wall.KC+inset,leg+inset)
		while (post-side[-1]).dot(axis)<0:
			side.pop_back()
		side.append(post)
	# Longer straight wall panels keep the number of static shapes low.
	for strand: Array in sides:
		var i := 1
		while i<strand.size()-1:
			var a: Vector2 = strand[i-1]
			var b: Vector2 = strand[i+1]
			if a.distance_to(b)<2.9 and Geometry2D.get_closest_point_to_segment(strand[i],a,b).distance_to(strand[i])<.025:
				strand.remove_at(i)
			else:
				i += 1
	_patios()
	home()
	shortcut = Atajo.make(W,"arroyuelo")
	var across := fin_a.direction_to(fin_b)
	var into := Vector2(across.y,-across.x)
	gate_in = shortcut.gate(sides[1][0]+into*.09,sides[0][0]+into*.09,into)
	_gate_frame()
	_store()
	top = MapData.height(Wall.KC)+1.88
	low = MapData.height(lip-axis*RUN)
	_boards()
	home()
	_commit()
	_stock()
	var p := lip+axis*7.7
	var flower := preload("res://scripts/pickups.gd").saffron_mesh()
	flower.position = Vector3(p.x,top+.86,p.y)
	flower.scale *= 1.18
	reveal.hide()
	add_child(reveal)
	reveal.add_child(flower)
	bloom = {"node":flower,"p":p,"id":ID,"hidden":true,"air_only":true}
	W.get_parent().flowers.append(bloom)

func _gate_frame() -> void:
	var w := face(fin_a,fin_b,MapData.height(gate_in.mid))
	for x: float in [0.0,w-.16]:
		box(x,-.24,-.26,.16,3.21,.26,"cal")
		box(x,.02,-.01,.16,.41,.035,"zocalo")
	# Carry the upper grille on the leaves too, so no lintel crosses the
	# chase camera after the gate bursts.
	for j in 2:
		var leaf: Node3D = gate_in.leaves[j]
		var side := 1.0 if j==0 else -1.0
		var span: float = gate_in.half-.04
		var centre := side*span*.5
		var crown := Node3D.new()
		leaf.add_child(crown)
		crown.add_child(Parts.part("box",0x833522,Vector3(centre,2.52,0),Vector3(span,.74,.07)))
		for i in 9:
			var x := side*(i+.5)*span/9.0
			crown.add_child(Parts.part("box",0x9c5a2a,Vector3(x,2.72,0),Vector3(.028,1.13,.098)))
		for y: float in [2.19,2.89,3.28]:
			crown.add_child(Parts.part("box",0x5c2a16,Vector3(centre,y,0),Vector3(span,.062,.105)))
		Parts.merge_under(crown)
	gate_in.shape.shape.size.y = 3.28
	gate_in.shape.position.y += (3.28-Atajo.GATE_H)*.5
	home()

func _store() -> void:
	# Two bays of the dismantled warehouse survive past the loading doors.
	for s in [24.0,28.0,32.0,38.0,42.0,46.0,50.0,54.0]:
		var turn := _at(s)
		var sense := 1.0 if s<35 else -1.0
		var rear: Vector2 = turn[0]-turn[1]*(2.59 if s<47 else 2.26)*sense
		var forward: Vector2 = turn[2]*sense
		face(rear+forward*.71,rear-forward*.71,MapData.height(rear))
		box(0,1.08,-.06,1.42,.8,.09,0x443f39)
		for x: float in [.19,.76]:
			for y: float in [1.18,1.78]:
				bar(Vector3(x,1.48,.05),Vector3(x+.39,y,.05),.13,.14,0xffc45a)
	home()
	var f := _at(11.0)
	var dir: Vector2 = f[2]
	var left: Vector2 = f[1]
	var rust := 0x874732
	var steel := 0x41494b
	for k in 4:
		var p: Vector2 = f[0]+dir*(k*3.65)
		face(p-left*2.7,p+left*2.7,MapData.height(p))
		for sign_x: float in [-1,1]:
			var x := 2.7+sign_x*2.6
			box(x-.08,-.06,-.09,.16,3.98,.18,rust)
			box(x-.13,0,-.15,.26,.38,.3,"bloque_claro")
			bar(Vector3(x,3.08,0),Vector3(x-sign_x*.8,3.9,0),.09,.09,rust)
			bar(Vector3(x+sign_x*.28,3.86,0),Vector3(2.7,4.73,0),.12,.15,steel)
			if k<3:
				var skin := 0x985442 if k!=1 else 0x89887a
				for z in 8:
					if k==2 and sign_x<0 and z<6:
						continue
					var along := z*.455+.22
					bar(Vector3(x+sign_x*.31,3.98,along),Vector3(2.7,4.85,along),.47,.05,skin)
					bar(Vector3(x+sign_x*.31,4.01,along+.2),Vector3(2.7,4.88,along+.2),.04,.05,steel)
		box(-.02,3.82,-.07,5.44,.15,.14,rust)
		box(2.65,3.96,-.05,.1,.76,.1,steel)
		for x: float in [1.32,4.08]:
			bar(Vector3(x,3.94,0),Vector3(2.7,4.57,0),.065,.07,rust)
	for side: int in [-1,1]:
		var p: Vector2 = f[0]+left*side*2.65
		var b := p+dir*11.0
		face(p if side>0 else b,b if side>0 else p,MapData.height(p))
		box(0,2.95,-.03,11,.88,.09,steel)
		for pane in 12:
			box(pane*.9+.1,3.07,.064,.83,.62,.03,0x849498 if pane%5 else 0x35454b)
		box(.36,.03,0,6.42,2.86,.08,0x423931)
		for i in 27:
			box(.45,.1+i*.1,.081,6.24,.088,.034,0x66796e if side<0 else 0x955339)
		for x: float in [.41,3.55,6.68]:
			box(x,.05,.1,.09,2.86,.08,steel)
		box(7.7,.32,.01,2.66,2.34,.08,0x536866)
		for x: float in [7.85,9.1]:
			box(x,1.58,.096,1.0,.91,.032,0x31383e)
			box(x+.48,1.58,.13,.04,.91,.022,steel)
	home()

func _stock() -> void:
	for i in 12:
		var frame := _at(5.5+i*3.65)
		var p: Vector2 = frame[0]+frame[1]*[.35,-1.45,1.45,-.55][i%4]
		var prop := Node3D.new()
		match i%3:
			0:
				for y: float in [.055,.76]:
					prop.add_child(Parts.part("cyl",0x443d36,Vector3(0,y,0),Vector3(.58,.065,.58)))
				prop.add_child(Parts.part("cyl",0xb54c26,Vector3(0,.41,0),Vector3(.55,.78,.55)))
				prop.add_child(Parts.part("cyl",0xf4daac,Vector3(0,.5,0),Vector3(.559,.18,.559)))
			1:
				for x: float in [-.45,0,.45]:
					prop.add_child(Parts.part("box",0x875931,Vector3(x,.08,0),Vector3(.11,.14,.82)))
				for z in 6:
					prop.add_child(Parts.part("box",0xcd965b,Vector3(0,.175,-.36+z*.145),Vector3(1.09,.05,.12)))
			2:
				prop.add_child(Parts.part("box",0xc0935b,Vector3(0,.31,0),Vector3(.78,.62,.68)))
				for x: float in [-.31,.31]:
					prop.add_child(Parts.part("box",0x774a32,Vector3(x,.32,0),Vector3(.07,.65,.71)))
				for y: float in [.08,.55]:
					prop.add_child(Parts.part("box",0xdfb57b,Vector3(0,y,0),Vector3(.81,.09,.72)))
		shortcut.thing(prop,p,.24*i,.55)
	for s in [8,19,29,39]:
		var f := _at(s)
		shortcut.cubo(f[0]+f[1]*1.86,s%2==0)

func _boards() -> void:
	var rise := top-low
	var length := Vector2(RUN,rise).length()
	_xf = Transform3D(Basis(Vector3.UP,atan2(axis.x,axis.y))*Basis(Vector3.RIGHT,-atan2(rise,RUN)),Vector3(lip.x,top,lip.y))
	for j in 11:
		box(-WIDTH*.5+j*WIDTH/11,-.13,-length,WIDTH/11-.012,.13,length,[0xb58758,0xcc9d64,0xd7b67a,0xb18a60][j%4])
	for z: float in [-.15,-length*.5,-length+.2]:
		box(-WIDTH*.5,0,z,WIDTH,.014,.1,0x67696b)
	# Chalk arrows and iron bands over the reclaimed planks.
	for z: float in [-length+.46,-length*.44]:
		for side: int in [-1,1]:
			bar(Vector3(side*1.14,.017,z),Vector3(0,.017,z+.82),.25,.016,0xf6d273)
	var rng := RandomNumberGenerator.new()
	rng.seed = 78331
	for side: int in [-1,1]:
		box(WIDTH*.47*side-.043,-.02,-length,.086,.074,length,0x684431)
		for j in 35:
			var z := rng.randf_range(-length+.24,-.25)
			box(side*(WIDTH*.46+rng.randf_range(-.08,.04)),-.046,z,rng.randf_range(.13,.32),rng.randf_range(.06,.16),.23,[0xbd6340,0x9b8172,0xe1c38f,0x92513a][j%4])
	home()
	# Keep the landing behind the coping, meeting the inner brick faces.
	var edge := axis.orthogonal()*WIDTH*.5
	var a := lip-edge
	var b := lip+edge
	var inner := Wall.KC+(Wall.KC.direction_to(Wall.T4)+Wall.KC.direction_to(Wall.P8)).normalized()*.34
	var toe_a := _onto_line(a,axis,inner,inner+(Wall.P8-Wall.KC))
	var toe_b := _onto_line(b,axis,inner,inner+(Wall.T4-Wall.KC))
	cap = PackedVector2Array([a,b,toe_b,inner,toe_a])
	flat(cap,top,0x927157)

func place_ramp(props) -> void:
	var mid := lip-axis*(RUN*.5)
	var yaw := atan2(axis.x,axis.y)
	var wedge: StaticBody3D = props._wedge(WIDTH,RUN,top-low)
	wedge.transform = Transform3D(Basis(Vector3.UP,yaw),Vector3(mid.x,low,mid.y))
	props.add_child(wedge)
	var pts := PackedVector3Array()
	for q: Vector2 in cap:
		var u: Vector3 = wedge.to_local(Vector3(q.x,top,q.y))
		pts.append(u)
		pts.append(u-Vector3.UP*(top-low))
	var cs := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	shape.points = pts
	cs.shape = shape
	wedge.add_child(cs)
	MapData.decks.append({"o":lip,"poly":cap,"r2":64.0,"top":top})
	props.ramps.append({"p":mid,"h":yaw,"body":wedge,"width":WIDTH,"length":RUN,"height":top-low,"arroyuelo":true})
	MapData.decks.append({"o":mid,"ax":axis,"half":RUN*.5,"wide":WIDTH*.5,"low":low,"top":top,"ramp":RUN,"arroyuelo":true})

func _reset() -> void:
	rider = null
	reveal.hide()
	entered = false
	took_off = false
	in_flight = false
	elapsed = 0.0

func _physics_process(dt: float) -> void:
	var game = W.get_parent()
	if game.player==null:
		return
	var c = game.in_car
	var bike = game.recadera
	var motor: bool = c==null and bike!=null and bike.on_motorbike()
	var vehicle = bike.riding if motor else c
	if rider!=null and (rider!=vehicle or elapsed>40.0):
		_reset()
	if vehicle==null:
		return
	var p: Vector2 = game.player.p if motor else c.p
	if p.distance_squared_to(shortcut.centre)>4900.0:
		if rider!=null:
			_reset()
		return
	var dist := (p-lip).dot(axis)
	var offset := absf((p-lip).cross(axis))
	var v: Vector2 = Vector2(sin(game.player.h),cos(game.player.h))*bike.speed if motor else c.vel
	var entry: Vector2 = p-gate_in.mid
	if gate_in.broken and entry.length_squared()<4.0 and entry.dot(gate_in.n)>.05 and v.dot(gate_in.n)>.5:
		rider = vehicle
		entered = true
		reveal.show()
		elapsed = 0.0
	if rider!=null:
		elapsed += dt
		if entry.dot(gate_in.n)<-1.0:
			_reset()
	if took_off and (dist < -1.0 or dist>55.0 or offset>9.0):
		_reset()
	if not took_off and (offset>WIDTH*.5 or dist < -1.0):
		return
	# A fast motorcycle can move almost a metre per tick at 30 Hz.
	if not took_off and dist>=-.48 and dist<1.1 and v.dot(axis)>1.5:
		if motor:
			if not bike.jump.flying or not bike.jump.ramp.has("arroyuelo"):
				return
			fast = bike.speed>=FLOWER_SPEED
		else:
			if absf(c.global_position.y-top)>.95:
				return
			fast = v.dot(axis)>=FLOWER_SPEED
		rider = vehicle
		took_off = true
		elapsed = 0.0
	if not took_off:
		return
	var air: bool = bike.jump.flying if motor else c.airborne()
	if air:
		in_flight = true
		if reveal.visible and fast and not bloom.get("gone",false) and p.distance_squared_to(bloom.p)<1.25:
			var at: Vector3 = game.player.global_position if motor else c.global_position
			# The visible petals sit above the root (pickups.dress).
			if absf(at.y+.82-(bloom.node.position.y+.93))<.96:
				game._take_flower(game.flowers.find(bloom))
	elif in_flight and dist>8.0:
		# Back wheels can still touch the coping while the front is over
		# the pavement. Wait for the crossing before counting the run.
		if MapData.road_edge_dist(p)<0.0:
			if entered:
				shortcut._found()
			_reset()
		elif dist>13.0:
			_reset()
