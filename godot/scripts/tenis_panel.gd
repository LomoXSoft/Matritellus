extends "res://scripts/muebles_papel.gd"
## Play on the same set. The normal rally is suspended until the panel closes.
const Rally = preload("res://scripts/peloteo.gd")
const DEEP := Color("123734")
const GRASS := Color("18614f")
const LEMON := Color("e1fb62")
var G
var t
var play: Rally
var before := {}
var opponent
var umpire
var bat: Node3D
var net: MeshInstance3D
var landing: MeshInstance3D
var shadow: MeshInstance3D
var icons := {}
var follow := Vector2.ZERO
var buttons := {}
var words: Array
var labels: Array
var receipt := {}
var speech: Label3D
var talking := 0.0
var last_call := -1
var paused := false
var focus := 0

func open(court, who) -> void:
	t = court
	G = t.G
	words = Loc.t("tenis_botones")
	labels = Loc.t("tenis_marcador")
	var p = G.player
	before = {"phase":G.phase,"mouse":Input.mouse_mode,"hud":G.hud.play_ui.visible,"body":p.global_transform,
		"h":p.h,"hand":p.hand_at,"visible":p.visible,"view":G.cam.global_transform,"fov":G.cam.fov,
		"ball":t.ball.global_transform,"shadow":t.ball.get_child(0).cast_shadow,"men":[]}
	# A single contact shadow stays directly below the ball at every hour.
	t.ball.get_child(0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.ball.scale = Vector3.ONE*1.07
	_net()
	for n in t.men:
		before.men.append([n.global_transform,n.h,n.hand_at])
		n.tick_bark(30.0)
	opponent = who
	umpire = t.men[1-t.men.find(who)]
	t.rackets[t.men.find(umpire)].hide()
	umpire.global_position = _place(-7.1,0,0.3)
	umpire.h = t._hd(Vector2.LEFT)
	umpire.sync()
	speech = preload("res://scripts/murmullo.gd").new()
	speech.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	speech.width = 405
	umpire.add_child(speech)
	speech.hide()
	last_call = -1
	umpire.hand_at = null
	umpire.anim(false,0.016,0.0)
	bat = t.racket(0x157c98)
	p._hr.add_child(bat)
	p.show()
	G.phase = "tenis"
	G.talk_npc = null
	G.dragging = false
	G._input_lock = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	G.hud.set_prompt("")
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_to_front()
	show()
	_start(0)

# Fine threads on the existing transparent net, one mesh for the close view.
func _net() -> void:
	var mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mesh.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	mesh.surface_set_color(Color("364344"))
	for i in 81:
		var x := i*0.16-6.4
		mesh.surface_add_vertex(Vector3(x,0,0))
		mesh.surface_add_vertex(Vector3(x,0.94,0))
	for i in 7:
		mesh.surface_add_vertex(Vector3(-6.4,i*0.15,0))
		mesh.surface_add_vertex(Vector3(6.4,i*0.15,0))
	mesh.surface_end()
	net = MeshInstance3D.new()
	net.mesh = mesh
	net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	G.add_child(net)
	net.global_position = _place(0,0,-0.01)
	net.rotation.y = t._hd(Vector2.DOWN)
	# Put both ground cues in world space so the players can occlude them.
	landing = t.Parts.part("ring_thin",0xfff8d7,Vector3.ZERO,Vector3(0.47,0.06,0.47))
	shadow = t.Parts.part("cyl",0x362119,Vector3.ZERO,Vector3(0.132,0.002,0.132))
	for mark in [landing,shadow]:
		net.add_child(mark)
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color("fff9d8bd") if mark==landing else Color("221a1588")
		mark.material_override = m
	net.add_child(t.Parts.part("box",0xfff8de,Vector3(0,0.96,0),Vector3(12.81,0.08,0.045)))

func _start(server: int) -> void:
	play = Rally.new(t.men.find(opponent),server)
	receipt.clear()
	talking = 0.0
	speech.hide()
	paused = false
	focus = 0
	buttons.clear()
	follow = play.feet[0]
	tick(0.0)
	Touch.refresh_activity()
	for n in [G.player,opponent,umpire,t.ball,G.cam]:
		n.reset_physics_interpolation()

func close() -> void:
	if not visible: return
	hide()
	speech.queue_free()
	net.queue_free()
	bat.queue_free()
	var p = G.player
	p.global_transform = before.body
	p.h = before.h
	p.hand_at = before.hand
	p.visible = before.visible
	p.anim(false,0.016,0.0)
	G.cam.global_transform = before.view
	G.cam.fov = before.fov
	t.ball.global_transform = before.ball
	t.ball.get_child(0).cast_shadow = before.shadow
	for i in 2:
		var n = t.men[i]
		n.global_transform = before.men[i][0]
		n.h = before.men[i][1]
		t.rackets[i].show()
		t._pose(i,0.0)
		n.hand_at = before.men[i][2]
		n.anim(false,0.016,0.0)
	for n in [p,opponent,umpire,t.ball,G.cam]:
		n.reset_physics_interpolation()
	G.hud.play_ui.visible = before.hud
	G.phase = before.phase
	Input.mouse_mode = before.mouse
	G._input_lock = 0.18
	Touch.refresh_activity()
	play = null

func _place(x: float,y: float,z: float) -> Vector3:
	return t._w3(t.C_U-x,y,t.C_V+z)

func _move_input() -> Vector2:
	return Input.get_vector("left","right","back","forward",0.22)

func _call_point() -> void:
	var line := -1
	if play.state==Rally.FINISHED:
		line = 8+play.winner
	elif play.state==Rally.GAME:
		line = 6+play.winner
	elif play.score[0]>=3 and play.score[0]==play.score[1]:
		line = 4
	elif play.hits>=9:
		line = 5
	elif talking<=0.0 and (play.score[0]+play.score[1])%2==1:
		line = {"net":0,"out":1,"double":2+play.winner}[play.fault]
	if line<0: return
	if line==last_call: line = 10+play.winner
	last_call = line
	speech.text = Loc.t("tenis_arbitro_"+umpire.id)[line]
	talking = 3.2 if play.state==Rally.FINISHED else 2.45

func _settle() -> void:
	if not receipt.is_empty(): return
	# Stamina can slim the player down, rebuilding both hands in set_look.
	bat.get_parent().remove_child(bat)
	receipt = t.reward(play.rival,play.winner==0)
	G.player._hr.add_child(bat)

func tick(dt: float) -> void:
	if paused: return
	talking = maxf(0,talking-dt)
	play.tick(dt,_move_input())
	match play.sound:
		"hit","smash":
			Sfx.noise(0.047,-15)
			Sfx.beep(465 if play.sound=="smash" else 330,0.115,2,-7,-235)
		"bounce":
			Sfx.beep(194,0.09,2,-11,-96)
			Sfx.noise(0.032,-22)
		"win","lose":
			_call_point()
			if play.state==Rally.FINISHED:
				_settle()
				Touch.refresh_activity()
			Sfx.jingle([554,740] if play.winner==0 else [330,247],0.085)
			focus = 0
	play.sound = ""
	var ball := play.ball
	t.ball.global_position = _place(ball.x,ball.y,ball.z)
	shadow.global_position = _place(ball.x,0.022,ball.z)
	landing.visible = play.state==Rally.LIVE and play.bounces==0
	if landing.visible:
		landing.global_position = _place(play.target.x,0.027,play.target.y)
	_body(0,G.player,bat,dt)
	_body(1,opponent,t.rackets[play.rival],dt)
	umpire.anim(false,dt,0.0)
	var pos: Vector2 = play.feet[0]
	var centre := Vector2(pos.x*0.68+ball.x*0.14,minf(-6.5,pos.y))
	var k := 1.0-exp(-5.6*dt) if dt>0 else 1.0
	follow = follow.lerp(centre,k)
	var wide := clampf(absf(pos.x-ball.x)/8.0,0,1)
	G.cam.fov = lerpf(G.cam.fov,38.0+wide*4.5,k)
	G.cam.global_position = _place(follow.x,6.6,follow.y-10.4)
	G.cam.look_at(_place(follow.x*0.5,0.49+maxf(0,ball.y-3.0)*0.32,follow.y+6.0))
	if talking>0:
		var frame := get_viewport_rect().size
		var scale_ui := minf(frame.x/1280,frame.y/720)
		var hud_bottom := board()*Vector2(0,192)
		speech.follow(G.cam,umpire.global_position+Vector3.UP*2.35*umpire.size,
			Rect2(hud_bottom+Vector2.RIGHT*14*scale_ui,Vector2(1252,500)*scale_ui),22.0)
	else:
		speech.hide()
	queue_redraw()

func _body(i: int,n,r: Node3D,dt: float) -> void:
	var pos: Vector2 = play.feet[i]
	var dir := 1.0 if i==0 else -1.0
	n.global_position = _place(pos.x,0,pos.y)
	var x := clampf((pos.x-play.ball.x)*0.065,-0.45,0.45)
	n.h = t._hd(Vector2(x,dir))
	n.sync()
	var k: float = 1.0-play.swing[i]/0.54 if play.swing[i]>0 else 0.0
	if play.state==Rally.TOSS and play.server==i:
		k = 0.45*play.age/0.58
	t.pose(n,r,k,play.side[i])
	if play.server==i and (play.state==Rally.TOSS or (play.state==Rally.LIVE and play.hits==1 and play.age<0.24)):
		var high := smoothstep(0.0,0.47,play.age) if play.state==Rally.TOSS else 1.0-smoothstep(0,0.24,play.age)
		n.hand_at = n.hand_at.lerp(Vector3(0.59,1.88,0.13),high)
		r.rotation = r.rotation.lerp(Vector3(0.25,0,-0.18),high)
	n.anim(play.speed[i]>0.05,dt,play.speed[i])

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func in_menu() -> bool:
	return paused or play.state==Rally.FINISHED

func _primary() -> String:
	if play.state==Rally.READY:
		return words[3] if play.server==0 else words[7]
	return words[0]

func touch_buttons() -> Array:
	if play.state in [Rally.POINT,Rally.GAME]:
		return [["II","pause","top"]]
	return [[_primary(),"interact","big"],[words[2],"punch",""],
		[words[1],"box_punch_other",""],["II","pause","top"]]

func _action(cmd: int) -> void:
	if cmd==3:
		if play.state==Rally.FINISHED:
			close()
			return
		paused = not paused
		focus = 0
		Touch.refresh_activity()
	elif in_menu():
		if cmd==1:
			close()
			return
		if paused:
			paused = false
			Touch.refresh_activity()
		elif play.age>0.38: _start(1-play.server)
	else:
		play.press(cmd,_move_input())
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if not e.pressed: return
		# TouchScreenButton dispatches the same actions as the pad. A thumb
		# landing on the floating stick must never start a serve or a swing.
		if e is InputEventScreenTouch and (e.canceled or not in_menu()): return
		var at := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT and not in_menu(): _action(Rally.DRIVE)
			return
		for cmd in buttons:
			if buttons[cmd].has_point(at):
				_action(cmd)
				return
		if in_menu(): return
		_action(Rally.NORMAL)
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		_action(3)
	elif in_menu():
		if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			_action(focus)
		elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right") or e.is_action_pressed("m_up") or e.is_action_pressed("m_down"):
			focus = 1-focus
			queue_redraw()
	elif e.is_action_pressed("interact"):
		_action(Rally.NORMAL)
	elif e.is_action_pressed("box_punch_other"):
		_action(Rally.DRIVE)
	elif e.is_action_pressed("punch") or (e is InputEventKey and e.is_action_pressed("handbrake")):
		_action(Rally.LOB)

func _project(p: Vector3) -> Vector2:
	return board().affine_inverse()*get_global_transform().affine_inverse()*G.cam.unproject_position(_place(p.x,p.y,p.z))

func _court_marks() -> void:
	var b := play.ball
	if play.state!=Rally.LIVE: return
	var radius := clampf(129.0/(b.z-follow.y+10.4),4.0,20.0)
	var pt := _project(b)
	var can := play.receiver==0 and play.reachable(0.55)
	var col := LEMON if can else Color("fff7a4")
	var trail := _project(b-play.velocity*0.065)
	if pt.distance_to(trail)>radius:
		draw_line(trail,pt.move_toward(trail,radius*0.72),Color(col,0.58),radius*0.56,true)
	if can:
		draw_arc(pt,radius+8,0,TAU,32,LEMON,3.0,true)

func _button(cmd: int,caption: String,r: Rect2,lit: bool) -> void:
	buttons[cmd] = r
	_box(Rect2(r.position+Vector2(0,4),r.size),Color("0b231fa0"),16)
	_box(r,LEMON if lit else DEEP,16,DEEP if lit else PAPER,2)
	_pen(caption,r.grow(-9),25,DEEP if lit else PAPER)

func _result() -> void:
	var card := Rect2(355,202,570,340)
	_box(card,DEEP,22,PAPER,3)
	_pen(words[5+play.winner],Rect2(377,217,526,58),45,LEMON)
	_pen("%d  –  %d" % play.games,Rect2(389,275,502,60),52,PAPER)
	var prizes := PackedStringArray()
	if receipt.money>0: prizes.append("+%d €" % receipt.money)
	if receipt.pc>0: prizes.append("+%d %s" % [receipt.pc,labels[3]])
	if receipt.friendship>0: prizes.append("%s +%d" % [labels[2],receipt.friendship])
	if receipt.trained>0: prizes.append("%s +%d" % [Loc.t("body_stamina"),receipt.trained])
	_label("   ·   ".join(prizes),Rect2(375,343,530,43),23,PAPER)
	var progress := ""
	if receipt.kit>=0:
		progress = labels[5] % Loc.t("c_values")[15][receipt.kit]
	elif receipt.wins<t.KIT_WINS:
		progress = labels[4] % [receipt.wins,t.KIT_WINS]
	_label(progress,Rect2(375,391,530,40),22,LEMON)
	_button(0,Loc.t("jg_repetir"),Rect2(402,449,225,65),focus==0)
	_button(1,Loc.t("jg_salir"),Rect2(653,449,225,65),focus==1)

func _draw() -> void:
	if not visible or play==null or size.x<=0: return
	draw_set_transform_matrix(board())
	buttons.clear()
	_court_marks()
	_box(Rect2(24,22,332,91),DEEP,12,PAPER,2)
	for i in 2:
		var y := 25+43*i
		if play.server==i:
			draw_circle(Vector2(43,y+21),7,LEMON,true,-1,true)
		_label(Loc.t("jg_tu") if i==0 else opponent.shown_name(),Rect2(59,y,191,40),21,PAPER,true)
		for j in 2:
			var dot := Vector2(263+18*j,y+21)
			draw_circle(dot,6,LEMON if j<play.games[i] else Color("467269"),true,-1,true)
		_box(Rect2(297,y+2,53,38),LEMON if i==0 else PAPER,8)
		_pen(play.points(i),Rect2(299,y+2,49,38),27,DEEP)
	draw_line(Vector2(38,67),Vector2(248,67),GRASS,1.5)
	if in_menu():
		draw_rect(board().affine_inverse()*Rect2(Vector2.ZERO,size),Color("0c262354"))
		if not paused:
			_result()
			return
		_box(Rect2(385,245,510,222),DEEP,20,PAPER,3)
		_pen(words[4],Rect2(410,264,460,79),49,LEMON)
		_button(0,words[7],Rect2(420,369,207,67),focus==0)
		_button(1,Loc.t("jg_salir"),Rect2(653,369,207,67),focus==1)
		return
	if not Touch.on:
		buttons[3] = Rect2(1188,14,76,76)
		draw_circle(Vector2(1226,52),29,DEEP,true,-1,true)
		for x in [1216,1230]: draw_rect(Rect2(x,40,7,24),PAPER)
	if play.state==Rally.GAME:
		_box(Rect2(437,22,406,93),DEEP,16)
		_pen(labels[play.winner],Rect2(451,26,378,43),31,LEMON)
		_pen("%d  –  %d" % play.games,Rect2(461,67,358,43),31,PAPER)
		return
	if play.state==Rally.POINT:
		_box(Rect2(437,22,406,85),DEEP,16)
		_pen(words[8+play.winner],Rect2(451,26,378,43),31,LEMON)
		_label(words[{"net":10,"out":11,"double":12}[play.fault]],Rect2(461,68,358,31),21,PAPER)
		return
	if play.state==Rally.READY:
		_box(Rect2(380,24,560,54),DEEP,19)
		_label(words[13],Rect2(395,25,530,51),21,PAPER)
		if play.games==[0,0] and play.score==[0,0]:
			_box(Rect2(957,24,222,54),DEEP,19)
			_pen(labels[6],Rect2(965,28,206,47),23,LEMON)
	if Touch.on or play.state!=Rally.READY: return
	var captions := ["interact","box_punch_other","punch" if Controls.pad else "handbrake"]
	for i in 3:
		var title: String = _primary() if i==0 else words[i]
		var lit := i==0
		var r := Rect2(367+184*i,641,178,56)
		buttons[i] = r
		_box(r,LEMON if lit else DEEP,14,PAPER,2)
		var path := Controls.icon(captions[i])
		if path!="":
			if not icons.has(path): icons[path] = load(path)
			var tex: Texture2D = icons[path]
			var w := minf(66,tex.get_width()*34.0/tex.get_height())
			var h := tex.get_height()*w/tex.get_width()
			draw_texture_rect(tex,Rect2(r.position+Vector2(12,28-h/2),Vector2(w,h)),false)
			_pen(title,Rect2(r.position+Vector2(16+w,0),Vector2(151-w,56)),24,DEEP if lit else PAPER)
		else:
			_pen(Controls.glyph(captions[i])+"  "+title,r.grow(-8),22,DEEP if lit else PAPER)
