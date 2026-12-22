extends "res://scripts/vestuario_reyes.gd"
## El reloj de la plaza manda incluso si el jugador llega a mitad del saludo.
const Actor = preload("res://scripts/chara.gd")
const START := 22.25
const END := 22.50
const CUES := [0.85,3.8,7.1,10.2,12.9,16.0,19.5,23.0,26.0]
const WHO := [0,0,3,1,3,2,2,0]
const VOICES := ["old_m","adult_m","adult_m","kid"]
const PITCH := [0.97,1.08,0.89,1.03]
var Q
var G
var kings := []
var public := []
var stage := Node3D.new()
var murmur := preload("res://scripts/murmullo.gd").new()
var applause := AudioStreamPlayer3D.new()
var seconds := 0.0
var cue := -1
var spoken := -1
var watching := false
var origin := Vector2.ZERO
var previous_view := []
var reporter := []

func setup(q) -> void:
	Q = q
	G = Q.G
	global_transform = G.world.plaza.global_transform
	hide()
	add_child(stage)
	add_child(murmur)
	murmur.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	murmur.width = 572
	murmur.render_priority = 126
	murmur.outline_render_priority = 125
	murmur.hide()
	add_child(applause)
	applause.position = Vector3(0,1.55,7)
	applause.stream = preload("res://assets/navidad/palmas.ogg")
	applause.bus = "SFX"
	applause.volume_db = -13
	applause.unit_size = 9
	applause.max_distance = 36

func _build() -> void:
	var lamps := StandardMaterial3D.new()
	lamps.albedo_color = Parts.col(LAMPS)
	lamps.emission_enabled = true
	lamps.emission = Color("ffc261")
	_mats[LAMPS] = lamps
	_banner()
	for i in 3:
		var n := Actor.new()
		n.merge_ok = true
		n.setup(noel_costume(i) if Q.parade.noel else costume(i))
		n.collision_layer = 0
		n.collision_mask = 0
		stage.add_child(n)
		n.position = Vector3([0,-1.81,1.81][i],4.59,0.414)
		if Q.parade.noel: dress_noel(n,i)
		else: dress(n,i)
		kings.append(n)
		# Micro de sobremesa sujeto a la barandilla.
		var base := Vector3(n.position.x+0.39,5.3,0.97)
		var tip := base+Vector3(-0.115,0.376,0.109)
		drum(base,0.071,0.063,0.041,IRON)
		bar(base,tip,0.024,0.024,IRON)
		ball(tip,0.064,0x353142,1.18)
	_commit_merged(stage)
	# El chiquillo de la primera fila, sus padres y los corros a ambos lados del pasillo.
	_neighbour(1.63,5.25,0.705,4)
	_neighbour(2.64,5.63,0.98,2)
	_neighbour(0.746,6.26,0.95,0)
	for row in (2 if Settings.lean() else 4):
		for col in range(-4,9):
			if col==0 or col==5 or (row==0 and col in [1,2]) or (row==1 and col in [1,2]): continue
			var i := 13*row+col+5
			if i%13==2 and row%2==1: continue
			var x := col*1.21+0.19*sin(i*3.48)
			var z := 5.85+1.81*row+0.22*sin(i*2.7)+absf(x)*0.072
			_neighbour(x,z,[0.95,0.76,1.01,0.94,0.86][i%5],i+8)

func _neighbour(x: float,z: float,k: float,i: int) -> void:
	var c = Q.parade
	var n = c._actor(i,c.COATS[i%8],k,["lana","","invierno","beret","lana",""][i%6],true)
	n.reparent(self,false)
	n.position = Vector3(x,0.074,z)
	n.rotation.y = PI+atan2(x,z)
	public.append(n)

func _banner() -> void:
	# Repostero azul noche, galón y flecos bajo los tres Reyes.
	cbox(Vector3(0,4.42,0.44),Vector3(5.4,0.34,0.85),0x6a3721)
	cbox(Vector3(0,4.81,0.98),Vector3(6.26,0.95,0.058),0x136b4b if Q.parade.noel else NAVY)
	for y in [4.37,5.25]:
		cbox(Vector3(0,y,1.017),Vector3(6.29,0.052,0.038),GOLD)
	for i in range(-36,37):
		var x := i*0.085
		drum(Vector3(x,4.24,1.01),0.032,0.022,0.119,GOLD,6)
		if i%3==0: ball(Vector3(x,5.258,1.05),0.028,LAMPS,1.0,7,5)
	for j in range(-4,5):
		var r := 0.338 if j==0 else (0.214 if j%2==0 else 0.103)
		var shape := PackedVector2Array()
		for i in 10:
			var a := PI*i/5
			shape.append(Vector2(j*0.692,4.81)+Vector2(sin(a),cos(a))*r*(0.47 if i%2 else 1.0))
		slab(shape,1.024,0.022,GOLD if j%2==0 else LAMPS)
		if j%2==0: ball(Vector3(j*0.692,4.81,1.055),r*0.22,LAMPS)
	_commit_merged(self)

func quiet() -> void:
	if not visible: return
	if watching: toggle()
	hide()
	applause.stop()
	murmur.hide()
	cue = -1
	spoken = -1
	for pole in G.world.plaza.balcony_poles: pole.show()
	if not reporter.is_empty():
		var n = Q.chema
		n.p = reporter[0]
		n.h = reporter[1]
		n.box_hands(reporter[2],reporter[3])
		n.sync()
		reporter.clear()

func can_watch() -> bool:
	if not visible or seconds<0 or not G.phase in ["play","free"] or G.in_car!=null or not G.sitting.is_empty() or G.coop: return false
	if G.dlg!=null or G.cam_fixed!=null or G.in_cutscene() or (G.dron!=null and G.dron.on): return false
	if watching: return true
	var p := to_local(G.player.global_position)
	return p.z>2.65 and p.z<22 and absf(p.x)<11 and G.near_npc==null and not Q.at_post()

func toggle() -> void:
	if watching:
		G.cam_pos = previous_view[0]
		G.cam_look = previous_view[1]
		previous_view.clear()
		watching = false
	elif can_watch():
		origin = G.player.p
		previous_view = [G.cam_pos,G.cam_look]
		watching = true

func tick(dt: float) -> void:
	if G.clock<22.0 or G.clock>=END or G.indoors or not Q.parade.scheduled(Q.today,G.stats.get(Q.KEY,{})) or G.player.p.distance_squared_to(G.world.plaza.spot(0,6))>52*52:
		quiet()
		return
	if kings.is_empty(): _build()
	if not visible:
		show()
		for pole in G.world.plaza.balcony_poles: pole.hide()
	seconds = (G.clock-START)*Q.parade.SECONDS
	if watching and (not can_watch() or G.player.p.distance_squared_to(origin)>0.04): toggle()
	stage.visible = seconds>=0
	var line := CUES.bsearch(seconds,false)-1
	cue = line if line>=0 and line<WHO.size() and seconds<CUES[line+1]-0.24 else -1
	if seconds>=0: _greet(dt)
	_audience(dt)
	_photographer()
	_speak(dt)

func _greet(dt: float) -> void:
	for i in 3:
		var n = kings[i]
		n.idle_tick(dt)
		var beat := seconds*(3.28+0.28*i)+2.17*i
		var speaking: bool = cue>=0 and WHO[cue]==i
		var listen := smoothstep(6.6,7.4,seconds)*(1.0-smoothstep(18.9,19.7,seconds))
		n.neck.rotation.y = lerpf(0.23*sin(beat*0.47),atan2(1.63-n.position.x,5.25),listen)
		n.neck.rotation.x = 0.085+0.076*listen+0.037*cos(beat)
		var wave := maxf(smoothstep(25.5,26.3,seconds),smoothstep(-0.2,0.82,sin(beat*0.309))*(1.0-listen))
		var side := -1.0 if i==1 else 1.0
		var left := Vector3(-side*0.456,0.786,0.57)
		var right := Vector3(side*0.462,0.794,0.575)
		var raised := Vector3(side*(0.66+0.135*sin(beat*1.96)),1.44+0.106*cos(beat),0.291)
		if speaking: left.y += 0.073+0.06*sin(beat*1.62)
		right = right.lerp(raised,wave)
		n.box_hands(left if side>0 else right,right if side>0 else left)

func _audience(dt: float) -> void:
	var clap := smoothstep(25.7,26.35,seconds)
	for i in public.size():
		var n = public[i]
		n.idle_tick(dt)
		var beat := seconds*(3.2+i%4*0.117)+i*2.52
		var call: bool = i==0 and cue>=0 and WHO[cue]==3
		var cheer := smoothstep(-0.18,0.6,sin(beat*0.41)) if i%4==0 and seconds>=0 else 0.0
		n.neck.rotation.x = -0.29+0.039*cos(beat)
		n.neck.rotation.y = 0.135*sin(beat*0.52)
		var reach := 0.107+0.164*absf(sin(beat*2.45))
		var left := Vector3(-0.46,0.68,0.06)
		var right := Vector3(0.46,0.68,0.06).lerp(Vector3(0.59+0.12*sin(beat*2),1.38,0.32),cheer)
		if call:
			left = Vector3(-0.29,1.19,0.441)
			right = Vector3(0.29,1.19,0.441)
		n.box_hands(left.lerp(Vector3(-reach,0.89,0.474),clap),right.lerp(Vector3(reach,0.89,0.474),clap))
		n.vis.position.y = maxf(0,sin(beat*2.1))*0.113 if call else 0.0
	if seconds<26:
		if applause.playing: applause.stop()
	elif not applause.playing and seconds<29.92: applause.play(seconds-26)

func _photographer() -> void:
	var n = Q.chema
	if n.away or n.state in ["down","fly"] or G.dlg!=null or G.phase=="talking": return
	if reporter.is_empty():
		reporter = [n.p,n.h,n._hl.position,n._hr.position]
		n.p = G.world.plaza.spot(-3.75,3.54)
	var turn := smoothstep(2.5,4.7,seconds)
	n.h = global_rotation.y+lerpf(2.34,0.68,turn)+0.13*sin(seconds*0.61)
	n.box_hands(Vector3(-0.21,0.59,0.46),Vector3(0.21,0.59,0.46))
	n.sync()

func _speak(dt: float) -> void:
	murmur.hide()
	if cue<0 or not G.phase in ["play","free"] or G.dlg!=null or G.player.p.distance_to(G.world.plaza.spot(0,5))>26:
		spoken = -1
		return
	var who: int = WHO[cue]
	murmur.text = Loc.t("na_noel_balcon" if Q.parade.noel else "na_balcon")[cue]
	var syllable := floori((seconds-CUES[cue])*6.5)
	var key := cue*100+syllable
	if dt>0 and key!=spoken and syllable<mini(16,ceili(murmur.text.length()*0.43)):
		Sfx.voice("aeioeoa"[syllable%7],VOICES[who],PITCH[who])
	spoken = key
	_caption()

func _caption() -> void:
	if spoken<0 or cue<0: return
	var who: int = WHO[cue]
	var anchor: Vector3 = public[0].global_position+Vector3.UP*1.995 if who==3 else kings[who].global_position+Vector3.UP*2.62
	if G.cam.is_position_behind(anchor): return
	var frame := get_viewport().get_visible_rect().size
	if not watching and not Rect2(-frame*0.15,frame*1.3).has_point(G.cam.unproject_position(anchor)): return
	murmur.follow(G.cam,anchor,Rect2(frame*Vector2(0.04,0.215),frame*Vector2(0.92,0.55)),26.0)

func camera() -> void:
	var s := seconds
	var eye: Vector3
	var focus: Vector3
	if s<3.65:
		eye = Vector3(4.76-0.83*s,3.19+0.39*s,16.3-1.11*s)
		focus = Vector3(0,5.68,0.47)
	elif reverse_shot():
		var u := s-6.93 if s<12 else s-12.76
		eye = Vector3(0.53+0.225*u,1.65,2.276+0.119*u)
		focus = Vector3(1.65,1.385,5.25)
	elif s<25.87:
		var side := -1.0 if s<12 else 1.0
		var pan := 1.0 if s>7 and s<22.84 else 0.0
		eye = Vector3(side*(pan*1.74+0.49*sin(s*0.58)),5.76+0.37*sin(s*0.63),5.87-pan*1.42)
		focus = Vector3(side*pan*1.53,6.25,0.53)
	else:
		var u := s-25.87
		eye = Vector3(1.6+0.85*u,3.94+1.11*u,13.2+1.86*u)
		focus = Vector3(0,4.95-0.24*u,2.84)
	G.cam_pos = to_global(eye)
	G.cam_look = to_global(focus)
	G.cam.position = G.cam_pos
	G.cam.look_at(G.cam_look)
	_caption()

func reverse_shot() -> bool:
	return (seconds>=6.93 and seconds<10.07) or (seconds>=12.76 and seconds<15.88)
