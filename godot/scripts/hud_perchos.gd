extends Control
## Perchos at the station. The match owns the pieces, scores and camera.
## Touch owns the two hitboxes and NPC.bark owns all of Felipe's remarks.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const PAPER = F.CREAM
const BLUE = F.Menu.ANIL
const RED = F.Menu.ALMAGRE
const DARK := Color("263e72")
const INK := Color("2d271f")
const FAINT := Color("deceb2")
const MUTED := Color("736450")
const OLIVE := Color("2a6b4c")
var match_game
var _plain: Font

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _sheet(r: Rect2, band := 0) -> void:
	S.box(self, Rect2(r.position + Vector2(1, 5), r.size), F.SHADE, 8)
	S.box(self, Rect2(r.position + Vector2(0, 3), r.size), Color("d4c29f"), 8)
	S.box(self, r, PAPER, 8)
	if band > 0:
		S.box(self, Rect2(r.position, Vector2(r.size.x, band)), BLUE, 8)
		draw_rect(Rect2(r.position + Vector2(0, band - 8), Vector2(r.size.x, 8)), BLUE)

func _text(value: String, x: float, y: float, px: int, color: Color, limit: float, align := 0, pen := false) -> void:
	var font: Font = S.paint_font() if pen else _plain
	var w := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if w > limit:
		px = maxi(12, floori(px * limit / w))
		w = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	S.centered(self, font, value, Vector2(x - w * 0.5 * align, y), px, color)

func _coin(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 2), 12, Color("94601e"), true, -1, true)
	draw_circle(p, 12, Color("edb444"), true, -1, true)
	draw_arc(p, 10, 0, TAU, 32, Color("ffe5a0"), 1.7, true)
	_text("€", p.x, p.y - 1, 16, Color("815116"), 19)

func _disc(p: Vector2, mine: bool, spent := false, current := false) -> void:
	if spent:
		draw_circle(p, 12, Color("ebdfc9"), true, -1, true)
		draw_arc(p, 11, 0, TAU, 40, Color("c4b598"), 2, true)
		return
	if current:
		draw_arc(p, 17, 0, TAU, 48, RED, 2.4, true)
	draw_circle(p + Vector2(0, 2), 12, Color("45464b"), true, -1, true)
	draw_circle(p, 12, Color("a6acb4") if mine else Color("62636a"), true, -1, true)
	draw_arc(p, 10, 0, TAU, 40, Color("eeeedd") if mine else Color("a6adb7"), 1.5, true)
	if mine:
		draw_circle(p, 5, RED, true, -1, true)

func _distance(m: float) -> String:
	if m < 0.01:
		return "< 1 cm" if m > 0.0 else "0 cm"
	if m < 1:
		return "%d cm" % roundi(m * 100)
	var value := "%.2f m" % m
	return value.replace(".", ",") if Loc.comma() else value

func _score(sc: Dictionary) -> String:
	if sc.good:
		return _distance(sc.best)
	return Loc.t("pch_mala" if sc.knocked else "pch_en_pie")

func _board() -> void:
	var g = match_game
	var mine: bool = g.who == "tu"
	var ready: bool = g.stage in ["aim", "power"] or (g.stage == "anim" and g._swing < 0.72)
	var index := mini(g.PER, g.thrown + int(ready))
	var best: Dictionary = g.score(true) if mine and g.stage in ["aim", "power", "look"] else {}
	var show_best := bool(best.get("good", false))
	_sheet(Rect2(24, 18, 320, (202 if show_best else 164) if mine else 111), 49)
	_text(Loc.t("pch_juega_" + g.who), 43, 41, 27, Color.WHITE, 161, -1, true)
	if g.bet > 0:
		_coin(Vector2(230, 42))
		_text(Loc.t("pch_fondo") % (g.bet * 2), 328, 42, 19, Color.WHITE, 81, 1)
	else:
		_text(Loc.t("pch_bote_0"), 326, 42, 19, Color.WHITE, 114, 1)
	_text(Loc.t("pch_cuenta") % [index, g.PER], 43, 96, 21, INK, 158, -1)
	for i in g.PER:
		_disc(Vector2(229 + i * 42, 95), mine, i < index - 1, i == index - 1)
	if mine:
		draw_line(Vector2(42, 122), Vector2(326, 122), FAINT, 1.5)
		_text(g.short(), 43, 150, 20, DARK, 118, -1)
		_text(_score(g.scores.felipe), 327, 150, 21, INK, 156, 1)
		if show_best:
			_text(Loc.t("pch_tu"), 43, 185, 20, DARK, 118, -1)
			_text(_distance(best.best), 327, 185, 21, INK, 156, 1)

func _rules(target: String) -> void:
	var x := size.x * 0.5 - (33 if Touch.on else 0)
	var y := size.y - 149
	_sheet(Rect2(x - 252, y, 504, 124))
	_text(Loc.t("pch_como"), x, y + 25, 25, BLUE, 460, 0, true)
	_text(Loc.t("pch_regla"), x, y + 65, 20, INK, 460)
	_text(Loc.t("pch_regla_" + target), x, y + 93, 20, INK, 460)

func _project(p: Vector2, height := 0.01) -> Vector2:
	return match_game.G.cam.unproject_position(Vector3(p.x, match_game.gy(p) + height, p.y))

func _guide(target: String, distance: float) -> void:
	var g = match_game
	var at := _project(g.coin.p, g.TANGANA_H if g.tangana.up else 0.01)
	var start: Vector2 = g.G.cam.unproject_position(g._line.global_transform * Vector3(0, 0, -0.5))
	var end := _project(g.raya + g.dir.rotated(g.aim) * distance)
	for k in 6:
		var dot := start.lerp(end, (k + 0.72) / 7.0)
		draw_circle(dot, 3.8 - 0.2 * k, PAPER, true, -1, true)
		draw_circle(dot, 3.1 - 0.2 * k, BLUE, true, -1, true)
	draw_arc(end, 8, 0, TAU, 32, PAPER, 5, true)
	draw_arc(end, 8, 0, TAU, 32, BLUE, 2.7, true)
	var y := at.y - 27.0 - 3.0 * sin(float(g._st) * 5.1)
	var metres := ("%.1f" % distance).trim_suffix(".0")
	var label := "%s · %s m" % [Loc.t("pch_" + target), metres.replace(".", ",") if Loc.comma() else metres]
	var w := _plain.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 32
	# Keep the right side of the lane clear for Felipe's remarks.
	var left := at.x - w - 21
	S.box(self, Rect2(left, y - 23, w, 34), Color("253e71ed"), 7)
	_text(label, left + w / 2, y - 6, 18, PAPER, w)
	for radius in [11, 8]:
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - radius, y - 4), Vector2(at.x + radius, y - 4),
			Vector2(at.x, y + radius - 3)]), PAPER if radius == 11 else RED)

func _step(target: String, distance: float) -> void:
	var g = match_game
	var x := size.x * 0.5
	var y := size.y - 133
	_sheet(Rect2(x - 220, y, 440, 108))
	var aiming: bool = g.stage == "aim"
	_text(Loc.t("pch_punteria" if aiming else "pch_fuerza"), x - 201, y + 26, 26, BLUE, 212, -1, true)
	_text(Loc.t("pch_paso") % (1 if aiming else 2), x + 201, y + 27, 17, MUTED, 172, 1)
	if aiming:
		draw_line(Vector2(x - 202, y + 50), Vector2(x + 202, y + 50), FAINT, 1.3)
		_text(Loc.t("pch_fija_" + target), x, y + 77, 20, INK, 406)
		return
	var left := x - 199
	var t := y + 62
	S.box(self, Rect2(left, t - 7, 398, 14), Color("e5d8be"), 7)
	S.box(self, Rect2(left, t - 7, maxf(398 * g.power, 1), 14), BLUE, 7)
	for m in range(int(g.D_MIN) + 1, int(g.D_MAX)):
		var pos: float = left + g.power_for(m) * 398
		var col := Color("fdf9edab") if g.power_for(m) <= g.power else Color("99856191")
		draw_line(Vector2(pos, t - 4), Vector2(pos, t + 4), col, 1.4)
	var pin: float = left + g.power_for(distance) * 398
	draw_line(Vector2(pin, t - 13), Vector2(pin, t + 14), PAPER, 6)
	draw_line(Vector2(pin, t - 13), Vector2(pin, t + 14), RED, 3.8)
	var cursor := Vector2(left + 398 * g.power, t)
	draw_circle(cursor, 10.5, DARK, true, -1, true)
	draw_circle(cursor, 7.8, PAPER, true, -1, true)
	draw_circle(cursor, 4.3, BLUE, true, -1, true)
	_text("%d m" % g.D_MIN, left, t + 27, 15, MUTED, 48, -1)
	_text("%d m" % g.D_MAX, left + 398, t + 27, 15, MUTED, 48, 1)
	_text(Loc.t("pch_marca"), x, t + 27, 16, INK, 292)

func _tag(label: String, origin: Vector2, offset: Vector2, color: Color) -> void:
	if not Rect2(Vector2.ZERO, size).has_point(origin):
		return
	var w := minf(224, _plain.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 24)
	var x := clampf(origin.x + offset.x, w / 2 + 12, size.x - w / 2 - 12)
	var y := clampf(origin.y + offset.y, 30, size.y - 36)
	var edge := Vector2(x - signf(offset.x) * w / 2, y)
	draw_line(origin, edge, PAPER, 4, true)
	draw_line(origin, edge, color, 2, true)
	draw_circle(origin, 5.5, PAPER, true, -1, true)
	draw_circle(origin, 3, color, true, -1, true)
	S.box(self, Rect2(x - w / 2, y - 18, w, 36), color, 7)
	_text(label, x, y, 18, PAPER, w - 20)

func _pieces(target: String) -> void:
	var g = match_game
	if g.tangana.up:
		return
	var cp := _project(g.coin.p)
	var tp := _project(g.tangana.p, 0.03)
	var own: Dictionary = g.score(true)
	var side := -1 if tp.y > cp.y else 1
	_tag(Loc.t("pch_" + target), cp, Vector2(-118, side * 86), DARK)
	_tag("%s · %s" % [Loc.t("pch_tangana"), _distance(own.tdist)], tp, Vector2(-148, side * 45), RED)
	if own.good:
		var nearest: Vector2 = g.perchos[0].p
		for disc in g.perchos:
			if disc.p.distance_squared_to(g.coin.p) < nearest.distance_squared_to(g.coin.p):
				nearest = disc.p
		var point := _project(nearest)
		var dy := -64 if point.y > size.y - 265 else 64
		_tag("%s · %s" % [Loc.t("pch_tu_percho"), _distance(own.best)], point, Vector2(157, dy), OLIVE)

func _reason() -> String:
	var g = match_game
	if g.result == "tablas":
		return Loc.t("pch_ninguno")
	if not g.scores.tu.good or not g.scores.felipe.good:
		return Loc.t("pch_solo_" + g.result)
	var margin := absf(g.scores.tu.best - g.scores.felipe.best)
	if margin == 0:
		return Loc.t("pch_igual")
	return Loc.t("pch_ventaja" if g.result == "tu" else "pch_desventaja") % _distance(margin)

func _result(target: String) -> void:
	var g = match_game
	_sheet(Rect2(24, 18, 342, 229), 57)
	var title: String = Loc.t("pch_fin_" + g.result)
	if Loc.lang == "es" and g.result == "tu":
		title = "¡" + title + "!"
	_text(title, 43, 45, 30, Color.WHITE, 194, -1, true)
	if g.bet > 0:
		_coin(Vector2(272, 46))
		var delta := "0 €" if g.result == "tablas" else ("+%d €" if g.result == "tu" else "−%d €") % g.bet
		_text(delta, 347, 46, 22, Color.WHITE, 58, 1)
	else:
		_text(Loc.t("pch_bote_0"), 347, 46, 18, Color.WHITE, 104, 1)
	_text(Loc.t("pch_dist_" + target), 44, 101, 19, INK, 300, -1)
	for i in 2:
		var y := 142 + i * 43
		var who := "tu" if i == 0 else "felipe"
		var color := OLIVE if g.result == who else INK
		if g.result == who:
			S.box(self, Rect2(38, y - 20, 314, 40), Color("e1ecdc"), 5)
		_disc(Vector2(59, y), i == 0)
		_text(Loc.t("pch_tu") if i == 0 else g.short(), 83, y, 21, color, 105, -1)
		_text(_score(g.scores[who]), 338, y, 21, color, 143, 1)
	draw_line(Vector2(43, 208), Vector2(347, 208), FAINT, 1.5)
	_text(_reason(), 195, 226, 18, INK, 307)

func _keys() -> void:
	var actions := {"aim": "pch_h_aim", "power": "pch_h_pow", "end": "pch_h_otra"}
	var line := Controls.fill(Loc.raw("pch_h_back"), true)
	if actions.has(match_game.stage):
		line = Controls.fill(Loc.raw(actions[match_game.stage]), true) + "     " + line
	var width := minf(size.x / 2 - 304, _plain.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 36)
	S.box(self, Rect2(size.x - width - 24, size.y - 68, width, 42), DARK, 8)
	_text(line, size.x - width / 2 - 24, size.y - 47, 19, PAPER, width - 24)

func _draw() -> void:
	var g = match_game
	if not g.active or g.stage == "":
		return
	_plain = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font
	var target := "moneda" if g.bet > 0 else "chapa"
	if g.stage == "end":
		_result(target)
	else:
		_board()
	if g.who == "felipe":
		_rules(target)
	elif g.stage in ["aim", "power"]:
		var distance: float = g.raya.distance_to(g.coin.p)
		var goal := "tangana" if g.tangana.up else target
		_guide(goal, distance)
		_step(goal, distance)
	elif g.stage == "end" or (g.stage == "look" and g._st >= 0.7):
		_pieces(target)
	if not Touch.on:
		_keys()
