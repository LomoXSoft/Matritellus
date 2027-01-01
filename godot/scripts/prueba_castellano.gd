extends RefCounted
## Neutral Spanish, «Español (castellano)» (the user, 24 Dec 2026): loc_cas.gd over the Manchego of loc.gd. Fails when a
## Manchego text is new or has changed since its Castilian was written (tools/cas_visto.json): then
## python tools/cas_merge.py --draft lote.json, read it, and merge it.

const NAMES := ["n_", "nombres_", "motes_", "ar_q_"]          # (names and nicknames, and the radio's quiz about local words)
var _fmt := RegEx.create_from_string("%(?:\\.\\d+)?[sdf%]|<[a-z_]+>|\\{[A-Za-z_]+\\}")
var _pairs := RegEx.create_from_string("\\{[^{}|]*\\|[^{}|]*\\}|\\[\\[[^\\[\\]|]*\\|[^\\[\\]|]*\\]\\]")
## (what no Castilian text has: «tó», «pa», «ná», «te se», «aluego»... and participles in -ao; El Mercao', Prao and Ángelus el Resucitao are names)
var _local := RegEx.create_from_string("(?i)(?<![\\p{L}'’])(t[óo]a?s? (?=el|la|lo)|tó|toas?|ná|pa|pal|mu(?= \\p{L})|tiés?|naide|aluego|toavía|entoavía|enga|semos|viacé|viacerme|paece[ns]?|arradio|afotos?|golismea\\w*|te se|me se|míalo|míala|usté|verdá)(?![\\p{L}])|(?<![\\p{L}])(?!bacalao|cacao|wenceslao|ssao|anaranjao|(?-i:Resucitao)|mercao|prao|mao(?![\\p{L}]))\\p{L}+[aá]o(?![\\p{L}])|\\p{L}['’](?:á|é|an|as|ha)(?![\\p{L}])")

func _flat(v, out: PackedStringArray) -> void:
	if v is String:
		out.append(v)
	elif v is Array:
		for x in v:
			_flat(x, out)

func _shape(a, b) -> bool:
	if typeof(a) != typeof(b):
		return false
	if a is Array:
		return a.size() == b.size() and range(a.size()).all(func(i): return _shape(a[i], b[i]))
	var found := func(s: String): return _fmt.search_all(s).map(func(m): return m.get_string())
	return found.call(a) == found.call(b) and _pairs.search_all(a).size() == _pairs.search_all(b).size()

func _colours(s: String) -> int:
	return Loc.rich(s).count("[color=")

func run(t, g) -> void:
	var was: String = String(Settings.data["lang"])
	var cas: Dictionary = Loc.CAS_SRC.CAS
	Settings.data["lang"] = "cas"
	Settings.apply()
	t._check(Loc.LANGS.slice(0, 2) == ["es", "cas"] and Loc.cas and Loc.lang == "es" and Loc.code() == "cas" and Loc.t("s_lang_cas") == "Español (castellano)",
		"Castilian is chosen beside the Manchego, and counts as Spanish everywhere else")
	t._check(Loc.t("d1_m1") == cas.get("d1_m1", Loc.TX.d1_m1.es) and Loc.comma() and Loc.base() == "es", "what does not change is read from the Manchego")
	var bad := PackedStringArray()
	for k in cas:
		if not Loc.TX.has(k) or not _shape(cas[k], Loc.TX[k]["es"]):
			bad.append(k)
	t._check(bad.is_empty() and cas.size() > 2000, "every Castilian text has the shape, formats, buttons and pairs of the Manchego (%s)" % (", ".join(bad) if not bad.is_empty() else "%d keys" % cas.size()))
	var path := ProjectSettings.globalize_path("res://../tools/cas_visto.json")
	var seen = JSON.parse_string(FileAccess.get_file_as_string(path))
	var stale := PackedStringArray()
	for k in Loc.TX:
		var all := PackedStringArray()
		_flat(Loc.TX[k]["es"], all)
		if not (seen is Dictionary) or String(seen.get(k, "")) != String.chr(31).join(all).md5_text():
			stale.append(k)
	t._check(stale.is_empty(), "every Manchego text has been put into Castilian since it last changed (%d keys; to do: %s · tools/cas_merge.py --draft)" % [Loc.TX.size(), ", ".join(stale)])
	var local := PackedStringArray()
	var colours := PackedStringArray()
	for k in Loc.TX:
		if NAMES.any(func(p): return String(k).begins_with(p)):
			continue
		var lines := PackedStringArray()
		_flat(Loc.raw(k), lines)
		var own := PackedStringArray()
		_flat(Loc.TX[k]["es"], own)
		for i in range(lines.size()):
			if i==0 and String(k).begins_with("ro_q_"):
				if lines[i]!=own[i]: local.append("%s changed the word being asked" % k)
				continue
			var m := _local.search(lines[i])
			if m != null:
				local.append("%s «%s»" % [k, m.get_string()])
			if lines[i] != own[i]:
				var here := _colours(lines[i])
				Loc.lang = "es"
				if here != _colours(own[i]):
					colours.append("%s: %s" % [k, lines[i].left(70)])
				Loc.lang = "cas"
	for line in Loc.CAS_SRC.SUELTOS.values():
		if _local.search(line) != null:
			local.append(line)
	t._check(local.is_empty(), "no Manchego left in the Castilian (%s)" % ", ".join(local))
	t._check(colours.is_empty(), "names, places and objects take the same colours in both (%s)" % " / ".join(colours))
	# Check the assembled pages, including the edition-specific fields.
	var paper = preload("res://scripts/diario_textos.gd")
	var news := PackedStringArray()
	for id in paper.NEWS:
		for n in ([1, 2, 3, 4, 5, 6] if id == "aceite" else [0]):
			var a: Dictionary = paper.article({"id": id, "n": n})
			for f in ["title", "body", "quote", "caption", "credit", "lead"]:
				if _local.search(String(a[f])) != null:
					news.append("%s.%s: %s" % [id, f, a[f]])
	t._check(news.is_empty(), "the newspaper comes out in Castilian too (%s)" % " / ".join(news))
	if OS.get_cmdline_user_args().has("--shots"):
		g.menu.open("main")
		await t._frames(30)
		await t._shot("cas_titulo")
		g.menu.open("lang_pick")
		await t._frames(20)
		await t._shot("cas_eleccion")
		g.menu._move(2)
		await t._frames(20)
		await t._shot("cas_eleccion_en")
		g._open_settings("pause")
		g.menu.open("gameplay")
		await t._frames(30)
		await t._shot("cas_ajustes")
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		g.hud.set_objective(Loc.t("day_tag") % 1, Loc.t("obj_kiosk"))
		for shot in [["paca", "n_paca", Loc.t("paca_intro")[0]], ["genaro", "n_genaro", Loc.t("carta_bien_genaro")[1][1]], ["gachitas", "n_gachitas", Loc.t("gc_taste")[2]]]:
			g.say(Loc.t(shot[1]), Loc.speaker(shot[2], true), "old_f")
			g.hud.dlg_text.visible_characters = -1
			await t._frames(200)
			await t._shot("cas_dialogo_" + shot[0])
		g.dlg = null
		g.hud.dlg_slot.visible = false
	Settings.data["lang"] = was
	Settings.apply()
