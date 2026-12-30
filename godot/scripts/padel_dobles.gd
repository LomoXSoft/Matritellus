extends "res://scripts/padel_panel.gd"
## Court stand-ins leave the neighbours’ street positions and outfits intact.
const Match = preload("res://scripts/partido_padel.gd")
const Person = preload("res://scripts/chara.gd")
const Duo = preload("res://scripts/vecinas_padel.gd")
const Murmur = preload("res://scripts/murmullo.gd")
const PAUSE := Rect2(1183,14,76,76)
const CHOICES := [Rect2(398,455,225,64),Rect2(657,455,225,64)]
var with_viuda := true
var game: Match
var players := []
var rackets := []
var markers := []
var words: Array
var labels: Array
var paused := false
var focus := 0
var receipt := {}
var street := {}
var bubble: Murmur
var speaker := -1
var remaining := 0.0
var cooldown := 0.0
var reply := []
var remarks: Array
var last_exchange := -1
var points_played := 0

func _reset() -> void:
	words = Loc.t("tenis_botones")
	labels = Loc.t("padel_dobles")
	game = Match.new(with_viuda)
	play = game.ball
	remarks = Loc.t("padel_voces")
	bubble = Murmur.new()
	bubble.render_priority = 24
	bubble.outline_render_priority = 23
	bubble.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	bubble.hide()
	prop.add_child(bubble)
	for n in G.tenis.vecinas.neighbours:
		street[n] = n.visible
		n.hide()
	_restart()
	paused = false
	focus = 0
	players = [G.player]
	rackets = [bat]
	for i in range(1,4):
		if game.roles[i]==Match.VIUDA:
			players.append(coach.n)
			rackets.append(coach.paddle)
			continue
		var n := Person.new()
		n.top_level = true
		n.collision_layer = 0
		n.collision_mask = 0
		n.merge_ok = true
		n.setup(Duo.look(game.roles[i]-Match.NET,true))
		prop.add_child(n)
		_keep_detail(n)
		var r := Outfit.racket()
		n._hr.add_child(r)
		players.append(n)
		rackets.append(r)
	for i in 2:
		var ring := Parts.part("ring_thin",0xffffff,Vector3.ZERO,Vector3(0.61,0.055,0.61))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = LIME if i==0 else Color("94ecff")
		ring.material_override = m
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop.add_child(ring)
		markers.append(ring)

func close() -> void:
	if not visible: return
	for n in street: n.visible = street[n]
	street.clear()
	players.clear()
	rackets.clear()
	markers.clear()
	super.close()

func _restart() -> void:
	receipt.clear()
	reply.clear()
	points_played = 0
	remaining = 0
	cooldown = 0
	bubble.hide()

func _say(role: int,line: String,seconds: float) -> void:
	speaker = game.roles.find(role)
	bubble.text = line
	bubble.width = 820 if line.length()>16 else 400
	remaining = seconds

func _voices(dt: float,old: int) -> void:
	cooldown -= dt
	remaining -= dt
	if old!=game.state:
		remaining = 0
		reply.clear()
		if game.state==Match.GAME:
			# One short exchange per change of service. The next serve waits
			# for the reply, never holding up a live ball.
			var pair: int = randi_range(0,3)
			if pair==last_exchange: pair = (pair+1)%4
			last_exchange = pair
			var who: Array = [[Match.DEFENCE,Match.VIUDA],[Match.VIUDA,Match.NET],
				[Match.NET,Match.DEFENCE],[Match.DEFENCE,Match.NET]][pair]
			_say(who[0],remarks[12+2*pair],1.85)
			reply = [who[1],remarks[13+2*pair]]
			game.interval = 3.85
		elif game.state==Match.POINT:
			points_played += 1
			if game.golden():
				_say(Match.DEFENCE,remarks[6],1.28)
			elif points_played%2==1:
				if game.fault=="net":
					_say(Match.VIUDA,remarks[7],1.28)
				elif game.fault=="out":
					_say(Match.DEFENCE,remarks[8],1.28)
				elif game.roles[game.hitter]==Match.NET:
					_say(Match.NET,remarks[9],1.28)
				elif game.hits>=6:
					_say(Match.VIUDA,remarks[10],1.28)
				else:
					_say(Match.NET,remarks[11],1.28)
	if remaining<=0 and not reply.is_empty():
		_say(reply[0],reply[1],1.95)
		reply.clear()
	if game.state==Match.LIVE and cooldown<=0 and game.hitter>=2 and game.contact<INF:
		if game.receiver==1 and game.age<0.18:
			_say(game.roles[1],remarks[randi_range(0,1)],0.8)
		elif game.receiver==0 and game.planned_walls>0 and game.age<0.18:
			_say(game.roles[1],remarks[2],0.85)
		elif game.roles[game.hitter]==Match.NET and game.sound=="hit" and game.hits>1:
			_say(Match.NET,remarks[3],0.85)
		elif game.receiver==0 and game.age<0.18 and game.hits>1:
			_say(game.roles[1],remarks[4 if with_viuda else 5],0.8)
		if remaining>0: cooldown = 4.5
	if remaining<=0:
		bubble.hide()
		return
	var anchor: Vector3 = players[speaker].global_position+Vector3.UP*2.15
	bubble.follow(G.cam,anchor,board()*Rect2(18,135,1244,480),22)

func reachable() -> bool:
	return game.reachable(0)

func in_menu() -> bool:
	return paused or game.state==Match.FINISHED

func tick(dt: float) -> void:
	if in_menu(): return
	var old := game.state
	game.tick(dt,Input.get_vector("left","right","forward","back",0.22))
	_sounds(game.contacts)
	if game.sound=="hit": _hit_sound()
	if game.sound in ["win","lose"]:
		Sfx.jingle([554,740] if game.winner==0 else [330,247],0.085)
		focus = 0
	feet = game.feet[0]
	_place_ball(game.state==Match.LIVE)
	for i in 4:
		var k: float = 1.0-game.swing[i]/0.55 if game.swing[i]>0 else 0
		if game.state==Match.SERVING and game.server==i:
			k = 0.55*smoothstep(0.22,0.64,game.age)
		var pos := game.feet[i]
		var angle := PI if i<2 else 0.0
		var look := clampf((play.p.x-pos.x)*0.065,-0.43,0.43)
		_pose(players[i],rackets[i],pos,angle-look*Match.half(i),k,game.side[i],game.speed[i],dt)
		if i<2:
			markers[i].position = Vector3(pos.x,0.028,pos.y)
			markers[i].visible = i==0 or (game.state==Match.LIVE and game.receiver==1)
	_camera(dt)
	_voices(dt,old)
	if game.state==Match.FINISHED and receipt.is_empty():
		# Training can rebuild the player’s hands when their build changes.
		bat.get_parent().remove_child(bat)
		receipt = G.tenis.padel_reward(with_viuda,game.winner==0)
		G.player._hr.add_child(bat)
	if old!=game.state:
		if game.state==Match.READY:
			for n in players+[prop]: n.reset_physics_interpolation()
		Touch.refresh_activity()
	queue_redraw()

func _can_serve() -> bool:
	return game.state==Match.READY and game.server==0

func touch_buttons() -> Array:
	if game.state in [Match.POINT,Match.GAME] or (game.state==Match.READY and game.server!=0):
		return [["II","pause","top"]]
	return [[words[3] if _can_serve() else words[0],"interact","big"],
		[words[2],"punch",""],[words[1],"box_punch_other",""],["II","pause","top"]]

func _pause() -> void:
	if game.state==Match.FINISHED:
		close()
		return
	paused = not paused
	bubble.visible = not paused and remaining>0
	focus = 0
	Touch.refresh_activity()
	queue_redraw()

func _choose(i: int) -> void:
	if i==1:
		close()
	elif paused:
		_pause()
	else:
		_restart()
		game = Match.new(with_viuda,(game.first+1)%4)
		play = game.ball
		focus = 0
		tick(0)
		for n in players+[prop]: n.reset_physics_interpolation()
		Touch.refresh_activity()

func input(e: InputEvent) -> void:
	if e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
		_pause()
		return
	var pointer := e is InputEventMouseButton or e is InputEventScreenTouch
	if pointer:
		if not e.pressed or (e is InputEventScreenTouch and (e.canceled or not in_menu())): return
		var at := board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		if in_menu():
			for j in 2:
				if CHOICES[j].has_point(at): _choose(j)
			return
		if PAUSE.has_point(at):
			_pause()
			return
	elif in_menu():
		if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			_choose(focus)
		elif e.is_action_pressed("m_left") or e.is_action_pressed("m_right") or e.is_action_pressed("m_up") or e.is_action_pressed("m_down"):
			focus = 1-focus
			queue_redraw()
		return
	var stick := Input.get_vector("left","right","forward","back",0.22)
	if e.is_action_pressed("box_punch_other") or (pointer and e.button_index==MOUSE_BUTTON_RIGHT):
		game.press(Match.DRIVE,stick)
	elif e.is_action_pressed("punch") or (e is InputEventKey and e.is_action_pressed("handbrake")):
		game.press(Match.LOB,stick)
	elif e.is_action_pressed("interact") or (pointer and e.button_index==MOUSE_BUTTON_LEFT):
		game.press(Match.NORMAL,stick)

func _prizes() -> void:
	if receipt.is_empty(): return
	var info: Array = Loc.t("tenis_marcador")
	var prizes := PackedStringArray()
	if receipt.money>0: prizes.append("+%d €" % receipt.money)
	if receipt.pc>0: prizes.append("+%d %s" % [receipt.pc,info[3]])
	if receipt.friendship>0: prizes.append("%s +%d" % [info[2],receipt.friendship])
	if receipt.trained>0: prizes.append("%s +%d" % [Loc.t("body_stamina"),receipt.trained])
	_label("   ·   ".join(prizes),Rect2(347,314,586,38),22,PAPER)
	var progress := ""
	if receipt.kit>=0:
		progress = info[5] % Loc.t("c_values")[15][receipt.kit]
	elif receipt.wins<G.tenis.KIT_WINS:
		var partner: String = Loc.t("n_viuda" if with_viuda else "voc_maite")
		progress = partner+" · "+(info[4] % [receipt.wins,G.tenis.KIT_WINS])
	_label(progress,Rect2(350,354,580,38),22,LIME)
	if receipt.cup:
		_label(Loc.t("padel_copa"),Rect2(340,398,600,36),21,PAPER)

func _draw() -> void:
	if not visible or game==null or size.x<=0: return
	var xf := board()
	draw_set_transform_matrix(xf)
	if game.state==Match.LIVE: _trail(xf)
	_box(Rect2(20,18,262,88),DEEP,14,PAPER,2)
	for i in 2:
		var y := 23+40*i
		if game.server>>1==i: draw_circle(Vector2(39,y+19),6,LIME)
		_label(labels[5+i],Rect2(54,y,118,39),20,PAPER,true)
		for j in 2:
			draw_circle(Vector2(188+j*16,y+19),5,LIME if game.games[i]>j else Color("487360"))
		_box(Rect2(222,y+2,49,34),LIME if i==0 else PAPER,7)
		_pen(game.points(i),Rect2(222,y,49,38),24,DEEP)
	if in_menu():
		draw_rect(xf.affine_inverse()*Rect2(Vector2.ZERO,size),Color("0c26236b"))
		_box(Rect2(316,177,648,365),DEEP,22,PAPER,3)
		_pen(words[4] if paused else words[5+game.winner],Rect2(390,194,500,58),45,LIME)
		_pen("%d  –  %d" % game.games,Rect2(390,250,500,55),43,PAPER)
		if paused:
			_label(Loc.t("tenis_marcador")[6],Rect2(380,334,520,45),24,PAPER)
		else:
			_prizes()
		for j in 2:
			var r: Rect2 = CHOICES[j]
			var title: String = Loc.t("jg_salir") if j==1 else (words[7] if paused else Loc.t("jg_repetir"))
			_box(r,LIME if j==focus else DEEP,15,PAPER,2)
			_pen(title,r.grow(-8),25,DEEP if j==focus else PAPER)
		return
	if not Touch.on:
		draw_circle(PAUSE.get_center(),30,DEEP)
		for x in [1211,1225]: draw_rect(Rect2(x,40,7,24),PAPER)
	if game.state in [Match.POINT,Match.GAME]:
		_box(Rect2(434,18,412,85),DEEP,16,PAPER,2)
		var why: String = labels[8] if game.fault=="escape" else words[{"net":10,"out":11,"double":12}.get(game.fault,11)]
		_pen(Loc.t("tenis_marcador")[game.winner] if game.state==Match.GAME else words[8+game.winner],Rect2(449,22,382,44),30,LIME)
		_label(why,Rect2(449,66,382,30),20,PAPER)
	elif game.state==Match.READY:
		_box(Rect2(390,18,500,52),DEEP,15,PAPER,2)
		var caption: String = labels[7] if game.golden() else (labels[9] if game.server==0 else labels[10 if game.server==1 else 11])
		_label(caption,Rect2(403,19,474,50),23,LIME if game.golden() else PAPER)
		if not Touch.on and game.server==0:
			for i in 3:
				var key: String = ["interact","box_punch_other","punch" if Controls.pad else "handbrake"][i]
				var r := Rect2(349+i*196,644,188,55)
				_box(r,LIME if i==0 else DEEP,14,PAPER,2)
				_pen(Controls.glyph(key)+"  "+words[3 if i==0 else i],r.grow(-8),23,DEEP if i==0 else PAPER)
