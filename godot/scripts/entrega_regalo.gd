extends Node3D
## Presentation only. Inventory, friendship and the daily stamp are already saved
## before this node is created. Neither skipping nor removing it can pay twice.
const Prop = preload("res://scripts/objeto_regalo.gd")
const REPLY := 1.65
var G
var giver
var receiver
var prop := Prop.new()
var tier := 0
var elapsed := 0.0
var front := Vector3.ZERO
var giving: MeshInstance3D
var taking: MeshInstance3D
var supporting: MeshInstance3D
var hands := []
var rest := []
var last := []
var pitch := 0.0
var tilt := 0.0
var put_away := []
var finished := false

func start(game, n, id: String, taste: int) -> void:
	G = game
	giver = G.player
	receiver = n
	tier = taste
	name = "EntregaRegalo"
	# Follow the actors after their normal animation, like La Chiki's plate.
	process_physics_priority = 119
	prop.build(id)
	add_child(prop)
	prop.hide()
	G.dlg.delivery = self
	G.dlg.offering = true
	G.hud.handoff = self
	G.hud.dlg_slot.hide()
	G.add_child(self)

func _current() -> bool:
	return G.dlg!=null and G.dlg.get("delivery")==self

func _reveal() -> void:
	if G.hud.handoff==self: G.hud.handoff = null
	if _current() and G.dlg.erase("offering"):
		G.hud.dlg_slot.show()

func finish() -> void:
	if finished: return
	finished = true
	_reveal()
	if _current():
		G.dlg.erase("delivery")
	if is_instance_valid(receiver):
		if is_instance_valid(receiver.neck):
			receiver.neck.rotation.x -= pitch
			receiver.neck.rotation.z -= tilt
	for item in put_away:
		if is_instance_valid(item): item.show()
	for i in hands.size():
		if is_instance_valid(hands[i]) and hands[i].position.is_equal_approx(last[i]):
			hands[i].position = rest[i]
	hide()
	queue_free()

func _physics_process(dt: float) -> void:
	if finished: return
	if not _current() or not is_instance_valid(receiver) or not is_instance_valid(giver) or G.player!=giver \
			or receiver.away or not receiver.is_visible_in_tree() or receiver.state in ["fly","down"] \
			or giver.p.distance_to(receiver.p)>G.regalos.REACH or giver.is_knocked():
		finish()
		return
	if G.paused or G.menu.visible: return
	elapsed += dt
	if elapsed < 0.18: return
	if not hands.is_empty() and (not is_instance_valid(giving) or not is_instance_valid(taking) or not is_instance_valid(supporting)):
		finish()
		return
	_pose(elapsed)
	if elapsed>=REPLY: _reveal()

func _near_hand(actor) -> MeshInstance3D:
	return actor._hr if actor.inner.global_basis.x.dot(front)>0 else actor._hl

func _pose(t: float) -> void:
	var a: Vector3 = giver.inner.global_position
	var b: Vector3 = receiver.inner.global_position
	var across := (b-a)*Vector3(1,0,1)
	if across.length_squared()<0.01:
		if t>0.6: finish()
		return
	var axis := across.normalized()
	if hands.is_empty():
		front = Vector3(axis.z,0,-axis.x)
		if front.dot(G.cam.global_position-(a+b)*0.5)<0: front = -front
		giving = _near_hand(giver)
		taking = _near_hand(receiver)
		supporting = receiver._hl if taking==receiver._hr else receiver._hr
		hands = [giving,taking,supporting]
		for hand in hands:
			rest.append(hand.position)
		last = rest.duplicate()
		# Let the ordinary poses resume with their props as soon as the reply ends.
		for actor in [giver,receiver]:
			for item in [actor._handheld,actor._hr.get_node_or_null("Carpeta")]:
				if is_instance_valid(item) and item.visible: put_away.append(item)
		if receiver==G.gachitas.n and G.gachitas.spoon.visible:
			put_away.append(G.gachitas.spoon)
	for item in put_away:
		if is_instance_valid(item): item.hide()
	var ps: float = giver.inner.global_basis.y.length()
	var ns: float = receiver.inner.global_basis.y.length()
	var pull := smoothstep(0.18,0.40,t)
	var lift := smoothstep(0.36,0.80,t)
	var offer := smoothstep(0.76,1.10,t)
	var receive := smoothstep(1.26,REPLY,t)
	var size_k := lerpf(ps,ns,smoothstep(0.63,1.56,t))
	var reveal := smoothstep(0.32,0.53,t)
	var mood := sin(PI*smoothstep(1.53,2.22,t))
	var joy: float = [1.0,0.52,0.0,-0.36,-0.80][tier]
	var radius := prop.extent.x*0.5
	var low := minf(0.105,prop.extent.y*0.25)
	# Take it from the hip, bring it round in an arc, then hold it between both hands.
	# _hx includes the torso shape and the thickness of the clothes.
	var pocket := maxf(0.0,giver._hx-0.46)
	var extra := maxf(0.0,receiver._hx-0.46)
	var scooter: bool = receiver.id=="maximiliano"
	var hip := a+(front*(0.49+pocket)-axis*0.14+Vector3.UP*0.50)*ps
	var ready := a+(front*(0.34+pocket)+axis*0.52+Vector3.UP*0.82)*ps
	var side := 0.53 if scooter else 0.24+maxf(pocket,extra)*0.46
	var meet := a.lerp(b,0.5)+front*side+Vector3.UP*0.46*(ps+ns)
	var stretch := maxf(0.0,across.length()*0.5-0.96*size_k)
	# Across a counter the object covers the last gap, never stretching the hands.
	var bridge := smoothstep(1.06,1.31,t)
	var centre := hip.lerp(ready,lift)
	centre += (front*0.14+Vector3.UP*0.07)*sin(lift*PI)
	centre = centre.lerp(meet+axis*stretch*(bridge*2.0-1.0),offer)
	centre += Vector3.UP*stretch*0.28*sin(PI*bridge)
	# Bring it around the handlebars instead of through the basket.
	var lateral := 0.48 if scooter else 0.15+extra*0.60
	var forward := 0.565+radius*0.4-joy*0.045+extra
	var hold := b+(front*lateral-axis*forward+Vector3.UP*(0.78+joy*mood*0.115+0.009*sin(t*3.0)))*ns
	centre = centre.lerp(hold,receive)
	var angle := 0.15*sin(PI*lift)+0.085*mood*joy
	prop.global_transform = Transform3D(Basis.looking_at(front,Vector3.UP,true).rotated(front,angle).scaled(Vector3.ONE*maxf(0.001,size_k*reveal)),centre)
	if reveal>0 and not prop.visible:
		prop.show()
		prop.reset_physics_interpolation()
	var g_grip := centre-axis*(radius+0.075)*ps*reveal-Vector3.UP*low*ps
	var n_grip := centre+axis*(radius+0.075)*ns-Vector3.UP*low*ns
	var lower := centre-axis*radius*0.38*ns-Vector3.UP*(prop.extent.y*0.46+0.083)*ns-front*0.04
	var back := smoothstep(1.24,1.67,t)
	var reach := smoothstep(0.79,1.13,t)
	var free: Vector3 = giving.get_parent().to_global(rest[0])
	var start: Vector3 = taking.get_parent().to_global(rest[1])
	var palm: Vector3 = supporting.get_parent().to_global(rest[2])
	g_grip -= axis*maxf(0.0,(g_grip-a).dot(axis)-(0.83+pocket)*ps)
	n_grip += axis*maxf(0.0,(b-n_grip).dot(axis)-(0.83+extra)*ns)
	giving.global_position = free.lerp(g_grip,pull*(1.0-back))+front*0.11*sin(back*PI)
	taking.global_position = start.lerp(n_grip,reach)+Vector3.UP*0.055*sin(reach*PI)
	supporting.global_position = palm.lerp(lower,smoothstep(1.30,1.71,t))
	for i in hands.size(): last[i] = hands[i].position
	# A nod, a small appreciative lift, or a recoil. Leave the normal turn and blink intact.
	var nod := -0.10*sin(smoothstep(0.55,1.87,t)*PI)-maxf(0.0,joy)*0.14*mood
	var roll := minf(0.0,joy)*sin(2.0*PI*smoothstep(1.60,2.31,t))*0.16
	receiver.neck.rotation.x += nod-pitch
	receiver.neck.rotation.z += roll-tilt
	pitch = nod
	tilt = roll
