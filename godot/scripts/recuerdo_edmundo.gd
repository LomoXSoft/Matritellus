extends "res://scripts/sala_concierto.gd"
## La cinta sólo existe mientras suena. El recuerdo y su recompensa se guardan
## en la misma ficha que la confidencia, también en partidas anteriores.
const Stage = preload("res://scripts/nave_x_propiacion.gd")
const SONG := "res://assets/audio/x_propiacion.mp3"
const INTRO := 3.6
const SKIP := 10.0
const BUTTON := Rect2(1056,622,196,68)
const LEVEL := -4.0
var position_s := -1.0
var applause := false
var fade := -1.0
var resume := Callable()
var latency := 0.0

func _available() -> bool:
	return G.phase in ["play","free"] and not G.coop and not G.cine_lock and G.phone_call==null \
		and G.in_car==null and G.side==null and not G.in_mission() and not G.police.chasing

func invite(n,after: Callable) -> void:
	if not _available():
		if after.is_valid(): after.call()
		return
	var prompt: Array = Loc.t("ed_cinta")
	G.ask(n,n.shown_name(),prompt[0],[
		[prompt[1],_start.bind(G.phase,after)],
		[prompt[2],_later.bind(G.phase,after)]])

func _later(back: String,after: Callable) -> void:
	G.phase = back
	if after.is_valid(): after.call()
	else:
		var n = G.fondo_casa.edmundo
		G.say(n.shown_name(),Loc.t("ed_cinta")[3],n.voice,null,n)

# Never put the replay menu in front of the next confession or the shirt.
func menu(n) -> bool:
	if not _available(): return false
	var a = G.folk.amistad
	var data: Dictionary = a._record(n.id)
	if "3" not in data.get("heard",[]) or a.pending(n.id)>0: return false
	if G.folk.golden(n.id) and not data.get("camiseta",false): return false
	var prompt: Array = Loc.t("ed_cinta")
	G.ask(n,n.shown_name(),prompt[4],[
		[prompt[5],_ordinary.bind(G.phase,n)],
		[prompt[6],_start.bind(G.phase,Callable())]])
	return true

func _ordinary(back: String,n) -> void:
	G.phase = back
	if G.chavisca or G.paseos.out(n): G._chat(n,{})
	else: G.fondo_casa.talk(n)

func _start(back: String,after: Callable) -> void:
	G.phase = back
	var song := load(SONG) as AudioStreamMP3
	if song==null or not _available():
		_later(back,after)
		return
	resume = after
	_take_stage()
	elapsed = 0.0
	position_s = -INTRO
	applause = false
	fade = -1.0
	latency = AudioServer.get_output_latency()
	audio.stream = song
	audio.bus = "Music"
	audio.volume_db = LEVEL
	theater = Stage.new()
	G.add_child(theater)
	theater.position = Vector3(0,480,0)
	theater.build(G)
	murmur.play()
	queue_redraw()

func close() -> void:
	# A reset/load is not a viewing.
	resume = Callable()
	super.close()

func _return_to_bank() -> void:
	var after := resume
	close()
	var n = G.fondo_casa.edmundo
	G.talk_npc = n
	var a = G.folk.amistad
	var data: Dictionary = a._record(n.id)
	if not data.get("cinta",false):
		data.cinta = true
		a._write(n.id,data)
		G.folk.add(n.id,5)
		G._save(G.save_si)
	G.say(n.shown_name(),Loc.t("ed_regreso"),n.voice,after if after.is_valid() else null,n)
	G.dlg.eddy = true
	if G.indoors and G.inside_of==G.world.bancosancho.banco:
		G.entradas.camera(3.0,G.player.p)
		G.cam.reset_physics_interpolation()

func input(e: InputEvent) -> void:
	if position_s>=SKIP and fade<0 and _exit_pressed(e,BUTTON):
		fade = 0.0

func tick(dt: float) -> void:
	if fade>=0:
		fade = minf(1,fade+dt/0.43)
		audio.volume_db = lerpf(LEVEL if not applause else -12.0,-54.0,fade)
		if fade>=1:
			_return_to_bank()
			return
	if position_s<0:
		elapsed += dt
		position_s = minf(0,elapsed-INTRO)
		if position_s>=0:
			murmur.stop()
			audio.play()
	elif not applause:
		if audio.playing:
			position_s = maxf(position_s,_playhead()-latency)
		elif fade<0:
			position_s = audio.stream.get_length()
			applause = true
			elapsed = 0
			audio.stream = preload("res://assets/navidad/palmas.ogg")
			audio.bus = "SFX"
			audio.volume_db = -12
			audio.play()
	else:
		elapsed += dt
		if elapsed>=2.15 and fade<0: fade = 0
	theater.perform(maxf(0,position_s),elapsed if applause else -1.0)
	queue_redraw()

func _draw() -> void:
	if theater==null: return
	if position_s<0:
		draw_rect(Rect2(Vector2.ZERO,size),Color.BLACK)
		draw_set_transform_matrix(_frame())
		var k := smoothstep(0,0.28,elapsed)*smoothstep(0,0.32,-position_s)
		var paper := Color(0.98,0.96,0.87,k)
		_label("X-PROPIACIÓN",Rect2(210,205,860,74),54,paper)
		_pen("Nuestra vida no está en venta",Rect2(150,282,980,80),51,Color(1.0,0.22,0.19,k))
		_label("MADRIDEJOS   /   1998",Rect2(230,390,820,44),27,paper)
		_label(Loc.t("ed_cinta")[7],Rect2(150,460,980,40),23,paper)
		return
	if fade>=0:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,fade))
		return
	draw_set_transform_matrix(_frame())
	# Camcorder counter, driven by the tape position even after a slow frame.
	_box(Rect2(24,22,171,38),Color("0b080c9a"),3)
	draw_circle(Vector2(43,41),6,Color("ff3936"))
	_label("REC  %02d:%02d" % [int(position_s)/60,int(position_s)%60],Rect2(57,21,128,38),21,PAPER,true)
	if position_s>=SKIP and not applause:
		_box(BUTTON,Color("100c13c5"),7,Color("fff7ec6a"),1)
		var key := "" if Touch.on else (Controls.pad_label("b") if Controls.pad else "Esc")+"   "
		_label(key+Loc.t("ring_skip")+"  »",BUTTON.grow(-10),22,PAPER)
