extends "res://scripts/muebles_papel.gd"
const PHOTO := "res://assets/recuerdos/navidad.png"
const YES := Rect2(706,450,419,63)
const NO := Rect2(706,532,419,54)
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var confirm := false
var back := false
var elapsed := -1.0
var photo: Texture2D
var id := "navidad"

func setup(service) -> void:
	q = service
	G = q.G
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func open() -> void:
	q.refresh()
	if ResourceLoader.exists(PHOTO): photo = load(PHOTO)
	_open_sheet("recuerdos")
	confirm = false
	back = not q.allowed(id)
	elapsed = -1

func _open_sheet(mode: String) -> void:
	before = G.phase
	G.phase = mode
	G._hold_world(true)
	G.dragging = false
	G.hud.tally_pin("pause",false)
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	G.talk_npc = null
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	move_to_front()
	show()
	queue_redraw()

func close() -> void:
	if not visible: return
	G.phase = before
	G._hold_world(false)
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.28
	Input.mouse_mode = old_mouse
	hide()
	Touch.refresh_activity()

func act(cancel: bool) -> void:
	if elapsed>=0: return
	if cancel:
		if confirm:
			confirm = false
			back = false
		else: close()
	elif not q.allowed(id):
		back = true
	elif not confirm:
		confirm = true
		back = true
	elif q.buy(id):
		elapsed = 0
	else:
		back = true
		confirm = false
	queue_redraw()

func tick(dt: float) -> void:
	if elapsed<0: return
	elapsed += dt
	if elapsed>1.3:
		close()
		G.hud.toast(Loc.t("na_start"),4.0)
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") or e.is_action_pressed("m_back"):
		act(true)
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION: return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
		if e is InputEventScreenTouch and e.canceled: return
		var p := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		if NO.has_point(p): act(true)
		elif YES.has_point(p) and q.current=="": act(false)
	elif e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		act(back)
	elif e.is_action_pressed("m_up") or e.is_action_pressed("m_down") or e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
		if q.allowed(id): back = not back
		queue_redraw()

func hours_left() -> int:
	# La serialización del reloj puede redondear unas milésimas hacia arriba.
	return clampi(ceili(q.remaining()),1,int(q.ALBUM[id].days)*24)

func _star_stamp(p: Vector2) -> void:
	for side in [-1,1]:
		draw_line(p+Vector2(45*side,0),p+Vector2(145*side,0),SHADE,2)
	draw_arc(p,33,0,TAU,48,RED,2,true)
	var pts := PackedVector2Array()
	for i in 10: pts.append(p+Vector2.UP.rotated(i*PI/5)*(26 if i%2==0 else 12))
	draw_colored_polygon(pts,RED)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.09,0.055,0.03,0.67))
	draw_set_transform_matrix(board())
	var a: Dictionary = q.ALBUM[id]
	var active: bool = q.current==id
	var free: bool = q.seasonal(id)
	_box(Rect2(67,63,1146,602),Color("613525"),20,WOOD,5)
	for x in [88,646]:
		_sheet(Rect2(x,79,546,563))
		_box(Rect2(x+10,89,526,541),Color.TRANSPARENT,2,SHADE,1)
	for y in [160,206,498,544]:
		_box(Rect2(619,y,43,9),GOLD,4,WOOD,2)
	_pen(Loc.t("na_album"),Rect2(125,103,471,72),41,BLUE,true)
	var r := Rect2(128,217,466,262)
	_box(r.grow(13),Color.WHITE,1,SHADE,2)
	if photo: draw_texture_rect(photo,r,false)
	for sx in [-1,1]:
		for sy in [-1,1]:
			var p := r.get_center()+Vector2(246*sx,144*sy)
			draw_colored_polygon(PackedVector2Array([p,p-Vector2(36*sx,0),p-Vector2(0,36*sy)]),WOOD)
	_pen(Loc.t("na_caption"),Rect2(123,499,476,53),29,INK)
	_label("CHEMA   /   MADRIDEJOS     •     01",Rect2(123,572,476,32),16,WOOD)
	_label(Loc.t("na_dates"),Rect2(697,117,438,38),22,RED)
	_pen(Loc.t("na_title"),Rect2(687,154,458,90),62,BLUE)
	_rule(710,252,410)
	if active:
		_label(Loc.t("na_live") if free else Loc.t("na_left")%hours_left(),Rect2(694,287,444,55),29,OLIVE)
	else:
		_label(Loc.t("na_week")%a.days,Rect2(694,275,444,42),27,INK)
		_label(Loc.t("na_wallet")%[a.cost,G.pc],Rect2(694,320,444,42),24,WOOD)
	var state: String = Loc.t("na_desc")
	if G.coop: state = Loc.t("na_solo")
	elif G.pc<a.cost: state = Loc.t("na_short")%(a.cost-G.pc)
	elif confirm: state = Loc.t("na_confirm")%a.cost
	if active:
		_pen(Loc.t("na_visit"),Rect2(684,365,464,52),25,BLUE)
		_star_stamp(YES.get_center())
	else:
		_pen(state,Rect2(684,374,464,48),27,RED)
		var can: bool = q.allowed(id)
		_box(YES,OLIVE if can else SAND,9,GOLD if not back else RULE,4 if not back else 1)
		_label(Loc.t("na_pay" if confirm else "na_go"),YES,26,PAPER if can else MUTED)
	_box(NO,SAND,9,GOLD if back else RULE,4 if back else 1)
	_label(Loc.t("na_back" if confirm else "na_close"),NO,23,INK)
	if elapsed>=0:
		var frame := Rect2(0,0,1280,720)
		if photo: draw_texture_rect(photo,Rect2(r.position.lerp(Vector2.ZERO,smoothstep(0,0.8,elapsed)),r.size.lerp(frame.size,smoothstep(0,0.8,elapsed))),false)
		draw_rect(frame,Color(1,0.98,0.87,smoothstep(0.84,1.3,elapsed)))
