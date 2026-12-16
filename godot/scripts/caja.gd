extends Control
## One display stand per counter. The shop keeps the selected index and takes payment.
signal pick(action: String)

const Bag = preload("res://scripts/inventario.gd")
const SIZE := Vector2(1440,810)
const PAPER := Color("fff1cf")
const GOLD := Color("ffdf88")
const INK := Color("31291e")
const RED := Color("a63220")
const BOARD := Rect2(95,162,755,348)
const PREV := Rect2(147,260,122,128)
const NEXT := Rect2(676,257,122,128)
const LEAVE := Rect2(960,603,131,75)
const BUY := Rect2(1104,603,250,75)
const MOTION := Rect2(1088,748,318,60)
const SIGNS := {"noche":"Noche","rize":"Cafetería Rize","merkocarry":"Merkocarry",
	"mercamona":"Mercamona","masahorro":"MasAhorro","onis":"Onis Café"}
const LOGOS := {"noche":"noche/logo","rize":"rize/rotulo"}
const DESCRIPTIONS := {"cafe":"inv_d_cafe","tabaco":"till_pack","vino":"till_wine"}
const EFFECTS := {"cafe":"till_coffee","tabaco":"inv_t_pitillo","vino":"inv_t_vino"}

static var animate := true
var stock: Array
var catalog: Dictionary
var selected := ""
var at := 0
var shop := ""
var seller := ""
var quantity := 0
var balance := 0
var spent := 0
var lines: Array = []
var stamp := ""
var background: Texture2D
var _desk := preload("res://scripts/fondo_panoramico.gd").new()
var logo: Texture2D
var arrows: Texture2D
var pieces: Texture2D
var pen: Font
var serif := SystemFont.new()
var heavy := FontVariation.new()
var mono := SystemFont.new()
var digits := FontVariation.new()

var departing := ""
var direction := 0
var elapsed := 0.0
var duration := 0.30
var printing := 0.0
var held := 0
var repeat_in := 0.0
var repeats := 0
var pointer := -2
var start := Vector2.ZERO
var swiping := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	background = load("res://assets/mostrador/caja.png")
	arrows = load("res://assets/mostrador/flechas.png")
	pieces = load("res://assets/morral/piezas.png")
	pen = preload("res://scripts/menu.gd").paint_font()
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	mono.font_names = PackedStringArray(["Courier New","Liberation Mono","DejaVu Sans Mono","monospace"])
	serif.fallbacks = [ThemeDB.fallback_font]
	mono.fallbacks = [ThemeDB.fallback_font]
	digits.base_font = mono
	digits.variation_embolden = 0.6
	heavy.base_font = serif
	heavy.variation_embolden = 0.68
	get_parent().resized.connect(_layout)
	Controls.device_changed.connect(queue_redraw)
	get_window().focus_exited.connect(_release)
	_layout()
	set_process(false)

func _layout() -> void:
	size = SIZE
	var area: Vector2 = get_parent().size
	var s := minf(area.x / SIZE.x,area.y / SIZE.y)
	scale = Vector2.ONE*s
	position = (area-SIZE*s)*0.5
	queue_redraw()

func configure(id: String, clerk: String, goods: Array, info: Dictionary) -> void:
	shop = id
	seller = clerk
	stock = goods
	catalog = info
	if LOGOS.has(shop):
		logo = load("res://assets/%s.png" % LOGOS[shop])

func _name(id: String) -> String:
	return Loc.t(catalog[id].name)

func _price(id: String) -> int:
	return int(catalog[id].price)

func _euros(n: int) -> String:
	return Loc.t("arm_price") % n

func display(index: int, money: int, count: int, receipt: Dictionary, step: int, paid: bool) -> void:
	at = index
	balance = money
	quantity = count
	departing = selected if animate and step != 0 else ""
	direction = step
	elapsed = 0.0
	selected = stock[at]
	lines.clear()
	spent = 0
	for id in receipt:
		var subtotal: int = _price(id)*int(receipt[id])
		spent += subtotal
		lines.append(["%d × %s" % [receipt[id],_name(id)],subtotal])
	if lines.size() > 3:
		var last := lines.slice(-2)
		lines = [[Loc.t("till_older"),spent-last[0][1]-last[1][1]]] + last
	printing = 0.22 if animate and paid else 0.0
	if paid:
		stamp = Loc.t("till_ok")
	elif balance < _price(selected):
		stamp = Loc.t("till_poor")
	else:
		stamp = Loc.t("till_thanks" if spent > 0 else "till_start")
	_wake()

func _wake() -> void:
	set_process(held != 0 or departing != "" or printing > 0)
	queue_redraw()

func _process(dt: float) -> void:
	if held != 0:
		repeat_in -= dt
		if repeat_in <= 0.0:
			repeats += 1
			repeat_in = 0.195 if repeats < 4 else (0.125 if repeats < 10 else 0.085)
			duration = repeat_in - 0.008
			pick.emit("left" if held < 0 else "right")
	elapsed += dt
	if elapsed >= duration:
		departing = ""
	printing = maxf(0.0,printing-dt)
	_wake()

func _release() -> void:
	pointer = -2
	swiping = false
	held = 0
	_wake()

func _hold(step: int) -> void:
	if stock.size() <= 1 or held == step:
		return
	held = step
	repeats = 0
	repeat_in = 0.41
	duration = 0.3
	pick.emit("left" if step < 0 else "right")

func _toggle() -> void:
	_release()
	animate = not animate
	departing = ""
	printing = 0
	_wake()

func _action(id: String) -> void:
	_release()
	pick.emit(id)

func _pointer_event(e: InputEvent) -> void:
	var mouse := e is InputEventMouseButton
	var finger: int = -1 if mouse else e.index
	var p: Vector2 = get_global_transform().affine_inverse()*e.position
	if mouse and e.button_index != MOUSE_BUTTON_LEFT:
		return
	if not e.pressed or e.canceled:
		if finger != pointer:
			return
		var delta := p-start
		var move: bool = swiping and not e.canceled and absf(delta.x)>maxf(44,absf(delta.y))
		_release()
		if move:
			duration = 0.3
			pick.emit("left" if delta.x>0 else "right")
		return
	if pointer != -2:
		return
	if BUY.has_point(p):
		_action("accept")
	elif LEAVE.has_point(p):
		_action("back")
	elif MOTION.has_point(p) and stock.size()>1:
		_toggle()
	elif BOARD.has_point(p) and stock.size()>1:
		_release()
		pointer = finger
		start = p
		if PREV.has_point(p) or NEXT.has_point(p):
			_hold(-1 if PREV.has_point(p) else 1)
		else:
			swiping = true

func input_event(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		_pointer_event(e)
		return
	for step in [-1,1]:
		var id := "m_left" if step < 0 else "m_right"
		if e.is_action_released(id) and held == step:
			_release()
			return
		if e.is_action_pressed(id):
			_hold(step)
			return
	if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		_action("accept")
	elif e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		_action("back")
	elif stock.size()>1 and ((e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_V) or
			(e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_Y)):
		_toggle()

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

func _product(id: String, offset: Vector2, factor: float, angle: float, opacity: float) -> void:
	var r := Rect2(Vector2(474,447)+offset-Vector2(126,232)*factor,Vector2.ONE*252*factor)
	_tilt(r,angle)
	draw_texture_rect_region(pieces,r,Bag.art_region(id),Color(1,1,1,opacity))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _carousel() -> void:
	if departing == "":
		_product(selected,Vector2.ZERO,1.0,-4,1.0)
		return
	var t := clampf(elapsed/duration,0,1)
	var out := ease(clampf(t/0.61,0,1),-1.6)
	var into := ease(clampf((t-0.08)/0.82,0,1),-1.6)
	_product(departing,Vector2(-197*direction,-41)*out,1.0-0.5*out,-4-24*direction*out,1.0-out*out)
	_product(selected,Vector2(197*direction,-37)*(1.0-into),0.52+0.48*into,-4+23*direction*(1.0-into),1.0-(1.0-into)*(1.0-into))

func _draw() -> void:
	if selected == "":
		return
	_desk.paint(self,position/scale)
	draw_texture(background,Vector2.ZERO)
	_text(Loc.t("till_title"),Rect2(165,52,616,76),54,PAPER,pen)
	for x in [142,802]:
		_text("✧",Rect2(x-22,72,44,40),36,GOLD,serif)
	_text(seller,Rect2(155,126,636,38),23,Color("ecd696"),pen)
	_text(_name(selected),Rect2(245,165,456,51),36,GOLD,pen)
	for x in [182,708]:
		draw_line(Vector2(x,193),Vector2(x+56,192),Color("eac980"),1.5,true)
	if stock.size()>1:
		for side in [-1,1]:
			var r := PREV if side < 0 else NEXT
			if held == side:
				r.position.y += 4
			draw_texture_rect_region(arrows,r,Rect2(0 if side < 0 else 125,0,122,128))
		_tilt(Rect2(684,442,134,40),-4)
		_text("%d / %d" % [at+1,stock.size()],Rect2(684,442,134,40),26,PAPER,pen)
		draw_line(Vector2(704,482),Vector2(798,482),Color("e8dcaf73"),2,true)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	_carousel()
	var label := Rect2(411,460,126,51)
	_tilt(label,-2)
	draw_rect(label.grow(4),PAPER)
	draw_rect(label,Color("ffe395"))
	for margin in [0,4]:
		draw_rect(label.grow(-margin),Color("a45b25"),false,1,true)
	_text(_euros(_price(selected)),label.grow(-6),33,RED,heavy)
	_draw_note()
	_draw_till()
	_footer()

func _draw_note() -> void:
	_tilt(Rect2(73,569,787,144),-1)
	_text("× %d" % quantity,Rect2(82,593,96,55),38,RED,pen)
	_text(Loc.t("inv_title"),Rect2(79,653,101,28),16,RED,heavy)
	_text(_name(selected),Rect2(203,585,633,43),31,Color("193b62"),pen,true)
	var desc: String = Loc.t(DESCRIPTIONS[selected]) if DESCRIPTIONS.has(selected) else ""
	var effect: String = Loc.t(EFFECTS[selected]) if EFFECTS.has(selected) else ""
	_text(desc,Rect2(203,628,633,40),22,INK,serif,true,true)
	_text(effect,Rect2(203,668,633,35),20,RED,heavy,true,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _row(y: float, title: String, n: int, ink := INK) -> void:
	_text(title,Rect2(998,y,241,26),20,ink,mono,true)
	_text(_euros(n),Rect2(1241,y,74,26),20,ink,digits)

func _draw_till() -> void:
	var sign_rect := Rect2(981,61,350,55)
	if logo != null:
		if shop == "rize":
			draw_rect(sign_rect,Color("213675"))
		var dims := logo.get_size()
		dims *= minf(320.0/dims.x,54.0/dims.y)
		draw_texture_rect(logo,Rect2(sign_rect.get_center()-dims*0.5,dims),false)
	else:
		var store: String = SIGNS[shop] if SIGNS.has(shop) else Loc.t("till_"+shop)
		_text(store.to_upper(),sign_rect,29,Color("8b4020"),heavy)
	var display_ink := Color("c3efad")
	_text(Loc.t("fit_cash").to_upper(),Rect2(987,144,157,58),19,display_ink,digits,true,true)
	_text(_euros(balance),Rect2(1148,142,163,62),40,display_ink,digits)
	draw_set_transform(Vector2(0,-10*pow(printing/0.22,2)))
	_text(Loc.t("till_ticket").to_upper(),Rect2(998,264,316,31),21,INK,heavy)
	for y in [300,401,450]:
		draw_dashed_line(Vector2(998,y),Vector2(1314,y),INK,1.5,6)
	if lines.is_empty():
		_text(Loc.t("till_empty"),Rect2(998,312,316,69),20,Color("756653"),mono)
	for i in lines.size():
		_row(310+i*29,lines[i][0],lines[i][1])
	_row(414,Loc.t("till_paid").to_upper(),spent)
	var cost := _price(selected)
	_row(461,Loc.t("till_cost"),cost)
	_row(490,Loc.t("till_short" if cost>balance else "till_left"),absi(balance-cost),RED if cost>balance else Color("1f513e"))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var r := Rect2(996,520,320,45)
	_tilt(r,-3)
	_text(stamp,r,25,RED,pen)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_text(Loc.t("arm_leave"),LEAVE.grow(-10),24,PAPER,heavy)
	_text(Loc.t("arm_buy") % cost,BUY.grow(-10),24,PAPER,heavy)

func _footer() -> void:
	var many := stock.size()>1
	if Touch.on:
		if many:
			_text(Loc.t("till_swipe"),Rect2(35,751,785,52),25,PAPER,pen,true)
	else:
		var hints := []
		if many:
			hints.append(["← →",Loc.t("fit_hints")[2]])
		hints.append([Controls.glyph("ok"),Loc.t("venta_comprar")])
		hints.append([Controls.glyph("esc"),Loc.t("arm_leave")])
		for i in hints.size():
			var key := Rect2(38+i*300,764,24+hints[i][0].length()*12,31)
			draw_rect(key,PAPER)
			_text(hints[i][0],key,18,INK,serif)
			_text(hints[i][1],Rect2(key.end.x+10,753,255-key.size.x,50),21,PAPER,serif,true)
	if many:
		if not Touch.on:
			_text("Y" if Controls.pad else "V",Rect2(1045,753,38,53),21,PAPER,heavy)
		draw_rect(Rect2(1096,766,26,26),PAPER)
		if animate:
			draw_polyline(PackedVector2Array([Vector2(1100,779),Vector2(1107,786),Vector2(1119,770)]),Color("315945"),4,true)
		_text(Loc.t("till_animate"),Rect2(1135,751,264,56),21,PAPER,serif,true)

