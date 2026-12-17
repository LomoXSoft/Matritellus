extends Control
## Shared non-interactive scoreboard. The normal action and jump buttons
## remain available, including the game's rebinds and touch overlay.
var game

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _pill(x: float,y: float,w: float,h: float,col: Color) -> void:
	var r := h*0.5
	draw_rect(Rect2(x+r,y,w-h,h),col)
	draw_circle(Vector2(x+r,y+r),r,col)
	draw_circle(Vector2(x+w-r,y+r),r,col)

func _line(text: String,y: float,sz: int,col: Color) -> void:
	var font := get_theme_default_font()
	while sz>12 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>440:
		sz -= 1
	draw_string(font,Vector2(-225,y),text,HORIZONTAL_ALIGNMENT_CENTER,450,sz,col)

func _draw() -> void:
	if game==null or game.mode=="":
		return
	var small := minf(1.0,size.x/925.0)
	var hud = game.G.hud
	var x := size.x/2
	var top := 16.0
	var left: float = hud.obj_box.get_global_rect().end.x+14.0
	var right: float = hud.tally.get_global_rect().position.x-14.0 if hud.tally.is_visible_in_tree() else size.x
	if right-left>=410 and not Touch.on and hud.indicator_strip.size.x<=0:
		small = minf(small,(right-left)/488.0)
		x = clampf(x,left+244*small,right-244*small)
	else:
		top = maxf(86 if Touch.on else 16,hud._top_space(488*small))
	draw_set_transform(Vector2(x,top),0,Vector2.ONE*small)
	var cream := Color("fff6db")
	var sea := Color("12415a")
	var aqua := Color("41cfbb")
	var gold := Color("ffcd59")
	_pill(-244,4,488,100,Color("19334266"))
	_pill(-244,0,488,100,cream)
	_pill(-240,4,480,92,sea)
	_line(game.score_line(),33,23,cream)
	_pill(-186,44,372,12,Color("082c45"))
	if game.race():
		_pill(42,44,104,12,aqua)
		draw_circle(Vector2(-180+game.beat()*360,50),9,gold if game.in_zone() else cream)
	else:
		var ratio: float = game.gauge()
		_pill(-186,44,12+360*clampf(ratio,0,1),12,aqua if ratio>0.28 else gold)
	_line(game.hint(),81,17,gold)
