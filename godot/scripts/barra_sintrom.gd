extends Node3D
## A shift only exists while the player is behind the counter. Logical pours
## land immediately, the props catch up before the glass crosses the bar.
const Props = preload("res://scripts/vaso_sintrom.gd")
const Fair = preload("res://scripts/feria_mazo.gd")
const NAMES := ["cola","orange","lime","ice_cube"]
const GUESTS := ["paca","arturito","asuncion","felipe","angelus"]
const MIX := Vector3(0.32,1.08,1.86)
const TARGET := Vector3(0.035,0.275,0.0)
var ui
var hall
var party
var props
var customer
var note
var hidden := []
var queue := []
var who := ""
var state := ""
var age := 0.0
var length := 0.0
var left := 0.0
var stock := [3,3,3,4]
var order := []
var glass := []
var rush := false
var change_at := -1.0
var replaced := -1
var extra := false
var gain := 0
var misses := 0
var result := ""
var message := ""
var message_end := 0.0
var last_button := -1
var pressed_at := -1.0
var ready_at := -1.0
var line_time := 0.0
var muttered := false
var boss_neck := Vector3.ZERO

func setup(panel) -> void:
	ui = panel
	hall = ui.q.scene
	party = ui.G.fiesta
	# Local +Z points from the customer to the barman. Between the till,
	# the stack of glasses and two stools, on the actual wooden counter.
	position = Vector3(-9.04,1.094,14.62)
	rotation.y = -PI/2
	for actor in [party.ezequiel]+party.of("barra"):
		if is_instance_valid(actor) and actor.visible and to_local(actor.global_position).length()<2.55:
			actor.hide()
			hidden.append(actor)
	props = Props.new()
	add_child(props)
	props.build()
	note = preload("res://scripts/murmullo.gd").new()
	note.width = 515
	note.outline_size = 15
	note.render_priority = 100
	note.outline_render_priority = 99
	note.hide()
	add_child(note)
	hall._inside(self)
	queue = GUESTS.duplicate()
	if party._disguised(): queue[4] = "josefa"
	if ui.q.done(): queue.shuffle()
	var more := queue.duplicate()
	more.shuffle()
	if more.front()==queue.back(): more.reverse()
	queue.append_array(more)
	_next()

func _restore() -> void:
	for n in hidden:
		if is_instance_valid(n): n.show()
	hidden.clear()
	if who in hall.cast: hall.cast[who].show()
	if is_instance_valid(customer):
		customer.hide()
		customer.queue_free()
	customer = null

func stop() -> void:
	if state=="boss" and is_instance_valid(party.ezequiel):
		party.ezequiel.neck.rotation = boss_neck
	_restore()
	hide()
	queue_free()

func _next() -> void:
	if who in hall.cast: hall.cast[who].show()
	if is_instance_valid(customer):
		customer.hide()
		customer.queue_free()
	who = queue[ui.step]
	if who in hall.cast: hall.cast[who].hide()
	var look: Dictionary = party.ANGELUS_LOOK if who=="angelus" else hall._look(who)
	customer = Fair.guest(self,who,Vector3(0.39,-1.094,-1.23),-0.13,look)
	hall._inside(customer)
	ui.cursor = 0
	ui.hits.clear()
	var mode: int = ui.mode
	var i: int = ui.step
	order = [randi_range(0,2),3]
	if mode==2 or (mode==1 and i%2==1):
		order.insert(1,(order[0]+randi_range(1,2))%3)
	rush = (mode==1 and i==3) or (mode==2 and i%3==1)
	change_at = 2.4 if (mode==1 and i in [2,6]) or (mode==2 and i in [2,3,5,8]) else -1.0
	length = (6.0 if rush else 10.0)-mode*0.65
	left = length
	ready_at = -1
	replaced = -1
	extra = false
	muttered = false
	last_button = -1
	result = ""
	message = ""
	gain = 0
	glass.clear()
	props.double = order.size()==3
	props.reset_cup()
	_phase("ask")
	_pose(0.0)

func _phase(id: String) -> void:
	state = id
	age = 0.0
	note.hide()
	line_time = 0.0
	ui.hits.clear()

func _say(words: String, seconds: float) -> void:
	note.text = words
	line_time = seconds

func _notice(words: String) -> void:
	message = words
	message_end = ui.t+1.15

func mismatch() -> int:
	for i in glass.size():
		if i>=order.size() or glass[i]!=order[i]: return i
	return -1

func action(k: int) -> void:
	if state=="boss":
		_end()
		return
	if state!="mix" or k<0 or k>5: return
	last_button = k
	pressed_at = ui.t
	ui.cursor = k
	if k==5:
		_serve("good" if order==glass else "wrong")
		return
	if k==4:
		if not glass.is_empty():
			glass.clear()
			props.empty()
			ready_at = -1
		message = ""
		return
	if stock[k]==0:
		stock[k] = 4
		props.refill(k)
		_notice(Loc.t("sin_bar_refill")%Loc.t("sin_"+NAMES[k]))
	elif glass.size()>=order.size():
		_notice(Loc.t("sin_bar_full"))
		Sfx.beep(190,0.1,1)
	else:
		glass.append(k)
		stock[k] -= 1
		message = ""
		var bad := mismatch()>=0
		props.pour(k,bad,stock[k]==0)
		if bad: Sfx.beep(222,0.12,1,-13,-95)
		if glass==order: ready_at = ui.t

func _change() -> void:
	change_at = -1
	replaced = order[0]
	order[0] = (replaced+2)%3
	if order[0]==order[1]: order[0] = (replaced+1)%3
	extra = not glass.is_empty()
	if extra:
		left += 2.0
		length += 2.0
	ready_at = ui.t if glass==order else -1
	message = ""
	_phase("change")
	var line: int = 3 if order[0]==1 and replaced!=2 else order[0]
	_say(Loc.t("sin_bar_changes")[line],2.25)
	Sfx.jingle([784,587],0.1)

func _serve(verdict: String) -> void:
	result = verdict
	if verdict=="good":
		ui.streak += 1
		gain = 2+int(rush)+int(left>4.0)+int(ui.streak>=3)
		ui.score += gain
	else:
		misses += 1
		ui.streak = 0
	_phase("tray")
	if ui.step+1==ui.total:
		ui._finish()

func _deliver() -> void:
	_phase("delivery")
	if result=="good":
		props.cash()
	else:
		Sfx.beep(250,0.23,1,-12,-141)
	if misses==2 and result!="good":
		_say("Ezequiel · "+Loc.t("sin_bar_boss")[0],3.2)
	elif who=="asuncion" and result!="good":
		_say(Loc.t("sin_bar_lines")[2],3.1)
	elif who=="felipe" and result=="timeout":
		_say(Loc.t("sin_bar_lines")[3],3.9)
	elif who=="angelus":
		_say(Loc.t("sin_bar_lines")[4],2.65)
	elif result!="good":
		_say(Loc.t("sin_bar_complaints")[int(result=="timeout")],2.15)

func _end() -> void:
	ui.close_bar()
	ui.page = "result"
	ui.cursor = 0
	ui.hits.clear()

func tick(dt: float) -> void:
	age += dt
	line_time = maxf(0,line_time-dt)
	hall.animate(dt)
	party._beat += dt*party.BPM/60.0
	for e in party.people:
		if e.kind=="baile": party._dancer(e,ui.G.player.p)
	props.tick(dt,ui.t)
	match state:
		"ask":
			if age>1.0:
				_phase("mix")
				if who in ["paca","arturito"]:
					_say(Loc.t("sin_bar_lines")[GUESTS.find(who)],2.8)
		"mix":
			left = maxf(0,left-dt)
			if left<=0:
				_serve("timeout")
			elif change_at>=0 and length-left>=change_at:
				_change()
			elif who=="felipe" and left<length*0.53 and not muttered:
				muttered = true
				_say(Loc.t("sin_bar_lines")[3],4.0)
		"change":
			if age>=2.25: _phase("mix")
		"tray":
			if not props.busy(): _deliver()
		"delivery":
			if age>1.2 and line_time<=0:
				if ui.step+1<ui.total:
					ui.step += 1
					_next()
					return
				if misses==0:
					_restore()
					props.hide()
					_phase("boss")
					boss_neck = party.ezequiel.neck.rotation
					note.width = 810
					ui.q.scene.shot("barra")
					_say(Loc.t("sin_bar_boss")[1],5.5)
				else:
					_end()
					return
		"boss":
			if line_time<=0:
				_end()
				return
	_pose(dt)

func _pose(dt: float) -> void:
	var g = ui.G
	var boss := state=="boss"
	if boss:
		var glance := smoothstep(0,0.38,age)*(1.0-smoothstep(0.78,1.28,age))
		party.ezequiel.neck.rotation = boss_neck.lerp(Vector3(0.23,-0.48,0.0),glance)
	else:
		var turn := smoothstep(0.12,0.95,age) if state=="ask" else 1.0
		var slide := smoothstep(0,0.55,age) if state=="delivery" else 0.0
		var eye := Vector3(-0.16,0.98,0.81).lerp(MIX,turn).lerp(Vector3(0.75,1.0,1.22),slide)
		var aim := Vector3(0.36,0.39,-1.08).lerp(TARGET,turn).lerp(Vector3(0.17,0.23,-0.66),slide)
		ui.q.frame(to_global(eye),to_global(aim),44.5)
		var wag := sin(age*12)*slide
		var good := result=="good"
		var reply := slide*smoothstep(0.43,0.88,age)
		props.cup.position.z = 0.18-0.60*slide+(0.0 if good else 0.34*reply)
		customer.hand_at = null
		customer.anim(false,dt,0)
		customer.inner.rotation.z = 0.025*sin(ui.t*3.1)
		customer.neck.rotation.x = wag*0.14 if good else 0.0
		customer.neck.rotation.y = 0.0 if good else wag*0.35
		if slide>0.1:
			customer.box_hands(Vector3(-0.50+0.35*slide,1.20,0.49+0.26*slide),Vector3(0.56,0.86,0.29))
	if line_time>0:
		var screen: Vector2 = g.cam.get_viewport().get_visible_rect().size
		var area := Rect2(screen*Vector2(0.28,0.106),screen*Vector2(0.39,0.012))
		if boss: area = Rect2(screen*Vector2(0.16,0.115),screen*Vector2(0.68,0.012))
		var anchor: Vector3 = (g.fiesta.ezequiel if boss else customer).global_position
		note.follow(g.cam,anchor+Vector3.UP*2.15,area,24.0)
	else:
		note.hide()
