extends RefCounted
## La primera salida de Alemania, 5. El paso de la Loli conserva su número
## en la partida. Solo se desvía al portón si la Paca acaba de dar las llaves.
const Models = preload("res://scripts/modelos.gd")
const Car = preload("res://scripts/car.gd")
const Front = preload("res://scripts/casa_fachada.gd")
const DURATION := 3.45
var G
var parked := false
var farewell := 0.0
var front
var van: Node3D
var masks := []
var camera_ui := false

func _init(game) -> void:
	G = game

func pending() -> bool:
	return G.stats.get("gar_paca","")=="porton" and not G.chavisca and not G.coop and G.si>=0 and G.si<G.steps.size() and G.steps[G.si].id=="loli"

func _front():
	var house = G.garaje_casa.house
	return house.fronts[maxi(0,house.state)]

func _centre() -> float:
	return (Front.GATE if front.state<4 else Front.GARAGE).get_center().x

func _point(x: float,y: float,z: float) -> Vector3:
	return front.to_global(Vector3(_centre()+x,y,z))

# The real van waits behind the wall, outside the street and its physics.
func park() -> void:
	if parked or G.garaje_casa.panel==null or G.chavisca or G.coop: return
	var c = G.paca_car
	if G.in_car==c: return
	masks = [c.collision_layer,c.collision_mask]
	c.place(_front().spot(Front.GATE.get_center().x,-3.3),0.0)
	c.park()
	c.doze(true)
	c.collision_layer = 0
	c.collision_mask = 0
	c.hide()
	parked = true

func unpark() -> void:
	if not parked: return
	parked = false
	var c = G.paca_car
	c.collision_layer = masks[0]
	c.collision_mask = masks[1]
	c.show()
	c.place(G._paca_boot[0],G._paca_boot[1])
	c.park()

func reset() -> void:
	farewell = 0.0
	unpark()
	if is_instance_valid(van):
		_clean_shot()
	front = null

func accept() -> void:
	if G.garaje_casa.panel==null or G.chavisca or G.coop or G.stats.get("gar_paca","")=="hecho":
		G.hud.show_card(Loc.t("m1"),"")
		G._complete_step()
		if G.in_car!=G.paca_car: G.hud.toast(Loc.t("t_takecar"))
		return
	G.stats.gar_paca = "porton"
	G._complete_step()
	G._save(G.si)
	_question("keys",_show_gate)

func _question(key: String,after: Callable) -> void:
	var a: Array = Loc.t("gp_"+key)
	var buttons := []
	for i in 2:
		buttons.append([a[i+1],_reply.bind(G.phase,a[i+3],after)])
	var p = G.named.paca
	G.ask(p,p.shown_name(),a[0],buttons)

func _reply(phase: String,line: String,after: Callable) -> void:
	G.phase = phase
	var p = G.named.paca
	G.say(p.shown_name(),line,p.voice,after,p)

func _show_gate() -> void:
	front = _front()
	var p = G.named.paca
	var a: Array = Loc.t("gp_gate")
	G.escenas.talk(p.shown_name(),a,p.voice,[
		[_point(1.42,2.0,4.25),_point(0.55,1.8,3.5),_point(0.58,1.18,0.12),_point(0.45,1.38,0.12),2.3]
	],_how)

func _how() -> void:
	G.escenas.end()
	front = null
	_question("how",_van_joke)

func _van_joke() -> void:
	var p = G.named.paca
	G.say(p.shown_name(),Loc.t("gp_speed"),p.voice,_guide,p)

func _guide() -> void:
	G.hud.show_card(Loc.t("m1"),"")
	G._show_step()

func last_errand(after: Callable) -> void:
	_question("last",after)

func first_pick() -> bool:
	return parked and (pending() or G.steps[G.si].id=="paca") and not G.chavisca and not G.coop

func oil_trip() -> bool:
	return first_pick() or (not G.chavisca and not G.coop and G.steps[G.si].id=="loli")

# The Z15 should already be pointing up the street when control comes back.
func coop_direction(at: Vector2,along: Vector2) -> Vector2:
	return -along if along.dot(G.places.coop.p-at)<0.0 else along

# Model-only insert. Keep the actual vehicle in the free bay found by the
# garage. Neither the pavement nor the facade ever needs to lose collisions.
func depart() -> void:
	var c = G.paca_car
	front = _front()
	G.stats.gar_paca = "hecho"
	G._step_flag = ""
	if G.steps[G.si].id=="loli":
		G.target_npc = G.named.loli
	G._save(G.si)   # Also remember a first trip made before accepting the errand.
	G._show_step()
	c.hide()
	G.player.hide()
	camera_ui = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	van = Models.make_from(Models.SK,"z15",c.spec,c.paint)
	if c.metallic: Models.repaint("z15",van,c.paint,true)
	front.add_child(van)
	var driver := Car.rider(c.riders[0],true,float(van.get_meta("rider")))
	driver.position = van.get_meta("seat")
	van.add_child(driver)
	G.escenas.play([[_point(-0.85,1.04,5.55),_point(-3.15,1.38,5.2),
		_point(0,1.27,0.1),_point(0,1.06,2.25),DURATION]],_out)
	G.hud.fade.modulate.a = 1.0
	G.escenas.fade(0,0.28)
	Sfx.noise(0.46,-21)
	animate()

func animate() -> void:
	var t: float = G.escenas._t
	front.shutter.rotation.x = PI*0.5*smoothstep(0.14,1.35,t)
	var run := clampf((t-0.88)/2.57,0.0,1.0)
	var dist := 6.8*run*run*(1.9-0.9*run)
	van.position = Vector3(_centre(),0.012+0.022*sin(run*PI*3),-4.58+dist)
	van.rotation.x = 0.016*sin(run*PI*2)
	for wheel in van.get_meta("wheels"):
		wheel.rotation.x = dist/maxf(0.1,wheel.position.y)
	if t>DURATION-0.27:
		G.hud.fade.modulate.a = smoothstep(DURATION-0.27,DURATION,t)

func _clean_shot() -> void:
	front.shutter.rotation.x = 0.0
	van.hide()
	van.queue_free()
	van = null
	front = null
	G.paca_car.show()
	G.hud.play_ui.visible = camera_ui and not G.hud_hidden

func _out() -> void:
	_clean_shot()
	G.escenas.end()
	G.cam_yaw = G.paca_car.h
	G.hud.fade.modulate.a = 1.0
	G.escenas.fade(0,0.36)
	farewell = 4.4
	G.named.paca.bark(Loc.t("gp_bark").pick_random(),farewell)
