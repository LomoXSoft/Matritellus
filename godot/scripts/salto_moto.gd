extends RefCounted
## Motorcycles share the player's collider. Only the wedge currently being
## ridden is exempt from the sweep. The launch tangent comes from its mesh.
const GRAVITY := 14.0
const MAX_ENTRY := 0.94 # cosine, about 20 degrees off the centre line
const REBOUND := 0.28
var ramp: Dictionary = {}
var flying := false
var vertical := 0.0
var _rollback := 0.0
var _safe := Vector3.ZERO
var _nose := 0.0
var _settle := 0.0
var _stroke := 0.0
var air_from := Vector2.ZERO
var air_time := 0.0
var flown := 0.0        # metres of the last clean jump, until the game has paid it

func active() -> bool:
	return not ramp.is_empty()

func free_wheels() -> bool:
	return flying or _rollback > 0.0

func _release(player) -> void:
	if is_instance_valid(ramp.body):
		player.remove_collision_exception_with(ramp.body)
	ramp = {}
	flying = false
	vertical = 0.0
	_rollback = 0.0

func cancel(r) -> void:
	var player = r.pilot
	if active():
		# A cutscene, reset or disappearing mission prop must leave both on
		# solid ground. Don't undo a teleport already performed by the game.
		if player.global_position.distance_to(r.riding.global_position) < 2.0:
			player.global_position = _safe
			player.reset_physics_interpolation()
		r.riding.global_position = _safe
		r.riding.reset_physics_interpolation()
		_release(player)
	elif _settle > 0.0:
		r.riding.global_position.y += compression()
	_settle = 0.0
	r.riding.suspension(0.0)

func compression() -> float:
	var t := 1.0 - _settle / REBOUND
	return _stroke * sin(PI * t) * (1.0 - t) * 1.7 if _settle > 0.0 else 0.0

func _enter(r, dt: float, f: Vector2) -> void:
	var player = r.pilot
	var p: Vector2 = player.p
	var axle: float = r.riding.wheelbase * 0.5
	for row in r.G.props.ramps:
		var offset: Vector2 = p - row.p
		if offset.length_squared() > 49.0 or not is_instance_valid(row.body):
			continue
		var forward := Vector2(sin(row.h), cos(row.h))
		var along := offset.dot(forward) + float(row.length) * 0.5
		if along < -axle - r.speed * dt - 0.12 or along > 0.15 or f.dot(forward) < MAX_ENTRY:
			continue
		if absf((offset + f * axle).cross(forward)) > float(row.width) * 0.5 - 0.25:
			continue
		var local: Vector3 = row.body.to_local(player.global_position)
		if absf(local.y) > 0.35:
			continue
		ramp = row
		_safe = player.global_position
		player.add_collision_exception_with(row.body)
		return

# True when this step replaces the usual ground movement.
func step(r, dt: float, f: Vector2, input: float) -> bool:
	_settle = maxf(0.0, _settle - dt)
	if not active() and r.speed > 0.0:
		_enter(r, dt, f)
	if not active():
		return false
	var player = r.pilot
	if not is_instance_valid(ramp.body):
		cancel(r)
		r.speed = 0.0
		r.slope = 0.0
		return true
	player.velocity = Vector3.ZERO
	r.steer = move_toward(r.steer, 0.0, 3.0 * dt)
	if flying:
		_flight(r, dt, f, input)
	else:
		_climb(r, dt)
	return true

func _climb(r, dt: float) -> void:
	var player = r.pilot
	var body: StaticBody3D = ramp.body
	var half: float = ramp.length * 0.5
	var axle: float = r.riding.wheelbase * 0.5
	var grade: float = ramp.height / ramp.length
	var local := body.to_local(player.global_position)
	# Straighten between the rails, preserving the rider's lateral offset.
	player.h = lerp_angle(player.h, ramp.h, 1.0 - exp(-10.0 * dt))
	r.speed = maxf(0.0, r.speed - dt * 8.5 * grade)
	if r.speed <= 0.0 or _rollback > 0.0 or (local.z > half - 0.4 and r.speed < 1.8):
		_rollback = minf(3.0, _rollback + dt * 4.0)
		r.speed = 0.0
	var travel: float = (r.speed - _rollback) * dt / sqrt(1.0 + grade * grade)
	local.z += travel
	if local.z <= -half - axle and _rollback > 0.0:
		r.slope = 0.0
		player.global_position = _safe
		_release(player)
		return
	var nose := maxf(0.0, local.z + half + axle) * grade
	var tail := maxf(0.0, local.z + half - axle) * grade
	local.y = (nose + tail) * 0.5
	var next := body.to_global(local)
	var tangent := (body.global_basis.z + body.global_basis.y * ((nose - tail) / (2.0 * axle))).normalized()
	r.slope = asin(tangent.y)
	if _blocked(player, next):
		cancel(r)
		r.speed = 0.0
		r.slope = 0.0
		return
	player.global_position = next
	if local.z >= half and _rollback == 0.0:
		player.h = ramp.h
		flying = true
		air_from = player.p
		air_time = 0.0
		_nose = r.slope
		vertical = r.speed * tangent.y
		r.speed *= cos(r.slope)

func _blocked(player, next: Vector3) -> bool:
	# Leave the same small kerb clearance as on the ground.
	return player.test_move(player.global_transform.translated(Vector3.UP * 0.12), next - player.global_position)

func _flight(r, dt: float, f: Vector2, input: float) -> void:
	var player = r.pilot
	# Throttle lifts the front gently. A short brake tap levels it, holding
	# the brake through the entire jump can send the rider over the bars.
	_nose = lerpf(_nose, -0.11 + 0.24 * maxf(0.0, input) + 1.13 * minf(0.0, input), 1.0 - exp(-2.2 * dt))
	r.slope = _nose
	air_time += dt
	var q: Vector2 = player.p + f * (r.speed * dt)
	var ground := MapData.foot(q)
	var y: float = player.global_position.y + dt * (vertical - 0.5 * GRAVITY * dt)
	vertical -= GRAVITY * dt
	var next := Vector3(q.x, maxf(ground, y), q.y)
	var floor_point := Vector3(q.x, ground, q.y)
	var clear: bool = (q - ramp.p).dot(f) > ramp.length * 0.5 + 0.65
	if _blocked(player, next):
		_crash(r, f)
		return
	if clear:
		# Only keep recovery points with a clear path down. In particular
		# don't respawn inside a vehicle, a fence or the trailer itself.
		var probe: Transform3D = player.global_transform
		probe.origin = next + Vector3.UP * 0.15
		if not player.test_move(probe, floor_point - probe.origin):
			_safe = floor_point
	player.global_position = next
	# First tyre contact, not the midpoint of the bike. Otherwise the front
	# wheel would disappear under the road on a nose dive.
	var half: float = r.riding.wheelbase * 0.5
	if y > ground + half + 0.25:
		return
	var axle := f * half * cos(_nose)
	var front := MapData.foot(q + axle)
	var rear := MapData.foot(q - axle)
	var lift := half * sin(_nose)
	# In these yards the take-off itself is walkable ground. The rear
	# tyre can still touch that slope as the front leaves the lip.
	var rear_on_bank: bool = (q - axle - ramp.p).dot(f) <= ramp.length * 0.5
	var leaving_bank: bool = rear_on_bank and vertical > 0.0 and (ramp.has("hondo") or ramp.has("vendimia") or ramp.has("placas") or ramp.has("aspas"))
	# On the shallow Olvido lip the apex can precede rear-wheel release.
	# Still test the front tyre and the actual ground under the bike.
	if ramp.has("olvido"):
		leaving_bank = (q - axle - ramp.p).dot(f) <= ramp.length * 0.5 + .27 and y > ground
	if y + lift > front and (y - lift > rear or leaving_bank):
		return
	player.global_position.y = ground
	var road := atan2(front - rear, 2.0 * axle.length())
	if not clear or _safe != floor_point or absf(_nose - road) > 0.68 or vertical < -12.0:
		_crash(r, f)
		return
	_stroke = clampf(-vertical * 0.013, 0.035, 0.105)
	_settle = REBOUND
	r.slope = road
	_release(player)
	if air_time > 0.45:
		flown = air_from.distance_to(player.p)
	Sfx.noise(0.07, -23.0)

func _crash(r, f: Vector2) -> void:
	var player = r.pilot
	r.dismount(false)
	# Throw clear of the tank but stay within one interaction of the bike.
	var side := Vector2(f.y, -f.x)
	if player.test_move(player.global_transform.translated(Vector3.UP * 0.2), Vector3(side.x, 0, side.y) * 1.3):
		side = -side
	player.knock_launch(f * 2.2 + side * 3.5, 3.0, -7.0)
	Sfx.noise(0.14, -15.0)
