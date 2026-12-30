extends "res://scripts/obra.gd"
## Staged in front of the real arcades. All models belong to Escenas, including
## the stove and the dog. Skipping/loading never moves a scheduled neighbour.
const Easel = preload("res://scripts/caballete_chiki.gd")
const Pan = preload("res://scripts/lumbre.gd")
const Dog = preload("res://scripts/croqueta.gd")
const COLOURS := [0xd94353,0xffc549,0x208684,0xf28b5b,0x5780b8]
var G
var art: Easel
var pan: Pan
var spoon: Node3D
var dog: Dog
var stars := {}
var crowd := []
var time := 0.0
var finish: Callable

func _flags() -> void:
	for s in [-1,1]:
		drum(Vector3(s*5.25,0,-0.65),0.19,0.16,0.19,0x48564a)
		drum(Vector3(s*5.25,0.18,-0.65),0.04,0.04,3.04,0x72482c)
	var a := Vector3(-5.25,3.16,-0.65)
	for i in 28:
		var x := 10.5*(i+1)/28.0-5.25
		var b := Vector3(x,2.77+0.39*pow(x/5.25,2),-0.65)
		bar(a,b,0.016,0.016,0x553229)
		tri(a.lerp(b,0.08),a.lerp(b,0.92),a.lerp(b,0.5)+Vector3(0,-0.36,0.06),COLOURS[i%5],Vector3.BACK)
		a = b
	_commit()

func _actor(id: String,x: float,z: float,yaw: float):
	var n = G.named.get(id)
	var saved: Dictionary = G.stats.get("expo_cast",{}).get(id,{})
	var look: Dictionary = G.gacha.look_of(id)
	if look.is_empty(): look = saved.get("look",{})
	var voice: String = n.voice if is_instance_valid(n) else saved.get("voice","adult_f" if G.comunidad.female(id) else "adult_m")
	var f = G.escenas.extra(look.duplicate(),voice,spot(x,z),rotation.y+yaw)
	G.gacha.dress_portrait(f,id)
	if id=="luis": G.dress_luis(f)
	f.state = "busy"
	f.scene_idle = true
	stars[id] = f
	return f

func start(game,work: String,guests: Array,then: Callable) -> void:
	G = game
	finish = then
	# Use the other half of the forecourt, out of sight of her everyday easel.
	var local: Vector3 = G.world.plaza.to_local(G.named.chiki.global_position)
	transform = G.world.plaza.transform.translated_local(Vector3(-8.5 if local.x>0 else 8.5,0,3.75))
	position.y = MapData.foot(spot(0,0))
	_flags()
	var works := [work,"ch_molino","ch_patos","ch_fresca","ch_tute","ch_vareo","ch_gachas"]
	for i in works.size():
		var x := 1.53*ceilf(i/2.0)*(-1 if i%2 else 1)
		var frame := Easel.new()
		add_child(frame)
		frame.position = Vector3(x,0,x*x*0.022)
		frame.rotation.y = PI-x*0.072
		frame.scale = Vector3.ONE*(1.25 if i==0 else 1.0)
		frame.setup(null,works[i],false)
		frame.exhibit(works[i],false)
		if i==0:
			art = frame
			art.red_dot.position = Vector3(0.39,1.405,-0.024)
			art.red_dot.scale *= 1.35
	# A quiet look at the paintings before cutting to the full square.
	var focus := to_global(Vector3(0,1.29,0.15))
	G.escenas.play([[to_global(Vector3(-2.2,2.06,6.85)),to_global(Vector3(0,1.64,6.15)),
		focus,focus,2.8]],_welcome.bind(guests))

func _welcome(guests: Array) -> void:
	_actor("chiki",-1.22,1.22,0.7)
	var cook = _actor("gachitas",1.24,1.22,-0.78)
	spoon = Pan.spoon(cook.inner)
	pan = Pan.new()
	add_child(pan)
	pan.position = Vector3(1.09,0,2.36)
	pan.serve(1)
	dog = Dog.new()
	G.add_child(dog)
	G.escenas.extras.append(dog)
	dog.reset_at(spot(-0.25,2.25),spot(1.1,2.95))
	dog.position.y = MapData.foot(dog.p)
	dog.reset_physics_interpolation()
	var places := [[-2.57,1.74,0.98],[2.67,1.74,-0.96],[-3.73,2.32,1.2]]
	for id in guests:
		if stars.has(id): continue # Gachitas may be invited. He's already at the pan.
		var p: Array = places[crowd.size()]
		crowd.append(_actor(id,p[0],p[1],p[2]))
	var neighbours := [[3.92,1.8,-1.7,"old_m"],[4.84,2.85,-1.4,"adult_f"],[3.18,3.05,-1.95,"kid"],
		[-4.87,1.87,2.8,"adult_m"],[-4.59,3.49,2.0,"old_f"],[-2.92,3.37,2.35,"adult_f"]]
	for p in neighbours:
		var neighbour = G.escenas.extra(G._neighbour_look(p[3]),p[3],spot(p[0],p[1]),rotation.y+p[2])
		neighbour.state = "busy"
		neighbour.scene_idle = true
		crowd.append(neighbour)
	_line(0)

func _shot(eye: Vector3,focus: Vector3,advance: float) -> Array:
	var a := to_global(eye)
	var b := to_global(focus)
	return [a,a+(b-a).normalized()*advance,b,b,3.0]

func _line(i: int) -> void:
	var lines: Array = Loc.t("expo_final")
	if i>=lines.size():
		finish.call()
		return
	var id := "chiki" if i%2==0 else "gachitas"
	var shot := _shot(Vector3(0,1.93,4.34),Vector3(0,1.12,1),0.15)
	if i<2:
		shot = _shot(Vector3(0,4.35,9.7),Vector3(0,0.31,1.4),0.1)
	elif i==2:
		art.red_dot.show()
		shot = _shot(Vector3(0,1.55,2.03),Vector3(0,1.17,0.08),0.12)
	elif i==4:
		G.escenas.cheer(crowd)
	var n = G.named[id]
	G.escenas.talk(n.shown_name(),[lines[i]],n.voice,[shot],_line.bind(i+1))
	G.dlg["from"] = stars[id]

func _process(dt: float) -> void:
	if not is_instance_valid(pan) or G.paused: return
	time += dt
	var cook = stars.gachitas
	var hand := Vector3(0.43+0.07*cos(time*2.35),0.84,0.32)
	cook._hr.position = hand
	spoon.position = hand
	var tip: Vector3 = cook.inner.to_local(pan.to_global(Vector3(0.18*cos(time*2.35),0.62,0.13*sin(time*2.35))))
	var reach := tip-hand
	spoon.basis = Basis(Quaternion(Vector3.UP,reach.normalized())).scaled_local(Vector3(1,reach.length()/0.65,1))
	pan.simmer(time,true)
	dog.pose_at(dt,0,true)
