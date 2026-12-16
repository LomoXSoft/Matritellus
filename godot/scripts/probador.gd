extends Control
## The mirror and the open book. Only game.gd can change the outfit, inventory or balance.
signal pick(action: String)

const Creator = preload("res://scripts/creator.gd")
const Portrait = preload("res://scripts/portrait.gd")
const Icon = preload("res://scripts/ropa_icono.gd")
const Menu = preload("res://scripts/menu.gd")
const GROUPS := [[15, 28, 29, 20], [17], [0, 14, 13, 32, 33], [12]]
const SECTIONS := [15, 28, 29, 20, 17, 0, 14, 13, 32, 33, 12]
const FACE := [0, 12, 13, 30, 32]
const COLOURS := {0: 1, 15: 2, 17: 18}
const COLS := 4
const PAGE := COLS * 2
const SIZE := Vector2(1440, 810)
const MIRROR := Rect2(131, 80, 384, 568)
const CREAM := Color("fff0cc")
const RED := Color("aa3420")
const INK := Color("392518")
const GREEN := Color("315945")
const BLUE := Color("193a65")
const LOGOS := {"arm_shop_title":"maxiprecio", "arm_shop_title_zapatos":"pisacastana", "arm_shop_title_gafas":"optica"}

var serif := SystemFont.new()
var heavy := FontVariation.new()
var pen: Font
var background: Texture2D
var _desk := preload("res://scripts/fondo_panoramico.gd").new()
var logo: Texture2D
var accent: Color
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
var dyes: Array
var outfit: Array
var saved: Array
var hit := {}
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
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [ThemeDB.fallback_font]
	heavy.base_font = serif
	heavy.variation_embolden = 0.75
	pen = Menu.paint_font()
	names = Loc.t("c_values")
	labels = Loc.t("fit_sections")
	timer.one_shot = true
	timer.timeout.connect(func():
		message = ""
		queue_redraw())
	add_child(timer)
	Controls.device_changed.connect(queue_redraw)
	get_parent().resized.connect(_layout)
	_layout()

func _exit_tree() -> void:
	pending.clear()
	icons.clear()

func _layout() -> void:
	size = SIZE
	var area: Vector2 = get_parent().size
	var s := minf(area.x / SIZE.x, area.y / SIZE.y)
	scale = Vector2.ONE * s
	position = (area - SIZE * s) * 0.5
	queue_redraw()

func present(sel: Array, was: Array, opt: int, choices: Array, col: int, colours: Array,
		prices: Array, button: String, cash: int, shop) -> void:
	if background == null:
		home = shop == null
		accent = GREEN if home else BLUE
		background = load("res://assets/probador/ropero.png" if home else "res://assets/probador/tienda.png")
		if not home:
			shop_title = Loc.t(shop.title)
			owned_label = Loc.t(shop.have)
			if LOGOS.has(shop.title):
				logo = load("res://assets/%s/rotulo.png" % LOGOS[shop.title])
		saved = was.duplicate()
	free_pair = not home and shop.free != null
	if option != opt:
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
			mirror.get_child(2).set_look(Creator.look(sel))
		_camera()
		_photos()
	queue_redraw()

func _portrait(sel: Array, pixels: Vector2i) -> SubViewport:
	var vp := Portrait.viewport(Creator.look(sel), pixels, true)
	vp.transparent_bg = true
	vp.get_child(0).environment.background_mode = Environment.BG_CLEAR_COLOR
	# These stills render once. They need the final pose on that very frame.
	vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	return vp

func _camera() -> void:
	if mirror == null:
		return
	var y := 1.14
	var distance := 5.55
	var tilt := 0.1
	if zoom:
		distance = 3.6
		y = 0.73
		if option == 17:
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
		var key := str(option, "/", sel)
		photos[i] = key
		if not icons.has(key):
			pending[key] = Creator.look(sel)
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

func input_event(e: InputEvent) -> bool:
	var id := ""
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			return false
		if e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			id = _page(-1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		else:
			if e is InputEventMouseButton and e.button_index != MOUSE_BUTTON_LEFT:
				return false
			if spot(e.position) == "turn":
				return false
			id = _at(get_global_transform().affine_inverse() * e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		var key: int = e.physical_keycode
		if home and key >= KEY_1 and key <= KEY_4:
			id = "section_%d" % GROUPS[key - KEY_1][0]
		elif home and key == KEY_TAB:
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
				id = ("prev" if prev else "next") if home else _page(-1 if prev else 1)
			JOY_BUTTON_RIGHT_STICK:
				id = "zoom"
			JOY_BUTTON_Y:
				if home:
					id = "undo"
			_:
				return false
	else:
		return false
	if id in ["page_prev", "page_next"]:
		id = _page(-1 if id == "page_prev" else 1)
	if id in ["prev", "next"]:
		var pos := SECTIONS.find(option) + (-1 if id == "prev" else 1)
		id = "section_%d" % SECTIONS[posmod(pos, SECTIONS.size())]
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

func _tilt(rect: Rect2, degrees: float) -> void:
	var centre := rect.get_center()
	draw_set_transform_matrix(Transform2D(deg_to_rad(degrees),centre).translated_local(-centre))

func _paper(rect: Rect2, fill: Color, edge: Color, width := 1.0) -> void:
	draw_rect(Rect2(rect.position+Vector2(1,3),rect.size),Color("421e133b"))
	draw_rect(rect,fill)
	draw_rect(rect,edge,false,width,true)

func _button(id: String, title: String, rect: Rect2, ink: Color) -> void:
	hit[id] = rect
	_paper(rect,ink,INK,2)
	draw_dashed_line(rect.position+Vector2(5,5),rect.position+Vector2(rect.size.x-5,5),Color("e7b662"),1.5,4)
	draw_dashed_line(rect.end-Vector2(5,5),rect.end-Vector2(rect.size.x-5,5),Color("e7b662"),1.5,4)
	for x in [rect.position.x+5,rect.end.x-5]:
		draw_dashed_line(Vector2(x,rect.position.y+7),Vector2(x,rect.end.y-7),Color("e7b662"),1.5,4)
	_text(title,rect.grow(-8),26,CREAM,heavy)

func _draw() -> void:
	if background == null:
		return
	hit.clear()
	_desk.paint(self,position/scale)
	draw_texture(background,Vector2.ZERO)
	_draw_mirror()
	_draw_header()
	_draw_sections()
	for i in tags.size():
		_card(i)
	if home and items.size() <= 6:
		_note()
	_colours()
	draw_dashed_line(Vector2(689,618),Vector2(1366,618),Color("ae7747"),1.5,6)
	_button("back",Loc.t("c_back" if home else "arm_leave"),Rect2(689,633,201,54),accent)
	_button("accept",action,Rect2(909,633,457,54),RED if home or tags[index-first] != owned_label else GREEN)
	_footer()
	if not message.is_empty():
		var r := Rect2(98,486,450,75)
		_tilt(r,-3)
		_paper(r,CREAM,RED if poor else GREEN,3)
		_text(message,r.grow(-8),24,RED if poor else GREEN,heavy,false,true)

func _draw_mirror() -> void:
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
	var sign := Rect2(224,16,198,62)
	_tilt(sign,-1.5)
	_text(Loc.t("arm_title" if home else "fit_store"),sign,36,CREAM,pen)
	var label := Rect2(174,651,298,55)
	_tilt(label,-2)
	_text(names[option][items[index]],label,28,INK,pen)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for side in [-1,1]:
		var p := Vector2(323 + side * 231,389)
		hit["turn_left" if side < 0 else "turn_right"] = Rect2(p-Vector2(39,39),Vector2(78,78))
		draw_circle(p+Vector2(2,4),36,Color("421e134a"),true,-1,true)
		draw_circle(p,35,CREAM,true,-1,true)
		for radius in [30,33]:
			draw_circle(p,radius,INK,false,1,true)
		draw_arc(p+Vector2(0,5),15,PI,TAU,32,RED,3,true)
		var arrow := p+Vector2(side*15,6)
		draw_polyline(PackedVector2Array([arrow+Vector2(-side*10,-4),arrow,arrow+Vector2(side*4,-11)]),RED,3,true)
	var z := Rect2(425,581,126,40)
	hit.zoom = z.grow(6)
	_paper(z,CREAM,INK)
	draw_circle(Vector2(443,599),6,accent,false,2,true)
	draw_line(Vector2(447,603),Vector2(454,610),accent,2,true)
	_text(Loc.t("fit_full" if zoom else "fit_detail"),Rect2(458,581,86,40),19,accent,heavy)

func _draw_header() -> void:
	var r := Rect2(692,56,208,74)
	_tilt(r,-2)
	if logo != null:
		_paper(r,Color("03786a") if option == 12 else Color.WHITE,Color("cdb398"))
		var dims := logo.get_size()
		dims *= minf(r.size.x/dims.x,r.size.y/dims.y)
		draw_texture_rect(logo,Rect2(r.get_center()-dims*0.5,dims),false)
	else:
		_text(Loc.t("fit_house") if home else shop_title.get_slice("·",0).strip_edges(),Rect2(695,49,202,57),34,accent,pen)
		_text("M A D R I D E J O S" if home else shop_title.get_slice("·",1),Rect2(695,102,202,27),16,accent,heavy)
		draw_line(Vector2(692,130),Vector2(900,130),accent,2)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_text(Loc.t("fit_mine" if home else "fit_catalog"),Rect2(909,46,282,58),39,accent,heavy)
	var motto := "fit_try"
	if home:
		motto = "fit_tip"
	elif option == 17:
		motto = "fit_walk"
	elif option == 12:
		motto = "fit_gift" if free_pair else "fit_see"
	elif option in [13,30,31,32]:
		motto = "fit_profile"
	_text(Loc.t(motto),Rect2(905,96,296,34),19,RED,pen)
	r = Rect2(1209,55,157,74)
	_tilt(r,2)
	_paper(r,Color("213a31"),Color("c67535"),3)
	_text(Loc.t("fit_home" if home else "fit_cash"),Rect2(1214,56,147,29),18,CREAM,pen)
	_text(_count_text() if home else Loc.t("arm_price") % balance,Rect2(1217,79,141,45),34,Color("ffdc7f"),pen)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _count_text() -> String:
	return Loc.t("fit_single") if items.size() == 1 else Loc.t("fit_count") % items.size()

func _draw_sections() -> void:
	var x := 691
	var tabs: Array = Loc.t("fit_tabs")
	if home:
		for i in GROUPS.size():
			var w: int = [149,149,218,148][i]
			var r := Rect2(x,144,w,46)
			hit["section_%d" % GROUPS[i][0]] = r
			draw_rect(r,accent if i == group else Color("edd39e"))
			draw_rect(r,Color("b38647"),false,1)
			var ink := CREAM if i == group else INK
			if not Touch.on and not Controls.pad:
				draw_rect(Rect2(x+10,157,19,21),ink,false,1.5,true)
				_text(str(i+1),Rect2(x+10,157,19,21),15,ink,serif)
				r = r.grow_individual(-29,0,0,0)
			_text(tabs[i],r.grow(-5),22,ink,heavy)
			x += w+4
		var sections: Array = GROUPS[group]
		var width := (519.0 if items.size() > PAGE else 676.0) / sections.size()
		for i in sections.size():
			var opt: int = sections[i]
			var rect := Rect2(691+i*width,192,width,44)
			hit["section_%d" % opt] = rect
			var name_text: String = Loc.t("c_names")[opt] if sections.size() == 1 else labels[SECTIONS.find(opt) - int(group == 2)]
			_text(name_text,rect.grow(-4),19,RED if opt == option else INK,heavy)
			if opt == option:
				draw_rect(Rect2(rect.position.x+7,229,width-14,3),RED)
	else:
		draw_rect(Rect2(691,144,676,46),accent)
		_text(shop_title,Rect2(701,144,656,46),25,CREAM,heavy)
		_text(Loc.t("c_names")[option].to_upper(),Rect2(693,192,507,43),20,RED,heavy,true)
		if items.size() <= PAGE:
			_text(_count_text(),Rect2(1218,192,149,43),19,INK,serif)
	draw_rect(Rect2(691,188,676,3),accent)
	if items.size() > PAGE:
		for step in [-1,1]:
			var r := Rect2(1270+step*56,194,44,39)
			hit["page_prev" if step < 0 else "page_next"] = r
			draw_rect(r,accent)
			_text("‹" if step < 0 else "›",r,33,CREAM,heavy)
		_text("%d/%d" % [1+floori(first/float(PAGE)),ceili(items.size()/float(PAGE))],Rect2(1260,193,65,41),19,accent,heavy)

func _card(i: int) -> void:
	var n := first+i
	var r := Rect2(691+i%COLS*172,241+floori(i/float(COLS))*159,159,147)
	hit["pick_%d" % n] = r
	var active := n == index
	_paper(r,Color("fffaf0"),RED if active else Color("c6ae89"),3 if active else 1)
	var photo := Rect2(r.position+Vector2(5,5),Vector2(149,93))
	draw_rect(photo,Color("cedbd6"))
	if icons.has(photos.get(n)):
		draw_texture_rect(icons[photos[n]],photo,false)
	elif Creator.NOTHING.get(option) == items[n]:
		_text("Ø",photo,44,Color("876443"),pen)
	_text(names[option][items[n]],Rect2(r.position+Vector2(4,100),Vector2(151,45)),18,RED if active else INK,heavy,false,true)
	var owned: bool = home or tags[i] == owned_label
	var w := 81 if owned else 59
	var ticket := Rect2(r.end-Vector2(w-2,77 if owned else 138),Vector2(w,27))
	_tilt(ticket,-4 if owned else 6)
	draw_rect(Rect2(ticket.position+Vector2(-1,2),ticket.size),Color("4129133a"))
	draw_rect(ticket,GREEN if owned else Color("ffedb9"))
	draw_circle(ticket.position+Vector2(6,13),2.6,Color("c89342"))
	_text(tags[i],ticket.grow_individual(-10,0,-3,0),16,CREAM if owned else RED,heavy)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _note() -> void:
	var r := Rect2(691+maxi(0,items.size()-4)*172,405,325,129)
	hit.restore = r
	_tilt(r,2)
	_paper(r,Color("ffeaab"),Color("e2cc95"))
	for y in range(433,534,25):
		draw_line(Vector2(r.position.x+8,y),Vector2(r.end.x-8,y),Color("d4b67c88"))
	draw_rect(Rect2(r.get_center().x-54,396,108,20),Color("dbbe76a6"))
	if snapshot != null:
		draw_texture_rect(snapshot.get_texture(),Rect2(r.position+Vector2(8,10),Vector2(70,108)),false)
	r = r.grow_individual(-73,0,0,0)
	_text(Loc.t("fit_wearing").to_upper(),r.grow_individual(-10,-19,-10,-79),17,GREEN,heavy)
	_text(names[option][saved[option]],r.grow_individual(-12,-44,-12,-43),23,INK,pen)
	_text(Loc.t("fit_restore"),r.grow_individual(-12,-87,-12,-9),17,RED,heavy)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _colours() -> void:
	if not dyes.is_empty():
		_text(Loc.t("arm_colour"),Rect2(689,564,68,42),21,accent,heavy)
		var selected := maxi(0,dyes.find(outfit[colour]))
		var start := clampi(selected-2,0,maxi(0,dyes.size()-5))
		var x := 763
		if dyes.size() > 5:
			hit.col_prev = Rect2(x,561,40,50)
			_text("‹",hit.col_prev,34,accent,heavy)
			x += 40
		for i in range(start,mini(start+5,dyes.size())):
			var r := Rect2(x,567,36,36)
			hit["dye_%d" % i] = r.grow(5)
			var tint = Creator.swatch(colour,dyes[i])
			if tint is Array:
				draw_rect(r,tint[0])
				draw_rect(r.grow_individual(0,-10,0,-10),tint[1])
			else:
				draw_rect(r,tint)
			draw_rect(r,INK,false,1)
			draw_rect(r.grow(-3),Color("ffffff99"),false,1)
			if i == selected:
				draw_rect(r.grow(4),INK,false,3)
			x += 47
		if dyes.size() > 5:
			hit.col_next = Rect2(x-4,561,40,50)
			_text("›",hit.col_next,34,accent,heavy)
			x += 40
		_text(names[colour][outfit[colour]],Rect2(x,561,1199-x,50),23,accent,pen,true)
	elif home:
		_text(Loc.t("fit_match"),Rect2(698,561,465,52),23,accent,pen,true)
	if home:
		hit.undo = Rect2(1210,559,156,55)
		_text(Loc.t("fit_undo"),hit.undo,21,RED,heavy)
		draw_line(Vector2(1225,604),Vector2(1350,604),RED,2)
	elif tags[index-first] != owned_label:
		_text(Loc.t("fit_total")+" "+tags[index-first],Rect2(1202,561,166,50),24,RED,heavy)

func _footer() -> void:
	if Touch.on:
		_text(Loc.t("fit_drag"),Rect2(32,751,1376,52),25,CREAM,pen)
		return
	var titles: Array = Loc.t("fit_hints")
	var pad := Controls.pad
	var hints := []
	if home:
		if not pad:
			hints.append(["1–4",titles[0]])
		hints.append(["LB RB" if pad else "Tab",titles[4]])
	hints.append(["← →",titles[1]])
	if dyes.size() > 1:
		hints.append(["LT RT" if pad else "Z X",Loc.t("arm_colour")])
	hints.append(["RS" if pad else "Q E",titles[2]])
	hints.append(["R3" if pad else "V",Loc.t("fit_detail")])
	if home:
		hints.append(["Y" if pad else "R",Loc.t("fit_undo")])
	hints.append(["A" if pad else Controls.glyph("ok"),titles[3]])
	hints.append(["B" if pad else "Esc",Loc.t("c_back" if home else "arm_leave")])
	var w := 1390.0/hints.size()
	for i in hints.size():
		var x := 28+i*w
		var key := Rect2(x,764,clampi(hints[i][0].length()*11+14,34,72),30)
		draw_rect(key,CREAM)
		_text(hints[i][0],key,16,INK,serif)
		_text(hints[i][1],Rect2(key.end.x+6,757,w-key.size.x-12,44),19,CREAM,serif,true)

