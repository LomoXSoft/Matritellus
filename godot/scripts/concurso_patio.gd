extends Node3D
## Temporary broadcast equipment. The studio, presenters and street routines
## belong to Archivo. This node runs only while its nine-question quiz is open.
const Fair = preload("res://scripts/feria_mazo.gd")
const HOSTS := ["wences","justi","maruja"]
const INTRO := 1.75
const INDOORS := 1<<10
const GOOD := Color("58f5ab")
const BAD := Color("ff5467")
var ui
var studio
var monitor: Node3D
var picture: Sprite3D
var bulbs := []
var glow: OmniLight3D
var music := AudioStreamPlayer.new()
var clock := 0.0
var opening := true
var shot := ""
var since_cut := 0.0
var speaker := ""
var speech := ""
var lines := []
var remaining := 0.0
var voice_at := 0.0
var voice_index := 0
var verdict := -1.0
var votes := []
var poll_time := 0.0
var host := ""
var saved := {}
var applause := false
var smiling := false
static var theme: AudioStreamWAV

func setup(panel) -> void:
	ui = panel
	studio = get_parent()
	for id in HOSTS:
		var actor = studio.cast[id]
		saved[id] = [actor.neck.rotation,actor.inner.rotation,actor._hl.position,actor._hr.position]
	_monitor()
	var lens := StandardMaterial3D.new()
	lens.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 3:
		var x := (1-i)*1.58
		var m := lens.duplicate()
		bulbs.append(m)
		for p in [Vector3(x,0.82,8.558),Vector3(x,0.945,8.592)]:
			var strip := Fair.part(self,"box",0xffffff,p,Vector3(1.34,0.026,0.018))
			strip.material_override = m
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for inst in find_children("*","VisualInstance3D",true,false): inst.layers = INDOORS
	glow = OmniLight3D.new()
	add_child(glow)
	glow.light_cull_mask = INDOORS
	glow.shadow_enabled = false
	glow.omni_range = 3.2
	glow.light_energy = 0.0
	add_child(music)
	if theme==null: theme = _tune()
	music.stream = theme
	music.bus = &"Music"
	music.volume_db = -6
	music.play()
	_cut("wide")
	_frame()

func stop() -> void:
	music.stop()
	for id in HOSTS:
		var a = studio.cast[id]
		a.glad_eyes(false)
		a.neck.rotation = saved[id][0]
		a.inner.rotation = saved[id][1]
		a.box_hands(saved[id][2],saved[id][3])
	hide()
	queue_free()
	# The post-game conversation starts at this same microphone.
	ui.q.studio_view()

func _monitor() -> void:
	# CRT on a little wheeled stand by Wences. Only in shot for the portraits.
	monitor = Fair.group(self,Vector3(2.94,1.52,9.12))
	monitor.rotation.y = 0.16
	Fair.part(monitor,"box",0x182737,Vector3(0,-0.85,0.08),Vector3(0.10,1.32,0.10))
	Fair.part(monitor,"box",0x173b4c,Vector3(0,0,0.11),Vector3(1.13,0.96,0.44))
	Fair.part(monitor,"box",0xf5c15f,Vector3(0,0,-0.13),Vector3(1.09,0.91,0.055))
	Fair.part(monitor,"box",0x222334,Vector3(0.081,0,-0.164),Vector3(0.863,0.834,0.04))
	Fair.part(monitor,"box",0xfff0cc,Vector3(0.081,0,-0.19),Vector3(0.80,0.775,0.022))
	for y in [0.26,0.065]:
		Fair.part(monitor,"cyl",0x3e3741,Vector3(-0.445,y,-0.177),Vector3(0.075,0.064,0.075),Vector3(PI/2,0,0))
		Fair.part(monitor,"box",0xf6e2ae,Vector3(-0.445,y,-0.215),Vector3(0.021,0.097,0.008),Vector3(0,0,y*3))
	for i in 6:
		Fair.part(monitor,"box",0x77402e,Vector3(-0.445,-0.12-0.042*i,-0.166),Vector3(0.127,0.019,0.01))
	picture = Sprite3D.new()
	picture.rotation.y = PI
	picture.position = Vector3(0.081,0,-0.207)
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	monitor.add_child(picture)

func question() -> void:
	_clear_speech()
	votes.clear()
	verdict = -1
	host = ["wences","wences","wences","justi","maruja","justi","wences","justi","maruja"][ui.step]
	if ui.photo!=null:
		picture.texture = ui.photo
		picture.pixel_size = minf(0.744/ui.photo.get_width(),0.74/ui.photo.get_height())
	if not opening: _ask()

func _ask() -> void:
	_cut("portrait" if ui.photo!=null else host)
	if ui.step in [3,6]: Sfx.jingle([392,523,659],0.085)
	else: Sfx.beep(510,0.065,2,-18,210)

func skip_intro() -> void:
	if not opening: return
	opening = false
	music.stop()
	_ask()
	_frame()

func _cut(next: String) -> void:
	shot = next
	since_cut = 0
	monitor.visible = next=="portrait"

func _clear_speech() -> void:
	speech = ""
	lines.clear()
	speaker = ""
	remaining = 0

func _say(turns: Array) -> void:
	lines = turns
	_line()

func _line() -> void:
	if lines.is_empty():
		# Keep the aunt's answer on screen until the player has read it.
		if ui.answer<0 and speaker=="maruja": return
		_clear_speech()
		if ui.answer<0: _cut("portrait" if ui.photo!=null else host)
		return
	var turn: Array = lines.pop_front()
	speaker = turn[0]
	speech = turn[1]
	remaining = turn[2]
	voice_index = 0
	voice_at = 0.0
	_cut(speaker)

func aunt() -> void:
	var text: String = Loc.t("ar_patio_self") if ui.deck[ui.step]=="maruja" else Loc.t("ar_patio_hint")%ui.choices[ui.correct]
	_say([["maruja",text,4.2]])

func public_vote() -> void:
	var count: int = ui.choices.size()
	votes.resize(count)
	poll_time = 0
	if ui.deck[ui.step]=="maruja":
		# Answers are shuffled. The audience always mistakes the guest for Paca.
		for i in count:
			votes[i] = [12,5,83][ui.words.find(ui.choices[i])-1]
		var gag: Array = Loc.t("ar_patio_majority")
		_say([["wences",gag[0],2.65],["maruja",gag[1],1.9],["wences",gag[2],2.45]])
	else:
		var top: int = ui.correct if randf()<0.68 else (ui.correct+1)%count
		var share := randi_range(56,87)
		votes[top] = share
		votes[(top+1)%count] = 100-share if count==2 else randi_range(4,96-share)
		if count==3: votes[(top+2)%count] = 100-share-votes[(top+1)%count]
		_say([["wences",Loc.t("ar_public")%[share,ui.choices[top]],4.7]])
	Sfx.jingle([392,494,587,784],0.105)

func respond() -> void:
	verdict = 0
	var ok: bool = ui.answer==ui.correct
	if ok: Sfx.jingle([523,659,784,1047],0.068)
	else:
		Sfx.beep(179,0.39,3,-11,-64)
		Sfx.beep(185,0.42,3,-15,-88)
	# If the player answers mid-joke let the exchange finish while they read
	# the verdict. Continue is available immediately, even during the punchline.
	if not lines.is_empty() or (ui.deck[ui.step]=="maruja" and not votes.is_empty() and speaker=="wences"): return
	_clear_speech()
	var who: String = HOSTS[ui.step%3]
	var comments: Array = Loc.t("ar_patio_hit" if ok else "ar_patio_miss")
	_say([[who,comments[ui.step],3.5]])

func finish() -> void:
	_clear_speech()
	_cut("wide")
	applause = true
	Sfx._play(preload("res://assets/diario/aplausos.wav"),-13)
	verdict = -1
	if ui.score>=6:
		music.pitch_scale = 1.1
		music.play()
	else: Sfx.jingle([440,415,330,294],0.16)
	_frame()

func tick(dt: float) -> void:
	clock += dt
	since_cut += dt
	studio.tick(dt)
	if opening and clock>=INTRO:
		opening = false
		_ask()
	if not votes.is_empty(): poll_time += dt
	if verdict>=0: verdict += dt
	if remaining>0:
		remaining -= dt
		if remaining<=0: _line()
		elif voice_index<speech.length():
			voice_at -= dt
			if voice_at<=0:
				while voice_index<speech.length():
					var ch := speech[voice_index]
					voice_index += 1
					if Sfx.is_vowel(ch):
						Sfx.voice(ch,"adult_m" if speaker=="wences" else "adult_f",1.07 if speaker=="justi" else 1.0)
						break
				voice_at = 0.126
	_frame()
	_animate()

func _frame() -> void:
	var push := smoothstep(0,1.2,since_cut)
	var eye := Vector3(0,1.86,3.98+push*0.52)
	var aim := Vector3(0,0.97,9.32)
	var fov := 44.0
	if shot=="portrait":
		eye = Vector3(2.04+0.12*(ui.step-1),1.63,5.13+0.11*push)
		aim = Vector3(2.15,0.925,9.4)
		fov = 34.0
	elif shot!="wide":
		var x: float = studio.cast[shot].position.x
		var side := -1.0 if shot=="maruja" else 1.0
		eye = Vector3(x-0.23*side,1.63,5.43+push*0.12)
		aim = Vector3(x-0.77*side,0.91,9.38)
		fov = 36.0
	ui.q.aim(studio.to_global(eye),studio.to_global(aim),fov)

func _animate() -> void:
	var good: bool = ui.answer==ui.correct
	var active: String = speaker if speaker!="" else host
	var flash := 1.0-smoothstep(0.16,0.88,verdict) if verdict>=0 else 0.0
	glow.light_color = GOOD if good else BAD
	glow.light_energy = flash*1.35
	var happy: bool = (applause and ui.score>=6 and since_cut<0.7) or (good and flash>0.6)
	if happy!=smiling:
		smiling = happy
		for id in HOSTS:
			var actor = studio.cast[id]
			actor.glad_eyes(happy)
			# Glad eyes are built lazily, after the room applied its layer.
			if happy and is_instance_valid(actor._eyes_glad):
				for eye in actor._eyes_glad.get_children(): eye.layers = INDOORS
	glow.position = Vector3(studio.cast[active].position.x,1.67,8.51)
	for i in 3:
		var a = studio.cast[HOSTS[i]]
		var talking: bool = HOSTS[i]==active and shot!="wide"
		var beat := sin(clock*11.4+i)
		var gesture := beat*0.5+0.5 if talking else 0.0
		var lamp := Color("ffcc59") if talking else Color("da9474")
		bulbs[i].albedo_color = lamp.lerp(GOOD if good else BAD,flash)
		a.neck.rotation.x = (0.025*beat if talking else 0.0)+flash*beat*0.13*float(good)
		a.neck.rotation.y = (0.08*sin(clock*2.7+i) if talking else 0.20*signf(a.position.x-studio.cast[active].position.x))
		if not good: a.neck.rotation.y += flash*beat*0.25
		a.inner.rotation.z = 0.018*sin(clock*2.2+i)+gesture*0.028
		if applause:
			var w := 0.108+0.19*(0.5+0.5*sin(clock*16.0+i*1.35))
			a.box_hands(Vector3(-w,1.10,0.62),Vector3(w,1.10,0.62))
		elif talking:
			a.box_hands(Vector3(-0.48,1.01,0.39),Vector3(0.51,1.04+gesture*0.15,0.47))
		else:
			a.box_hands(Vector3(-0.48,1.01,0.38),Vector3(0.48,1.01,0.38))

# A short brass and bass station ident. It has its own player so leaving or
# skipping the opening stops all voices together without touching town audio.
static func _tune() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = Sfx.RATE
	var data := PackedByteArray()
	data.resize(int(1.75*Sfx.RATE)*2)
	var melody := [67,71,74,0,76,74,71,0,69,72,76,79,78,0,74,0]
	var bass := [43,0,50,0,40,0,47,0,45,0,52,0,38,0,50,0]
	for k in 16:
		for line in [melody,bass]:
			if line[k]==0: continue
			var hz := 440.0*pow(2.0,(line[k]-69)/12.0)
			var start := int(k*0.0975*Sfx.RATE)
			var duration := 0.29 if k==14 else (0.16 if line==melody else 0.23)
			for i in int(duration*Sfx.RATE):
				var t := float(i)/Sfx.RATE
				var env := smoothstep(0,0.006,t)*pow(1.0-t/duration,1.3)
				var p := t*TAU*hz
				var v := sin(p)+0.4*sin(2*p)+0.18*sin(3*p)
				var offset := 2*(start+i)
				data.encode_s16(offset,clampi(data.decode_s16(offset)+int(8400*env*v),-32767,32767))
	wav.data = data
	return wav
