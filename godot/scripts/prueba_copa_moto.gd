extends RefCounted

const Cup = preload("res://scripts/copa_mototruca.gd")
const Home = preload("res://scripts/prueba_garaje_casa.gd")

func _shot(t,id: String) -> void:
	if t.shots:
		await t._shot("copa_moto_"+id)

func _conversation(t,g,id: String) -> void:
	if not t.shots:
		return
	var moving: bool = g.is_physics_processing()
	g.set_physics_process(false)
	var cam: Camera3D = g.cam
	var pose := cam.global_transform
	var fov := cam.fov
	var n = g.named.jonathan
	var at: Vector3 = n.global_position
	n.show()
	n.h = atan2(1.7,1.3)
	n.sync()
	n.anim(false,0.0,0,false)
	cam.fov = 40
	cam.global_position = at+Vector3(0.7,1.55,4.4)
	cam.look_at(at+Vector3(1.22,0.66,0.2))
	cam.reset_physics_interpolation()
	g.hud.set_dlg_point(cam.unproject_position(at+Vector3.UP*1.52))
	g.lights.tick(0.55,n.p)
	await _shot(t,id)
	cam.global_transform = pose
	cam.fov = fov
	cam.reset_physics_interpolation()
	g.set_physics_process(moving)

func _grid(t,g,id: String, front: bool) -> void:
	if not t.shots:
		return
	var cam: Camera3D = g.cam
	var pose := cam.global_transform
	var fov := cam.fov
	var f := Vector3(sin(g.player.h),0,cos(g.player.h))
	var side := Vector3(f.z,0,-f.x)
	var mid: Vector3 = (g.player.global_position+g.named.jonathan.global_position)*0.5
	cam.fov = 45 if front else 58
	cam.global_position = mid+Vector3.UP*(1.55 if front else 3.2)+f*(5.2 if front else -5.0)+side*(2.5 if front else 0.0)
	cam.look_at(mid+Vector3.UP*1.03+f*(0.0 if front else 2.0))
	cam.reset_physics_interpolation()
	g.lights.tick(0.55,g.player.p)
	g.hud.play_ui.visible = not front
	await _shot(t,id)
	g.hud.play_ui.show()
	cam.global_transform = pose
	cam.fov = fov
	cam.reset_physics_interpolation()

func _opponent(t,g,heat: int) -> void:
	var e = g.entreno_moto
	var d = e.rival
	var official: int = e.points.size()
	t._check(d.riding.tuned and d.riding.number==6 and g.recadera.riding.number==27,"cup liveries")
	t._check(g._bike_bay()==null and e.countdown>0 and g._guide_target()==null,"lights only, no workshop")
	var hz := Engine.physics_ticks_per_second
	var last := 0
	for k in range(145*hz):
		if not e.active or d.retired:
			break
		if k%12==0 or (d.index==0 and d.p.distance_to(Vector2(102,-222))<27):
			await g.get_tree().physics_frame
		e.tick(g,1.0/hz,false)
		if d.index!=last:
			last = d.index
			print("Cup ",heat," · ",last," · ",snappedf(e.elapsed,0.1))
		if e.active and d._stuck>1.5:
			var hit := KinematicCollision3D.new()
			var f := Vector3(sin(d.pilot.h),0,cos(d.pilot.h))
			if d.pilot.test_move(d.pilot.global_transform.translated(Vector3.UP*0.24),f,hit,0.001,true):
				print("blocked by ",hit.get_collider().get_path(),hit.get_position(),hit.get_collider().get_meta("kind",""),hit.get_collider().get_meta_list())
			break
	print("Cup ",heat," · cp ",d.index," · ",d.bend,"/",d.path.size()," · ",d.p," target ",d.path[d.bend]," result ",e.result," retired ",d.retired)
	t._check(not e.active and e.result=="cup_lost" and d.index==official,"Jonathan rides all checkpoints in heat %d"%heat)
	if e.active:
		e.close(g)
		Cup.menu(g,e)

func _win(t,g,seconds: float) -> void:
	var e = g.entreno_moto
	e.countdown = 0.0
	e.elapsed = seconds
	var n: int = e.points.size()
	var owned: bool = g.garaje_casa.owns("mototruca")
	g.player.p = e.points[1]
	e.tick(g,0.01,false)
	t._check(e.index==0,"cannot skip the gold checkpoint")
	for i in n:
		g.player.p = e.points[i]
		e.tick(g,0.01,false)
		if i==4 and n==10:
			t._check(e.active and g.garaje_casa.owns("mototruca")==owned and g.hud.minimap.race_lights.back()[0]==e.points[0],"last lap needs another five checks")
		if i==n-2:
			t._check(g.hud.minimap.race_lights.size()==1 and e.lights.current.material_override.get_shader_parameter("base_color").g>0.9,"single green finish light")
	t._check(not e.active and g._ask!=null and not g.recadera.riding and g.hud.minimap.race_lights.is_empty(),"return to results after win")

# The test rider deliberately takes the long street on every lap. Only throttle,
# brake and steering reach Recadera, including at the cross-over and the finish.
func _ride(t,g,heat: int) -> void:
	var e = g.entreno_moto
	var r = g.recadera
	var nav := preload("res://scripts/piloto_mototruca.gd").new()
	nav.pilot = g.player
	nav.line = nav.Line.STREET
	nav._plan(e)
	var hz := Engine.physics_ticks_per_second
	var dt := 1.0/hz
	var stuck := 0
	var final_lap := false
	var pair := false
	for k in range(160*hz):
		if not e.active or not r.riding:
			break
		if k%12==0 or (e.rival.p.distance_to(Vector2(102,-222))<27 and e.rival.index==0):
			await g.get_tree().physics_frame
		if e.countdown>0:
			r.tick(dt,0,0,true)
		else:
			var aim := nav._aim()
			var f := Vector2(sin(g.player.h),cos(g.player.h))
			var turn := clampf(-f.angle_to(aim)*2.5,-1,1)
			var target := nav._pace(turn)
			if target>=12.5 and aim.length()>4.2:
				target = 14.8
			var gas := clampf((target-r.speed)*1.5,-1,1)
			r.tick(dt,gas,turn,gas< -0.05)
			stuck = stuck+1 if r.speed<0.25 else 0
			if stuck>hz:
				break
		e.tick(g,dt,false)
		if heat==2 and not pair and e.elapsed>=2.0 and e.active:
			pair = true
			await _grid(t,g,"salida",true)
		if heat==2 and e.index==5 and not final_lap:
			final_lap = true
			t._check(e.active and not g.garaje_casa.owns("mototruca") and g.hud.minimap.race_lights.back()[0]==e.points[0],"flying start on lap two")
	print("test rider ",heat," bend ",nav.bend," position ",g.player.p," control ",e.index," time ",e.elapsed," ",e.result)
	t._check(not e.active and e.index==e.points.size() and e.result!="cup_lost","continuous winning ride on heat %d"%heat)
	if e.active:
		e.close(g)

func run(t,g) -> void:
	var e = g.entreno_moto
	var a = g.garaje_casa
	var n = g.named.jonathan
	var cash: int = g.money
	var closures = g.traffic.closed
	var ramps: Array = g.props.ramps.duplicate()
	g.stats.mototruca_wins = 7
	g.stats.mototruca_ms = 61023
	g.player.p = n.p + Vector2(1.7,1.3)
	g.player.sync()
	g.cam_yaw = atan2(-1.7,-1.3)
	await t._frames(32)
	if t.shots:
		await t._frames(210)
	g.talk_to(n)
	t._check(g._ask!=null and g._ask.options.size()==5 and not a.owns("mototruca"),"Jonathan offers Cup alongside duel")
	if not g._ask:
		return
	await _conversation(t,g,"jonathan")
	g._ask_pick(2)
	t._check(g._ask!=null and g.hud.ans_rows_off(1) and g.hud.ans_rows_off(2) and Cup.progress(g)==0,"earlier duel records cannot unlock heats")
	await _conversation(t,g,"copa")
	g._ask_pick(2)
	t._check(not e.active and g._ask!=null,"final cannot be picked early")
	g._ask_pick(0)
	await t._frames(8)
	t._check(e.active and e.stage==0 and e.points.size()==3 and e.rival!=null,"sprint grid")
	if not e.active:
		return
	g.recadera.interact()
	await t._frames(3)
	t._check(not e.active and g.props.ramps==ramps and not n.away and Cup.progress(g)==0,"withdraw on grid")
	g.talk_to(n)
	g._ask_pick(2)
	g.set_physics_process(false)
	var heats := [0,1,2]
	if OS.get_cmdline_user_args().has("--solofinal"):
		g._ask_pick(3)
		g.stats.mototruca_cup = {"0":31050,"1":34600}
		Cup.menu(g,e)
		heats = [2]
	for heat in heats:
		if not g._ask:
			t._check(false,"missing cup menu")
			return
		g._ask_pick(heat)
		t._check(e.active and e.stage==heat and e.points.size()==[3,5,10][heat],"ordered heat %d"%heat)
		if not e.active:
			return
		var fences: Array = e.ramps.corner.duplicate()
		if heat==2:
			t._check(not fences.is_empty() and fences.all(func(b): return not b.visible and b.collision_layer==0),"timing line clear during final")
			for body in fences:
				print("timing line ",body.get_meta("kind")," ",body.get_meta("p"))
			await _grid(t,g,"final",false)
			await _grid(t,g,"pilotos",true)
		await _opponent(t,g,heat)
		if heat==2:
			t._check(fences.all(func(b): return b.visible and b.collision_layer==16 and g.props._grid[g.props._key(b.get_meta("p"))].count(b)==1),"barriers restored once after final")
		t._check(Cup.progress(g)==heat and not a.owns("mototruca"),"no prize on loss")
		await t._frames(3)
		g._ask_pick(heat)
		await _ride(t,g,heat)
		if not g._ask or Cup.progress(g)!=heat+1:
			return
		t._check(Cup.progress(g)==heat+1 and a.owns("mototruca")==(heat==2),"progression and prize")
		t._check(not n.away and is_same(closures,g.traffic.closed) and g.props.ramps==ramps,"traffic and rider restored")
		if not g._ask:
			return
		if heat==1:
			await _conversation(t,g,"tiempos")
		if heat==2:
			await _conversation(t,g,"premio")
		g._ask_pick(3)
		var save: Dictionary = JSON.parse_string(JSON.stringify(g._slot_data(0)))
		g.stats = save.stats
		a.restore()
		t._check(g.stats.get("chismes",[]).filter(func(item):return item.id=="mototruca").size()==int(heat==2),"News only after the whole cup")
		t._check(Cup.progress(g)==heat+1 and g.phase=="free","progress in save slot")
		g.talk_to(n)
		g._ask_pick(2)
		await t._frames(3)
	var record: int = int(g.stats.mototruca_cup["2"])
	g._ask_pick(2)
	_win(t,g,171.0)
	t._check(g.stats.mototruca_cup["2"]==record and g.stats.garaje.owned.count("mototruca")==1 and g.money==cash,"replay keeps record and only one prize")
	t._check(g.stats.mototruca_ms==61023 and g.stats.mototruca_wins==7 and a.selected()=="z15","duel and garage selection independent")
	g._ask_pick(3)
	g.set_physics_process(true)
	Home.new()._gate(g)
	await t._frames(18)
	g.interact()
	var ui = a.panel
	t._check(ui.visible,"open home garage")
	if not ui.visible:
		return
	ui.choose("mototruca")
	await _shot(t,"garaje")
	ui.action("ok")
	var bike = g.recadera.riding
	t._check(bike!=null and bike==a.live and a.live_id=="mototruca" and bike.tuned and bike.number==6 and bike.top_speed==20 and bike.paint==0x1841aa,"drive the actual blue 06")
	if bike:
		bike.repaint(0xaf213b,true)
		g.recadera.dismount(false)
		a.store()
		var again = a._spawn("mototruca",{"p":a.gate,"h":0.0})
		t._check(again.metallic and again.paint==0xaf213b and again.number==6 and again.tuned,"custom finish preserves the tuned prize")
		a.clear()
