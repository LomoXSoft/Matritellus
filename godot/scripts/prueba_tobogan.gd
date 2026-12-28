extends RefCounted
var _verts := {}
## how high the figure reaches inside the tower, under its roof
func _reach(t, g, s: Dictionary) -> float:
	var best := -1e9
	for m in g.player.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or m.mesh == null:
			continue
		if not _verts.has(m.mesh):
			_verts[m.mesh] = m.mesh.get_faces()
		var to: Transform3D = m.global_transform
		for k in range(0, _verts[m.mesh].size(), 3):
			var q: Vector3 = to * _verts[m.mesh][k]
			var d: Vector2 = Vector2(q.x, q.z) - s.o
			if absf(d.dot(s.z)) < 0.95 and absf(d.dot(Vector2(s.z.y, -s.z.x))) < 0.95:
				best = maxf(best, q.y)
	return best
## Every slide of the parks used from start to end (tobogan.gd), and the taxi's card when you get out (koke.gd):
## python tools/run_tests.py lote=tobogan   (--window shots: pictures)
func run(t, g) -> void:
	var tb = g.tobogan
	var was: Vector2 = g.player.p
	var cards := [g.hud.obj_tag.text, g.hud.obj_text.text]
	g.phase = "free"
	t._check(tb.sites().size() == 5, "five slides (%d)" % tb.sites().size())
	for s in tb.sites():
		for from in ["steps", "foot"]:
			var z: Vector2 = s.z
			g.player.p = (Vector2(s.up[0].x, s.up[0].z) if from == "steps" else Vector2(s.down[-1].x, s.down[-1].z) + z * 0.9)
			g.player.global_position.y = MapData.foot(g.player.p)
			g.player.sync()
			await t._frames(4)
			g.near_npc = null
			t._check(tb.can(), "%s, by its %s: can be used" % [s.id, from])
			tb.start()
			var top := -1e9
			var jump := 0.0
			var last: Vector3 = g.player.global_position
			var shot := false
			var under := -1e9
			var n := 0
			while tb.riding() and n < 1200:
				await t._frames(1)
				n += 1
				var now: Vector3 = g.player.global_position
				if tb.riding():
					jump = maxf(jump, now.distance_to(last))
				last = now
				top = maxf(top, now.y)
				if from == "steps" and s.roof > 0.0 and n % 3 == 0 and tb.riding():
					under = maxf(under, _reach(t, g, s))
				if t.shots and from == "steps" and tb.riding() and not shot and (int(tb._on.leg) == 1 and float(tb._on.s) > 0.7 or int(tb._on.leg) == 2 and float(tb._on.s) > 1.2):
					var cam_was: Transform3D = g.cam.global_transform
					var x := Vector2(z.y, -z.x)
					var eye: Vector2 = (s.o as Vector2) + z * 3.6 + x * 3.4
					g.cam.global_position = Vector3(eye.x, s.down[0].y + 1.3, eye.y)
					g.cam.look_at(g.player.global_position + Vector3.UP * 0.5)
					await t._shot("tobogan_%s_%d" % [s.id, int(tb._on.leg) if tb.riding() else 9])
					g.cam.global_transform = cam_was
					shot = not tb.riding() or int(tb._on.leg) == 2
					last = g.player.global_position      # (the ride goes on while the picture is taken)
			var ground: float = MapData.foot(g.player.p)
			if from == "steps" and s.roof > 0.0:
				t._check(under < s.roof + 0.02 and under > s.up[-1].y, "%s: the head stays under the roof (%.2f m to spare)" % [s.id, s.roof - under])
			t._check(not tb.riding() and n < 1200, "%s from its %s: comes to its end (%d frames)" % [s.id, from, n])
			t._check(top > s.up[-1].y - 0.12 and jump < 0.9, "%s: up to the platform with no leap (%.2f m)" % [s.id, jump])
			t._check(absf(g.player.global_position.y - ground) < 0.05 and g.player.vis.visible and g.player.get_node_or_null("tobogan") == null, "%s: on your feet on the ground" % s.id)
			var end: Vector2 = g.player.p
			Input.action_press("forward")
			await t._frames(30)
			Input.action_release("forward")
			t._check(g.player.p.distance_to(end) > 0.3, "%s: and off you walk (%.1f m)" % [s.id, g.player.p.distance_to(end)])
	# the taxi: out of the van the card sends you back to it
	var k = g.koke
	var side_was = g.side
	g.in_car = null
	g.side = {"id": "trabajo", "kind": "kokas", "stage": "cliente", "t": 90.0, "t0": 90.0, "cash": 0, "fares": 0, "story": false}
	k._out_t = 0.0
	k._obj_t = 0.0
	k.run_tick(0.1, g.player.p)
	t._check(g.hud.obj_text.text.begins_with(Loc.t("obj_kokas_coche")), "out of the taxi with nobody in it: back to it (%s)" % g.hud.obj_text.text)
	g.side["stage"] = "viaje"
	g.side["to"] = g.player.p + Vector2(200, 0)
	k._obj_t = 0.0
	k.run_tick(0.1, g.player.p)
	t._check(g.hud.obj_text.text.begins_with(Loc.t("obj_kokas_coche")), "and with a fare in it")
	g.side = side_was
	k._out_t = 0.0
	g.trabajos._timer(false)
	g.set_target(null, false)
	g.hud.set_objective(cards[0], cards[1])
	g.player.p = was
	g.player.global_position.y = MapData.foot(was)
	g.player.sync()
