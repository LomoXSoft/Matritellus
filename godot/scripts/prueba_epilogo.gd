extends RefCounted
## The sign, the way out and the patio of your house for the epilogue (casa_dentro.gd set_epilogo, casa_patio.gd):
## python tools/run_tests.py lote=epilogo
const E := preload("res://scripts/casa_estado.gd")
const Plan := preload("res://scripts/plano_muebles.gd")
var c

func at(x: float, z: float) -> Vector2:
	return c.INSIDE + Vector2(x, z)

func _wall(space: PhysicsDirectSpaceState3D, a: Vector2, b: Vector2, up := 0.7) -> bool:
	return not space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(a.x, c.level + up, a.y), Vector3(b.x, c.level + up, b.y), 1)).is_empty()

func _names() -> Array:
	return c.rooms().map(func(r): return r[0])

func run(t, g) -> void:
	c = g.casa
	var was_state: int = c.state
	var was_p: Vector2 = g.player.p
	g.menu.close()
	g.phase = "free"
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var fl = null
	for f in g.flowers:
		if String(f.get("id", "")) == "casa":
			fl = f
	t._check(fl != null and bool(fl.get("hidden", false)) and c.epilogo == 0, "its hidden saffron is registered from the start")
	# nothing of it before the upper floor
	c.set_state(4)
	c.set_epilogo(2)
	t._check(_names() == ["sala", "bano", "salon"] and c.senal_spot == Vector2.ZERO and c.patio_door == Vector2.ZERO and not fl.node.is_visible_in_tree(), "nothing of it in the fourth state (%s)" % [_names()])
	c.set_epilogo(0)
	c.set_state(5)
	await t._frames(3)
	t._check(_names() == ["sala", "bano", "salon", "escalera", "arriba"] and c.senal_spot != Vector2.ZERO and c.patio_door == Vector2.ZERO and c.gorrinera == Rect2() and c.estados[4].patio == null,
		"with the upper floor, the loose bricks and nothing else")
	g._use_door(true, c)
	await t._frames(10)
	for stage in [0, 1]:
		c.set_epilogo(stage)
		await t._frames(3)
		var open := ""
		for x: float in [-2.6, -1.6, -0.77, 0.2, 1.0, 2.2, 3.1, 3.75, 4.2, 6.2]:
			if not _wall(space, at(x, 5.0), at(x, 6.9), 1.0) and not _wall(space, at(x, 5.0), at(x, 6.9), 0.55):
				open += " %.2f" % x
		t._check(open == "" and not fl.node.is_visible_in_tree(), "stage %d: the back wall is whole%s" % [stage, open])
	t._check(c.gorrinera.has_point(c.gorrino_at) and c.gorrinera.encloses(c.gorrinos_area) and absf(c.hueco_at.x - c.gorrino_at.x) < 0.15 and c.estados[4].patio != null and not _names().has("patio"),
		"stage 1: the sty is behind the hole, and no way to it")
	var t0 := Time.get_ticks_usec()
	c.set_epilogo(2)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	g.muebles._rebuild_home()
	await t._frames(3)
	var draws := 0
	var out_air := 0
	for m in c.estados[4].find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).layers == 1:
			out_air += 1
		draws += (m as MeshInstance3D).mesh.get_surface_count()
	print("EPILOGO: built again in %.0f ms; %d meshes, %d of them in the open air, %d pieces" % [ms, draws, out_air, c.estados[4].pieces])
	t._check(_names().slice(5) == ["patio", "gorrinera"] and fl.node.is_visible_in_tree() and out_air > 5 and out_air < 60, "stage 2: the patio and the sty are two rooms more")
	# floors level, no field through them
	var bad := ""
	for x in range(-26, 43, 4):
		for z in range(65, 104, 4):
			var q := at(x / 10.0, z / 10.0)
			if absf(MapData.foot(q) - c.level) > 0.01 or MapData.height(q) > c.level - 0.005:
				bad += " (%.1f, %.1f: %.2f, field %.2f)" % [x / 10.0, z / 10.0, MapData.foot(q) - c.level, MapData.height(q) - c.level]
	t._check(bad == "", "its floor is level and over the field" + bad.left(300))
	# all round it stops you
	bad = ""
	for w in [[at(1, 8), at(1, 11)], [at(-1.5, 9.9), at(-1.5, 11.2)], [at(-2, 7), at(-3.4, 7)], [at(3.5, 8), at(5, 8)], [at(2, 8), at(2, 5.7)], [at(-2, 7), at(-2, 5.7)], [at(1, 7.5), at(-1.4, 7.5)], [at(1, 10), at(-0.6, 10)], [at(-2.2, 9.0), at(-2.2, 10.1)], [at(-1.3, 10.1 - 0.35), at(-2.2, 10.1 - 0.35)]]:
		if not _wall(space, w[0], w[1]):
			bad += " %s" % [w[1] - c.INSIDE]
	t._check(bad == "", "its walls, the low one and the corner's boards stop you" + bad)
	# out by the door, through the wicket, up to the corner, and back
	fl["gone"] = true
	var trip := [[c.patio_door, "sala"], [c.patio_spawn, "patio"], [at(1.6, 8.6), "patio"], [c.cancela_spot, "patio"], [at(-0.95, 9.1), "gorrinera"], [at(-1.35, 9.4), "gorrinera"], [at(-0.95, 9.1), "gorrinera"], [c.cancela_spot, "patio"], [c.patio_spawn, "patio"], [at(3.75, 5.0), "sala"]]
	g.player.p = at(3.75, 4.6)
	await t._frames(4)
	bad = ""
	var near := 99.0
	var gate := 0.0
	for s in trip:
		var short: float = await t._walk_at(s[0], 3.0)
		if short > 0.35 or String(c.room_at(g.player.p)["name"]) != s[1]:
			bad += " %s (%.1f m short, in %s)" % [(s[0] as Vector2) - c.INSIDE, short, c.room_at(g.player.p)["name"]]
		near = minf(near, g.player.p.distance_to(c.saffron_spot))
		gate = minf(gate, (c.estados[4].patio["gate"] as Node3D).rotation.y)
	t._check(bad == "" and gate < -1.0, "you walk out to the patio, into the sty and back (the wicket opens %.1f)%s" % [gate, bad])
	fl["gone"] = false
	# the saffron: at hand from inside the sty, and from nowhere else (1.26 m)
	var far := 99.0
	for r: Array in c.rooms():
		if r[0] != "gorrinera":
			far = minf(far, c.saffron_spot.distance_to((c.saffron_spot as Vector2).clamp(c.INSIDE + Vector2(r[1], r[3]), c.INSIDE + Vector2(r[2], r[4]))))
	t._check(near < 1.2 and far > 1.4 and not c.gorrinos_area.grow(0.3).has_point(c.saffron_spot), "its saffron is reached from the sty (%.2f m) and only from it (%.2f m)" % [near, far])
	# the furniture's plan reads it as it is
	var plan := Plan.new()
	plan.build(c)
	var pr: Dictionary = plan.rooms.patio
	t._check(pr.grid == Vector2i(9, 8) and pr.blocks.is_empty() and plan.faces("patio").all(func(f): return not f.solid.is_empty()), "the patio is clear for furniture: %s cells, %d taken, its four walls known" % [pr.grid, pr.blocks.size()])
	var close := ""                                # (Sistemas: its ways in 0.4 m or more from anything solid, or no furniture could be set down there)
	for q in [["sala", c.patio_door], ["patio", c.patio_spawn], ["patio", c.cancela_spot]]:
		var rm: Dictionary = plan.rooms[q[0]]
		var o: Vector2 = q[1] - c.INSIDE
		var d := minf(minf(o.x - rm.area.position.x, rm.area.end.x - o.x), minf(o.y - rm.area.position.y, rm.area.end.y - o.y))
		for b: Rect2 in rm.blocks:
			d = minf(d, o.distance_to(o.clamp(b.position, b.end)))
		if d < 0.4:
			close += " %s %.2f" % [q[0], d]
	t._check(close == "", "its ways in are clear of the walls" + close)
	g.indoors = false                              # (and the plan made with you out in the street is the same)
	await t._frames(3)
	var outside := Plan.new()
	outside.build(c)
	var same: bool = str(outside.faces("patio")) == str(plan.faces("patio")) and str(outside.faces("sala")) == str(plan.faces("sala"))
	var unseen: bool = c.estados[4].aire.all(func(n): return (n as MeshInstance3D).layers == 0 if n is MeshInstance3D else not n.visible)
	g.indoors = true
	await t._frames(3)
	t._check(same and unseen, "with you in the street the patio is out of sight (%s) and the plan the same (%s)" % [unseen, same])
	var moved: int = g.muebles.state.items.filter(func(i): return i.room == "").size()
	print("EPILOGO: %d pieces in storage with the usual furniture" % moved)
	_furniture(t, g)
	# back and forth
	c.set_state(3)
	await t._frames(2)
	t._check(c.patio_spawn == Vector2.ZERO and not fl.node.is_visible_in_tree(), "and it goes with the state")
	c.set_state(5)
	c.set_epilogo(1)
	c.set_epilogo(2)
	await t._frames(2)
	var shown := 0
	for e in c.estados:
		if e.visible and (e.body as StaticBody3D).collision_layer == 1:
			shown += 1
	t._check(shown == 1 and c.estados.size() == 5 and c.patio_spawn != Vector2.ZERO, "one house at a time")
	if OS.get_cmdline_user_args().has("--fotos-epilogo"):
		await _pictures(t, g, fl)
	g._use_door(false, c)
	c.set_epilogo(0)
	c.set_state(was_state)
	g.player.p = was_p
	await t._frames(3)

## A piece of furniture set down in the patio, by the way the story goes there (Sistemas's fondo_casa.gd and muebles.gd),
## and still there when the game is loaded again
func _furniture(t, g) -> void:
	var stats: Dictionary = g.stats
	g.stats = stats.duplicate(true)
	g.stats.epilogo = 2
	g.fondo_casa.data().estado = 5
	g.fondo_casa._apply()
	var s = g.muebles
	s.restore()
	var at_story: bool = c.state == 5 and c.epilogo == 2
	var items: Array = s.state.items.duplicate(true)
	var pot := -1
	for i in items.size():
		if items[i].sku == "maceta":
			pot = i
	var said := "no pot"
	if pot >= 0:
		var uid: int = items[pot].uid
		items[pot].merge({"room": "patio", "x": 5, "z": 6, "turn": 0}, true)
		items[pot].erase("original")
		said = s.plan.validate(items[pot], items)
		if said == "":
			s.state.items = items
			g.stats = g.stats.duplicate(true)                 # (as a loaded game: another dictionary, everything made again)
			c.set_state(0)
			g.fondo_casa._apply()
			s.restore()
			var there: Array = s.state.items.filter(func(q): return int(q.uid) == uid)
			said = String(there[0].room) if there.size() == 1 else "gone"
			if said == "patio":
				said = "ok" if s.models.has(uid) and c.room_at(Vector2(s.models[uid].global_position.x, s.models[uid].global_position.z)).name == "patio" and s.models[uid].find_children("*", "MeshInstance3D", true, false).all(func(m): return m.layers == 1) else "not drawn there"
	t._check(at_story and said == "ok", "a pot set down in the patio is there, in the sun, after loading (story's way %s, %s)" % [at_story, said])
	g.stats = stats
	s.restore()
	c.set_state(5)
	c.set_epilogo(2)

## the pictures for the user; the corner of the saffron is never one of them (its flower is put out of sight for all)
func _pictures(t, g, fl) -> void:
	t.shots = true
	g.phase = "selfshot"
	g.hud.visible = false
	fl.node.visible = false
	g.player.p = at(9.6, 2.2)
	var bed := [-10, -12, -13]
	var views := [
		[0, "senal_cama", Vector3(0.6, 1.75, 1.4), Vector3(-0.5, 0.9, 6.0), 60.0, 12.0, true], [0, "senal", Vector3(-0.2, 1.45, 3.4), Vector3(-0.75, 0.85, 6.0), 55.0, 12.0, false], [0, "senal_cerca", Vector3(-0.6, 0.95, 4.9), Vector3(-0.77, 0.56, 6.0), 55.0, 12.0, false],
		[1, "hueco", Vector3(-0.2, 1.45, 3.4), Vector3(-0.75, 0.85, 6.0), 55.0, 12.0, false], [1, "hueco_cerca", Vector3(-0.62, 0.95, 5.05), Vector3(-0.78, 0.54, 6.2), 55.0, 12.0, false], [1, "hueco_dentro", Vector3(-0.68, 0.68, 5.75), Vector3(-0.78, 0.45, 7.2), 70.0, 12.0, false], [1, "hueco_noche", Vector3(-0.62, 0.95, 5.05), Vector3(-0.78, 0.54, 6.2), 55.0, 23.0, false],
		[2, "portezuela", Vector3(-0.2, 1.45, 3.4), Vector3(-0.75, 0.85, 6.0), 55.0, 12.0, false], [2, "portezuela_cama", Vector3(0.6, 1.75, 1.4), Vector3(-0.5, 0.9, 6.0), 60.0, 12.0, true], [2, "sala", Vector3(0.9, 2.1, 1.6), Vector3(3.7, 1.0, 6.0), 62.0, 12.0, true], [2, "portillo", Vector3(3.2, 1.65, 3.2), Vector3(3.8, 1.1, 6.4), 65.0, 12.0, true],
		[2, "patio", Vector3(3.85, 3.6, 9.4), Vector3(0.6, 0.6, 8.0), 75.0, 12.0, true], [2, "patio_sur", Vector3(3.0, 1.7, 6.9), Vector3(0.6, 1.9, 10.4), 85.0, 12.0, true], [2, "patio_casa", Vector3(0.2, 1.7, 10.0), Vector3(2.6, 1.5, 6.4), 85.0, 12.0, true],
		[2, "gorrinera", Vector3(0.9, 2.3, 9.0), Vector3(-1.8, 0.4, 7.9), 72.0, 12.0, true], [2, "gorrinera_hueco", Vector3(-1.2, 1.5, 8.6), Vector3(-0.9, 0.5, 6.4), 65.0, 12.0, true], [2, "cancela", Vector3(1.7, 1.6, 8.6), Vector3(-0.6, 0.6, 9.0), 60.0, 12.0, true], [2, "patio_noche", Vector3(3.85, 3.6, 9.4), Vector3(0.6, 0.6, 8.0), 75.0, 23.0, true]]
	for v in views:
		c.set_epilogo(v[0])
		g.set_time(v[5])
		g.muebles._rebuild_home()
		for u in bed:
			if g.muebles.models.has(u):
				g.muebles.models[u].visible = v[6]
		g.cam.position = c.transform * (v[2] as Vector3)
		g.cam.look_at(c.transform * (v[3] as Vector3))
		g.cam.fov = v[4]
		await t._frames(40)
		await t._shot("epilogo_%d_%s" % [v[0], v[1]])
	# as the game's own camera has it, with you in it
	g.phase = "free"
	g.set_time(12.0)
	c.set_epilogo(2)
	for q in [["juego_patio", at(2.0, 8.2)], ["juego_gorrinera", at(-1.0, 8.6)], ["juego_sala", at(2.6, 4.2)]]:
		g.player.p = q[1]
		g.player.h = -PI / 2.0
		g.player.sync()
		await t._frames(120)
		await t._shot("epilogo_%s" % q[0])
	fl.node.visible = true
	g.hud.visible = true
	t.shots = false
