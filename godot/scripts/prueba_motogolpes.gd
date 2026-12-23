extends RefCounted
## What a tester missed on two wheels (23 Dec 2026): saffron, people in the way, being thrown off, back to a lent bike.
const Youth = preload("res://scripts/jovenes.gd")
const Salto = preload("res://scripts/prueba_saltomoto.gd")
const AT := Vector2(-105,-1610)            # the open ground of the ramp tests
var salto := Salto.new()

func _box(g, p: Vector2, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	body.add_child(mi)
	g.add_child(body)
	body.global_position = MapData.at(p, size.y * 0.5)
	return body

func _ride(t, g, index: int, speed: float, frames: int, until: Callable) -> void:
	salto._mount(t, g, index, AT, PI, speed)
	Input.action_press("forward")
	for k in frames:
		await g.get_tree().physics_frame
		if until.call():
			break
	Input.action_release("forward")

func _up_again(t, g) -> bool:
	for k in 260:
		await g.get_tree().physics_frame
		if not g.player.is_knocked():
			break
	await t._frames(3)
	var from: Transform3D = g.player.global_transform.translated(Vector3.UP * 0.25)
	return not g.player.is_knocked() and not g.player.knock_over and not g.player.test_move(from, Vector3.UP * 0.05, null, 0.02, true)

func run(t, g) -> void:
	var r = g.recadera
	g.menu.close()
	g.phase = "free"
	g.set_time(12.25)
	g.set_rain(false, 1e9)
	g.chavisca = false
	g.dev_blind = true
	g.traffic.clear()
	g.traffic.max_cars = 0
	g.player.show()
	await t._frames(8)

	# names: a girl's name for a girl, in every set of clothes
	var bad := []
	var women: Array = Loc.t("nombres_adult_f")
	for i in 480:
		var look: Dictionary = g.street_look(i)
		if look.has("youth_style"):
			var voice: String = g.NEIGHBOUR_VOICES[g.NEIGHBOUR_MIX[i % g.NEIGHBOUR_MIX.size()]]
			if (look.youth_style in Youth.GIRLS) != voice.ends_with("_f"):
				bad.append(i)
	t._check(bad.is_empty(), "young looks and voices agree %s" % [bad])
	var seen := 0
	var wrong := []
	for n in g.npcs:
		if n.id == "" and n.look_data.has("youth_style"):
			seen += 1
			var name_now: String = g.generic_name(n)
			if (name_now in women) != (n.look_data.youth_style in Youth.GIRLS):
				wrong.append(name_now)
	t._check(seen >= 8 and wrong.is_empty(), "%d young people in the street with a name that fits %s" % [seen, wrong])

	# saffron under the wheels, on a motorbike and on a bicycle
	for index in [10, 0]:
		var node := Node3D.new()
		g.add_child(node)
		g.flowers.append({"p": AT + Vector2(0.5, -6), "node": node})
		var had: int = g.saffron
		await _ride(t, g, index, 5.0, 150, func(): return g.saffron > had)
		t._check(g.saffron == had + 1 and r.riding != null, "saffron picked riding %s" % r.bikes[index].model)
		r.dismount(false)
		r.bikes[index].global_transform = r.parking[index]

	# somebody in the way, fast and at walking pace
	var who = g.spawn_neighbour(AT + Vector2(0.1, -8), true)
	var bumped: int = g.bumped
	await _ride(t, g, 10, 10.0, 120, func(): return who.state == "fly")
	t._check(who.state == "fly" and g.bumped == bumped + 1 and r.riding != null and r.speed > 3.0, "run over by a motorbike")
	r.dismount(false)
	who.state = "idle"
	g.npcs.erase(who)
	who.queue_free()
	who = g.spawn_neighbour(AT + Vector2(0.1, -4), true)
	salto._mount(t, g, 10, AT, PI, 0.0)
	Input.action_press("forward")
	for k in 60:
		r.speed = minf(r.speed, 2.0)
		await g.get_tree().physics_frame
	Input.action_release("forward")
	t._check(who.state != "fly" and g.bumped == bumped + 1, "only shoved aside at walking pace")
	r.dismount(false)
	g.npcs.erase(who)
	who.queue_free()
	g.police.clear() if g.police.has_method("clear") else null

	# a house wall: slow stops you, fast throws you back
	var wall := _box(g, AT + Vector2(0,-9), Vector3(7,5,0.3))
	await t._frames(2)
	var thrown: int = r.thrown
	salto._mount(t, g, 10, AT + Vector2(0,-5.5), PI, 0.0)
	Input.action_press("forward")
	for k in 90:
		r.speed = minf(r.speed, 4.0)
		await g.get_tree().physics_frame
	Input.action_release("forward")
	t._check(r.riding != null and r.thrown == thrown and r.speed < 0.6, "a slow bump only stops the bike")
	r.dismount(false)
	await _ride(t, g, 12, 14.0, 120, func(): return g.player.is_knocked())
	t._check(r.thrown == thrown + 1 and r.riding == null and g.player.is_knocked() and not g.player.knock_over, "thrown back off a wall")
	await t._frames(9)
	await salto._photo(t, g, "golpe_pared", Vector3(5.5,1.9,3.0))
	var fine: bool = await _up_again(t, g)
	t._check(fine and g.player.p.y > AT.y - 9.0 and r.bikes[12].visible, "up again on this side of the wall")
	var b = r.bikes[12]
	var gap: float = g.player.global_position.distance_to(b.global_position)
	var to: Vector3 = b.global_position - g.player.global_position
	for k in 120:                              # (a few steps back to it)
		if r.nearby() == b:
			break
		to = b.global_position - g.player.global_position
		g.player.walk(Vector2(to.x, to.z).normalized(), 3.0)
		await g.get_tree().physics_frame
	t._check(gap < 5.0 and r.nearby() == b, "a few steps and the bike can be taken again (%.1f m)" % gap)
	# along the wall at a slant: no fall
	thrown = r.thrown
	salto._mount(t, g, 10, AT + Vector2(-2.5,-8.0), PI * 0.5 + 0.3, 9.0)
	Input.action_press("forward")
	await t._frames(20)
	Input.action_release("forward")
	t._check(r.thrown == thrown, "no fall when brushing along a wall")
	r.dismount(false)
	wall.queue_free()

	# a low thing (a bench, a parked car): over the top and down behind it
	var low := _box(g, AT + Vector2(0,-9), Vector3(4,1.3,1.7))
	await t._frames(2)
	await _ride(t, g, 12, 14.0, 120, func(): return g.player.is_knocked())
	t._check(g.player.is_knocked() and g.player.knock_over, "thrown over a low obstacle")
	await t._frames(14)
	await salto._photo(t, g, "golpe_vuelo", Vector3(6.5,1.7,1.5))
	fine = await _up_again(t, g)
	t._check(fine and g.player.p.y < AT.y - 9.8, "landed clear behind it (%.1f m on)" % (AT.y - g.player.p.y))
	# the same with a second wall behind: no room, so back this way
	var behind := _box(g, AT + Vector2(0,-12), Vector3(9,5,0.4))
	await t._frames(2)
	await _ride(t, g, 12, 14.0, 120, func(): return g.player.is_knocked())
	fine = await _up_again(t, g)
	t._check(fine and g.player.p.y > AT.y - 12.0, "never thrown through a wall (%.1f)" % (AT.y - g.player.p.y))
	behind.queue_free()

	# a lent bike is waiting for you
	await _ride(t, g, 10, 12.0, 120, func(): return g.player.is_knocked())
	var loan = r.bikes[10]
	var waited := 0
	for k in 300:
		await g.get_tree().physics_frame
		if not r.remount(loan):
			break
		waited += 1
		if r.riding == loan:
			break
	t._check(waited > 20 and r.riding == loan, "back on the lent bike after the fall")
	r.dismount(false)
	low.queue_free()
	for i in [0, 10, 12]:
		r.bikes[i].global_transform = r.parking[i]
