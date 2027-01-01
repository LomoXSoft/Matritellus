extends RefCounted
## Antes muerto que sencillo. The town's actual hearse and its driver stay
## wherever the player parked. Only the short inserts use scene actors.
const Indicator = preload("res://scripts/hud_indicadores.gd")
const Murmur = preload("res://scripts/murmullo.gd")
const V := "venancio"
const PAY := 150
const FRIENDSHIP := 15

var G
var car
var n
var _before := ""
var _kept := false
var _on_board := false
var _scene := false
var _ui_shown := false
var _officer
var _double
var _destination: Vector2
var _best := 0.0
var _midpoint := 0.0
var _sample := 0.0
var _speed := Vector2.ZERO
var _hit := 0.0
var _rough := 0.0
var _knocks := -1.0
var _knock_count := 0
var _revealed := false
var _speech
var _speech_t := 0.0
var _next_line := 0.0
var _bag := []
var comfort := 100.0
var answer := ""

func _init(game):
	G = game

func active() -> bool:
	return G.side!=null and G.side.get("id")=="sencillo"

func done() -> bool:
	return G.stats.has("sencillo_fin")

func available() -> bool:
	return G.folk.trust(V)>=40

func givers(free_hands: bool) -> Array:
	if not free_hands or done() or G.chavisca or G.coop or MapData.town!="" or not available(): return []
	if G.clock<8.0 or G.clock>=14.0: return []
	var who = G.named.get(V)
	# Distance culling hides his model, never his map marker.
	if not who or who.away or G.eventos.keeper_at(V): return []
	if who.p.distance_to(G.fiambre.tan_door()[1])>25.0: return []
	return [who]

func offer(who) -> bool:
	if who.id!=V or G.phase not in ["play","free"] or G.in_car!=null or G.phone_call!=null: return false
	if G.side!=null or G.in_mission() or G.comida.faint!=null or givers(true).is_empty(): return false
	_before = G.phase
	n = who
	G.talk_npc = n
	G.ask(n,n.shown_name(),Loc.t("ams_offer"),[
		[Loc.t("ams_title"),_start],[Loc.t("jg_charlar"),_chat],[Loc.t("jg_adios"),_back]])
	return true

func _back() -> void:
	G.talk_npc = null
	G.phase = _before
	G.comunidad.talk_over()

func _chat() -> void:
	_back()
	G._chat(n,{})

func _loan():
	# A hearse taken earlier and brought back is just as good.
	var bay: Vector2 = G.fiambre.spots().tanatorio.at
	for c in G.cars:
		if not is_instance_valid(c) or c.kind!="fiambre" or c==G.in_car: continue
		if not c.broken() and not c.flipped() and c.vel.length()<0.8 and c.p.distance_to(bay)<24.0:
			return c
	return null

func _start() -> void:
	car = _loan()
	if not car:
		G.say(n.shown_name(),Loc.t("ams_missing"),n.voice,_back,n)
		return
	_lines("ams_intro",["v","me","v","me","v"],_depart)

# Interleave speakers without taking input or skipping the player's turns.
func _lines(key: String,roles: Array,then: Callable,i := 0) -> void:
	if i==roles.size():
		then.call()
		return
	var line: String = Loc.t(key)[i]
	var more := _lines.bind(key,roles,then,i+1)
	match roles[i]:
		"me": G.say(Loc.t("ams_me"),line,"adult_m",more)
		"cop": G.say(Loc.t("ams_cop"),line,"adult_m",more,_officer)
		"box": G.say(Loc.t("ams_box"),line,n.voice,more)
		"v": G.say(n.shown_name(),line,n.voice,more,_double if _scene else n)

func _depart() -> void:
	_back()
	if G.side!=null or done() or not is_instance_valid(car): return
	G.side = {"id":"sencillo","stage":"","who":V}
	G.venancio.interrupt()
	G.paseos.interrupt(n)
	G.paseos.untether(n)
	G.paseos.horarios.clear(V)
	G.paseos.settle(n)
	n.tick_bark(30.0)
	n.away = true
	n.hide()
	_kept = car.get_meta("keep",false)
	car.set_meta("keep",true)
	_speech = Murmur.new()
	_speech.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_speech.width = 590
	car.add_child(_speech)
	_speech.hide()
	_speech_t = 0.0
	_on_board = false
	comfort = 100.0
	answer = ""
	_hit = 0.0
	_rough = 0.0
	_knocks = -1.0
	_knock_count = 0
	_revealed = false
	_bag.clear()
	_destination = G.world.cementerio.map_at(-14.0,78.0)
	_best = car.p.distance_to(_destination)
	_midpoint = _best*0.52
	G.hud.show_card(Loc.t("ams_title"),"")
	_step("coche")

func _step(stage: String) -> void:
	G.side.stage = stage
	G.marcas.sync_hours()
	show()

func objective() -> String:
	if done(): return Loc.t("log_done")
	if not active(): return Loc.t("ams_available")
	if not _on_board: return Loc.t("ams_obj_coche")
	return Loc.t("ams_obj_"+G.side.stage)

func show() -> void:
	if not active() or not is_instance_valid(car) or _scene: return
	G.hud.set_objective(G._tag(),objective())
	if not _on_board: G.set_target(car.p,true)
	elif G.side.stage=="control": G.set_target(null,false)
	else: G.set_target(_destination,true)

func _meter() -> void:
	var ink := Color("34735b") if comfort>=67 else (Color("a6601c") if comfort>=34 else Color("ad3741"))
	G.hud.meter_slot.gauge(Indicator.Kind.COFFIN,Loc.t("ams_meter"),comfort/100.0,ink)

func speaking() -> bool:
	return is_instance_valid(_speech) and _speech.visible

func _bark(line: String,seconds := 3.2) -> void:
	_speech.text = line
	_speech_t = seconds
	_next_line = seconds+randf_range(6.0,11.0)

func _mutter(key: String) -> void:
	if _bag.is_empty():
		_bag = Loc.t(key).duplicate()
		_bag.shuffle()
	_bark(_bag.pop_back())

func _voice(dt: float) -> void:
	_speech_t -= dt
	_next_line -= dt
	if _knocks>=0.0:
		_knocks += dt
		if _knock_count<3 and _knocks>=0.24*_knock_count:
			Sfx.beep(115,0.12,1,-7,-58)
			Sfx.noise(0.055,-21)
			_knock_count += 1
			G.shake = maxf(G.shake,0.085)
			_bark(Loc.t("ams_knock").repeat(_knock_count).strip_edges(),1.0)
		if _knocks>=1.05:
			_revealed = true
			_knocks = -1.0
			_bark(Loc.t("ams_lid"),4.0)
	elif _revealed and _next_line<=0 and car.vel.length()>2.0 and G.side.stage!="control":
		_mutter("ams_return" if G.side.stage=="vuelta" else "ams_drive")
	if _speech_t<=0:
		_speech.hide()
		return
	var pos: Vector3 = car.to_global(Vector3(0,2.1,0.4 if G.side.stage=="vuelta" else -0.85))
	if G.car_cam==1: pos = G.cam.to_global(Vector3(0,0.42,-1.7))
	var frame: Vector2 = G.cam.get_viewport().get_visible_rect().size
	_speech.follow(G.cam,pos,Rect2(frame*Vector2(0,0.23),frame*Vector2(1,0.47)),24.0)

func crash(c,impact: float) -> void:
	if c!=car or c!=G.in_car or _scene or _hit>0 or impact<3.0: return
	_hit = 0.75
	_lose(clampf((impact-2.0)*1.6,4.0,30.0),"ams_impact")

func _lose(amount: float,key: String) -> void:
	comfort = maxf(0.0,comfort-amount)
	if not _revealed and _knocks<0: _knocks = 0.0
	if _revealed and _speech_t<=0 and _rough<=0:
		_bark(Loc.t(key).pick_random())
	_rough = 2.3

# Sample horizontal acceleration over a short interval, independent of FPS.
# Only new ground towards the destination recovers comfort, never idling.
func _drive(dt: float,remaining: float) -> void:
	_hit -= dt
	_rough -= dt
	_sample += dt
	if _sample<0.18: return
	var v: Vector2 = car.vel
	var brake := (_speed.length()-v.length())/_sample
	var turn := absf(_speed.normalized().cross(v))/_sample
	var gained := maxf(_best-remaining,0.0)
	_best = minf(_best,remaining)
	if _hit<=0:
		if brake>5.8 or turn>6.0:
			_lose(minf(7.5,(maxf(brake,turn)-4.5)*_sample*1.35),"ams_brake" if brake>turn else "ams_turn")
		elif _rough<=0 and brake<3.0 and turn<3.4 and v.length()>1.0:
			comfort = minf(100.0,comfort+minf(gained,v.length()*_sample)*0.035)
	_speed = v
	_sample = 0.0

func tick(dt: float,_pp: Vector2) -> void:
	if not active() or _scene: return
	if not is_instance_valid(car):
		_fail(false)
		return
	if car.flipped() or car.broken():
		_fail(car.flipped())
		return
	var driving: bool = G.in_car==car
	if driving!=_on_board:
		_on_board = driving
		_speed = car.vel
		_sample = 0.0
		if driving:
			if G.side.stage=="coche": G.side.stage = "ida"
			if G.side.stage=="vuelta": _passenger()
		else:
			_speech.hide()
			G.hud.meter_slot.hide()
		show()
	if not driving: return
	var remaining: float = car.p.distance_to(_destination)
	_drive(dt,remaining)
	if not _revealed and _knocks<0 and car.p.distance_to(G.fiambre.tan_door()[1])>32.0:
		_knocks = 0.0
	_voice(dt)
	if _revealed: _meter()
	if G.dlg!=null or G._ask!=null or G.phone_call!=null or G.police.chasing or G.cine_lock: return
	if G.side.stage=="ida" and _revealed and remaining<=_midpoint:
		_step("control")
		Sfx.beep(880,0.35,1,-10,330)
		G.hud.toast_warning(Loc.t("ams_stop"),4.0)
	if car.vel.length()>0.85 or car.airborne(): return
	match G.side.stage:
		"control": _control()
		"cementerio":
			if remaining<12.0: _cemetery()
		"vuelta":
			if remaining<12.0: _home()

func _begin_scene() -> void:
	_scene = true
	_ui_shown = G.hud.play_ui.visible
	_before = G.phase
	G.phase = "talking"
	G._reset_car_idle()
	G.hud.play_ui.hide()
	G._stop_air_cine(true)
	_speech.hide()
	_speech_t = 0.0
	G.hud.meter_slot.hide()
	G.set_target(null,false)
	car.set_speed(Vector2.ZERO)
	car.park()

func _shot(eye: Vector2,focus: Vector2,high := 2.0,level := 1.15) -> void:
	var a := MapData.at(eye,high)
	var b := MapData.at(focus,level)
	G.escenas.play([[a,a.lerp(b,0.055),b,b,3.0]])

func _end_scene() -> void:
	if not _scene: return
	_scene = false
	G.escenas.end()
	G.hud.play_ui.visible = _ui_shown
	_officer = null
	_double = null
	_speed = Vector2.ZERO
	_sample = 0.0
	G.cam_yaw = car.h if is_instance_valid(car) else G.player.h
	_back()

func _forward() -> Vector2:
	return Vector2(sin(car.h),cos(car.h))

func _actor(look: Dictionary,voice: String,at: Vector2,facing: Vector2):
	var actor = G.escenas.extra(look,voice,at,atan2(facing.x,facing.y))
	# Keep the marks in this shot. Street AI would otherwise turn them to
	# the parked car or have the guard cross himself at the hearse.
	actor.state = "busy"
	actor.scene_idle = true
	return actor

func _control() -> void:
	_begin_scene()
	var front := _forward()
	var side := Vector2(front.y,-front.x)
	var pos: Vector2 = car.p+side*1.72+front*0.68
	_officer = _actor(G.officer_look("tricornio"),"adult_m",pos,-side+front*0.18)
	_shot(car.p+side*0.36+front*4.9,car.p-side*0.43+front*0.48,1.72,0.83)
	_lines("ams_check",["cop","cop","box","cop","box"],_choice)

func _choice() -> void:
	G.hud.answers_left = true
	G.ask(_officer,Loc.t("ams_cop"),Loc.t("ams_question"),[
		[Loc.t("ams_opt_a"),_reply.bind("a")],
		[Loc.t("ams_opt_b"),_reply.bind("b")],
		[Loc.t("ams_opt_c"),_reply.bind("c")]])

func _reply(code: String) -> void:
	if not active() or not _scene or answer!="": return
	answer = code
	match code:
		"a": comfort = minf(100.0,comfort+10)
		"b": comfort = maxf(0.0,comfort-10)
		"c": comfort = minf(100.0,comfort+5)
	_lines("ams_reply_"+code,["cop","box","cop"] if code!="c" else ["box","cop","box"],_clear)

func _clear() -> void:
	_end_scene()
	_next_line = 6.0
	_step("cementerio")
	G.hud.toast(Loc.t("ams_result_"+answer),3.7)

func _cemetery() -> void:
	_begin_scene()
	var front := _forward()
	var side := Vector2(front.y,-front.x)
	var tail: Vector2 = car.p-front*3.26
	_double = _actor(n.look_data,n.voice,tail,side-front*0.45)
	_shot(tail+side*3.9-front*2.7,tail+front*0.8)
	_lines("ams_unload",["v"],_plot)

func _plot() -> void:
	# Two feet on the cross walk, not on the graves or through the narrow gate in the car.
	var cm = G.world.cementerio
	var path: Vector2 = cm.map_at(26.0,84.2)
	var across: Vector2 = cm.ex
	var forward := Vector2(-across.y,across.x)
	_double.p = path+across*0.89
	_double.home = _double.p
	_double.h = atan2(-across.x+forward.x*0.8,-across.y+forward.y*0.8)
	_double.sync()
	_double.reset_physics_interpolation()
	_actor(G.player.look,"adult_m",path-across*0.89,across+forward*0.75)
	_shot(path+forward*4.8+across*0.38,path,2.65,0.96)
	_lines("ams_plot",["v","me","v","me","v","v"],_return_trip)

func _passenger() -> void:
	# Leave the top hat on the parcel shelf, not through the roof.
	var look: Dictionary = n.look_data.duplicate()
	look.erase("hat")
	car.seat(look,1)

func _return_trip() -> void:
	_end_scene()
	_passenger()
	_destination = G.fiambre.tan_door()[0]
	_best = car.p.distance_to(_destination)
	_next_line = 6.0
	_bag.clear()
	_step("vuelta")

func _home() -> void:
	_begin_scene()
	var front := _forward()
	var side := Vector2(front.y,-front.x)
	_shot(car.p+front*3.78-side*1.35,car.p+front*0.65,1.46,0.94)
	G.say(n.shown_name(),Loc.t("ams_final_good" if comfort>=67 else "ams_final_bad"),n.voice,_finish)

func _finish() -> void:
	if not active() or done() or G.side.stage!="vuelta" or answer=="": return
	var tip := roundi(comfort)
	G.stats.sencillo_fin = {"control":answer,"confort":tip}
	abort()
	G.money += PAY+tip
	G.folk.add(V,FRIENDSHIP)
	G.garaje_casa.grant("fiambre")
	G._refresh_counts()
	G.chismes.mission_over("sencillo")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
	G.hud.show_card(Loc.t("ams_title"),Loc.t("ams_reward")%[PAY,tip,FRIENDSHIP])
	G.hud.toast(Loc.t("ams_garage"),6.0)
	Sfx.jingle([392,494,587,784],0.13)

func _fail(roll: bool) -> void:
	var actor = n
	var c = car
	abort()
	if roll and is_instance_valid(actor) and is_instance_valid(c):
		var back := -Vector2(sin(c.h),cos(c.h))
		G.paseos._put(actor,c.p+back*2.68)
		actor.state = "fly"
		actor.vel = back*4.5+c.vel*0.4
		actor.vy = 6.8
		actor.y = 1.35
		actor.spin = 8.0
		G.rondas._at[V] = {"kind":"return","p":actor.p,"until":0.0}
		actor.bark(Loc.t("ams_fly"),4.5)
	G._show_step()
	G.hud.toast_warning(Loc.t("ams_failed" if roll else "ams_broken"),4.0)

func abort() -> void:
	if not active(): return
	_end_scene()
	if is_instance_valid(_speech): _speech.queue_free()
	_speech = null
	if is_instance_valid(car):
		if G.side.stage=="vuelta": car.seat({},1)
		if not _kept: car.remove_meta("keep")
	G.side = null
	G.hud.meter_slot.hide()
	G.set_target(null,false)
	if is_instance_valid(n):
		G.rondas.bring_home(n)
		n.away = false
		n.show()
	car = null
	n = null
	G.marcas.sync_hours()
