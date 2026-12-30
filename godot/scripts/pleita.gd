extends Control
## A short, untimed lesson. Each pair of plaits folds the outside ramal over
## the neighbouring bundle and under the next. The player pulls each side in.
const PAPER := Color("fff1ce")
const INK := Color("4a2d23")
const PINE := Color("185750")
const GOLD := Color("f6bc53")
const PAGES := ["posavasos","serijo","esterilla","espuerta"]
const STEPS := [4,8,8,12]
const EXIT := Rect2(924,26,166,54)
const BASE := Vector2(1120,630)
const MenuArt = preload("res://scripts/menu.gd")
var M
var G
var was_hud: bool
var old_mouse: int
var selection := 1
var sku := ""
var stage := ""
var count := 0
var side := 0
var hint := false
var drag := -1
var tip: Vector2
var font: Font
var title: Font
var flash := 0.0

func begin(mission,first: bool) -> void:
	M = mission
	G = M.G
	G.phase = "pleita"
	Touch.refresh_activity()
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	G.dragging = false
	G.entradas.visible = false
	font = ThemeDB.fallback_font
	title = MenuArt.paint_font()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage = "choose"
	drag = -1
	selection = 1
	flash = 0.0
	if first: choose(1)
	move_to_front()
	show()
	queue_redraw()

func close() -> void:
	hide()
	G.phase = M.before
	G.hud.play_ui.visible = was_hud
	G.entradas.visible = true
	Input.mouse_mode = old_mouse
	G._input_lock = 0.18
	drag = -1

func back() -> void:
	if not M.tutorial and stage!="choose":
		stage = "choose"
		drag = -1
		queue_redraw()
		return
	close()
	M._return()

func choose(i: int) -> void:
	selection = i
	sku = PAGES[i]
	count = 0
	side = 0
	hint = false
	stage = "cross"
	queue_redraw()

func play(which: int) -> void:
	if not visible: return
	if stage=="choose":
		choose(selection)
		return
	hint = false
	match stage:
		"cross":
			if which!=side:
				hint = true
				queue_redraw()
				return
			count += 1
			side = 1-side
			if count%4==0: stage = "pull"
		"pull":
			stage = "coil" if count==STEPS[selection] else "cross"
		"coil":
			stage = "sew"
		"sew":
			stage = "done"
			Sfx.jingle([392,494,587],0.1)
			M.completed(sku)
			return
		_: return
	Sfx.beep(330+count*17 if stage=="cross" else 587,0.07,1,-17.0)
	flash = 0.21
	queue_redraw()

func _process(dt: float) -> void:
	if visible and flash>0.0:
		flash = maxf(0,flash-dt)
		queue_redraw()

func _scale() -> float:
	return minf(size.x/BASE.x,size.y/BASE.y)

func _card(i: int) -> Rect2:
	return Rect2(46+i*260,154,248,323)

func input(e: InputEvent) -> void:
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
		if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed: back()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseMotion:
		var pos := (get_global_transform().affine_inverse()*Vector2(e.position)-size*0.5)/_scale()+BASE*0.5
		if e is InputEventMouseMotion or e is InputEventScreenDrag:
			if drag>=0:
				tip = pos
				queue_redraw()
			return
		if e is InputEventScreenTouch and e.canceled:
			drag = -1
			queue_redraw()
			return
		if not e.pressed:
			var start := drag
			drag = -1
			if start>=0 and pos.y>=160: play(start)
			queue_redraw()
			return
		if EXIT.has_point(pos):
			back()
		elif stage=="choose":
			for i in 4:
				if _card(i).has_point(pos): choose(i)
		elif stage=="cross":
			if pos.y>180 and pos.x<802:
				drag = 0 if pos.x<410 else 1
				tip = pos
				queue_redraw()
		elif pos.y>160:
			play(side)
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		back()
	elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right"):
		var direction := 0 if e.is_action_pressed("m_left") else 1
		if stage=="choose":
			selection = posmod(selection+direction*2-1,4)
			queue_redraw()
		elif stage=="cross": play(direction)
	elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		play(side)

func _panel(r: Rect2,c: Color,radius := 18) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = c
	box.set_corner_radius_all(radius)
	draw_style_box(box,r)

func _label(words: String,r: Rect2,fs: int,c: Color,bold := false) -> void:
	var f := title if bold else font
	var px := fs
	while px>12 and f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>r.size.x-16:
		px -= 1
	var y := (f.get_ascent(px)-f.get_descent(px))*0.5
	draw_string(f,Vector2(r.position.x,r.get_center().y+y),words,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,px,c)

func _strand(a: Vector2,b: Vector2,width: float,col: Color) -> void:
	var n := (a-b).normalized().orthogonal()
	draw_line(a,b,INK,width+4,true)
	draw_line(a,b,col,width,true)
	for j in [-0.32,-0.13,0.08,0.27]:
		var f: Vector2 = n*width*j
		draw_line(a+f,b+f,col.lightened(0.35) if j<0 else col.darkened(0.22),1.6,true)

func _piece(i: int,c: Vector2) -> void:
	for j in (1 if i==0 else 8):
		var y := c.y+34-j*9 if i!=0 else c.y
		var w := 76 if i!=3 else 53+j*4
		for k in range(-w,w,12):
			_strand(Vector2(c.x+k,y+4),Vector2(c.x+k+7,y-4),9,GOLD if j%3!=1 else Color("cd8b41"))
	if i==2:
		for j in [-1,0,1]:
			var p := c+Vector2(j*47,2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-19,0),p+Vector2(0,-24),p+Vector2(19,0),p+Vector2(0,24)]),PINE)
			draw_circle(p,6,PAPER)
	else:
		var at := c-Vector2(0,0 if i==0 else 32)
		draw_set_transform((size-BASE*_scale())*0.5+at*_scale(),0,Vector2(1,0.5)*_scale())
		draw_circle(Vector2.ZERO,82,INK,true,-1,true)
		if i==3:
			draw_arc(Vector2.ZERO,78,0,TAU,48,GOLD,8,true)
			for k in [-1,1]:
				draw_arc(Vector2(k*55,-12),23,PI,TAU,18,GOLD,7,true)
		else:
			for j in 9:
				draw_circle(Vector2.ZERO,77-j*9,Color("c48340") if j%2 else GOLD,true,-1,true)
		_board()

func _board() -> void:
	draw_set_transform((size-BASE*_scale())*0.5,0,Vector2.ONE*_scale())

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("402920"))
	_board()
	for j in range(-2,10):
		var y := j*91
		draw_rect(Rect2(-700,y,2520,88),[Color("8f5030"),Color("925737"),Color("a1613d")][posmod(j,3)])
		for k in 6:
			var p := Vector2(-60+posmod(j*123+k*407,1230),y+9+12*k)
			draw_line(p,p+Vector2(183,0),Color("220f071c"),3)
	draw_rect(Rect2(-700,0,2520,103),PINE)
	draw_rect(Rect2(-700,100,2520,4),GOLD)
	_label(Loc.t("uc_weave"),Rect2(130,5,860,52),36,PAPER,true)
	_label(Loc.t("uc_name"),Rect2(230,52,660,38),22,Color("b1ded1"))
	_panel(EXIT,PAPER)
	_label(Loc.t("uc_back"),EXIT,22,INK,true)
	if stage=="choose":
		for i in 4:
			var r := _card(i)
			_panel(r.grow(5),GOLD if i==selection else INK)
			_panel(r,PAPER)
			_piece(i,r.get_center()-Vector2(0,42))
			_label(Loc.t("mueble_"+PAGES[i]),Rect2(r.position+Vector2(0,191),Vector2(248,56)),25,INK,true)
			var paid := mini(M.remaining(),int(M.PIECES[PAGES[i]]))
			_label(Loc.t("uc_give")%paid if paid>0 else Loc.t("uc_keep"),Rect2(r.position+Vector2(0,239),Vector2(248,39)),22,PINE)
			if paid>0:
				_label(Loc.t("uc_destino_dia" if i==1 else "uc_destino"),Rect2(r.position+Vector2(0,274),Vector2(248,32)),19,INK)
		_panel(Rect2(105,515,910,70),PINE)
		_label(Loc.t("uc_choose")%M.remaining() if not G.chavisca else Loc.t("uc_free"),Rect2(105,515,910,70),24,PAPER)
		return
	_panel(Rect2(818,141,268,431),INK)
	_panel(Rect2(818,136,268,431),PAPER)
	_label(Loc.t("mueble_"+sku),Rect2(818,149,268,57),26,INK,true)
	_piece(selection,Vector2(952,312))
	_label("%d / %d"%[count,STEPS[selection]],Rect2(818,406,268,49),24,PINE,true)
	for j in STEPS[selection]:
		var x: float = 952+(j-(STEPS[selection]-1)*0.5)*18
		draw_circle(Vector2(x,480),7,PINE if j<count else Color("d4bd96"),true,-1,true)
	_label(Loc.t("uc_step_"+stage),Rect2(822,498,260,53),22,PINE,true)
	_work()
	if stage=="cross":
		for k in 2:
			var r := Rect2(45+k*392,484,335,66)
			_panel(r,GOLD if side==k else INK)
			_label(Loc.t("uc_left" if k==0 else "uc_right"),r,26,INK if side==k else PAPER,true)
	else:
		var r := Rect2(170,484,480,66)
		_panel(r,GOLD)
		_label(Loc.t("uc_step_"+stage),r,27,INK,true)
	var banner := Rect2(37,118,747,65)
	_panel(banner,PINE)
	_label(Loc.t("uc_hint" if hint else "uc_how_"+stage),banner,23,PAPER)

func _work() -> void:
	if stage in ["coil","sew"]:
		_finish_piece()
		return
	var fold := 295+count*6-flash*29
	for i in 7:
		var x := i-3
		var end := Vector2(410+101*x,461-absf(x)*11)
		var a := Vector2(410+x*22,fold-32)
		if (drag==0 and i==0) or (drag==1 and i==6):
			end = tip.clamp(Vector2(50,191),Vector2(771,480))
		elif stage=="cross" and ((i==0 and side==0) or (i==6 and side==1)):
			draw_line(a,end,PAPER,42,true)
			draw_circle(end,21,PAPER)
		var active := stage=="cross" and i==side*6
		_strand(a,end,25,Color("ffe07a") if active else Color("d9a14c") if i%2 else Color("b67c39"))
		if active and drag<0:
			var start := end+Vector2(0,-41)
			var dir := Vector2(1-side*2,0)
			draw_line(start,start+dir*68,PAPER,5,true)
			for s in [-1,1]:
				draw_line(start+dir*68,start+dir*52+Vector2(0,s*12),PAPER,5,true)
	for j in range(3+count):
		var p := Vector2(410,fold-55-(2+count-j)*16)
		for k in [-1,1]:
			_strand(p+Vector2(74*k,-13),p+Vector2(-7*k,24),24,Color("ffc86e") if k==1 else Color("e6a14c"))

func _finish_piece() -> void:
	# Braid is coiled for the round pieces, laid in rows for the mat.
	var center := Vector2(410,329)
	if selection==2:
		for j in 8:
			var y := 223+j*29
			_strand(Vector2(205,y),Vector2(615,y),25,GOLD if j%2 else Color("d9a14c"))
			for i in 14:
				var p := Vector2(208+28*i,y)
				draw_line(p-Vector2(0,12),p+Vector2(20,12),INK,2,true)
	else:
		var last := center
		for i in range(1,151):
			var angle := i*0.21
			var p := center+Vector2(cos(angle),sin(angle)*0.72)*i*1.12
			draw_line(last,p,INK,34,true)
			draw_line(last,p,GOLD if i%2 else Color("d9a14c"),30,true)
			last = p
	if stage=="sew":
		for i in range(-4,5):
			var p := center+Vector2(0,i*23)
			draw_line(p-Vector2(7,5),p+Vector2(7,5),PINE,6,true)
		var end := center+Vector2(4,97)
		draw_arc(end+Vector2(0,24),24,-PI/2,PI/4,18,PINE,5,true)
		draw_line(end,end+Vector2(121,-40),INK,10,true)
		draw_line(end,end+Vector2(121,-40),Color("f6f6ed"),6,true)
		draw_circle(end,6,PINE)
