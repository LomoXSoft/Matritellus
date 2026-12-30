extends RefCounted
## Run only under --selftest. Test the actual gates immediately before and
## after their boundaries. A menu jump only tests access, never completion.
var g
var t
var rate: int

func run(test, game) -> bool:
	t = test
	g = game
	g.menu.close()
	await t._frames(20)
	var original: float = g.day_seconds
	var stats: Dictionary = g.stats.duplicate(true)
	var start: int = g.si
	for scale in [30, 10, 6, 3, 1]:
		rate = scale
		g.day_seconds = 86400.0 / scale
		print("RELOJ escala=", scale)
		g.stats = stats.duplicate(true)
		g.si = start
		g.day_n = 0
		g.weekday = 0
		g.set_time(9.0)
		await preload("res://scripts/prueba_registro.gd").new().run(t)
		g.phase = "free"
		g.hud.play_ui.visible = true
		g.si = g._idx("tbc")
		t._check(_calendar(), "Weekly calendar completed")
		t._check(_calls(), "Story calls completed")
		g.stats = stats.duplicate(true)
		g.day_n = 0
		g.weekday = 0
		g.set_time(9.0)
		g._auto_due = false
		await t._llamadas_checks()
		print("RELOJ fin calendario=", scale)
	# Exercise the dev-menu starts independently of the fresh-game checks.
	for scale in [30, 10, 6, 3, 1]:
		g.day_seconds = 86400.0 / scale
		print("ACCESOS escala=", scale)
		g.stats = stats.duplicate(true)
		g.day_n = 0
		g.weekday = 0
		g.set_time(9.0)
		g.phase = "free"
		g.llamadas.reset()
		if g.phone_call != null:
			g._hang_up()
		await t._dev_side_checks()
		print("ACCESOS fin=",scale)
	g.day_seconds = original
	return true

func _calendar() -> bool:
	var hour: float = g.day_seconds / 24.0
	var market = g.eventos.get_event("mercao")
	var counts := {"jamon":0,"juani":0,"javi":0,"centro":0,"mercao":0,"recress":0,"trapos":0,"bragas":0,"recao":0}
	var shortest := INF
	var longest := 0.0
	g.stats["uc_done"] = true
	g.stats["careta_done"] = true
	g.stats["careta_dia"] = 0
	g.stats.erase("trapos")
	g.stats["vizum"] = 0
	g.stats["vizum_h"] = 0.0
	market.off = false
	g.stats["recao_elegido"] = 1
	# Half-minute offsets avoid testing 11:59:59.999 as noon.
	for minute in range(7 * 1440):
		g.day_n = minute / 1440
		g.weekday = g.day_n
		g.clock = (minute % 1440 + 0.5) / 60.0
		if g._ham_hours(): counts.jamon += 1
		if g.juani.night(): counts.juani += 1
		if g.javi.delivery_day() and g.world.asador.open_at(g.weekday,g.clock): counts.javi += 1
		if g.world.centro_dia.open_at(g.weekday,g.clock): counts.centro += 1
		if market.open(): counts.mercao += 1
		if market.bragas._due(): counts.bragas += 1
		if market.recao._wanted() and g.clock >= market.recao.CALL_FROM: counts.recao += 1
		if g.recress.open_hours(g.clock): counts.recress += 1
		if g.trapos._morning(): counts.trapos += 1
		if minute < 1440:
			g.clock = minute / 60.0
			var remain: float = g.firmas_deadline()[1] - g._now_h()
			shortest = minf(shortest, remain)
			longest = maxf(longest, remain)
	market.off = true
	print("VENTANAS ",rate," min=",counts," firmas_s=",shortest * hour,"..",longest * hour)
	t._check(counts.jamon == 240 and counts.javi == 1080 and counts.juani == 4200, "Ham, chicken and night camera")
	t._check(counts.centro == 2730 and counts.recress == 4620, "Day centre and arcade")
	t._check(counts.mercao == 900 and counts.bragas == 240 and counts.recao == 240, "Market and both Tuesday call windows")
	t._check(counts.trapos == 1440 and shortest >= 5.0, "Furniture mornings and shortest signature deadline")
	g.day_n = 6
	g.weekday = 6
	g.set_time(23.5)
	g._advance_clock(hour)
	t._check(g.day_n == 7 and g.weekday == 0 and is_equal_approx(g.clock,0.5), "Sunday night to Monday")
	g.stats["slept_h"] = g.llamadas.now() - g.SLEEP_EVERY + 1.0 / hour
	var blocked: bool = not g._nap_ready()
	g._advance_clock(2.0)
	t._check(blocked and g._nap_ready(), "Bed cooldown expires at 24 town hours")
	g.set_time(9.0)
	g._auto_due = false
	g._advance_clock(0.0)
	g._advance_clock(hour - 1.0)
	var early: bool = g._auto_due
	g._advance_clock(2.0)
	t._check(not early and g._auto_due, "Autosave becomes due at the two-hour boundary")
	g._auto_due = false
	var deliver: Dictionary = g.steps[g._idx("deliver")]
	t._check(deliver.time == 150.0 and g.koke.START == 60.0 and g.trabajos.FIELD_TIME == 150.0 and g.sabotaje.LOSE_FOR == 30.0, "Oil, taxi, field and pursuit keep real seconds")
	return true

func _calls() -> bool:
	g.day_n = 2
	g.weekday = 2
	g.stats = {}
	g.plataforma.quiet_test = false
	g.careta.quiet_test = false
	var hour: float = g.day_seconds / 24.0
	for spec in [
		[g.fondo_casa, "puente_h", g.fondo_casa.CALL_AFTER_H, "casa_paca_call", {}],
		[g.koke, "vizum_h", g.koke.CALL_AFTER_H, "koke_call", {"vizum":1}],
		[g.xandro, "koke_done_h", g.xandro.CALL_AFTER_H, "xandro_call", {"koke_ok":true}],
		[g.eco, "eco_seen", g.eco.CALL_AFTER_H, "eco_call", {"xandro_won":true}],
		[g.plataforma, "est_seen", g.plataforma.CALL_AFTER_H, "est_call", {"eco_done":true}],
		[g.careta, "ju_done_h", 1.0, "careta_call", {"ju_done":true}],
		[g.trapos, "", 0.0, "trapos_call", {"careta_done":true,"careta_dia":1,"uc_done":true}]
	]:
		var owner = spec[0]
		g.stats = spec[4].duplicate(true)
		g.set_time(8.0 - 1.0 / hour)
		if owner != g.trapos:
			g.stats[spec[1]] = 56.0 - spec[2]
			owner._rung = "" if owner == g.plataforma else false
		g.llamadas.reset()
		g.llamadas.tick(true)
		_tick(owner)
		var early: bool = g.phone_call != null or g.llamadas.pending()
		g._advance_clock(2.0)
		_tick(owner)
		var name: String = "" if g.phone_call == null else g.phone_call.get("lines","")
		t._check(not early and name == spec[3], "1:%d %s at boundary (got %s, early %s)" % [rate,spec[3],name,early])
		if g.phone_call != null:
			g._hang_up()
		g.llamadas.reset()
	return true

func _tick(owner) -> void:
	if owner == g.trapos:
		owner.tick()
	else:
		owner.tick(2.0)

# Start each of the opening chapters at its own checkpoint. The road test
# uses the GPS distance, not a claim that the test drove the whole route.
func opening(test, game) -> bool:
	t = test
	g = game
	g.menu.close()
	await t._frames(20)
	g.save_prefix = "user://selftest_reloj_"
	g.slot = 0
	g.start_game(0)
	g.fondo_casa.ocio_quiet = true
	await t._frames(18)
	var pos: Vector2 = g.places.coop_yard.p
	MapData.set_route_target(g.places.kiosk.p)
	MapData.update_route(pos)
	var meters := 0.0
	for point in MapData.route_pts:
		meters += pos.distance_to(point)
		pos = point
	MapData.clear_route()
	t._check(meters > 0.0, "GPS route from the cooperative to the kiosk")
	for scale in [30,10,6,3,1]:
		print("INICIO escala=",scale)
		g.day_seconds = 86400.0 / scale
		g.phase = "play"
		g.firmas = null
		g.side = null
		g.set_time(9.0)
		g.begin_step(g._idx("paca"))
		t._check(g.target_npc == g.named.paca and not g.in_mission(), "Paca offers the oil mission before acceptance")
		g.begin_step(g._idx("loli"))
		t._check(g.target_npc == g.named.loli and g.in_mission(), "Accepted oil mission sends player to Loli")
		g.begin_step(g._idx("deliver"))
		var limit: float = g.timer
		var clock: float = g.clock
		await t._frames(60)
		var elapsed: float = limit - g.timer
		t._check(absf(elapsed - 2.0) < 0.1 and absf((g.clock-clock)*g.day_seconds/24.0 - elapsed) < 0.06, "Delivery clock counts real seconds")
		print("ACEITE rate=",scale," m=",meters," limit=",limit," margin30=",limit-2.0-meters*3.6/30.0," margin40=",limit-2.0-meters*3.6/40.0)
		g.begin_step(g._idx("maruja"))
		t._check(g.target_npc == g.named.maruja, "Wake starts with Maruja")
		g.begin_step(g._idx("wake"))
		t._check(g.target == g.places.tanatorio_puerta.p and g.steps[g.si].passenger == "maruja", "Passenger and wake destination")
		g.set_time(23.95)
		g.begin_step(g._idx("sleep"))
		await t._skip_dialog()
		var old_day: int = g.day_n
		g._wake_up(true)
		await t._frames(6)
		t._check(g.day_n == old_day + 1 and absf(g.clock-8.0) < 0.01 and g.steps[g.si].id == "call" and g.phone_call != null, "Wake next morning with the telephone ringing")
		if g.phone_call != null:
			g._answer_call()
			await t._skip_dialog()
		t._check(g.target_npc == g.named.josefa, "The morning call leads to Josefa")
		g.begin_step(g._idx("alberto"))
		t._check(g.target_npc == g.named.alberto, "Bridge starts with Alberto")
		g.set_time(16.5)
		g.begin_step(g._idx("firmas"))
		t._check(g.firmas.need == 5 and is_equal_approx(g.firmas.until - g._now_h(), 5.0), "Five hours at shortest signing window")
		g._advance_clock(g.day_seconds * 4.99 / 24.0)
		t._check(g._now_h() < g.firmas.until, "Still on time just before nightfall")
		g._advance_clock(g.day_seconds * 0.02 / 24.0)
		t._check(g._now_h() > g.firmas.until, "Deadline is crossed after nightfall")
	return true
