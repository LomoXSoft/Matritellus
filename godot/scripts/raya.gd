extends "res://scripts/carga_pared.gd"
## Three in a row on the wall while the town loads. Only the clipping rectangle
## moves as the houses fill in. The board keeps working during _boot_breath.
const CELL := 120
const SLIP := 0.18               # how often he plays without thinking (0.3 until 29 Nov 2026, the user: "subir un poco la del tres en raya")
const THINK := 0.55              # seconds he takes over a move
const LINES := [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]]

var board: Array = []            # 9 cells: "" | "X" (you) | "O" (the mayor)
var turn := "X"
var over := false
var wins := 0                    # yours
var losses := 0
var games := 0
var rng := RandomNumberGenerator.new()
var _cells: Array = []
var _say: Label
var _timer: Timer
var _turn: Label
var _wins: Label
var _losses: Label
var _work: Label
var _clip: Control
var _street: Control
var _outline: Control
var _fraction := 0.0

func _ready() -> void:
	super()
	rng.randomize()
	title(Loc.t("raya_title"))
	var mayor := panel(sheet, Rect2(187, 171, 158, 200))
	mayor.pivot_offset = mayor.size * 0.5
	mayor.rotation = -0.095
	mayor.draw.connect(photo.bind(mayor, "alcalde", 158))
	_say = label(sheet, Rect2(84, 380, 373, 151), "", 26, INK, false, true)
	_say.rotation = -0.025
	var grid := panel(sheet, Rect2(520, 149, 360, 360))
	grid.draw.connect(_grid.bind(grid))
	for i in 9:
		var b := Button.new()
		b.position = Vector2(i % 3, i / 3) * CELL + Vector2(6, 6)
		b.size = Vector2.ONE * (CELL - 12)
		b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		b.add_theme_stylebox_override("hover", _box(Color(BLUE, 0.08), Color.TRANSPARENT))
		b.add_theme_stylebox_override("pressed", _box(Color(BLUE, 0.15), BLUE))
		b.add_theme_stylebox_override("focus", _box(Color(BLUE, 0.06), BLUE))
		b.draw.connect(_mark.bind(b, i))
		b.pressed.connect(play.bind(i))
		grid.add_child(b)
		_cells.append(b)
	var score := panel(sheet, Rect2(949, 192, 352, 278))
	score.pivot_offset = score.size * 0.5
	score.rotation = 0.047
	score.draw.connect(_table.bind(score))
	label(score, Rect2(0, 0, 352, 56), Loc.t("raya_minutes"), 36)
	label(score, Rect2(0, 66, 169, 50), Loc.t("raya_you"), 31, BLUE)
	label(score, Rect2(182, 66, 170, 50), Loc.t("n_alcalde"), 31, RED)
	_wins = label(score, Rect2(0, 118, 169, 90), "", 62, BLUE)
	_losses = label(score, Rect2(182, 118, 170, 90), "", 62, RED)
	_turn = label(score, Rect2(0, 222, 352, 52), "", 26)
	_work = label(sheet, Rect2(344, 526, 712, 74), Loc.t("loading"), 27, MUTED, false, true)
	_outline = panel(self, Rect2())
	_outline.modulate.a = 0.19
	_outline.draw.connect(_houses.bind(_outline))
	_clip = panel(self, Rect2())
	_clip.clip_contents = true
	_street = panel(_clip, Rect2())
	_street.draw.connect(_houses.bind(_street))
	_fraction = 0.0
	resized.connect(_street_layout)
	_street_layout()
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer)
	add_child(_timer)
	new_game(true)

func status(line: String) -> void:
	fit(_work, Loc.t("loading") + "  " + line, 27)

func _street_layout() -> void:
	var k := sheet.scale.x
	_outline.position = Vector2(0, size.y - 156 * k)
	_outline.size = Vector2(size.x, 94 * k)
	_clip.position = _outline.position
	_street.size = _outline.size
	_street.queue_redraw()
	_outline.queue_redraw()
	paint_street(_fraction * 100)

func paint_street(value: float) -> void:
	_fraction = value * 0.01
	_clip.size = Vector2(size.x * _fraction, _outline.size.y)

func _houses(c: Control) -> void:
	var k := sheet.scale.x
	if k <= 0.0:
		return
	var count := ceili(size.x / (40 * k))
	for i in count:
		c.draw_set_transform(Vector2(i * 40, 94) * k, 0, sheet.scale)
		if i == int(count * 0.18):
			_block(c, Rect2(7, -60, 26, 60), Color("c98a5a"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(5,-60), Vector2(20,-84), Vector2(35,-60)]), Color("454b5c"))
			c.draw_line(Vector2(20,-83), Vector2(20,-93), INK, 2)
			c.draw_line(Vector2(15,-89), Vector2(25,-89), INK, 2)
			c.draw_rect(Rect2(15,-48,10,10), INK)
			c.draw_circle(Vector2(20,-48), 5, INK)
			continue
		var h := int([19,26,15,20,31,23,17][(i * 5 + i / 5) % 7])
		_block(c, Rect2(2,-h,36,h), PAPER)
		var roof := PackedVector2Array([Vector2(-1,-h), Vector2(5,-h-9), Vector2(35,-h-9), Vector2(41,-h), Vector2(-1,-h)])
		c.draw_colored_polygon(roof.slice(0,4), TILES[i % 4])
		c.draw_polyline(roof, INK, 1.5, true)
		c.draw_rect(Rect2(3,-5,34,5), BLUE)
		c.draw_rect(Rect2(16,-12,8,12), INK)
		if h > 20:
			for x in [7,28]:
				c.draw_rect(Rect2(x,-18,5,7), Color("617798"))

func _block(c: Control, r: Rect2, colour: Color) -> void:
	c.draw_rect(r, colour)
	c.draw_rect(r, INK, false, 1.6)

func _grid(c: Control) -> void:
	for i in [120,240]:
		c.draw_line(Vector2(i-2, 1), Vector2(i+2, 359), INK, 8, true)
		c.draw_line(Vector2(2, i+2), Vector2(358, i-2), INK, 8, true)

func _table(c: Control) -> void:
	c.draw_line(Vector2(0,117),Vector2(352,117),INK,3,true)
	c.draw_line(Vector2(176,65),Vector2(176,209),INK,3,true)

func _mark(b: Button, i: int) -> void:
	var p := b.size * 0.5
	if board[i] == "O":
		b.draw_arc(p, 35, 0, TAU, 56, RED, 10, true)
	elif board[i] == "X":
		for d in [Vector2(34, 34), Vector2(34, -34)]:
			b.draw_line(p - d, p + d, BLUE, 10, true)

## a pad (the user, 17 Nov 2026: "con mando en game mode no se puede usar el tres en raya"): the first touch of it puts
## you on a free cell, and A plays there -- Godot's own "accept" is Enter and Space only, no pad button
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var pad_btn: bool = e is InputEventJoypadButton and e.pressed
	var pad_move: bool = e is InputEventJoypadMotion and absf(e.axis_value) > 0.5
	if not (pad_btn or pad_move):
		return
	var f := get_viewport().gui_get_focus_owner()
	var at: int = _cells.find(f)
	if at < 0:
		_focus_free()
		get_viewport().set_input_as_handled()
	elif pad_btn and e.button_index == JOY_BUTTON_A:
		play(at)
		get_viewport().set_input_as_handled()

func _focus_free() -> void:
	var at := 4
	if board[at] != "":
		for i in range(9):
			if board[i] == "":
				at = i
				break
	(_cells[at] as Button).grab_focus()

func _box(bg: Color, edge: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	return sb

## a clean board; whoever's turn it is to open opens (`first`: the first game, he says hello)
func new_game(first := false) -> void:
	board = ["", "", "", "", "", "", "", "", ""]
	over = false
	turn = "X" if games % 2 == 0 else "O"
	_draw_board()
	_show_score()
	if first:
		_line("alcalde_raya_hola")
	elif turn == "O":
		_line("alcalde_raya_empieza")
	if turn == "O":
		_timer.start(THINK + 0.4)
	elif Controls.pad and is_inside_tree():
		_focus_free()

## you put a cross in cell `i` (a click, a finger, a pad's button on it)
func play(i: int) -> void:
	if over or turn != "X" or board[i] != "":
		return
	board[i] = "X"
	_draw_board()
	if _settle():
		return
	turn = "O"
	_show_score()
	if rng.randf() < 0.35:
		_line("alcalde_raya_piensa")
	_timer.start(THINK)

func _on_timer() -> void:
	if over:
		new_game()
		return
	if turn == "O":
		mayor_move()

## the mayor's nought: the best there is, now and then any free cell
func mayor_move() -> void:
	if over or turn != "O":
		return
	var free: Array = []
	for i in range(9):
		if board[i] == "":
			free.append(i)
	if free.is_empty():
		return
	var at: int = free[rng.randi() % free.size()] if rng.randf() < SLIP else best_move(board, "O")
	board[at] = "O"
	_draw_board()
	if _settle():
		return
	turn = "X"
	_show_score()
	if is_inside_tree() and _cells.has(get_viewport().gui_get_focus_owner()) and board[_cells.find(get_viewport().gui_get_focus_owner())] != "":
		_focus_free()                                  # (his nought went where you were: on to a free cell)
	elif Controls.pad and is_inside_tree() and not _cells.has(get_viewport().gui_get_focus_owner()):
		_focus_free()

## who has three in a row ("X", "O"), "-" for a full board with nobody, "" while it goes on
static func winner(b: Array) -> String:
	for l in LINES:
		if b[l[0]] != "" and b[l[0]] == b[l[1]] and b[l[1]] == b[l[2]]:
			return b[l[0]]
	return "-" if not b.has("") else ""

## the best cell for `who` on board `b` (plain minimax: nine cells at most, nothing to it)
static func best_move(b: Array, who: String) -> int:
	if not b.has("X") and not b.has("O"):
		return [4, 0, 2, 6, 8].pick_random()      # (an empty board: the middle or a corner, no need to search it all)
	var best := -1
	var best_score := -99
	for i in range(9):
		if b[i] != "":
			continue
		b[i] = who
		var sc := -_negamax(b, "X" if who == "O" else "O", 1)
		b[i] = ""
		if sc > best_score:
			best_score = sc
			best = i
	return best

static func _negamax(b: Array, who: String, depth: int) -> int:
	var w := winner(b)
	if w == "-":
		return 0
	if w != "":
		return -(10 - depth)          # (the one who has just moved has won: bad for `who`; sooner is worse)
	var best := -99
	for i in range(9):
		if b[i] != "":
			continue
		b[i] = who
		best = maxi(best, -_negamax(b, "X" if who == "O" else "O", depth + 1))
		b[i] = ""
	return best

## the game over? He says so, the score goes up, and in a moment a new one
func _settle() -> bool:
	var w := winner(board)
	if w == "":
		return false
	over = true
	games += 1
	if w == "X":
		wins += 1
		_line("alcalde_raya_pierde")
	elif w == "O":
		losses += 1
		_line("alcalde_raya_gana")
	else:
		_line("alcalde_raya_tablas")
	_show_score()
	_timer.start(1.8)
	return true

func _draw_board() -> void:
	var line: Array = []
	var w := winner(board)
	if w == "X" or w == "O":
		for l in LINES:
			if board[l[0]] == w and board[l[1]] == w and board[l[2]] == w:
				line = l
				break
	for i in range(9):
		var b: Button = _cells[i]
		b.modulate.a = 0.35 if not line.is_empty() and not line.has(i) else 1.0
		b.queue_redraw()

func _show_score() -> void:
	_wins.text = str(wins)
	_losses.text = str(losses)
	fit(_turn, Loc.t("raya_again" if over else ("raya_your_turn" if turn == "X" else "raya_his_turn")), 26)

func _line(key: String) -> void:
	var said = Loc.t(key)
	fit(_say, Loc.t("n_alcalde") + " · " + String(said.pick_random() if said is Array else said), 26)
