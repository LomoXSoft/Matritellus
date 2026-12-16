extends Control
## The Eusebio calendar shares the sleep fade's clock. It owns no game state.
const MenuScript = preload("res://scripts/menu.gd")
const DURATION := 3.5
const PAGE := Vector2(131,284)
const TILT := -1.7 * PI / 180.0
const BLUE := Color("233f5c")
const RED := Color("ab3925")
const INK := Color("533220")

var kitchen: Texture2D = load("res://assets/almanaque/cocina.png")
var _desk := preload("res://scripts/fondo_panoramico.gd").new()
var parts: Texture2D = load("res://assets/almanaque/piezas.png")
var serif := SystemFont.new()
var heavy := FontVariation.new()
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
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	heavy.base_font = serif
	heavy.variation_embolden = 0.78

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
	var sky := Vector2(829,-1)
	_piece(Rect2(0,0,640,420),sky,Color(1,1,1,1.0-light))
	var rise := smoothstep(0.57,2.93,t)
	_piece(Rect2(650,0,440,440),sky+Vector2(102,201-184*rise),Color(1,1,1,light))
	_piece(Rect2(0,946,640,140),sky+Vector2(t*7,100),Color(1,1,1,0.1+0.75*light))
	_piece(Rect2(1100,0,160,80),sky+Vector2(65+t*44,50+10*sin(t)),Color(1,1,1,light))
	var tint := Color("686284").lerp(Color.WHITE,light)
	_piece(Rect2(0,424,640,510),sky+Vector2(0,140),tint)
	draw_set_transform_matrix(frame * Transform2D(deg_to_rad(t*18-36),sky+Vector2(120,277)))
	_piece(Rect2(1060,429,212,212),Vector2(-106,-106),tint)
	draw_set_transform_matrix(frame)
	var ray := 136.0*(1.0-light)
	var top := Color(1.0,0.91,0.64,light*0.055)
	var bottom := Color(1.0,0.91,0.64,light*0.26)
	draw_polygon(PackedVector2Array([Vector2(0,388+ray),Vector2(902,0),Vector2(1440,0),
		Vector2(1440,366+ray),Vector2(341,810),Vector2(0,810)]),
		PackedColorArray([top,top,top,bottom,bottom,bottom]))
	_piece(Rect2(650,445,380,390),Vector2(1060,310))

func _line(font: Font, value: String, y: float, px: int, color: Color) -> void:
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if width > 488:
		px = floori(px*488.0/width)
	var base := y + (font.get_ascent(px)-font.get_descent(px))*0.5
	draw_string(font,Vector2(14,base),value,HORIZONTAL_ALIGNMENT_CENTER,500,px,color)

func _clock(hour: String, alpha: float) -> void:
	var ink := Color(BLUE,alpha)
	var digits := hour.split(":")
	var minutes := float(digits[1])
	var dial := Vector2(131,181)
	draw_arc(dial,32,0,TAU,64,ink,3.8,true)
	for i in 12:
		draw_circle(dial+Vector2.from_angle(i*PI/6)*26,1.9,ink,true,-1,true)
	draw_line(dial,dial+Vector2.UP.rotated((float(digits[0])+minutes/60)*PI/6)*16,ink,5,true)
	draw_line(dial,dial+Vector2.UP.rotated(minutes*TAU/60)*22,ink,3,true)
	draw_circle(dial,4,Color(RED,alpha),true,-1,true)
	draw_string(heavy,Vector2(179,205),hour,HORIZONTAL_ALIGNMENT_CENTER,246,74,ink)

func _page(day: int, hour: String) -> void:
	var font: Font = Loc.cjk if Loc.lang == "ja" and Loc.cjk != null else heavy
	_line(font,Loc.t("wd_%d" % day).to_upper(),87,77,RED)
	if before == after:
		var change := smoothstep(1.12,1.82,t)
		_clock(bedtime,1.0-change)
		_clock(hour,change)
	else:
		_clock(hour,1.0)
	for y in [244,247]:
		draw_line(Vector2(24,y),Vector2(241,y),Color("b3713d"),1.1,true)
		draw_line(Vector2(287,y),Vector2(504,y),Color("b3713d"),1.1,true)
	_line(ThemeDB.fallback_font,"✦",245,22,RED)
	var saying: String = Loc.raw("almanaque")[day]
	var hand: Font = font if Loc.lang == "ja" else pen
	if hand.get_string_size(saying,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x > 545:
		var middle := saying.length()/2
		var l := saying.rfind(" ",middle)
		var r := saying.find(" ",middle)
		var split := l if r < 0 or middle-l <= r-middle else r
		if split > 0:
			_line(hand,saying.left(split),280,31,INK)
			_line(hand,saying.substr(split+1),319,31,INK)
			return
	_line(hand,saying,297,33,INK)

func _tear() -> void:
	var lift := smoothstep(0.52,1.05,t)
	var fall := smoothstep(0.89,1.84,t)
	var fold := lift*(1.0-fall)
	var offset := Vector2(-138*fall,674*fall*fall)
	var turn := TILT+deg_to_rad(-2*lift+26*fall)
	draw_set_transform_matrix(frame*Transform2D(turn,Vector2(1,1.0-0.09*fold),0,PAGE+offset))
	draw_rect(Rect2(-4,33,528,342),Color(0.29,0.14,0.04,0.26*lift))
	_piece(Rect2(650,878,528,342),Vector2(0,29))
	_page(before,bedtime)
	if fold > 0.01:
		var tip := Vector2(528,371)
		var w := fold*138
		var triangle := PackedVector2Array([tip-Vector2(w,0),tip-Vector2(0,w),tip-Vector2(w,w)])
		draw_polygon(triangle,PackedColorArray([Color("faf1cb"),Color("dec193"),Color("fffbe6")]))
		draw_colored_polygon(PackedVector2Array([tip-Vector2(w,0),tip-Vector2(0,w),tip]),Color("b58c55"))

func _draw() -> void:
	var s := minf(size.y/810.0,size.x/1440.0)
	if s <= 0.0:
		return
	var edge := (size-Vector2(1440,810)*s)*0.5
	frame = Transform2D(0.0,Vector2.ONE*s,0,edge)
	draw_set_transform_matrix(frame)
	_desk.paint(self,edge/s)
	draw_texture(kitchen,Vector2.ZERO)
	var light := smoothstep(0.45,2.66,t)
	_window(light)
	draw_set_transform_matrix(frame * Transform2D(TILT,PAGE))
	_page(after,"08:00")
	if before != after and t < 1.84:
		_tear()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.055,0.08,0.22,0.56*(1.0-light)))

