extends "res://scripts/plato_rosco.gd"
## Broadcast cues for the wheel. The panel owns the answers and progression.
const Patio = preload("res://scripts/concurso_patio.gd")
const REVEAL := 1.22
const TITLE_DURATION := 1.63
var title_at := REVEAL
var music := AudioStreamPlayer.new()
var clock := 0.0
var opening := true
var beat := 0.0
var age := 0.0
var verdict := -1.0
var passed := -1
var pass_time := 0.0
var streak := 0
var misses := 0
var quiet := 0.0
var heard_u := false
var speech := ""
var speaker := ""
var turns := []
var exchange := ""
var remaining := 0.0
var voice_at := 0.0
var syllable := 0
var jokes := []
var smiling := false
var applause := false
var confetti := []
var shot := "intro"

func setup(panel) -> void:
	mount(panel)
	if ui.q.stage()!="radio": title_at += 1.1
	add_child(music)
	if Patio.theme==null: Patio.theme = Patio._tune()
	music.stream = Patio.theme
	music.bus = &"Music"
	music.volume_db = -6
	music.play()
	lights()
	_pose(0)
	_frame()

func stop() -> void:
	music.stop()
	dismantle()

func _clear() -> void:
	turns.clear()
	exchange = ""
	speech = ""
	speaker = ""
	remaining = 0
	age = 0
	quiet = 0

func skip() -> void:
	music.stop()
	opening = false
	quiet = 0
	shot = "wheel"
	age = 0
	_frame()

func question() -> void:
	_clear()
	verdict = -1
	lights()
	shot = "wheel"
	if opening: return
	if ui.LETTERS[ui.at]=="u" and not heard_u and ui.q.stage()=="radio":
		heard_u = true
		quiet = 1.6
		shot = "pause"
	elif passed<0:
		Sfx.beep(515,0.07,2,-19,160)
	_frame()

func pass_letter() -> void:
	streak = 0
	passed = ui.at
	pass_time = 0.53
	Sfx.jingle([392,494,659],0.07)

func _exchange(key: String,ids: Array) -> void:
	exchange = key
	var words: Array = Loc.t(key)
	for i in ids.size(): turns.append([ids[i],words[i]])
	_next()

func _next() -> void:
	var line: Array = turns.pop_front()
	speaker = line[0]
	speech = line[1]
	remaining = clampf(1.05+speech.length()*0.052,1.55,4.6)
	voice_at = 0.0
	syllable = 0
	age = 0
	shot = speaker

func _quip(key: String,ids: Array) -> void:
	if jokes.size()>=2 or key in jokes: return
	jokes.append(key)
	_exchange(key,ids)

func answered() -> void:
	var ok: bool = ui.correct==ui.answer
	verdict = 0
	age = 0
	passed = -1
	lights()
	streak = streak+1 if ok else 0
	misses = 0 if ok else misses+1
	if ok: Sfx.jingle([523,659,784,1047] if streak%3==0 else [659,880],0.065)
	else:
		Sfx.beep(166,0.34,3,-12,-65)
		Sfx.beep(171,0.35,3,-16,-84)
	# The punchline belongs to a particular word and sometimes one wrong
	# definition, not to the slot on the wheel. The scripted T stays in the story.
	var key: String = ui.card
	var trap: bool = ui.choices[ui.answer]==ui.words[2]
	if key=="ro_q_t" and ui.q.stage()=="radio":
		_exchange("ro_tv_t",["maruja","wences","maruja"])
	elif key=="ro_q_t":
		_quip("ro_tv_t",["maruja","wences","maruja"])
	elif key=="ro_q_p" and trap:
		_quip("ro_tv_p",["justi","maruja"])
	elif key=="ro_q_f" and trap:
		_quip("ro_tv_f",["justi","maruja"])
	elif key=="ro_q_d_2" and trap:
		_quip("ro_tv_cabeza",["justi","wences","maruja","wences"])
	elif key=="ro_q_e_2" and trap:
		_quip("ro_tv_firma",["justi","maruja"])
	elif key=="ro_q_s_2" and ok and ui.G.stats.get("uc_done",false):
		_quip("ro_tv_serijo",["wences","justi"])
	elif key=="ro_q_g_2" and ok:
		_quip("ro_tv_golismero",["wences","maruja","justi","maruja"])
	elif misses==3 and ui.at<15:
		_quip("ro_tv_miss",["wences","maruja","justi"])
	elif ui.state.count(3)>=4 and ui.at<15:
		_quip("ro_tv_pass",["justi"])
	if speaker=="" and streak>0 and streak%3==0: shot = "streak"

func missing_x() -> void:
	_clear()
	lights()
	verdict = -1
	_exchange("ro_x",["justi","wences","justi"])
	_frame()

func finish() -> void:
	_clear()
	lights()
	verdict = -1
	shot = "wide"
	# Let the missing applause be audible before Wences asks where it went.
	applause = ui.score>=6
	if ui.score>=ui.q.NEED:
		music.pitch_scale = 1.13
		music.play()
	else: Sfx.jingle([494,415,370,294],0.125)
	if ui.score==ui.LETTERS.size():
		_exchange("ro_tv_full",["wences","justi","wences","justi"])
		for i in 58:
			var strip := _box(self,[GOLD,IVORY,RED,0x66e8cc][i%4],Vector3(randf_range(-4.4,3.8),randf_range(3.35,5.4),randf_range(0.9,1.4)),Vector3(0.082,0.041,0.008))
			strip.layers = LAYER
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			confetti.append(strip)
	elif ui.score<ui.q.NEED:
		_exchange("ro_tv_near" if ui.score>=13 else ("ro_tv_defend" if ui.score>=6 else "ro_tv_low"),["maruja" if ui.score>=6 and ui.score<=12 else "wences"])
	_frame()

func tick(dt: float) -> void:
	clock += dt
	age += dt
	if verdict>=0: verdict += dt
	if opening and clock>=title_at+TITLE_DURATION:
		opening = false
		question()
	if quiet>0:
		quiet -= dt
		if quiet<=0: skip()
	if passed>=0:
		pass_time -= dt
		if pass_time<=0:
			dots[passed].scale = Vector3.ONE
			passed = -1
	if applause and beat<0.44:
		beat += dt
		if beat>=0.44: Sfx._play(preload("res://assets/diario/aplausos.wav"),-13)
	if remaining>0 and on_air():
		remaining -= dt
		if remaining<=0 and not turns.is_empty(): _next()
		elif syllable<speech.length():
			voice_at -= dt
			if voice_at<=0:
				while syllable<speech.length():
					var ch := speech[syllable]
					syllable += 1
					if Sfx.is_vowel(ch):
						Sfx.voice(ch,"adult_m" if speaker=="wences" else "adult_f",1.07 if speaker=="justi" else 1.0)
						break
				voice_at = 0.123
	_pose(dt)
	_frame()

func on_air() -> bool:
	return speech!="" and (verdict<0 or verdict>=0.58)

func _smile(a,on: bool) -> void:
	a.glad_eyes(on)
	if on and is_instance_valid(a._eyes_glad):
		for child in a._eyes_glad.get_children(): child.layers = LAYER

func _sort_cards(a,pulse: float) -> void:
	var sorting := opening and title_at>REVEAL and clock<title_at
	var t := smoothstep(REVEAL+0.29,title_at,clock) if sorting else 1.0
	for i in dividers.size():
		var tab = dividers[i]
		var flick := smoothstep(0.13*i,0.13*i+0.42,clock-REVEAL) if sorting else 1.0
		tab.rotation.x = lerpf(-0.25,0.24,flick)
	if sorting: a.neck.rotation.x = 0.092*(1.0-t)
	var bob := 0.0 if quiet>0 else 0.017*pulse
	cards.position = LOCUTORS.justi+Vector3(-0.03+0.41*t,1.105+0.04*t+bob+0.19*sin(t*PI),0.75+0.14*t)
	cards.rotation = Vector3(-0.15,0.26*t,0.06+pulse*0.06)
	cards.visible = not applause and (not sorting or t>0.0)
	a.box_hands(Vector3(-0.41,1.04,0.57),a.inner.to_local(cards.to_global(Vector3(0.17,-0.05,0.021))))

func _listen(a,speaking: bool,pulse: float) -> void:
	# Maruja lifts one ear free to listen to the upstairs neighbours.
	var listening := exchange=="ro_tv_golismero" and turns.is_empty() and on_air()
	var reach := smoothstep(0.0,0.28,age) if listening else 0.0
	var lift := smoothstep(0.28,0.68,age) if listening else 0.0
	if listening:
		a.neck.rotation.x = -0.21*lift
		a.neck.rotation.y = -0.52*lift
	earpiece.global_transform = a.neck.global_transform.translated_local(Vector3(-0.536-0.18*lift,1.35-0.133*lift,0.026+0.29*lift))
	var hand: Vector3 = a.inner.to_local(earpiece.to_global(Vector3(-0.065,-0.045,0.07)))
	a.box_hands(Vector3(-0.4,1.04,0.32).lerp(hand,reach),Vector3(0.39,1.23+0.105*pulse if speaking else 1.04,0.41))

func _pose(dt: float) -> void:
	studio.tick(dt)
	var ok: bool = ui.answer>=0 and ui.answer==ui.correct
	var flash := 1.0-smoothstep(0.10,0.78,verdict) if verdict>=0 else 0.0
	var happy: bool = (ok and flash>0.36) or (applause and ui.score>=ui.q.NEED and age<0.88)
	if smiling!=happy:
		smiling = happy
		_smile(actor,smiling)
		for id in LOCUTORS: _smile(studio.cast[id],smiling)
	if not happy: actor._blink_tick(dt)
	if active>=0:
		dots[active].scale = Vector3.ONE*(1.076+0.049*sin(clock*6.0))
		dots[active].position.z = 0.053
	if verdict>=0:
		dots[ui.at].scale = Vector3.ONE*(1.0+flash*0.17)
		dots[ui.at].rotation.z = 0.0 if ok else flash*0.21*sin(verdict*45.0)
	if passed>=0 and passed!=active: dots[passed].scale = Vector3.ONE*(1+0.10*pass_time)
	actor.neck.rotation.x = 0.03*sin(clock*2.7)+(0.16*sin(verdict*14.0) if ok else 0.22)*flash
	actor.neck.rotation.y = -0.13+0.078*sin(clock*1.9)+(0.0 if ok else 0.21*flash*sin(verdict*23))
	actor.inner.rotation.z = flash*(0.035 if ok else -0.07)
	var lift := (0.45 if ok else 0.10)*flash+(0.16 if applause and happy else 0.0)
	actor.box_hands(lap_hands[0]+Vector3(-lift,lift,0),lap_hands[1]+Vector3(lift,lift,0))
	for id in LOCUTORS:
		var a = studio.cast[id]
		var speaking: bool = (id==speaker and remaining>0) or (id=="justi" and speaker=="" and not applause and quiet<=0)
		var pulse := sin(clock*10.0+LOCUTORS[id].x)
		a.neck.rotation.x = (0.05*pulse if speaking else 0.0)+flash*0.085*pulse*float(ok)
		a.neck.rotation.y = (-0.19 if speaking else 0.075)+0.06*sin(clock*2.9)
		if quiet>0 and id=="wences": a.neck.rotation.y = -0.99
		if quiet>0 and id=="maruja": a.neck.rotation.y = 0.53
		if id=="justi":
			_sort_cards(a,pulse)
		elif id=="wences":
			a.box_hands(Vector3(-0.44,1.05,0.39),Vector3(0.23,1.105-0.105*flash,0.61))
		else:
			_listen(a,speaking,pulse)
		if applause and beat>=0.44:
			var gap := 0.11+0.097*(1.0+sin(clock*18+LOCUTORS[id].x))
			a.box_hands(Vector3(-gap,1.18,0.61),Vector3(gap,1.18,0.61))
	for j in meter.size(): meter[j].visible = quiet<=0 and sin(14*clock+j*0.41)>-0.52
	for i in confetti.size():
		var c = confetti[i]
		c.position.y -= (1.72+0.36*(i%4))*dt
		c.position.x += sin(clock*4.8+i)*dt*0.46
		c.rotation += Vector3(3.3,1.67+i%5,1.43)*dt
		if c.position.y<0.08: c.hide()

func _frame() -> void:
	var push := smoothstep(0.0,1.24,age)
	var eye := Vector3(-0.19+0.09*sin(clock*0.53),1.6,7.02)
	var aim := Vector3(-0.20,0.765,HUB.z)
	var fov := 44.6
	if opening and clock<REVEAL:
		var t := smoothstep(0,REVEAL,clock)
		eye = Vector3(4.50-0.46*t,1.34+0.33*t,-1.67)
		aim = Vector3(0.64,1.01,-0.12)
		fov = 49
	elif opening and clock<title_at:
		var t := smoothstep(REVEAL,title_at,clock)
		eye = Vector3(-0.56-0.44*t,1.62+0.06*t,2.88+0.25*t)
		aim = Vector3(-0.62,1.37+0.05*t,0.52)
		fov = 38
	elif opening:
		var t := smoothstep(title_at,title_at+TITLE_DURATION,clock)
		eye.x = lerpf(-1.32,-0.19,t)
		eye.z += 0.47*(1-t)
	elif exchange=="ro_tv_serijo" and turns.is_empty() and age>1.0:
		eye = Vector3(4.65-0.25*smoothstep(1,2.6,age),1.29,-1.85)
		aim = Vector3(1.37,0.78,-0.18)
		fov = 49
	elif shot=="pause":
		eye = Vector3(-3.64+0.37*push,1.56,3.22)
		aim = Vector3(-3.08,1.19,-0.71)
		fov = 36
	elif on_air() and not (applause and (not confetti.is_empty() or remaining<=0)):
		var p: Vector3 = LOCUTORS[speaker]
		eye = p+Vector3(0.41-0.22*push,1.62,3.93-0.14*push)
		aim = p+Vector3(0.03,1.05,0)
		fov = 37
	elif shot=="streak":
		eye.x += 1.8*push
		eye.z += 0.4*push
	elif shot=="wheel" and ui.left()==1 and ui.answer<0:
		eye.x += 0.61*push
		aim.x += 0.71*push
		eye.z -= 0.16*push
	elif verdict>=0:
		var ease := sin(PI*minf(1.0,verdict/0.8))
		eye.z -= ease*0.18
		aim.x += ease*0.18
	var ratio: float = ui.size.x/maxf(1.0,ui.size.y)
	if ratio<1.77: fov = rad_to_deg(2*atan(tan(deg_to_rad(fov*0.5))*1.77/maxf(ratio,1.0)))
	# Cut directly between cameras. Keep interpolation for the slow pushes.
	var cut: bool = ui.G.cam.global_position.distance_squared_to(to_global(eye))>4.0
	ui.G.archivo.aim(to_global(eye),to_global(aim),fov)
	if cut: ui.G.cam.reset_physics_interpolation()
