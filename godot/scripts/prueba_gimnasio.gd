extends RefCounted
const CURL := Vector2(8.81,9.12)
const BENCH := Vector2(8.97,10.06)
const BIKE := Vector2(3.43,12.96)

func _place(g,q: Vector2) -> void:
	g.pool_visit._place(q)
	g.player.sync()

func _start(g,q: Vector2) -> bool:
	_place(g,q)
	g.interact()
	if g._ask==null:
		return false
	g._choose(0)
	return g.pool_visit.gym.active()

func _advance(gym,seconds: float) -> void:
	while seconds>0.00001 and gym.active():
		gym.tick(minf(seconds,0.04))
		seconds -= 0.04

func _event(g,key: String,down := true) -> void:
	var event := InputEventAction.new()
	event.action = key
	event.pressed = down
	if down:
		Input.action_press(key)
	else:
		Input.action_release(key)
	g._unhandled_input(event)

func _shot(t,g,key: String) -> void:
	var gym = g.pool_visit.gym
	gym.pose()
	gym.camera()
	gym.panel.queue_redraw()
	g.player.set_blink(0)
	var was: String = g.phase
	g.phase = "selfshot"
	await t._shot("gym_"+key)
	g.phase = was

func _reps(g,gym) -> void:
	for i in 12:
		if not gym.active() or gym.done>0:
			break
		if gym.mode=="curl":
			Input.action_press("interact")
			g.interact()
		for step in 90:
			if gym.recovery==0 and not gym.used and gym.in_zone():
				break
			gym.tick(0.04)
		if gym.mode=="curl":
			Input.action_release("interact")
			gym.tick(0.02)
		else:
			g.interact()
		if gym.mode!="bike":
			_advance(gym,0.57)
	_advance(gym,1.3)

func run(t,g,shots: bool) -> void:
	g.chavisca = false
	g.day_n = 3
	g.weekday = 1
	g.fondo_casa.ocio_quiet = true
	g.stats.erase("fisico")
	g.set_time(13)
	g.money = 9
	var p = g.world.climatizada.dentro
	g.stats[p.PASS_KEY] = {"start":3,"days":30}
	g._use_door(true,p)
	await t._frames(24)
	var b = p.bath
	var gym = b.gym
	var c = g.player
	t._check(gym!=null and p.bikes.size()==6 and not gym.active(),"Six fixed bikes, one indoor controller")
	var walk := preload("res://scripts/prueba_piscina_verano.gd").new()
	t._check(walk._walk(g,p,[[3,0],[3,11.51],[7.8,11.51],[7.8,9.12],[8.81,9.12]]),"Reception to machines without crossing furniture")
	t._check(gym.nearby(Vector2(2,7))=="" and gym.nearby(Vector2(13,9))=="" and gym.nearby(Vector2(6.7,2))=="","No offers through walls")
	_place(g,BIKE)
	g.interact()
	t._check(g._ask!=null and not gym.active(),"Offer before mounting")
	if g._ask==null:
		return
	g._choose(g._ask.options.size()-1)
	t._check(g.phase=="free" and not gym.active(),"Decline stays on foot")
	var ok := true
	for i in p.bikes.size():
		var bike = p.bikes[i]
		var at: Vector2 = bike.at+Vector2(-0.96,0)
		if not _start(g,at):
			ok = false
			break
		_advance(gym,1.9)
		gym.pose()
		ok = ok and gym.station==i and absf(c._fl.global_position.y-bike.pedals[0].global_position.y-0.147)<0.005
		ok = ok and c._hr.global_position.distance_to(bike.root.to_global(Vector3(-0.29,1.388,-0.342)))<0.005
		gym.stop(true)
		ok = ok and at.distance_to(b._at())<0.01 and c.inner.rotation.length()<0.01
	t._check(ok,"All six bikes meet pedals and grips, then restore exact position")
	if not _start(g,BIKE):
		t._check(false,"Mount for set")
		return
	await t._frames(26)
	g.interact()
	t._check(gym.repeats==0 and not g.stats.has("fisico"),"No free points on mount")
	_advance(gym,gym.ready+0.2)
	g.interact()
	t._check(gym.used and gym.repeats==0,"Early pedal consumes this turn")
	_advance(gym,0.77)
	g.interact()
	t._check(gym.repeats==0,"Button mashing cannot correct the same revolution")
	_advance(gym,1.26)
	for i in 40:
		if gym.in_zone() and not gym.used:
			break
		gym.tick(0.04)
	if shots:
		await _shot(t,g,"bici")
	_event(g,"interact")
	_event(g,"interact",false)
	t._check(gym.repeats==1 and g.fisico.remaining()==24,"Action button credits one stroke")
	var saved: float = gym.phase
	g.map_open = true
	_advance(gym,1)
	g.map_open = false
	t._check(is_equal_approx(gym.phase,saved),"Map freezes set")
	_reps(g,gym)
	t._check(not gym.active() and g.stats.fisico.trained==9 and g.money==9,"Nine strokes count with no extra charge")
	if not _start(g,CURL):
		t._check(false,"Weights available")
		return
	await t._frames(24)
	_advance(gym,gym.ready+0.1)
	_event(g,"interact")
	_advance(gym,1.31)
	_event(g,"interact",false)
	t._check(gym.repeats==0 and gym.recovery>0,"Overholding earns nothing")
	_advance(gym,0.6)
	var was_touch: bool = Touch.on
	var was_pad: bool = Controls.pad
	Touch._show(true)
	var actions: Array = Touch._wanted().map(func(button): return button[1])
	t._check(actions.has("handbrake") and actions.has("interact") and not actions.has("punch"),"Touch has lift and exit")
	Touch._send("interact",true)
	await t._frames(2)
	t._check(gym.held,"Touch press starts raising the weight")
	_advance(gym,maxf(0,0.96-gym.phase/0.78))
	if shots:
		await _shot(t,g,"mancuernas")
	Touch._send("interact",false)
	await t._frames(2)
	gym.tick(0.016)
	Touch._show(was_touch)
	Controls.pad = was_pad
	Controls.device_changed.emit()
	t._check(gym.repeats==1 and gym.recovery>0,"Release on green scores once")
	_advance(gym,0.58)
	t._check(gym.side==0,"Arms alternate")
	_reps(g,gym)
	t._check(not gym.active() and g.stats.fisico.trained==9 and g.stats.fisico.lifted==8,"Eight dumbbell curls")
	if not _start(g,BENCH):
		t._check(false,"Bench available")
		return
	await t._frames(24)
	_advance(gym,gym.ready+1.4)
	t._check(gym.in_zone(),"Bar reaches the green zone on descent")
	if shots:
		await _shot(t,g,"banco")
	g.interact()
	g.interact()
	t._check(gym.repeats==1 and gym.earned==2 and gym.recovery>0,"Bar must return before another lift")
	_advance(gym,0.6)
	_reps(g,gym)
	t._check(not gym.active() and g.stats.fisico.trained==9 and g.stats.fisico.lifted==8+gym.earned and g.stats.fisico.strength==g.stats.fisico.lifted and g.stats.fisico.stamina==9,"Bike gives stamina, weights strength")
	g.fisico.train(25,true)
	g.interact()
	t._check(g._ask==null and not gym.active(),"No more sets after cap")
	if g.dlg!=null:
		await t._skip_dialog(false)
	g.day_n += 1
	g.fisico.new_day()
	for i in 24:
		g.fisico.distance(4.0,g.fisico.SWIM)
	t._check(g.fisico.remaining()==1 and g.fisico.remaining(true)==25,"Swimming spends no weights")
	g.fisico.train(24,true)
	g.stats.fisico.strength = 99
	g.stats.fisico.excess = 1
	_start(g,BENCH)
	t._check(gym.goal==1,"Final point shortens set")
	_advance(gym,2.8)
	g.interact()
	gym.pose()
	t._check(c.physique=="mazao" and gym.earned==1 and g.stats.fisico.excess==1 and g.stats.fisico.strength==100,"One remaining point, shape changes mid-press")
	_advance(gym,1.3)
	g.day_n += 1
	g.fisico.new_day()
	g.hud.toast("")
	_start(g,BIKE)
	_advance(gym,2.3)
	g.interact()
	_event(g,"handbrake")
	_event(g,"handbrake",false)
	t._check(not gym.active() and g.fisico.remaining()==24 and b._at().distance_to(BIKE)<0.01,"Leaving mid-set keeps completed strokes only")
	var all_fit := true
	for build in ["thin","normal","stout","ternesco","mazao"]:
		g.stats.erase("fisico")
		g.look_sel[16] = {"thin":1,"stout":2}.get(build,0)
		g._apply_look()
		if build in ["ternesco","mazao"]:
			var d: Dictionary = g.fisico._record()
			d.physique = build
			d.excess = 100 if build=="ternesco" else 0
			d.strength = 100 if build=="mazao" else 0
			g._apply_look()
		for spot in [BIKE,CURL,BENCH]:
			if not _start(g,spot):
				all_fit = false
				continue
			_advance(gym,1.5)
			for k in 7:
				gym.phase = k/6.0
				gym.turn = gym.phase
				gym.pose()
				all_fit = all_fit and c._fr.global_position.is_finite() and c._hl.global_position.is_finite()
				if gym.mode=="press":
					all_fit = all_fit and c._hr.global_position.distance_to(gym.weights[0].to_global(Vector3(0.58,0,0)))<0.01
				if gym.mode=="curl":
					all_fit = all_fit and c._hl.global_position.distance_to(gym.weights[0].global_position)<0.01
			if shots and build in ["ternesco","mazao"]:
				gym.ready = 2.0
				await t._frames(23)
				gym.ready = 0
				gym.phase = 0.76
				gym.turn = 0.76
				await _shot(t,g,build+"_"+gym.mode)
			_event(g,"handbrake")
			_event(g,"handbrake",false)
			all_fit = all_fit and not gym.active() and gym.weights.is_empty() and c._fr.rotation.length()<0.01 and c.inner.rotation.length()<0.01
	t._check(all_fit,"Five builds on all stations, jump leaves and resets hands, feet and equipment")
	g.stats.erase("fisico")
	g._apply_look()
	var clothes: Dictionary = c.look.duplicate(true)
	b._change(1)
	_start(g,CURL)
	_advance(gym,1.5)
	g.set_time(22.1)
	await t._frames(10)
	t._check(not g.indoors and not gym.active() and b.gym==null and c.look==clothes and gym.panel==null and c.p.distance_to(p.out_spawn)<0.15,"Closing mid-set restores clothes and street")
	g.set_time(13)
	g._use_door(true,p)
	await t._frames(6)
	t._check(p.bikes.size()==6 and not b.gym.active() and b.gym!=gym,"Re-entry does not duplicate pedals or session")
	g._use_door(false,p)
