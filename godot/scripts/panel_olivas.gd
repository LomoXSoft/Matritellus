extends "res://scripts/muebles_papel.gd"
const Stage = preload("res://scripts/olivar_escena.gd")
const Sim = preload("res://scripts/cuadrilla_olivas.gd")
const BARK := Color("472e22")
const LEAF := Color("355736")
const LIGHT := Color("faf2d9")
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var page := ""
var back := ""
var tab := 0
var cursor := 0
var hits := {}
var world
var screen
var room
var m
var elapsed := 0.0
var hour := 7.5
var line := 0
var level := 0
var round_n := 0
var route := []
var order := []
var direction := ""
var z := 10.0
var side := 0.0
var steer := 0.0
var speed := 0.0
var held := -1
var touch_id := -1
var look_id := -1
var steer_held := 0
var brake := 0.0
var tip := ""
var instruction := ""
var tip_time := 0.0
var next_talk := 0.0
var chatter := []
var arguments_left := []
var replies := []
var tug_lines := []
var start_argument := true
var supply_reminder := 0.0
var text_lines := []
var meal_hits := 0
var sent := 0
var selected := 0
var marker := 0.0
var flash := 0.0
var strike_good := false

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

func open(id: String) -> void:
	before = G.phase
	G.phase = "olivas"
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
	level = 0
	tab = 0
	m = null
	_page(id)

func close() -> void:
	if not visible: return
	if is_instance_valid(screen):
		screen.hide()
		screen.queue_free()
	screen = null
	world = null
	room = null
	G.phase = before
	G._hold_world(false)
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.28
	Input.mouse_mode = old_mouse
	hide()
	Touch.refresh_activity()
	hits.clear()
	m = null

func _page(id: String) -> void:
	page = id
	_capture()
	look_id = -1
	elapsed = 0
	cursor = 5 if id=="book" else 0
	line = 0
	held = -1
	touch_id = -1
	steer_held = 0
	hits.clear()
	tip_time = 0
	tip = ""
	instruction = ""
	replies.clear()
	if id=="unload":
		say(_daily_line(Loc.t("ol_gear_gripes")),4.0)
	elif id=="dump":
		say(_daily_line(Loc.t("ol_tip_gripes")[m.s.part]),3.5)
	elif id=="pull" and m.trees%2==1:
		if tug_lines.is_empty():
			tug_lines = Loc.t("ol_tugs").duplicate()
			tug_lines.shuffle()
		say(tug_lines.pop_back())
	if m!=null:
		m.cancel()
		m.drops.clear()
		m.message_t = 0
	if room!=null and id!="pause":
		room.show_page(id)
		room.load_trailer(m.s,id)
		if id in ["harvest","pull"]: room.orchard(0,m,id=="pull")
	queue_redraw()

func enter(state: Dictionary) -> void:
	m = Sim.new()
	m.setup(state)
	level = int(m.s.level)
	screen = SubViewportContainer.new()
	G.hud.root.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.stretch = true
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world = SubViewport.new()
	world.own_world_3d = true
	world.audio_listener_enable_3d = true
	world.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world.msaa_3d = Viewport.MSAA_DISABLED if Settings.lean() else Viewport.MSAA_2X
	screen.add_child(world)
	move_to_front()
	room = Stage.new()
	world.add_child(room)
	room.build(G,level)
	chatter = range(Loc.t("ol_barks").size())
	chatter.shuffle()
	tug_lines.clear()
	route = [0,2,1,0] if not q.done() else [1,2,0,1]
	if q.done(): route.shuffle()
	round_n = 0
	brake = 0
	hour = 7.5
	if m.s.route:
		_choose_role()
	else:
		_page("drive")
		_fork()

func _fork() -> void:
	z = 12
	side = 0
	steer = 0
	speed = 0.0
	_directions(m.s.mistakes>=2)
	order = [0,1,2]
	order.shuffle()
	room.fork(order)
	room.drive(z,side,0,m.s.mistakes>=2)

func _directions(detail: bool) -> void:
	direction = "maruja/"+Loc.t("ol_plain" if detail else "ol_directions")[route[round_n]]

func _drive(dt: float) -> void:
	if brake>0:
		brake -= dt
		return
	if round_n>=route.size():
		hour = 8.25
		_page("unload")
		return
	var dx := Input.get_axis("left","right")
	if absf(dx)<0.1: dx = float(steer_held)
	var auto: bool = m.s.mistakes>=2
	var correct: int = order.find(route[round_n])-1
	if auto:
		dx = clampf((correct*2.7-side)*1.5,-1,1)
	var gas: bool = held==1 or Input.is_action_pressed("forward") or Input.is_action_pressed("accel") or auto or steer_held!=0
	speed = move_toward(speed,2.25 if gas else 0.0,dt*(1.4 if gas else 2.8))
	if Input.is_action_pressed("back") or Input.is_action_pressed("brake"): speed = 0
	steer = lerpf(steer,dx*0.28,dt*5)
	side = clampf(side+dx*dt*2.65,-3.2,3.2)
	z -= speed*dt
	if z<-17: steer = (side/3.2)*(-z-17)*0.128
	room.drive(z,side+steer*maxf(0,-z-17),steer,auto)
	if z<=-23:
		var turn := 0 if absf(side)<1.07 else (1 if side>0 else -1)
		if turn!=correct:
			m.s.mistakes+=1
			say(Loc.t("ol_wrong")[mini(1,m.s.mistakes-1)],3.3)
			z = -6
			side = 0
			speed = 0
			_directions(true)
			brake = 1.65
		else:
			round_n+=1
			hour = 7.5+round_n*0.185
			if round_n<4: _fork()

func say(t: String,seconds := 3.2) -> void:
	tip = t
	instruction = ""
	tip_time = seconds

func _instruct(t: String,seconds: float) -> void:
	instruction = t
	tip = ""
	tip_time = seconds

func spoken_line() -> String:
	if page in ["break","lunch","mill"]:
		return text_lines[line] if elapsed>=0 else ""
	if tip_time>0: return tip
	return direction if page=="drive" else ""

func _daily_line(lines: Array) -> String:
	var day := int(G.stats.get("ol_historial",{}).get("days",0))
	return lines[day%lines.size()]

func _choose_role() -> void:
	hour = Sim.START[m.s.part]
	room.daylight(hour)
	_page("role")
	selected = m.s.role
	cursor = selected
	for x in room.gear: x.hide()

func _start_role() -> void:
	m.start(selected)
	_page("harvest")
	arguments_left = Loc.t("ol_rows")[m.s.part].duplicate()
	arguments_left.shuffle()
	start_argument = true
	supply_reminder = 0
	next_talk = 5
	_instruct(Loc.t("ol_methods")[m.s.role],4.7)

func _new_tree() -> void:
	m.new_tree()
	_page("harvest")
	for f in room.falls: f[0].hide()

func _advance_tree() -> void:
	if m.remaining>5: return
	m.complete_tree()
	if m.trees>=8 or m.clock<=0:
		_end_row()
		return
	if m.s.part==2 and (m.trees==7 or m.clock<24):
		_page("extra")
	else: _page("pull")

func _end_row() -> void:
	m.unload()
	hour = Sim.END[m.s.part]
	_page("dump")

func _after_dump() -> void:
	if m.s.part==2:
		_page("return")
		room.fork([2,0,1])
		hour = 18.5
	elif m.s.part==0:
		_page("break")
		text_lines = Loc.t("ol_break") if not q.done() else Loc.t("ol_break2" if (int(G.stats.get("ol_historial",{}).get("days",0))%2)==0 else "ol_break3")
	else:
		_page("cook")
		meal_hits = 0
		sent = 0
		flash = 0
		m.s.meal = int(G.stats.get("ol_historial",{}).get("days",0))%5

func _after_meal() -> void:
	m.s.part += 1
	m.s.route = true
	G.set_time(Sim.START[m.s.part])
	q.checkpoint(m.s)
	_choose_role()

func _mill() -> void:
	_page("mill")
	hour = 19.75
	text_lines = Loc.t("ol_end") if not q.done() else Loc.t("ol_again_end")
	room.fruit_bin.hide()

func _dialog_next() -> void:
	if page=="mill" and not q.done() and line==text_lines.size()-1 and elapsed<0: return
	if line<text_lines.size()-1:
		line += 1
		elapsed = 0
		if page=="mill" and not q.done() and line==text_lines.size()-1: elapsed = -0.85
	elif page=="mill":
		_page("bill")
		room.show_page("mill")
	else: _after_meal()

func _warn_once() -> void:
	if tip_time>0 or m.remaining<=5: return
	if not replies.is_empty():
		_reply()
		return
	next_talk = randf_range(8,13)
	# Keep supply warnings useful without silencing the crew for a whole stretch.
	if supply_reminder<=0:
		var i: int = m.need()
		if m.reserves[i]<24:
			var r: int = m.role[Sim.TEAM[i]]
			say(Sim.TEAM[i]+"/"+Loc.t("ol_wants")[r])
			supply_reminder = 26
			return
	if start_argument and m.remaining>35 and not arguments_left.is_empty():
		replies = arguments_left.pop_back().duplicate()
		start_argument = false
		_reply()
		return
	start_argument = true
	if m.gust and randf()<0.45:
		say(Loc.t("ol_windtalk").pick_random())
	elif level==2 and randf()<0.4:
		say(Loc.t("ol_rain").pick_random())
	else:
		if chatter.is_empty():
			chatter = range(Loc.t("ol_barks").size())
			chatter.shuffle()
		say(Loc.t("ol_barks")[chatter.pop_front()])

func _reply() -> void:
	var words: String = replies.pop_front()
	var duration := clampf(1.05+words.length()*0.039,2.1,3.55)
	say(words,duration)
	next_talk = randf_range(8,12) if replies.is_empty() else duration+0.12

func tick(dt: float) -> void:
	if not visible or page=="pause": return
	elapsed += dt
	if room==null: return
	var interrupted: bool = page=="harvest" and m.message_t>0 and m.message!="critical"
	if not interrupted: tip_time -= dt
	match page:
		"drive": _drive(dt)
		"harvest":
			_walk(dt)
			m.work(dt)
			hour = m.hour()
			supply_reminder -= dt
			if not interrupted:
				next_talk -= dt
				if next_talk<=0: _warn_once()
			if m.clock<=0 and m.remaining<=5: _advance_tree()
			elif m.remaining<=5 and m.remaining>0 and tip_time<=0 and instruction!=Loc.t("ol_finish_tip"):
				_instruct(Loc.t("ol_finish_tip"),2)
		"pull":
			m.pull(dt,false)
			if minf(m.pulling,m.partner)>=1:
				_new_tree()
		"cook":
			marker = 0.5+sin(elapsed*3.1+sent)*0.5
			flash = maxf(0,flash-dt)
		"dump":
			if elapsed>3.5: _after_dump()
		"return":
			room.drive(9-elapsed*4.5,-0.5,0,false)
			if elapsed>5.5: _mill()
		"break","lunch","mill":
			if elapsed>5.8: _dialog_next()
	if page=="harvest" and not m.drops.is_empty():
		var human: bool = m.drops.any(func(f):return f[4]==0)
		Sfx.noise(0.13 if human else 0.06,-27.0 if human else -36.0)
	room.tick(dt,self)
	room.speak(spoken_line(),page)
	queue_redraw()

func _name(i: int) -> String:
	return Loc.t("ol_you") if i==0 else G.named[Sim.TEAM[i]].shown_name().get_slice(" (",0)

func _release() -> void:
	if m!=null:
		if page=="harvest": m.release()
		else: m.held = false
	held = -1
	touch_id = -1
	steer_held = 0

func pause_game() -> void:
	if m!=null: m.cancel()
	look_id = -1
	_release()
	if page=="pause":
		page = back
		cursor = 0
	elif page=="records": _page("book")
	elif room==null: close()
	else:
		back = page
		page = "pause"
		cursor = 0
	_capture()
	if room!=null: room.sound.pause(page=="pause")
	hits.clear()
	queue_redraw()

func act(cmd: int) -> void:
	if cmd==-1:
		pause_game()
		return
	match page:
		"shop":
			if cmd==0 and G.money>=q.PRICE: q.buy()
			else: close()
		"book":
			if cmd==3: _page("records")
			elif cmd==4: close()
			elif cmd==5: q.depart(level)
			elif q.done() and not G.stats.has("ol_turno"):
				level = cmd
				cursor = 5
		"records":
			if cmd==0: tab = 1-tab
			else: _page("book")
		"pause":
			if cmd==0: pause_game()
			else: q.suspend_day()
		"drive":
			if cmd==3:
				if round_n<route.size(): _directions(true)
			else:
				steer_held = cmd-1
				held = cmd
		"unload":
			line += 1
			if line>=6:
				m.s.route = true
				G.set_time(8.5)
				q.checkpoint(m.s)
				_choose_role()
		"role":
			if cmd==4: _start_role()
			else:
				selected = cmd
				cursor = 4
		"harvest":
			match cmd:
				0:
					held = 0
					m.press()
				3: _advance_tree()
				4:
					if m.s.role==3 and m.cooldown[0]<=0:
						m.supply(m.need())
						m.cooldown[0] = 0.85
				5:
					if m.lost>0:
						m.carried += m.lost
						m.clock = maxf(0,m.clock-1.6)
						m.lost = 0
						m.warn("gather")
		"pull":
			m.held = true
			held = 0
			m.pull(0,true)
			Sfx.noise(0.08,-30.0)
		"extra":
			if cmd==0: _page("pull")
			else: _end_row()
		"break","lunch","mill": _dialog_next()
		"cook":
			if flash>0: return
			strike_good = absf(marker-0.5)<0.165
			if strike_good: meal_hits += 1
			flash = 0.45
			sent += 1
			if sent>=6:
				m.s.bonus = meal_hits*4-12
				_page("lunch")
				text_lines = Loc.t("ol_cooked" if meal_hits>=3 else "ol_burned")
		"dump": _after_dump()
		"return": _mill()
		"bill": q.finish(m.s,m.pay(),m.kg())
	queue_redraw()

func _point(e) -> Vector2:
	return board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)

# The 3D view fills the window, while the paper HUD is letterboxed.
func _on_paper(px: Vector2) -> Vector2:
	return board().affine_inverse()*(px*size/Vector2(world.size))

func _capture() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if page in ["harvest","pull"] and not Touch.on else Input.MOUSE_MODE_VISIBLE

func _walk(dt: float) -> void:
	var stick := Controls.look_stick_dev(Controls.active_pad())
	var walk := Input.get_vector("left","right","forward","back",0.24)
	var dx := stick.x+walk.x+Input.get_axis("cam_left","cam_right")
	m.turn(clampf(dx,-1,1)*dt*1.94,clampf(stick.y+walk.y,-1,1)*dt*3.35)
	room.sight(m)

func _drag(relative: Vector2) -> void:
	var motion := relative/board().x.x
	m.turn(motion.x*0.00235,motion.y*0.0048)
	room.sight(m)

# Direct touch can start a stroke at the fruit. The second finger is free for the trigger.
func _aim(p: Vector2) -> bool:
	var best := 59.0
	var found := -1
	for k in 20:
		if m.fruit[k]<=0 or absf(angle_difference(m.angle,m.reach(k)))>0.85: continue
		var d: float = _on_paper(room.project(k)).distance_to(p)
		if d<best:
			best = d
			found = k
	if found<0 or m.stumble>0 or m.latch>=0: return false
	var pos: Vector3 = room.bunches[found][0].position-room.row[m.trees].position
	m.turn(angle_difference(m.angle,atan2(pos.x,pos.z))/(0.78 if level==2 else 1.0),m.height-pos.y)
	room.sight(m)
	return m.aim==found

func _field_input(e: InputEvent) -> void:
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventMouseMotion:
		if page=="harvest" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: _drag(e.relative)
		return
	if e is InputEventScreenDrag:
		if page=="harvest" and e.index==look_id: _drag(e.relative)
		return
	if e is InputEventScreenTouch:
		if not e.pressed or e.canceled:
			if e.index==look_id: look_id = -1
			if e.index==touch_id:
				if e.canceled: m.cancel()
				_release()
			return
		var p := _point(e)
		for cmd in hits:
			if hits[cmd].has_point(p):
				if cmd==0: touch_id = e.index
				act(cmd)
				return
		if page=="harvest" and look_id<0:
			look_id = e.index
			if touch_id<0 and _aim(p):
				touch_id = e.index
				act(0)
		return
	if e is InputEventJoypadMotion:
		if e.axis==JOY_AXIS_TRIGGER_RIGHT:
			if e.axis_value>0.54 and held<0: act(0)
			elif e.axis_value<0.24 and held==0: _release()
		return
	if (e.is_action_pressed("horn") or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT)) and page=="harvest":
		act(3 if m.remaining<=5 else 4)
	elif e.is_action_pressed("run") and page=="harvest": act(5)
	elif e.is_action_pressed("punch") or e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		act(0)
	elif e.is_action_released("punch") or e.is_action_released("interact") or e.is_action_released("m_accept"):
		_release()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") or e.is_action_pressed("m_back"):
		pause_game()
		return
	if page in ["harvest","pull"]:
		_field_input(e)
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION or (e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT): return
		var finger: int = e.index if e is InputEventScreenTouch else 0
		if not e.pressed or (e is InputEventScreenTouch and e.canceled):
			if finger==touch_id: _release()
			return
		var p := _point(e)
		for cmd in hits:
			if hits[cmd].has_point(p):
				touch_id = finger
				act(cmd)
				return
		return
	if page=="drive" and held in [0,2] and e is InputEventScreenDrag and e.index==touch_id:
		var p := _point(e)
		steer_held = -1 if p.x<497 else (1 if p.x>793 else 0)
		return
	if e.is_action_released("interact") or e.is_action_released("m_accept"):
		_release()
		return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if page=="drive": act(1)
		elif hits.has(cursor): act(cursor)
		else:
			for k in hits:
				if k>=0:
					act(k)
					break
		return
	if page=="drive":
		if e.is_action_pressed("m_down") or e.is_action_pressed("horn"): act(3)
		return
	for i in 4:
		if e.is_action_pressed(["m_left","m_right","m_up","m_down"][i]):
			var available := hits.keys().filter(func(k): return k>=0)
			if available.size()>0:
				cursor = available[posmod(available.find(cursor)+(-1 if i in [0,2] else 1),available.size())]
			queue_redraw()
			return

func button(i: int,t: String,r: Rect2,lit := false) -> void:
	hits[i] = r
	if page in ["drive","unload","cook","break","lunch","mill","return","dump"]:
		var marked := lit or (page!="drive" and i==cursor)
		_paint(r,HONEY if marked else PINE)
		_label(t,r.grow(-13),25,PINE if marked else LIGHT)
		return
	_box(r,GOLD if lit or (i==cursor and page not in ["drive","harvest"]) else PAPER,11,BARK,3)
	_label(t,r.grow(-8),25,BARK)

func _sheet_title(title: String) -> void:
	draw_rect(Rect2(-1600,-1200,4600,3200),Color(0.11,0.07,0.04,0.59))
	_sheet(Rect2(113,49,1054,621))
	_pen(title,Rect2(165,68,950,79),57,LEAF)
	_rule(175,153,930)

func _next_button() -> void:
	button(0,Loc.t("ol_next"),Rect2(955,593,236,76))

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	if room!=null and level==2 and page not in ["bill","mill","pause","break","lunch","cook"]:
		for i in 121:
			var p := Vector2(fposmod(i*113-elapsed*226,1280),fposmod(i*77+elapsed*718,720))
			draw_line(p,p+Vector2(-6,18),Color(0.83,0.91,1,0.48),1.5)
	match page:
		"shop":
			_sheet_title("El Hato")
			_pen(Loc.t("ol_hato"),Rect2(201,193,880,76),49,RED)
			_label(Loc.t("ol_kit"),Rect2(172,287,930,62),27,INK)
			_label(Loc.t("ol_auto"),Rect2(172,347,930,65),27,LEAF)
			_pen("%d €   /   %d €"%[G.money,q.PRICE],Rect2(290,427,700,71),43,BARK)
			if G.money>=q.PRICE: button(0,Loc.t("ol_buy")%q.PRICE,Rect2(203,543,435,71))
			else: _label(Loc.t("ol_short"),Rect2(189,544,441,69),28,RED)
			button(1,Loc.t("ol_later"),Rect2(670,543,398,71))
		"book":
			_sheet_title(Loc.t("ol_game"))
			var saved: bool = G.stats.has("ol_turno")
			_label(Loc.t("ol_checkpoint" if saved else "ol_booking"),Rect2(152,165,972,51),28,INK)
			for i in 3:
				var active: bool = i==(G.stats.ol_turno.level if saved else level)
				var area := Rect2(161,234+i*84,955,73)
				if q.done() and not saved: hits[i] = area
				_box(area,GOLD if active else SAND,12,RED if i==cursor and hits.has(i) else SHADE,2)
				_label(Loc.t("ol_levels")[i],Rect2(179,area.position.y,193,73),28,INK,true)
				_label(Loc.t("ol_weather")[i],Rect2(375,area.position.y,559,73),24,INK)
				_label(["×1","×1,25","×1,50"][i],Rect2(950,area.position.y,128,73),25,LEAF)
			_label(Loc.t("ol_first" if not q.done() else "ol_any"),Rect2(180,487,910,45),23,MUTED)
			button(5,Loc.t("ol_resume" if saved else "ol_go"),Rect2(168,547,385,75),true)
			button(3,Loc.t("ol_records"),Rect2(577,547,286,75))
			button(4,Loc.t("ol_later"),Rect2(883,547,222,75))
		"records": _records()
		"pause":
			_sheet_title(Loc.t("ol_pause"))
			_label(Loc.t("ol_checkpoint"),Rect2(195,245,890,69),30,INK)
			button(0,Loc.t("ol_next"),Rect2(305,378,670,77))
			button(1,Loc.t("ol_leave"),Rect2(305,481,670,77))
		"drive":
			_paint(Rect2(20,19,126,56))
			_pen("%d / 4"%(mini(4,round_n+1)),Rect2(25,21,116,48),32,HONEY)
			button(0,"◀",Rect2(43,578,138,101),steer_held<0)
			button(2,"▶",Rect2(196,578,138,101),steer_held>0)
			button(3,Loc.t("ol_which"),Rect2(453,612,354,65))
			button(1,Loc.t("ol_drive"),Rect2(935,578,280,101),held==1)
		"unload":
			_tile(Loc.t("ol_unload"),"%d / 6"%(line+1))
			button(0,Loc.t("ol_tools")[line],Rect2(337,584,606,88))
		"role": _roles()
		"harvest","pull": _field()
		"extra":
			_sheet_title(Loc.t("ol_extra"))
			_label(Loc.t("ol_night"),Rect2(194,263,896,70),32,INK)
			button(0,Loc.t("ol_yes"),Rect2(203,439,421,79))
			button(1,Loc.t("ol_pack"),Rect2(659,439,421,79))
		"dump","return":
			_tile(Loc.t("ol_"+page),"%d kg"%m.kg())
			_next_button()
		"break","lunch","mill":
			if elapsed>=0: _next_button()
		"cook":
			_tile(Loc.t("ol_food")[m.s.meal],"%d / 6"%(sent+1))
			_paint(Rect2(162,462,956,216))
			_label(Loc.t("ol_cook_hint"),Rect2(193,476,895,43),25,LIGHT)
			_box(Rect2(216,534,848,39),Color("596b53"),8)
			_box(Rect2(500,534,280,39),MINT,8)
			_box(Rect2(208+848*marker,524,16,59),GOLD if flash<=0 else (OLIVE if strike_good else RED),6,INK,2)
			button(0,Loc.t("ol_steps")[m.s.meal*3+sent/2],Rect2(418,593,444,66))
		"bill": _bill()
	if page=="drive" and round_n==0 and elapsed<1.6:
		_box(Rect2(382,479,516,68),LIGHT,10)
		_label(Loc.t("ol_tomorrow"),Rect2(396,485,486,55),25,LEAF)
	if room!=null and page not in ["pause","bill"]:
		hits[-1] = Rect2(1197,19,66,62)
		_paint(hits[-1])
		if not Touch.on and page in ["harvest","pull"]:
			_label(Controls.pad_label("start") if Controls.pad else "Esc",Rect2(1202,22,50,54),17,LIGHT)
		else:
			for x in [1219,1232]: draw_rect(Rect2(x,39,5,21),LIGHT)
	elif page not in ["pause","bill"]: button(-1,"II" if room!=null else "×",Rect2(1197,19,66,62))

func _tile(title: String,info: String) -> void:
	_paint(Rect2(220,19,836,80))
	_sprig(Vector2(267,61))
	_pen(title,Rect2(317,22,510,66),40,LIGHT)
	_label(info,Rect2(842,24,176,63),26,HONEY)

const PINE := Color("142c24ef")
const HONEY := Color("ffcd60")
const MINT := Color("aede7d")
const SIGHT := Vector2(640,360)

# Slightly ragged edges like the painted lettering on the trailer.
func _paint(r: Rect2,c := PINE) -> void:
	var w := r.size.x
	var h := r.size.y
	var edge := PackedVector2Array([Vector2(4,3),Vector2(w*0.42,0),Vector2(w-2,2),Vector2(w-8,h*0.28),Vector2(w,h*0.22),Vector2(w-9,h*0.85),Vector2(w-5,h-2),Vector2(w*0.6,h-3),Vector2(0,h),Vector2(4,h*0.6),Vector2(0,h*0.66)])
	draw_colored_polygon(Transform2D(0,r.position)*edge,c)

func _sprig(p: Vector2) -> void:
	draw_line(p+Vector2(-13,15),p+Vector2(14,-19),LIGHT,2.4,true)
	for j in 3:
		var a := p+Vector2(3,-9)
		var d: Vector2 = [Vector2(-13,-21),Vector2(29,2),Vector2(20,-19)][j]
		var n := d.orthogonal()*0.22
		draw_colored_polygon(PackedVector2Array([a,a+d*0.47+n,a+d,a+d*0.55-n]),MINT if j!=1 else Color("83ac62"))
	for j in 2:
		var center := p+Vector2(-12+19*j,6+j*8)
		draw_circle(center,10,HONEY if j==0 else LIGHT,true,-1,true)
		draw_circle(center+Vector2(-2,-3),3,PINE,true,-1,true)

func _badge(p: Vector2,i: int) -> void:
	draw_circle(p,32,Color("193127"),true,-1,true)
	draw_arc(p,30,-1.7,4.35,40,HONEY,1.8,true)
	var a := p+Vector2(-13,16)
	var b := p+Vector2(13,-15)
	draw_line(a,b,LIGHT if i!=3 else HONEY,4 if i!=2 else 3,true)
	match i:
		0:
			_box(Rect2(a-Vector2(5,9),Vector2(16,14)),Color("fe8638"),3)
			draw_polyline(PackedVector2Array([b,b+Vector2(6,5),b+Vector2(1,11)]),LIGHT,3,true)
		1:
			draw_line(b-Vector2(14,3),b+Vector2(3,17),Color("fe8638"),5,true)
			for j in 5:
				var v := b+Vector2(-14+j*4,3+j*3.5)
				draw_line(v,v+Vector2(8,-10),LIGHT,2,true)
		2:
			draw_line(a,a+Vector2(8,-10),HONEY,5,true)
			for j in 2: draw_arc(b-Vector2(11,-1),17+j*6,0.2,1.06,9,MINT,2,true)
		3:
			draw_circle(p+Vector2(9,10),9,LIGHT,true,-1,true)
			draw_line(p+Vector2(10,4),p+Vector2(10,-2),LIGHT,5,true)

func _roles() -> void:
	_paint(Rect2(24,18,441,72))
	_pen(Loc.t("ol_choose"),Rect2(45,19,307,65),40,LIGHT,true)
	_label("%02d:%02d"%[int(hour),roundi((hour-int(hour))*60)],Rect2(359,22,82,60),22,HONEY)
	_paint(Rect2(-60,475,1400,300),Color("142c24f8"))
	for i in 4:
		var r := Rect2(45+i*300,429,292,94)
		hits[i] = r
		var on := i==selected
		_paint(r,HONEY if on else PINE)
		_badge(r.position+Vector2(47,45),i)
		_pen(Loc.t("ol_implements")[i],Rect2(r.position+Vector2(84,5),Vector2(188,50)),31,PINE if on else LIGHT)
		_label(Loc.t("ol_roles")[i].to_upper(),Rect2(r.position+Vector2(84,53),Vector2(188,27)),16,BARK if on else MINT)
		if i==cursor: draw_line(r.position+Vector2(6,91),r.end-Vector2(6,3),PAPER,4)
	_label(Loc.t("ol_desc")[selected],Rect2(68,550,838,45),26,LIGHT,true)
	_label(Loc.t("ol_methods")[selected],Rect2(68,604,855,39),23,MINT,true)
	_label(_aim_text(),Rect2(68,656,824,33),18,HONEY,true)
	hits[4] = Rect2(966,566,249,92)
	_paint(hits[4],HONEY if cursor==4 else LIGHT)
	_pen(Loc.t("ol_begin"),Rect2(975,569,221,77),39,PINE)

func _aim_text() -> String:
	if Touch.on: return Loc.t("ol_drag")
	return Loc.t("ol_controls")+"   "+("RS" if Controls.pad else "↔  ↕   /   "+Controls.movement_keys())

func _command(id: int,title: String,r: Rect2,lit := false) -> void:
	hits[id] = r
	_paint(r,HONEY if lit else PINE)
	var c := PINE if lit else LIGHT
	if Touch.on:
		_label(title,r.grow(-13),24,c)
		return
	var key := Controls.glyph("run" if id==5 else "horn")
	if id==0: key = Controls.pad_label("rt") if Controls.pad else Controls.glyph("interact")
	_box(Rect2(r.position.x+17,r.get_center().y-16,42,32),Color.TRANSPARENT,5,c,2)
	_label(key,Rect2(r.position.x+21,r.get_center().y-16,34,32),18,c)
	_label(title,Rect2(r.position+Vector2(65,0),r.size-Vector2(85,1)),22,c)

func _crosshair() -> void:
	var role: int = m.s.role
	var locked: bool = m.latch>=0 or m.aim>=0
	var forbidden: bool = role==3 and m.aim>=0 and m.aim%2==1
	var color := Color("ff9163") if forbidden else (HONEY if locked else PAPER)
	var radius := 17.0 if locked else 25.0
	for j in 4:
		var d := Vector2.RIGHT.rotated(j*PI/2)
		for thickness in [6,3]:
			draw_line(SIGHT+d*radius,SIGHT+d*(radius+11),PINE if thickness==6 else color,thickness,true)
	draw_circle(SIGHT,5,PINE,true,-1,true)
	draw_circle(SIGHT,3,color,true,-1,true)
	if m.impact>0:
		for j in 4:
			var d := Vector2.ONE.rotated(j*PI/2)
			draw_line(SIGHT+d*7,SIGHT+d*14,LIGHT,3,true)
	var cycle: bool = (m.power>0 if role==2 else m.rhythm>=0) and m.timing<1
	if cycle:
		var a := -1.32
		var arc := 2.64
		draw_arc(SIGHT,68,a,-a,52,PINE,16,true)
		draw_arc(SIGHT,68,a+Sim.GREEN_FROM*arc,a+Sim.GREEN_TO*arc,20,MINT,10,true)
		var d := Vector2.RIGHT.rotated(a+m.timing*arc)
		draw_line(SIGHT+56*d,SIGHT+80*d,LIGHT,4,true)
		_paint(Rect2(731,340,141,41),MINT if m.green() else PINE)
		_label(Loc.t("ol_beat")[role],Rect2(738,339,121,42),18,PINE if m.green() else LIGHT)
	if forbidden:
		_paint(Rect2(513,430,254,45))
		_label(Loc.t("ol_low"),Rect2(521,430,231,44),18,HONEY)
	if m.critical>0:
		_paint(Rect2(548,219,184,61),HONEY)
		_pen(Loc.t("ol_critical"),Rect2(549,219,171,56),32,PINE)

# Show the last few sprays, including off-screen fruit on the far side of the tree.
func _stragglers() -> void:
	if m.remaining>36: return
	var nearest := TAU
	var dir := Vector2.ZERO
	for k in 20:
		if m.fruit[k]<=0 or (m.s.role==3 and k%2!=0): continue
		var delta: float = angle_difference(m.angle,m.reach(k))
		var pt := _on_paper(room.project(k))
		if absf(delta)<1.07 and Rect2(70,98,1140,487).has_point(pt):
			if k!=m.aim:
				draw_arc(pt,40,0,TAU,32,PINE,5,true)
				draw_arc(pt,40,0,TAU,32,HONEY,2,true)
			nearest = -1
		elif absf(delta)<nearest:
			nearest = absf(delta)
			dir = Vector2.RIGHT*signf(delta)
			if nearest<0.7 and (pt.y<98 or pt.y>585): dir = Vector2.DOWN*signf(pt.y-SIGHT.y)
	if nearest>=0 and dir!=Vector2.ZERO:
		var pos := SIGHT+dir*(191 if dir.y!=0 else 491)
		draw_circle(pos,27,PINE,true,-1,true)
		_chevron(pos,dir,HONEY,12)

func _balance() -> void:
	_paint(Rect2(307,549,655,149))
	_label(Loc.t("ol_pull_hint"),Rect2(325,555,605,45),22,LIGHT)
	for i in 2:
		var y := 625+38*i
		_label(_name(i),Rect2(338,y-20,110,36),18,LIGHT,true)
		draw_line(Vector2(452,y),Vector2(916,y),Color("617664"),5)
		var pos := Vector2(452+464*(m.pulling if i==0 else m.partner),y)
		draw_line(Vector2(452,y),pos,MINT if i==0 else HONEY,5)
		draw_circle(pos,9,LIGHT,true,-1,true)
	_command(0,Loc.t("ol_pull"),Rect2(973,603,287,88),m.held)

func _field() -> void:
	var mins := int(hour*60)
	_paint(Rect2(13,15,304,108))
	_sprig(Vector2(50,47))
	_pen("%d kg"%m.kg(),Rect2(92,14,112,54),36,LIGHT)
	_label("%02d:%02d"%[mins/60,mins%60],Rect2(210,18,85,49),23,HONEY)
	_label(Loc.t("ol_tree")%[m.trees+(0 if page=="pull" else 1),100-m.remaining],Rect2(42,65,247,30),18,LIGHT)
	draw_rect(Rect2(34,101,250,5),Color("5d6951"))
	draw_rect(Rect2(34,101,(100-m.remaining)*2.5,5),MINT)
	if m.message_t>0 and m.message!="critical":
		_paint(Rect2(338,21,604,55))
		_label(Loc.t("ol_"+m.message),Rect2(356,21,567,53),21,LIGHT)
	elif tip_time>0 and instruction!="":
		_paint(Rect2(338,21,604,55))
		_label(instruction,Rect2(352,35,576,27),23,LIGHT)
	if page=="pull":
		_balance()
		return
	if level>0 and m.gust:
		_paint(Rect2(12,130,165,44))
		_label(("◀  " if m.wind<0 else "")+Loc.t("ol_wind")+("  ▶" if m.wind>=0 else ""),Rect2(24,130,138,41),19,HONEY)
	if m.s.role==3 or m.reserves[m.need()]<26:
		_paint(Rect2(983,15,201,138))
		for i in 4:
			var y := 29+i*29
			_label(_name(i),Rect2(1000,y,95,22),16,LIGHT,true)
			draw_rect(Rect2(1100,y+6,63,8),Color("465a52"))
			draw_rect(Rect2(1100,y+6,minf(63,m.reserves[i]*0.63),8),HONEY if m.reserves[i]<26 else MINT)
	_crosshair()
	_stragglers()
	_paint(Rect2(14,597,327,105))
	_badge(Vector2(64,649),m.s.role)
	_pen(Loc.t("ol_implements")[m.s.role],Rect2(105,599,213,49),30,LIGHT)
	for i in 2:
		var y := 657+i*17
		var f: float = m.energy[0] if i==0 else m.reserves[0]
		draw_rect(Rect2(112,y,191,8),Color("466253"))
		draw_rect(Rect2(112,y,minf(191,f*1.91),8),HONEY if f<25 else (MINT if i==0 else Color("75c6da")))
	if m.s.role==0:
		draw_arc(Vector2(64,649),37,2.4,2.4+4.6*m.heat/100,36,Color("ff6938") if m.heat>75 else HONEY,5,true)
	if m.lost>0: _command(5,Loc.t("ol_floor")%m.lost,Rect2(14,520,246,64))
	if m.remaining<=5: _command(3,Loc.t("ol_tree_next"),Rect2(444,611,389,80),true)
	else:
		if m.s.role==3: _command(4,Loc.t("ol_supply"),Rect2(993,508,264,75))
		if m.trees==0 and elapsed<8:
			_paint(Rect2(454,641,372,48))
			_label(_aim_text() if elapsed<4.5 else Loc.t("ol_bar_hint"),Rect2(468,641,337,47),19,LIGHT)
	_command(0,Loc.t("ol_actions")[m.s.role],Rect2(993,598,264,96),m.held)

func _records() -> void:
	_sheet_title(Loc.t("ol_records"))
	var rec: Dictionary = G.stats.get("ol_historial",{})
	if tab==0:
		for i in 3:
			_label(Loc.t("ol_levels")[i],Rect2(416+i*217,169,207,54),25,LEAF)
		for r in 5:
			var title: String = Loc.t("ol_roles")[r] if r<4 else Loc.t("ol_best")
			_label(title,Rect2(164,237+r*55,248,48),23,BARK,true)
			for i in 3:
				var key := str(i)+"_"+str(r) if r<4 else str(i)
				_label(("%d kg"%rec[key]) if rec.has(key) else "—",Rect2(413+i*217,240+r*55,210,48),24,INK)
		_label(Loc.t("ol_single"),Rect2(183,512,910,46),22,MUTED)
	else:
		for i in 10:
			var x := 166+(i/5)*494
			var y := 170+i%5*77
			var ok: bool = str(i) in G.stats.get("ol_logros",[])
			_label(("★ " if ok else "○ ")+Loc.t("ol_badges")[i],Rect2(x,y,443,37),24,LEAF if ok else BARK,true)
			_label(Loc.t("ol_goals")[i],Rect2(x,y+35,447,32),19,MUTED,true)
	button(0,Loc.t("ol_badge_title" if tab==0 else "ol_records"),Rect2(189,569,427,64))
	button(1,Loc.t("ol_back"),Rect2(667,569,422,64))

func _bill() -> void:
	_sheet_title(Loc.t("ol_bill"))
	for i in 7:
		var y := 175+i*47
		_label(Loc.t("ol_receipt")[i],Rect2(194,y,584,43),24,INK,true)
		var values := ["Cornicabra","%.1f kg"%(m.s.fruit*0.5),"%.1f kg"%(m.s.floor*0.5),"%.1f kg"%((m.s.fruit+m.s.floor)*0.5),"%.1f %%"%(18+int(m.s.seed)%42/10.0),str(m.s.trees),"%d €"%m.pay()]
		_label(values[i],Rect2(784,y,267,43),25,LEAF)
		_rule(197,y+46,880)
	_pen(Loc.t("ol_rating")[m.rating()],Rect2(212,516,841,54),36,RED)
	button(0,Loc.t("ol_home"),Rect2(357,585,566,63))
