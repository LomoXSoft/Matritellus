extends Node
const Lane = preload("res://scripts/pista_petanca.gd")
const Match = preload("res://scripts/boliche.gd")
const Chara = preload("res://scripts/chara.gd")
const Parts = preload("res://scripts/parts.gd")
const LOOK := {"shirt":0xc1ff27,"top":4,"hair":0xf5f2e9,"hair_style":8,"brows":1,"skin":0xe2a574,
	"pendant":1,"shoes":0xfaf8ef,"scale":0.97,"eye_color":0x507360,"build":1.09}
const COLOURS := [0xc1ff27,0x21e6d3,0xce55ff]
const CUP := "copa_petanca"
var G
var n
var panel
var before := ""
var kit := -1
var solo: Match
var wait := 1.0
var accumulator := 0.0
var rolling := false
var pieces := []
var watch: Node3D
var speech := 0
var time := 0.0
var watch_day := -1

func setup(game) -> void:
	G = game
	G.add_child(self)
	n = G._make_npc("arturito",LOOK.duplicate(),"old_m",Lane.ORIGIN)
	n.still = true
	n.walker = false
	n.state = "busy"
	_dress()
	home()
	n.away = true
	n.visible = false

func setup_panel() -> void:
	panel = preload("res://scripts/petanca_panel.gd").new()
	G.hud.root.add_child(panel)
	panel.setup(self)

func _dress() -> void:
	var today := int(G.day_n)%3
	if kit==today:
		return
	kit = today
	n.look_data.shirt = COLOURS[kit]
	n.set_look(n.look_data)
	n._band(COLOURS[(kit+1)%3],0.49,0.12,0.018)
	n._band(COLOURS[(kit+2)%3],0.58,0.065,0.02)
	for s in [-1,1]:
		var shades := Parts.part("ball",0x182137,Vector3(0.167*s,1.69,0.45),Vector3(0.149,0.087,0.044))
		shades.rotation.x = -0.62
		n.neck.add_child(shades)
	n.neck.add_child(Parts.part("box",0x273342,Vector3(0,1.698,0.466),Vector3(0.19,0.025,0.042)))

func home() -> void:
	n.hand_at = null
	n.p = Lane.ORIGIN
	n.h = atan2(Lane.AXIS.x,Lane.AXIS.y)
	n.sync()
	wait = 2.0

func stage() -> int:
	return clampi(int(G.stats.get("petanca",0)),0,6)

func done() -> bool:
	return stage()==6

func available() -> bool:
	return not G.coop and not G.chavisca

func active() -> bool:
	return available() and stage() in [1,2,3,4,5]

func objective() -> String:
	return Loc.t("log_done" if done() else "petanca_paso_"+str(stage()))

func save() -> void:
	if not G._save(G.save_si):
		G.hud.toast("No se pudo guardar en disco." if Loc.lang=="es" else "Could not save to disk.",4)

func advance(step: int) -> void:
	if available() and stage()==step-1:
		G.stats.petanca = step
		save()

func talk(who) -> bool:
	if who==G.named.get("vasile") and available() and stage()==3:
		G.say(who.shown_name(),Loc.t("vasile_petanca"),who.voice,advance.bind(4),who)
		return true
	if who!=n:
		return false
	before = G.phase
	n.hand_at = null
	n.sync()
	n.anim(false,0.016,0.0)
	var options := []
	if available() and not done():
		var label: String = [Loc.t("petanca_titulo"),"A cinco","¿La copa?","¿Vasile?","La foto","La final"][stage()] if Loc.lang=="es" else [Loc.t("petanca_titulo"),"To five","The cup?","Vasile?","The photo","Final"][stage()]
		options.append([label,_choose.bind("story")])
	options.append(["Jugar" if Loc.lang=="es" else "Play",_choose.bind("free")])
	options.append(["Charlar" if Loc.lang=="es" else "Chat",_choose.bind("talk")])
	options.append(["Adiós" if Loc.lang=="es" else "Bye",_choose.bind("leave")])
	G.ask(n,n.shown_name(),Loc.t("arturito_hola"),options)
	return true

func _say(key: String,cb = null) -> void:
	G.say(n.shown_name(),Loc.t("arturito_"+key),n.voice,cb,n)

func _choose(what: String) -> void:
	G.phase = before
	match what:
		"story":
			match stage():
				0: _say("inicio",_start_case)
				1: panel.open("case")
				2: _say("mechero")
				3: G.say(n.shown_name(),"Enséñale la foto al Vasile, a ver si s'acuerda." if Loc.lang=="es" else "Show Vasile the photo. See if he remembers.",n.voice)
				4: _say("foto",panel.open.bind("semi"))
				5: _say("final",panel.open.bind("final"))
		"free": panel.open("menu")
		"talk":
			var count: int = int(G.stats.get("arturito_chat",0))
			G.stats.arturito_chat = count+1
			if G.folk.trust("arturito")>=25 and not G.stats.get("arturito_paseo",false):
				G.stats.arturito_paseo = true
				_say("confianza")
			elif G.folk.trust("arturito")>=50 and not G.stats.get("arturito_madre",false):
				G.stats.arturito_madre = true
				_say("madre")
			else:
				var lines: Array = Loc.t("arturito")
				G.say(n.shown_name(),lines[count%lines.size()],n.voice,null,n)

func _start_case() -> void:
	advance(1)
	panel.open("case")

func finish(mode: String,won: bool) -> void:
	if not available() or mode=="practice":
		return
	G.folk.played("arturito")
	var stats: Dictionary = G.stats.get("petanca_juegos",{})
	var record: Array = stats.get(mode,[0,0])
	stats[mode] = [int(record[0])+1,int(record[1])+int(won)]
	G.stats.petanca_juegos = stats
	if mode=="case" and stage()==1:
		advance(2)
	elif mode=="semi" and stage()==4 and won:
		advance(5)
	elif mode=="final" and stage()==5 and won:
		G.stats.petanca = 6
		G.folk.add("arturito",10)
		G.add_pc(3,true)
		var store: Dictionary = G.muebles.state
		if G.muebles.owned(CUP)==0:
			store.items.append({"uid":int(store.next),"sku":CUP,"room":"","x":0,"z":0,"turn":0})
			store.next = int(store.next)+1
		G.diario.publish("petanca")
		G.chismes.mission_over("petanca")
		G._mission_done()
		save()
	else:
		save()

func markers(score: Array) -> void:
	var site = G.world.centro_dia
	if site==null:
		return
	for i in site.markers.size():
		var pos := Lane.spot(-3+0.19,1.6-1.235+0.19*minf(13,score[i]))
		site.markers[i].position.x = pos.x
		site.markers[i].position.z = pos.y

func draw_balls(game: Match) -> void:
	while pieces.size()>game.balls.size():
		pieces.pop_back().queue_free()
	for i in game.balls.size():
		var b: Dictionary = game.balls[i]
		if i>=pieces.size():
			var node := Lane.ball(b.team,done())
			G.add_child(node)
			pieces.append(node)
		var obj = pieces[i]
		obj.visible = b.live
		obj.position = Lane.at(b.p.x,b.p.y,b.p.z)
		obj.rotation.x = b.p.z/b.r

func clear() -> void:
	for node in pieces:
		node.queue_free()
	pieces.clear()
	solo = null
	rolling = false
	accumulator = 0.0
	n.hand_at = null

func sync_hours() -> bool:
	var c = G.world.centro_dia
	var on: bool = c!=null and c.open_at(G.weekday,G.clock)
	if n.away==on:
		# Wait for the court to leave every player's view before changing shift.
		if G.watching_spawn(Lane.ORIGIN) or G.watching_spawn(Lane.spot(0, 5)):
			return not n.away
		n.away = not on
		n.visible = on
		if not on:
			clear()
		else:
			home()
	return on

func _process(dt: float) -> void:
	if not G._booted or G.phase not in ["free","play"] or G.paused or G.menu.visible or G.dlg!=null:
		return
	var on := sync_hours()
	_visit(dt,on)
	if not on or G.indoors or G.player.p.distance_squared_to(Lane.ORIGIN)>3600:
		return
	_dress()
	if n.state not in ["busy","idle","walk"]:
		return
	if n.state!="busy":
		n.state = "busy"
		home()
	n.h = atan2(Lane.AXIS.x,Lane.AXIS.y)
	n.sync()
	n.anim(false,dt,0.0)
	if solo==null or (solo.ended and wait<=0):
		solo = Match.new()
		markers([0,0])
		draw_balls(solo)
		wait = 2
	if rolling:
		accumulator += minf(dt,0.08)
		while accumulator>=Match.STEP:
			accumulator -= Match.STEP
			if solo.step(Match.STEP):
				rolling = false
				wait = 3.0
				solo.team = 1
				if solo.left[1]==0:
					solo.ended = true
				break
		draw_balls(solo)
	else:
		wait -= dt
		if wait<=0 and not solo.ended:
			var shot := solo.bot(0.65)
			solo.team = 1
			solo.launch(shot[0],shot[1],shot[2])
			n.hand_at = null
			rolling = true
		elif wait<0.7:
			n.hand_at = Vector3(0.35,0.7,0.45-wait*1.35)

func watching(v) -> bool:
	return done() and v.id=="vasile" and not G.coop and (int(G.day_n)%3!=0)

func _visit(dt: float,on: bool) -> void:
	var v = G.named.get("vasile")
	if not is_instance_valid(v):
		return
	var visiting: bool = on and G.rondas!=null and G.rondas.at_centre(v) and watching(v)
	var place := Lane.spot(-3.65,6)
	if not visiting or v.p.distance_to(place)>1.65:
		if is_instance_valid(watch):
			watch.queue_free()
			watch = null
			v.vis.show()
		return
	if not is_instance_valid(watch):
		var person := Chara.new()
		watch = person.sit(v.look_data,false)
		person.free()
		G.add_child(watch)
		watch.position = Lane.at(-3.65,0.21,6)
		watch.rotation.y = atan2(Lane.RIGHT.x,Lane.RIGHT.y)
		v.vis.hide()
		speech = 0
		time = 0
	if not G.indoors and G.player.p.distance_to(place)<11.0 and watch_day!=G.day_n:
		time -= dt
		if time<=0:
			var key: String = ["arturito_banco","vasile_banco","arturito_cosas","vasile_arturo"][speech]
			var speaker = n if speech%2==0 else v
			speaker.bark(Loc.t(key),3.7)
			time = 4
			speech += 1
			if speech==4:
				watch_day = G.day_n
