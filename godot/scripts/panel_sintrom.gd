extends "res://scripts/muebles_papel.gd"
## The three stations use the same controls. No time passes while reading the instructions.
const NIGHT := Color("20192e")
const WINE := Color("8b2946")
const JADE := Color("17685e")
const CORAL := Color("eb6841")
const CASINGS := [Color("c13b42"),Color("e0972f"),Color("136e82"),Color("5a4379"),Color("2e7053")]
const MOVES := ["←","→","↑","↓"]
const BPM := 150.0
const Bar = preload("res://scripts/barra_sintrom.gd")
var q
var G
var before := ""
var old_mouse: int
var was_hud := false
var page := ""
var station := ""
var cursor := 0
var hits := {}
var mode := 0
var t := 0.0
var step := 0
var score := 0
var streak := 0
var flash := ""
var flash_end := 0.0
var limit := 0.0
var total := 0
var step_move := -1
var variant := 0
var variations := [0,0,0,0]
var grade := ""
var pressed := -1
var wanted := -1
var response_at := -10.0
var earned := 0
var held_stick := -1
var music := AudioStreamPlayer.new()
var last_beat := -10.0
var first := 0.0
var seq := []
var bar
var coats := []
var clients := []
var hint := false
var review := false
var rack_icons := {}
var snapshot_scene
var snapped := false

func setup(service) -> void:
	q = service
	G = q.G
	add_child(music)
	music.bus = &"Music"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	resized.connect(queue_redraw)
	Controls.device_changed.connect(queue_redraw)

func board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func open(id: String) -> void:
	q.release()
	before = G.phase
	G.phase = "sintrom"
	G.dragging = false
	G.hud.tally_pin("pause",false)
	was_hud = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.hud.set_prompt("")
	old_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	station = id
	mode = 0
	cursor = 1 if id in ["ropero","barra"] else 0
	hits.clear()
	move_to_front()
	show()
	page = "intro" if id in q.GAMES else id
	t = 0
	flash_end = 0
	if id=="resguardos":
		portraits = load("res://assets/agenda/piezas.png")
		coats = [2,0,3,1]
		step = 0
		clients.clear()
		flash = ""
	if id=="foto":
		snapped = false
		snapshot_scene = q.rooftop()
	queue_redraw()

func close() -> void:
	if not visible:
		return
	_stop_music()
	close_bar()
	if is_instance_valid(q.scene) and not q.scene.pair.is_empty():
		q.scene.end_dance()
	if is_instance_valid(snapshot_scene):
		snapshot_scene.queue_free()
	snapshot_scene = null
	q.release()
	G.phase = before
	G.hud.play_ui.visible = was_hud
	G._input_lock = 0.2
	Input.mouse_mode = old_mouse
	hide()
	portraits = null
	Touch.refresh_activity()
	hits.clear()

func pulse() -> float:
	return t*BPM/60.0

func rival_name() -> String:
	var other: String = ["felipe","paca","arturito"][mode]
	if q.PARTNERS[partner_index]==other: other = "asuncion"
	return Loc.t("n_"+other)

func rival() -> int:
	return [82,138,197][mode]

func _spacing() -> float:
	return [2.5,2.0,1.5][mode] if station=="baile" else 1.0

func start() -> void:
	page = "play"
	cursor = 0
	t = 0
	step = 0
	streak = 0
	score = 0
	flash = ""
	flash_end = 0
	hint = false
	hits.clear()
	match station:
		"baile":
			total = [10,14,18][mode]
			step_move = -1
			variant = 0
			variations.fill(0)
			grade = ""
			pressed = -1
			wanted = -1
			response_at = -10.0
			earned = 0
			held_stick = -1
			last_beat = -10
			first = 4.0
			seq.clear()
			for i in total:
				var move: int = i%2 if i<2 else (3 if i%5==4 else randi_range(0,2))
				if partner_index==0 and i>=2 and i%3==0:
					move = 2
				seq.append(move)
			q.scene.dance(q.PARTNERS[partner_index])
			_start_music()
		"barra":
			total = [5,7,9][mode]
			bar = Bar.new()
			q.scene.add_child(bar)
			bar.setup(self)
		"ropero":
			total = mode+3
			coats = [0,1,2,3,4]
			coats.shuffle()
			coats.resize(total)
			clients = coats.duplicate()
			clients.shuffle()
			clients.insert(randi_range(1,total),-1)
			total += 1
			review = true
			grade = ""
			limit = 0.0 if mode==0 else 6.0
	queue_redraw()

var partner_index := 0
var new_best := false

func close_bar() -> void:
	if not is_instance_valid(bar): return
	bar.stop()
	bar = null
	q.release()

func _flash(text: String) -> void:
	flash = text
	flash_end = t+0.76

func _finish() -> void:
	if page!="play":
		return
	# Bank the reward immediately, but let the last step and its verdict finish.
	page = "remate"
	cursor = 0
	hits.clear()
	var best: int = G.stats.get("sin_records",{}).get(station+str(mode),0)
	new_best = score>best
	q.complete(station,score,mode)
	queue_redraw()

func _next() -> void:
	step += 1
	if step>=total:
		_finish()
	elif station=="ropero":
		_serve_next()

# All three cues (ring, button and scoring) must open on the same frame.
func _window() -> float:
	return 0.59-mode*0.05+(0.12 if partner_index==2 else 0.0)

func _offset() -> float:
	return pulse()-(first+step*_spacing())

func _dance(key: int) -> void:
	if step>=total: return
	var offset := _offset()
	pressed = key
	wanted = seq[step]
	response_at = t
	earned = 0
	if offset < -0.8:
		# This was outside the chart's input interval. The arrow is still in play.
		grade = "wait"
		Sfx.beep(390,0.055,2,-17,-90)
		return
	last_beat = pulse()
	step_move = -1
	if key<0:
		grade = "miss"
	elif offset < -_window():
		grade = "early"
	elif offset > _window():
		grade = "late"
	elif key!=wanted:
		grade = "wrong"
	else:
		step_move = key
		var perfect := absf(offset)<0.24
		grade = "perfect" if perfect else "good"
		streak += 1
		earned = (10 if perfect else 6)+mini(streak-1,4)+(3 if key>=2 else 0)
		score += earned
		var family := maxi(1,key)
		variant = variations[family]%3
		variations[family] += 1
	if earned>0:
		Sfx.beep(784 if grade=="perfect" else 523,0.115,1,-14)
		if grade=="perfect": Sfx.beep(1175,0.165,2,-18)
	else:
		streak = 0
		Sfx.beep(232,0.145,1,-13,-126)
		if grade=="miss" or partner_index==1:
			_flash(Loc.t("sin_trait_1" if partner_index==1 else "sin_miss"))
			flash_end = t+0.52
	_next()

# A second playhead on the club's current recording. Start on a steady kick,
# four beats before the first arrow, without seeking or retuning the town radio.
# Koka y Ná FM: [cue in seconds, original BPM, mix level in dB].
const CUES := {
	"01_Tom + Turba2 - Abajo":[68.87,150,-15],
	"02_Francisco Osasuna - Con cabeza":[104.85,152,-14],
	"03_C. Sale - Aquarius":[50.78,152,-14],
	"04_DJ Nane x DJ Nino x DR Nu - Inténtalo":[84.875,150,-14],
	"05_Vulcanicex - Baraja y Corta":[68.565,145,-11]
}

func _start_music() -> void:
	var channel: int = G.world.cuevas.dentro.station
	var song := Ambience._radio_stream(channel)
	if song==null: return
	var radio: Dictionary = Ambience.stations[channel-1]
	var path: String = radio.tracks[int(radio.i)%radio.tracks.size()]
	var cue: Array = CUES.get(path.get_file().get_basename(),[0.0,150,-14])
	music.stream = song
	music.pitch_scale = BPM/float(cue[1])
	music.volume_db = cue[2]
	music.play(cue[0])

func _stop_music() -> void:
	music.stop()
	music.stream = null

func _leave_floor() -> void:
	_stop_music()
	q.scene.end_dance()
	q.release()
	page = "result"
	hits.clear()

# -1 is the customer in shirtsleeves. Empty pegs never take a turn away.
func _rack_choices() -> Array:
	var choices := []
	for i in coats.size():
		if coats[i]>=0: choices.append(i)
	choices.append(coats.size())
	if not hint and choices.size()>1: choices.append(coats.size()+1)
	return choices

func _serve_next() -> void:
	review = false
	hint = false
	cursor = _rack_choices()[0]
	limit = t+12.0-mode
	hits.clear()

func _give(k: int) -> void:
	if grade!="": return
	if review:
		if k==0: _serve_next()
		return
	if k!=-1 and k not in _rack_choices(): return
	if k==coats.size()+1:
		hint = true
		if cursor==k: cursor = _rack_choices()[0]
		Sfx.beep(660,0.07)
		return
	wanted = coats.find(clients[step]) if clients[step]>=0 else coats.size()
	pressed = k
	response_at = t
	grade = "good" if k==wanted else ("timeout" if k<0 else "wrong")
	earned = (5 if hint else 10) if k==wanted else 0
	score += earned
	if earned>0: Sfx.jingle([660,880],0.07)
	else: Sfx.beep(260,0.15,0,-15.0,-130.0)
	if step+1==total: _finish()

func _rack_tick() -> void:
	if grade!="":
		# Keep the customer's request and the right answer together for a beat.
		if t-response_at < (1.0 if earned>0 else 1.65): return
		if wanted<coats.size(): coats[wanted] = -2
		grade = ""
		if page=="remate":
			page = "result"
			step = total
			hits.clear()
		else:
			_next()
	elif review:
		if mode>0 and t>=limit: _serve_next()
	elif t>=limit:
		_give(-1)

func tick(dt: float) -> void:
	t += dt
	if is_instance_valid(bar):
		bar.tick(dt)
	elif station=="ropero" and page in ["play","remate"]:
		_rack_tick()
	elif page=="remate":
		q.scene.animate(dt)
		if t-response_at>0.42: music.volume_db = move_toward(music.volume_db,-60.0,dt*138.0)
		if t-response_at>=0.76: _leave_floor()
	elif page=="play":
		if station=="baile":
			q.scene.animate(dt)
			if _offset()>0.81:
				_dance(-1)
	queue_redraw()

func action(i: int) -> void:
	if not visible: return
	match page:
		"intro":
			if i==0:
				mode = (mode+1)%3
			elif i==1 and station=="baile":
				partner_index = (partner_index+1)%q.PARTNERS.size()
			else:
				start()
		"remate":
			if is_instance_valid(bar): bar.action(i)
		"play":
			match station:
				"baile":
					_dance(i)
					queue_redraw()
					return
				"barra": bar.action(i)
				"ropero": _give(i)
		"result","apoyos": close()
		"resguardos": _file(i)
		"carreras":
			close()
			G.autos.ticket()
		"list":
			close()
			q.found()
		"abrigo":
			if i==1:
				page = "list"
				cursor = 0
				flash_end = 0
			else:
				_flash(Loc.t("sin_empty"))
		"foto":
			if snapped:
				close()
			else:
				snapped = true
				q.snapshot()
				_flash(Loc.t("sin_snapshot"))
	hits.clear()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		close()
		return
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if not e.pressed or e.device==InputEvent.DEVICE_ID_EMULATION or (e is InputEventScreenTouch and e.canceled):
			return
		if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT:
			if e.button_index==MOUSE_BUTTON_RIGHT: close()
			return
		var point := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in hits:
			if hits[cmd].has_point(point):
				if cmd<0: close()
				else: action(cmd)
				return
		return
	var keys := ["left","right","up","down"]
	if page=="play" and station=="baile":
		for i in 4:
			var dir: String = "m_"+keys[i]
			# Controls repeats menu steps while the stick is held. Only count the edge.
			if e is InputEventAction and e.action==dir:
				if not e.pressed:
					held_stick = -1
					return
				if held_stick==i: return
				held_stick = i
				action(i)
				return
			if e.is_action_pressed(dir) or (e is InputEventKey and e.is_action_pressed(["left","right","forward","back"][i])):
				action(i)
				return
		return
	for i in 4:
		if e.is_action_pressed("m_"+keys[i]):
			var change := -1 if i in [0,2] else 1
			if is_instance_valid(bar):
				if bar.state!="mix": return
				if i>=2:
					cursor = (4 if cursor<2 else 5) if cursor<4 else (0 if cursor==4 else 3)
				else:
					cursor = posmod(cursor+change,6)
			elif station=="ropero" and page=="play" and not review:
				if grade!="": return
				var choices := _rack_choices()
				if i>=2:
					# Jump between the pegs and the two actions below them.
					cursor = coats.size() if cursor<coats.size() else choices[0]
				else:
					cursor = choices[posmod(choices.find(cursor)+change,choices.size())]
			else:
				cursor = posmod(cursor+change,maxi(1,hits.size()-1))
			if page=="resguardos":
				while cursor in clients: cursor = posmod(cursor+change,4)
			queue_redraw()
			return
	if e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		if not hits.is_empty():
			action(cursor)

func _button(i: int,text: String,r: Rect2,lit := false) -> void:
	hits[i] = r
	var hide_focus := page=="play" and (station=="baile" or (station=="ropero" and not review and Touch.on))
	var chosen := lit or (cursor==i and not hide_focus)
	_box(r, GOLD if chosen else PAPER,12,INK,3)
	_label(text,r.grow(-6),25,INK)

func _draw() -> void:
	if not visible: return
	hits.clear()
	draw_set_transform_matrix(board())
	var live := page=="foto" or (page in ["play","remate"] and station in ["baile","barra"])
	if not live:
		draw_rect(Rect2(-1500,-1200,4300,3100),Color(0.06,0.03,0.11,0.7))
		_sheet(Rect2(93,52,1094,614))
		for i in 18:
			var x := 118+i*59
			draw_colored_polygon(PackedVector2Array([Vector2(x,55),Vector2(x+42,55),Vector2(x+21,83)]),CASINGS[i%5])
		_pen(Loc.t("sin_"+station),Rect2(170,93,940,74),58,WINE)
		_rule(160,175,960)
	_button(-1,"×",Rect2(1185,22,66,59) if is_instance_valid(bar) else Rect2(1127,79,67,61))
	match page:
		"resguardos": _old_coats()
		"carreras": _trips()
		"intro": _intro()
		"apoyos":
			var votes: Array = q.supports()
			for i in 5:
				var present: bool = q.VOTES[i] in votes
				_label(Loc.t("sin_vote_"+str(i)),Rect2(180,198+61*i,760,51),28,INK,true)
				_pen("✓" if present else "—",Rect2(964,199+61*i,81,48),35,JADE if present else MUTED)
			_button(0,str(mini(votes.size(),3))+" / 3   ·   "+Loc.t("sin_return" if votes.size()>=3 else "sin_vote"),Rect2(206,538,868,73))
		"play","remate":
			if station=="baile":
				_floor()
			elif station=="ropero":
				_rack()
			else:
				_bar()
		"result":
			_pen(str(score)+(" €" if station=="barra" else " pts"),Rect2(165,190,950,138),100,JADE)
			_label(Loc.t("sin_record" if new_best else "sin_end"),Rect2(160,332,960,57),32,INK)
			if station=="baile" and q.done():
				_label(rival_name()+"   "+str(rival())+" pts   ·   "+("+1 PC" if score>=rival() else "—"),Rect2(157,386,966,48),26,WINE)
			if station=="baile" and score>=75:
				_label(Loc.t("sin_prize"),Rect2(170,442,940,44),27,WINE)
			elif q.active():
				_label(q.objective(),Rect2(170,412,940,44),27,WINE)
			_button(0,Loc.t("sin_ok"),Rect2(411,530,458,76))
		"list":
			_box(Rect2(163,241,269,192),WINE,12)
			for edge in [163,432]:
				draw_circle(Vector2(edge,336),18,PAPER)
			_label("FIESTAS",Rect2(184,250,226,54),27,GOLD)
			_pen("Nº 42",Rect2(188,303,214,99),65,PAPER)
			_box(Rect2(480,194,617,310),SAND,5)
			for i in 6:
				_rule(504,237+45*i,562)
			for i in 3:
				_pen(["Josefa","Felipe","Paca"][i],Rect2(534,202+45*i,220,43),33,BLUE,false,true)
				_pen(["30.000","15.000","…"][i]+" ptas.",Rect2(763,202+45*i,254,43),31,BLUE)
			_pen(Loc.t("sin_date"),Rect2(510,368,552,74),33,RED)
			_button(0,Loc.t("sin_ok"),Rect2(411,540,458,76))
		"abrigo":
			_coat(Vector2(640,316),Color("764934"),3,1.6)
			_label(Loc.t("sin_search"),Rect2(170,429,940,54),28,INK)
			for i in 3:
				_button(i,Loc.t("sin_pocket_"+str(i)),Rect2(165+i*321,543,302,70))
		"foto":
			draw_rect(Rect2(180,109,920,470),Color.WHITE,false,3)
			_button(0,Loc.t("sin_ok" if snapped else "sin_foto"),Rect2(455,597,370,74))
	if not Touch.on and ((page=="intro" and station in ["ropero","barra"]) or (station=="ropero" and page=="play" and grade=="")):
		_rack_keys()
	if page!="resguardos" and t<flash_end:
		_box(Rect2(386,26,508,62),WINE,10)
		_label(flash,Rect2(399,29,482,55),30,PAPER)

func _intro() -> void:
	if station=="ropero":
		_rack_intro()
		return
	_label(Loc.t("sin_rules_"+station),Rect2(155,191,970,61),28,INK)
	_label(Loc.t("sin_tip_"+station),Rect2(155,251,970,53),25,MUTED)
	var best: int = G.stats.get("sin_records",{}).get(station+str(mode),0)
	var competition: bool = station=="baile" and q.done()
	var level: String = Loc.t("sin_level_"+str(mode))
	if competition:
		level += "   ·   "+rival_name()+"   "+str(rival())+" pts"
	_button(0,level+"   ·   "+str(best)+(" €" if station=="barra" else " pts"),Rect2(264,327,752,66))
	if station=="baile":
		_button(1,Loc.t("n_"+q.PARTNERS[partner_index]),Rect2(264,405,752,66))
		_label(Loc.t("sin_trait_"+str(partner_index)),Rect2(179,473,922,48),22,WINE)
	else:
		_pen(Loc.t("sin_line_"+station),Rect2(166,408,948,90),31,JADE)
	_button(2 if station=="baile" else 1,Loc.t("sin_start"),Rect2(410,537,460,79))

const RING := Vector2(482,510)
const SPEED := 116.0
const STEP_INK := [Color("bb3d49"),Color("bc601e"),Color("13708a"),Color("745395")]
const MINT := Color("78ecc0")
const ROSE := Color("ff9189")

func _arrow(at: Vector2,k: int,r: float) -> void:
	draw_circle(at,r,STEP_INK[k],true,-1,true)
	# Chunky, identical arrows on the lane and keys, irrespective of the selected font.
	var v: Vector2 = [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN][k]*r*0.57
	var wing := v.orthogonal()*0.76
	draw_line(at-v,at+v,PAPER,5,true)
	draw_polyline(PackedVector2Array([at+wing,at+v,at-wing]),PAPER,5,true)

func _stamp(at: Vector2,r: float,tint: Color) -> void:
	draw_circle(at,r,tint,true,-1,true)
	var v := r*0.48
	if earned>0:
		draw_polyline(PackedVector2Array([at+Vector2(-1,0)*v,at+Vector2(-0.25,0.71)*v,at+Vector2(1,-0.77)*v]),NIGHT,5,true)
	else:
		draw_line(at-Vector2(v,v),at+Vector2(v,v),NIGHT,5,true)
		draw_line(at-Vector2(v,-v),at+Vector2(v,-v),NIGHT,5,true)

func _verdict(tint: Color,age: float) -> void:
	# Clear the last instruction before it could be mistaken for the next one.
	if step<total and (grade=="" or age>0.63 or (_offset()>=-_window() and (grade=="wait" or age>0.26))):
		_label(Loc.t("sin_step_"+str(seq[step])),Rect2(139,475,211,70),28,PAPER)
		return
	var title: String
	match grade:
		"wait","early": title = Loc.t("jg_demasiado_pronto")
		"late": title = Loc.t("jg_demasiado_tarde")
		"wrong": title = Loc.t("sin_wrong")
		"miss": title = Loc.t("sin_skip")
		_: title = Loc.t("sin_"+grade)
	var pop := 1.0-smoothstep(0,0.18,age)
	_label(title,Rect2(134,472,221,39),int(29+4*pop),tint)
	var line: String = "+%d pts"%earned if earned>0 else MOVES[wanted]+"  "+Loc.t("sin_step_"+str(wanted))
	_label(line,Rect2(132,509,225,36),23,PAPER)

func _floor() -> void:
	var age := t-response_at
	var tint := GOLD if grade in ["perfect","wait"] else (MINT if earned>0 else ROSE)
	var ready := step<total and absf(_offset())<=_window()
	var linger := grade!="" and grade!="wait" and age<0.30 and not ready
	_box(Rect2(119,54,208,69),NIGHT,14)
	_label("%d pts  ·  ×%d"%[score,streak],Rect2(128,55,190,49),27,PAPER)
	for j in total:
		var w := 182.0/total
		_box(Rect2(132+j*w,105,w-2,6),GOLD if j<step else Color("534665"),2)
	_box(Rect2(120,462,1040,96),NIGHT,17)
	_verdict(tint,age)
	draw_line(Vector2(369,478),Vector2(369,542),Color("5a4d6e"),2)
	draw_line(Vector2(387,510),Vector2(1138,510),Color("584968"),3)
	for j in 5:
		draw_circle(RING+Vector2.RIGHT*(j+1)*SPEED,4,Color("94819e"))
	var span := SPEED*_window()
	_box(Rect2(RING.x-span,472,2*span,76),Color("725326") if ready else Color("41344d"),33)
	draw_circle(RING,38,GOLD if ready else PAPER,false,5,true)
	for j in range(step,mini(step+6,total)):
		var p := RING.x+SPEED*(first+j*_spacing()-pulse())
		if p>1126: continue
		_arrow(Vector2(p,RING.y),seq[j],31 if ready and j==step else 26)
	if linger:
		var k := age/0.30
		_stamp(RING,30+6*sin(PI*k),tint)
		draw_circle(RING,38+20*k,Color(tint,1-k),false,5,true)
		if grade=="perfect":
			for j in 8:
				var spoke := Vector2.from_angle(j*TAU/8+0.38)
				draw_line(RING+spoke*(40+15*k),RING+spoke*(52+15*k),Color(GOLD,1-k),4,true)
	for i in 4:
		var rect := Rect2(120+i*264,579,248,84)
		if page=="play": hits[i] = rect.grow(6)
		var lit: bool = ready and seq[step]==i
		var tap := pressed==i and age<0.26 and not ready
		var needed := wanted==i and grade=="wrong" and age<0.32 and not ready
		var edge := tint if tap else (GOLD if lit or needed else NIGHT)
		_box(rect,edge,14)
		if tap: rect.position.y += 7*(1-smoothstep(0,0.17,age))
		rect.size.y -= 6
		_box(rect,tint if tap else (GOLD if lit else PAPER),14,GOLD if needed else NIGHT,4 if needed else 3)
		var icon := rect.position+Vector2(41,39)
		if tap and grade!="wait": _stamp(icon,23,PAPER)
		else: _arrow(icon,i,26 if lit or tap else 23)
		_label(Loc.t("sin_step_"+str(i)),Rect2(rect.position+Vector2(73,5),Vector2(161,68)),26,INK)

const BAR_TINT := [Color("ad3736"),Color("ee7620"),Color("79a935"),Color("4388b6")]

func _drink(i: int) -> String:
	return Loc.t("sin_"+Bar.NAMES[i])

func _bar_slip() -> void:
	var changed: bool = bar.replaced>=0
	var change_h := 35 if changed else 0
	var bad: int = bar.mismatch()
	var shake := 0.0
	if bad>=0 and t-bar.pressed_at<0.33: shake = 5.0*sin((t-bar.pressed_at)*52)
	var x := 30.0+shake
	_sheet(Rect2(x,26,312,80+bar.order.size()*49+change_h))
	_box(Rect2(x+111,16,90,20),Color("ddc48edc"),1)
	_label(Loc.t("n_"+bar.who),Rect2(x+17,38,212,42),24,WINE,true)
	_label("%d/%d"%[step+1,total],Rect2(x+229,38,67,42),22,MUTED)
	_rule(x+16,82,280)
	if changed:
		_label(_drink(bar.replaced),Rect2(x+55,86,199,32),22,MUTED,true)
		draw_line(Vector2(x+49,110),Vector2(x+253,94),WINE,3)
	for j in bar.order.size():
		var y: int = 89+j*49+change_h
		var poured: bool = j<bar.glass.size()
		var wrong: bool = poured and bar.glass[j]!=bar.order[j]
		var tint := WINE if wrong else JADE
		var next: bool = j==bar.glass.size() and bad<0
		if next or poured:
			_box(Rect2(x+9,y,294,46),Color("f9d1c5") if wrong else (Color("dcf0dd") if poured else Color("fceaba")),6)
		var k: int = bar.order[j]
		draw_circle(Vector2(x+30,y+23),15,BAR_TINT[k],true,-1,true)
		_label(str(j+1),Rect2(x+14,y+3,32,40),20,PAPER)
		_pen(_drink(k),Rect2(x+54,y,193,44),30,BLUE if j==0 and changed else INK,false,true)
		if poured:
			var p := Vector2(x+273,y+23)
			if wrong:
				for side in [-1,1]:
					draw_line(p-Vector2(10,side*10),p+Vector2(10,side*10),tint,5,true)
			else:
				draw_polyline(PackedVector2Array([p+Vector2(-13,0),p+Vector2(-5,9),p+Vector2(12,-11)]),tint,5,true)
		elif next:
			_label("‹",Rect2(x+257,y-4,33,46),38,WINE)

func _bar_button(i: int) -> void:
	var r := Rect2(31+204*i,576,196,86)
	hits[i] = r
	var focus := cursor==i and not Touch.on
	var empty: bool = i<4 and bar.stock[i]==0
	var serve: bool = i==5 and bar.ready_at>=0
	var clear: bool = i==4 and bar.mismatch()>=0
	var pushed: bool = bar.last_button==i and t-bar.pressed_at<0.22
	var wrong: bool = bar.mismatch()>=0 and i<4
	var color := MINT if serve else (ROSE if clear else PAPER)
	if pushed:
		r = r.grow(-3)
		color = ROSE if wrong else MINT
	_box(r.grow(3),GOLD if focus else NIGHT,14)
	_box(r.grow(-2),color,10,NIGHT,2)
	var p := r.get_center()
	if focus: draw_colored_polygon(PackedVector2Array([p+Vector2(-11,-60),p+Vector2(11,-60),p+Vector2(0,-47)]),GOLD)
	if i>=4:
		_label(Loc.t("sin_serve" if i==5 else "sin_clear"),r.grow(-11),29,JADE if i==5 else WINE)
		return
	p.x -= 65
	var ink: Color = MUTED if empty else BAR_TINT[i]
	if i==3:
		for off in [Vector2(-4,7),Vector2(6,-6)]:
			_box(Rect2(p+off-Vector2(12,12),Vector2(24,24)),Color("caf0ff"),5,ink,3)
	else:
		_box(Rect2(p.x-6,p.y-27,12,24),ink,3)
		_box(Rect2(p.x-13,p.y-13,26,42),ink,6)
		_box(Rect2(p.x-11,p.y-2,22,14),PAPER,2)
		draw_circle(p+Vector2(0,5),5,ink)
	_label(_drink(i),Rect2(p.x+25,p.y-36,126,40),25,INK,true)
	if empty:
		_label(Loc.t("sin_bar_empty"),Rect2(p.x+25,p.y,126,34),21,WINE,true)
	else:
		for j in 4:
			_box(Rect2(p.x+25+j*28,p.y+13,23,10),ink if j<bar.stock[i] else RULE,4)

func _bar() -> void:
	if bar.state=="boss":
		_box(Rect2(355,550,570,66),NIGHT,14)
		_pen(Loc.t("sin_bar_perfect"),Rect2(366,550,548,62),41,GOLD)
		_button(0,Loc.t("sin_ok"),Rect2(490,629,300,66))
		return
	_bar_slip()
	var fraction: float = bar.left/bar.length
	var urgent: bool = bar.rush or fraction<0.3
	_box(Rect2(917,21,249,84),NIGHT,14)
	_label(str(ceili(bar.left))+" s",Rect2(931,23,87,53),29,ROSE if urgent else PAPER)
	_label(str(score)+" €",Rect2(1027,23,125,53),32,GOLD)
	_box(Rect2(937,77,209,11),Color("4a405d"))
	if fraction>0.01: _box(Rect2(937,77,209*fraction,11),ROSE if urgent else MINT)
	if bar.state=="delivery":
		var good: bool = bar.result=="good"
		var summary: String
		if good:
			summary = Loc.t("sin_good")+"    +%d €"%bar.gain
			if streak>=2: summary += "     ·     "+Loc.t("cn_streak")+" ×"+str(streak)
			if streak>=3: summary += "     ·     "+Loc.t("sin_bar_tip")+" +1 €"
			var y := 475.0-60.0*smoothstep(0,0.8,bar.age)
			_box(Rect2(954,y,137,59),GOLD,22,NIGHT,3)
			_pen("+%d €"%bar.gain,Rect2(957,y,131,55),35,INK)
		else:
			summary = Loc.t("sin_bar_timeout" if bar.result=="timeout" else "sin_bar_wrong")
			if bar.result=="wrong":
				var bad: int = bar.mismatch()
				if bad>=0:
					summary += "    "+_drink(bar.glass[bad])+"  →  "+_drink(bar.order[bad])
				else:
					summary += "    "+Loc.t("sin_bar_missing")%_drink(bar.order[bar.glass.size()])
		_box(Rect2(216,576,848,84),NIGHT,15)
		_label(summary,Rect2(236,579,808,78),31,MINT if good else ROSE)
		return
	if bar.state=="change":
		var notice: String = Loc.t("sin_change")+("    +2 s" if bar.extra else "")
		_box(Rect2(373,568,534,68),GOLD,14,NIGHT,3)
		_label(notice,Rect2(388,570,504,64),31,INK)
		return
	if bar.state!="mix": return
	if bar.rush:
		_box(Rect2(914,112,335,48),WINE,10)
		_label(Loc.t("sin_rush"),Rect2(922,112,319,48),23,PAPER)
	var words: String = bar.message if t<bar.message_end else ""
	var error: bool = bar.mismatch()>=0
	if words=="" and error:
		words = _drink(bar.glass[bar.mismatch()])+"   ×   "+Loc.t("sin_bar_error")
	if words!="":
		_box(Rect2(326,506,628,49),WINE if error else NIGHT,11)
		_label(words,Rect2(340,506,600,49),25,PAPER)
	for i in 6: _bar_button(i)
	if not Touch.on:
		_box(Rect2(421,673,438,43),PAPER,13)
		_rack_key("m_left",452,695)
		_rack_key("m_right",489,695)
		_label(Loc.t("bag_select"),Rect2(518,676,136,38),20,INK,true)
		_rack_key("interact",672,695)
		_label(Loc.t("tch_ok"),Rect2(704,676,146,38),20,INK,true)

func _coat(p: Vector2,color: Color,k: int,zoom: float) -> void:
	var pts := PackedVector2Array()
	for a in [Vector2(-19,-56),Vector2(-44,-42),Vector2(-69,24),Vector2(-48,33),Vector2(-31,-2),Vector2(-37,61),Vector2(37,61),Vector2(31,-2),Vector2(48,33),Vector2(69,24),Vector2(44,-42),Vector2(19,-56)]:
		pts.append(p+a*zoom)
	draw_colored_polygon(pts,color)
	draw_line(p+Vector2(0,-25)*zoom,p+Vector2(0,59)*zoom,INK,2)
	for side in [-1,1]:
		draw_line(p+Vector2(side*17,-54)*zoom,p+Vector2(0,-24)*zoom,Color("ffe7b9"),6*zoom)
	for b in k+1:
		var centre := p+Vector2(9,-14+b*14)*zoom
		draw_circle(centre,6.0*zoom,INK,true,-1,true)
		draw_circle(centre,4.2*zoom,GOLD,true,-1,true)

func _rack_key(action_name: String, x: float, y := 646.0) -> void:
	var path := Controls.icon(action_name)
	if path=="":
		_label(Controls.glyph(action_name),Rect2(x-24,y-19,48,38),20,INK)
		return
	if not rack_icons.has(path): rack_icons[path] = load(path)
	var tex: Texture2D = rack_icons[path]
	var extent := tex.get_size()*minf(32.0/tex.get_height(),49.0/tex.get_width())
	draw_texture_rect(tex,Rect2(Vector2(x,y)-extent*0.5,extent),false)

func _rack_keys() -> void:
	var single := page=="play" and (review or _rack_choices().size()==1)
	if not single:
		_rack_key("m_up" if page=="intro" else "m_left",465)
		_rack_key("m_down" if page=="intro" else "m_right",501)
		_label(Loc.t("bag_select"),Rect2(526,627,136,38),20,INK,true)
	var x := 584.0 if single else 682.0
	_rack_key("interact",x)
	_label(Loc.t("tch_ok"),Rect2(x+29,627,165,38),20,INK,true)

# A worked example, with a ticket outside the playable range (41–45).
func _rack_intro() -> void:
	_label(Loc.t("sin_rules_ropero"),Rect2(159,181,962,48),29,INK)
	_label(Loc.t("sin_tip_ropero"),Rect2(159,229,962,38),24,INK)
	_box(Rect2(171,280,938,116),SAND,14)
	_pen(Loc.t("sin_line_ropero"),Rect2(186,285,156,102),32,WINE)
	_coat(Vector2(402,320),CASINGS[0],0,0.55)
	_ticket(402,369,"17",WINE)
	for x in [490,902]:
		draw_line(Vector2(x-23,338),Vector2(x+22,338),WOOD,4,true)
		draw_polyline(PackedVector2Array([Vector2(x+10,326),Vector2(x+22,338),Vector2(x+10,350)]),WOOD,4,true)
	_label(Loc.t("sin_coat_0"),Rect2(528,292,336,91),26,INK)
	_ticket(1005,338,"17",JADE)
	_label(Loc.t("sin_rack_shirt"),Rect2(164,398,952,50),23,JADE)
	var best: int = G.stats.get("sin_records",{}).get(station+str(mode),0)
	_button(0,Loc.t("sin_level_"+str(mode))+"   ·   "+str(best)+" pts",Rect2(264,459,752,63))
	_button(1,Loc.t("sin_start"),Rect2(410,540,460,79))

func _ticket(x: float,y: float,number: String,ink: Color) -> void:
	_box(Rect2(x-47,y-19,94,38),ink,6)
	_label(number,Rect2(x-45,y-20,90,40),29,PAPER)

func _rack() -> void:
	var ask: int = clients[step]
	var reveal := grade!=""
	var age := t-response_at
	var n := coats.size()
	if review:
		_label(Loc.t("sin_rules_ropero"),Rect2(150,223,980,53),31,WINE)
		_label(Loc.t("sin_memory"),Rect2(155,272,970,38),24,INK)
	else:
		_label("%02d / %02d   ·   %d pts"%[step+1,total,score],Rect2(155,179,308,46),25,INK,true)
		_box(Rect2(157,226,966,79),SAND,12)
		if ask>=0: _coat(Vector2(223,264),CASINGS[ask],ask,0.55)
		_label(Loc.t("sin_none" if ask<0 else "sin_coat_"+str(ask)),Rect2(272,229,400,73),28,INK)
		draw_line(Vector2(687,242),Vector2(687,289),RULE,2)
		var message: String = Loc.t("sin_rack_choose")
		if reveal:
			message = Loc.t("sin_good")+"  +%d pts"%earned if earned>0 else (Loc.t("sin_rack_none") if ask<0 else Loc.t("sin_rack_right")%(41+wanted))
		var shade := JADE if reveal and earned>0 else WINE
		_label(message,Rect2(702,228,401,74),int(26+3*(1.0-smoothstep(0,0.18,age))) if reveal else 24,shade)
	if not reveal and (not review or mode>0):
		var left := maxf(0,limit-t)
		var length := 6.0 if review else 12.0-mode
		var start_x := 160.0 if review else 494.0
		var width := 1023.0-start_x
		_box(Rect2(start_x,195,width,13),SAND)
		_box(Rect2(start_x,195,width*clampf(left/length,0,1),13),WINE if left<3 else JADE)
		_label("%d s"%ceili(left),Rect2(1027,180,90,43),25,WINE if left<3 else INK)
	for i in n:
		var x := 640.0+(i-(n-1)*0.5)*192
		var id: int = coats[i]
		var r := Rect2(x-87,324,174,205)
		var right := reveal and i==wanted
		var wrong := reveal and i==pressed and not right
		var focus := not Touch.on and not review and not reveal and i==cursor
		var edge := JADE if right else (WINE if wrong or focus else RULE)
		var bg := Color("dceee0") if right else (Color("f9dcd2") if wrong else (GOLD if focus else SAND))
		_box(r,PAPER if id<0 else bg,12,edge,4 if right or wrong or focus else 2)
		if id>=0 and (review or hint or right):
			_coat(Vector2(x,390),CASINGS[id],id,0.89)
			_label(Loc.t("au_buttons")%(id+1),Rect2(x-79,444,158,31),21,INK)
		elif id>=0:
			_pen("?",Rect2(x-59,344,118,116),74,INK if focus else MUTED)
		else:
			_label("—",Rect2(x-59,344,118,116),46,RULE)
		_ticket(x,499,str(41+i),RULE if id<0 else (edge if edge!=RULE else INK))
		if (right and earned>0) or wrong:
			_stamp(Vector2(x+64,346),19,MINT if right else ROSE)
		if not review and not reveal and id>=0: hits[i] = r
	if review:
		_button(0,Loc.t("sin_ready"),Rect2(356,552,568,75))
	elif not reveal and _rack_choices().size()==1:
		_button(n,Loc.t("sin_without"),Rect2(356,552,568,75))
	elif not reveal:
		_button(n,Loc.t("sin_without"),Rect2(160,552,444,75))
		var help_box := Rect2(620,552,500,75)
		if hint:
			_box(help_box,SAND,12)
			_label(Loc.t("sin_rack_help"),help_box,24,JADE)
		else:
			_button(n+1,Loc.t("sin_hint"),help_box)
	else:
		var bottom := Rect2(160,552,960,75)
		var ok := earned>0
		_box(bottom,JADE if ok else WINE,12)
		var answer: String
		if grade=="timeout":
			answer = Loc.t("sin_rack_time")
		elif ok:
			answer = Loc.t("sin_without") if ask<0 else str(41+wanted)+"   ·   "+Loc.t("sin_coat_"+str(ask))
		else:
			var given: String = Loc.t("sin_without") if pressed==n else str(41+pressed)
			answer = Loc.t("sin_rack_picked")%given
		_label(answer,Rect2(256,552,768,75),28,PAPER)
		_stamp(Vector2(209,589),21,MINT if ok else ROSE)

# Resguardos de las fiestas. Las fotos y las horas se conservan a la vista.
var portraits: Texture2D         # (5,4 MB: only while the tickets are on the screen)
const OWNERS := ["paca","josefa","alcalde","ecoletas"]
const TAGS := ["20:56","20:58","20:59","21:00"]

func _file(i: int) -> void:
	if i<0 or i>=4 or i in clients: return
	if coats[step]!=i:
		_flash(Loc.t("au_wrong"))
		flash_end = t+2.25
		return
	clients.append(i)
	step += 1
	flash_end = 0
	Sfx.beep(670,0.07)
	if step==4:
		close()
		G.autos.matched()
	else:
		cursor = 0
		while cursor in clients: cursor += 1
		queue_redraw()

func _old_coats() -> void:
	_label(Loc.t("au_match"),Rect2(144,186,992,42),27,INK)
	var id: int = coats[step]
	_box(Rect2(277,246,726,119),SAND,10,RULE,2)
	_pen("N.º "+str(41+step),Rect2(296,252,174,88),41,WINE)
	_coat(Vector2(568,300),CASINGS[id%2],id,0.77)
	_label(Loc.t("au_buttons")%(id+1),Rect2(653,249,320,56),26,INK)
	_label(TAGS[step],Rect2(653,297,320,52),26,JADE)
	for i in 4:
		var r := Rect2(161+i*243,391,225,199)
		var taken := i in clients
		var sel := i==cursor and not taken
		_box(r,Color("d8e6d9") if taken else PAPER,6,JADE if taken else (WINE if sel else RULE),5 if sel else 2)
		if sel: draw_rect(Rect2(r.position+Vector2(7,7),Vector2(211,8)),GOLD)
		var k: int = [0,1,16,38][i]
		draw_texture_rect_region(portraits,Rect2(r.position+Vector2(14,32),Vector2(92,113)),Rect2(k%10*104,k/10*128,100,123))
		if taken:
			_pen("✓",Rect2(r.position+Vector2(114,28),Vector2(99,98)),59,JADE)
			_label(TAGS[clients.find(i)],Rect2(r.position+Vector2(109,108),Vector2(108,43)),22,JADE)
		else:
			_coat(r.position+Vector2(162,91),CASINGS[i%2],i,0.79)
		_label(Loc.t("n_"+OWNERS[i]),Rect2(r.position+Vector2(9,148),Vector2(207,45)),23,INK)
		hits[i] = r
	_label(flash if t<flash_end else str(step)+" / 4",Rect2(130,603,1020,48),24,WINE)

func _trips() -> void:
	_box(Rect2(226,201,828,306),Color("f1e0bb"),7,WINE,3)
	_pen(Loc.t("au_stub"),Rect2(240,212,794,54),34,WINE)
	for i in 4:
		var y := 274+i*55
		_rule(267,y,746)
		_label(G.autos.TIMES[i],Rect2(276,y,161,53),24,JADE)
		_label(Loc.t("au_origins")[i],Rect2(443,y,337,53),25,INK,true)
		_pen(G.autos.AMOUNTS[i]+" €",Rect2(804,y,190,53),31,WINE)
	_button(0,Loc.t("au_keep"),Rect2(346,548,588,72))
