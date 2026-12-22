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
const ICON := '<g stroke="#fff9df" stroke-width="21" fill="#527598"><circle cx="87" cy="93" r="63"/><circle cx="168" cy="149" r="65"/></g><g stroke="#192d4a" stroke-width="8"><circle cx="87" cy="93" r="63" fill="#7595b5"/><path d="M37 56Q116 43 138 130M29 73Q101 54 122 141" fill="none"/><circle cx="168" cy="149" r="65" fill="#d9e3eb"/><path d="M121 193Q113 127 203 95M143 210Q122 138 218 109" fill="none"/><circle cx="66" cy="195" r="27" fill="#ec693c"/></g>'
var zone := preload("res://scripts/zona_actividad.gd").new()
var venue := ""
var called := false
var _next_check := 0.0
var _remark_at := 0.0
var _facundo
var _rest := ""
var _rest_time := 0.0
var _seat: Node3D
var _next_shift := -1.0
var _pace := 1.3

func setup(game) -> void:
	G = game
	G.add_child(self)
	zone.setup(G,Lane.spot(0,-2.8),false,ICON)
	n = G._make_npc("arturito",LOOK.duplicate(),"old_m",Lane.ORIGIN)
	_pace = n.wspeed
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
	n.home = n.p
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
	if not at_court() or (not shift() and not G.chavisca):
		_choose_chat()
		return true
	_stand_up()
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
		"talk": _choose_chat()

func _choose_chat() -> void:
	var count: int = int(G.stats.get("arturito_chat",0))
	G.stats.arturito_chat = count+1
	if G.folk.trust("arturito")>=25 and not G.stats.get("arturito_paseo",false):
		G.stats.arturito_paseo = true
		_say("confianza")
	elif G.folk.trust("arturito")>=50 and not G.stats.get("arturito_madre",false):
		G.stats.arturito_madre = true
		_say("madre")
	else:
		if G.folk.amistad.chat(n): return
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

# The day centre itself stays open in Golismeo. Arturito keeps his
# ordinary shifts there too, with the phone available in his free time.
func shift() -> bool:
	return (G.weekday < 5 and G.clock >= 10.0 and G.clock < 13.5) or (G.clock >= 16.0 and G.clock < 20.0)

func at_court() -> bool:
	return venue == "pista" and not n.away and not n.walker

func can_call() -> bool:
	return G.chavisca and not shift() and not at_court() and G.trabajos._free() and not G.indoors

func use_stop() -> void:
	if not can_call() or not zone.contains(G.player.p) or G.phone_call != null:
		return
	G.phone_call = {"npc":"arturito","say":[Loc.t("arturito_contesta")],"plain":true,"after":_come_over}
	G._answer_call()

func _come_over() -> void:
	if not G.chavisca or G.indoors:
		return
	G.escenas.hold()
	G.escenas.fade(1.0,0.22,func():
		G.escenas.end()
		G.escenas.fade(0.0,0.25)
		G.paseos.horarios.clear(n.id)
		if G.player.p.distance_to(Lane.ORIGIN)<1.1:
			G.player.p = zone.p
			G.player.sync()
		_leave()
		called = true
		_arrive("pista",Lane.ORIGIN,true)
		G.talk_to(n))

func _outing() -> String:
	var hour: float = G.clock
	match G.weekday:
		0,4:
			if hour>=20 and hour<23:
				return "terraza"
		1:
			if hour>=20 and hour<23:
				return "ropa"
		2:
			if hour>=8 and hour<9.5:
				return "desayuno"
		3:
			if hour>=7 and hour<9.5 and G.perchos.raya!=Vector2.ZERO:
				return "perchos"
		5:
			if hour>=9 and hour<11:
				return "paseo"
			if hour>=11 and hour<14:
				return "facundo"
	return "casa"

func _destination(place: String) -> Vector2:
	var square: Vector2 = G.rondas.zones.square.front()
	match place:
		"pista": return Lane.ORIGIN
		"desayuno","facundo":
			return G.world.reencuentro.dentro.origin + Vector2(-2.6,7.05)
		"perchos": return G.perchos.spot_aside(1.0)
		"ropa":
			for id in ["aldonza","koketa"]:
				var shop = G.world.get(id)
				if shop!=null and shop.get("door") is Vector2:
					return G._pavement(shop.door)
		"terraza":
			var tables := []
			for table in G.props.terrazas:
				if table is Dictionary and table.has("p"):
					tables.append(table.p)
			if not tables.is_empty():
				var p: Vector2 = G.paseos.horarios.closest(tables,square)
				return p+p.direction_to(square)*1.6
		"casa": return G.world.centro_dia.WALK.front()
	return square

# Route round the board and benches instead of cutting through the fence.
func entrance() -> Array:
	var path: Array = G.world.centro_dia.WALK.slice(0,4)
	path.append_array([Vector2(80,548),Vector2(74.5,550),Lane.spot(0,-2.6),Lane.ORIGIN])
	return path

func from_bench() -> Array:
	var path := entrance()
	path.reverse()
	path.pop_front()
	path[0] = Lane.spot(-1.6,-2.6)
	path.push_front(Lane.spot(-2.3,3.8))
	return path

func _plan() -> String:
	if shift():
		called = false
		return "pista"
	if called and (G.player.p.distance_to(n.p)<8.0 or G.sees(n.p)):
		return "pista"
	called = false
	var hour: float = G.clock
	var opening := 10.0 if G.weekday<5 and hour<10 else 16.0
	if hour<opening:
		var H = G.paseos.horarios
		var deadline: float = H.seconds()+H.left(opening)
		if absf(_next_shift-deadline)<0.1:
			return "pista"
		# Include the garden path even when nobody sees him set out.
		var street: bool = venue not in ["desayuno","facundo","pista"] and not n.away
		if G.weekday==5 and hour<14.0:
			street = false # The cafe is a separate interior before the afternoon shift.
		if H.left(opening)<65.0 or (street and H.return_due(n,G.world.centro_dia.WALK.front(),opening-65.0*24/G.day_seconds)):
			_next_shift = deadline
			return "pista"
	return _outing()

func _arrive(place: String,to: Vector2,relocate: bool) -> void:
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.still = true
	n.state = "idle"
	n.home = to
	n.away = place=="casa" and (relocate or not G.sees(n.p))
	n.visible = not n.away
	venue = place
	if relocate:
		n.tick_bark(INF)
		G.paseos._put(n,to)
	if place=="pista" and relocate:
		n.state = "busy"
		home()
	if place=="facundo" and not is_instance_valid(_facundo):
		_facundo = Chara.new()
		G.add_child(_facundo)
		_facundo.setup(G.world.centro_dia.dentro.TABLE_LOOKS.facundo)
		_facundo.collision_layer = 0
		_facundo.collision_mask = 0
		_facundo.p = to+Vector2(-1.6,0)
		_facundo.h = PI*0.5
		_facundo.sync()
		n.h = -PI*0.5

func _leave() -> void:
	_stand_up()
	clear()
	n.state = "idle"
	if is_instance_valid(_facundo):
		_facundo.queue_free()
		_facundo = null

func restore() -> void:
	_leave()
	G.paseos.horarios.clear(n.id)
	_next_shift = -1.0
	called = false
	_next_check = 0
	n.away = true
	var place := _plan()
	_arrive(place,_destination(place),true)

func sync_hours() -> bool:
	if G.phase=="petanca" or (panel!=null and panel.visible) or G.rondas._talking(n) or G.talk_npc==n or G.cine_lock or G.escenas.on or G.paseos.corrillo_with(n) or n.state not in ["busy","idle","walk"]:
		return at_court()
	var H = G.paseos.horarios
	# The park is on the other side of town. Walk briskly on the return leg.
	n.wspeed = 2.3 if venue=="perchos" else _pace
	var next := _plan()
	if n.walker and not H.walking(n) and n.p.distance_to(n.home)<0.7:
		G.paseos.settle(n)
	if H.walking(n) and H.trips[n.id].key=="casa" and next!="pista":
		next = "casa"
	if next==venue and not H.walking(n) and not n.walker:
		if H.trips.has(n.id):
			H.cancel(n)
		if next=="pista" and n.away and not G.watching_spawn(Lane.ORIGIN):
			_arrive(next,Lane.ORIGIN,true)
		if next=="casa" and not n.away and not G.sees(n.p):
			n.visible = false
			n.away = true
		return at_court()
	# A cinematic or second camera can watch the court with the player far
	# away. In that case the street walker would be outside simulation.
	if G.watching_spawn(n.p) and (n.away or n.p.distance_to(G.player.p)>G.rondas.WALK_NEAR):
		return false
	# After breakfast he must still enter by the gate if the player is
	# already watching the court. Never route across the indoor map.
	if next=="pista" and venue in ["desayuno","facundo"] and not G.indoors:
		var start: Vector2 = G.world.centro_dia.WALK.front()
		if not G.watching_spawn(start) and not G.sees(n.p):
			H.cancel(n)
			_leave()
			_arrive("casa",start,true)
	var to: Vector2 = H.destination(n,next,_destination)
	var via := []
	var returning := next=="pista"
	var inside: bool = venue in ["desayuno","facundo"] or next in ["desayuno","facundo"]
	if not H.walking(n) or H.trips[n.id].key!=next:
		if returning and not inside:
			via = entrance()
			if n.p.distance_to(via.front())>3.0:
				via = G.paseos.route(n.p,via.front())+via.slice(1)
		elif venue=="pista":
			if _rest=="banco":
				via = from_bench()
			else:
				via = entrance()
				via.reverse()
				if _rest!="medir": via.pop_front()
	var end: float = {"terraza":23.0,"ropa":23.0,"paseo":11.0,"facundo":14.0,"desayuno":9.5,"perchos":9.5}.get(next,24.0)
	var move: int = H.trip(n,next,to,end,returning or next=="casa",Vector2.INF,via,inside)
	if move!=H.WAIT:
		_leave()
		_arrive(next,to,move==H.PLACE)
	elif H.walking(n):
		if n.state=="busy" or _rest!="":
			_leave()
		n.away = false
		n.visible = true
	elif venue=="pista" and not shift() and next!="casa" and H.trips.get(n.id,{}).get("mode")=="skip":
		H.cancel(n)
		var exit_path := entrance()
		exit_path.reverse()
		H.trip(n,"casa",exit_path.back(),24.0,true,Vector2.INF,exit_path)
		_leave()
	return at_court()

func _stand_up() -> void:
	if is_instance_valid(_seat):
		_seat.queue_free()
		_seat = null
		n.vis.show()
	_rest = ""
	_rest_time = 0

func _break_tick(dt: float) -> void:
	if _rest=="": return
	if n.p.distance_to(n.home)>0.6: return
	if _rest=="banco" and is_instance_valid(watch):
		_rest_time = 0
	elif _rest=="banco" and not is_instance_valid(_seat):
		var model := Chara.new()
		_seat = model.sit(n.look_data,false)
		model.free()
		G.add_child(_seat)
		_seat.position = Lane.at(-3.65,0.21,6)
		_seat.rotation.y = atan2(Lane.RIGHT.x,Lane.RIGHT.y)
		n.vis.hide()
	_rest_time -= dt
	if _rest_time<=0:
		_stand_up()
		n.home = Lane.ORIGIN

func _ambient(dt: float) -> void:
	if is_instance_valid(_facundo):
		_facundo.anim(false,dt,0)
	if G.time<_remark_at or n.walker or n.away or n.is_barking() or G.player.p.distance_to(n.p)>10.0:
		return
	var key: String = {"ropa":"arturito_lima","perchos":"arturito_hierro","paseo":"arturito_chandal","terraza":"arturito_lavadoras","facundo":"arturito_cafe"}.get(venue,"")
	if key!="":
		n.bark(Loc.t(key),3.2)
		_remark_at = G.time+45.0

func _process(dt: float) -> void:
	if not G._booted:
		return
	if G.phase not in ["free","play"]:
		zone.hide()
		return
	if G.paused or G.menu.visible or G.dlg!=null:
		return
	zone.update_marker(G,G.chavisca and not shift() and not at_court(),can_call())
	if G.time>=_next_check or dt==0.0:
		_next_check = G.time+0.5
		sync_hours()
	var on := at_court() and (shift() or called)
	_visit(dt,on)
	if not on:
		_ambient(dt)
	if not on or G.indoors or G.player.p.distance_squared_to(Lane.ORIGIN)>3600:
		return
	_dress()
	if n.state not in ["busy","idle","walk"]:
		return
	if _rest!="":
		_break_tick(dt)
		return
	if n.state!="busy":
		if n.p.distance_to(Lane.ORIGIN)>0.6:
			n.home = Lane.ORIGIN
			return
		n.state = "busy"
		home()
	n.h = atan2(Lane.AXIS.x,Lane.AXIS.y)
	n.sync()
	n.anim(false,dt,0.0)
	if solo!=null and solo.ended and wait<=0:
		_rest = "medir" if is_instance_valid(watch) or randf()<0.65 else "banco"
		n.home = Lane.spot(-2.61,6) if _rest=="banco" else Lane.spot(0,solo.balls[0].p.z)
		n.state = "idle"
		_rest_time = 12.0 if _rest=="banco" else 4.0
		solo = null
		return
	if solo==null:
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
