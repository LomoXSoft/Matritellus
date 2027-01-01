extends Node
## One resident on one personal Paseíto. His appointments and his races use
## the same actor. He is not part of the traffic loan pool.
const Machine = preload("res://scripts/supersonico.gd")
const Parts = preload("res://scripts/parts.gd")
const LOOK := {"top":4,"shirt":0xad3627,"hair":0xe2ddd1,"hair_style":10,"brow_color":0x665447,
	"brows":3,"eyes":2,"eye_color":0x4b3623,"nose":2,"face":4,"build":1.09,
	"skin":0xe7a977,"shoe_type":1,"shoes":0xfdf4df}
const ERRAND := [Vector2(90.8,533.9),Vector2(85.7,545),Vector2(78.12,558.8),
	Vector2(72.04,577.3),Vector2(77.29,580.52)]
const HOME := Vector2(70.49,574.1)
const SPINS := ["cristo","reina","plaza"]
var G
var n
var bike: Machine
var panel
var site := ""
var at := {}
var _before := ""
var _timer := 0.0
var _angle := 0.0
var _line := 0
var _leg := 0
var _dir := 1
var _rest := 0.0
var _mouth := 5.0
var _tire := 0.0
var _idling := 0.0
var _tracks := MultiMeshInstance3D.new()
var _last_axle := PackedVector3Array()
var _strip_count := 0

func setup(game) -> void:
	G = game
	name = "Maximiliano"
	process_priority = 118
	G.add_child(self)
	n = G._make_npc("maximiliano",LOOK.duplicate(),"old_m",HOME)
	n.state = "busy"
	n.still = true
	dress(n)
	bike = Machine.new()
	n.add_child(bike)
	bike.build(false)
	bike.stand.hide()
	var avenue := Vector2(-266.71,222.36)
	var walk = G.world.paseo
	at = {"cristo":walk.spot(69,walk.vc(69)),"reina":avenue,"plaza":G.world.plaza.spot(0.6,9.3),
		"recados":ERRAND[0],"centro":HOME}
	_make_tracks()
	_set_site("centro")

func setup_panel() -> void:
	panel = preload("res://scripts/copa_paseito.gd").new()
	G.hud.root.add_child(panel)
	panel.setup(self)

static func dress(who) -> void:
	var tube := Node3D.new()
	tube.name = "Canula"
	who.neck.add_child(tube)
	for s in [-1,1]:
		var points := [Vector3(0,1.306,0.507),Vector3(s*0.169,1.298,0.485),
			Vector3(s*0.323,1.32,0.401),Vector3(s*0.472,1.359,0.211),Vector3(s*0.516,1.393,0.026),
			Vector3(s*0.517,1.294,-0.044),Vector3(s*0.424,1.134,-0.053)]
		for j in points.size()-1:
			var a: Vector3 = points[j]
			var b: Vector3 = points[j+1]
			var m := Parts.part("cyl",Machine.HOSE,(a+b)*0.5,Vector3(0.014,a.distance_to(b)+0.01,0.014))
			m.quaternion = Quaternion(Vector3.UP,a.direction_to(b))
			tube.add_child(m)
		tube.add_child(Parts.part("cyl",Machine.HOSE,Vector3(s*0.03,1.328,0.51),Vector3(0.013,0.048,0.013)))
		# Thick, swept-down grey eyebrows.
		var brow = who._acc("box",0x5b4940,Vector3(s*0.179,1.563,0.459),Vector3(0.205,0.049,0.045))
		brow.rotation = Vector3(0,s*0.31,s*0.33)
	Parts.merge_under(tube)
	who.FigureLight.dress(who.inner)

func appointment() -> String:
	var market = G.eventos.get_event("mercao") if G.eventos!=null else null
	if market!=null and market.recao!=null and (market.recao.keeps_home(n.id) or (market.recao.who()==n.id and market.recao.stage()!="")):
		return "centro"
	var h: float = G.clock
	if h<8 or h>=22:
		return "centro"
	if h<12:
		return "recados"
	return "centro" if h<16 else daily_track()

func daily_track() -> String:
	return SPINS[posmod(G.day_n,SPINS.size())]

func race_site() -> String:
	# An observed rider can still be finishing yesterday's outing.
	return site if site in SPINS else daily_track()

func _set_site(next: String) -> void:
	site = next
	_strip_count = 0
	_tracks.multimesh.visible_instance_count = 0
	_last_axle.clear()
	_leg = 1
	_dir = 1
	_rest = 0
	_angle = 0
	_idling = 0
	n.p = at[site]+(Vector2.RIGHT*radius() if site in SPINS else Vector2.ZERO)
	n.home = n.p
	n.h = 1.15 if site=="centro" else 0
	pose(0,0,0,0)
	n.reset_physics_interpolation()

func radius() -> float:
	return 2.88 if site=="plaza" else (1.45 if site=="cristo" else 1.24)

func sync_site() -> void:
	if n.away or n.state!="busy" or G.target_npc==n or G.dlg!=null or G._ask!=null:
		return
	var next := appointment()
	if next!=site and not G.watching_spawn(n.p) and not G.watching_spawn(at[next]):
		_set_site(next)

func pose(dt: float, distance: float, steer: float, speed: float) -> void:
	n.y = 0
	n.sync()
	n.anim(false,dt,0,false)
	bike.position.y = n.vis.position.y
	if site=="cristo":
		bike.position.y = 0.063
	elif site=="plaza":
		bike.position.y = G.world.plaza.level+0.052-n.global_position.y
	bike.pose(distance,1.0,steer)
	bike.seat_rider(n,speed,dt)
	bike.running(dt,0,G.clock<7.5 or G.clock>20)
	n.neck.rotation.y = 0

func _errands(dt: float) -> void:
	var goal: Vector2 = ERRAND[_leg]
	var dir: Vector2 = n.p.direction_to(goal)
	n.h = rotate_toward(n.h,atan2(dir.x,dir.y),dt*4.25)
	if absf(angle_difference(n.h,atan2(dir.x,dir.y)))<0.7:
		n.p = n.p.move_toward(goal,2.52*dt)
	if n.p.distance_squared_to(goal)<0.002:
		if _leg==ERRAND.size()-1 or _leg==0:
			_dir *= -1
			_rest = 9.0
		_leg += _dir

func _donut(dt: float) -> void:
	var rad := radius()
	var step := dt*3.47/rad
	var next: Vector2 = at[site]+Vector2.from_angle(_angle+step)*rad
	if site=="reina":
		for car in G.cars:
			if car.p.distance_squared_to(next)<6.25:
				return
	_angle = fposmod(_angle+step,TAU)
	n.p = next
	n.h = -_angle-0.42
	if _angle<step:
		_rest = 2.6
	_tire -= dt
	if _tire<=0 and n.p.distance_to(G.player.p)<13:
		_tire = 2.8
		Sfx.noise(0.11,-25.0)

func _process(dt: float) -> void:
	if G.player==null or not G._booted or G.paused or G.phase not in ["free","play","talking"] or G.in_cutscene() or G.menu.visible or G.map_open:
		return
	if n.away or n.state in ["down","fly"]:
		bike.hide()
		return
	if n.state=="idle" and n.p.distance_to(n.home)<0.62:
		n.state = "busy"
		n.still = true
	if n.state!="busy":
		return
	bike.show()
	_timer -= dt
	if _timer<=0:
		_timer = 0.75
		sync_site()
	if G.indoors or n.p.distance_squared_to(G.player.p)>110*110:
		return
	var near: float = n.p.distance_to(G.player.p)
	var talking: bool = (G.dlg!=null and G.dlg.get("from")==n) or (G._ask!=null and G._ask.get("from")==n)
	# The gift pose temporarily owns both hands. Keep the rider seated and the scooter still.
	if talking and G.dlg!=null and G.dlg.has("delivery"):
		_idling = 1.5
		return
	if talking or near<2.55:
		_idling = 1.5
	else:
		_idling = maxf(0,_idling-dt)
	var old: Vector2 = n.p
	var turn := 0.0
	if _idling>0:
		n.h = rotate_toward(n.h,atan2(G.player.p.x-n.p.x,G.player.p.y-n.p.y),dt*4.6)
	elif _rest>0:
		_rest -= dt
	elif site in SPINS:
		_donut(minf(dt,0.05))
		turn = -0.54
	elif site=="recados":
		_errands(minf(dt,0.05))
	n.home = n.p
	var moved := old.distance_to(n.p)
	pose(dt,moved,turn,moved/maxf(0.001,dt))
	if turn!=0 and moved>0.001 and near<40:
		_tracks_step()
	else:
		_last_axle.clear()
	if near<13 and not talking and G.dlg==null and not n.is_barking():
		_mouth -= dt
		if _mouth<=0:
			var lines: Array = Loc.t("maxi_trompos" if site in SPINS else "maxi_recados")
			n.bark(lines[_line%lines.size()],3.1)
			n._label.position.y = 3.18
			n._label.pixel_size = 0.0071
			n._label.width = 550
			_line += 1
			_mouth = 14

# A short pair of tyre trails. Reuse the same 48 quads so that circling
# for an hour cannot displace the player's skid marks elsewhere in town.
func _make_tracks() -> void:
	var strip := QuadMesh.new()
	strip.orientation = PlaneMesh.FACE_Y
	strip.size = Vector2.ONE
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.115,0.10,0.082,0.38)
	rubber.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rubber.cull_mode = BaseMaterial3D.CULL_DISABLED
	strip.material = rubber
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = strip
	mm.instance_count = 48
	mm.visible_instance_count = 0
	_tracks.multimesh = mm
	_tracks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_tracks)

func _tracks_step() -> void:
	var rear := PackedVector3Array()
	for i in 2:
		var wheel: Vector3 = bike.wheels[i].global_position
		rear.append(wheel-Vector3.UP*(bike.TYRE-0.017))
	if _last_axle.is_empty():
		_last_axle = rear
		return
	if rear[0].distance_to(_last_axle[0])<0.24:
		return
	var mm := _tracks.multimesh
	for i in 2:
		var run := rear[i]-_last_axle[i]
		var b := Basis(Vector3.UP,atan2(run.x,run.z)).scaled_local(Vector3(0.093,1,run.length()+0.032))
		mm.set_instance_transform(_strip_count%48,Transform3D(b,(rear[i]+_last_axle[i])*0.5))
		_strip_count += 1
	mm.visible_instance_count = mini(48,_strip_count)
	_last_axle = rear

func talk(who) -> bool:
	if who!=n or G.coop or G.indoors or G.in_car!=null or G.recadera.riding:
		return false
	_before = G.phase
	n.tick_bark(30)
	var opts := []
	if G.side==null and not G.police.chasing and G.phone_call==null and G.sitting.is_empty() and not G.comida.faint:
		opts.append([Loc.t("maxi_reto")+" · "+Loc.t("maxi_pista_"+race_site()),_choose.bind("race")])
	opts.append([Loc.t("maxi_hablar"),_choose.bind("chat")])
	opts.append([Loc.t("maxi_salir"),_choose.bind("exit")])
	G.ask(n,n.shown_name(),Loc.t("maxi_hola"),opts)
	return true

func _choose(action: String) -> void:
	G.phase = _before
	G.talk_npc = null
	if action=="race":
		panel.open()
	elif action=="chat":
		G.talk_npc = n
		G._chat(n,{})
