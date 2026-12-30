extends RefCounted
## A snapshot for a pause sheet or an open book. Only read stamps live in the save.
## Keys are independent of language, list order, changing objectives and amounts.
const STAMPS := "libretas_vistas"
var seen: Dictionary
var pending := {}

func _init(game, sections: Array, current: Dictionary = {}) -> void:
	seen = game.stats.get_or_add(STAMPS, {})
	if sections == game.MISIONES:
		# Use the actual cards, including their unlock and visibility rules.
		for section in sections:
			var page: Dictionary = current if current.get("tab", -1) == sections.find(section) else game._agenda_page(section)
			for card in page.cards:
				_add(section, _key(section, card))
		return
	# Avoid constructing the photo grids, area descriptions and radio playlists on pause.
	for who in game.comunidad.cards():
		if game.comunidad.met(who):
			_add("com_folk", who)
	# The harvest can have its own phone row when the neighbour is also
	# accepting exhibition invitations. Follow the action, not the portrait.
	if game.olivas != null and game.olivas.stage() == "start" and not game.stats.get("agenda_llamada", false):
		_add("com_folk", "ag_olivas")
	for place in game.comunidad.places():
		if game.comunidad.place_open(place[0]):
			_add("com_places", place[0])
	if game.gacha != null:
		for who in game.gacha.album():
			if game.gacha.count(who) > 0:
				_add("log_gacha", who)
	var heard: Dictionary = game.stats.get("motes", {})
	for tale in game.MotesS.all():
		var id: String = game.MotesS.id(tale[0], tale[1])
		if heard.has(id):
			_add("com_motes", id)
	var issues: Array = game.diario.issues()
	for i in issues.size():
		if game.diario.in_archive(issues[i]):
			_add("com_diario", str(i + 1))

static func migrate(game) -> void:
	# A pre-stamps save already knows its current entries. Future discoveries still light up.
	if game.stats.has(STAMPS):
		return
	game.stats[STAMPS] = {}
	for sections in [game.AGENDA, game.MISIONES]:
		if sections == game.MISIONES and (game.chavisca or game.coop):
			continue
		var book = new(game, sections)
		for section in book.pending:
			book.seen[section] = book.pending[section]

func _add(section: String, key: String) -> void:
	if key != "" and not seen.get(section, {}).has(key):
		pending.get_or_add(section, {})[key] = true

func _key(section: String, row: Dictionary) -> String:
	if row.get("locked", false) or row.get("empty", false):
		return ""
	match section:
		"com_folk", "log_gacha": return row.get("who", "")
		"com_places": return row.get("field", "")
		"com_motes": return row.get("mote", "")
		"com_diario": return str(row.number) if row.has("number") else ""
		"log_games": return "%s/%d" % [row.game, row.level] if row.has("game") else ""
		"log", "log_side", "log_bg": return row.get("stamp", row.get("id", ""))
	return ""

func has_row(section: String, row: Dictionary) -> bool:
	if not pending.has(section):
		return false
	return pending[section].has(_key(section, row)) or pending[section].has(row.get("call_tag", ""))

func read(section: String, row: Dictionary) -> void:
	if not pending.has(section):
		return
	for key in [_key(section, row), row.get("call_tag", "")]:
		if pending[section].erase(key):
			seen.get_or_add(section, {})[key] = true
	if pending[section].is_empty():
		pending.erase(section)

## One soft pulse on opening the board or a book. All its pins breathe together.
## The tween ends at the original size and colour, even if the player changes tabs.
class Pins:
	var started := false
	var light := 0.0

	func pulse(panel: Control, strip: Control = null) -> void:
		if started:
			return
		started = true
		var paint := func(value: float):
			light = value
			panel.queue_redraw()
			if strip != null:
				strip.queue_redraw()
		var tween := panel.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_method(paint, 0.0, 1.0, 0.45)
		tween.tween_method(paint, 1.0, 0.0, 0.85)

	func dot(canvas: Control, at: Vector2, radius := 8.0) -> void:
		radius *= 1.0 + 0.15 * light
		if light > 0.0:
			canvas.draw_circle(at, radius + 5.0, Color(0.95, 0.32, 0.15, 0.19 * light), true, -1, true)
		canvas.draw_circle(at + Vector2(0, 1.5), radius + 2.0, Color("59241c45"), true, -1, true)
		canvas.draw_circle(at, radius + 1.6, Color("fff7de"), true, -1, true)
		canvas.draw_circle(at, radius, Color("d63b31").lerp(Color("f34d2f"), light), true, -1, true)
		canvas.draw_circle(at - Vector2(0.26, 0.30) * radius, radius * 0.27, Color("ffac86"), true, -1, true)
