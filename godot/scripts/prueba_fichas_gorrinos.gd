extends RefCounted
## The two pigs' cards in the Agenda (comunidad.gd cards) and a call that rings until it is answered (barrudo.gd):
## python tools/run_tests.py lote=fichas-gorrinos   (--window shots: pictures)
const Barrudo := preload("res://scripts/barrudo.gd")
const Roster := preload("res://scripts/comunidad.gd")

func run(t, g) -> void:
	var com = g.comunidad
	var was: Dictionary = g.stats.duplicate(true)
	var trust: Dictionary = g.folk.data.duplicate(true)
	g.phase = "free"
	g.stats["epilogo"] = 1
	t._check(com.cards() == Roster.roster(), "no pigs in the Agenda before their yard")
	var counted: int = com.count_met()
	g.stats["epilogo"] = 2
	var all: Array = com.cards()
	t._check(all.slice(-2) == ["chris", "bamboleos"] and all.size() == Roster.roster().size() + 2 and not Roster.roster().has("chris"),
		"with it, two more cards at the end, and the roster as it was")
	com.meet("chris")
	com.meet("bamboleos")
	t._check(com.count_met() == counted, "they do not count as neighbours")
	g.folk.add("chris", 26)
	var card: Dictionary = g._folk_card("chris", Callable(), Callable(), {})
	t._check(not card.locked and card.value_text == "26" and card.area == Loc.t("mob_patio"), "his card: the yard and his trust (%s, %s)" % [card.area, card.value_text])
	if Loc.TX.has("n_chris"):
		t._check(card.text == Loc.t("n_chris") and String(card.confidence_note) == String(Loc.t("amistad_voz_chris")[0]), "his name and what 25 of trust tells: %s" % card.confidence_note)
	if t.shots:
		g._open_pause()
		g.menu.open("com_folk")
		for _i in 900:
			if not g.gacha._studio and g.gacha.thumbs.has("bamboleos"):
				break
			await t._frames(1)
		g.menu.rebuild()
		t._check(g.gacha.thumbs.has("chris") and g.gacha.thumbs.has("bamboleos"), "both have their photo")
		for k in 2:
			g.menu.libreta._select(Roster.roster().size() + k)
			await t._shot("agenda_gorrino_%d" % k)
		g._close_pause()
		g.menu.close()
	# the phone: seconds and a bar only when they will give up
	for left in [9.5, -1.0]:
		g.phone_call = {"npc": "paca", "say": ["…"], "plain": true, "ring": 99.0, "on": false}
		if left > 0.0:
			g.phone_call["left"] = left
		var who = g.named["paca"]
		g.hud.phone(true, who.shown_name(), Loc.t("ph_incoming"), who.look_data)
		await t._frames(12)
		var p = g.hud.phone_panel
		if left > 0.0:
			t._check(p._shown_time.ends_with(" s") and p.remaining > 0.0, "a call that waits counts down (%s)" % p._shown_time)
		else:
			t._check(p._shown_time == "" and p.remaining < 0.0, "one that rings until answered shows no seconds")
			await t._shot("llamada_sin_cuenta")
		g.phone_call = null
		g.hud.phone(false)
		await t._frames(4)
	g.stats = was
	g.folk.data = trust
	com.rebase()
