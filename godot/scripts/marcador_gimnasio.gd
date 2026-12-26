extends Control
## Training instrument, in the same HUD slot as the summer pool games.
const INK := Color("19344c")
const PAPER := Color("fff7de")
const MINT := Color("36d6a5")
const GOLD := Color("ffce56")
const CORAL := Color("fb795f")
var gym

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _box(rect: Rect2,r: float,c: Color) -> void:
	draw_rect(rect.grow_individual(-r,0,-r,0),c)
	draw_rect(rect.grow_individual(0,-r,0,-r),c)
	for x in [rect.position.x+r,rect.end.x-r]:
		for y in [rect.position.y+r,rect.end.y-r]:
			draw_circle(Vector2(x,y),r,c,true,-1,true)

func _text(s: String,x: int,y: int,w: int,px: int,c: Color,align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := get_theme_default_font()
	while px>12 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:
		px -= 1
	draw_string(font,Vector2(x,y),s,align,w,px,c)

func _draw() -> void:
	if gym==null or not gym.active():
		return
	var g = gym.G
	var scale_ui := minf(1.0,size.x/940)
	var x := size.x*0.5
	var y := 16.0
	var left: float = g.hud.obj_box.get_global_rect().end.x+14 if g.hud.obj_box.is_visible_in_tree() else 0
	var right: float = g.hud.tally.get_global_rect().position.x-14 if g.hud.tally.is_visible_in_tree() else size.x
	if right-left>=410 and not Touch.on and g.hud.indicator_strip.size.x<=0:
		scale_ui = minf(scale_ui,(right-left)/472)
		x = clampf(x,left+236*scale_ui,right-236*scale_ui)
	else:
		y = maxf(78 if Touch.on else 16,g.hud._top_space(472*scale_ui))
	var notice = g.hud.toast_slot
	if notice.is_visible_in_tree() and not notice.low:
		y = maxf(y,notice.get_global_rect().end.y+8)
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*scale_ui)
	_box(Rect2(-236,5,472,114),20,Color("19334255"))
	_box(Rect2(-236,0,472,114),20,PAPER)
	_box(Rect2(-232,4,464,106),17,INK)
	var tint := MINT if gym.success else CORAL
	var line: String = Loc.t("gym_hint_"+gym.mode)
	if gym.ready>0:
		line = Loc.t("gym_ready")+"  "+str(ceili(gym.ready))
	elif gym.done>0:
		line = Loc.t("gym_done")
	elif gym.flash>0:
		line = Loc.t("gym_hit" if gym.success else "gym_miss")
	_text(Loc.t("gym_"+gym.mode),-212,34,168,22,PAPER)
	_text("%d / %d" % [gym.repeats,gym.goal],-45,34,90,23,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var daily: String = Loc.t("gym_practice_short") if g.coop else Loc.t("gym_today")+"  %d / %d" % [g.fisico.TRAIN-g.fisico.remaining(gym.mode!="bike"),g.fisico.TRAIN]
	_text(daily,54,34,158,17,PAPER,HORIZONTAL_ALIGNMENT_RIGHT)
	_box(Rect2(-209,48,418,17),8,Color("0c2032"))
	var zone: Vector2 = gym.ZONES[gym.mode]
	_box(Rect2(-200+zone.x*400,48,(zone.y-zone.x)*400,17),8,MINT)
	var cx: float = -200+400*gym.phase
	_box(Rect2(cx-6,41,12,31),5,tint if gym.flash>0 else PAPER)
	_text(line,-212,94,260,18,tint if gym.flash>0 else GOLD)
	if not Touch.on:
		_text(Loc.t("gym_quit"),52,94,160,16,PAPER,HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		_text("+%d" % gym.earned,62,94,150,17,PAPER,HORIZONTAL_ALIGNMENT_RIGHT)
