extends "res://scripts/muebles_papel.gd"
## Both riders steer on the actual street, inside temporary barriers.
const Driver = preload("res://scripts/piloto_paseito.gd")
const P = preload("res://scripts/parts.gd")
const Loan = preload("res://scripts/paseito.gd")
const Track = preload("res://scripts/pista_paseito.gd")
const NIGHT := Color("102b40")
const MINT := Color("67efbb")
const ORANGE := Color("ff703b")
var G
var host
var track: Track
var checkpoints: Array[float] = []
var me: Driver
var maxi: Driver
var feedback := ""
var fallen := {}
var loan: Loan
var set_root: Node3D
var cones: Array[Node3D] = []
var hazards: Array[float] = []
var before := {}
var bystanders := []
var stage := ""
var elapsed := 0.0
var countdown := 0.0
var hits := 0
var flash := 0.0
var won := false
var record := false
var result_time := 0.0
var buttons := {}
var _lock := 0.0
var _resume := ""
var _exit_selected := false

func setup(owner_node) -> void:
	host = owner_node
	G = host.G
	name = "CopaPaseito"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	hide()

func _at(s: float, z: float) -> Vector2:
	return track.point(s,z)

func _pt(s: float, z: float, lift: float) -> Vector3:
	var p := _at(s,z)
	var floor_y := MapData.foot(p)
	if track.site=="plaza":
		floor_y = G.world.plaza.level+0.045
	return Vector3(p.x,floor_y+lift,p.y)

func _base(s: float, z: float) -> Node3D:
	var root := Node3D.new()
	set_root.add_child(root)
	root.position = _pt(s,z,0.02)
	root.rotation.y = track.heading(s)
	return root

func _piece(root: Node3D,c: int,mid: Vector3,dims: Vector3) -> void:
	root.add_child(P.part("box",c,mid,dims))

func _line(s: float) -> void:
	var row := _base(s,0)
	for i in 16:
		for j in 2:
			_piece(row,0xfffcdd if (i+j)%2==0 else 0x18202d,Vector3((i-7.5)*0.285,0.023,j*0.285),Vector3(0.285,0.022,0.285))
	for side in [-1,1]:
		_piece(row,0x1b4254,Vector3(side*2.35,1.9,0),Vector3(0.11,3.8,0.11))
		_piece(row,0xffc635,Vector3(side*2.35,0.46,0),Vector3(0.26,0.95,0.26))
	if track.laps>1:
		# No overhead banner across the camera on the flying lap.
		for side in [-1,1]:
			for i in 4:
				for j in 3:
					_piece(row,0xfffcdd if (i+j)%2==0 else 0x18202d,Vector3(side*(2.45+i*0.2),3.6-j*0.2,0),Vector3(0.2,0.2,0.04))
		P.merge_under(row)
		return
	_piece(row,0x15344a,Vector3(0,3.54,0),Vector3(4.86,0.742,0.12))
	_piece(row,0xffbe29,Vector3(0,3.169,0),Vector3(4.86,0.073,0.14))
	var banner := Label3D.new()
	banner.text = Loc.t("maxi_salida" if s==0 else "maxi_meta")
	banner.font_size = 82
	banner.pixel_size = 0.0061
	banner.position = Vector3(0,3.56,-0.071)
	banner.rotation.y = PI
	banner.outline_size = 0
	row.add_child(banner)
	P.merge_under(row)

func _fences() -> void:
	var rails := Node3D.new()
	set_root.add_child(rails)
	var count := ceili(track.lap/1.45)
	for side in [-1,1]:
		var edge: float = side*Driver.FENCE
		var a := _pt(0,edge,0)
		for i in count:
			var end := track.lap*(i+1)/count
			var b := _pt(end,edge,0)
			var span := b-a
			var part := Node3D.new()
			rails.add_child(part)
			part.position = (a+b)*0.5
			part.rotation.y = atan2(span.x,span.z)
			part.rotation.x = -asin(span.y/span.length())
			var tint := 0xfffcde if i%2 else 0xc8442b
			_piece(part,tint,Vector3(0,0.31,0),Vector3(0.1,0.28,span.length()+0.014))
			_piece(part,0x263e46,Vector3(0,0.17,span.length()*0.5),Vector3(0.12,0.35,0.11))
			a = b
	P.merge_under(rails)

func _course() -> void:
	set_root = Node3D.new()
	G.add_child(set_root)
	loan = Loan.new(0xf3b22d,false)
	set_root.add_child(loan)
	loan.build(false)
	loan.stand.hide()
	_line(0)
	if track.laps==1:
		_line(track.length)
	_fences()
	for s in track.gates:
		var cone := _base(s,0)
		_piece(cone,0x253044,Vector3(0,0.052,0),Vector3(0.58,0.104,0.58))
		for j in 5:
			var shape := CylinderMesh.new()
			shape.bottom_radius = 0.242-j*0.041
			shape.top_radius = shape.bottom_radius-0.041
			shape.height = 0.168
			shape.radial_segments = 10
			var part := MeshInstance3D.new()
			part.mesh = shape
			part.material_override = P.mat(0xfffce9 if j%2 else 0xff5418)
			part.position.y = 0.18+0.168*j
			cone.add_child(part)
		P.merge_under(cone)
		cones.append(cone)

func _clear_lane(body: Node3D,margin: float) -> void:
	if not body.visible:
		return
	var p := body.global_position
	if track.nearby(Vector2(p.x,p.z),margin):
		bystanders.append(body)
		body.hide()

func open() -> void:
	if visible:
		return
	before = {"phase":G.phase,"mouse":Input.mouse_mode,"hud":G.hud.play_ui.visible,
		"p":G.player.p,"h":G.player.h,"view":G.cam.global_transform,"fov":G.cam.fov,
		"np":host.n.p,"nh":host.n.h,"nv":host.n.visible,"pv":G.player.visible}
	G.phase = "paseitos"
	G.talk_npc = null
	G.dragging = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch.refresh_activity()
	G.hud.set_prompt("")
	G.hud.tally_pin("pause",false)
	G.hud.play_ui.hide()
	track = Track.new(G.world,host.race_site())
	checkpoints.clear()
	for k in track.laps:
		for s in track.gates:
			checkpoints.append(k*track.lap+s)
	# Temporarily clear only the racing surface. No vehicles are moved.
	for n in G.npcs:
		if n!=host.n:
			_clear_lane(n,2.85)
	for car in G.cars:
		_clear_lane(car,5.1)
	for bike in G.recadera.mounts:
		_clear_lane(bike,3.55)
	host._tracks.hide()
	host.n.show()
	G.player.show()
	_course()
	show()
	move_to_front()
	start(true)
	_lock = 0.22
	queue_redraw()

func close() -> void:
	if not visible:
		return
	hide()
	Sfx.engine(false,0.0)
	loan.unseat(G.player)
	for n in bystanders:
		if is_instance_valid(n):
			n.show()
	bystanders.clear()
	cones.clear()
	set_root.queue_free()
	set_root = null
	loan = null
	me = null
	maxi = null
	G.phase = before.phase
	G.player.visible = before.pv
	G.player.p = before.p
	G.player.h = before.h
	G.player.vis.position = Vector3.ZERO
	G.player.vis.rotation = Vector3.ZERO
	G.player.anim(false,0.0,0,false)
	G.player.sync()
	host.n.p = before.np
	host.n.h = before.nh
	host.n.visible = before.nv
	host._tracks.show()
	host.bike.rotation.x = 0
	host.pose(0,0,0,0)
	G.player.reset_physics_interpolation()
	host.n.reset_physics_interpolation()
	G.cam.global_transform = before.view
	G.cam.fov = before.fov
	G.cam.reset_physics_interpolation()
	G.hud.play_ui.visible = before.hud
	G._input_lock = 0.2
	Input.mouse_mode = before.mouse
	Touch.refresh_activity()
	stage = ""

func start(ready := false) -> void:
	_exit_selected = false
	me = Driver.new(loan,track,-0.94)
	maxi = Driver.new(host.bike,track,0.94)
	countdown = 3.0
	elapsed = 0
	flash = 0
	hits = 0
	result_time = 0
	record = false
	won = false
	hazards.clear()
	var side := 1.0
	for i in cones.size():
		if i==0 or randf()<0.76:
			side *= -1.0
		hazards.append(0.0 if i==0 else side*randf_range(0.65,0.92))
	if track.laps>1:
		hazards.append_array(hazards.duplicate())
	_reset_cones()
	stage = "ready" if ready else "count"
	Touch.refresh_activity()
	_place(0)
	G.player.reset_physics_interpolation()
	host.n.reset_physics_interpolation()
	G.cam.reset_physics_interpolation()
	queue_redraw()

func _reset_cones() -> void:
	fallen.clear()
	for i in cones.size():
		var s := track.gates[i]
		cones[i].position = _pt(s,hazards[i],0.02)
		cones[i].rotation = Vector3(0,track.heading(s),0)

func _place(dt: float) -> void:
	G.player.p = me.p
	G.player.h = me.h
	G.player.sync()
	G.player.anim(false,dt,0,false)
	loan.global_position = G.player.global_position+Vector3.UP*_lift(G.player)
	loan.basis = Basis(Vector3.UP,me.h)*Basis(Vector3.RIGHT,-me.slope)
	loan.pose(me.driven,1,me.steer)
	loan.seat_rider(G.player,me.speed,dt)
	loan.running(dt,me.speed/loan.top_speed,G.clock<7.5 or G.clock>20)
	host.n.p = maxi.p
	host.n.h = maxi.h
	host.pose(dt,maxi.driven,maxi.steer,maxi.speed)
	host.bike.position.y = _lift(host.n)
	host.bike.rotation.x = -maxi.slope
	host.bike.seat_rider(host.n,maxi.speed,dt)
	# Keep the bend ahead in view without swinging through walls when
	# the player spins in place or scrapes a fence.
	var facing := track.heading(me.s)
	var back := Vector3(sin(facing),0,cos(facing))
	var offset := me.z*0.56
	var bend := track.site=="plaza"
	G.cam.global_position = _pt(me.s,offset,5.25 if bend else 3.65)-back*5.25
	G.cam.look_at(_pt(me.s+(2.6 if bend else 3.8),offset,0.6))
	G.cam.fov = 66 if bend else 61

func _lift(who) -> float:
	if track.site=="plaza":
		return G.world.plaza.level+0.079-who.global_position.y
	return 0.034

func tick(dt: float) -> void:
	_lock = maxf(0,_lock-dt)
	if stage=="count":
		var old := ceili(countdown)
		countdown -= dt
		if countdown<=0:
			stage = "run"
			Sfx.beep(990,0.18,2,-13)
		elif ceili(countdown)!=old:
			Sfx.beep(450,0.1,2,-15)
		queue_redraw()
	elif stage=="run":
		var pedal := Input.get_axis("back","forward")+Input.get_action_strength("accel")-Input.get_action_strength("brake")
		_advance(dt,clampf(pedal,-1.0,1.0),Input.get_axis("right","left"),Input.is_action_pressed("handbrake"))
		queue_redraw()

func _advance(dt: float,gas: float,turn: float,hand: bool) -> void:
	elapsed += dt
	flash = maxf(0,flash-dt)
	var old := me.s
	var rival_old := maxi.s
	var ai := maxi.pilot(checkpoints,hazards,me,4.76)
	var last_bump := me.bump
	var last_slip := me.slip
	me.drive(dt,gas,turn,hand)
	maxi.drive(dt,ai.x,ai.y,false)
	var collision := me.contact(maxi,dt)
	if collision or (last_bump<=0 and me.bump>0):
		Sfx.noise(0.16,-12)
		feedback = "maxi_contact" if collision else "maxi_fence"
		flash = 0.56
	elif absf(last_slip)<0.14 and absf(me.slip)>=0.14:
		Sfx.noise(0.17,-19)
	_cross(me)
	_cross(maxi)
	_place(dt)
	Sfx.engine(me.speed>0.1,me.speed,maxf(0,gas),"paseito")
	var a := _crossing(me,old)
	var b := _crossing(maxi,rival_old)
	if a!=INF or b!=INF:
		_finish(elapsed-dt+dt*minf(a,b),a<b)

func _crossing(r: Driver,old: float) -> float:
	if r.next<checkpoints.size() or r.s<track.length or r.s<=old:
		return INF
	return clampf((track.length-old)/(r.s-old),0,1)

func _cross(r: Driver) -> void:
	if r.lap<track.laps and r.s>=track.lap*r.lap and r.next>=cones.size()*r.lap:
		r.lap += 1
		if r.lap>mini(me.lap,maxi.lap):
			_reset_cones()
		if r==me:
			Sfx.beep(790,0.13,2,-14)
	if r.next>=checkpoints.size():
		return
	var i := r.next%cones.size()
	var s := checkpoints[r.next]
	if absf(s-r.s)<2 and not fallen.has(i):
		var c := cones[i].position
		var forward := r.forward()*0.58
		var centre := Vector2(c.x,c.z)
		var axle := Geometry2D.get_closest_point_to_segment(centre,r.p-forward,r.p+forward)
		if axle.distance_squared_to(centre)<0.74*0.74:
			fallen[i] = true
			r.speed *= 0.46
			cones[i].rotate_object_local(Vector3.RIGHT,1.36)
			cones[i].position.y += 0.23
			if r==me:
				hits += 1
				feedback = "maxi_slow"
				flash = 0.72
			Sfx.noise(0.14,-11.0)
	if r.s>=s:
		r.next += 1

func _finish(time: float,victory: bool) -> void:
	_exit_selected = false
	result_time = time
	won = victory
	stage = "result"
	Touch.refresh_activity()
	_lock = 0.36
	Sfx.engine(false,0)
	var ms := roundi(result_time*1000)
	record = won and ms<int(G.stats.get(track.key,999999))
	if record:
		G.stats[track.key] = ms
	if won:
		G.chismes.mission_over("paseito")
		G.stats["maxi_wins"] = int(G.stats.get("maxi_wins",0))+1
		if G.garaje_casa.maxi_won():
			G.garaje_casa.prize("supersonico")
	if won and not G.chavisca and not OS.get_cmdline_user_args().has("--selftest"):
		G._save(G.save_si)

func _board() -> Transform2D:
	var k := minf(size.x/1280.0,size.y/720.0)
	return Transform2D(Vector2.RIGHT*k,Vector2.DOWN*k,(size-Vector2(1280,720)*k)*0.5)

func action(cmd: String) -> void:
	if _lock>0:
		return
	if cmd in ["back","go"]:
		_exit_selected = false
	if cmd=="back":
		if stage in ["ready","result"]:
			close()
		elif stage=="pause":
			stage = _resume
		else:
			_resume = stage
			stage = "pause"
			Sfx.engine(false,0)
	elif cmd=="exit":
		close()
	elif cmd=="go":
		if stage=="pause":
			stage = _resume
		elif stage in ["ready","result"]:
			start()
	elif cmd in ["left","right"] and stage in ["ready","result","pause"]:
		_exit_selected = cmd=="right"
	if cmd in ["back","go"]:
		Touch.refresh_activity()
	queue_redraw()

func input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION or not e.pressed:
			return
		var point := _board().affine_inverse()*get_global_transform().affine_inverse()*Vector2(e.position)
		for cmd in buttons:
			if buttons[cmd].has_point(point):
				action(cmd)
				return
		return
	if e.is_action_pressed("pause") or (stage not in ["count","run"] and e.is_action_pressed("m_back")):
		action("back")
	elif e.is_action_pressed("interact") or e.is_action_pressed("m_accept"):
		action("exit" if _exit_selected else "go")
	elif e.is_action_pressed("left") or e.is_action_pressed("m_left"):
		action("left")
	elif e.is_action_pressed("right") or e.is_action_pressed("m_right"):
		action("right")

func _button(cmd: String,word: String,r: Rect2,lit := false) -> void:
	buttons[cmd] = r
	_box(r,GOLD if lit else NIGHT,14,PAPER,2)
	_label(word,r.grow(-8),25,NIGHT if lit else PAPER)

func _clock(t: float) -> String:
	return ("%.2f s" % t).replace(".","," if Loc.comma() else ".")

func _draw() -> void:
	if not visible or size.x<=0 or size.y<=0:
		return
	buttons.clear()
	draw_set_transform_matrix(_board())
	var wall := _board().affine_inverse()*Rect2(Vector2.ZERO,size)
	if stage in ["ready","result","pause"]:
		draw_rect(wall,Color("071d3370"))
		_box(Rect2(53,92,510,516),NIGHT,25,PAPER,3)
		for j in 9:
			for k in 2:
				if (j+k)%2==0:
					draw_rect(Rect2(386+j*15,127+15*k,15,15),GOLD)
		_label(Loc.t("maxi_copa"),Rect2(87,120,286,40),22,MINT,true)
		var title: String = Loc.t("maxi_pista_"+track.site)
		var tips: String = Loc.t("maxi_normas" if track.site=="cristo" else "maxi_normas_"+track.site)
		var inputs := [Controls.glyph("accel"),Controls.glyph("brake"),"Stick"] if Controls.pad else [Controls.key_name("forward"),Controls.key_name("back"),Controls.key_name("left")+"/"+Controls.key_name("right")]
		var slide: String = Loc.t("handbrake_race") if Touch.on else Controls.glyph("handbrake")
		if slide=="Space":
			slide = Loc.t("vg_space")
		var lines := [tips,Loc.t("maxi_touch") if Touch.on else Loc.t("maxi_drive")%inputs,Loc.t("maxi_hand")%slide]
		var go: String = Loc.t("maxi_start")
		if stage=="result":
			title = Loc.t("maxi_win" if won else "maxi_loss")
			lines = [(_clock(result_time) if won else Loc.t("maxi_rival_time")%_clock(result_time))+"    ·    "+Loc.t("maxi_hits")%hits,Loc.t("maxi_pique" if won else "maxi_gana")]
			go = Loc.t("maxi_retry")
		elif stage=="pause":
			title = Loc.t("maxi_pause")
			go = Loc.t("maxi_resume")
		_pen(title,Rect2(85,171,444,78),52,PAPER,false,true)
		_rule(87,257,443)
		for j in lines.size():
			_label(lines[j],Rect2(88,276+j*42,440,40),22,PAPER,true)
		var best := int(G.stats.get(track.key,0))
		var pb: String = Loc.t("maxi_record" if stage=="result" and record else "maxi_best")
		_label(pb+"   "+(_clock(best*0.001) if best>0 else "—"),Rect2(88,415,440,44),24,GOLD,true)
		_button("go",go,Rect2(85,490,240,76),not _exit_selected)
		_button("exit",Loc.t("maxi_out"),Rect2(340,490,188,76),_exit_selected)
		return
	_box(Rect2(28,26,262,103),NIGHT,18)
	_label(Loc.t("maxi_copa"),Rect2(47,37,223,33),18,MINT,true)
	_label("%d km/h    %s" % [roundi(me.speed*3.6),_clock(elapsed)],Rect2(47,72,223,40),25,PAPER,true)
	_box(Rect2(326,26,630,92),NIGHT,17)
	for i in 2:
		var y := 51+i*39
		var end := 496+431*clampf((me.s if i==0 else maxi.s)/track.length,0,1)
		var c := GOLD if i==0 else MINT
		_label(Loc.t("maxi_you") if i==0 else "MAXIMILIANO",Rect2(347,y-16,141,32),18,c,true)
		draw_line(Vector2(496,y),Vector2(927,y),Color("526575"),6,true)
		draw_line(Vector2(496,y),Vector2(end,y),c,6,true)
		draw_circle(Vector2(end,y),8,c)
	if track.laps>1:
		_box(Rect2(967,29,111,68),NIGHT,15)
		_label(Loc.t("maxi_lap")%[me.lap,track.laps],Rect2(972,33,101,60),20,GOLD)
	if not Touch.on:
		_button("back",Loc.t("maxi_pause"),Rect2(1085,29,164,68))
	if stage=="count" or elapsed<0.7:
		_box(Rect2(525,188,230,110),NIGHT,18,PAPER,2)
		_pen(str(ceili(countdown)) if countdown>0 else Loc.t("maxi_go"),Rect2(535,188,210,110),70,GOLD)
	elif flash>0:
		_box(Rect2(430,162,420,58),ORANGE,16)
		_label(Loc.t(feedback),Rect2(440,162,400,58),26,NIGHT)
	elif cos(me.h-track.heading(me.s))< -0.15:
		_box(Rect2(430,162,420,58),ORANGE,16)
		_label(Loc.t("maxi_wrong"),Rect2(440,162,400,58),26,NIGHT)
	if stage=="run":
		_box(Rect2(482,630,316,58),NIGHT,16)
		_label(Loc.t("maxi_checkpoint")%[me.next,checkpoints.size()],Rect2(490,633,300,52),23,MINT)
