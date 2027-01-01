extends Control
## One display stand per counter. The shop keeps the selected index and takes payment.
signal pick(action: String)

const Bag = preload("res://scripts/inventario.gd")
const SIZE := Vector2(1440,810)
const Menu = preload("res://scripts/menu.gd")
const PAPER := Color("fffcef")
const BLUE := Menu.ANIL
const INK := Menu.INK
const RED := Menu.ALMAGRE
const LINE := Color("d7cdb6")
const BOARD := Rect2(58,118,812,423)
const PREV := Rect2(120,250,122,128)
const NEXT := Rect2(686,250,122,128)
const LEAVE := Rect2(960,603,131,75)
const BUY := Rect2(1104,603,250,75)
const MOTION := Rect2(1088,748,318,60)
const SIGNS := {"boyo":"Cá Boyo","frutera_cajal":"Frutas y Verduras","frutero_zaragoza":"Frutería","noche":"Noche","rize":"Cafetería Rize","merkocarry":"Merkocarry",
	"mercamona":"Mercamona","masahorro":"MasAhorro","onis":"Onis Café"}
const LOGOS := {"noche":"noche/logo","rize":"rize/rotulo"}
const DESCRIPTIONS := {"cafe":"inv_d_cafe","cajetilla":"till_pack","pitillo":"till_loose","vino":"till_wine"}
const EFFECTS := {"roster":"inv_t_roster","cafe":"till_coffee","cajetilla":"inv_t_cajetilla","pitillo":"inv_t_pitillo","vino":"inv_t_vino"}

static var animate := true
var selling := false
var exhausted := false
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
var logo: Texture2D
var pieces: Texture2D
var pen: Font
var sans: Font = ThemeDB.fallback_font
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
var board := BOARD
var prev := PREV
var next := NEXT
var note := Rect2(58,562,812,155)
var register := Rect2(917,33,462,684)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pieces = load("res://assets/morral/piezas.png")
	pen = Menu.paint_font()
	mono.font_names = PackedStringArray(["Courier New","Liberation Mono","DejaVu Sans Mono","monospace"])
	mono.fallbacks = [ThemeDB.fallback_font]
	digits.base_font = mono
	digits.variation_embolden = 0.6
	get_parent().resized.connect(_layout)
	Controls.device_changed.connect(_layout)
	get_window().focus_exited.connect(_release)
	_layout()
	set_process(false)

func _layout() -> void:
	var area: Vector2 = get_parent().size
	var k := maxf(0.001,minf(area.x/SIZE.x,area.y/SIZE.y))
	scale = Vector2.ONE*k
	size = SIZE
	if Touch.on:
		# Use the full width above the controls. Only the item card sits between them.
		size.x = clampf(area.x/k,SIZE.x,1944)
		var extra := size.x-SIZE.x
		board = Rect2(24,108,866+extra*0.62,393)
		prev = Rect2(board.position+Vector2(49,120),PREV.size)
		next = Rect2(Vector2(board.end.x-49-NEXT.size.x,prev.position.y),NEXT.size)
		var x := board.end.x+22
		register = Rect2(x,18,size.x-x-24,483)
		var left := maxf(24, (Touch.MENU_CLEARANCES[0].x+6)/k)
		var right := size.x-(Touch.BACK_CLEARANCE.x+6)/k
		note = Rect2(left,519,right-left,210)
	else:
		board = BOARD
		prev = PREV
		next = NEXT
		note = Rect2(58,562,812,155)
		register = Rect2(917,33,462,684)
	position = (area-size*k)*0.5
	queue_redraw()

func configure(id: String, clerk: String, goods: Array, info: Dictionary) -> void:
	shop = id
	seller = clerk
	stock = goods
	catalog = info
	if LOGOS.has(shop):
		logo = load("res://assets/%s.png" % LOGOS[shop])

func _name(id: String) -> String:
	var label: String = Loc.t(catalog[id].name)
	var units: int = catalog[id].get("units",1)
	return label + (" ×%d" % units if units>1 else "")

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
	exhausted = selling and count < int(catalog[selected].get("units",1))
	if selling:
		stamp = Loc.t("puesto_sold" if paid else "puesto_pick")
		if exhausted:
			stamp = Loc.t("puesto_end" if stock.size() == 1 else "puesto_gone")
	elif paid:
		stamp = Loc.t("till_ok")
	elif balance < _price(selected):
		stamp = Loc.t("till_poor")
	else:
		stamp = Loc.t("till_thanks" if spent > 0 else "till_start")
	_wake()
	if Touch.on:
		Touch._context_tick()

func _trade_label() -> String:
	return Loc.t("puesto_sell_btn" if selling else "arm_buy") % _price(selected)

func touch_buttons() -> Array:
	if selected.is_empty():
		return []
	return [[_trade_label(), "m_accept", "big", "unavailable" if exhausted else "m_accept"],
		[Loc.t("arm_leave"), "m_back", ""]]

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
	if id == "accept" and exhausted:
		return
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
	if not Touch.on and BUY.has_point(p):
		_action("accept")
	elif not Touch.on and LEAVE.has_point(p):
		_action("back")
	elif MOTION.has_point(p-_footer_offset()) and stock.size()>1:
		_toggle()
	elif board.has_point(p) and stock.size()>1:
		_release()
		pointer = finger
		start = p
		if prev.has_point(p) or next.has_point(p):
			_hold(-1 if prev.has_point(p) else 1)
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

# CSS timing curves of the approved carousel. Solve x for time, then sample y.
func _curve(t: float, x1: float, y1: float, x2: float, y2: float) -> float:
	if t <= 0.0 or t >= 1.0:
		return clampf(t,0.0,1.0)
	var lo := 0.0
	var hi := 1.0
	for i in 12:
		var mid := (lo+hi)*0.5
		if bezier_interpolate(0.0,x1,x2,1.0,mid) < t:
			lo = mid
		else:
			hi = mid
	return bezier_interpolate(0.0,y1,y2,1.0,(lo+hi)*0.5)

# A pose stores the offset from the stand, scale and tilt in degrees.
# Turn around the base of the object (50%, 88%), so it settles on the shelf.
func _product(id: String, pose: Vector4, opacity: float) -> void:
	var pivot := Vector2(board.get_center().x+pose.x,board.end.y-114+pose.y)
	draw_set_transform(pivot,deg_to_rad(pose.w),Vector2.ONE*pose.z)
	Bag.draw_item(self,pieces,id,Rect2(-152,-267.52,304,304),Color(1,1,1,opacity))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _carousel() -> void:
	const REST := Vector4(0,0,1,-4)
	if departing == "":
		_product(selected,REST,1.0)
		return
	var t := elapsed/duration
	var d := float(direction)
	var out := Vector4(-115*d,-12,0.82,-14*d)
	var intro := Vector4(129*d,-14,0.78,10*d)
	var land := Vector4(-4*d,0,1.012,-5)
	var f: float
	if t < 0.27:
		f = _curve(t/0.27,0.42,0,1,1)
		_product(departing,REST.lerp(out,f),lerpf(1,0.88,f))
	elif t < 0.61:
		f = _curve((t-0.27)/0.34,0,0,0.58,1)
		_product(departing,out.lerp(Vector4(-221*d,-43,0.49,-31*d),f),0.88*(1.0-f))
	if t < 0.08:
		return
	if t < 0.36:
		f = _curve((t-0.08)/0.28,0.42,0,1,1)
		_product(selected,Vector4(211*d,-38,0.52,23*d).lerp(intro,f),0.72*f)
	elif t < 0.84:
		f = _curve((t-0.36)/0.48,0.15,0.55,0.3,1)
		_product(selected,intro.lerp(land,f),lerpf(0.72,1.0,f))
	else:
		f = _curve((t-0.84)/0.16,0.25,0.1,0.25,1)
		_product(selected,land.lerp(REST,f),1.0)

func _panel(r: Rect2, fill: Color, radius: int, edge := Color.TRANSPARENT, border := 0) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	box.border_color = edge
	box.set_border_width_all(border)
	draw_style_box(box,r)

func _underline(value: String, r: Rect2, px: int, left := false) -> void:
	var font := Loc.cjk as Font if Loc.lang == "ja" and Loc.cjk != null else pen
	var w := minf(r.size.x,font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+14)
	var centre := r.get_center()
	if left:
		centre.x = r.position.x + w*0.5
	draw_colored_polygon(Transform2D(Menu.LEAN,centre+Vector2(0,px*0.65))*Menu.brush_stroke(w,0,0.55),RED)

func _draw() -> void:
	if selected == "":
		return
	var wall := Rect2(-position/scale,get_parent().size/scale)
	draw_rect(wall,Menu.LIME)
	draw_rect(Rect2(wall.position.x,wall.end.y-65,wall.size.x,65),BLUE)
	var center := board.get_center().x
	var title := Rect2(center-371,9,742,71)
	if Touch.on:
		title.position.y -= 9
	var heading: String = Loc.t("puesto_sell_title" if selling else "till_title")
	_text(heading,title,48,INK,pen)
	_underline(heading,title,48)
	_text(seller,Rect2(center-370,board.position.y-37,740,34),28 if Touch.on else 22,Color("725e4d"),pen)
	_panel(Rect2(board.position+Vector2(0,4),board.size),Color("d4bd9b"),11)
	_panel(board,Color("354667" if selling else "325349"),11,Color("995939"),10)
	_panel(Rect2(board.position.x+43,board.end.y-19,54,9),PAPER,2)
	draw_set_transform(Vector2(center,board.end.y-72),0,Vector2(1,0.16))
	draw_circle(Vector2.ZERO,165,Color("955638"),true,-1,true)
	draw_set_transform(Vector2(center,board.end.y-88),0,Vector2(1,0.16))
	draw_circle(Vector2.ZERO,165,Color("d59c66"),true,-1,true)
	draw_circle(Vector2.ZERO,104,Color("b57849"),true,-1,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_carousel()
	if stock.size()>1:
		for side in [-1,1]:
			var p := (prev if side < 0 else next).get_center()
			if held == side:
				p.y += 4
			draw_circle(p,48 if Touch.on else 39,PAPER,true,-1,true)
			var a := p+Vector2(-20*side,7)
			var b := p+Vector2(-7*side,-11)
			var c := p+Vector2(18*side,-2)
			var arrow := PackedVector2Array()
			for i in 17:
				var t := i/16.0
				arrow.append(a.lerp(b,t).lerp(b.lerp(c,t),t))
			draw_polyline(arrow,BLUE,5,true)
			draw_polyline(PackedVector2Array([p+Vector2(7*side,-16),c,p+Vector2(3*side,9)]),BLUE,5,true)
		_text("%d / %d" % [at+1,stock.size()],Rect2(board.end.x-149,board.end.y-77,120,49),32 if Touch.on else 24,PAPER,pen)
	var label := Rect2(center-55,board.end.y-76,110,50)
	_panel(label,PAPER,5)
	_text(_euros(_price(selected)),label.grow(-3),40 if Touch.on else 34,RED,pen)
	_draw_note()
	_draw_till()
	_footer()

func _draw_note() -> void:
	_panel(Rect2(note.position+Vector2(2,4),note.size),Color("d4bd9b"),7)
	_panel(note,PAPER,7,LINE,1)
	var title := _name(selected)
	var qty := "× %d" % quantity
	var bag: String = Loc.t("inv_title").to_upper()
	var desc_rect := Rect2(212,619,640,45)
	var effect_rect := Rect2(212,664,640,43)
	if Touch.on:
		var x := note.position.x+20
		var y := note.position.y
		var w := note.size.x-40
		var r := Rect2(x,y+5,w-220,54)
		_text(title,r,40,BLUE,pen,true)
		_underline(title,r,40,true)
		_text(bag,Rect2(x+w-205,y+8,118,50),20,INK,sans)
		_text(qty,Rect2(x+w-84,y+5,84,54),34,BLUE,pen)
		desc_rect = Rect2(x,y+68,w,68)
		effect_rect = Rect2(x,y+136,w,66)
	else:
		draw_line(Vector2(193,583),Vector2(193,696),LINE,1)
		_text(qty,Rect2(68,588,116,55),36,BLUE,pen)
		_text(bag,Rect2(68,647,116,32),16,INK,sans)
		var r := Rect2(212,570,630,46)
		_text(title,r,32,BLUE,pen,true)
		_underline(title,r,32,true)
	var desc: String = DESCRIPTIONS.get(selected, "inv_d_"+selected)
	var effect: String = EFFECTS.get(selected, Bag.Goods.effect(selected))
	if Loc.TX.has(desc):
		_text(Loc.t(desc),desc_rect,26 if Touch.on else 20,INK,sans,true,true)
	elif catalog[selected].get("units",1)>1:
		_text(Loc.t("puesto_batch") % catalog[selected].units,desc_rect,26 if Touch.on else 20,INK,sans,true,true)
	if effect!="":
		_text(Loc.t(effect),effect_rect,30 if Touch.on else 22,Color("315945"),pen,true,true)

func _row(y: float, title: String, n: int, ink := INK) -> void:
	var px := 24 if Touch.on else 20
	var width := _paper_width()
	var amount := 116 if Touch.on else 92
	var inset := 20 if Touch.on else 3
	_text(title,Rect2(21,y,width-inset-23-amount,26),px,ink,digits if Touch.on else mono,true)
	_text(_euros(n),Rect2(width-inset-amount,y,amount,26),px,ink,digits)

func _paper_width() -> float:
	return register.size.x-56 if Touch.on else 363.0

func _draw_till() -> void:
	_panel(Rect2(register.position+Vector2(0,5),register.size),Color("c7b288"),30)
	_panel(register,Color("efe6cf"),30,Color("c7b288"),3)
	var sign_rect := Rect2(965,53,366,69)
	var cash := Rect2(965,137,366,69)
	if Touch.on:
		# Put the shop and balance side by side to leave room for a full receipt.
		sign_rect = Rect2(register.position+Vector2(18,16),Vector2(register.size.x*0.43,69))
		cash = Rect2(sign_rect.end.x+10,sign_rect.position.y,register.end.x-sign_rect.end.x-28,69)
	_panel(sign_rect,Color("213675") if shop == "rize" else Color("faf9f5"),7)
	if logo != null:
		var dims := logo.get_size()
		dims *= minf((sign_rect.size.x-41)/dims.x,56.0/dims.y)
		draw_texture_rect(logo,Rect2(sign_rect.get_center()-dims*0.5,dims),false)
	else:
		var store: String = SIGNS[shop] if SIGNS.has(shop) else Loc.t("till_"+shop)
		_text(store.to_upper(),sign_rect.grow(-6),30,INK,pen)
	_panel(cash,Color("304e43"),7)
	var glow := Color("edffdd")
	var pocket: String = Loc.t("fit_cash").to_upper()
	if Touch.on:
		_text(pocket,Rect2(cash.position+Vector2(6,1),Vector2(cash.size.x-12,25)),19,glow,sans)
		_text(_euros(balance),Rect2(cash.position+Vector2(6,23),Vector2(cash.size.x-12,43)),38,glow,digits)
	else:
		_text(pocket,Rect2(987,142,146,59),18,glow,sans,true,true)
		_text(_euros(balance),Rect2(1148,142,163,59),37,glow,digits)
	var width := _paper_width()
	var paper_left := register.get_center().x-width*0.5 if Touch.on else 966.0
	var origin := Vector2(paper_left,cash.end.y-206)
	_panel(Rect2(paper_left-17,cash.end.y+20,width+35,17),Color("69523e"),8)
	draw_set_transform(origin-Vector2(0,10*pow(printing/0.22,2)))
	draw_rect(Rect2(2,239,width,337),Color("d4bd9b"))
	draw_rect(Rect2(0,235,width,337),PAPER)
	var teeth := roundi(width/16.4)
	var tooth := (width-2)/teeth if Touch.on else 16.4
	for i in teeth:
		var p := Vector2(1+i*tooth,571)
		draw_colored_polygon(PackedVector2Array([p,p+Vector2(floorf(tooth*0.5),9),p+Vector2(tooth,0)]),PAPER)
	_text(Loc.t("puesto_ticket" if selling else "till_ticket").to_upper(),Rect2(21,248,width-41,31),25 if Touch.on else 21,INK,digits)
	for y in [286,387,435]:
		draw_dashed_line(Vector2(21,y),Vector2(width-20,y),Color("7a6a58"),1.5,6)
	if lines.is_empty():
		_text(Loc.t("puesto_empty" if selling else "till_empty"),Rect2(21,300,width-41,69),24 if Touch.on else 20,Color("756653"),mono)
	for i in lines.size():
		_row(294+i*29,lines[i][0],lines[i][1])
	_row(399,Loc.t("puesto_paid" if selling else "till_paid").to_upper(),spent)
	var cost := _price(selected)
	if selling:
		if not exhausted:
			_row(444,Loc.t("puesto_cost"),cost)
			_row(473,Loc.t("puesto_total"),balance+cost,Color("1f513e"))
	else:
		_row(444,Loc.t("till_cost"),cost)
		_row(473,Loc.t("till_short" if cost>balance else "till_left"),absi(balance-cost),RED if cost>balance else Color("1f513e"))
	_text(stamp,Rect2(13,509,width-27,52),30 if Touch.on else 24,RED,pen)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if not Touch.on:
		_text(Loc.t("arm_leave"),LEAVE.grow(-6),30,INK,pen)
		if not exhausted:
			_text(_trade_label(),BUY.grow(-6),30,BLUE,pen)

func _footer_offset() -> Vector2:
	return Vector2(size.x-SIZE.x,(get_parent().size.y-position.y)/scale.y-SIZE.y)

func _footer() -> void:
	draw_set_transform(_footer_offset())
	var many := stock.size()>1
	if Touch.on:
		if many:
			_text(Loc.t("till_swipe"),Rect2(385-(size.x-SIZE.x)*0.5,751,550,52),32,PAPER,pen)
	else:
		var hints := []
		if many:
			hints.append(["← →",Loc.t("fit_hints")[2]])
		if not exhausted:
			hints.append([Controls.glyph("ok"),Loc.t("puesto_sell" if selling else "venta_comprar")])
		hints.append([Controls.glyph("esc"),Loc.t("arm_leave")])
		for i in hints.size():
			var key := Rect2(38+i*300,764,24+hints[i][0].length()*12,31)
			_panel(key,Color.TRANSPARENT,4,Color("fffcef99"),1)
			_text(hints[i][0],key,17,PAPER,sans)
			_text(hints[i][1],Rect2(key.end.x+10,753,255-key.size.x,50),18,PAPER,sans,true)
	if many:
		if not Touch.on:
			_panel(Rect2(1045,764,34,31),Color.TRANSPARENT,4,Color("fffcef99"),1)
			_text(Controls.pad_label("y") if Controls.pad else "V",Rect2(1045,764,34,31),17,PAPER,sans)
		_panel(Rect2(1096,766,26,26),PAPER,4)
		if animate:
			draw_polyline(PackedVector2Array([Vector2(1100,779),Vector2(1107,786),Vector2(1119,770)]),BLUE,4,true)
		_text(Loc.t("till_animate"),Rect2(1135,751,264,56),24 if Touch.on else 18,PAPER,sans,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

