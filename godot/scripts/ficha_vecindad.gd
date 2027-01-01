extends Control
## The hole in the print looks straight into the main camera. Keep the creator's
## existing controls, including their input bindings, and return them to the shops.
const MenuScript = preload("res://scripts/menu.gd")
const Creator = preload("res://scripts/creator.gd")
const BLUE := Color("244475")
const RED := Color("a53725")
const INK := Color("37281b")
const PAPER := Color("fff5dd")
const BASE := Vector2(1280,720)
const WINDOW := Rect2(119,85,466,451)
const FORM := Rect2(612,60,600,610)
var hud
var print_area: Control
var _desk := preload("res://scripts/fondo_panoramico.gd").new()
var crest: TextureRect
var caption: Label
var heading: Label
var serif := SystemFont.new()
var original: StyleBox
var old_buttons: Array = []
var turns: Array[Button] = []
var club := -1

func _mount(parent: Control, child: Control, area: Rect2) -> void:
	child.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(child)
	child.position = area.position
	child.size = area.size
	child.pivot_offset = area.size * 0.5

func _type(area: Rect2, color: Color, handwritten := false) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", MenuScript.paint_font() if handwritten else serif)
	label.add_theme_color_override("font_color",color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	_mount(print_area,label,area)
	return label

func _fit(label: Label, words: String, px: int, width: int, max_height: int) -> void:
	var font := label.get_theme_font("font")
	while px > 12 and (font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > width or font.get_height(px) > max_height):
		px -= 1
	label.add_theme_font_size_override("font_size",px)
	label.text = words

func setup(owner_hud) -> void:
	hud = owner_hud
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	serif.font_names = PackedStringArray(["Georgia","Liberation Serif","Noto Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	print_area = Control.new()
	_mount(self,print_area,Rect2(Vector2.ZERO,BASE))
	var paper := TextureRect.new()
	paper.texture = load("res://assets/ficha/carpeta.png")
	_mount(print_area,paper,Rect2(Vector2.ZERO,BASE))
	crest = TextureRect.new()
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_mount(print_area,crest,Rect2(56,53,138,133))
	crest.rotation_degrees = -12
	caption = _type(Rect2(171,543,391,61),BLUE,true)
	caption.rotation_degrees = -3
	var town := _type(Rect2(182,630,360,38),Color("f9d99d"))
	town.rotation_degrees = -1.3
	_fit(town,"◆   M A D R I D E J O S    ·    L A   M A N C H A   ◆",15,355,30)
	heading = _type(Rect2(624,48,575,28),Color("7c4429"))
	var rule := ColorRect.new()
	rule.color = Color("ac8a5b")
	_mount(print_area,rule,Rect2(636,76,551,1))
	original = hud.creator_panel.get_theme_stylebox("panel")
	var clear := StyleBoxEmpty.new()
	clear.content_margin_left = 17
	clear.content_margin_right = 17
	hud.creator_panel.add_theme_stylebox_override("panel",clear)
	hud.creator_panel.custom_minimum_size = Vector2(600,600)
	hud.creator_panel.get_child(0).add_theme_constant_override("separation",4)
	hud.creator_rule.color = BLUE
	hud.creator_title.add_theme_font_override("font",MenuScript.paint_font())
	hud.creator_title.add_theme_color_override("font_color",BLUE)
	hud.creator_title.custom_minimum_size.y = 56
	hud.creator_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for arrow in [hud.creator_more_up,hud.creator_more_dn]:
		arrow.custom_minimum_size.y = 30
	for side in [hud.creator_turn_l,hud.creator_turn_r]:
		var tap: Button = hud._touch_hit_btn("rotate_left" if turns.is_empty() else "rotate_right")
		tap.mouse_filter = MOUSE_FILTER_STOP
		side[0].add_child(tap)
		turns.append(tap)
	for b in [hud.creator_rand,hud.creator_back,hud.creator_next]:
		var states := {}
		for state in ["normal","hover","pressed"]:
			states[state] = b.get_theme_stylebox(state)
			var sb := StyleBoxFlat.new()
			var main: bool = b == hud.creator_next
			sb.bg_color = (BLUE if state == "normal" else Color("355d93")) if main else (Color.TRANSPARENT if state == "normal" else Color("ecd9ac"))
			sb.set_corner_radius_all(4)
			sb.content_margin_left = 10
			sb.content_margin_right = 10
			if main:
				sb.shadow_color = Color("152b4a")
				sb.shadow_offset = Vector2(1,3)
				sb.shadow_size = 1
			b.add_theme_stylebox_override(state,sb)
		old_buttons.append([b,states])
		b.add_theme_font_override("font",MenuScript.paint_font())
		for key in ["font_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(key,PAPER if b == hud.creator_next else BLUE)
	for row in hud.creator_rows:
		row.name.add_theme_font_override("font",serif)
		row.value.add_theme_font_override("font",MenuScript.paint_font())
		for arrow in [row.lt,row.gt]:
			arrow.add_theme_font_size_override("font_size",22)
		var style: StyleBoxFlat = row.box.get_theme_stylebox("panel")
		style.set_corner_radius_all(1)
		style.border_width_bottom = 1
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	print_area.position = ((size - BASE) * 0.5).round()
	hud.creator_slot.add_theme_constant_override("margin_right",68 + int(print_area.position.x))
	hud.creator_slot.add_theme_constant_override("margin_top",38)
	hud.creator_slot.add_theme_constant_override("margin_bottom",8)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(print_area.position)
	_desk.paint(self,((size-BASE)*0.5).ceil(),BASE)

func refresh(logo: int, selected: int, tab: int) -> void:
	if logo != club:
		club = logo
		crest.texture = load("res://assets/penas/%s.png" % Creator.PENA_IDS[club])
	_fit(caption,Creator.PENAS[club],31,381,55)
	_fit(heading,Loc.t("c_form"),17,551,25)
	_fit(hud.creator_title,hud.creator_title.text,43,562,55)
	for i in range(hud.creator_tab_boxes.size()):
		var item: Array = hud.creator_tab_boxes[i]
		var s: StyleBoxFlat = item[0].get_theme_stylebox("panel")
		var here := i == tab
		s.bg_color = BLUE if here else Color("e9dbb9")
		s.set_border_width_all(0)
		s.corner_radius_bottom_left = 0
		s.corner_radius_bottom_right = 0
		item[1].add_theme_color_override("font_color",PAPER if here else Color("725433"))
	for i in range(hud.creator_rows.size()):
		var r: Dictionary = hud.creator_rows[i]
		var sb: StyleBoxFlat = r.box.get_theme_stylebox("panel")
		sb.bg_color = Color("edcf8497") if i == selected else Color.TRANSPARENT
		sb.border_color = RED if i == selected else Color("b69b6b99")
		_fit(r.name,r.name.text,21,241,30)
		_fit(r.value,r.value.text,23,192,30)
		r.name.add_theme_color_override("font_color",INK)
		r.value.add_theme_color_override("font_color",BLUE)
		for arrow in [r.lt,r.gt]:
			arrow.add_theme_color_override("font_color",RED)

func portrait_rect() -> Rect2:
	return Rect2(print_area.position + WINDOW.position,WINDOW.size)

# Measure once per outfit, before any turn. Keep the usual scale for short
# and average figures, but leave room for a high crown on a tall character.
var _portrait_height := 1.03
var _pixels_per_unit := 181.0

func fit_model(actor) -> void:
	var top := 0.0
	for part in actor.neck.get_children():
		if part is MeshInstance3D and part.visible:
			var bounds: AABB = part.transform*part.get_aabb()
			top = maxf(top,bounds.end.y)
	top *= actor.size
	_portrait_height = 1.03+maxf(top-2.10,0.0)*0.5
	_pixels_per_unit = minf(181.0,(WINDOW.size.y-55.0)/maxf(2.1,top))

func frame_camera(camera: Camera3D, feet: Vector3) -> void:
	var centre := feet + Vector3.UP * _portrait_height
	var focal := get_viewport_rect().size.y * 0.5 / tan(deg_to_rad(camera.fov) * 0.5)
	var delta := (portrait_rect().get_center() - get_viewport_rect().size * 0.5) / _pixels_per_unit
	camera.global_position = centre - camera.global_basis * Vector3(delta.x,-delta.y,-focal / _pixels_per_unit)

func restore() -> void:
	resized.disconnect(_layout)
	for tap in turns:
		tap.mouse_filter = MOUSE_FILTER_IGNORE
		tap.queue_free()
	hud.creator_panel.add_theme_stylebox_override("panel",original)
	hud.creator_panel.custom_minimum_size = hud.CREATOR_SIZE
	hud.creator_panel.get_child(0).add_theme_constant_override("separation",8)
	hud.creator_slot.add_theme_constant_override("margin_right",28)
	hud.creator_slot.add_theme_constant_override("margin_top",16)
	hud.creator_slot.add_theme_constant_override("margin_bottom",16)
	hud.creator_rule.color = Color.BLACK
	hud.creator_title.remove_theme_font_override("font")
	hud.creator_title.add_theme_font_size_override("font_size",36)
	hud.creator_title.add_theme_color_override("font_color",Color.BLACK)
	hud.creator_title.custom_minimum_size.y = 0
	for arrow in [hud.creator_more_up,hud.creator_more_dn]:
		arrow.custom_minimum_size.y = 20
	for item in old_buttons:
		var b: Button = item[0]
		for state in item[1]:
			b.add_theme_stylebox_override(state,item[1][state])
		b.remove_theme_font_override("font")
		for key in ["font_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(key,Color.WHITE if b == hud.creator_next else Color.BLACK)
	for r in hud.creator_rows:
		for arrow in [r.lt,r.gt]:
			arrow.add_theme_font_size_override("font_size",26)
		for label in [r.name,r.value]:
			label.remove_theme_font_override("font")
			label.add_theme_font_size_override("font_size",22)
		var sb: StyleBoxFlat = r.box.get_theme_stylebox("panel")
		sb.set_corner_radius_all(8)
		sb.border_width_bottom = 0
	hide()
	queue_free()
