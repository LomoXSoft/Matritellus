extends RefCounted
## The same iron bench on the shop floor, at collection, and outside Maruja's.
const Bench = preload("res://scripts/plazoleta_arcos.gd")
const Seats = preload("res://scripts/asientos.gd")
const Photo = preload("res://scripts/cronista.gd")
const Parts = preload("res://scripts/parts.gd")
const Opening = preload("res://scripts/inauguracion.gd")
const Chara = preload("res://scripts/chara.gd")
var G
var at: Vector2
var front: Vector2
var along: Vector2
var permanent: StaticBody3D
var seated: Node3D
var ceremony: Node3D
var cast := {}
var hidden := []
var ribbon := []
var previous_view
var previous_player := true

func _init(game):
	G = game
	# Under the first barred window, clear of the door at 62% of the frontage.
	for h in MapData.houses:
		if h.id=="zaragoza_24":
			along = Vector2(h.u[0],h.u[1]).normalized()
			front = Vector2(-along.y,along.x)
			at = Vector2(h.o[0],h.o[1])+along*float(h.len)*0.33+front*0.39
			break

func _label(parent: Node3D,where: Vector3,line: String) -> void:
	var tag := Label3D.new()
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.text = line
	tag.font_size = 60
	tag.modulate = Color("ffe28a")
	tag.outline_size = 14
	tag.pixel_size = 0.0036
	tag.position = where
	parent.add_child(tag)

func folder(room) -> Node3D:
	var root := Node3D.new()
	room._hall.add_child(root)
	root.position = Vector3(0,2.025,room.D-1.42)
	var file := Node3D.new()
	root.add_child(file)
	preload("res://scripts/virginia.gd").papers(file)
	file.scale = Vector3.ONE*1.52
	file.rotation = Vector3(-0.49,PI,0.12)
	_label(root,Vector3.UP*0.46,Loc.t("as_carpeta_verde"))
	return root

func display_at(room) -> Vector2:
	return room.in_door+Vector2(0,10.48)

func display(room,price: int) -> Node3D:
	var b := Node3D.new()
	room.add_child(b)
	b.position = Vector3(0,0.035,10.93)
	b.rotation.y = PI
	Bench.iron_bench(b)
	_label(b,Vector3.UP*1.22,Loc.t("as_etiqueta") % price)
	return b

func parcel(p: Vector2) -> Node3D:
	var b := Node3D.new()
	G.add_child(b)
	b.position = MapData.at(p)
	Bench.iron_bench(b)
	for x in [-0.55,0.55]:
		b.add_child(Parts.part("box",0xdfbe82,Vector3(x,0.51,0.016),Vector3(0.13,0.083,0.5)))
	_label(b,Vector3.UP*1.22,Loc.t("as_banco"))
	return b

func approach() -> Vector2:
	return at+front*0.92

func _centre() -> Vector2:
	return at+front*0.08

func restore(installed: bool) -> void:
	_stand()
	if not installed:
		if is_instance_valid(permanent):
			permanent.collision_layer = 0
			permanent.hide()
			permanent.queue_free()
			permanent = null
			Seats.list = Seats.list.filter(func(s): return s.c.distance_to(_centre())>0.01)
		return
	if is_instance_valid(permanent) or front==Vector2.ZERO: return
	permanent = StaticBody3D.new()
	permanent.name = "BancoDeLaMaruja"
	G.add_child(permanent)
	permanent.position = MapData.at(at)
	permanent.rotation.y = atan2(front.x,front.y)
	Bench.iron_bench(permanent)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.7,0.76,0.46)
	shape.position.y = 0.38
	permanent.add_child(shape)
	Seats.add(_centre(),permanent.position.y+0.49,front,0.77)

func _stand() -> void:
	if not is_instance_valid(seated): return
	seated.hide()
	seated.queue_free()
	seated = null
	G.named.maruja.vis.show()

func seat_maruja() -> void:
	if not is_instance_valid(permanent): return
	var n = G.named.maruja
	var stop: bool = G.rondas._at.get("maruja",{}).get("kind")=="banco_maruja" and n.still and n.state=="idle" \
		and not n.away and not n.walker and n.p.distance_squared_to(approach())<0.7 and G.talk_npc!=n \
		and (G.sitting.is_empty() or G.sitting.p.distance_to(at)>1.2) and G.player.p.distance_squared_to(at)<1600
	if not stop:
		_stand()
		return
	if not is_instance_valid(seated):
		var who = Chara.new()
		seated = who.sit(n.look_data,false)
		who.free()
		n.add_child(seated)
	# Keep her navigation point on the accessible side of the solid seat.
	n.vis.hide()
	var pos := _centre()+along*0.33
	seated.global_position = Vector3(pos.x,permanent.position.y+0.11,pos.y)
	seated.global_rotation = Vector3(0,atan2(front.x,front.y),0)

func _actor(id: String,x: float,z: float,turn: float):
	var source = G.named[id]
	if source.visible and source.p.distance_to(at)<10.0:
		hidden.append(source)
		source.hide()
	var n = preload("res://scripts/npc.gd").new()
	n.look_data = source.look_data.duplicate()
	n.id = id
	n.name_key = source.name_key
	n.display_name = source.display_name
	n.voice = source.voice
	n.collision_layer = 0
	n.collision_mask = 0
	ceremony.add_child(n)
	n.setup(n.look_data)
	n.p = at+along*x+front*z
	n.global_position = MapData.at(n.p)
	n.h = atan2(front.x,front.y)+turn
	n.sync()
	cast[id] = n
	return n

func opening(after: Callable) -> void:
	restore(true)
	ceremony = Node3D.new()
	G.add_child(ceremony)
	previous_view = G.cam_fixed
	previous_player = G.player.visible
	G.player.hide()
	G.hud.toast("")
	G.hud.card_box.clear()
	# Keep a van parked in front of the bench from blocking the camera.
	for c in G.cars:
		if not is_instance_valid(c) or not c.visible: continue
		var d: Vector2 = c.p-at
		if absf(d.dot(along))<4.2 and d.dot(front)>0.0 and d.dot(front)<9.0:
			hidden.append(c)
			c.hide()
	var centre := MapData.at(at+front*0.84,0.75)
	var eye := centre+Vector3(front.x*6.0,2.07,front.y*6.0)
	G.cam_fixed = [eye,centre]
	G.cam_pos = eye
	G.cam_look = centre
	_actor("alcalde",-1.32,0.32,0.51)
	_actor("alcaldesa",1.33,0.32,-0.65)
	_actor("maruja",2.43,0.73,-1.03)
	_actor("tiburcia",-2.64,0.81,1.04)
	_actor("josefa",2.67,1.93,-1.99)
	var reporter = _actor("chema",-2.11,2.51,2.24)
	Photo.pose(reporter,Photo.dress(reporter),1.0)
	ribbon = Opening.ribbon(ceremony,at+front*0.99,along,2.05)
	_line(0,after)

func _line(i: int,after: Callable) -> void:
	if not is_instance_valid(ceremony): return
	var lines: Array = Loc.t("as_acto")
	if i>=lines.size():
		after.call()
		return
	if i==4:
		Sfx.beep(2400.0,0.04,2,-10.0)
		for k in [2,3]:
			G.create_tween().tween_property(ribbon[k],"rotation:x",1.48,0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		var flash := OmniLight3D.new()
		ceremony.add_child(flash)
		flash.position = cast.chema.global_position+Vector3.UP*1.4
		flash.light_energy = 7.0
		G.create_tween().tween_property(flash,"light_energy",0.0,0.18)
	var n = cast[lines[i][0]]
	G.say(n.shown_name(),lines[i][1],n.voice,_line.bind(i+1,after),n)

func close() -> void:
	_stand()
	if not is_instance_valid(ceremony): return
	G.cam_fixed = previous_view
	G.player.visible = previous_player
	ceremony.hide()
	ceremony.queue_free()
	ceremony = null
	for n in hidden:
		if is_instance_valid(n): n.show()
	hidden.clear()
	cast.clear()
	ribbon.clear()
	restore(G.stats.get("asuntos_fin",false))
