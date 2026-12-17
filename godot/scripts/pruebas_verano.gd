extends Control
## Illustrated evidence, anchored above the regular dialogue bubble.
var style := ""
var value := 0.0
const INK := Color("24475a")
const PAPER := Color("fff7de")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _box(x: float,y: float,w: float,h: float,col: Color) -> void:
	draw_rect(Rect2(x,y,w,h),col)

func _text(s: String,at: Vector2,px: int,c: Color,width: float) -> void:
	var font := get_theme_default_font()
	while px>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		px -= 1
	draw_string(font,at,s,HORIZONTAL_ALIGNMENT_CENTER,width,px,c)

func _draw() -> void:
	var k := minf(1.0,minf(size.x/880.0,size.y/690.0))
	if style=="jump":
		draw_set_transform(Vector2(size.x/2,size.y*0.26),0,Vector2.ONE*k)
		_box(-215,0,430,87,INK)
		_text(Loc.t("vs_target"),Vector2(-204,30),20,PAPER,408)
		_box(-188,47,376,16,Color("d4e5e9"))
		_box(-188+376*1.6/2.2,47,376*0.6/2.2,16,Color("37cda1"))
		draw_circle(Vector2(-188+376*value,55),12,Color("ffb331"))
		return
	if style=="both":
		for i in 2:
			draw_set_transform(Vector2(size.x/2+(i*2-1)*188*k,size.y*0.365),0.05 if i else -0.05,Vector2.ONE*k*0.88)
			_print(i*2,true)
	else:
		draw_set_transform(Vector2(size.x/2,size.y*0.365),-0.04,Vector2.ONE*k)
		var past := style in ["album","oil"]
		var index := (0 if style=="album" else 2) if past else int(style.right(1))
		_print(index,past)

func _print(index: int,past: bool) -> void:
	_box(-192,-123,405,267,Color(0,0,0,0.27))
	_box(-202,-132,404,267,PAPER)
	_box(-190,-120,380,212,Color("97cacc"))
	_box(-190,-56,380,48,Color("f4ebd0"))
	for x in range(-183,185,24):
		_box(x,-49,7,13,Color("928a78"))
	_box(-190,-8,380,100,Color("abc374"))
	_box(-190,6,380,5,Color("d1de85"))
	# The chipped tile and the ribbon identify the same post in both prints.
	_box(-10,-19,20,11,Color("cb6d42"))
	draw_circle(Vector2([106,0,-109][index],-92),16,Color("ffec94"))
	for i in 2:
		if past and i*2!=index:
			continue
		var x := -99 if i==0 else 96
		_box(x-56,31,112,42,Color("d65342") if i==0 else Color("145b4c"))
		for s in [-1,1]:
			_box(x+43*s,31,5,42,PAPER)
			_box(x+36*s,31,2,42,PAPER)
		if i==0:
			_box(x-19,13,38,31,Color("237ca0"))
			_box(x-21,11,42,8,Color.WHITE)
			_box(x-4,15,8,7,INK)
		else:
			_box(x-12,6,24,39,Color("314726"))
			_box(x-5,-9,10,19,Color("314726"))
			_box(x-6,-10,12,7,Color("d3952d"))
			_box(x-12,17,24,16,Color("ffdb83"))
			draw_circle(Vector2(x,25),5,Color("708634"))
	var dx: int = [-87,0,86][index]
	draw_colored_polygon(PackedVector2Array([Vector2(0,54),Vector2(dx,41),Vector2(dx,48),Vector2(0,60)]),Color("55785a"))
	# A flattened ellipse on the grass, with its own perspective.
	var oval := PackedVector2Array()
	for i in 40:
		var a := i*TAU/40
		oval.append(Vector2(dx+80*cos(a),43+22*sin(a)))
	draw_colored_polygon(oval,Color(0.06,0.22,0.26,0.42))
	_box(-5,-66,10,125,Color("825238"))
	draw_colored_polygon(PackedVector2Array([Vector2(-91,-45),Vector2(-53,-82),Vector2(1,-100),Vector2(51,-82),Vector2(91,-45)]),Color("e9b55b"))
	for i in range(-85,91,17):
		draw_line(Vector2(0,-95),Vector2(i,-45),Color("c48636"),2)
	draw_line(Vector2(-92,-44),Vector2(92,-44),Color("a1612c"),6)
	_box(-6,2,12,9,Color("c92838"))
	draw_circle(Vector2(9,8),6,Color("c92838"))
	if past:
		_box(-190,-120,380,212,Color(0.95,0.71,0.31,0.13))
	var label: String = Loc.t("vs_print"+str(index)) if past else Loc.t("vs_window"+str(index))
	_text(label,Vector2(-190,122),18,INK,380)
