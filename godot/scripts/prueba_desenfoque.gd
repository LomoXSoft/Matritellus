extends RefCounted
## The soft focus (desenfoque.gd): when there is some and when none, the row in the menu:  run_tests.py lote=desenfoque
## (--window shots: the pictures, and what it costs the graphics card)
func _ms(t, g, n := 60) -> float:
	var rid: RID = g.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	await t._frames(12)
	var s := 0.0
	for i in n:
		await RenderingServer.frame_post_draw
		s += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	RenderingServer.viewport_set_measure_render_time(rid, false)
	return s / n

func _talk(t, g, at) -> void:
	var n = g.named["paca"]
	if at != null:
		n.p = at
		n.sync()
	g.player.p = n.p + Vector2(1.4, 0.3)
	g.player.sync()
	await t._frames(4)
	g.say(n.shown_name(), ["¡Anda! ¿Ande vas tan escopetao? Arrímate, que te cuente una cosa.", "Dos."], n.voice)
	g.talk_npc = n
	n.bark("¡Anda, tú!", 60.0)
	var until: int = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < until and g._talk_t < 1.0:
		await t._frames(1)
	await t._frames(45)

func run(t, g) -> void:
	var F = g.foco_fx
	F.tried = true
	var was = Settings.data.get("foco", 0)
	var was_phase: String = g.phase
	g.menu.close()
	g.phase = "free"
	g.set_time(11.5)
	var rows: Array = (g._menu_page("graphics_adv")["items"] as Array).filter(func(i): return String(i.get("text", "")) == Loc.t("s_foco"))
	t._check(rows.size() == (1 if F.can() else 0) and not Settings.GRAPHICS.has("foco"), "the soft focus has its row where the renderer can draw it (%d), out of the ready-made sets" % rows.size())
	var th: Dictionary = MapData.townhall
	var u := Vector2(th["u"][0], th["u"][1])
	var plaza: Vector2 = Vector2(th["m"][0], th["m"][1]) + Vector2(-u.y, u.x) * 30.0
	var home: Vector2 = g.named["paca"].p
	for id in ["calle", "plaza"]:
		await _talk(t, g, plaza if id == "plaza" else null)
		g.dlg["cool"] = 0.0
		for m in [[false, "no"], [true, "si"]]:
			Settings.data["foco"] = m[0]
			await t._frames(50)
			var on: bool = g.cam.attributes == F.att
			t._check(on == (m[0] and F.can()), "talking in the %s, option %s: %s" % [id, m[1], "soft behind" if on else "all sharp"])
			var words = g.named["paca"]._label
			if words != null:
				t._check(words.no_depth_test and (words._under != null) == on and (not on or words._under.text == words.text), "...and the words over the heads say how far off they are (%s)" % str(words._under != null))
			if t.shots:
				await t._shot("foco_%s_%s" % [id, m[1]])
		if t.shots:              # (one and the other by turns: the card changes its own pace)
			var sums := [0.0, 0.0]
			for turn in 6:
				Settings.data["foco"] = turn % 2 == 1
				await t._frames(50)
				sums[turn % 2] += await _ms(t, g) / 3.0
			print("COSTE charla %s: %.2f ms sharp, %.2f ms soft" % [id, sums[0], sums[1]])
		Settings.data["foco"] = true
		await t._skip_dialog(false)
		await t._frames(60)
		t._check(g.cam.attributes == null, "the talk over, the camera is as it was")
	# standing by
	g.player.p = g._start["p"]
	g.player.sync()
	var was_standby: bool = g.standby_on
	var was_ui: bool = g.hud.play_ui.visible
	g.standby_on = true
	g.hud.play_ui.visible = true
	await t._frames(30)
	g._car_idle_t = g.FOOT_IDLE_SECS - 0.1
	await t._frames(70)
	var soft: bool = g.cam.attributes == F.att
	t._check(not g._car_idle_on or soft == (F.can() and g.cam.global_position.distance_to(g.cam_look) < F.FAR_NONE - 1.0), "standing by: soft round you (%s)" % str([g._car_idle_on, soft]))
	if t.shots and g._car_idle_on:
		var held: float = g._idle_shot_t
		for m in [[false, "no"], [true, "si"]]:
			Settings.data["foco"] = m[0]
			for i in 50:
				g._idle_shot_t = held
				await t._frames(1)
			await RenderingServer.frame_post_draw
			g.get_viewport().get_texture().get_image().save_png("res://shots/foco_reposo_%s.png" % m[1])
	g.standby_on = false
	g._car_idle_on = false
	g._car_idle_t = 0.0
	await t._frames(60)
	t._check(g.cam.attributes == null, "on foot, playing: all sharp")
	# a little scene with its own camera
	var p3: Vector3 = g.player.global_position + Vector3(0, 1.2, 0)
	var shot: Array = [p3 + Vector3(0, 0.8, 4.5), p3 + Vector3(0.6, 0.8, 4.5), p3, p3, 6.0]
	g.escenas.play([shot], null)
	await t._frames(60)
	t._check((g.cam.attributes == F.att) == (F.can() and g.escenas.on), "in a scene of its own camera: soft behind (%s)" % str(g.escenas.on))
	if t.shots:
		await t._shot("foco_escena")
	g.escenas.reset()
	await t._frames(60)
	t._check(g.cam.attributes == null, "the scene over: all sharp")
	g.named["paca"].p = home
	g.named["paca"].sync()
	g.standby_on = was_standby
	g.hud.play_ui.visible = was_ui
	Settings.data["foco"] = was
	await t._frames(60)
	F.tried = false
	g.phase = was_phase
