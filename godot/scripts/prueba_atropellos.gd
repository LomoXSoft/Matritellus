extends RefCounted
## Your car against whoever goes by on two wheels, or on an electric chair (24 Dec 2026): they fly, the machine goes over,
## they get up, walk back to it and ride on.
const Mobility = preload("res://scripts/paseito.gd")

func _snap(t, g, name: String, at: Vector2, h: float) -> void:
	if not t.shots:
		return
	g.phase = "selfshot"                         # (the camera is ours, and nobody moves meanwhile)
	_look(g, at, h)
	await g.get_tree().process_frame
	await RenderingServer.frame_post_draw
	g.get_viewport().get_texture().get_image().save_png("res://shots/atropello_%s.png" % name)
	g.phase = "free"

func _look(g, at: Vector2, h: float) -> void:
	var eye := at + Vector2(cos(h), -sin(h)) * 6.5 - Vector2(sin(h), cos(h)) * 4.0
	g.cam.global_position = MapData.at(eye, 3.0)
	g.cam.look_at(MapData.at(at, 1.0))
	g.cam.reset_physics_interpolation()

func _start(g, errand, origins: Array) -> bool:
	for origin: Vector2 in origins:
		g.player.p = origin
		g.player.sync()
		g.traffic._gather(origin)
		g.traffic._index()
		for k in 12:
			if errand._spawn(origin):
				return true
			errand.reset()
	return false

func run(t, g) -> void:
	var r = g.recadera
	g.phase = "free"
	g.set_rain(false, 1e9)
	g.menu.close()
	g.set_time(12.0)
	g.weekday = 5
	g.dev_blind = false
	for s in [r.neighbour] + r.couriers + r.youth:
		s.reset()
		s.wait = 9999.0
	var c = g.paca_car
	var away: Vector2 = c.p
	var origins := [g.world.plaza.spot(0.6, 8.75), g.world.ies.FRONT_S, g.world.paseo.O, g.world.climatizada.ORIGIN]
	var young = r.youth[0]
	var cases := [["bici", r.neighbour, func(): r.neighbour.mobility_chance = 0.0; r.neighbour.last_motor = true],
		["silla", r.neighbour, func(): r.neighbour.mobility_chance = 1.0; r.neighbour.last_motor = true],
		["patinete", young, func(): young.chosen = 0], ["moto", young, func(): young.chosen = 3],
		["pizza", r.couriers[1], func(): pass]]
	for q: Array in cases:
		var who = q[1]
		g.traffic.clear()
		for s in [r.neighbour] + r.couriers + r.youth:
			s.wait = 9999.0
		if g.in_car != null:
			g._exit_car()
		c.place(away, 0.0)
		(q[2] as Callable).call()
		var on := false
		for k in 6:
			(q[2] as Callable).call()
			if _start(g, who, origins):
				on = true
				break
		t._check(on, "atropello %s | somebody comes by" % q[0])
		if not on:
			continue
		if q[0] == "pizza":
			who.stop_time = 0.0
		var bike = who.bike
		var rider = who.rider
		g.player.p = rider.p + Vector2(20, 0)
		for k in 50:
			await g.get_tree().physics_frame
		var f := Vector2(sin(rider.h), cos(rider.h))
		c.place(rider.p - f * 6.0, rider.h)
		g._enter_car(c)
		c.repair()
		var heat: float = g.police.heat
		var bumps: int = g.bumped
		var side := Vector2(f.y, -f.x)
		var hit := false
		for k in 70:
			if not hit:
				c.set_speed((rider.p - c.p).normalized() * 12.0)
				g._run_into(c)
			hit = hit or who.spill > 0.0
			if hit:
				break
			await g.get_tree().physics_frame
		t._check(hit and g.bumped == bumps + 1 and g.police.heat > heat, "atropello %s | run into at 43 km/h: off they go, and the police mind" % q[0])
		if not hit:
			continue
		var from: Vector2 = rider.p
		c.set_speed(Vector2.ZERO)
		c.place(from - f * 9.0 + side * 7.0, rider.h)
		var top := 0.0
		var tipped := 0.0
		var laid := false
		for k in 60 * 22:
			await g.get_tree().physics_frame
			if who.rider == null:
				break
			top = maxf(top, rider.y)
			tipped = maxf(tipped, bike.global_basis.y.angle_to(Vector3.UP))
			if k == 18:
				await _snap(t, g, "%s_vuela" % q[0], rider.p, atan2(f.x, f.y))
			if not laid and rider.knock_state == "down" and rider.fall_t > 0.4:
				laid = true
				await _snap(t, g, "%s_suelo" % q[0], (rider.p + Vector2(bike.global_position.x, bike.global_position.z)) / 2.0, atan2(f.x, f.y))
			if who.spill == 0.0:
				break
		var back: bool = who.rider == rider and who.spill == 0.0 and who.bike == bike
		t._check(top > 1.0 and tipped > 1.2 and laid, "atropello %s | the rider flew %.1f m up and lay on the ground, the machine went over (%.0f degrees)" % [q[0], top, rad_to_deg(tipped)])
		t._check(back and bike.global_basis.y.angle_to(Vector3.UP) < 0.3 and rider.p.distance_to(from) < 22.0, "atropello %s | up again, back on it %.1f m on" % [q[0], rider.p.distance_to(from)])
		if back:
			var at: Vector2 = rider.p
			for k in 240:
				await g.get_tree().physics_frame
			await _snap(t, g, "%s_sigue" % q[0], rider.p, rider.h)
			t._check(who.rider == null or rider.p.distance_to(at) > 0.8, "atropello %s | and rides on" % q[0])
		g.phase = "free"
		g.police.reset()
		who.reset()
	# cleared away in the middle of a fall, nothing is left lying about
	r.neighbour.mobility_chance = 0.0
	g.traffic.clear()
	if g.in_car != null:
		g._exit_car()
	if _start(g, r.neighbour, origins):
		var n = r.neighbour
		var person = n.rider
		n.knock_off(Vector2(8, 0), Vector2(0.4, 0))
		for k in 10:
			await g.get_tree().physics_frame
		n.reset()
		t._check(n.spill == 0.0 and n.rider == null and not person.visible and not person.is_knocked() and is_zero_approx(person.y), "atropello | traffic cleared in mid-fall leaves nobody flying")
	# and the machine on the ground can be taken while its owner lies there: upright under you, and one owner, not two
	young.reset()
	young.wait = 9999.0
	young.chosen = 3
	if _start(g, young, origins):
		var b = young.bike
		var people: int = g.npcs.size()
		young.knock_off(Vector2(9, 0), Vector2(0.4, 0))
		for k in 45:
			await g.get_tree().physics_frame
		var at := Vector2(b.global_position.x, b.global_position.z)
		for q: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			g.player.p = at + q
			g.player.sync()
			if r.nearby() == b:
				break
		var taken: bool = r.nearby() == b and r.interact()
		for k in 30:
			await g.get_tree().physics_frame
		t._check(taken and r.riding == b and b.global_basis.y.angle_to(Vector3.UP) < 0.35 and young.rider == null and young.spill == 0.0 and not young.driver.visible and g.npcs.size() == people + 1, "atropello | the motorbike on the ground can be taken: upright, and its owner once")
		r.dismount()
	else:
		t._check(false, "atropello | nobody came by for the last one")
	r.neighbour.mobility_chance = 0.25
	g.police.reset()
