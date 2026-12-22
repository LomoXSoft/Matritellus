extends Node3D
## Ronda en el tramo peatonal de la Real. La banda toca en la esquina del Salvador.
const Ensemble = preload("res://scripts/musicos_navidad.gd")
const WALL_START := Vector2(-71.34,-29.9)
const WALL_END := Vector2(-74.11,-18.59)
const CORNER := Vector2(-79.15,-4.88)
const DOORS := [2.83,7.44,10.4,13.07]
const PAID := "aguinaldo_dia"
var G
var carol
var band
var voice := AudioStreamPlayer.new()
var brass := AudioStreamPlayer.new()
var lyric: Label3D
var current := 0
var step := 1
var rest := 0.0
var path := 2.83
var along := WALL_START.direction_to(WALL_END)
var outward := Vector2(-along.y,along.x)
var pos := Vector2.ZERO
var following := false
var line := 0
var last_day := -1
var wake := 0.0
var goodbye := 0.0
var before := ""
var signpost := Node3D.new()

func setup(game) -> void:
	G = game
	for track in [voice,brass]:
		add_child(track)
		track.bus = "Music"
	var cc = G.world.cultura
	var normal: Vector2 = cc._out(cc.CC[0],cc.CC[3])
	var spot: Vector2 = cc.portal-normal*0.68+normal.orthogonal()*1.64
	add_child(signpost)
	signpost.position = Vector3(spot.x,MapData.foot(spot),spot.y)
	signpost.rotation.y = atan2(normal.x,normal.y)
	var parts = preload("res://scripts/parts.gd")
	signpost.add_child(parts.part("box",0x6e422b,Vector3(0,0.93,0),Vector3(1.38,1.86,0.1)))
	signpost.add_child(parts.part("box",0x702039,Vector3(0,1.11,0.063),Vector3(1.29,1.4,0.06)))
	for j in 3:
		var l := Label3D.new()
		l.font = Loc.cjk if Loc.lang=="ja" and Loc.cjk!=null else preload("res://scripts/menu.gd").paint_font()
		l.font_size = 70
		l.modulate = Color("ffdfa2") if j!=1 else Color.WHITE
		l.text = [Loc.t("na_title"),"♫   ♫   ♫","18 – 22 h"][j]
		l.outline_size = 0
		l.position = Vector3(0,1.51-j*0.39,0.107)
		l.pixel_size = minf(0.0044,1.18/l.font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,70).x)
		signpost.add_child(l)

func _create() -> void:
	carol = Ensemble.new()
	add_child(carol)
	carol.build("aguinaldo",true)
	lyric = Label3D.new()
	carol.add_child(lyric)
	lyric.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lyric.font_size = 39
	lyric.outline_size = 11
	lyric.pixel_size = 0.0058
	lyric.modulate = Color("fff3bc")
	lyric.position.y = 2.26
	lyric.visibility_range_end = 17
	lyric.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lyric.width = 530
	voice.stream = preload("res://assets/navidad/aguinaldo.ogg")
	band = Ensemble.new()
	add_child(band)
	band.build("banda",true)
	brass.stream = preload("res://assets/navidad/banda.ogg")
	band.position = Vector3(CORNER.x,MapData.foot(CORNER),CORNER.y)
	band.rotation.y = -1.25
	_place(WALL_START+along*path+outward*1.86)

func _place(p: Vector2) -> void:
	pos = p
	carol.position = Vector3(p.x,MapData.foot(p),p.y)

func quiet() -> void:
	voice.stop()
	brass.stop()

func paid() -> bool:
	return int(G.stats.get(PAID,-1))==G.day_n

func _free() -> bool:
	return G.phase in ["play","free"] and G.side==null and not G.in_mission() and not G.coop and not G.in_cutscene() and G.in_car==null and not G.indoors and G.sitting.is_empty() and G.dlg==null and G._ask==null and G.phone_call==null and not G.paused and not G.cine_lock and G._input_lock<=0

func near() -> bool:
	return carol!=null and carol.visible and following and not paid() and _free() and G.player.p.distance_squared_to(pos)<12.25

func ask() -> void:
	if not near(): return
	before = G.phase
	lyric.hide()
	var options := []
	if G.money>=5: options.append([Loc.t("nc_pay"),_answer.bind(true)])
	options.append([Loc.t("nc_poor" if G.money<5 else "nc_more"),_answer.bind(false)])
	G.ask(null,Loc.t("nc_kids"),Loc.t("nc_verse")[line],options)
	line = (line+1)%4

func _answer(give: bool) -> void:
	G.phase = before
	G._input_lock = 0.42
	if not give or G.money<5 or paid(): return
	G.money -= 5
	G.stats[PAID] = G.day_n
	G._refresh_counts()
	if not G.coop: G._save(G.save_si)
	following = false
	goodbye = 3.2
	lyric.show()
	lyric.text = Loc.t("nc_thanks")
	voice.stop()

func tick(dt: float) -> void:
	var dist: float = G.player.p.distance_to(CORNER)
	if G.indoors or G.clock<17 or G.clock>=22 or dist>55:
		if carol!=null:
			quiet()
			band.hide()
			carol.hide()
			following = false
		return
	if carol==null: _create()
	if last_day!=G.day_n:
		last_day = G.day_n
		following = false
		goodbye = 0
	band.visible = G.clock>=19 and G.clock<21
	carol.visible = G.clock<21.5 and (not paid() or goodbye>0)
	if not carol.visible:
		voice.stop()
	else:
		_visit(dt)
	if band.visible:
		if dist<17 and not voice.playing:
			if not brass.playing: brass.play()
			brass.volume_db = -6.5-32*smoothstep(3,17,dist)
		else: brass.stop()
		band.perform(brass.get_playback_position() if brass.playing else -1.0,dt)
	else: brass.stop()

func _visit(dt: float) -> void:
	if goodbye>0:
		goodbye -= dt
		carol.perform(-1,dt)
		return
	var diff: Vector2 = G.player.p-pos
	var gap := diff.length()
	var walk := false
	# No persiguen a nadie fuera de la calle ni se meten en trabajos o escenas.
	var street: Vector2 = G.player.p-WALL_START
	var here := street.dot(along)>-1 and street.dot(along)<18 and street.dot(outward)>0 and street.dot(outward)<7.8
	if following and (not here or gap>8 or G.in_car!=null or G.side!=null or G.in_mission()):
		following = false
		wake = 15
	wake = maxf(0,wake-dt)
	if not following and gap<2.85 and here and _free() and wake==0:
		following = true
		ask()
	if following:
		carol.rotation.y = atan2(diff.x,diff.y)
		if gap>2.12:
			_place(pos.move_toward(G.player.p,dt*3.65))
			walk = true
	else:
		var mark: Vector2 = WALL_START+along*DOORS[current]+outward*1.86
		var to_door := mark-pos
		if to_door.length()>0.05:
			carol.rotation.y = atan2(to_door.x,to_door.y)
			_place(pos.move_toward(mark,dt*1.42))
			walk = true
		else:
			carol.rotation.y = atan2(-outward.x,-outward.y)
			rest += dt
			if rest>carol.length_s+1.4:
				rest = 0
				if current==0: step = 1
				if current==DOORS.size()-1: step = -1
				current += step
	var sing := following or not walk
	if sing and gap<11:
		if not voice.playing: voice.play()
		voice.volume_db = -8.0-32*smoothstep(2.5,11,gap)
	else: voice.stop()
	var t := voice.get_playback_position() if voice.playing else -1.0
	lyric.visible = sing and gap<10 and G._ask==null
	lyric.text = Loc.t("nc_verse")[clampi(int(t/3.15),0,3)]
	carol.perform(t,dt,walk)
