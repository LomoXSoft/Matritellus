extends "res://scripts/sala_concierto.gd"
const Theater = preload("res://scripts/teatro_navidad.gd")
const PROGRAMS := [
	["patio","patio_escarcha","patio_recreo"],
	["ronda","ronda_lumbre","ronda_botella"],
	["banda","banda_faroles","banda_cabalgata"],
]
# Compensa la diferencia de sonoridad entre los solos y la rondalla completa.
const LEVEL_DB := {"palmas":-16.0,"patio_escarcha":-4.0,"ronda_lumbre":-6.2,"ronda_botella":-3.1}
const GUESTS := ["maruja","paca","eusebio","josefa","anselmo","ramirez","dolores","venancio","koke","vasile","alcalde","multiusos","juani","felipe","asuncion","chema"]
var position_s := -1.0
var movement := 0
var piece := 0
var last_listener := -1
var applause := false
var start := false

func at_door() -> bool:
	return G.recuerdos.current=="navidad" and not G.indoors and G.phase in ["play","free"] and G.in_car==null and G.sitting.is_empty() and G.player.p.distance_squared_to(G.world.cultura.portal)<6.25

func prompt() -> String:
	return Loc.t("nc_names")[G.day_n%PROGRAMS.size()] if G.clock>=18 and G.clock<22 else Loc.t("nc_hours")

func enter() -> void:
	if not at_door(): return
	if G.clock<18 or G.clock>=22:
		G.hud.toast(Loc.t("nc_hours"),3)
		return
	if G.coop or G.in_mission() or G.side!=null or G.phone_call!=null:
		G.hud.toast(Loc.t("nc_busy"),3)
		return
	_take_stage()
	movement = G.day_n%PROGRAMS.size()
	theater = Theater.new()
	G.add_child(theater)
	theater.position = Vector3(0,480,0)
	theater.build(G,PROGRAMS[movement][0],GUESTS)
	_begin(0)

func input(e: InputEvent) -> void:
	if _exit_pressed(e,LEAVE): close()

func _begin(index: int) -> void:
	piece = index
	if applause: theater.lower_hands()
	theater.music.set_score(PROGRAMS[movement][piece])
	last_listener = posmod(G.day_n*3 if last_listener<0 else last_listener+1,theater.guests.size())
	murmur.play()
	elapsed = 0
	start = false
	applause = false
	position_s = -2.0
	theater.film(position_s,last_listener,-1)
	queue_redraw()

func _play(id: String) -> void:
	audio.stream = load("res://assets/navidad/"+id+".ogg")
	audio.bus = "SFX" if id=="palmas" else "Music"
	audio.volume_db = LEVEL_DB.get(id,-5.0)
	audio.play()

func comment_for(id: String) -> String:
	# La Maruja se fija en los músicos. El Koke y el Multiusos, en el equipaje.
	if id=="maruja" and movement==1: return Loc.t("nc_asides")[0]
	if id=="koke" and movement==0: return Loc.t("nc_asides")[1]
	if id=="multiusos" and movement!=2: return Loc.t("nc_asides")[2]
	return Loc.t("nc_lines")[GUESTS.find(id)]

func tick(dt: float) -> void:
	elapsed += dt
	if not start:
		position_s = elapsed-2.0
		if position_s>=0:
			_play(PROGRAMS[movement][piece])
			start = true
	if start:
		if not applause:
			position_s = _playhead() if audio.playing else theater.music.length_s+2
			if position_s>=theater.music.length_s+0.65:
				applause = true
				_play("palmas")
		elif not audio.playing:
			_begin((piece+1)%PROGRAMS[movement].size())
			return
	_stage(dt,_playhead() if applause else -1.0)

func _stage(dt: float,clapping: float) -> void:
	theater.dim(smoothstep(0.0,2.0,elapsed) if not applause else 1-smoothstep(0.0,3.8,clapping))
	theater.music.perform(position_s,dt)
	var speaking: bool = theater.film(position_s,last_listener,clapping)
	var line := comment_for(theater.guests[last_listener].id) if speaking else ""
	theater.audience(last_listener,line,elapsed,clapping,dt)
	if elapsed>=5 and elapsed-dt<5: queue_redraw()

func _draw() -> void:
	if theater==null: return
	draw_set_transform_matrix(_frame())
	var dark := Color("311a29ee")
	if elapsed<5:
		_box(Rect2(354,23,572,88),dark,15)
		_pen(Loc.t("nc_names")[movement],Rect2(367,24,546,46),31,PAPER)
		var title: String = Loc.t("nc_pieces")[movement][piece]
		_label("%d/%d   ·   %s"%[piece+1,PROGRAMS[movement].size(),title],Rect2(367,69,546,32),21,Color("f6d79e"))
	_box(LEAVE,dark,12,Color("d8b576"),1)
	_label(Loc.t("nc_out"),LEAVE.grow(-5),23,PAPER)
