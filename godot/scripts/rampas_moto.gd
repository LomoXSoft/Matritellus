extends RefCounted
## Everything added for a run is owned here, including the entries in the
## minimap and in traffic's obstacle list. Never clear another event's ramp.
const Parts = preload("res://scripts/parts.gd")
const Oil = preload("res://scripts/aceite_saltos.gd")
var rows: Array = []
var hitch
var parked := []
var corner := []

# At the lap line the kerbside furniture cuts across the turn into
# Travesía de Alemania. Reserve just this patch for the two-lap final.
func clear_corner(props) -> void:
	var turn := Vector2(54,-239)
	var cell: Vector2i = props._key(turn)
	for i in range(-1,2):
		for j in range(-1,2):
			var items: Array = props._grid.get(cell+Vector2i(i,j),[])
			for body in items.duplicate():
				if body.get_meta("kind")=="valla" and body.freeze and body.visible and body.collision_layer==16 and props._reach(body,turn)<2.5:
					corner.append(body)
					items.erase(body)
					body.hide()
					body.collision_layer = 0

func setup(g, edition: int, start: Vector2, reverse_straight := false) -> void:
	# The far side of the first jump is the actual Clavel yard. The high
	# lip is just short of the avenue. Keep the opposite lane open.
	var props = g.props
	_build(props, Vector2(81.0,-219.85), Vector2(1,0.12), "pallets", 2.55)
	rows.append(props.ramps.back())
	var f := Vector2(-40.5,-9.4).normalized()
	if reverse_straight:
		f = -f
	var at := Vector2(123.0,-161.18) + Vector2(f.y,-f.x) * 1.55
	if edition % 3 == 0:
		props._skip(at, atan2(f.x,f.y))
	else:
		_build(props, at, f, "carrier" if edition % 3 == 1 else "earth", 2.12 if edition % 3 == 1 else 1.65)
	rows.append(props.ramps.back())
	f = Vector2(-4.4,-39.8).normalized()
	at = Vector2(84.1,-265.0) + Vector2(f.y,-f.x) * 1.55
	var tractor := edition % 2 == 1
	var body = props._trailer(at, atan2(f.x,f.y), Oil.TIPPED if tractor else 1.5)
	rows.append(props.ramps.back())
	# As in Xandro's closed courses, restore each parked car's original
	# collision layer and visibility. Moving traffic still uses the streets.
	for car in g.cars:
		if not is_instance_valid(car) or not car.visible or car.running or not at_rest(car) or car.has_meta("keep"):
			continue
		for row in rows:
			if car.p.distance_squared_to(start) < 36.0 or g._near_jump(car.p,row.p,row.h):
				parked.append([car,car.collision_layer])
				car.hide()
				car.collision_layer = 0
				break
	if tractor:
		hitch = Oil.new()
		hitch.setup(g)
		hitch._hitch_tractor(body, at, f, 0)
	g.traffic._still_t = 0

## a parked car, asleep or not: those within some 65 m of you are kept awake (game.gd _doze_cars), and one by the start
## was left in the rival's way (23 Dec 2026)
func at_rest(car) -> bool:
	return car.is_freeze_enabled() or car.vel.length_squared() < 0.05

func clear(g) -> void:
	for body in corner:
		if is_instance_valid(body):
			g.props._cell_add(g.props._grid,body.get_meta("p"),body)
			body.collision_layer = 16
			body.show()
	corner.clear()
	if hitch:
		hitch.clear()
		hitch = null
	for row in rows:
		g.props.ramps.erase(row)
		if is_instance_valid(row.body):
			row.body.hide()
			row.body.collision_layer = 0
			row.body.queue_free()
	rows.clear()
	for pair in parked:
		if is_instance_valid(pair[0]):
			pair[0].collision_layer = pair[1]
			pair[0].show()
	parked.clear()
	g.traffic._still_t = 0

func _box(parent: Node3D, colour: int, centre: Vector3, size: Vector3) -> void:
	parent.add_child(Parts.part("box",colour,centre,size))

func _build(props, at: Vector2, f: Vector2, kind: String, height: float) -> void:
	var w := 2.45
	var length := 8.0
	var run := Vector2(length,height).length()
	var body: StaticBody3D = props._wedge(w,length,height)
	var model := Node3D.new()
	body.add_child(model)
	var slope := Node3D.new()
	model.add_child(slope)
	slope.position.y = height * 0.5
	slope.rotation.x = -atan2(height,length)
	if kind == "pallets":
		# Two courses of runners and exposed blocks below the timber deck.
		for i in 6:
			var z := -2.0 + i * 1.08
			var levels := floori(((z+3.46)*height/length-0.09)/0.31)
			for j in levels:
				var y := 0.31 * j
				var wood := [0xa86537,0xbb8254,0x966438][(i+j)%3] as int
				for dy in [0.035,0.275]:
					_box(model,wood,Vector3(0,y+dy,z),Vector3(w-0.08,0.065,1.04))
				for side in [-1,0,1]:
					_box(model,0x895531,Vector3(side*1.04,y+0.155,z),Vector3(0.18,0.18,0.94))
		for i in 8:
			_box(slope,0xe6b473 if i%3 else 0xd49b5c,Vector3((i-3.5)*w/8,-0.05,0),Vector3(w/8-0.012,0.1,run))
		for z in [-3.6,-1.2,1.2,3.6]:
			_box(slope,0x6a5750,Vector3(0,0.005,z),Vector3(w,0.012,0.052))
	else:
		_box(slope,0x7d8992,Vector3(0,-0.055,0),Vector3(w,0.11,run))
		for i in 28:
			_box(slope,0xbcc7cc,Vector3(0,0.009,(i-13.5)*run/28),Vector3(w-0.12,0.02,0.056))
		if kind == "carrier":
			_cab(model,body)
		else:
			for i in 13:
				var z := -3.2+i*0.565
				var h := (z+4.0)*height/length
				_box(model,0xbb7741,Vector3(0,h*0.38,z),Vector3(w-0.05,h*0.76,0.58))
				for side in [-1,1]:
					model.add_child(Parts.part("cone",0xcd9254 if i%2 else 0xd9a665,Vector3(side*1.05,h*0.36,z),Vector3(0.52,h*0.74,0.94)))
	for side in [-1,1]:
		_box(slope,0x413b32,Vector3(side*w*0.49,0.015,0),Vector3(0.08,0.10,run))
		for i in 7:
			_box(slope,0xf6aa33,Vector3(side*w*0.49,0.02,i*1.2-3.6),Vector3(0.09,0.11,0.54))
	Parts.merge_under(model)
	props._place_wedge(body, at, atan2(f.x,f.y), w, length, height)

func _cab(model: Node3D, body: StaticBody3D) -> void:
	_box(model,0x343b43,Vector3(0,0.5,2.1),Vector3(1.95,0.26,7.85))
	_box(model,0xb73026,Vector3(0,1.15,5.08),Vector3(2.28,1.57,1.92))
	_box(model,0x374957,Vector3(0,1.62,5.18),Vector3(2.31,0.66,1.79))
	_box(model,0xe8e6d9,Vector3(0,2.01,5.08),Vector3(2.32,0.16,1.99))
	_box(model,0x252731,Vector3(0,0.77,6.06),Vector3(1.2,0.4,0.09))
	for side in [-1,1]:
		_box(model,0xffe6aa,Vector3(side*0.84,0.79,6.06),Vector3(0.36,0.22,0.11))
		_box(model,0xb73026,Vector3(side*1.10,1.22,2.4),Vector3(0.1,1.23,0.18))
		_box(model,0x29303a,Vector3(side*1.23,1.7,5.57),Vector3(0.18,0.29,0.15))
		_box(model,0xffdb53,Vector3(side*1.15,0.87,5.62),Vector3(0.05,0.12,0.22))
		for z in [-0.5,0.55,5.1]:
			for rim in [false,true]:
				var wheel := Parts.part("cyl",0xbbc5c6 if rim else 0x292831,Vector3((1.17 if rim else 1.03)*side,0.45,z),Vector3(0.235,0.05,0.235) if rim else Vector3(0.45,0.29,0.45))
				wheel.rotation.z = PI*0.5
				model.add_child(wheel)
			var cap := Parts.part("cyl",0x555b62,Vector3(1.2*side,0.45,z),Vector3(0.10,0.035,0.10))
			cap.rotation.z = PI*0.5
			model.add_child(cap)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.3,2.1,2.0)
	cs.position = Vector3(0,1.05,5.0)
	cs.shape = box
	# The cab stays solid when the wedge is exempted during takeoff.
	var cab := StaticBody3D.new()
	cab.collision_mask = 0
	cab.add_child(cs)
	body.add_child(cab)
