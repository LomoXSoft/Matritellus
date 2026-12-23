extends "res://scripts/mobileta.gd"
## Same road rules and lane offsets as the couriers. One machine, even when stolen.
const CRUISE := 10.8
var depot: Vector2
var taken := false
var rider
var _walking_speed := 0.0
var _previous: Vector2
var _motor := AudioStreamPlayer3D.new()

func _init() -> void:
	super()
	paint = 0x426746
	stripe = 0xffe6a9
	title = Loc.t("moto_loli")

func setup() -> void:
	depot = MapData.coop_point(float(MapData.coop.get("gate",114.0))-7.2,6.4)
	add_child(_motor)
	_motor.unit_size = 6.0
	_motor.max_distance = 36.0
	_motor.volume_db = -18.0
	home()

func home() -> void:
	if not taken:
		park(depot)

func spot() -> Vector2:
	return Vector2(position.x,position.z)

func bay(kind: String,g) -> Vector2:
	match kind:
		"patos": return g.world.parque_patos.GATE+Vector2(7.5,2.1)
		"mercao": return Vector2(194.0,482.6)
		"cafe": return g._pavement(g.tiendas_ropa.shifts._table("aldonza","terraza"))
	return depot

func road_path(g,from: Vector2,to: Vector2) -> Array:
	var streets = g.recadera.neighbour
	var first := MapData.nearest_road(from)
	var last := MapData.nearest_road(to)
	if first.is_empty() or last.is_empty():
		return []
	var a = first.seg
	var b = last.seg
	# Both addresses can be mid-block. Use the legal end towards the other address.
	var exits := [a.na,a.nb]
	var entries := [b.na,b.nb]
	if a.a.distance_to(to)>a.b.distance_to(to):
		exits.reverse()
	if b.a.distance_to(from)>b.b.distance_to(from):
		entries.reverse()
	for x in exits:
		var start: int = a.nb if x==a.na else a.na
		if not streets._open(start,x):
			continue
		for y in entries:
			var end: int = b.nb if y==b.na else b.na
			if not streets._open(y,end):
				continue
			var chain := MapData.node_path(x,y,streets._open)
			if chain.size()<2 or chain[1]==start or chain[-2]==end:
				continue
			var pts := [first.p + streets._lane(start,x)]
			for i in chain.size()-1:
				pts.append(MapData.nodes[chain[i]] + streets._lane(chain[i],chain[i+1]))
			var offset: Vector2 = streets._lane(y,end)
			pts.append(MapData.nodes[y]+offset)
			pts.append(last.p+offset)
			pts.append(to)
			return pts
	return []

func depart(n) -> void:
	if taken or rider != null:
		return
	rider = n
	_walking_speed = n.wspeed
	n.wspeed = CRUISE
	_previous = n.p
	stand.hide()
	follow(0.0,false)
	reset_physics_interpolation()

func follow(dt: float,night: bool) -> void:
	if rider == null:
		return
	if rider.state in ["down","fly"]:
		park(spot())
		return
	visible = rider.visible and not rider.away
	var dist := _previous.distance_to(rider.p)
	_previous = rider.p
	if not visible or rider.inner == null:
		_motor.stop()
		return
	if not _motor.playing:
		if _motor.stream == null:
			_motor.stream = Sfx.moped_loop(model)
		_motor.play()
	var speed := minf(CRUISE, dist/maxf(dt,0.001))
	var turn := clampf(angle_difference(rotation.y,rider.h),-0.18,0.18)
	position = Vector3(rider.p.x,MapData.foot(rider.p),rider.p.y)
	basis = Basis(Vector3.UP,rider.h)*Basis(Vector3.BACK,-turn*0.65)
	pose(minf(dist,1.0),1.0,turn)
	seat_rider(rider,speed,dt)
	running(dt,speed/top_speed,night)
	_motor.pitch_scale = 0.86+speed*0.115

func park(at: Vector2) -> void:
	if taken:
		return
	_motor.stop()
	if rider != null:
		rider.wspeed = _walking_speed
		rider.vis.position = Vector3.ZERO
		rider.vis.rotation = Vector3.ZERO
		rider.sync()
		if rider.inner != null:
			rider.anim(false,0.0,0.0,false)
		rider = null
	var street := MapData.nearest_road(at)
	var dir: Vector2 = street.get("u",Vector2.UP)
	transform = Transform3D(Basis(Vector3.UP,atan2(dir.x,dir.y)),MapData.at(at,MapData.foot(at)-MapData.height(at)))
	stand.show()
	pose(0.0,0.0,0.0)
	show()
	reset_physics_interpolation()
