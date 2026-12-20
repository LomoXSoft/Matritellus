extends Control
## The enlarged live reels share their state with the three cabinet windows.
var machine
var font: Font

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = get_theme_default_font()
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	resized.connect(queue_redraw)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var v := get_viewport_rect().size
	var k := minf(1.34,minf(v.x/740.0,v.y/(660.0 if machine.model==0 else 850.0)))
	scale = Vector2.ONE*k
	position = Vector2((v.x-416*k)/2,0.137*v.y)

func _tile(r: Rect2,c: Color,radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = c
	style.set_corner_radius_all(radius)
	draw_style_box(style,r)

func _center(word: String,point: Vector2,px: int,ink: Color) -> void:
	var baseline := point.y+(font.get_ascent(px)-font.get_descent(px))*0.5
	draw_string(font,Vector2(point.x-200,baseline),word,HORIZONTAL_ALIGNMENT_CENTER,400,px,ink)

func _draw() -> void:
	if not is_instance_valid(machine):
		return
	var edge := Color.hex((machine.NEON[machine.model]<<8)|255)
	var paint := Color.hex((machine.PAINT[machine.model]<<8)|255)
	var rows := 1 if machine.model==0 else 3
	var height := 188 if rows==1 else 274
	_tile(Rect2(0,5,416,height),Color(0,0,0,0.38),24)
	_tile(Rect2(0,0,416,height),edge,24)
	_tile(Rect2(4,4,408,height-8),paint,21)
	_center(machine.NAMES[machine.model].to_upper(),Vector2(208,23),23,Color.WHITE)
	for side in [0,1]:
		for i in 4:
			draw_circle(Vector2(24+side*307+i*20,24),3.7,edge)
	if machine.pick>=0:
		_coin()
		return
	var sy := 108 if rows==1 else 63
	var h := 46+rows*sy
	var winners := {}
	for k in machine.won_lines:
		for i in machine.LINES[k]:
			if rows>1 or machine.values.count(machine.values[i])>1:
				winners[i] = true
	for col in 3:
		var x := 19.0+col*129
		for row in rows:
			var i := row*3+col
			var y := 46+row*sy
			var ix: int = machine.values[i]
			var ink := Color.hex((machine.COLORS[ix]<<8)|255)
			var win := winners.has(i)
			_tile(Rect2(x,y,119,sy-2),Color("ffb936") if win else Color("171628"),10)
			_tile(Rect2(x+4,y+4,111,sy-10),Color("ffeb94") if win else Color("fffdf5"),7)
			var word: String = machine.SYMBOLS[ix]
			var px := (40 if word=="BAR" else 71) if rows==1 else (29 if word=="BAR" else 42)
			_center(word,Vector2(x+59.5,y+sy/2.0-1),px,ink)
		if machine.fixed<3:
			_tile(Rect2(x+11,h+9,97,9),Color("80ffba") if col<machine.fixed else (edge if col==machine.fixed else Color("191b38")),4)
	if machine.fixed==3:
		_center("+%d €"%machine.prize,Vector2(208,h+14),22,Color("ffeb94") if machine.prize else Color.WHITE)

func _coin() -> void:
	var t := clampf(machine.flight/machine.FLIP_TIME,0,1)
	var spin := cos((1-pow(1-t,1.35))*PI*9.0)
	var cx := Vector2(208,159-37*sin(PI*t))
	var face: int = machine.side if spin<=0 else 1-machine.side
	var rim := Color("915110")
	var gold := Color("ffce46")
	var hi := Color("fff1a6")
	draw_set_transform(Vector2(208,238),0,Vector2(1.0-0.44*sin(PI*t),0.14))
	draw_circle(Vector2.ZERO,62,Color("111338"))
	draw_set_transform(cx,0,Vector2(1,maxf(absf(spin),0.063)))
	draw_circle(Vector2(0,5),68,rim)
	draw_circle(Vector2.ZERO,68,hi)
	draw_circle(Vector2.ZERO,64,gold)
	draw_arc(Vector2.ZERO,56,0,TAU,56,rim,2,true)
	for j in 28:
		draw_circle(Vector2.from_angle(j*TAU/28)*60,1.63,rim)
	if face==0:
		_center("1€",Vector2(0,-10),43,rim)
	else:
		draw_rect(Rect2(-5,-33,10,46),rim)
		draw_rect(Rect2(-23,-15,46,10),rim)
	_center(machine._side_name(face).to_upper(),Vector2(0,27),16,rim)
	draw_set_transform(Vector2.ZERO)
	if not machine.flipping:
		_center("%d €"%machine.prize,Vector2(208,250),25,hi)
