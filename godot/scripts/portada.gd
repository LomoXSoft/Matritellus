extends CanvasLayer
## One newspaper, either a full edition or a non-interactive clipping.
signal dismissed
const INK := Color("271f19")
const RED := Color("a73223")
const BLUE := Color("244a72")
const CREAM := Color("fff4df")
const DIR := "res://assets/diario/"
var serif := SystemFont.new()
var bold := FontVariation.new()
var stage: Control
var root: Control
var ready_at := 0
var small := false

func _mount(parent: Node, child: Control, rect: Rect2) -> void:
	child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(child)
	child.position = rect.position
	child.size = rect.size
	child.pivot_offset = rect.size / 2.0

func _picture(parent: Control, path: String, box: Rect2) -> TextureRect:
	var pic := TextureRect.new()
	# New in-game photos may precede the editor's first import on a development checkout.
	if not ResourceLoader.exists(path+".png") and FileAccess.file_exists(path+".png"):
		var photo := Image.load_from_file(path+".png")
		if photo!=null:
			pic.texture = ImageTexture.create_from_image(photo)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_mount(parent,pic,box)
			return pic
	pic.texture = load(path + ".png")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mount(parent, pic, box)
	return pic

func _type(parent: Control, words: String, box: Rect2, px: int, color: Color, heavy := false, wrap := false, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", bold if heavy else serif)
	l.add_theme_color_override("font_color", color)
	_mount(parent, l, box)
	l.text = words
	for s in range(px, 10, -1):
		l.add_theme_font_size_override("font_size", s)
		l.size = box.size
		var m := l.get_minimum_size()
		if m.x <= box.size.x and m.y <= box.size.y:
			break
	l.size = box.size
	return l

func _panel(parent: Control, rect: Rect2, fill: Color, stroke: Color, border: int) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_border_width_all(border)
	style.border_color = stroke
	style.set_corner_radius_all(3)
	style.shadow_size = 6
	style.shadow_offset = Vector2(1,4)
	panel.add_theme_stylebox_override("panel",style)
	_mount(parent,panel,rect)
	return panel

func display(d: Dictionary, brief: bool, archive: bool) -> void:
	layer = 109 if brief else 110
	small = brief
	set_process_input(not small)
	serif.font_names = PackedStringArray(["Georgia","Liberation Serif","Noto Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	bold.base_font = serif
	bold.variation_embolden = 1.0
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not small:
		var table := _picture(root, DIR + "mantel", Rect2(0,0,1440,810))
		table.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage = Control.new()
	_mount(root, stage, Rect2(0,0,1440,810))
	root.resized.connect(_layout)
	_layout()
	if small:
		_brief(d)
		return
	var paper := Control.new()
	_mount(stage,paper,Rect2(154,32,1132,680))
	_picture(paper,DIR + "papel",Rect2(-40,-36,1220,790))
	var accent := RED if d.bad else BLUE
	var side := Color("743226")
	_type(paper,Loc.t("di_year").to_upper(),Rect2(42,50,176,27),20,side,true)
	_type(paper,Loc.t("di_price").to_upper(),Rect2(914,50,176,27),20,side,true)
	_type(paper,Loc.t("di_extra" if d.section == Loc.t("m1") else "di_staff"),Rect2(36,84,188,30),19,side)
	_type(paper,Loc.t("di_credit"),Rect2(905,84,194,30),19,side)
	_type(paper,"MADRIDEJOS · LA MANCHA",Rect2(42,149,282,39),18,side,true,false,HORIZONTAL_ALIGNMENT_LEFT)
	_type(paper,String(d.section).to_upper(),Rect2(330,149,472,39),18,side,true)
	_type(paper,Loc.t("di_edition").to_upper(),Rect2(812,149,278,39),18,side,true,false,HORIZONTAL_ALIGNMENT_RIGHT)
	var title := _type(paper,d.title,Rect2(42,188,1048,122),88,INK,true)
	# Compress a long headline a little, as a newspaper compositor would.
	if title.get_theme_font_size("font_size") < 66 and not "\n" in d.title:
		title.size.x = 1330
		title.pivot_offset = Vector2.ZERO
		title.scale.x = 1048.0/1330
		for px in range(66, 20, -1):
			title.add_theme_font_size_override("font_size",px)
			if title.get_minimum_size().x <= 1330:
				break
		title.size.x = 1330
	_picture(paper,DIR + d.scene,Rect2(42,327,552,278))
	if d.person == "eufrasia":
		# The photograph from the will already includes the frame and mourning ribbon.
		var portrait := Control.new()
		_mount(paper,portrait,Rect2(64,345,167,226))
		portrait.rotation_degrees = -4
		_picture(portrait,"res://assets/testamento/retrato",Rect2(-14,-12.5,205,262))
		var nameplate := _type(portrait,Loc.t("story_photo"),Rect2(6,178,155,44),20,INK)
		nameplate.add_theme_font_override("font",preload("res://scripts/menu.gd").paint_font())
	elif d.person != "":
		var path: String = "res://assets/menu/vecinos/" + d.person
		if not ResourceLoader.exists(path + ".png"):
			path = DIR + d.person
		var frame := _panel(paper,Rect2(60,343,181,233),CREAM,CREAM,2)
		frame.rotation_degrees = -4
		_picture(frame,path,Rect2(7,7,167,206)).stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Long captions can take a second line in the lower margin instead of shrinking to fine print.
	var wrap_caption := serif.get_string_size(d.caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 552
	var caption_box := Rect2(104,606,428,51) if wrap_caption else Rect2(42,610,552,42)
	_type(paper,d.caption,caption_box,20,INK,false,wrap_caption)
	_type(paper,String(d.lead).to_upper(),Rect2(646,322,440,36),21,accent,true,false,HORIZONTAL_ALIGNMENT_LEFT)
	_type(paper,d.body,Rect2(646,360,440,176),29,INK,false,true,HORIZONTAL_ALIGNMENT_LEFT)
	var rule := ColorRect.new()
	rule.color = Color("987158")
	_mount(paper,rule,Rect2(646,546,440,2))
	_type(paper,d.quote,Rect2(648,552,436,67),26,accent,true,true)
	_type(paper,String(d.credit).to_upper(),Rect2(646,620,440,30),17,side)
	paper.rotation_degrees = -1.3
	var t := create_tween().set_parallel()
	t.tween_property(paper,"position",paper.position,0.42).from(Vector2(-106,882)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(paper,"rotation_degrees",-1.3,0.42).from(18.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not d.bad:
		var stamp := _panel(paper,Rect2(333,518,246,61),Color("fff0d6ed"),BLUE,4)
		stamp.rotation_degrees = -10
		_type(stamp,Loc.t("stamp_done"),Rect2(10,4,226,53),36,BLUE,true)
		stamp.scale = Vector2.ONE * 1.65
		stamp.modulate.a = 0.0
		t.tween_property(stamp,"modulate:a",1.0,0.10).set_delay(0.39)
		t.tween_property(stamp,"scale",Vector2.ONE,0.14).set_delay(0.39).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var action: String = Loc.t("m_back") if archive else (Loc.t("di_retry") if d.bad else Loc.t("tch_go_on"))
	var button := _panel(stage,Rect2(1100,729,236,60),Color("354f80"),Color("abb8ca"),1)
	button.rotation_degrees = -1.5
	var label := _type(button,action + ("  ↻" if d.bad and not archive else "  →"),Rect2(8,0,220,60),29,CREAM)
	label.add_theme_font_override("font",preload("res://scripts/menu.gd").paint_font())
	ready_at = Time.get_ticks_msec() + 300
	Sfx._play(load(DIR + ("papel.wav" if d.bad or archive else "aplausos.wav")), -6.0)

func _layout() -> void:
	stage.scale = Vector2.ONE * minf(root.size.x/1440,root.size.y/810)
	stage.position = (root.size - stage.size) * 0.5

func _brief(d: Dictionary) -> void:
	var slip := _panel(stage,Rect2(927,146,474,147),Color("f7edd1"),Color("b29a76"),2)
	slip.rotation_degrees = -2
	var brand := _type(slip,"tierra × plana",Rect2(18,3,200,52),30,RED)
	brand.add_theme_font_override("font",preload("res://scripts/menu.gd").paint_font())
	_type(slip,Loc.t("stamp_done"),Rect2(223,10,233,38),22,BLUE,true)
	var line := ColorRect.new()
	line.color = RED
	_mount(slip,line,Rect2(16,54,442,2))
	_type(slip,d.title.replace("\n"," "),Rect2(15,58,444,78),29,INK,true,true)
	var t := create_tween()
	t.tween_property(slip,"position:x",927.0,0.28).from(1460.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_interval(3.2)
	t.tween_property(slip,"modulate:a",0.0,0.3)
	t.tween_callback(queue_free)

func _input(e: InputEvent) -> void:
	if small:
		return
	if e is InputEventKey and e.physical_keycode == KEY_F12:
		return
	get_viewport().set_input_as_handled()
	if Time.get_ticks_msec() < ready_at:
		return
	if e.is_action_pressed("m_accept") or e.is_action_pressed("interact") or e.is_action_pressed("m_back") \
			or (e is InputEventScreenTouch and e.index == 0 and e.pressed and not e.canceled) \
			or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION):
		dismissed.emit()
