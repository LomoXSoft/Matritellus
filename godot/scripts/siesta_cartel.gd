extends "res://scripts/carga_pared.gd"
## The board of siesta.gd: the loading screen's own wall, and on it a sunny patio wall where the shade comes round to an
## empty chair and a botijo as the work goes on. When it gets there, it is done.
const WALL := Rect2(180, 206, 1040, 372)
const FLOOR := 86.0                              # how much of it is floor
const SUN := Color("f2b233")
var patio: Control
var shade := 0.0                                 # as it is seen, after `progress` at a walk
var _t := 0.0

func _ready() -> void:
	super()
	mouse_filter = Control.MOUSE_FILTER_STOP     # (nothing under it is touched)
	title(Loc.t("siesta"))
	set_progress(0.0)
	patio = panel(sheet, WALL)
	patio.clip_contents = true
	patio.draw.connect(_patio)
	label(sheet, Rect2(200, 590, 1000, 56), Loc.t("siesta_nota"), 27, MUTED, false, true)

func _process(dt: float) -> void:
	_t += minf(dt, 0.1)
	shade = move_toward(shade, progress, minf(dt, 0.1) * 0.6)
	patio.queue_redraw()

func _patio() -> void:
	var w := WALL.size.x
	var h := WALL.size.y
	var ground := h - FLOOR
	patio.draw_rect(Rect2(0, 0, w, ground), Color("fffdf7"))
	patio.draw_rect(Rect2(0, ground - 74, w, 74), BLUE)
	patio.draw_rect(Rect2(0, ground, w, FLOOR), Color("d9b98a"))
	for i in 9:
		patio.draw_line(Vector2(i * 130.0 + 20.0, ground), Vector2(i * 130.0 - 40.0, h), Color(INK, 0.12), 2.0, true)
	var sun := Vector2(lerpf(w * 0.80, w * 0.93, shade), lerpf(60.0, 108.0, shade))
	for i in 12:                                 # (it turns all the time: nothing is hung up)
		var d := Vector2.from_angle(_t * 0.5 + TAU * i / 12.0)
		patio.draw_line(sun + d * 46.0, sun + d * (60.0 + 5.0 * sin(_t * 3.0 + i)), SUN, 6.0, true)
	patio.draw_circle(sun, 36.0, SUN)
	_chair(Vector2(w * 0.66, ground + 40.0))
	_botijo(Vector2(w * 0.77, ground + 44.0))
	var x := lerpf(w * 0.05, w * 0.86, shade)    # the shade of the eaves, from the left
	var dark := Color(0.13, 0.17, 0.33, 0.30)
	patio.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(x + 70.0, 0), Vector2(x, ground), Vector2(x - 46.0, h), Vector2(0, h)]), dark)
	patio.draw_rect(Rect2(0, 0, w, h), Color(INK, 0.35), false, 3.0)

## a chair of rushes, seen from the front and a little from its side
func _chair(p: Vector2) -> void:
	var wood := Color("8a5a2c")
	var rush := Color("e3c26a")
	for q in [[Vector2(-38, 0), Vector2(-38, -84)], [Vector2(38, 0), Vector2(38, -84)], [Vector2(-28, -14), Vector2(-28, -190)], [Vector2(46, -14), Vector2(46, -190)],
			[Vector2(-38, -30), Vector2(38, -30)], [Vector2(-28, -128), Vector2(46, -128)], [Vector2(-28, -154), Vector2(46, -154)], [Vector2(-28, -180), Vector2(46, -180)]]:
		patio.draw_line(p + q[0], p + q[1], wood, 9.0, true)
	patio.draw_colored_polygon(PackedVector2Array([p + Vector2(-46, -80), p + Vector2(46, -80), p + Vector2(54, -100), p + Vector2(-34, -100)]), rush)
	patio.draw_line(p + Vector2(-46, -80), p + Vector2(46, -80), Color("b8943f"), 5.0, true)

func _botijo(p: Vector2) -> void:
	var clay := Color("c8693f")
	var ring := PackedVector2Array()
	for i in 25:
		var a := PI + PI * i / 24.0
		ring.append(p + Vector2(cos(a) * 17.0, -72.0 + sin(a) * 20.0))
	patio.draw_polyline(ring, clay, 7.0, true)
	patio.draw_line(p + Vector2(22, -60), p + Vector2(38, -78), clay, 9.0, true)
	patio.draw_line(p + Vector2(-22, -60), p + Vector2(-30, -74), clay, 13.0, true)
	patio.draw_circle(p + Vector2(0, -36), 34.0, clay)
	patio.draw_rect(Rect2(p + Vector2(-20, -10), Vector2(40, 10)), clay)
	patio.draw_arc(p + Vector2(0, -36), 27.0, PI * 0.95, PI * 1.45, 12, Color(1, 1, 1, 0.35), 4.0, true)
