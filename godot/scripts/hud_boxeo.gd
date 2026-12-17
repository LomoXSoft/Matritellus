extends Control
## The scoreboard occupies the HUD slot. Cues use the projected glove and the
## live touch targets, so they follow the camera, aspect ratio and input device.
const F = preload("res://scripts/hud_pie.gd")
const S = F.Surface
const PAPER = F.CREAM
const INK := Color("30271f")
const BLUE := Color("3e5eab")
const GREEN := Color("266b50")
const RED := Color("ae3824")
const GOLD := Color("ffcb50")
const CHOICES := [Rect2(34, 138, 279, 65), Rect2(339, 138, 279, 65)]
const LESSONS := ["ring_gap", "ring_high", "ring_low", "ring_dodge"]
var fight
var cue := ""
var _icons := {}

func _init() -> void:
	custom_minimum_size = Vector2(652, 90)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func notice_top() -> float:
	if fight.state == "offer":
		return global_position.y + 246
	return global_position.y + (174 if fight.lesson >= 0 else 109)

func choice_at(p: Vector2) -> int:
	for i in 2:
		if CHOICES[i].has_point(p - global_position):
			return i
	return -1

func _skip_rect() -> Rect2:
	return Rect2(get_viewport_rect().size.x - global_position.x - 156, 0, 136, 56)

func skip_hit(p: Vector2) -> bool:
	return Touch.on and _skip_rect().has_point(p - global_position)

func refresh() -> void:
	cue = Loc.t(fight._cue()) if fight.state != "offer" else ""
	var line: RichTextLabel = fight.game.hud.box_controls
	var show_keys: bool = not Touch.on and fight.state not in ["offer", "rest", "out"] and (fight.lesson >= 0 or fight.clock > fight.ROUND_TIME - 5)
	line.visible = show_keys
	if show_keys:
		line.size = Vector2(minf(1160, get_viewport_rect().size.x - 36), 36)
		line.position = Vector2((size.x - line.size.x) * 0.5, get_viewport_rect().size.y - global_position.y - 54)
	queue_redraw()

func _text(value: String, x: float, y: float, px: int, color: Color, limit: float, pen := false) -> void:
	var font: Font = S.paint_font() if pen else (Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else ThemeDB.fallback_font)
	var w := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if w > limit:
		px = maxi(12, floori(px * limit / w))
	S.centered(self, font, value, Vector2(x, y), px, color)

func _sheet(rect: Rect2, band: float, color: Color) -> void:
	S.box(self, Rect2(rect.position + Vector2(1, 5), rect.size), F.SHADE, 8)
	S.box(self, Rect2(rect.position + Vector2(0, 3), rect.size), Color("d7c6a2"), 8)
	S.box(self, rect, PAPER, 8)
	S.box(self, Rect2(rect.position, Vector2(rect.size.x, band)), color, 8)
	draw_rect(Rect2(rect.position + Vector2(0, band - 8), Vector2(rect.size.x, 8)), color)

func _key(action: String, p: Vector2) -> void:
	var path := Controls.icon(action)
	if path.is_empty():
		_text(Controls.glyph(action), p.x, p.y, 16, PAPER, 66)
		return
	if not _icons.has(path):
		_icons[path] = preload("res://scripts/parts.gd").texture(path)
	var tex: Texture2D = _icons[path]
	if tex != null:
		var scale_px := minf(32.0 / tex.get_height(), 58.0 / tex.get_width())
		var extent := tex.get_size() * scale_px
		draw_texture_rect(tex, Rect2(p - extent / 2, extent), false)

func _offer() -> void:
	_sheet(Rect2(0, 0, 652, 227), 57, BLUE)
	_text(Loc.t("ring_offer"), 326, 26, 33, PAPER, 602, true)
	_text(Loc.t("ring_rules"), 326, 83, 19, INK, 610)
	_text(Loc.t("ring_safe"), 326, 112, 19, INK, 610)
	for i in 2:
		var r: Rect2 = CHOICES[i]
		var color := BLUE if i == 0 else RED
		S.box(self, r, color, 7)
		var title: String = Loc.t("ring_train" if i == 0 else "ring_fight")
		if not Touch.on:
			_key("ok" if i == 0 else "esc", Vector2(r.position.x + 42, r.get_center().y))
		_text(title, r.get_center().x + (0 if Touch.on else 27), r.get_center().y - 2, 28, PAPER, 190, true)

func _board() -> void:
	_sheet(Rect2(Vector2.ZERO, size), 42, BLUE)
	var practice: bool = fight.lesson >= 0
	_text(Loc.t("box_you"), 42, 19, 26, PAPER, 65, true)
	_text(Loc.t("box_body" if fight.low else "box_high"), 127, 21, 17, PAPER, 88)
	_text(fight.foe.shown_name(), 573, 19, 26, PAPER, 139, true)
	var title := String(Loc.t("ring_drill")) if practice else "%s %d" % [Loc.t("box_round_tag"), fight.round_n]
	_text(title, 326, 21, 19, PAPER, 154)
	for j in 2:
		if not practice:
			_text(str(fight.wins if j == 0 else fight.losses), 222 + 208*j, 20, 25, PAPER, 45)
		var x := 18 + j*386
		var amount := 230.0 * clampf((fight.hp if j == 0 else fight.foe_hp) / 100.0, 0, 1)
		S.box(self, Rect2(x, 59, 230, 14), Color("e2d4b8"), 7)
		if amount > 0:
			S.box(self, Rect2(x + (230-amount)*j, 59, amount, 14), GREEN if j == 0 else RED, 7)
	var secs := ceili(fight.clock)
	var clock := "%d / 4" % (fight.lesson + 1) if practice else "%d:%02d" % [secs / 60, secs % 60]
	_text(clock, 326, 65, 31, INK, 136)

func _practice() -> void:
	var step: int = fight.lesson
	var words: String = Loc.t(LESSONS[step])
	var tip: String = Loc.t("ring_hold")
	match step:
		0:
			tip = Loc.t("ring_punch" if fight.low else ("ring_tap" if Touch.on else "ring_body"))
		1, 2:
			if fight.low != (step == 2):
				tip = Loc.t("ring_body" if step == 2 else "ring_head")
		3:
			if fight._missed:
				tip = Loc.t("ring_punch" if fight.can_counter() else "ring_reset")
			elif fight.dodge_now() and fight._side_held:
				tip = Loc.t("ring_reset")
			else:
				tip = Loc.t("ring_swipe" if Touch.on else ("ring_now" if fight.dodge_now() else "ring_wait"))
	if fight.lesson_ok > 0.0:
		tip = Loc.t(["ring_worked","ring_blocked","ring_blocked","ring_double"][step])
	S.box(self, Rect2(-125, 111, 902, 44), PAPER, 9)
	_text(words, -7, 132, 22, BLUE, 208, true)
	_text(tip, 438, 133, 19, INK, 646)
	var r := _skip_rect()
	S.box(self, r, F.DEEP, 8)
	if not Touch.on:
		_key("esc", r.position + Vector2(32, 28))
	_text(Loc.t("ring_skip"), r.get_center().x + (0 if Touch.on else 24), r.get_center().y, 18, PAPER, 118 if Touch.on else 76)

func _tag(title: String, hint: String, y: float, color: Color, left := -1.0) -> void:
	var r := Rect2(-82, y - 47, 294, 94)
	_sheet(r, 48, color)
	_text(title, 65, y - 24, 29, PAPER, 269, true)
	_text(hint, 65, y + 23, 20, INK, 270)
	if left > 0:
		S.box(self, Rect2(-73, y + 42, 276 * left, 4), GOLD, 2)

func _glove(color: Color) -> void:
	var cam: Camera3D = fight.game.cam
	var hand: Node3D = fight.foe._hl if fight.foe_low else fight.foe._hr
	if cam.is_position_behind(hand.global_position):
		return
	var p := cam.unproject_position(hand.global_position) - global_position
	var progress := clampf(1.0 - fight.t / (fight.WIND_BIG if fight.big else fight.WIND), 0.0, 1.0)
	var radius := 41.0 - 13.0 * progress
	draw_arc(p, radius, 0, TAU, 56, Color("3515099b"), 10, true)
	draw_arc(p, radius, 0, TAU, 56, PAPER, 7, true)
	if progress > 0.0:
		draw_arc(p, radius, -PI/2, -PI/2 + TAU*progress, 56, color, 5, true)
	for i in 3:
		var ray := Vector2.from_angle(PI * (1.17 + i*0.17))
		draw_line(p + ray*(radius+7), p + ray*(radius+17), PAPER, 4, true)

func _guide(action: String) -> void:
	if not Touch.on:
		return
	for button in Touch._buttons:
		if not button.node.visible:
			continue
		if button.action != action and not (action == "punch" and button.action == "box_punch_other"):
			continue
		var p: Vector2 = button.centre - global_position
		draw_arc(p, button.r+6, 0, TAU, 72, Color("563213aa"), 9, true)
		draw_arc(p, button.r+6, 0, TAU, 72, GOLD, 6, true)

func _wind(high: float, body: float) -> void:
	var correct: bool = fight.low == fight.foe_low
	var ready: bool = fight.blocking and correct and fight.lesson != 3
	var color := GREEN if ready else RED
	var title: String = Loc.t("ring_ready") if ready else cue
	var hint: String = Loc.t("ring_hold" if correct else ("ring_body" if fight.foe_low else "ring_head"))
	var dodging: bool = fight.dodge_age >= 0
	if not ready and not dodging:
		if fight.lesson == 3:
			hint = Loc.t("ring_now" if fight.dodge_now() else "ring_wait")
			if fight.dodge_now() and fight._side_held:
				hint = Loc.t("ring_reset")
		else:
			_guide("box_guard" if correct else "box_low_toggle")
	if fight.lesson == 3 or (fight.lesson < 0 and not ready and fight.dodge_now() and not dodging and fight.punch_age < 0):
		var now: bool = fight.dodge_now() and not dodging and not fight._side_held
		if Touch.on and not dodging:
			var p := Vector2(68, get_viewport_rect().size.y - 153) - global_position
			S.box(self, Rect2(p, Vector2(238, 60)), RED if now else F.DEEP, 30)
			var label := "←   %s   →" % (Loc.t("ring_go") if now else "···")
			_text(label, p.x+119, p.y+30, 25, PAPER, 210)
		elif now:
			hint = Loc.t("ring_now")
	var y := body if fight.foe_low else high
	_tag(title, hint, y, color)
	if fight.big and not ready:
		S.box(self, Rect2(-21, y-81, 172, 28), Color("86291b"), 6)
		_text(Loc.t("ring_heavy"), 65, y-67, 16, PAPER, 160)
	_glove(color)

func _impact() -> void:
	var incoming: bool = fight._my_flash > 0.12 and fight._my_feedback != "miss"
	var age: float = 0.30 - fight._my_flash if incoming else 0.26 - fight._foe_flash
	if age >= 0.18:
		return
	var attacker = fight.foe if incoming else fight.game.player
	var left: bool = fight.foe_low if incoming else fight.other_hand
	var hand: Node3D = attacker._hl if left else attacker._hr
	var p: Vector2 = fight.game.cam.unproject_position(hand.global_position) - global_position
	var color := PAPER
	if incoming and fight._my_feedback == "hit":
		color = Color("f67642")
	elif not incoming and fight._foe_feedback == "counter":
		color = GOLD
	var k := clampf(age/0.18, 0, 1)
	color.a = 1.0 - k
	for i in 8:
		var ray := Vector2.from_angle(i * TAU / 8)
		var start := p + ray * (22 + 35*k)
		draw_line(start, start + ray*18*(1-k), color, 4*(1-k)+1, true)

func _draw() -> void:
	if not is_instance_valid(fight):
		return
	if fight.state == "offer":
		_offer()
		return
	_board()
	if fight.state in ["rest", "out"]:
		return
	var screen := get_viewport_rect().size
	var mid := screen.y*0.5 - global_position.y
	var high := mid - 63
	var body := mid + 120
	_impact()
	if fight.lesson >= 0:
		_practice()
	if fight.game.hud.box_controls.visible:
		var line: RichTextLabel = fight.game.hud.box_controls
		var width := minf(line.size.x, line.get_content_width() + 40)
		S.box(self, Rect2(326-width*0.5, line.position.y-9, width, 43), Color("233c70ef"), 8)
	if fight.lesson_ok > 0:
		_tag(Loc.t("ring_ok"), Loc.t("ring_double" if fight.lesson == 3 else ("box_block" if fight.lesson > 0 else "ring_worked")), mid, GREEN)
	elif fight.state == "wind":
		_wind(high, body)
	elif fight.can_counter():
		_tag(Loc.t("ring_counter"), Loc.t("ring_punch"), mid, GREEN, (fight.counter_left - fight.PUNCH_WIND) / (fight.COUNTER_TIME - fight.PUNCH_WIND))
		_guide("punch")
	elif fight.counter_left > 0 and fight.punch_age < 0:
		_tag(Loc.t("ring_free"), Loc.t("ring_reset"), mid, GREEN)
	elif fight._foe_flash > 0 and fight._foe_feedback == "counter":
		_tag(Loc.t("box_counter"), Loc.t("ring_double"), mid, GREEN)
	elif fight._my_flash > 0 and fight._my_feedback != "miss":
		var blocked: bool = fight._my_feedback == "block"
		_tag(cue, Loc.t("ring_blocked" if blocked else ("ring_low" if fight.foe_low else "ring_high")), body if fight.foe_low else high, GREEN if blocked else RED)
	elif fight._foe_flash > 0 and fight._foe_feedback == "block":
		_tag(Loc.t("box_foe_block"), Loc.t("ring_try"), mid, BLUE)
	elif fight.state == "idle" and fight.guard:
		var gap: bool = fight.foe_low != fight.low
		var tip := "ring_punch" if gap else ("ring_head" if fight.foe_low else "ring_body")
		_tag(Loc.t("ring_aimhigh" if fight.foe_low else "ring_aimlow"), Loc.t(tip), high if fight.foe_low else body, BLUE)
		_guide("punch" if gap else "box_low_toggle")

