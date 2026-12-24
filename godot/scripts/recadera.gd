extends Node3D
## Two wheels in Madridejos. Share the walking collider without entering a car mission.
const Bike = preload("res://scripts/recadera_modelo.gd")
const Moped = preload("res://scripts/mobileta.gd")
const Rula = preload("res://scripts/rula.gd")
const Apreta = preload("res://scripts/apreta.gd")
const Scooter = preload("res://scripts/chispas.gd")
const Mobility = preload("res://scripts/paseito.gd")
const YouthRide = preload("res://scripts/motero.gd")
var youth: Array[YouthRide] = []
# Private bikes only. A null owner means parked. Free mounts and
# couriers never enter this table.
var owners := {}
var stolen: Array[Bike] = []
var private_parking: Array[Bike] = []
var bays: Array[Transform3D] = []
const Neighbour = preload("res://scripts/recados.gd")
const Courier = preload("res://scripts/emir.gd")
const PizzaCourier = preload("res://scripts/reparto_pizza.gd")
var courier: Courier
var chechu
var couriers: Array[Neighbour] = []
var neighbour: Neighbour
var parking: Array[Transform3D] = []
var ignition := 0.0
const REACH := 1.65
var G
var bikes: Array[Bike] = []
# The three fixed bays plus the actual machines used by the passing elders.
var scooters: Array[Mobility] = []
var mounts: Array[Bike] = []
const AnaBike = preload("res://scripts/bici_ana.gd")
var ana: AnaBike
const LoliMoped = preload("res://scripts/mobileta_loli.gd")
var loli: LoliMoped
var riding: Bike
var speed := 0.0
var steer := 0.0
var lean := 0.0
var slope := 0.0
var jump := preload("res://scripts/salto_moto.gd").new()
var pilot:
	get: return G.player
# The same impact data that a car supplies to an atajo.
var p: Vector2:
	get: return G.player.p
var linear_velocity: Vector3:
	get: return Vector3(sin(G.player.h), 0.0, cos(G.player.h)) * speed

# ...and what the people and the dogs in its way are measured against (game.gd _run_into, perros.gd).
var vel: Vector2:
	get: return Vector2(sin(G.player.h), cos(G.player.h)) * speed
var h: float:
	get: return G.player.h
var off := 0.45
var r := 0.3

func on_motorbike() -> bool:
	return riding is Moped

# Anything with an engine except the elders' scooters.
func runs_people_over() -> bool:
	return riding != null and riding.motor and not (riding is Mobility)

var _bell_left := 0.0
var _ratchet := 0.0
var _stopping := false
var _hint := ""

func setup(game) -> void:
	G = game
	G.add_child(self)
	Controls.device_changed.connect(_clear_hint)
	if MapData.town != "" or G.world.plaza == null:
		return
	var plaza = G.world.plaza
	# Keep both sides accessible outside the seasonal letter box interaction radius.
	_park(plaza, -10.5, 15.2, 10.5, -2.5, false)
	_park(plaza, 11.6, 14.5, -11.6, 2.5, true)
	# The town hall hoops have a solid box across them. Leave the handlebars clear.
	_park(plaza, 25.35, 5.65, -0.85, 1, false)
	if G.world.masahorro != null:
		_park(G.world.masahorro, 7.89, 1.64, 0, 1, true)
	var hall = G.world.polideportivo
	if hall != null:
		for v in [hall.STAIR_TOP + 1.25, hall.L - hall.STAIR_TOP - 1.25]:
			_park(hall, hall.UR + hall.STAIR_W + 1.45, v, 1, 0, v > hall.L/2)
	_park(plaza, -15.6, 16.25, 1, 0, false, Moped.new())
	if hall != null:
		_park(hall, 34.95, 19.2, 0, 1, false, Moped.new())
	_park(plaza, 18.4, 16.25, -1, 0, false, Moped.new(Moped.AVISPINO))
	if G.world.masahorro != null:
		# Outside the canopy, clear of the accessible bays and the zebra crossing.
		_park(G.world.masahorro, 24.29, 5.2, 0, 1, false, Moped.new(Moped.AVISPINO))
	if G.recress != null and G.recress.sala != null:
		var arcade = G.recress.sala
		_park(arcade, arcade.flen * arcade.SHUTTER_AT + 3.25, 1.01, -1, 0.295, false, Rula.new(Rula.Livery.BLUE_06))
	if hall != null:
		_park(hall, 34.95, 25.2, 0, -1, false, Rula.new(Rula.Livery.RED_27))
	if G.world.kebabdeluxe != null:
		# Keep the door and the mission's meeting point in front of it clear.
		_park(G.world.kebabdeluxe, 5.38, 1.48, -1, 0.138, false, Apreta.new(Apreta.Livery.GRAPHITE_50))
	if G.world.ferial != null:
		_park(G.world.ferial, 147.0, 660.0, 0.342, -0.94, false, Apreta.new(Apreta.Livery.PEARL_12))
	_park(plaza, 25.75, 2.4, -1, 0.10, false, Scooter.new(Scooter.Finish.CORAL))
	if G.world.estacion != null:
		_park(G.world.estacion, 26.45, 20.25, -1, 0.16, false, Scooter.new(Scooter.Finish.MINT))
	if hall != null:
		_park(hall, 34.30, 32.10, 0.06, -1, false, Scooter.new(Scooter.Finish.HONEY))
	if G.world.centro_dia!=null:
		_park(G.world.centro_dia,74.55,561.05,-0.307,0.952,false,Mobility.new(0x2358ba,true))
	if G.world.salud!=null:
		_park(G.world.salud,-1.34,-24.12,0,-1,false,Mobility.new(0x353942))
	if G.world.parque_patos!=null:
		var gate: Vector2 = G.world.parque_patos.GATE+Vector2(-2.87,6.51)
		var origin: Vector2 = G.world.parque_patos.spot(0,0)
		_park(G.world.parque_patos,gate.x-origin.x,gate.y-origin.y,-0.13,1,false,Mobility.new(0xb32940,true))
	if G.world.amv != null:
		ana = AnaBike.new()
		Neighbour.build_ride(self,ana,false)
		ana.setup(G.world.amv)
	if G.named.has("loli") and not MapData.coop.is_empty():
		loli = LoliMoped.new()
		Neighbour.build_ride(self,loli,false)
		loli.setup()
	neighbour = Neighbour.new()
	add_child(neighbour)
	neighbour.setup(G)
	mounts.append_array(bikes)
	mounts.append_array(scooters)
	mounts.append_array(neighbour.mobility)
	for i in (1 if Settings.lean() else 3):
		var slot := YouthRide.new()
		slot.slot = i
		add_child(slot)
		youth.append(slot)
		slot.setup(G)
	_bays(plaza,hall)
	for i in mini(bays.size(),2 if Settings.lean() else 4):
		var b := YouthRide.machine(i,3)
		Neighbour.build_ride(self,b,false)
		private_parking.append(b)
	courier = Courier.new()
	couriers.append(courier)
	for toti in [true,false]:
		couriers.append(PizzaCourier.new(toti))
	chechu = preload("res://scripts/correa_moto.gd").new()
	couriers.append(chechu)
	for delivery in couriers:
		add_child(delivery)
		delivery.setup(G)
	reset()

func _park(place, x: float, z: float, dx: float, dz: float, crate: bool, b: Bike = null) -> void:
	var p: Vector2 = place.spot(x, z)
	var f: Vector2 = place.spot(x + dx, z + dz) - p
	if b == null:
		b = Bike.new()
	Neighbour.build_ride(self, b, crate)
	var at := Transform3D(Basis(Vector3.UP, atan2(f.x, f.y)), Vector3(p.x, MapData.foot(p), p.y))
	if b is Mobility:
		# The park lawn is below the walking plane, the day centre has a sand overlay.
		if place==G.world.parque_patos:
			at.origin.y = MapData.height(p)-0.115
		elif place==G.world.centro_dia:
			at.origin.y = MapData.height(p)+0.061
		b.bay = at
		scooters.append(b)
	else:
		bikes.append(b)
		parking.append(at)

func _bay(p: Vector2,f: Vector2) -> void:
	bays.append(Transform3D(Basis(Vector3.UP,atan2(f.x,f.y)),Vector3(p.x,MapData.foot(p),p.y)))

func _bays(plaza,hall) -> void:
	var w = G.world
	if w.ies:
		_bay(w.ies._m(11,3.8),w.ies.FRONT_S-w.ies.FRONT_N)
	if G.recress and G.recress.sala:
		var arcade = G.recress.sala
		_bay(arcade.spot(arcade.flen*arcade.SHUTTER_AT+5.68,1.14),arcade.spot(1,0)-arcade.spot(0,0))
	if hall:
		_bay(hall.spot(34.95,22.0),hall.spot(0,1)-hall.spot(0,0))
	if w.piscina_verano:
		_bay(w.piscina_verano.spot(-36.4,15.2),w.piscina_verano.AXIS)
	if w.climatizada:
		_bay(w.climatizada.spot(-1.6,-4.75),w.climatizada.AXIS)
	if w.kebabdeluxe:
		var k = w.kebabdeluxe
		_bay(k.spot(7.86,1.5),k.spot(1,0)-k.spot(0,0))
	_bay(plaza.spot(-13.25,15.96),plaza.spot(1,0)-plaza.spot(0,0))
	if w.paseo:
		_bay(w.paseo.spot(36,w.paseo.vc(36)+2.25),w.paseo.U)

func register_private(b: Bike,owner) -> void:
	owners[b] = owner
	mounts.append(b)

func unregister_private(b: Bike) -> void:
	owners.erase(b)
	mounts.erase(b)

func _take_private(b: Bike) -> void:
	if b == loli:
		loli.taken = true
	if b == ana:
		ana.taken = true
		ana.on_trip = false
	var source = owners[b]
	if source:
		source.take_ride()
		mounts.append(b)
		stolen.append(b)
		# Bound abandoned traffic bikes without ever removing one in view.
		if stolen.size()>12:
			for old in stolen:
				var p := Vector2(old.position.x,old.position.z)
				if G.player.p.distance_squared_to(p)>150*150 and not G.sees(p):
					stolen.erase(old)
					mounts.erase(old)
					old.queue_free()
					break
	else:
		owners.erase(b)
	G.comunidad.add("com_steals")
	G.police.add_heat(75.0 if source else 20.0)

func reset() -> void:
	if G == null: # Other towns have no bike racks or couriers.
		return
	dismount(false)
	visible = not G.coop
	if loli != null:
		unregister_private(loli)
		loli.taken = false
		if G.named.has("loli") and G.named.loli.has_meta("loli_robo"):
			G.named.loli.remove_meta("loli_robo")
		loli.home()
		register_private(loli,null)
	if ana != null:
		unregister_private(ana)
		ana.reset_bike()
		register_private(ana,null)
	if neighbour:
		neighbour.reset()
		for slot in youth:
			slot.reset()
		for b in stolen:
			mounts.erase(b)
			b.queue_free()
		stolen.clear()
		bays.shuffle()
		for i in private_parking.size():
			var b := private_parking[i]
			unregister_private(b)
			b.transform = bays[i]
			b.stand.show()
			register_private(b,null)
		for delivery in couriers:
			delivery.reset()
	for i in bikes.size():
		bikes[i].transform = parking[i]
	for s in scooters:
		s.taken = false
		s.transform = s.bay
	if neighbour:
		for s in neighbour.mobility:
			s.taken = false
			s.hide()

func available() -> bool:
	return not G.coop and not G.indoors and G.in_car == null and G.phase in ["play", "free"] \
		and G.dlg == null and G.phone_call == null and G.sitting.is_empty() and not G.cine_lock \
		and not G.player.is_knocked() and G.comida.faint == null and not G.dron.on and not G.camara.on \
		and not G.motin.busy() and not G.escenas.walks_you()

func nearby() -> Bike:
	if riding or bikes.is_empty() or G.in_car != null or G.indoors:
		return null
	var player = G.player
	if player.on_car != null or player._hop > 0.0 or player._drop > 0.0:
		return null
	if G.target_npc != null and G.target_npc == G.near_npc:
		return null
	var best: Bike
	var reach := REACH * REACH
	for b in mounts:
		if not b.visible or (b == ana and ana.rider != null) or (b == loli and loli.rider != null):
			continue
		var d2: float = player.global_position.distance_squared_to(b.global_position)
		if d2 > reach or (owners.get(b)!=null and owners[b].speed>=5.0):
			continue
		if not available():
			return null
		var start: Vector3 = player.global_position + Vector3.UP * 0.8
		var end := b.global_position + Vector3.UP * 0.8
		var ray := PhysicsRayQueryParameters3D.create(start, end, G.ON_FOOT_MASK, [player.get_rid()])
		if G.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			best = b
			reach = d2
	return best

func prompt(b: Bike) -> String:
	if owners.has(b):
		return Loc.t("moto_robar") % b.title
	if b is Mobility and not b.taken:
		return Loc.t("paseito_robar")
	return Loc.t(b.model + "_montar")

func interact() -> bool:
	if riding and G.mending!=null:
		return true
	if riding:
		if speed > 0.3 or jump.active():
			_stopping = true
		else:
			dismount()
		return true
	var b := nearby()
	if not b:
		return false
	if owners.has(b):
		_take_private(b)
	elif b is Mobility and not b.taken:
		var occupied: bool = neighbour.bike==b
		if occupied:
			neighbour.take_scooter()
		b.taken = true
		G.comunidad.add("com_steals")
		G.police.add_heat(75.0 if occupied else 20.0)
	mount(b)
	return true

func mount(b: Bike) -> void:
	var player = G.player
	G._reset_car_idle()
	G._look_idle = 1.5
	riding = b
	fell = null
	b.stand.hide()
	player.global_position = b.global_position
	if b is Mobility or b in stolen:
		# A passing bike already includes the pavement's visual offset.
		player.global_position.y = MapData.foot(player.p)
	player.h = b.rotation.y
	player.velocity = Vector3.ZERO
	player.sync()
	player.anim(false, 0.0, 0.0, false)
	b.seat_rider(player, speed)
	if b.motor:
		ignition = b.start_delay
		if not b.electric:
			Sfx.noise(0.06, -21.0)
		G.hud.gauge.setup({"name":b.title, "max":b.top_speed}, b.model)
		G.hud.gauge.key_show = false
		G.hud.gauge.fuel = -1.0
		G.hud.gauge.auto = 0
	if Touch.on:
		Touch._context_tick()
	else:
		var pedal := Controls.icon_bb("accel" if Controls.pad else "forward")
		var brake := Controls.icon_bb("brake" if Controls.pad else "back")
		var go: String = Loc.t("tch_accel" if b.motor else "bici_pedal")
		var horn: String = Loc.t("bici_timbre" if b.uses_bell() else "tch_horn")
		G.hud.toast("%s %s  ·  %s %s  ·  %s %s" % [pedal, go, brake, Loc.t("tch_brake"), Controls.icon_bb("horn"), horn], 4.0)
		_hint = G.hud.toast_label.text

func _clear_hint() -> void:
	# Don't dismiss a newer notice from a mission or a place discovery.
	if not _hint.is_empty() and G.hud.toast_label.text == _hint:
		G.hud.toast("")
	_hint = ""

func dismount(step_aside := true) -> void:
	if not riding:
		return
	_clear_hint()
	var player = G.player
	if riding is Moped:
		jump.cancel(self)
	if riding.motor:
		riding.unseat(player)
		G.hud.speed_slot.visible = false
		Sfx.engine(false, 0.0)
	riding.stand.show()
	riding.rotation = Vector3(0, riding.rotation.y, 0)
	riding.pose(0.0, 0.0, 0.0)
	riding = null
	_stopping = false
	speed = 0.0
	steer = 0.0
	lean = 0.0
	slope = 0.0
	_bell_left = 0.0
	_ratchet = 0.0
	player.vis.position = Vector3.ZERO
	player.vis.rotation = Vector3.ZERO
	if step_aside:
		for side in [-1, 1]:
			var offset: Vector3 = player.basis.x * (0.84 * side)
			var to: Vector2 = player.p + Vector2(offset.x, offset.z)
			if absf(MapData.foot(to) - player.global_position.y) < 0.32 and not player.test_move(player.global_transform.translated(Vector3.UP * 0.25), offset):
				player.p = to
				break
		player.velocity = Vector3.ZERO
	player.sync()
	player.anim(false, 0.0, 0.0, false)
	if Touch.on:
		Touch._context_tick()

func ring() -> void:
	if _bell_left > 0.0:
		return
	if riding and not riding.uses_bell():
		_bell_left = 0.17
		Sfx.beep(riding.horn_hz, 0.23, 1, -18.0, -19.0)
		Sfx.beep(2 * riding.horn_hz + 8, 0.22, 2, -22.0, -32.0)
		return
	_bell_left = 0.38
	# A metal bell strike with inharmonic partials and a short mechanical click.
	Sfx.noise(0.018, -25.0)
	Sfx.beep(1645, 0.54, 2, -13.0)
	Sfx.beep(2770, 0.34, 2, -19.0)
	Sfx.beep(4110, 0.17, 2, -25.0)

func tick(dt: float, input: float, turn: float, brake: bool) -> void:
	_bell_left = maxf(0.0, _bell_left - dt)
	var braking := brake or input < -0.05 or _stopping
	var motor := riding.motor
	var cap := riding.top_speed
	if motor:
		ignition = maxf(0.0, ignition - dt)
	var driving := input > 0.05 and not braking and (not motor or ignition <= 0.0)
	var ratio := speed / cap
	var distance := advance(self,dt,input,turn,driving,braking,_stopping)
	if not riding:
		return
	if driving and not motor:
		G.fisico.distance(distance,G.fisico.BIKE)
	if motor:
		riding.running(dt, ratio, G.clock < 7.5 or G.clock > 20.0)
	elif not driving and not braking:
		_ratchet += distance
		if _ratchet >= 0.19:
			_ratchet = fmod(_ratchet, 0.19)
			Sfx.noise(0.012, -35.0)
	if _stopping and speed < 0.3 and not jump.active():
		dismount()

## Whoever is riding about the town -- bikes, scooters, motorbikes, the elders' electric chairs -- in front of the car or
## the motorbike you drive (game.gd _run_into). The one hit, or null.
func hit_rider(c):
	if neighbour == null:
		return null
	for errand in [neighbour] + couriers + youth:
		if errand.rider == null or errand.spill > 0.0 or not errand.rider.visible or errand.bike == c:
			continue
		for o in [c.off, -c.off]:
			var from: Vector2 = errand.rider.p - (c.p + Vector2(sin(c.h), cos(c.h)) * o)
			if from.length_squared() <= (c.r + 0.65) * (c.r + 0.65):
				errand.knock_off(c.vel, from)
				return errand
	return null

# A rival supplies steering and throttle, never a prescribed travel time.
# The same sweep, wheelbase, suspension and riding pose serve both riders.
func advance(state, dt: float, input: float, turn: float, driving: bool, braking: bool, stopping := false) -> float:
	var player = state.pilot
	var yaw_rate := 0.0
	if not state.jump.free_wheels():
		var wheel_turn := 0.0 if state.jump.active() else turn
		yaw_rate = state.riding.drive_step(state, dt, player.p, player.h, input, wheel_turn, driving, braking)
		if state.jump.active():
			yaw_rate = 0.0
	player.h = wrapf(player.h + dt * yaw_rate, -PI, PI)
	var f := Vector2(sin(player.h), cos(player.h))
	# Leave room for the front wheel. The player's body handles the kerb and the ground.
	var old: Vector2 = player.p
	var pitch_input := 0.0 if stopping else input
	if state.riding is Moped and state.jump.step(state, dt, f, pitch_input):
		if not state.riding: # thrown over the bars
			return 0.0
	else:
		var ahead: Vector3 = Vector3(f.x, 0.0, f.y) * (state.riding.wheelbase * 0.5 - 0.06 + state.speed * dt)
		var hit := KinematicCollision3D.new()
		if state.speed > 0.0 and player.test_move(player.global_transform.translated(Vector3.UP * 0.24), ahead, hit):
			var n := Vector2(hit.get_normal().x, hit.get_normal().z).normalized()
			if state == self and speed >= THROW_FROM and runs_people_over() and n.dot(f) < -0.6:
				_thrown(f, n)
				return 0.0
			state.speed = 0.0
		player.walk(f, state.speed)
	player.sync()
	player.anim(false, dt, 0.0, false)
	var distance := old.distance_to(player.p)
	state.lean = 0.0 if state.riding is Mobility else lerpf(state.lean, atan(state.speed * yaw_rate / 9.81) * 0.39, 1.0 - exp(-7.0 * dt))
	var drop: float = state.jump.compression()
	if state.riding is Moped:
		state.riding.suspension(drop)
	state.riding.global_position = player.global_position + Vector3.UP * (player.vis.position.y - drop)
	state.riding.basis = Basis(Vector3.UP, player.h) * Basis(Vector3.RIGHT, -state.slope) * Basis(Vector3.BACK, -state.lean)
	state.riding.pose(distance, 1.0 if driving else 0.0, state.steer)
	state.riding.seat_rider(player, state.speed, dt)
	return distance

## Into something head-on at a fair speed: off you go (a tester's idea, 23 Dec 2026: "que te caigas de la moto y salgas
## volando"). Over a parked car, a bench or a low fence when there is room to land behind it, back off a wall
## otherwise. Slower than that, or along a wall, the bike only stops.
const THROW_FROM := 5.5
const FALL_GRAVITY := 22.0          # chara.gd knock_tick
var fell = null                     # the bike you were thrown off
var thrown := 0                     # how many times (for the tests)

func _thrown(f: Vector2, n: Vector2) -> void:
	var player = G.player
	var impact := speed
	var b := riding
	dismount(false)
	fell = b
	thrown += 1
	var up := clampf(4.6 + impact * 0.26, 5.5, 9.0)
	var air := 2.0 * up / FALL_GRAVITY
	var over := 0.0
	for k in [1.0, 0.85, 0.7, 0.55]:
		var d := clampf(impact * 0.72, 4.0, 11.0) * float(k)
		if d >= 2.6 and _room_beyond(f * d):
			over = d
			break
	if over > 0.0:
		player.knock_launch(f * (over / air), up, -9.0)
		player.knock_over = true
	else:
		player.knock_launch(f.bounce(n) * clampf(impact * 0.3, 1.8, 4.0), up * 0.8, -7.0)
	G.shake = maxf(G.shake, clampf(impact / 22.0, 0.3, 0.7))
	Sfx.noise(0.3, -11.0)
	Sfx.beep(420.0, 0.22, 2, -17.0, -210.0)

# A clear way through at chest height and open, level ground to come down on.
func _room_beyond(way: Vector2) -> bool:
	var player = G.player
	var to: Vector2 = player.p + way
	if absf(MapData.foot(to) - player.global_position.y) > 0.6:
		return false
	var from: Transform3D = player.global_transform
	if player.test_move(from.translated(Vector3.UP * 1.65), Vector3(way.x, 0.0, way.y)):
		return false
	from.origin = Vector3(to.x, MapData.foot(to) + 0.2, to.y)
	return not player.test_move(from, Vector3.UP * 0.05, null, 0.02, true)

## A race or a delivery on a lent bike goes on after a fall: back in the saddle once you are up. True while it waits.
func remount(b) -> bool:
	if fell == null or not is_instance_valid(fell) or fell != b or riding:
		return false
	if G.player.is_knocked():
		return true
	fell = null
	if not available() or G.player.global_position.distance_to(b.global_position) > 14.0:
		return false
	mount(b)
	ignition = 0.0
	return true

func engine(throttle: float) -> void:
	if riding.electric:
		Sfx.engine(speed > 0.1, speed, maxf(0.0, throttle), riding.model)
		return
	var cough := ignition > 0.26 or (ignition < 0.17 and ignition > 0.07)
	Sfx.engine(ignition <= 0.0 or cough, speed, 0.3 if cough else maxf(0.0, throttle), riding.model)
