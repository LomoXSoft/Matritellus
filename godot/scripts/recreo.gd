extends Control
## Two short games, common scoreboard. All field coordinates are relative to centre.
const INK := Color("10283c")
const LIGHT := Color("fff5d9")
const GOLD := Color("ffc24a")
const SKY := Color("65d9ff")
const RED := Color("ff765c")
const QUIT := Rect2(818,15,113,51)
const FIELD := Rect2(-356,-174,712,348)
const CENTRE := Vector2(480,274)
const ROWS := [-314,-184,69]
var G
var room
var before: String
var old_mouse: int
var was_hud: bool
var kind: int
var user: float
var rival: float
var ball: Vector2
var speed: Vector2
var scores: Array
var message: String
var delay: float
var kick: float
var ai_time: float
var target: float
var touch_id: int
var drag: float

func setup(game,place) -> void:
	G = game
	room = place
	G.hud.root.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	hide()

func start(mode: int) -> void:
	kind = mode
	before = G.phase
	G.phase = "recreo"
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.visible = false
	G.hud.set_prompt("")
	G.entradas.visible = false
	scores = [0,0]
	message = ""
	touch_id = -1
	_reset()
	delay = 0.12
	move_to_front()
	show()
	queue_redraw()

func close() -> void:
	hide()
	G.hud.play_ui.visible = was_hud
	G.entradas.visible = true
	G.phase = before
	Input.mouse_mode = old_mouse
	G._input_lock = 0.18

func _reset() -> void:
	user = 0
	rival = 0
	ball = Vector2.ZERO if kind==1 else Vector2(-292,0)
	speed = Vector2.ZERO
	delay = 0.56
	kick = 0
	target = 0
	ai_time = 0

func _action() -> void:
	if delay>0:
		return
	if message!="":
		close()
	elif speed==Vector2.ZERO:
		speed = Vector2(333,randf_range(-120,120)) if kind==1 else Vector2(407,user*0.68+randf_range(-56,56))
	elif kind==1 and kick<=0:
		kick = 0.32

func _board() -> Transform2D:
	var k := minf(size.x/960,size.y/540)
	return Transform2D(0.0,Vector2(k,k),0.0,size/2-Vector2(480,270)*k)

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseMotion:
		if e.device==InputEvent.DEVICE_ID_EMULATION:
			return
		var point := _board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		var id: int = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 1000
		if e is InputEventMouseButton or e is InputEventScreenTouch:
			if not e.pressed:
				if touch_id==id:
					touch_id = -1
				return
			if QUIT.has_point(point):
				close()
				return
			if touch_id==-1 and point.y<474:
				touch_id = id
			_action()
		if touch_id==id:
			drag = point.y-CENTRE.y
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		_action()

func tick(dt: float) -> void:
	delay = maxf(0,delay-dt)
	if message!="":
		return
	var axis := Input.get_axis("forward","back")
	if absf(axis)<0.1:
		axis = Input.get_axis("ui_up","ui_down")
	var limit := 66.0 if kind==1 else 139.0
	if touch_id>=0:
		user = move_toward(user,drag,dt*690)
	else:
		user += axis*dt*385
	user = clampf(user,-limit,limit)
	kick = maxf(kick-dt,0)
	if speed==Vector2.ZERO:
		if kind==2:
			ball.y = user
		queue_redraw()
		return
	# Small steps keep the fastest shot from tunnelling through the keeper.
	var n := maxi(1,ceili(dt*160))
	for i in n:
		_step(dt/n)
		if speed==Vector2.ZERO:
			break
	queue_redraw()

func _step(dt: float) -> void:
	ai_time -= dt
	if ai_time<=0:
		ai_time = 0.16
		target = clampf(ball.y+randf_range(-37,37),-66,66) if kind==1 else clampf(ball.y+randf_range(-31,31),-136,136)
	rival = move_toward(rival,target,dt*(121 if kind==1 else 188))
	var prev := ball
	ball += speed*dt
	if absf(ball.y)>166:
		ball.y = signf(ball.y)*166
		speed.y *= -1
	if kind==2:
		var s := signf(speed.x)
		if prev.x*s<301 and ball.x*s>=301:
			var offset := ball.y-(rival if s>0 else user)
			if absf(offset)<44:
				speed.x = -s*minf(684,absf(speed.x)+29)
				speed.y = clampf(offset*9.3+speed.y*0.12,-322,322)
	else:
		for side in [-1,1]:
			if speed.x*side<=0:
				continue
			for i in 3:
				var x: float = -side*ROWS[i]
				var dx: float = (x-ball.x)*side
				if dx>20 or dx<0:
					continue
				for dy in ([0] if i==0 else [-100,0,100]):
					var offset: float = ball.y-(rival if side==1 else user)-dy
					if absf(offset)>(18 if i==0 else 20):
						continue
					var power: bool = side==-1 and kick>0.14
					speed.x = -side*(632 if power else randf_range(320,460))
					speed.y = offset*15.3+randf_range(-42,42)
					return
		if absf(ball.x)>348 and absf(ball.y)>81:
			ball.x = signf(ball.x)*348
			speed.x *= -1
			speed.y += randf_range(-35,35)
	if absf(ball.x)>357:
		_point(0 if ball.x>0 else 1)

func _point(who: int) -> void:
	scores[who] += 1
	_reset()
	if scores[who]>=3:
		message = room.finish(kind,who==0)
	queue_redraw()

func _label(words: String,x: float,y: float,px: int,c: Color=LIGHT,w: float=410) -> void:
	var font := ThemeDB.fallback_font
	var fs := mini(px,int(px*w/maxf(1,font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)))
	draw_string(font,Vector2(x-w/2,y+fs*0.34),words,HORIZONTAL_ALIGNMENT_CENTER,w,fs,c)

func _tag(r: Rect2,c: Color,radius:=12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = c
	style.set_corner_radius_all(radius)
	draw_style_box(style,r)

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	draw_set_transform_matrix(_board())
	draw_rect(_board().affine_inverse()*Rect2(Vector2.ZERO,size),INK)
	_label("CIJ   /   "+Loc.t("ci_football" if kind==1 else "ci_ping"),139,40,22,GOLD,245)
	_label(Loc.t("ci_you"),348,39,19,SKY,94)
	_label("%d   ·   %d" % scores,480,37,44)
	_label(Loc.t("ci_them"),610,39,19,RED,99)
	_tag(QUIT,Color("28465a"))
	_label(Loc.t("ci_exit"),874,40,19)
	_tag(Rect2(105,83,750,382),Color("081d2b"),19)
	_tag(Rect2(107,80,746,382),Color("bb7347") if kind==1 else Color("467391"),16)
	draw_set_transform_matrix(_board().translated_local(CENTRE))
	draw_rect(FIELD,Color("218567") if kind==1 else Color("2468a1"))
	if kind==1:
		for i in 5:
			draw_rect(Rect2(-356+i*142.4,-174,71.2,348),Color("277b61"))
		draw_arc(Vector2.ZERO,62,0,TAU,48,LIGHT,3,true)
		draw_line(Vector2(0,-174),Vector2(0,174),LIGHT,3,true)
		for s in [-1,1]:
			draw_rect(Rect2(249 if s>0 else -356,-107,107,214),LIGHT,false,3)
			draw_rect(Rect2(350 if s>0 else -371,-82,21,164),INK)
	else:
		draw_line(Vector2(-356,0),Vector2(356,0),LIGHT,2)
		draw_line(Vector2(0,-180),Vector2(0,180),INK,10)
		draw_dashed_line(Vector2(-3,-180),Vector2(-3,180),LIGHT,3,6)
	draw_rect(FIELD,LIGHT,false,3)
	for s in [-1,1]:
		var y := user if s==-1 else rival
		var c := SKY if s==-1 else RED
		if kind==2:
			_tag(Rect2(s*315-10,y-35,20,70),INK,9)
			_tag(Rect2(s*315-8,y-35,16,65),c,7)
		else:
			for i in 3:
				var x: float = -s*ROWS[i]
				draw_line(Vector2(x,-185),Vector2(x,185),Color("14374987"),6)
				draw_line(Vector2(x,-185),Vector2(x,185),Color("c5dcdb"),2)
				for delta in ([0] if i==0 else [-100,0,100]):
					var p := Vector2(x,y+delta)
					_tag(Rect2(p-Vector2(10,18),Vector2(20,37)),INK,5)
					_tag(Rect2(p-Vector2(10,21),Vector2(20,35)),c,5)
					draw_circle(p-Vector2(0,4),11,INK)
					draw_circle(p-Vector2(0,6),8,GOLD if s==-1 and kick>0.14 else LIGHT)
	var lift := 0.0 if kind==1 else 15.0*absf(cos(ball.x*PI/315))
	draw_circle(ball+Vector2(2,5),9,Color("00133285"))
	draw_circle(ball-Vector2(0,lift),10,INK)
	draw_circle(ball-Vector2(0,lift),8,Color.WHITE if kind==1 else GOLD)
	draw_set_transform_matrix(_board())
	if message!="":
		_tag(Rect2(181,215,598,118),INK)
		_label(message,480,255,24,GOLD,563)
		_label(Loc.t("ci_end"),480,298,19)
	_label(Loc.t("ci_move"),272,501,19,LIGHT,462)
	_tag(Rect2(538,477,388,49),GOLD)
	var key := "ci_end" if message!="" else ("ci_serve" if speed==Vector2.ZERO else ("ci_kick" if kind==1 else "ci_hit"))
	_label(Loc.t(key),732,501,19,INK,368)
