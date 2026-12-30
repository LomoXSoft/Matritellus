extends Control
## The mirror and the open book. Only game.gd can change the outfit, inventory or balance.
signal pick(action: String)
var weekly := []
var departments := []
var sets := {}

const Creator = preload("res://scripts/creator.gd")
const Portrait = preload("res://scripts/portrait.gd")
const Icon = preload("res://scripts/ropa_icono.gd")
const Menu = preload("res://scripts/menu.gd")
const GROUPS := [[15, 34, 28, 29, 20], [17], [0, 14, 13, 32, 33], [12]]
const SECTIONS := [15, 34, 28, 29, 20, 17, 0, 14, 13, 32, 33, 12]
const FACE := [0, 10, 12, 13, 30, 32]
const COLOURS := {0: 1, 15: 2, 17: 18}
const COLS := 4
const PAGE := COLS * 2
const SIZE := Vector2(1440, 810)
const MIRROR := Rect2(131, 80, 384, 568)
const PAPER := Color("fffcef")
const SAND := Color("efe6cf")
const LINE := Color("d7cdb6")
const BLUE := Menu.ANIL
const RED := Menu.ALMAGRE
const INK := Menu.INK
const GREEN := Color("315945")
const LOGOS := {"arm_shop_title":"maxiprecio", "arm_shop_title_zapatos":"pisacastana", "arm_shop_title_gafas":"optica"}

var sans: Font = ThemeDB.fallback_font
var pen: Font
var logo: Texture2D
var home: bool
var shop_title := ""
var owned_label := ""
var free_pair := false
var balance := 0
var action := ""
var names: Array
var labels: Array
var option := -1
var group := 0
var items: Array
var index := 0
var first := 0
var tags: Array
var colour := -1
const Yarn = preload("res://scripts/lana.gd")
var wool: Array = []
var owned_dyes := {}
var dyes: Array
var physique := ""
var outfit: Array
var saved: Array
var hit := {}
var _finger := -1
var _start := Vector2.ZERO
var _pressed := ""
var _dragged := false
var zoom := false
var angle := 0.0
var mirror: SubViewport
var snapshot: SubViewport
var photos := {}
var drawing := false
var pending := {}
var icons := {}
var message := ""
var poor := false
var timer := Timer.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pen = Menu.paint_font()
	names = Loc.t("c_values")
	labels = Loc.t("fit_sections")
	timer.one_shot = true
	timer.timeout.connect(func():
		message = ""
		queue_redraw())
	add_child(timer)
	Controls.device_changed.connect(_layout)
	get_parent().resized.connect(_layout)
	_layout()

func _exit_tree() -> void:
	pending.clear()
	icons.clear()

func _layout() -> void:
	size = SIZE
	# Both the shop and home wardrobe have their own controls on the sheet.
	var area: Vector2 = get_parent().size
	scale = Vector2.ONE * minf(area.x / SIZE.x, area.y / SIZE.y)
	position = (area - SIZE * scale) * 0.5
	_finger = -1
	queue_redraw()

func present(sel: Array, was: Array, opt: int, choices: Array, col: int, colours: Array,
		prices: Array, button: String, cash: int, shop) -> void:
	if option == -1:
		home = shop == null
		if not home:
			shop_title = Loc.t(shop.title)
			owned_label = Loc.t(shop.have)
			if LOGOS.has(shop.title):
				logo = load("res://assets/%s/rotulo.png" % LOGOS[shop.title])
		saved = was.duplicate()
	weekly = [] if home else shop.weekly
	departments = [] if home else shop.sections
	free_pair = not home and shop.free != null
	if option != opt:
		message = ""
		zoom = false
		option = opt
		for i in GROUPS.size():
			if opt in GROUPS[i]:
				group = i
	var changed := outfit != sel
	outfit = sel.duplicate()
	items = choices
	index = maxi(0, items.find(outfit[option]))
	first = index - index % PAGE
	tags = prices
	action = button
	balance = cash
	colour = col
	dyes = colours
	if DisplayServer.get_name() != "headless":
		if mirror == null:
			mirror = _portrait(sel,Vector2i(MIRROR.size))
			if home:
				snapshot = _portrait(saved,Vector2i(74,114))
		elif changed:
			mirror.get_child(2).set_look(_look(sel))
		_camera()
		_photos()
	queue_redraw()

func _look(sel: Array) -> Dictionary:
	var o := Creator.look(sel)
	if physique!="":
		o.physique = physique
	return o

func _portrait(sel: Array, pixels: Vector2i) -> SubViewport:
	var vp := Portrait.viewport(_look(sel), pixels, true)
	vp.transparent_bg = true
	vp.get_child(0).environment.background_mode = Environment.BG_CLEAR_COLOR
	# These stills render once. They need the final pose on that very frame.
	vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	if physique!="" and pixels.x==74:
		var cam := vp.get_camera_3d()
		cam.fov = 31.0
	return vp

func _camera() -> void:
	if mirror == null:
		return
	var distance := 6.25 if physique=="ternesco" else (5.95 if physique=="mazao" else 5.55)
	# Keep the feet on the painted shadow when widening the frame.
	var y := 1.14*distance/5.55
	var tilt := 0.1
	if zoom:
		distance = 3.6
		y = 0.73
		if option == 34:
			y = 0.42
			distance = 3.1
		elif option == 17:
			y = 0.22
			distance = 2.45
			tilt = 0.42
		elif option in FACE or option == Creator.CARETA:
			y = 1.56 if option == 0 else 1.35
			distance = 4.0 if option == Creator.CARETA else 3.45
		elif option in [20, 14, 28]:
			y = 0.92
	var cam: Camera3D = mirror.get_camera_3d()
	cam.look_at_from_position(Vector3(0, y + tilt, distance), Vector3(0, y, 0))
	cam.reset_physics_interpolation()
	mirror.get_child(2).rotation.y = angle
	mirror.render_target_update_mode = SubViewport.UPDATE_ONCE

func turn(value: float) -> void:
	if is_equal_approx(angle, value):
		return
	angle = value
	if mirror != null:
		mirror.get_child(2).rotation.y = angle
		mirror.render_target_update_mode = SubViewport.UPDATE_ONCE

# A pending page supersedes the last one, even while a batch is rendering.
func _photos() -> void:
	photos.clear()
	pending.clear()
	for i in range(first, first + tags.size()):
		if Creator.NOTHING.get(option) == items[i]:
			continue
		var sel := outfit.duplicate()
		sel[option] = items[i]
		if home and COLOURS.has(option):
			var dye_slot: int = COLOURS[option]
			var palette: Array = owned_dyes.get(items[i], [])
			if not palette.is_empty() and not sel[dye_slot] in palette:
				sel[dye_slot] = palette[0]
		if home and Yarn.equipped(sel,option) and not wool.is_empty() and Yarn.match_recipe(sel,wool,option)<0:
			Yarn.dress(sel,int(wool[0]),option)
		Creator.match_bottom(sel,option)
		var key := str(physique, "/", option, "/", sel)
		photos[i] = key
		if not icons.has(key):
			pending[key] = _look(sel)
	if not drawing:
		_draw_pending()

func _draw_pending() -> void:
	drawing = true
	while not pending.is_empty():
		var batch := {}
		for key in pending.keys().slice(0, 3):
			var vp := Icon.viewport(pending[key], option)
			vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			pending.erase(key)
			add_child(vp)
			batch[key] = vp
		await RenderingServer.frame_post_draw
		if not is_inside_tree() or is_queued_for_deletion():
			return
		for key in batch:
			var vp: SubViewport = batch[key]
			if key in photos.values():
				pending.erase(key)
				if icons.size() >= 48:
					for old in icons:
						if old not in photos.values():
							icons.erase(old)
							break
				var photo := vp.get_texture().get_image()
				if photo.get_format() == Image.FORMAT_RGB8:
					photo.convert(Image.FORMAT_RGBA8)
				icons[key] = ImageTexture.create_from_image(photo)
			vp.queue_free()
		queue_redraw()
	drawing = false

func receipt(text: String, error := false) -> void:
	message = text
	poor = error
	timer.start(2.4)
	queue_redraw()

func _at(p: Vector2) -> String:
	for id in hit:
		if hit[id].has_point(p):
			return id
	return ""

func spot(p: Vector2) -> String:
	var local := get_global_transform().affine_inverse() * p
	return "turn" if MIRROR.has_point(local) and _at(local) == "" else "panel"

func _page(step: int) -> String:
	if items.size() <= PAGE:
		return ""
	var pages := ceili(items.size() / float(PAGE))
	var page := posmod(floori(first / float(PAGE)) + step, pages)
	return "pick_%d" % mini(items.size() - 1, page * PAGE + index % PAGE)

func _gesture(e: InputEvent) -> String:
	var p: Vector2 = get_global_transform().affine_inverse() * e.position
	if e is InputEventScreenTouch and e.pressed and not e.canceled:
		if _finger == -1 and spot(e.position) != "turn":
			_finger = e.index
			_start = p
			_pressed = _at(p)
			_dragged = false
		return ""
	if _finger != e.index:
		return ""
	var delta := p - _start
	_dragged = _dragged or delta.length() > 22.0
	if e is InputEventScreenDrag:
		return ""
	_finger = -1
	if e.canceled:
		return ""
	if not _dragged:
		return _pressed if _at(_start) == _pressed else ""
	# Never turn a drag over Buy, Save or Wear into a tap.
	if absf(delta.x) < 82.0 or absf(delta.x) < absf(delta.y) * 1.5:
		return ""
	var step := 1 if delta.x < 0 else -1
	if _pressed.begins_with("group_"):
		return "group_%d" % posmod(group + step, GROUPS.size())
	if _pressed.begins_with("section_"):
		return "next" if step > 0 else "prev"
	if Rect2(665,240 if home else 193,710,315 if home else 360).has_point(_start):
		return _page(step)
	return ""

func input_event(e: InputEvent) -> bool:
	var id := ""
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		id = _gesture(e)
	elif e is InputEventMouseButton:
		if not e.pressed:
			return false
		if e.device == InputEvent.DEVICE_ID_EMULATION:
			return true
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			id = _page(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		else:
			if e.button_index != MOUSE_BUTTON_LEFT:
				return false
			if spot(e.position) == "turn":
				return false
			id = _at(get_global_transform().affine_inverse() * e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		var key: int = e.physical_keycode
		if home and key >= KEY_1 and key <= KEY_4:
			id = "section_%d" % GROUPS[key - KEY_1][0]
		elif home and key >= KEY_F1 and key <= KEY_F3:
			id = ("save_" if e.shift_pressed else "load_") + str(key - KEY_F1 + 1)
		elif (home or departments.size() > 1) and key == KEY_TAB:
			id = "prev" if e.shift_pressed else "next"
		elif key == KEY_V:
			id = "zoom"
		elif home and key == KEY_R:
			id = "undo"
		else:
			return false
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				var prev: bool = e.button_index == JOY_BUTTON_LEFT_SHOULDER
				id = ("prev" if prev else "next") if home or departments.size() > 1 else _page(-1 if prev else 1)
			JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT:
				if not home or not Input.is_joy_button_pressed(e.device, JOY_BUTTON_LEFT_STICK):
					return false
				var slot := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT].find(e.button_index)
				id = ("save_" if Input.is_joy_button_pressed(e.device, JOY_BUTTON_X) else "load_") + str(slot+1)
			JOY_BUTTON_RIGHT_STICK:
				id = "zoom"
			JOY_BUTTON_Y:
				if home:
					id = "undo"
			_:
				return false
	else:
		return false
	if id.begins_with("group_"):
		id = "section_%d" % GROUPS[int(id.get_slice("_",1))][0]
	if id in ["page_prev", "page_next"]:
		id = _page(-1 if id == "page_prev" else 1)
	if id in ["prev", "next"]:
		var sections: Array = SECTIONS if home else departments
		var pos := sections.find(option) + (-1 if id == "prev" else 1)
		id = "section_%d" % sections[posmod(pos, sections.size())]
	if id == "restore":
		id = "undo"
	if id == "zoom":
		zoom = not zoom
		_camera()
		queue_redraw()
	elif not id.is_empty():
		pick.emit(id)
	return true

func _text(value: String, r: Rect2, px: int, ink: Color, font: Font, left := false, wrap := false) -> void:
	if value.is_empty():
		return
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var align := HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var measure := font.get_multiline_string_size(value,align,r.size.x,px,-1,flags)
		while measure.y > r.size.y and px > 12:
			px -= 1
			measure = font.get_multiline_string_size(value,align,r.size.x,px,-1,flags)
		var start := r.position + Vector2(0,(r.size.y-measure.y)*0.5+font.get_ascent(px))
		draw_multiline_string(font,start,value,align,r.size.x,px,-1,ink,flags)
		return
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > r.size.x:
		px = maxi(12,floori(px*r.size.x/w))
	draw_string(font, Vector2(r.position.x,r.get_center().y+(font.get_ascent(px)-font.get_descent(px))*0.5),value,align,r.size.x,px,ink)

func _panel(r: Rect2, fill: Color, radius := 7, edge := Color.TRANSPARENT, border := 0) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	box.border_color = edge
	box.set_border_width_all(border)
	draw_style_box(box,r)

func _line(p: Vector2, width: float) -> void:
	draw_colored_polygon(Transform2D(Menu.LEAN,p)*Menu.brush_stroke(width,0,0.5),RED)

func _button(id: String, title: String, rect: Rect2, ink: Color) -> void:
	hit[id] = rect
	_text(title,rect.grow(-5),31,ink,pen)

func _draw() -> void:
	if option == -1:
		return
	hit.clear()
	var wall := Rect2(-position/scale,get_parent().size/scale)
	draw_rect(wall,Menu.LIME)
	draw_rect(Rect2(wall.position.x,wall.end.y-65,wall.size.x,65),BLUE)
	_draw_mirror()
	_panel(Rect2(629,35,780,686),Color("d4bd9b"))
	_panel(Rect2(627,31,780,686),PAPER,7,LINE,1)
	_draw_header()
	_draw_sections()
	for i in tags.size():
		_card(i)
	if home and items.size() <= 6:
		_note()
	_colours()
	draw_line(Vector2(670,620),Vector2(1366,620),LINE,1)
	_button("back",Loc.t("c_back" if home else "arm_leave"),Rect2(670,631,212,62),INK)
	_button("accept",action,Rect2(887,631,477,62),BLUE if home or tags[index-first] != owned_label else GREEN)
	if not Touch.on:
		draw_set_transform(Vector2(0,wall.end.y-SIZE.y))
		_footer()
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if not message.is_empty():
		var r := Rect2(98,486,450,75)
		_panel(r,PAPER,6,LINE,1)
		_text(message,r.grow(-8),24,RED if poor else GREEN,sans,false,true)

func _draw_mirror() -> void:
	var wood := Color("995939")
	var tone := Color("75855a") if home else Color("ad4932")
	var dark := Color("536644") if home else Color("863828")
	# Las puertas del ropero y las cortinas comparten la barra y el espejo.
	draw_line(Vector2(41,104),Vector2(599,104),wood,9)
	for side in [-1,1]:
		var x := 43 if side < 0 else 487
		draw_circle(Vector2(323+side*281,104),10,wood,true,-1,true)
		if home:
			_panel(Rect2(x,111,112,520),tone,6,dark,3)
			_panel(Rect2(x+10,122,92,497),Color.TRANSPARENT,5,Color("abb68a"),2)
			draw_circle(Vector2(x+56,465),9,Color("edc374"),true,-1,true)
		else:
			var base := Transform2D(0.0,Vector2(-side,1),0.0,Vector2(323+side*264,113))
			for j in 4:
				draw_circle(base*Vector2(13+j*26,-6),8,wood,false,3,true)
			for j in 4:
				var a := j*30
				var fold := PackedVector2Array([Vector2(a-3,0),Vector2(a+33,0),Vector2(64+j*13,334),Vector2(a+36,510),Vector2(a+17,516),Vector2(a-4,510),Vector2(46+j*13,334)])
				draw_colored_polygon(base*fold,tone if j%2==0 else dark)
			_panel(Rect2(base*Vector2(42 if side<0 else 106,326),Vector2(64,20)),Color("e4b85e"),5)
	_panel(Rect2(122,76,402,580),wood,130)
	draw_rect(Rect2(122,405,402,250),wood)
	_panel(Rect2(130,84,386,561),Color("d8e7e5"),124)
	draw_rect(Rect2(130,400,386,245),Color("d8e7e5"))
	draw_rect(Rect2(130,530,386,115),Color("e8dabf"))
	draw_rect(Rect2(130,521,386,9),Color("afc8cf"))
	draw_colored_polygon(PackedVector2Array([Vector2(131,322),Vector2(284,85),Vector2(330,85),Vector2(131,394)]),Color("ffffff66"))
	draw_colored_polygon(PackedVector2Array([Vector2(131,422),Vector2(349,85),Vector2(363,85),Vector2(131,443)]),Color("ffffff66"))
	if not zoom:
		draw_set_transform(Vector2(323,617),0,Vector2(1,0.12))
		draw_circle(Vector2.ZERO,112,Color("8e5f3b40"),true,-1,true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	if mirror != null:
		var points := PackedVector2Array()
		var uv := PackedVector2Array()
		for i in 41:
			points.append(Vector2(323,272)+Vector2.from_angle(PI+PI*i/40.0)*192)
		points.append(MIRROR.end)
		points.append(Vector2(MIRROR.position.x,MIRROR.end.y))
		for p in points:
			uv.append((p-MIRROR.position)/MIRROR.size)
		draw_polygon(points,PackedColorArray([Color.WHITE]),uv,mirror.get_texture())
	_text(Loc.t("arm_title" if home else "fit_store"),Rect2(124,4,398,64),43,INK,pen)
	_line(Vector2(323,65),202)
	_text(names[option][items[index]],Rect2(125,657,396,63),31,BLUE,pen)
	for side in [-1,1]:
		var p := Vector2(323 + side * 247,389)
		hit["turn_left" if side < 0 else "turn_right"] = Rect2(p-Vector2(39,39),Vector2(78,78))
		draw_circle(p,32,PAPER,true,-1,true)
		draw_arc(p+Vector2(0,5),15,PI,TAU,32,BLUE,3,true)
		var arrow := p+Vector2(side*15,6)
		draw_polyline(PackedVector2Array([arrow+Vector2(-side*10,-4),arrow,arrow+Vector2(side*4,-11)]),BLUE,3,true)
	if home:
		_panel(Rect2(10,110,133,227),PAPER,6,LINE,1)
		_text(Loc.t("fit_sets"),Rect2(17,111,118,39),22,GREEN,pen)
		for i in 3:
			var slot := str(i+1)
			var key := "F"+slot if not Touch.on and not Controls.pad else slot
			var y := 152 + i*61
			var r := Rect2(16,y,58,53)
			hit["load_"+slot] = r
			_panel(r,BLUE if sets.has(slot) else SAND,5)
			var ink := PAPER if sets.has(slot) else INK
			_text(key,Rect2(17,y,56,25),18,ink,sans)
			_text(Loc.t("fit_load_set" if sets.has(slot) else "fit_empty_set"),Rect2(17,y+24,56,26),14,ink,sans)
			r = Rect2(76,y,61,53)
			hit["save_"+slot] = r
			_text("+",Rect2(78,y,58,25),22,BLUE,sans)
			_text(Loc.t("fit_store_set"),Rect2(78,y+24,58,26),14,BLUE,sans)
	var z := Rect2(425,581,126,40)
	hit.zoom = z.grow(6)
	_panel(z,PAPER,6,LINE,1)
	draw_circle(Vector2(443,599),6,BLUE,false,2,true)
	draw_line(Vector2(447,603),Vector2(454,610),BLUE,2,true)
	_text(Loc.t("fit_full" if zoom else "fit_detail"),Rect2(458,581,86,40),19,BLUE,sans)

func _draw_header() -> void:
	var r := Rect2(671,49,195,77)
	if logo != null:
		if option == 12:
			_panel(r,Color("03786a"))
		var dims := logo.get_size()
		dims *= minf(r.size.x/dims.x,r.size.y/dims.y)
		draw_texture_rect(logo,Rect2(r.get_center()-dims*0.5,dims),false)
	else:
		_text(Loc.t("fit_house") if home else shop_title.get_slice("·",0).strip_edges(),r,31,GREEN,pen)
	_text(Loc.t("fit_mine" if home else "fit_catalog"),Rect2(883,37,306,58),39,INK,pen)
	var motto := "fit_try"
	if home:
		motto = "fit_tip"
	elif option == 17:
		motto = "fit_walk"
	elif option == 12:
		motto = "fit_gift" if free_pair else "fit_see"
	elif option in [13,30,31,32]:
		motto = "fit_profile"
	_text(Loc.t(motto),Rect2(872,93,328,34),20,RED,pen)
	_text(Loc.t("fit_home" if home else "fit_cash"),Rect2(1214,50,147,29),17,INK,sans)
	_text(_count_text() if home else Loc.t("arm_price") % balance,Rect2(1206,78,163,45),29,BLUE,pen)

func _chevron(c: Vector2, side: int, ink: Color) -> void:
	draw_polyline(PackedVector2Array([c + Vector2(-4*side,-8), c + Vector2(4*side,0), c + Vector2(-4*side,8)]),ink,4,true)

func _draw_sections() -> void:
	var x := 670
	var tabs: Array = Loc.t("fit_tabs")
	if home:
		for i in GROUPS.size():
			var w: int = [150,150,221,150][i]
			var r := Rect2(x,144,w,46)
			hit["group_%d" % i] = r
			_panel(r,BLUE if i == group else SAND,6)
			var ink := PAPER if i == group else INK
			if not Touch.on and not Controls.pad:
				draw_rect(Rect2(x+10,157,19,21),ink,false,1.5,true)
				_text(str(i+1),Rect2(x+10,157,19,21),15,ink,sans)
				r = r.grow_individual(-29,0,0,0)
			_text(tabs[i],r.grow(-5),23,ink,pen)
			x += w+8
		var sections: Array = GROUPS[group]
		var width := (519.0 if items.size() > PAGE else 695.0) / sections.size()
		for i in sections.size():
			var opt: int = sections[i]
			var rect := Rect2(670+i*width,192,width,44)
			hit["section_%d" % opt] = rect
			var name_text: String = Loc.t("c_names")[opt] if sections.size() == 1 else labels[SECTIONS.find(opt) - int(group == 2)]
			_text(name_text,rect.grow(-4),18,BLUE if opt == option else INK,sans)
			if opt == option:
				_line(Vector2(rect.get_center().x,231),minf(width-24,112))
	else:
		if departments.size() > 1:
			# Dejar sitio para los nombres en un bazar con muchos departamentos.
			var columns := ceili(departments.size()/2.0) if departments.size()>5 else departments.size()
			var width := 527.0 / columns
			for i in departments.size():
				var opt: int = departments[i]
				var r := Rect2(670+i*width,140,width-6,46)
				if departments.size()>5:
					r = Rect2(670+(i%columns)*width,130+floori(i/float(columns))*32,width-5,30)
				hit["section_%d" % opt] = r
				_panel(r,BLUE if opt == option else SAND,6)
				var caption: String = labels[SECTIONS.find(opt)] if opt in GROUPS[0] else Loc.t("c_names")[opt]
				_text(caption,r.grow(-3 if departments.size()>5 else -5),20 if departments.size()>5 else 23,PAPER if opt == option else INK,pen)
		else:
			_text(Loc.t("c_names")[option],Rect2(670,140,507,46),26,BLUE,pen,true)
		if items.size() <= PAGE:
			_text(_count_text(),Rect2(1218,140,149,43),19,INK,sans)
	if items.size() > PAGE:
		var y := 194 if home else 143
		for step in [-1,1]:
			var r := Rect2(1270+step*56,y,44,39)
			hit["page_prev" if step < 0 else "page_next"] = r.grow(6) if Touch.on else r
			_panel(r,BLUE,6)
			_chevron(r.get_center(),step,PAPER)
		_text("%d/%d" % [1+floori(first/float(PAGE)),ceili(items.size()/float(PAGE))],Rect2(1260,y,65,41),19,BLUE,sans)

func _count_text() -> String:
	return Loc.t("fit_single") if items.size() == 1 else Loc.t("fit_count") % items.size()

func _card(i: int) -> void:
	var n := first+i
	var h := 146 if home else 170
	var top := 244 if home else 196
	var r := Rect2(670+i%COLS*176,top+floori(i/float(COLS))*(h+12),165,h)
	hit["pick_%d" % n] = r
	var active := n == index
	_panel(r,PAPER,7,BLUE if active else LINE,4 if active else 1)
	var photo := Rect2(r.position+Vector2(8,6),Vector2(149,93))
	if icons.has(photos.get(n)):
		draw_texture_rect(icons[photos[n]],photo,false)
	elif Creator.NOTHING.get(option) == items[n]:
		_text("Ø",photo,44,Color("827562"),pen)
	_text(names[option][items[n]],Rect2(r.position+Vector2(6,98),Vector2(153,43)),17,BLUE if active else INK,sans,false,true)
	if home:
		if items[n] == saved[option]:
			var ticket := Rect2(r.position+Vector2(85,7),Vector2(74,24))
			_panel(ticket,GREEN,4)
			_text(tags[i],ticket.grow(-2),15,PAPER,sans)
		return
	var special: bool = items[n] in weekly and tags[i] != owned_label
	var row := Rect2(r.position+Vector2(6,140),Vector2(153,24))
	if special:
		var badge := Rect2(row.position,Vector2(99,24))
		_panel(badge,RED,4)
		_text(Loc.t("fit_week"),badge.grow(-2),15,PAPER,sans)
		row = row.grow_individual(-100,0,0,0)
	_text(tags[i],row,17,GREEN if tags[i] == owned_label else RED,sans)

func _note() -> void:
	var r := Rect2(670+maxi(0,items.size()-4)*176,410,336,129)
	hit.restore = r
	_panel(r,SAND)
	if snapshot != null:
		draw_texture_rect(snapshot.get_texture(),Rect2(r.position+Vector2(8,10),Vector2(70,108)),false)
	r = r.grow_individual(-73,0,0,0)
	_text(Loc.t("fit_wearing").to_upper(),r.grow_individual(-10,-19,-10,-79),17,GREEN,sans)
	_text(names[option][saved[option]],r.grow_individual(-12,-44,-12,-43),23,INK,pen)
	_text(Loc.t("fit_restore"),r.grow_individual(-12,-87,-12,-9),17,RED,sans)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _colours() -> void:
	if not dyes.is_empty():
		_text(Loc.t("arm_colour"),Rect2(689,564,68,42),21,BLUE,sans)
		var crochet: bool = home and Yarn.equipped(outfit,option) and not wool.is_empty()
		var selected := maxi(0,Yarn.match_recipe(outfit,dyes,option) if crochet else dyes.find(outfit[colour]))
		var start := clampi(selected-2,0,maxi(0,dyes.size()-5))
		var x := 763
		if dyes.size() > 5:
			hit.col_prev = Rect2(x,561,40,50)
			_chevron(hit.col_prev.get_center(),-1,BLUE)
			x += 40
		for i in range(start,mini(start+5,dyes.size())):
			var r := Rect2(x,567,36,36)
			hit["dye_%d" % i] = r.grow(5)
			var tint = null if crochet else Creator.swatch(colour,dyes[i])
			if crochet:
				var threads := Yarn.colours(int(dyes[i]))
				for j in 3:
					draw_rect(Rect2(x,567+j*12,36,12),Color.hex((int(threads[j])<<8)|255))
			elif tint is Array:
				draw_rect(r,tint[0])
				draw_rect(r.grow_individual(0,-10,0,-10),tint[1])
			else:
				draw_rect(r,tint)
			draw_rect(r,INK,false,1)
			draw_rect(r.grow(-3),Color("ffffff99"),false,1)
			if i == selected:
				draw_rect(r.grow(4),BLUE,false,3)
			x += 47
		if dyes.size() > 5:
			hit.col_next = Rect2(x-4,561,40,50)
			_chevron(hit.col_next.get_center(),1,BLUE)
			x += 40
		_text("%d / %d"%[selected+1,dyes.size()] if crochet else names[colour][outfit[colour]],Rect2(x,561,1199-x,50),23,BLUE,pen,true)
	elif home:
		_text(Loc.t("fit_match"),Rect2(698,561,465,52),23,BLUE,pen,true)
	if home:
		hit.undo = Rect2(1210,559,156,55)
		_text(Loc.t("fit_undo"),hit.undo,21,RED,sans)
		draw_line(Vector2(1225,604),Vector2(1350,604),RED,2)

func _footer() -> void:
	var titles: Array = Loc.t("fit_hints")
	var pad := Controls.pad
	var hints := []
	if home or departments.size() > 1:
		if home and not pad:
			hints.append(["1–4",titles[0]])
		hints.append([Controls.pad_label("lb")+" "+Controls.pad_label("rb") if pad else "Tab",titles[4]])
	hints.append(["← →",titles[1]])
	if dyes.size() > 1:
		hints.append([Controls.pad_label("lt")+" "+Controls.pad_label("rt") if pad else "Z X",Loc.t("arm_colour")])
	hints.append([Controls.pad_label("rs") if pad else "Q E",titles[2]])
	hints.append(["R3" if pad else "V",Loc.t("fit_detail")])
	if home:
		hints.append([Controls.pad_label("y") if pad else "R",Loc.t("fit_undo")])
	hints.append([Controls.pad_label("a") if pad else Controls.glyph("ok"),titles[3]])
	hints.append([Controls.pad_label("b") if pad else "Esc",Loc.t("c_back" if home else "arm_leave")])
	var w := 1390.0/hints.size()
	for i in hints.size():
		var x := 28+i*w
		var key := Rect2(x,764,clampi(hints[i][0].length()*11+14,34,72),30)
		_panel(key,Color.TRANSPARENT,4,Color("fffcef99"),1)
		_text(hints[i][0],key,16,PAPER,sans)
		_text(hints[i][1],Rect2(key.end.x+6,757,w-key.size.x-12,44),17,PAPER,sans,true)

