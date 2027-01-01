extends RefCounted
## python tools/run_tests.py lote=basuras
## Add --window --fotos-basuras for pictures in user://
func _picture(g, r, label: String) -> void:
	if not OS.get_cmdline_user_args().has("--fotos-basuras") or DisplayServer.get_name()=="headless": return
	var eye := Camera3D.new()
	g.add_child(eye)
	eye.fov = 58.0
	eye.position = r.body.to_global(Vector3(-5.65,4.1,2.7) if label=="parada" else Vector3(-5.2,3.1,-2.35))
	eye.look_at(r.body.to_global(Vector3(-0.4,1.83,-0.38)),Vector3.UP)
	eye.make_current()
	for i in 3: await RenderingServer.frame_post_draw
	g.get_viewport().get_texture().get_image().save_png("user://basuras_"+label+".png")
	g.cam.make_current()
	eye.queue_free()

func _beside(g,r,w) -> void:
	var at: Vector3 = w.global_position-r.truck.global_basis.x*1.4
	g.player.p = Vector2(at.x,at.z)
	g.player.h = r.truck.h+PI/2
	g.player.sync()
	g._find_n = 5
	g._find_interaction()

func _banter_cycle(t,r,pp: Vector2) -> void:
	# Replay both decks at 30 Hz from a fixed listening spot. Use the shortest
	# possible stop and listen from the very end of loading, the latest start.
	var saved := [r.phase,r.elapsed,r.walk_time,r.roll_time,r.G.traffic.refuse_topics]
	r.G.traffic.refuse_topics = [[],[]]
	r.walk_time = 3.4
	r.roll_time = 1.0
	r.phase = "load"
	r.elapsed = r.roll_time
	r.turn = 0
	var question: float = r._reading_time(["¿Y eso?","Dice que no usé el regalo del año pasado."])
	var answer: float = r._reading_time(["Dice que no usé el regalo del año pasado.","¿Y eso?"])
	t._check(answer>question and question>=1.7,"Long lines get more reading time than short questions")
	for fallen in [false,true]:
		r.tipped = fallen
		var stories: Array = Loc.raw("gestad_caido" if fallen else "gestad_calle")
		var seen := {}
		var correct := true
		var complete := true
		for i in stories.size()+1:
			for w in r.crew: w.tick_bark(30.0)
			r.topic = -1
			r.turn = 0
			r.heard = false
			r.reply_due = 0.0
			for step in [["load",1],["lift",149],["return",30],["board",102]]:
				r.phase = step[0]
				for frame in step[1]:
					r.elapsed = 1.0 if r.phase=="load" else (frame+1)/30.0
					var before: int = r.turn
					r._banter(1.0/30,pp)
					if r.turn==before: continue
					var w = r.crew[(i+before)%2]
					var line: String = stories[r.topic][before]
					if not w.is_barking() or w._label.text!=w.display_name+"\n"+line: correct = false
			if i<stories.size(): seen[r.topic] = true
			if r.turn!=stories[r.topic].size() or r.crew.any(func(w): return w.is_barking()): complete = false
		var label := "fallen" if fallen else "upright"
		t._check(seen.size()==stories.size(),"No repeated topic before exhausting "+label+" bin stories")
		t._check(correct,"Correct speakers and text through wrap for "+label+" bins")
		t._check(complete,"Punchlines finish before departure for "+label+" bins")
	r.phase = saved[0]
	r.elapsed = saved[1]
	r.walk_time = saved[2]
	r.roll_time = saved[3]
	r.G.traffic.refuse_topics = saved[4]

func _chat(t,g,r) -> void:
	var first := ""
	for i in [0,1,0]:
		var w = r.crew[i]
		_beside(g,r,w)
		t._check(g.near_npc==w,"Talk prompt beside "+w.shown_name())
		if g.near_npc!=w: return
		g.interact()
		if g.dlg==null:
			t._check(false,"Opens conversation with "+w.shown_name())
			return
		t._check(g.dlg.from==w and g.dlg.voice==w.voice and g.dlg.lines.size()==2,"Named dialogue and voice for "+w.shown_name())
		if i==0:
			if first!="": t._check(first!=g.dlg.lines[0],"Eulogio has a new story on the next visit")
			first = g.dlg.lines[0]
		var k: float = r.elapsed
		await t._frames(7)
		t._check(r.elapsed==k and not r.crew[0].is_barking() and not r.crew[1].is_barking(),"No movement or overlapping banter while talking")
		await t._skip_dialog(false)
		t._check(g.dlg==null and r.elapsed>k and not r.body.pump.stream_paused,"Collection resumes after talking to "+w.shown_name())

func run(t,g) -> void:
	g.menu.close()
	g.phase = "free"
	var old_max: int = g.traffic.max_cars
	g.traffic.max_cars = 8
	g.set_time(20.99)
	await t._frames(3)
	t._check(g.traffic.basuras==null,"No municipal round at 20:59")
	g.set_time(21.0)
	await t._frames(5)
	var r = g.traffic.basuras
	t._check(r!=null and is_instance_valid(r.truck) and r.crew.size()==2,"Driver and two workers on the night round")
	if r==null or not is_instance_valid(r.truck): return
	var loader = r.crew[0]
	var operator = r.crew[1]
	t._check(loader.shown_name()=="Eulogio" and loader.age_group=="old" and operator.shown_name()=="Lara" and operator.age_group=="young","Eulogio and Lara have distinct identities and ages")
	t._check(loader.size!=operator.size and loader.look.hat!=operator.look.hat and loader.look.hair_style!=operator.look.hair_style and loader.look.shirt==operator.look.shirt,"Distinct crew silhouettes in matching uniforms")
	print("BASURAS ",r.stops.size()," stops for ",g.props.containers.size()," bins. First ",r.goal.p)
	t._check(r.truck.wheels.size()==6 and not r.truck.riders[0].is_empty(),"Three axles and a seated driver")
	var target: RigidBody3D = r.goal.bin
	var home := target.transform
	var origin: Vector2 = r.truck.p
	var parked := Vector2.INF
	var last := ""
	var lifted := false
	var back := false
	# Simulate a knocked-over bin, including its pending tidy timer.
	g.props._knock(target,Vector3.ZERO)
	target.freeze = true
	target.rotate_x(1.48)
	var crew: Array = r.crew.duplicate()
	var player_start: Vector2 = g.player.p
	var heard_loader := false
	var heard_operator := false
	for i in 410:
		await t._frames(4)
		if not is_instance_valid(r.truck): break
		heard_loader = heard_loader or loader.is_barking()
		heard_operator = heard_operator or (heard_loader and operator.is_barking())
		if last!=r.phase:
			print("BASURAS ",r.phase," ",r.truck.p," dist ",r.truck.p.distance_to(r.goal.p))
			last = r.phase
			if r.phase=="down":
				parked = r.truck.p
				t._check(origin.distance_to(parked)>8 and r.truck.vel.length()<0.45,"Arrives by road and applies brake")
				await _picture(g,r,"parada")
				var listen: Vector3 = r.body.to_global(Vector3(-3.15,0,-1.65))
				g.player.p = Vector2(listen.x,listen.z)
				g.player.sync()
			if r.phase=="load":
				t._check(target.basis.y.dot(Vector3.UP)>0.98,"Crew rights overturned bin")
				t._check(r.crew[0].position.x< -1.3 and r.crew[1].position.x< -1.3,"Both workers are on the pavement side")
			if r.phase=="return": back = true
		if r.phase=="lift" and r.elapsed>2.3 and not lifted:
			lifted = true
			t._check(target.collision_layer==0 and target.position.y>home.origin.y+1.6 and target.basis.y.y<0,"Real bin tipped into hopper")
			t._check(r.lid!=null and not r.lid.transform.is_equal_approx(r.closed),"Lid opens")
			t._check(parked.distance_to(r.truck.p)<0.05,"Handbrake holds during loading")
			t._check(heard_loader and heard_operator,"Lara answers Eulogio beside the overturned bin")
			_banter_cycle(t,r,g.player.p)
			await _chat(t,g,r)
			g.player.p = player_start
			g.player.sync()
			g.set_time(0.1)
			await _picture(g,r,"vaciado")
		if r.done>0: break
	t._check(lifted and back and r.done==1 and g.traffic.basuras==r,"Single service across midnight")
	t._check(target.transform.is_equal_approx(home) and target.collision_layer==16,"Bin back in place")
	var cell: Array = g.props._grid[g.props._key(target.get_meta("p"))]
	t._check(cell.count(target)==1 and not g.props._down.any(func(d): return d.b==target),"Exactly one standing bin, no pending repair")
	if r.done==1:
		var departure: Vector2 = r.truck.p
		await t._frames(95)
		t._check(r.truck.p.distance_to(departure)>1.0 and r.goal.bin!=target,"Truck moves on to another stop")
		if OS.get_cmdline_user_args().has("--ronda-basuras"):
			var first_truck = r.truck
			for i in 200:
				await t._frames(30)
				if not is_instance_valid(first_truck) or r.done>=2: break
				if i%10==0: print("BASURAS leg 2 ",r.phase," ",r.truck.p," dist ",r.truck.p.distance_to(r.goal.p)," turns ",r.entry.route.size()," idle ",r.entry.idle)
			t._check(is_instance_valid(first_truck) and r.done>=2,"Same driver completes two collections in traffic")
			if not is_instance_valid(first_truck): return
		# Interrupt an actual lift with a time jump. No reserved bin or frozen truck left behind.
		r.truck.place(r.goal.p,atan2(r.goal.u.x,r.goal.u.y))
		var next: RigidBody3D = r.goal.bin
		var place := next.transform
		r._arrive()
		r._step("lift")
		r.elapsed = 2.2
		r._collect(0.016)
		t._check(next.collision_layer==0,"Next bin is reserved")
		g.set_time(5.99)
		await t._frames(3)
		t._check(g.traffic.basuras==r and r.bin==next and next.collision_layer==0,"Same crew still collecting at 05:59")
		g.set_time(6.0)
		await t._frames(4)
		t._check(next.transform.is_equal_approx(place) and next.collision_layer==16,"Interrupted collection restores second bin")
	else:
		g.set_time(6.0)
		await t._frames(4)
	t._check(g.traffic.basuras==null and not is_instance_valid(r.truck) and not is_instance_valid(crew[0]) and not is_instance_valid(crew[1]),"End of service")
	g.set_time(5.5)
	await t._frames(6)
	var night = g.traffic.basuras
	if night!=null and is_instance_valid(night.truck):
		var c = night.truck
		c.place(night.goal.p,atan2(night.goal.u.x,night.goal.u.y))
		var b: RigidBody3D = night.goal.bin
		var original := b.transform
		night._arrive()
		night._step("lift")
		night.elapsed = 2.2
		night._collect(0.016)
		g._steal(night.entry)
		await t._frames(3)
		t._check(b.transform.is_equal_approx(original) and b.collision_layer==16,"Taking truck restores bin")
		t._check(g.in_car==c and night.taken and night.crew.is_empty() and not c.freeze and not c.inner.get_node("Basura").work.visible,"Driver takes over without crew or active pump")
		g.set_time(6.0)
		await t._frames(3)
		t._check(g.in_car==c and g.traffic.basuras==null,"End of shift leaves player's vehicle alone")
		g._exit_car()
	else:
		t._check(false,"Night start after midnight")
	g.traffic.max_cars = old_max
