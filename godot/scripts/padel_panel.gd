extends "res://scripts/muebles_papel.gd"
## Short wall practice at the Oasis. No score, partners or stakes.
const Ball = preload("res://scripts/bola_padel.gd")
const Outfit = preload("res://scripts/pintas_viuda.gd")
const Parts = preload("res://scripts/parts.gd")
const DEEP := Color("123734")
const LIME := Color("e1fb62")
const EXIT := Rect2(1118,19,139,50)
const FEEDS := [Vector2(1.7,7.65),Vector2(-4.42,3.1),Vector2(3.84,7.9),
	Vector2(-1.6,8.35),Vector2(4.42,3.1),Vector2(-4.35,6.65)]
var G
var court
var coach
var before := {}
var play := Ball.new()
var prop: Node3D
var ball: Node3D
var shadow: Node3D
var landing: Node3D
var bat: Node3D
var feet := Vector2.ZERO
var receive := Vector2.ZERO
var follow := Vector2.ZERO
var swing := 0.0
var swing_side := 1.0
var buffered := 0.0
var windup := 0.0
var turn := -1
var waiting := true
var manual := 0.0
var text: Array

func open(g,track) -> void:
	G = g
	court = track
	coach = G.tenis.viuda
	text = Loc.t("padel_practica")
	var p = G.player
	before = {"phase":G.phase,"mouse":Input.mouse_mode,"hud":G.hud.play_ui.visible,
		"view":G.cam.global_transform,"fov":G.cam.fov,"people":[],"paddle":coach.paddle.transform,
		"ball":coach.ball.visible,"wall":court.back.visible,"ranges":{}}
	# Keep the coach's face readable at the far baseline even on short
	# draw distance. Restore the town's individual ranges on departure.
	_keep_detail(coach.n)
	for actor in [p,coach.n]:
		before.people.append([actor.global_transform,actor.h,actor.hand_at,actor.visible,actor.set_down,actor.neck.rotation])
		actor.set_down = false
		actor.neck.rotation = Vector3.ZERO
		actor.show()
	court.back.hide()
	coach.ball.hide()
	bat = Outfit.racket()
	p._hr.add_child(bat)
	prop = Node3D.new()
	court.add_child(prop)
	ball = Parts.part("ball",0xecff36,Vector3.ZERO,Vector3.ONE*Ball.R)
	shadow = Parts.part("cyl",0x18202d,Vector3.ZERO,Vector3(0.14,0.002,0.14))
	landing = Parts.part("ring_thin",0xfffed8,Vector3.ZERO,Vector3(0.37,0.06,0.37))
	for item in [ball,shadow,landing]:
		prop.add_child(item)
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = LIME if item==ball else (Color("19253888") if item==shadow else PAPER)
		if item==shadow: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		item.material_override = m
	G._input_lock = 0.0
	G.phase = "padel"
	G.talk_npc = null
	G._talk_with = null
	G.dragging = false
	G.hud.set_prompt("")
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_to_front()
	show()
	waiting = true
	turn = -1
	feet = Vector2(0,6.5)
	follow = Vector2.ZERO
	manual = 0
	_reset()
	tick(0.0)
	Touch.refresh_activity()
	for node in [p,coach.n,prop,G.cam]: node.reset_physics_interpolation()

func _keep_detail(actor) -> void:
	for piece in actor.vis.find_children("*","MeshInstance3D",true,false):
		if piece.visibility_range_end>0 and piece.visibility_range_end<40:
			before.ranges[piece] = piece.visibility_range_end
			piece.visibility_range_end = 0.0

func in_menu() -> bool:
	return false

func close() -> void:
	if not visible: return
	hide()
	court.back.visible = before.wall
	bat.free()
	coach.ball.visible = before.ball
	coach.paddle.transform = before.paddle
	for piece in before.ranges:
		piece.visibility_range_end = before.ranges[piece]
	prop.free()
	for i in 2:
		var actor = G.player if i==0 else coach.n
		var saved: Array = before.people[i]
		actor.global_transform = saved[0]
		actor.h = saved[1]
		actor.hand_at = saved[2]
		actor.visible = saved[3]
		actor.set_down = saved[4]
		actor.neck.rotation = saved[5]
		actor.sync()
		actor.global_transform = saved[0]
		actor.anim(false,0.016,0)
		actor.reset_physics_interpolation()
	G.cam.global_transform = before.view
	G.cam.fov = before.fov
	G.cam.reset_physics_interpolation()
	G.hud.play_ui.visible = before.hud
	G.phase = before.phase
	Input.mouse_mode = before.mouse
	G._input_lock = 0.18
	Touch.refresh_activity()
	before.clear()

func _reset() -> void:
	play = Ball.new()
	play.p = Vector3(0,1.08,-6.8)
	windup = 0.85
	swing = 0
	buffered = 0
	receive = Vector2(0,6.5)

func _feed() -> void:
	turn = (turn+1)%FEEDS.size()
	play.launch(play.p,FEEDS[turn],1.03)
	var target := play.intercept()
	receive = Vector2(target.x-signf(target.x)*0.82,target.z+0.65)
	_hit_sound()

func reachable() -> bool:
	return windup<=0 and play.receiver>0 and play.end=="" and play.p.y<2.1 and play.p.y>0.19 \
		and absf(play.p.x-feet.x)<1.53 and play.p.z>feet.y-1.6 and play.p.z<feet.y+0.44

func _hit_sound() -> void:
	Sfx.noise(0.048,-14)
	Sfx.beep(272,0.09,2,-9,-188)

func _return(stick: Vector2) -> void:
	swing_side = -1.0 if play.p.x>feet.x else 1.0
	swing = 0.26
	buffered = 0
	var x := stick.x*4.5 if absf(stick.x)>0.18 else -play.p.x*0.68
	var depth := clampf(7.7-stick.y*1.35,5.0,9.3)
	play.launch(play.p,Vector2(x,-depth),1.04)
	_hit_sound()

func _sounds(events: Array) -> void:
	for event in events:
		match event:
			"glass":
				Sfx.beep(823,0.12,0,-13,-125)
				Sfx.beep(1290,0.065,0,-20,-65)
			"wire":
				Sfx.noise(0.14,-14)
				Sfx.beep(472,0.14,2,-17,-185)
			"net": Sfx.noise(0.085,-18)
			"floor": Sfx.beep(194,0.09,2,-11,-96)

func tick(dt: float) -> void:
	var stick := Input.get_vector("left","right","forward","back",0.22)
	var prev := feet
	if not waiting:
		if stick.length_squared()>0.02: manual = 0.26
		manual = maxf(0,manual-dt)
		var dest := feet+stick*dt*6.9 if manual>0 else receive
		feet = feet.move_toward(dest,dt*6.9).clamp(Vector2(-4.35,0.85),Vector2(4.35,9.33))
		swing = maxf(0,swing-dt)
		if windup>0:
			windup = maxf(0,windup-dt)
			if windup==0: _feed()
		else:
			play.tick(dt)
			_sounds(play.events)
			if buffered>0 and reachable(): _return(stick)
			buffered = maxf(0,buffered-dt)
			if play.end!="": _reset()
	_place_ball(windup<=0)
	var speed := feet.distance_to(prev)/maxf(0.0001,dt)
	var k := 1.0-swing/0.55 if swing>0 else 0.0
	_pose(G.player,bat,feet,PI,k,swing_side,speed,dt)
	var feed := 0.0
	if not waiting:
		if windup>0: feed = (1.0-smoothstep(0.0,0.43,windup))*0.55
		elif play.receiver>0: feed = 0.55+0.45*smoothstep(-6.8,-3.0,play.p.z)
	_pose(coach.n,coach.paddle,Vector2(-0.88,-7.48),0,feed,1,0,dt)
	_camera(dt)
	queue_redraw()

func _pose(n,racket,at: Vector2,angle: float,k: float,side: float,speed: float,dt: float) -> void:
	n.global_position = court.to_global(Vector3(at.x,0.012,at.y))
	n.h = court.global_rotation.y+angle
	n.sync()
	G.tenis.pose(n,racket,k,side)
	n.anim(speed>0.05,dt,speed)

func _place_ball(live: bool) -> void:
	ball.position = play.p
	shadow.position = Vector3(play.p.x,0.017,play.p.z)
	landing.visible = live and not play.bounced
	if landing.visible: landing.position = Vector3(play.destination.x,0.02,play.destination.y)

func _camera(dt: float) -> void:
	var b := play.p
	var target := Vector2(feet.x*0.12+b.x*0.06,clampf(b.y-2.0,0,3))
	follow = follow.lerp(target,1.0-exp(-4.2*dt))
	var view := get_viewport_rect().size
	var wide := maxf(1,1.32*view.y/view.x)
	G.cam.fov = clampf(50.5*wide+follow.y*0.72,50.5,83.0)
	G.cam.global_position = court.to_global(Vector3(follow.x,9.3,16))
	G.cam.look_at(court.to_global(Vector3(follow.x*0.5,0.45+follow.y*0.21,3.35)))

func touch_buttons() -> Array:
	return [[text[1] if waiting else Loc.t("tenis_botones")[0],"interact","big"],["×","m_back","top"]]

func board() -> Transform2D:
	var k := minf(size.x/1280,size.y/720)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func input(e: InputEvent) -> void:
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if e is InputEventMouseButton:
		if not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT: return
		if EXIT.has_point(board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)):
			close()
			return
	elif not e.is_action_pressed("interact") and not (waiting and e.is_action_pressed("m_accept")):
		return
	if waiting:
		waiting = false
		Touch.refresh_activity()
	elif windup<=0 and play.receiver>0 and swing<=0:
		buffered = 0.29
		swing = 0.55
		swing_side = -1.0 if play.p.x>feet.x else 1.0

func _draw() -> void:
	if not visible or size.x<=0: return
	var xf := board()
	draw_set_transform_matrix(xf)
	if not Touch.on:
		_box(EXIT,DEEP,14,PAPER,2)
		_pen(Loc.t("jg_salir"),EXIT.grow(-6),23,PAPER)
	if waiting:
		_box(Rect2(272,18,736,55),DEEP,15,PAPER,2)
		_label(text[2],Rect2(284,18,712,55),22,PAPER)
		if not Touch.on:
			_box(Rect2(498,636,284,60),LIME,15,DEEP,2)
			_pen(Controls.glyph("interact")+"  "+text[1],Rect2(505,640,270,52),24,DEEP)
	elif windup<=0:
		_trail(xf)

func _trail(xf: Transform2D) -> void:
	var xf2 := xf.affine_inverse()*get_global_transform().affine_inverse()
	var pt: Vector2 = xf2*G.cam.unproject_position(ball.global_position)
	var trail: Vector2 = xf2*G.cam.unproject_position(court.to_global(play.p-play.v*0.048))
	var radius := clampf(113.0/G.cam.global_position.distance_to(ball.global_position),3.7,11)
	if pt.distance_to(trail)>radius: draw_line(trail,pt,Color(LIME,0.59),radius*0.8,true)
	if reachable(): draw_arc(pt,radius+7,0,TAU,32,LIME,2.7,true)
