extends Node
## Julito Tomate. One NPC, one shift. The pool stays asleep between visits.
const Parts := preload("res://scripts/parts.gd")
const Foski := preload("res://scripts/foski.gd")
const RED := 0xd92029
const WHITE := 0xfffdfa
const LOOK := {"shirt":WHITE,"top":0,"hair":0x563325,"hair_style":0,"hat":"cap","hat_color":RED,
	"skin":0xffcdac,"eyes":1,"eye_color":0x3e613e,"brows":0,"build":0.94,"shoe_type":3,"shoes":0x243b59}
# Steps, north end, east shower, lawn, then a breather under the straw parasol.
const ROUTE := [Vector2(-12.93,-20.65),Vector2(-13.82,-20.65),Vector2(-13.82,-26.91),
	Vector2(12.67,-26.91),Vector2(12.67,12.25),Vector2(20.3,12.25),Vector2(24.67,14.4),Vector2(23.6,9.91)]
const FAMILY := 6
const SHADE := 7
const HEIGHT := 1.81
const SPEED := 2.32
const CHAIR_TIME := 32.0
const REST_TIME := 19.0
var G
var pool
var family
var n
var street: Vector2
var on_duty := false
var heat := 0.0
var _face: MeshInstance3D
var _flush := StandardMaterial3D.new()
var _nose := StandardMaterial3D.new()
var _freckles := StandardMaterial3D.new()
var _gear := Node3D.new()
var _whistle := Node3D.new()
var _watch := 0.0
var _shift_day := -1
var _stop := 0
var _direction := 1
var _wait := CHAIR_TIME
var _survey := 0.0
var _cooldown := 0.0
var _running := 0.0
var _reply := 0.0
var _ignored := 0.0
var _whistling := 0.0
var _act := ""
var _step := 0
var _line_time := 0.0
var _round := 0
var _seen_round := 0
var _quip := 0
var _last_call := -1
var _speaking
var _exposed := true
var _light_check := 0.0

func setup(game,neighbours) -> void:
	G = game
	family = neighbours
	name = "Julito"
	process_priority = 115
	n = G._add_npc("julito",LOOK.duplicate(),"adult_m",Vector2(-43,-1221),10.0)
	street = n.p
	_uniform()
	n.FigureLight.dress(n.inner)
	_skin()

# Block lettering on the same curved cotton print as the basketball jersey.
func _back_print() -> void:
	const WORD := "SOCORRISTA"
	const GLYPHS := {
		"S":[15,16,16,14,1,1,30], "O":[14,17,17,17,17,17,14],
		"C":[15,16,16,16,16,16,15], "R":[30,17,17,30,20,18,17],
		"I":[14,4,4,4,4,4,14], "T":[31,4,4,4,4,4,4], "A":[14,17,17,31,17,17,17]
	}
	var ink := Parts.col(0xbc101d)
	var img := Image.create(WORD.length()*24+2,46,false,Image.FORMAT_RGBA8)
	img.fill(Color(ink,0))
	for i in WORD.length():
		var rows: Array = GLYPHS[WORD[i]]
		for y in 7:
			for x in 5:
				if rows[y] & (16 >> x):
					img.fill_rect(Rect2i(2+i*24+x*4,1+y*6,6,8),ink)
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	var back := Foski.print_on(n,mat,0.139,0.785,4.78,WORD)
	back.rotation.y = PI
	back.reparent(_gear,false)

func _uniform() -> void:
	n.inner.add_child(_gear)
	_gear.visible = false
	_back_print()
	# Red swim shorts with a gathered waist, white side piping and drawstring.
	n._band(RED,0.354,0.23,0.013)
	n._band(0xb61621,0.462,0.038,0.016)
	for side: int in [-1,1]:
		n._strip(WHITE,side*PI/2,0.248,0.442,0.025,0.016,0.009)
		n._strip(WHITE,side*0.044,0.359+side*0.011,0.462,0.014,0.021,0.009)
	n._dot(WHITE,0,0.456,0.022,0.65,0.023)
	# Yellow cord and a small metal whistle, attached to his chest.
	for side: int in [-1,1]:
		var cord := Parts.part("box",0xffd24b,Vector3(side*0.095,0.78,0.326),Vector3(0.026,0.42,0.025))
		cord.rotation = Vector3(-0.15,0,-0.46*side)
		_gear.add_child(cord)
	_gear.add_child(_whistle)
	_whistle.position = Vector3(0,0.58,0.39)
	_whistle.add_child(Parts.part("box",0x21394a,Vector3.ZERO,Vector3(0.093,0.13,0.07)))
	_whistle.add_child(Parts.part("box",0xf4eee2,Vector3(0,0.008,0.039),Vector3(0.067,0.034,0.012)))
	# Rescue badge on the cap.
	var badge := Parts.part("box",0x28517a,Vector3(0,1.79,0.485),Vector3(0.19,0.17,0.047))
	badge.rotation.x = -0.56
	n.neck.add_child(badge)
	for size in [Vector3(0.128,0.039,0.02),Vector3(0.039,0.13,0.02)]:
		badge.add_child(Parts.part("box",0xfffaf0,Vector3(0,0,0.66),size/badge.scale))

func _skin() -> void:
	# Match hands and face through the entire sunburn, even as the overlay disappears.
	for paint in [_flush,_nose]:
		paint.roughness = 1.0
		paint.rim_enabled = true
		paint.rim_tint = 0.6
		n.FigureLight.register(paint)
	_face = Parts.part("head",LOOK.skin,Vector3(0,1.38,0),Vector3.ONE*1.005)
	_face.material_override = _flush
	n.neck.add_child(_face)
	var dots := SurfaceTool.new()
	dots.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: int in [-1,1]:
		var cheek := Parts.part("ball",0xf59a8c,Vector3(side*0.30,1.27,0.37),Vector3(0.094,0.064,0.044))
		cheek.material_override = _nose
		n.neck.add_child(cheek)
		if side<0:
			_speckle(dots,cheek,[Vector3(-0.56,0.06,0.010),Vector3(-0.17,0.41,0.013),
				Vector3(-0.12,-0.32,0.012),Vector3(0.31,0.02,0.009)])
		else:
			_speckle(dots,cheek,[Vector3(-0.25,0.18,0.011),Vector3(0.10,-0.27,0.014),
				Vector3(0.30,0.39,0.010),Vector3(0.61,-0.08,0.009)])
	var button := Parts.part("ball",LOOK.skin,Vector3(0,1.343,0.49),Vector3(0.078,0.058,0.055))
	button.material_override = _nose
	n.neck.add_child(button)
	_speckle(dots,button,[Vector3(-0.32,0.26,0.008),Vector3(0.17,0.42,0.010)])
	var freckles := MeshInstance3D.new()
	freckles.name = "Pecas"
	freckles.mesh = dots.commit()
	freckles.material_override = _freckles
	freckles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.neck.add_child(freckles)
	_tint(0.0)

# Paint small discs on the cheeks and nose in one mesh. XY are local offsets
# in units of the underlying ellipsoid, Z is the freckle radius in metres.
func _speckle(dots: SurfaceTool, skin: MeshInstance3D, spots: Array) -> void:
	for spot: Vector3 in spots:
		var rim := PackedVector3Array()
		for i in 10:
			var uv := Vector2(spot.x,spot.y)+Vector2.from_angle(-TAU*i/10)*spot.z/Vector2(skin.scale.x,skin.scale.y)
			var local := Vector3(uv.x,uv.y,sqrt(1.0-uv.length_squared()))
			rim.append(skin.transform*local+Vector3.BACK*0.001)
		dots.set_normal((rim[0]-skin.position).normalized())
		dots.add_triangle_fan(rim)

func _tint(amount: float) -> void:
	heat = clampf(amount,0,1)
	_face.visible = heat>0.01
	_freckles.albedo_color = Parts.col(0x96492b).lerp(Parts.col(0x611e15),heat)
	_flush.albedo_color = Parts.col(LOOK.skin).lerp(Parts.col(0xec4737),heat)
	_nose.albedo_color = Parts.col(0xf19c87).lerp(Parts.col(0xd22320),minf(1,heat*1.42))

func _sunny() -> bool:
	if G.raining or G.rain>0.25 or G.clock<G.SUNRISE or G.clock>=G.SUNSET:
		return false
	var ray: Vector3 = pool.global_basis.inverse()*G.sun.global_basis.z
	if ray.y<=0.01:
		return false
	var pos: Vector2 = pool._to_frame(n.p)
	var eye := 1.45+float(n.y)
	# The straw roofs are decorative, so test the ray against their discs.
	if eye<2.4:
		for centre: Vector2 in pool.parasols:
			var height := 2.30+sin(centre.y)*0.065
			var at := pos+Vector2(ray.x,ray.z)*((height-eye)/ray.y)
			if at.distance_squared_to(centre)<1.54*1.54:
				return false
	return true

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.world==null or G.world.piscina_verano==null:
		return
	pool = G.world.piscina_verano.dentro
	if pool==null or not G.phase in ["play","free","talking","selfshot"]:
		return
	_watch -= dt
	if _watch<=0:
		_watch = 0.4
		_schedule()
	if not on_duty or not pool.shown:
		if _act!="" or _reply>0 or _speaking!=null:
			_quiet()
		return
	if G.dlg!=null or G.phase=="talking" or G.in_cutscene() or G.menu.visible:
		_quiet()
		return
	if G.phase=="selfshot":
		return
	if n.state in ["down","fly"] or n.away:
		_quiet()
		return
	if n.state!="busy":
		_start_shift()
	# His shift can begin before the first visitor activates the raised floor.
	if absf(n.global_position.y-pool.level)>0.02:
		n.p = n.p
	_light_check -= dt
	if _light_check<=0:
		_light_check = 0.25
		_exposed = _sunny()
	_tint(heat+dt*(1.0/23.0 if _exposed else -1.0/19.0))
	_survey += dt
	_whistling = maxf(0,_whistling-dt)
	_patrol(dt)
	_warnings(dt,G.player.run_k>0.22)
	_pose(dt)

func _schedule() -> void:
	if G.phase not in ["free","play"] or G.dlg!=null or G.in_cutscene() or n.away or n.state in ["down","fly"]:
		return
	var want: bool = pool.taquilla.bathing(G)
	if want and (not on_duty or _shift_day!=G.day_n):
		if not on_duty and (G.sees(n.p) or G.paseos.corrillo_with(n)):
			return
		_start_shift()
	elif not want and on_duty:
		if G.sees(street):
			return
		_quiet()
		on_duty = false
		_gear.visible = false
		n.aparte = null
		n.lines_key = n.id
		if n._label!=null:
			n._label.position.y = 2.5*n.size
			n._label.modulate = Color.WHITE
			n._label.pixel_size = 0.011
		n.state = "idle"
		n.still = false
		n.y = 0
		n.inner.rotation = Vector3.ZERO
		n.neck.rotation = Vector3.ZERO
		n.home = street
		n.p = street
		n.anim(false,0,0)
		n.sync()
		n.reset_physics_interpolation()
		if G.near_npc==n:
			G.near_npc = null
	if not on_duty:
		if heat>0:
			_tint(heat-0.02)
		if not n.walker and G.paseos.on:
			G.paseos.stroll(n,street,450.0)

func _start_shift() -> void:
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.aparte = null
	n.state = "busy"
	n.still = true
	n.lines_key = "julito_piscina"
	_gear.visible = true
	on_duty = true
	_shift_day = G.day_n
	_stop = 0
	_direction = 1
	_wait = CHAIR_TIME
	_cooldown = 0.0
	_round = 0
	_seen_round = 0
	_light_check = 0
	_tint(0)
	n.home = _point(0)
	n.p = n.home
	n.h = pool.in_h
	_pose(0.0)
	n.reset_physics_interpolation()

func _point(i: int) -> Vector2:
	return pool.spot(ROUTE[i].x,ROUTE[i].y)

func _patrol(dt: float) -> void:
	if _act!="" or _reply>0:
		return
	if _wait>0:
		_wait = maxf(0,_wait-dt)
		return
	var target := _stop+_direction
	var goal := _point(target)
	var ladder := maxi(target,_stop)==1
	var dir: Vector2 = n.p.direction_to(goal)
	n.h = pool.in_h if ladder else atan2(dir.x,dir.y)
	n.p = n.p.move_toward(goal,dt*(0.39 if ladder else SPEED))
	if n.p.distance_squared_to(goal)>0.0001:
		return
	_stop = target
	if _stop==0:
		_direction = 1
		_wait = CHAIR_TIME
	elif _stop==SHADE:
		_direction = -1
		_wait = REST_TIME
		n.h = pool.out_h
	elif _stop==FAMILY and _direction>0:
		_wait = 19.0
		n.h = pool.in_h
		_round += 1

func _pose(dt: float) -> void:
	var chair := _stop==0 and _wait>0
	var climbing := _wait<=0 and maxi(_stop,_stop+_direction)==1
	var moving := _wait<=0 and _reply<=0 and _act==""
	n.y = 0.07
	if chair:
		n.y = HEIGHT
		n.h = pool.in_h-0.48
	elif climbing:
		n.y = lerpf(0.07,HEIGHT,clampf(1.0-n.p.distance_to(_point(0))/0.89,0,1))
	elif _stop>=FAMILY and _wait>0:
		n.y = 0
	n.anim(moving,dt,1.55 if climbing else SPEED)
	if chair:
		for foot in [n._fl,n._fr]:
			foot.position = Vector3(signf(foot.position.x)*0.17,0.08,0.43)
			foot.rotation.x = -0.38
		n.box_hands(Vector3(-0.26,0.54,0.34),Vector3(0.26,0.54,0.34))
	if _reply>0:
		var to: Vector2 = G.player.p-n.p
		n.h = pool.in_h+clampf(angle_difference(pool.in_h,atan2(to.x,to.y)),-1.2,1.2) if chair else atan2(to.x,to.y)
	n.neck.rotation.y = 0.34*sin(_survey*0.91) if chair and _reply<=0 else 0.0
	var k := smoothstep(0,0.2,_whistling)
	_whistle.position = Vector3(0,0.58,0.39).lerp(Vector3(0.05,1.19,0.52),k)
	if k>0:
		n._hr.position = _whistle.position+Vector3(0.11,0,0.018)
	n.sync()

# Brief, local exchanges. One speaker at a time, no dialogue lock.
func _quiet() -> void:
	if _act!="" or _reply>0:
		_cooldown = maxf(_cooldown,12.0)
	if _speaking!=null and _speaking.is_barking():
		_speaking.tick_bark(30)
	_speaking = null
	_act = ""
	_reply = 0
	_running = 0
	_whistling = 0
	_whistle.position = Vector3(0,0.58,0.39)
	family.guard_call = false
	family.son_wait = 0
	family.wave = 0
	family.look_up = 0

func _say(who,line: String,whistle := false,aside := false) -> void:
	if _speaking!=null and _speaking!=who and _speaking.is_barking():
		_speaking.tick_bark(30)
	_speaking = who
	var duration := clampf(1.0+line.length()*0.055,2.1,5.5)
	who.bark(line,duration)
	var label: Label3D = who._label
	if who==n:
		label.position.y = n.y+2.35
		label.pixel_size = 0.0075 if aside else 0.0095
		label.modulate = Color("fff0be") if aside else Color.WHITE
	if whistle:
		_whistling = 0.69
		Sfx.beep(2650.0,0.18,0,-18.0)
	_line_time = duration+0.27

func _warnings(dt: float,running: bool) -> void:
	_cooldown = maxf(0,_cooldown-dt)
	var dist: float = n.p.distance_to(G.player.p)
	if _act!="":
		if dist>19:
			_quiet()
			return
		_line_time -= dt
		if _line_time<=0:
			_exchange()
		return
	if _reply>0:
		_reply -= dt
		if running:
			_ignored += dt
		if _reply<=0:
			if dist<36:
				if _ignored<1.6:
					_say(n,Loc.t("julito_gracias"))
				else:
					var lines: Array = Loc.t("julito_pasan")
					_say(n,lines[_quip%lines.size()],false,true)
					_quip += 1
			_cooldown = 18
		return
	if dist>14 or n.is_barking() or family.people[1].is_barking():
		_running = 0
		return
	var at_family: bool = _stop==FAMILY and _wait>0 and family.visiting
	if _last_call!=G.day_n and G.clock>=pool.taquilla.hours(G.weekday).y-0.25:
		_last_call = G.day_n
		_begin("closing_family" if at_family else "closing")
		return
	if _cooldown>0:
		return
	if at_family and dist<10 and _round>_seen_round:
		var first := _seen_round==0
		_seen_round = _round
		_begin("family" if first else "round")
		return
	var at: Vector2 = pool._to_frame(G.player.p)
	var near_edge: bool = pool.basins.any(func(b): return b.grow(4.5).has_point(at))
	_running = _running+dt if running and near_edge else 0.0
	if _running>=0.25:
		_running = 0
		_reply = 2.9
		_ignored = 0
		_say(n,Loc.t("julito_corre"),true)

func bather(which: String) -> void:
	if not on_duty or not pool.shown or _act!="" or _reply>0 or _cooldown>0 or G.dlg!=null:
		return
	if n.p.distance_to(G.player.p)<14 and not n.is_barking() and not family.people[1].is_barking():
		_begin(which)

func _begin(which: String) -> void:
	_act = which
	_step = 0
	_running = 0
	family.guard_call = true
	_exchange()

func _exchange() -> void:
	if _act=="family":
		var lines: Array = Loc.t("julito_heredia")
		if _step<lines.size():
			var actor = [n,family.people[1],family.people[1],n,family.people[4]][_step]
			_say(actor,lines[_step],_step==0,_step==3)
			if _step==0:
				family.wave = 1.6
			elif _step==1:
				family.son_wait = 1.8
			elif _step==4:
				family.look_up = _line_time
			_step += 1
			return
	elif _step<2:
		var pair: Array
		if _act=="round":
			var rounds: Array = Loc.t("julito_ronda")
			var i := posmod(_round-2,rounds.size())
			pair = rounds[i]
			if i==1 and _step==0:
				family.wave = 1.5
		elif _act in ["bomb","towel"]:
			pair = Loc.t("bath_"+_act+"_call")
		else:
			pair = Loc.t("julito_cierre")[1 if _act=="closing_family" else 0]
		_say(n,pair[_step],_step==0,_step==1)
		_step += 1
		return
	_act = ""
	_cooldown = 22.0
	family.guard_call = false
