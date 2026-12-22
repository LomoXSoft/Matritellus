extends Control
## A salto de mata. Two singles, then pairs. Five increasingly fast pairs at sunset.
const Menu = preload("res://scripts/menu.gd")
const Field = preload("res://scripts/campo_perdiz.gd")
const FLIGHTS := [4.3,4.3,4.3, 3.78,3.78,3.78, 3.26,3.0,2.74,2.48,2.22]
const SINGLES := 2
const TOTAL := 20 # 4 + 6 + 10
const PRIZES := [Vector3i(5,10,1),Vector3i(10,20,2),Vector3i(13,35,3),Vector3i(15,50,5)] # hits, euros, PC
const DARK := Color("172e31")
const CREAM := Color("fff3d4")
const GOLD := Color("ffcb51")
const BACK := Rect2(1111,17,148,55)
const START := Rect2(450,521,380,67)
const RELOAD := 1.15
const TOP_UP := 0.55
const LOAD_BUTTON := Rect2(332,631,215,67)
var G
var before := {}
var field
var screen := "ready"
var rng := RandomNumberGenerator.new()
var wave := 0
var birds := []
var effects := []
var score := 0
var hits := 0
var shots := 0
var streak := 0
var shells := 2
var wait := 0.0
var reload_time := 0.0
var kick := 0.0
var aim := Vector2(640,290)
var pad := false
var touch := false
var trigger := false
var record := false
var earned := Vector3i.ZERO
var new_badge := false
var locked := 0.0
var stick := Vector2.ZERO

func open(game) -> void:
	if field==null:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		field = Field.new()
		field.show_behind_parent = true
		add_child(field)
		resized.connect(_resize)
	G = game
	before = {"phase":G.phase,"mouse":Input.mouse_mode,"hud":G.hud.play_ui.visible}
	G.phase = "perdices"
	G.dragging = false
	G.hud.set_prompt("")
	G.hud.play_ui.hide()
	G._hold_world(true)
	pad = Controls.pad
	touch = Touch.on
	trigger = false
	stick = Vector2.ZERO
	screen = "ready"
	field.set_stand(0)
	locked = 0.18
	move_to_front()
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	_resize()

func _resize() -> void:
	if field:
		field.transform = board()
		field.queue_redraw()
	queue_redraw()

func close() -> void:
	if before.is_empty():
		return
	hide()
	G.phase = before.phase
	Input.mouse_mode = before.mouse
	G.hud.play_ui.visible = before.hud
	G._hold_world(false)
	G._input_lock = 0.20
	Touch.refresh_activity()
	before = {}
	birds.clear()
	effects.clear()

func board() -> Transform2D:
	var scale_factor := minf(size.x/1280,size.y/720)
	return Transform2D(Vector2.RIGHT*scale_factor,Vector2.DOWN*scale_factor,(size-Vector2(1280,720)*scale_factor)*0.5)

func start() -> void:
	screen = "field"
	aim = Vector2(640,294)
	score = 0
	hits = 0
	shots = 0
	wave = 0
	field.set_stand(0)
	kick = 0
	streak = 0
	shells = 2
	reload_time = 0
	wait = 1.6
	record = false
	earned = Vector3i.ZERO
	new_badge = false
	birds.clear()
	effects.clear()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	queue_redraw()

func best() -> int:
	return int(G.stats.get("perdices_best",0))

func _paid_today() -> bool:
	return int(G.stats.get("perdices_dia",-1))==G.day_n

static func prize(count: int) -> Vector3i:
	var result := Vector3i.ZERO
	for tier in PRIZES:
		if count>=tier.x:
			result = tier
	return result

func _finish() -> void:
	if screen!="field":
		return
	screen = "results"
	record = score>best()
	G.stats.perdices_best = maxi(score,best())
	new_badge = hits==TOTAL and shots==TOTAL and not G.stats.get("rey_del_coto",false)
	if new_badge:
		G.stats.rey_del_coto = true
	if not _paid_today():
		earned = prize(hits)
		if earned.y>0:
			G.chismes.mission_over("perdices")
			G.stats.perdices_dia = G.day_n
			G.money += earned.y
			if not G.chavisca:
				G.add_pc(earned.z,true)
			G._refresh_counts()
	if earned.y>0 or new_badge or record:
		G._save(G.save_si)
	locked = 0.5
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	queue_redraw()

func _spawn() -> void:
	var first := rng.randi_range(0,4)
	for i in (1 if wave<SINGLES else 2):
		var origin := 37+int(first if i==0 else (first+2+rng.randi_range(0,1))%5)*302
		var side := 1 if origin<600 else -1
		if first==2 and i==0 and rng.randf()<0.5:
			side = -1
		var duration := float(FLIGHTS[wave])*rng.randf_range(0.97,1.03)
		birds.append({"origin":origin,"side":side,"age":-0.58*i,"duration":duration,"alt":rng.randf_range(159,216)+i*91,
			"phase":rng.randf_range(0,TAU),"p":Vector2(origin,590),"tilt":0.0})
	Sfx.noise(0.15,-29)

func tick(dt: float) -> void:
	locked = maxf(0,locked-dt)
	if screen!="field":
		return
	if pad:
		var v := stick.limit_length()
		var speed := maxf(0,(v.length()-0.15)/0.85)
		aim = (aim+v.normalized()*dt*940*pow(speed,1.45)).clamp(Vector2(0,74),Vector2(1280,615))
	kick = maxf(0,kick-dt)
	if reload_time>0:
		reload_time = maxf(0,reload_time-dt)
		if reload_time==0:
			shells = 2
			Sfx.noise(0.055,-22)
	for fx in effects.duplicate():
		fx.t += dt
		if fx.t>0.62:
			effects.erase(fx)
	if birds.is_empty() and wait<=0:
		wave += 1
		wait = 0.9
		if wave in [3,6]:
			wait = 1.85
			field.set_stand(field.stand+1)
			streak = 0
			reload_time = 0
			shells = 2
	if birds.is_empty():
		wait = maxf(0,wait-dt)
		if wait<=0:
			if wave>=FLIGHTS.size():
				_finish()
				return
			_spawn()
	for b in birds.duplicate():
		b.age += dt
		if b.age<0:
			continue
		var u: float = b.age/b.duration
		if u>=1:
			streak = 0
			birds.erase(b)
			continue
		var last: Vector2 = b.p
		var edge := 1355.0 if b.side>0 else -75.0
		var x := lerpf(b.origin,edge,u)
		var y := lerpf(585,b.alt,1.0-exp(-6.3*u))+42*sin(8*u+b.phase)+16*sin(17*u+b.phase)
		b.p = Vector2(x,y)
		b.tilt = clampf((y-last.y)/maxf(1,absf(x-last.x)),-0.65,0.42)
	queue_redraw()

func can_top_up() -> bool:
	return screen=="field" and shells==1 and reload_time<=0 and wave<FLIGHTS.size() and (wave<FLIGHTS.size()-1 or not birds.is_empty())

func _top_up() -> void:
	if not can_top_up():
		return
	reload_time = TOP_UP
	Sfx.noise(0.055,-23)
	queue_redraw()

func fire() -> void:
	if screen!="field" or birds.is_empty() or kick>0 or shells<=0 or reload_time>0:
		return
	kick = 0.22
	shots += 1
	shells -= 1
	if shells==0:
		reload_time = RELOAD
	Sfx.noise(0.25,-8)
	var closest = null
	var distance := 1.0
	for b in birds:
		if b.age<0 or b.p.y>554:
			continue
		var local: Vector2 = (aim-b.p).rotated(-b.side*b.tilt)
		var d := (local/(Vector2(68,52) if touch or pad else Vector2(57,42))).length_squared()
		if d<=distance:
			distance = d
			closest = b
	if closest==null:
		streak = 0
		effects.append({"p":aim,"t":0.0,"points":0})
	else:
		hits += 1
		streak += 1
		var reward := 100+25*mini(4,streak-1)
		score += reward
		effects.append({"p":closest.p,"t":0.0,"points":reward})
		birds.erase(closest)
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if screen=="field" and locked<=0 and e.is_pressed() and not e.is_echo() and (
			(e is InputEventKey and e.physical_keycode==KEY_R) or
			(e is InputEventJoypadButton and e.button_index==JOY_BUTTON_X)):
		pad = e is InputEventJoypadButton
		touch = false
		_top_up()
		return
	if e is InputEventJoypadMotion:
		if e.axis==JOY_AXIS_LEFT_X or e.axis==JOY_AXIS_LEFT_Y:
			stick[e.axis] = e.axis_value
			if stick.length()>0.18:
				pad = true
				touch = false
				queue_redraw()
		elif e.axis==JOY_AXIS_TRIGGER_RIGHT:
			if e.axis_value<0.25:
				trigger = false
			elif e.axis_value>=0.55 and not trigger:
				trigger = true
				if locked<=0 and screen=="field":
					pad = true
					touch = false
					fire()
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION:
			return
		var at := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		if e is InputEventMouseMotion:
			if e.relative.length()>0:
				pad = false
				touch = false
				aim = at.clamp(Vector2.ZERO,Vector2(1280,720))
				queue_redraw()
			return
		if not e.pressed or locked>0 or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			return
		pad = false
		touch = e is InputEventScreenTouch
		if BACK.has_point(at):
			close()
		elif screen!="field":
			if START.has_point(at):
				start()
		elif LOAD_BUTTON.has_point(at):
			_top_up()
		elif Rect2(0,75,1280,555).has_point(at):
			aim = at
			fire()
	elif locked<=0 and e.is_action_pressed("m_accept"):
		pad = e is InputEventJoypadButton or Controls.pad
		touch = false
		if screen=="field":
			fire()
		else:
			start()

func _box(rect: Rect2,c: Color,r := 15) -> void:
	var shape := StyleBoxFlat.new()
	shape.bg_color = c
	shape.set_corner_radius_all(r)
	draw_style_box(shape,rect)

func _txt(s: String,x: float,y: float,w: float,sz: int,col: Color,brush := false) -> void:
	var font: Font = Menu.paint_font() if brush else ThemeDB.fallback_font
	var fs := mini(sz,floori(sz*w/maxf(1,font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)))
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,fs,col)

func _poly(p: Array,col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(p),col)

func _bird(pos: Vector2,side: int,tilt: float,flutter: float,k := 1.0) -> void:
	# Red-legged partridge. Dark bib, white throat, russet flight feathers and barred flanks.
	draw_set_transform(board()*pos,tilt*side,board().get_scale()*k*Vector2(side,1))
	var brown := Color("75402b")
	var amber := Color("bf7141")
	var face := Color("fff0ca")
	var red := Color("de4127")
	var ink := Color("352729")
	var angle := sin(flutter)
	var far := Vector2(-4,-13)+Vector2(12,-34)*angle
	_poly([Vector2(-19,-8),far,far+Vector2(11,2),Vector2(12,-2)],brown)
	for i in 2:
		var foot := Vector2(-21,-1+7*i)
		draw_line(foot,foot+Vector2(-18,10),red,3,true)
		draw_line(foot+Vector2(-18,10),foot+Vector2(-27,11),red,2,true)
	_poly([Vector2(-20,-8),Vector2(-56,-14),Vector2(-51,3),Vector2(-16,9)],ink)
	_poly([Vector2(-24,-5),Vector2(-54,-11),Vector2(-49,0),Vector2(-20,5)],amber)
	for j in 3:
		draw_line(Vector2(-48,-8+j*4),Vector2(-22,-4+j*4),brown,2,true)
	for j in 2:
		var base := Vector2(-10+j*19,0)
		draw_circle(base,23,ink,true,-1,true)
	draw_circle(Vector2(-10,0),21,amber,true,-1,true)
	draw_circle(Vector2(9,0),21,Color("d69458"),true,-1,true)
	draw_circle(Vector2(8,-6),20,Color("ac8a72"),true,-1,true)
	for i in 5:
		var a := Vector2(-22+7*i,1+sin(i*0.68)*4)
		draw_line(a,a+Vector2(5,13),face,6,true)
		draw_line(a,a+Vector2(5,13),brown,3,true)
	draw_circle(Vector2(19,-4),17,ink,true,-1,true)
	draw_circle(Vector2(26,-15),18,ink,true,-1,true)
	draw_circle(Vector2(26,-15),16,Color("a77351"),true,-1,true)
	draw_circle(Vector2(24,-9),12,face,true,-1,true)
	draw_line(Vector2(14,-19),Vector2(39,-17),face,5,true)
	draw_line(Vector2(15,-13),Vector2(39,-13),ink,5,true)
	draw_line(Vector2(16,-12),Vector2(10,-2),ink,4,true)
	draw_circle(Vector2(31,-16),6,red,true,-1,true)
	draw_circle(Vector2(31,-16),4,ink,true,-1,true)
	draw_circle(Vector2(32,-18),1.6,Color.WHITE,true,-1,true)
	_poly([Vector2(40,-16),Vector2(54,-10),Vector2(40,-6)],red)
	draw_line(Vector2(40,-10),Vector2(52,-10),brown,1.3,true)
	var elbow := Vector2(-13,-12-15*angle)
	for i in 6:
		var tip := elbow+Vector2(-34+i*6,(-16-i*2)*angle+0.8*i)
		draw_line(Vector2(6,-6),tip,ink,10,true)
		draw_line(Vector2(4,-6),tip,Color("986448") if i%2==0 else Color("be8356"),7,true)
	draw_circle(elbow,10,Color("895234"),true,-1,true)
	draw_set_transform_matrix(board())

func _gun() -> void:
	var flip := (aim.x-640)/640
	var lift := kick/0.22
	var top := Vector2(640+flip*165,545+(aim.y-310)*0.19+23*lift)
	var base := Vector2(640+flip*46,746)
	for side in [-1,1]:
		var a := top+Vector2(11*side,0)
		var b := base+Vector2(24*side,0)
		_poly([a+Vector2(-12,0),a+Vector2(12,0),b+Vector2(25,0),b-Vector2(25,0)],Color("14242d"))
		draw_line(a+Vector2(-3,4),b,Color("526273"),13,true)
		draw_line(a+Vector2(-5,5),b-Vector2(2,0),Color("adb4b5"),3,true)
	draw_line(top,base,Color("141e27"),6,true)
	draw_circle(top,4,Color("f45f21"),true,-1,true)
	var rib := top.lerp(base,0.65)
	_poly([rib-Vector2(42,0),rib+Vector2(42,0),base+Vector2(68,0),base-Vector2(68,0)],Color("663325"))
	draw_line(rib-Vector2(42,0),rib+Vector2(42,0),Color("efae56"),6,true)
	draw_line(rib,base,Color("b16533"),27,true)
	if kick>0.14:
		for i in 9:
			draw_line(top,top+Vector2.from_angle(PI+i*PI/8)*(28 if i%2 else 55),GOLD,6,true)
		draw_circle(top,18,CREAM,true,-1,true)

func _sight() -> void:
	for i in 2:
		var c := DARK if i==0 else CREAM
		var thick := 5 if i==0 else 2
		draw_arc(aim,21,0,TAU,42,c,thick,true)
		for j in 4:
			var f := Vector2.from_angle(j*PI*0.5)
			draw_line(aim+f*10,aim+f*31,c,thick,true)
	draw_circle(aim,3,Color("ec4124"),true,-1,true)

func _prompt() -> String:
	if touch:
		return Loc.t("caza_dedo")
	return Loc.t("caza_pad")%Controls.pad_label("a") if pad else Loc.t("caza_raton")

func _draw_brief() -> void:
	_txt(Loc.t("caza_reglas")%TOTAL,294,235,692,22,CREAM)
	_txt(Loc.t("caza_reglas2"),300,268,680,22,CREAM)
	var paid := _paid_today()
	_txt(Loc.t("caza_cobrado" if paid else "caza_diario"),300,317,680,21,GOLD)
	for i in PRIZES.size():
		var tier: Vector3i = PRIZES[i]
		var last: int = PRIZES[i+1].x-1 if i+1<PRIZES.size() else TOTAL
		var x := 308+i*168
		_box(Rect2(x,335,160,84),Color("244549"),12)
		_txt("%d–%d"%[tier.x,last],x,367,160,23,CREAM)
		var amount := "%d €"%tier.y
		if not G.chavisca:
			amount += " · %d P.C."%tier.z
		_txt(amount,x+3,400,154,20,Color("abc4bb") if paid else GOLD)
	_txt(_prompt(),295,480,690,24,CREAM)

func _draw_results() -> void:
	_txt("%s   %d/%d    ·    %s   %d    ·    %s   %d"%[Loc.t("caza_piezas"),hits,TOTAL,Loc.t("caza_cartuchos"),shots,Loc.t("caza_puntos"),score],292,251,696,26,CREAM)
	_txt(Loc.t("caza_nuevo" if record else "caza_mejor")+"   %d"%best(),310,298,660,25,GOLD)
	_box(Rect2(322,327,636,103),Color("244549"))
	var caption: String = Loc.t("caza_cobrado" if _paid_today() else "caza_intenta")
	if earned.y>0:
		caption = "+%d €"%earned.y if G.chavisca else Loc.t("ad_card_gain")%[earned.y,earned.z]
	_txt(caption,331,388,618,32,GOLD if earned.y>0 else CREAM)
	_txt("«"+Loc.t("caza_bajo" if hits<5 else ("caza_medio" if hits<11 else "caza_alto"))+"»",298,480,684,23,CREAM)

func _draw() -> void:
	if before.is_empty() or size.x<=0 or size.y<=0:
		return
	draw_set_transform_matrix(board())
	if screen=="field":
		for b in birds:
			if b.age>=0 and b.p.y<=554:
				_bird(b.p,b.side,b.tilt,27*b.age+b.phase)
		for fx in effects:
			var p: Vector2 = fx.p
			var t: float = fx.t
			if fx.points>0:
				for i in 9:
					var f := Vector2.from_angle(i*2.4)
					var v := p+f*(14+t*95)+Vector2.DOWN*155*t*t
					draw_line(v,v+f*13,GOLD if i%2 else CREAM,5,true)
				_box(Rect2(p.x-43,p.y-32-66*t,86,40),DARK)
				_txt("+%d"%fx.points,p.x-43,p.y-3-66*t,86,25,GOLD)
			elif t<0.24:
				draw_arc(p,10+t*105,0,TAU,32,CREAM,2,true)
		_gun()
		_box(Rect2(21,17,437,67),DARK)
		_txt(Loc.t("caza_tanda")%(field.stand+1),36,60,169,22,CREAM)
		_txt("%s   %d/%d"%[Loc.t("caza_piezas"),hits,TOTAL],226,60,214,25,GOLD)
		_box(Rect2(788,17,302,67),DARK)
		_txt(Loc.t("caza_puntos"),799,60,122,22,CREAM)
		_txt("%04d"%score,924,63,149,35,GOLD)
		_box(Rect2(22,631,296,67),DARK)
		for i in 2:
			var x := 43+i*29
			draw_rect(Rect2(x,644,19,38),Color("e95731") if shells>i else Color("516463"))
			draw_rect(Rect2(x-2,675,23,10),GOLD if shells>i else Color("728482"))
		_txt(Loc.t("caza_carga") if reload_time>0 else "%s  %d"%[Loc.t("caza_cartuchos"),shots],102,672,198,21,CREAM)
		if reload_time>0:
			var duration := TOP_UP if shells==1 else RELOAD
			draw_line(Vector2(110,684),Vector2(110+174*(1-reload_time/duration),684),GOLD,4)
		var ready := can_top_up()
		var key := "" if touch else ((Controls.pad_label("x") if pad else "R")+"   ")
		_box(LOAD_BUTTON,GOLD if ready else DARK)
		_txt(key+Loc.t("caza_recargar"),344,674,191,24,DARK if ready else Color("adbfba"))
		if streak>=2:
			_box(Rect2(1002,631,256,67),GOLD)
			_txt(Loc.t("caza_combo")%streak,1012,675,236,27,DARK)
		if wait>0 and wave in [0,3,6]:
			_box(Rect2(401,214,478,116),DARK)
			_txt(Loc.t("caza_tanda")%(field.stand+1),415,257,450,28,GOLD)
			_txt(Loc.t("caza_lista"),415,301,450,34,CREAM,true)
	else:
		_box(Rect2(276,64,736,606),Color("13292cdc"),30)
		_box(Rect2(272,54,736,606),DARK,30)
		_txt(Loc.t("caza_ver"),315,99,650,20,GOLD)
		_txt(Loc.t("caza_titulo" if screen=="ready" else "caza_fin"),304,174,672,68,CREAM,true)
		draw_line(Vector2(374,196),Vector2(907,196),Color("997945"),2)
		if screen=="ready":
			_draw_brief()
		else:
			_draw_results()
		_box(START,GOLD,14)
		_txt((Controls.pad_label("a")+"   " if pad and not touch else "")+Loc.t("caza_inicio" if screen=="ready" else "caza_otra"),460,565,360,29,DARK)
		var footer: String = Loc.t("caza_meta")%[TOTAL,TOTAL]
		if G.stats.get("rey_del_coto",false):
			footer = Loc.t("caza_coto" if screen=="results" and new_badge else "caza_rey")
		if screen=="ready":
			footer = "%s   %d     ·     %s"%[Loc.t("caza_mejor"),best(),footer]
		_txt(footer,300,632,680,20,GOLD if G.stats.get("rey_del_coto",false) else CREAM)
		_bird(Vector2(192,257),1,-0.23,1.3,1.75)
	_box(BACK,DARK)
	_txt(("‹  " if not pad or touch else Controls.pad_label("b")+"  ")+Loc.t("caza_salir"),1118,53,134,22,CREAM)
	if screen=="field" and not touch:
		_sight()
