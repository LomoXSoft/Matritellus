extends RefCounted
## Jonathan steers the blue Rula. Only he uses this list of bends. The
## player and the race judge know only the ordered checkpoints.
const Cup = preload("res://scripts/copa_mototruca.gd")
const Rula = preload("res://scripts/rula.gd")
const Fleet = preload("res://scripts/recados.gd")
const Jump = preload("res://scripts/salto_moto.gd")
const Hondo = preload("res://scripts/descenso_hondo.gd")
enum Line { PALLETS, GATE, STREET, BANK, TRAILERS }
var G
var pilot
var riding: Rula
var jump := Jump.new()
var speed := 0.0
var slope := 0.0
var lean := 0.0
var steer := 0.0
var p: Vector2:
	get: return pilot.p
var linear_velocity: Vector3:
	get: return Vector3(sin(pilot.h),0,cos(pilot.h))*speed
var line: int
var index := 0
var path := PackedVector2Array()
var bend := 1
var mistake := false
var slipped := false
var jumped := false
var retired := false
var _hold := 0.0
var _reaction := 0.22
var _cruise := 12.6
var _engine: AudioStreamPlayer3D
var _stuck := 0.0
var _home := {}
var _bike: Rula
var _closed := {}
var _prior := {}
var _slow_at := -1
var _gate_exit := -1
var _fork := -1
var _launch := -1
var _merge := -1

func setup(game, course, choice: int, error: bool) -> void:
	G = game
	line = choice
	mistake = error
	if course.stage==Cup.SPRINT:
		_cruise = 10.1
	elif course.stage==Cup.REVERSE:
		_cruise = 11.4
	elif course.stage==Cup.FINAL:
		_cruise = 11.9
	pilot = G.named.jonathan
	_home = {"at":pilot.global_transform,"h":pilot.h,"y":pilot.y,"vis":pilot.vis.transform,
		"away":pilot.away,"shown":pilot.visible,"mask":pilot.collision_mask,"neck":pilot.neck.transform,
		"hand":pilot._handheld != null and pilot._handheld.visible,"velocity":pilot.velocity}
	# Keep his real schedule and place in the group. The normal NPC tick
	# already yields to the owner of an away character.
	pilot.away = true
	pilot.show()
	pilot.y = 0.0
	pilot.collision_mask = G.ON_FOOT_MASK
	pilot.neck.rotation = Vector3.ZERO
	riding = Rula.new(Rula.Livery.BLUE_06,course.stage>=0)
	_bike = riding
	Fleet.build_ride(G.recadera,riding,false)
	riding.stand.hide()
	_engine = AudioStreamPlayer3D.new()
	_engine.max_distance = 36.0
	_engine.unit_size = 5.0
	_engine.volume_db = -20.0
	_engine.stream = Sfx.moped_loop(riding.model)
	riding.add_child(_engine)
	_engine.play()
	pilot.h = G.player.h
	pilot.p = course.origin + Vector2(cos(pilot.h),-sin(pilot.h))*1.65
	_plan(course)
	_reserve(course)
	if course.stage==Cup.HONDO:
		_exit_lane()
	_pose()
	pilot.reset_physics_interpolation()
	riding.reset_physics_interpolation()

func _pose() -> void:
	pilot.sync()
	pilot.anim(false,0.0,0,false)
	_free_hands()
	riding.global_position = pilot.global_position + Vector3.UP*pilot.vis.position.y
	riding.rotation = Vector3(0,pilot.h,0)
	riding.pose(0.0,0.0,0.0)
	riding.seat_rider(pilot,0.0)

# Generic youth animation chooses a handheld every frame. The riding
# pose takes over both hands after animation, even on the starting grid.
func _free_hands() -> void:
	if pilot._handheld:
		pilot._handheld.hide()

func _plan(course) -> void:
	path.append(p)
	if course.stage==Cup.HONDO:
		_descent()
		return
	if course.stage==Cup.REVERSE:
		path.append_array(PackedVector2Array([Vector2(115,-164.6),Vector2(126,-162.1),Vector2(136.7,-158),
			course.POINTS[1],Vector2(178.2,-217.5),course.POINTS[0],Vector2(134.1,-232.1),Cup.CROSS]))
		_north(course)
		return
	path.append(Vector2(54.1,-235.6))
	_loop(course,line)
	if course.stage==Cup.FINAL:
		path.append(Vector2(59.6,-231.5))
		# Second pass takes the street instead of jumping back through the yard.
		_loop(course,Line.STREET)

func _descent() -> void:
	var cp := Cup.DESCENT
	path.append_array(PackedVector2Array([Vector2(82.3,-281.3),Vector2(78.3,-303.1),cp[0],Vector2(118.5,-326.7),
		Vector2(148.3,-310.6),cp[1],cp[2],cp[3],Vector2(258.8,-430.2),cp[4],Vector2(319.6,-412.3),
		Vector2(334.4,-400.9),cp[5],Vector2(355,-384),Vector2(364.65,-383.3),Hondo.LOW[0]]))
	_fork = path.size()
	if line==Line.BANK:
		var bank: Array = G.props.get_node("DescensoHondo").high
		for i in range(0,bank.size()-2,3):
			path.append(bank[i])
		path.append(bank[-3])
		_launch = path.size()
		path.append(Hondo.LIP)
		path.append(Hondo.LIP+Hondo.F*12.0)
		path.append_array(PackedVector2Array(Hondo.LAND.slice(3)))
	else:
		path.append_array(PackedVector2Array(Hondo.LOW.slice(1)))
	_merge = path.size()
	path.append_array(PackedVector2Array(Hondo.OUT.slice(1)))
	path.append_array(PackedVector2Array([cp[8],Vector2(439.5,-278.1),cp[9]]))

# Keep Jonathan on his side at the merge. Leave the centre clear for
# the red bike through the narrow grey gate and on the finishing straight.
func _exit_lane() -> void:
	var side := -1.0 if line==Line.BANK else 1.0
	for i in range(_merge-1,path.size()):
		var dir := path[i-1].direction_to(path[mini(i+1,path.size()-1)])
		var offset := 0.82 if i<_merge+Hondo.OUT.size()-1 else 1.12
		# The shed pinches the right-hand track just before the doorway.
		if side>0.0 and (i==_merge or i==_merge+1):
			offset = 0.24
		path[i] += dir.orthogonal()*side*offset

func _loop(course, approach: int) -> void:
	if approach == Line.PALLETS:
		path.append(Vector2(72,-222.5))
		path.append(Vector2(81,-219.85))
		path.append(Vector2(98,-217.8))
	else:
		path.append(Vector2(73,-222))
		path.append(Vector2(78,-217.9))
		path.append(Vector2(87.5,-216.7))
	if approach == Line.STREET:
		path.append(Vector2(89.3,-220.6))
		path.append(Vector2(86.7,-241.5))
	else:
		if approach == Line.GATE:
			path.append(Vector2(97,-217.5))
		# Follow the curve between the back walls, then swing onto Clavel.
		var lane: Array = G.world.atajo_clavel.path
		for i in range(7,lane.size(),7):
			path.append(lane[i])
		path.append(lane.back())
		_gate_exit = path.size()
		path.append(Vector2(119.4,-234.6))
	path.append(Vector2(134.1,-232.1))
	path.append(course.POINTS[0])
	_slow_at = path.size()
	path.append(Vector2(178.2,-217.5))
	path.append(course.POINTS[1])
	path.append(Vector2(136.7,-158))
	path.append(Vector2(126,-162.1))
	path.append(Vector2(115,-164.6))
	path.append(course.POINTS[2])
	if course.stage==Cup.SPRINT:
		return
	path.append(Vector2(90,-216.3))
	path.append(Vector2(86.7,-241.5))
	_north(course)

func _north(course) -> void:
	path.append(Vector2(86,-259))
	path.append(Vector2(84.2,-278))
	path.append(course.POINTS[3])
	path.append(Vector2(72.5,-296))
	path.append(course.POINTS[4])

func _reserve(course) -> void:
	# Leave the rest of the town running. Include both approaches to
	# Clavel regardless of which one Jonathan picked this time.
	if course.stage==Cup.FINAL:
		course.ramps.clear_corner(G.props)
	_prior = G.traffic.closed
	_closed = _prior.duplicate()
	var lanes := [path]
	if course.stage==Cup.HONDO:
		# Only reserve the public streets, not roads near the back of the yard.
		var street := path.slice(0,path.find(Cup.DESCENT[5])+1)
		street.append_array(PackedVector2Array([Vector2(367.1,-368.8),Vector2(395.2,-336.3)]))
		street.append_array(path.slice(path.find(Cup.DESCENT[8])))
		lanes[0] = street
	else:
		lanes.append(PackedVector2Array([Vector2(87,-217),Vector2(86.7,-241.5),Vector2(134.1,-232.1)]))
	for lane in lanes:
		for i in range(1,lane.size()):
			var a: Vector2 = lane[i-1]
			var b: Vector2 = lane[i]
			for j in range(0,ceili(a.distance_to(b)),6):
				var s = MapData.nearest_road(a.move_toward(b,j)).seg
				_closed[G.traffic.closed_key(s.na,s.nb)] = true
			for c in G.cars:
				if not is_instance_valid(c) or not c.visible or c.running or not course.ramps.at_rest(c) or c.has_meta("keep"):
					continue
				if Geometry2D.get_closest_point_to_segment(c.p,a,b).distance_squared_to(c.p)<13.0:
					course.ramps.parked.append([c,c.collision_layer])
					c.hide()
					c.collision_layer = 0
	G.traffic.closed = _closed

func _aim() -> Vector2:
	while bend < path.size()-1:
		var to := path[bend]-p
		if to.length()>3.25 and to.dot(path[bend]-path[bend-1])>0.0:
			break
		bend += 1
	var closest := Geometry2D.get_closest_point_to_segment(p,path[bend-1],path[bend])
	return closest.move_toward(path[bend],4.6)-p

func _pace(turn: float) -> float:
	if _hold > 0.0:
		return 0.0
	if line == Line.PALLETS and p.x<97.0 and index==0 and bend<=4:
		return minf(riding.top_speed,60.0/3.6)
	if _gate_exit>0 and bend<=_gate_exit and p.x>89.0:
		return 7.9 # keep above the gate threshold until the rear wheel clears it
	var limit := _cruise
	if _fork>=0:
		if bend>=_fork and bend<_merge:
			if line==Line.BANK:
				if bend>=_launch-2 and bend<=_launch+1:
					return 13.6
				limit = 10.6
			else:
				limit = 6.8
		elif bend>=_merge and bend<path.size()-2:
			limit = 9.0
	if bend < path.size()-1:
		var angle := absf((path[bend]-path[bend-1]).angle_to(path[bend+1]-path[bend]))
		var corner := lerpf(limit,4.6,smoothstep(0.16,1.30,angle))
		limit = minf(limit,sqrt(corner*corner+13.0*maxf(0.0,p.distance_to(path[bend])-4.3)))
	if absf(turn)>0.58:
		limit = minf(limit,5.1)
	return limit

func tick(dt: float) -> void:
	pilot.tick_bark(dt)
	if _reaction>0:
		_reaction -= dt
		return
	if retired:
		return
	if pilot.is_knocked():
		pilot.knock_tick(dt)
		if not pilot.is_knocked():
			retired = true
		return
	var f := Vector2(sin(pilot.h),cos(pilot.h))
	var aim := _aim()
	var turn := clampf(-f.angle_to(aim)*2.5,-1.0,1.0)
	if mistake and not slipped and bend==_slow_at and aim.length()<4.25:
		# Lock up at the turn into Travesía de San Rafael. The bike brakes
		# and has to accelerate from rest again, with no change to the clock.
		slipped = true
		_hold = 1.65
		_say("moto_slip")
	_hold = maxf(0.0,_hold-dt)
	var target := _pace(turn)
	# Leave a bike length when following the player into the same bend.
	var gap: Vector2 = G.player.p - p
	if not jump.active() and gap.dot(f)>0 and gap.dot(f)<2.7 and absf(gap.cross(f))<0.92 and G.recadera.speed>1.5:
		target = minf(target,maxf(1.0,G.recadera.speed-2.0))
	var gas := clampf((target-speed)*1.5,-1.0,1.0)
	if _hold>0.0:
		gas = -1.0
	if index==0 and line in [Line.PALLETS,Line.GATE] and not jump.active() and speed>1.2:
		G.world.atajo_clavel.shortcut._motorbike(self,p,dt)
	var moved: float = G.recadera.advance(self,dt,gas,turn,gas>0.05,gas< -0.05)
	_free_hands()
	if not riding:
		return
	jumped = jumped or jump.flying
	riding.running(dt,speed/riding.top_speed,G.clock<7.5 or G.clock>20)
	_engine.pitch_scale = 0.86 + 0.15*speed
	if moved<dt*0.25 and _hold<=0.0:
		_stuck += dt
		if _stuck>5.0:
			retired = true
			_engine.stop()
			_say("moto_stuck")
	else:
		_stuck = 0.0

func _say(key: String) -> void:
	if p.distance_to(G.player.p)<18.0:
		pilot.bark(Loc.t(key),1.6)

func dismount(_step: bool) -> void:
	# Called by the shared landing code on an actual crash.
	jump.cancel(self)
	riding.unseat(pilot)
	riding.rotation = Vector3(0,pilot.h,0)
	riding.stand.show()
	_engine.stop()
	riding = null
	pilot.vis.rotation = Vector3.ZERO
	pilot.vis.position = Vector3.ZERO
	speed = 0.0

func close() -> void:
	if is_same(G.traffic.closed,_closed):
		G.traffic.closed = _prior
	if riding:
		jump.cancel(self)
		riding.unseat(pilot)
	_engine.stop()
	_engine.stream = null
	_bike.hide()
	_bike.queue_free()
	pilot.tick_bark(30.0)
	if pilot.is_knocked():
		pilot.knock_clear()
	pilot.away = _home.away
	pilot.visible = _home.shown
	pilot.collision_mask = _home.mask
	pilot.global_transform = _home.at
	pilot.velocity = _home.velocity
	pilot.y = _home.y
	pilot.h = _home.h
	pilot.vis.transform = _home.vis
	pilot.anim(false,0.0,0,false)
	pilot.neck.transform = _home.neck
	if pilot._handheld:
		pilot._handheld.visible = _home.hand
	pilot.reset_physics_interpolation()
