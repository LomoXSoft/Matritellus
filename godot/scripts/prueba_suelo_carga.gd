extends RefCounted
## --selftest --suelo-carga. A normal self-test waits for all faces before opening its menu.
## Requeue them in the same town, including a press and an early switch to gameplay.

func run(t) -> void:
	var g = t.g
	g.menu.close()
	g.phase = "press"
	g._input_lock = 0.0
	g.hud.title_press_in(true)
	MapData._built_n = -1
	MapData._faces_memo.clear()
	MapData.built_gen = 0
	MapData.built_title()
	var count := MapData._pending.size()
	t._check(MapData.built_holding and count > 100, "the town has %d meshes to examine" % count)
	# Same snapshot, no moving actors between reference and incremental passes.
	var reference := MapData._built.duplicate()
	for id in MapData._pending:
		var mi := instance_from_id(id) as MeshInstance3D
		for k in MapData._faces_one(mi)[1]:
			reference[k] = true
	MapData._faces_memo.clear()
	g._physics_process(1.0 / 30.0)
	g._physics_process(1.0 / 30.0)
	t._check(MapData._pending.size() == count and MapData.built_slices == 0,
		"two physics ticks cannot take the frame budget or drain the queue")
	g._process(0.0)
	t._check(MapData.built_slices == 1 and MapData.built_holding and MapData.built_left == 0,
		"press leaves work for another frame")
	g.phase = "free"
	g._process(0.0)
	t._check(MapData.built_holding and MapData.built_left == 0, "early play keeps a bounded budget")
	g.phase = "press"
	while MapData.built_holding and MapData.built_slices < 2000:
		g._process(0.0)
	t._check(not MapData.built_holding and MapData.built_gen == 1 and MapData._scan == null and MapData._pending.is_empty(),
		"all surfaces released and the height generation advanced once")
	t._check(MapData._built == reference,
		"incremental and synchronous cells match (%d, %d), %d slices, longest %.2f ms" % [
			MapData._built.size(), reference.size(), MapData.built_slices, MapData.built_max_ms])
	# Second pass runs at real frame boundaries, so the button time excludes the reference computation.
	MapData._built_n = -1
	MapData._faces_memo.clear()
	MapData.built_gen = 0
	MapData.built_title()
	var event := InputEventScreenTouch.new()
	event.position = Vector2(640, 360)
	event.index = 0
	event.pressed = true
	g.get_viewport().push_input(event, true)
	t._check(g.phase == "title_out" and MapData.built_holding, "touch accepted immediately while the queue is active")
	event.pressed = false
	g.get_viewport().push_input(event, true)
	await t._frames(32)
	t._check(g.phase == "title" and g.menu.visible, "the first touch reaches the menu")
	for i in range(1500):
		if not MapData.built_holding:
			break
		await g.get_tree().process_frame
	t._check(not MapData.built_holding and MapData.built_left == 0 and MapData.built_slices > 1,
		"the live title drains in %d slices, none forced, longest %.2f ms" % [MapData.built_slices, MapData.built_max_ms])
