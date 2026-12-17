extends Control
## The Eusebio calendar shares the sleep fade's clock. It owns no game state.
const MenuScript = preload("res://scripts/menu.gd")
const DURATION := 3.5
const PAGE := Vector2(132,281)
const TILT := -PI / 180.0
const BLUE := MenuScript.ANIL
const RED := MenuScript.ALMAGRE
const INK := MenuScript.INK

var kitchen: Texture2D = load("res://assets/almanaque/cocina.png")
var parts: Texture2D = load("res://assets/almanaque/piezas.png")
var digits_font: Font = ThemeDB.fallback_font
var pen := MenuScript.paint_font()
var before: int
var after: int
var bedtime: String
var t := 0.0
var frame := Transform2D.IDENTITY

func _init() -> void:
	name = "Almanaque"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func play(day: int, hour: String, advance: bool) -> void:
	before = day
	after = (day+1)%7 if advance else day
	bedtime = hour
	at_time(0.0)
	var tw := create_tween()
	tw.tween_method(at_time,0.0,DURATION,DURATION)
	tw.tween_callback(queue_free)

func at_time(seconds: float) -> void:
	t = seconds
	modulate.a = smoothstep(0.0,0.27,t) * (1.0-smoothstep(2.94,DURATION,t))
	queue_redraw()

func _piece(src: Rect2, at: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect_region(parts,Rect2(at,src.size),src,tint)

func _window(light: float) -> void:
	# Transform all sky layers and the sail pivot from the SVG viewBox together.
	var window := frame * Transform2D(0.0,Vector2(644.0/640,676.0/650),0,Vector2(796,-15))
	draw_set_transform_matrix(window)
	_piece(Rect2(0,0,640,420),Vector2.ZERO,Color(1,1,1,1.0-light))
	var rise := smoothstep(0.69,3.32,t)
	_piece(Rect2(650,0,440,440),Vector2(102,201-184*rise),Color(1,1,1,light))
	var drift := t*8.0
	_piece(Rect2(0,946,640-drift,140),Vector2(drift,100),Color(1,1,1,0.1+0.75*light))
	_piece(Rect2(1100,0,160,80),Vector2(65+t*44,50+10*sin(t)),Color(1,1,1,light))
	var tint := Color("686284").lerp(Color.WHITE,light)
	_piece(Rect2(0,424,640,510),Vector2(0,140),tint)
	draw_set_transform_matrix(window * Transform2D(deg_to_rad(t*18-36),Vector2(120,277)))
	_piece(Rect2(1060,429,212,212),Vector2(-106,-106),tint)
	draw_set_transform_matrix(frame)
	_piece(Rect2(650,445,380,390),Vector2(1060,310))

func _line(font: Font, value: String, y: float, px: int, color: Color, curl := 0.0) -> void:
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if width > 488:
		px = floori(px*488.0/width)
	var base := y + (font.get_ascent(px)-font.get_descent(px))*0.5
	if curl > 0.0:
		# Keep the outgoing proverb inside the diagonal edge of the paper.
		var x := 264.0 - font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
		draw_string(font,Vector2(x,base),value,HORIZONTAL_ALIGNMENT_LEFT,528+371-curl-base-x,px,color)
	else:
		draw_string(font,Vector2(14,base),value,HORIZONTAL_ALIGNMENT_CENTER,500,px,color)

func _clock(hour: String, alpha: float) -> void:
	var ink := Color(RED,alpha)
	var digits := hour.split(":")
	var minutes := float(digits[1])
	var dial := Vector2(142,187)
	draw_arc(dial,27,0,TAU,64,ink,3.0,true)
	for i in 12:
		draw_circle(dial+Vector2.from_angle(i*PI/6)*22,1.6,ink,true,-1,true)
	draw_line(dial,dial+Vector2.UP.rotated((float(digits[0])+minutes/60)*PI/6)*14,ink,4,true)
	draw_line(dial,dial+Vector2.UP.rotated(minutes*TAU/60)*19,ink,3,true)
	draw_circle(dial,3,ink,true,-1,true)
	var base := dial.y + (digits_font.get_ascent(64)-digits_font.get_descent(64))*0.5
	draw_string(digits_font,Vector2(185,base),hour,HORIZONTAL_ALIGNMENT_CENTER,226,64,Color(INK,alpha))

func _page(day: int, hour: String, curl := 0.0) -> void:
	var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else pen
	var title: String = Loc.t("wd_%d" % day)
	_line(font,title,84,68,BLUE)
	var width := minf(490,font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,68).x+16)
	draw_colored_polygon(Transform2D(MenuScript.LEAN,Vector2(264,129))*MenuScript.brush_stroke(width,0,0.7),RED)
	if before == after:
		var change := smoothstep(1.12,1.82,t)
		_clock(bedtime,1.0-change)
		_clock(hour,change)
	else:
		_clock(hour,1.0)
	draw_line(Vector2(31,241),Vector2(minf(497,658-curl),241),Color("d7cdb6"),1.5,true)
	var saying: String = Loc.raw("almanaque")[day]
	if font.get_string_size(saying,HORIZONTAL_ALIGNMENT_LEFT,-1,31).x > 465:
		var middle := saying.length()/2
		var l := saying.rfind(" ",middle)
		var r := saying.find(" ",middle)
		var split := l if r < 0 or middle-l <= r-middle else r
		if split > 0:
			_line(font,saying.left(split),278,31,INK,curl)
			_line(font,saying.substr(split+1),317,31,INK,curl)
			return
	_line(font,saying,282,31,INK,curl)

func _tear() -> void:
	var lift := smoothstep(0.52,1.05,t)
	var fall := smoothstep(0.89,1.84,t)
	var fold := lift*(1.0-fall)
	var offset := Vector2(-138*fall,674*fall*fall)
	var turn := TILT+deg_to_rad(-2*lift+26*fall)
	draw_set_transform_matrix(frame*Transform2D(turn,Vector2(1,1.0-0.09*fold),0,PAGE+offset))
	var tip := Vector2(528,371)
	var w := fold*182.0
	var left := tip-Vector2(w,0)
	var right := tip-Vector2(0,w)
	var paper := PackedVector2Array([Vector2(0,29),Vector2(528,29),right,left,Vector2(0,371)])
	draw_colored_polygon(Transform2D(0,Vector2(-3,4))*paper,Color(0.29,0.14,0.04,0.18*lift))
	draw_colored_polygon(paper,Color("fffcef"))
	_page(before,bedtime,w)
	if w > 1:
		draw_polygon(PackedVector2Array([left,right,tip-Vector2(w,w)]),
			PackedColorArray([Color("f3e7cf"),Color("f3e7cf"),Color("d8c6a5")]))

func _kitchen(margin: Vector2) -> void:
	# Continue the painted wall and tile border on wider displays.
	draw_rect(Rect2(-margin,Vector2(1440,810)+margin*2),MenuScript.LIME)
	draw_rect(Rect2(-margin.x,744,1440+2*margin.x,66+margin.y),BLUE)
	if margin.x > 0:
		# The tile pattern repeats every 116 * 0.57 pixels. Continue its phase at the jamb.
		var tile_width := 66.12
		var shade := Rect2(9*tile_width,678,tile_width,66)
		for i in ceili(margin.x/tile_width):
			draw_texture_rect_region(kitchen,Rect2(-tile_width*(i+1),678,tile_width,66),shade)
		var x := 1440.0
		while x < 1440+margin.x:
			var start := fmod(x,tile_width) if x == 1440 else 0.0
			var w := tile_width-start
			draw_texture_rect_region(kitchen,Rect2(x,678,w,66),Rect2(shade.position.x+start,678,w,66))
			x += w
		# Extend the same diagonal shaft of sunlight onto the extra wall.
		var extra := minf(556,margin.x)
		draw_colored_polygon(PackedVector2Array([Vector2(0,434),Vector2(0,744),
			Vector2(-extra,744),Vector2(-extra,434+extra*0.554)]),Color("ffe5a94b"))
		draw_rect(Rect2(1440,0,15,661),Color("995939"))
		draw_rect(Rect2(1440,661,45,63),Color("995939"))
		draw_rect(Rect2(1440,661,45,20),Color("d49b66"))
	draw_texture(kitchen,Vector2.ZERO)

func _draw() -> void:
	var s := minf(size.y/810.0,size.x/1440.0)
	if s <= 0.0:
		return
	var edge := (size-Vector2(1440,810)*s)*0.5
	frame = Transform2D(0.0,Vector2.ONE*s,0,edge)
	draw_set_transform_matrix(frame)
	_kitchen(edge/s)
	var light := smoothstep(0.45,2.77,t)
	_window(light)
	draw_set_transform_matrix(frame * Transform2D(TILT,PAGE))
	_page(after,"08:00")
	if before != after and t < 1.84:
		_tear()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.055,0.08,0.22,0.56*(1.0-light)))

