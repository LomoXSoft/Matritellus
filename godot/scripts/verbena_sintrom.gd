extends Node3D
## Temporary sets live in the room's local coordinate system, independent of NPC routines.
const Fair = preload("res://scripts/feria_mazo.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")
const Art = preload("res://scripts/petanca.gd")
const C := [0xd83956,0xefaa28,0x208b95,0xffefb8]
const BEGO := {"top":3,"shirt":0xd44056,"hair_style":1,"hair":0x832e27,"glasses":8,"glasses_color":0xac2432,"earrings":2,"lashes":2,"skin":0xf1ba8c}
const MANOLO := {"face":1,"hair_style":10,"hair":0x908582,"top":23,"shirt":0x19a18e,"skin":0xe3aa87,"glasses":6}
var q
var kind := ""
var cast := {}
var marks := {}
var clock := 0.0
var worm := false
var down := false
var pair: Array = []
var partner := ""
var saved := {}
var tape
var coat

# A single regular crosses the open aisle in front of the two rock columns.
# He uses the same stairs as the player without adding a body to either narrow passage.
const AISLE := [Vector2(-10.65,28.5),Vector2(-10.65,20.54),Vector2(-5.3,20.54),
	Vector2(-1.9,22.17),Vector2(1.9,22.17),Vector2(5.3,20.54),Vector2(8.96,20.54),
	Vector2(9.02,21.85),Vector2(10.6,22.0),Vector2(10.6,30.5)]
var regular
var waypoint := 1
var direction := 1
var rest := 1.5
const VOICES := ["paca","arturito","asuncion","felipe","bego","ezequiel"]
var remark: Label3D
var talking_guest
var remark_time := 0.0
var quiet := 3.2
var heard := []

func _look(id: String) -> Dictionary:
	if id=="bego": return BEGO.duplicate()
	if id=="arturito": return Art.LOOK.duplicate()
	if id=="player": return q.G.player.look.duplicate()
	if Centre.TABLE_LOOKS.has(id): return Centre.TABLE_LOOKS[id].duplicate()
	if q.G.named.has(id): return q.G.named[id].look_data.duplicate()
	return {"top":6,"face":1,"hair":0xbbbbba,"hair_style":10,"shirt":0xffe6c6,"skin":0xe4af89}

func guest(id: String,x: float,z: float,h: float,model := ""):
	var a = Fair.guest(self,id,Vector3(x,0,z),h,_look(model if model!="" else id))
	cast[id] = a
	_inside(a)
	return a

func _inside(node) -> void:
	for m in node.find_children("*","VisualInstance3D",true,false):
		m.layers = 1<<10

func label(at: Vector3,s: String,px: float) -> Label3D:
	var l := Label3D.new()
	add_child(l)
	l.text = s
	l.position = at
	l.font_size = 44
	l.outline_size = 12
	l.pixel_size = px
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.modulate = Color("ffe6a3")
	return l

func build(owner_service,where: String) -> void:
	q = owner_service
	kind = where
	if kind=="centro":
		guest("paca",-0.65,4.35,PI)
		guest("alcalde",0.76,4.55,-2.86)
		guest("arturito",-1.19,5.6,2.4)
		guest("felipe",0.35,5.98,PI)
		marks.centro = label(Vector3(0,2.44,4.55),Loc.t("sin_committee"),0.005)
		_inside(self)
		return
	var spot: Vector3 = get_parent().CLOAK_POS
	guest("bego",spot.x,spot.z,0.0).position.y = spot.y
	coat = Fair.group(self,Vector3(6.18,1.1,1.47))
	for i in 9:
		Fair.part(coat,"ball",0x865139 if i%2 else 0x985e3b,Vector3((i-4)*0.084,0.28,0),Vector3(0.083,0.51-absf(i-4)*0.034,0.16))
	for i in [-1,1]:
		Fair.part(coat,"ball",0xd39b65,Vector3(0.15*i,0.68,0.12),Vector3(0.21,0.125,0.12),Vector3(0,0,i*0.52))
	Fair.part(coat,"box",0xffd686,Vector3(0.12,0.38,0.18),Vector3(0.13,0.16,0.035))
	for k in q.GAMES:
		var s: Vector2 = q.SPOTS[k]
		marks[k] = label(Vector3(s.x,2.42,s.y),Loc.t("sin_"+k),0.0055)
	if kind=="tarde":
		for row in [["genaro",1.94,8.35],["paca",-2.23,8.4],["venancio",-2.1,10.43],["josefa",2.3,10.42],["arturito",4.58,7.53],["asuncion",-4.2,8.1],["felipe",5.9,8.86]]:
			guest(row[0],row[1],row[2],PI)
		if q.done() and int(q.G.stats.get("petanca",0))>=6 and q.G.day_n%3!=0:
			guest("vasile",5.86,7.36,-1.7)
			cast.arturito.rotation.y = 1.7
		_decorate()
	var lamp := OmniLight3D.new()
	add_child(lamp)
	lamp.position = Vector3(0,3.8,5.7)
	lamp.light_color = Color("ffdcc0")
	lamp.omni_range = 9.0
	lamp.light_energy = 2.45
	lamp.light_cull_mask = 1<<10
	_inside(self)

func _stroll(dt: float) -> void:
	var room = get_parent()
	if regular==null:
		regular = Fair.guest(self,"Parroquiano",Vector3(AISLE[0].x,room.STAGE_H,AISLE[0].y),PI,
			{"face":2,"hair_style":4,"hair":0x523328,"shirt":0x26c4ae,"top":6,"shoes":0xfff0d0,"skin":0xe9a276})
		_inside(regular)
	var pos := Vector2(regular.position.x,regular.position.z)
	var dest: Vector2 = AISLE[waypoint]
	var next := pos.move_toward(dest,dt*1.72)
	var pp: Vector2 = q.G.player.p-room.INSIDE
	rest -= dt
	var walking := rest<=0 and (pp.distance_to(next)>1.05 or pp.distance_to(next)>pp.distance_to(pos))
	if walking:
		var forward := dest-pos
		regular.h = rotate_toward(regular.h,atan2(forward.x,forward.y),dt*6.4)
		regular.position = Vector3(next.x,MapData.foot(room.INSIDE+next)-room.level,next.y)
		regular.sync()
		if next==dest:
			if waypoint==0 or waypoint==AISLE.size()-1:
				direction *= -1
				rest = randf_range(7.0,12.0)
			waypoint += direction
	regular.anim(walking,dt,1.72 if walking else 0.0)

func _whisper(dt: float) -> void:
	var g = q.G
	if remark_time<=0 and quiet>0:
		quiet -= dt
		return
	var size: Vector2 = g.cam.get_viewport().get_visible_rect().size
	var area := Rect2(size*Vector2(0.13,0.31),size*Vector2(0.74,0.53))
	if remark_time>0:
		remark_time -= dt
		if remark_time<=0 or not is_instance_valid(talking_guest) or not talking_guest.is_visible_in_tree() or not g.cam.is_position_in_frustum(talking_guest.global_position+Vector3.UP):
			remark.hide()
			remark_time = 0
		else:
			remark.follow(g.cam,talking_guest.global_position+Vector3.UP*2.15,area,23.0)
		return
	quiet = 0.65
	var choices := []
	for id in VOICES:
		var n = g.fiesta.ezequiel if id=="ezequiel" else cast.get(id)
		if id in heard or not is_instance_valid(n) or not n.is_visible_in_tree(): continue
		var point: Vector3 = n.global_position+Vector3.UP*1.55
		if point.distance_to(g.player.global_position)>9.0 or g.cam.is_position_behind(point): continue
		if area.has_point(g.cam.unproject_position(point)):
			choices.append([id,n])
	if choices.is_empty(): return
	var choice: Array = choices.pick_random()
	talking_guest = choice[1]
	heard.append(choice[0])
	if remark==null:
		remark = preload("res://scripts/murmullo.gd").new()
		remark.width = 540
		remark.render_priority = 100
		remark.outline_render_priority = 99
		remark.outline_size = 15
		remark.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		add_child(remark)
		_inside(remark)
	remark.text = Loc.t("sin_murmullo")[VOICES.find(choice[0])]
	remark_time = 4.5
	quiet = randf_range(9.0,15.0)
	g._whisper_t = maxf(g._whisper_t,remark_time+2.0)
	remark.follow(g.cam,talking_guest.global_position+Vector3.UP*2.15,area,23.0)

func _decorate() -> void:
	for i in 23:
		var x := float(i-11)*0.64
		var h := 4.12-0.64*cos(x*0.74)
		Fair.part(self,"box",0xffe5a1,Vector3(x,h,9.4),Vector3(0.69,0.021,0.03),Vector3(0,0,0.46*sin(x*0.74)))
		Fair.part(self,"cone",C[i%4],Vector3(x,h-0.24,9.4),Vector3(0.29,0.49,0.059),Vector3(PI,0,0))
	for x in [-5.7,5.7]:
		for i in 5:
			var pos := Vector3(x+cos(4*i)*0.43,2.67+sin(4*i)*0.49,7+i*0.05)
			Fair.part(self,"ball",C[i%4],pos,Vector3(0.32,0.39,0.32))
			Fair.part(self,"box",0xf4ddba,pos-Vector3(0,0.84,0),Vector3(0.01,1.1,0.01))
	label(Vector3(0,2.98,10.42),Loc.t("sin_sign"),0.0044)
	var table = Fair.group(self,Vector3(4.5,0,5.55))
	Fair.part(table,"box",0xffefd2,Vector3(0,0.79,0),Vector3(3.0,0.11,0.91))
	for x in [-1.25,1.25]:
		for z in [-0.33,0.33]:
			Fair.part(table,"box",0x614033,Vector3(x,0.4,z),Vector3(0.08,0.8,0.08))
	for i in 3:
		var p := Vector3(i-1,0.86,0)
		Fair.part(table,"cyl",0xfffaf4,p,Vector3(0.36,0.065,0.36))
		if i==0:
			Fair.part(table,"cyl",0xcd8c3d,p+Vector3.UP*0.082,Vector3(0.3,0.12,0.3))
		else:
			for j in 17:
				Fair.part(table,"ball",0x8c992f if i==1 else 0xffc566,p+Vector3(0.235*sin(j*4),0.09+0.03*cos(j),0.19*cos(j*3)),Vector3(0.06,0.05,0.059))
	for i in 3:
		Fair.part(table,"cyl",0xb7773d,Vector3(i*0.18-1.11,0.49,-0.5),Vector3(0.029,1,0.029))
		Fair.part(table,"box",0xb7773d,Vector3(i*0.18-1.06,1,-0.5),Vector3(0.17,0.065,0.06))
	Fair.part(self,"box",0x1e974c,Vector3(2.6,1.65,23.91),Vector3(0.87,0.83,0.21))
	for axis in [Vector3(0.58,0.14,0.05),Vector3(0.14,0.58,0.05)]:
		Fair.part(self,"box",0xffffff,Vector3(2.6,1.65,23.78),axis)

func shot(k: String) -> void:
	var from := Vector3(0,1.86,2.52)
	var to := Vector3(0,0.64,6.83)
	if k=="centro":
		from = Vector3(0,1.92,0.85)
		to = Vector3(0,1.13,4.6)
	elif k=="barra":
		from = Vector3(-6.48,2.01,13.43)
		to = Vector3(-10.30,1.10,13.90)
	elif k=="ropero":
		from = Vector3(7.60,2.45,5.58)
		to = Vector3(7.30,1.15,1.41)
	elif k=="gusano":
		from = Vector3(0.3,2.34,2.25)
		to = Vector3(0,0.84,7.23)
	q.frame(to_global(from),to_global(to),45.0)

# Follow the musical phrase instead of cutting on each input. A low aim keeps
# both pairs of shoes above the fixed lane, including on the near side of the arc.
func _dance_camera() -> void:
	var ui = q.panel
	var phase: float = ui.pulse()
	var arc := 0.30*sin(phase*TAU/24-0.65)
	var sweep := cos(phase*TAU/16)
	var intro := 1.0-smoothstep(0,4,phase)
	var radius := 4.78+0.20*sweep+0.44*intro
	var focus := Vector3((pair[0].position.x+pair[1].position.x)*0.20,0.335,6.89)
	var eye := Vector3(radius*sin(arc),1.75+0.45*sin(phase*TAU/24+0.9)+0.40*intro,6.89-radius*cos(arc))
	q.frame(to_global(eye),to_global(focus),49.5+1.4*sweep)

func dance(id: String) -> void:
	partner = id
	if id in cast:
		cast[id].hide()
	pair = [guest("player",-0.83,6.89,PI-0.6),guest("partner",0.83,6.89,PI+0.6,id)]
	animate(0.0)

func end_dance() -> void:
	for a in pair:
		cast.erase(String(a.name))
		a.queue_free()
	pair.clear()
	if partner in cast:
		cast[partner].show()
	partner = ""

func _remember(id: String) -> void:
	var a = cast[id]
	saved[id] = a.transform

func fallen() -> void:
	down = true
	for id in ["genaro","venancio","paca","josefa","asuncion"]:
		_remember(id)
	cast.genaro.position = Vector3(-0.67,0.61,6.41)
	cast.genaro.rotation = Vector3(0,PI,1.48)
	cast.venancio.position = Vector3(1.47,0,6.9)
	cast.paca.position = Vector3(-1.47,0,6.92)
	cast.josefa.position = Vector3(0.64,0,8.24)
	cast.asuncion.position = Vector3(-0.68,0,8.27)
	tape = Fair.group(self,Vector3(0,1.17,6.32))
	Fair.part(tape,"box",0xffcb45,Vector3.ZERO,Vector3(2.75,0.07,0.04))
	for i in 28:
		Fair.part(tape,"box",0x301c13,Vector3(i*0.1-1.35,0,-0.024),Vector3(0.01,0.03,0.01))
	_inside(tape)

func stand() -> void:
	for id in saved:
		cast[id].transform = saved[id]
	saved.clear()
	tape.queue_free()
	down = false
	worm = false

func animate(dt: float) -> void:
	clock += dt
	var beat := clock*TAU*2.5
	if kind=="centro":
		marks.centro.visible = not q.fixed
		return
	var roaming: bool = not q.fixed and not down and q._free() and not q.G.map_open and not q.G.menu.visible and not q.G.paused
	if roaming:
		_stroll(dt)
	if roaming and q.G.player.p.y < get_parent().K_Z0 and q.G.diario.front==null:
		_whisper(dt)
	elif remark!=null:
		remark.hide()
		remark_time = 0.0
	if regular!=null: regular.visible = not q.fixed and not down
	coat.visible = q.stage()=="abrigo"
	for key in marks:
		marks[key].visible = remark_time<=0 and not down and pair.is_empty() and not q.fixed and (q.done() or (key=="ropero" if q.stage()=="abrigo" else key not in q.shifts()))
	for id in cast:
		var a = cast[id]
		if id=="bego" or id in ["player","partner"] or not a.visible:
			continue
		if down:
			if id=="genaro" and worm:
				a.position.y = 0.69+0.16*sin(beat)
				a.rotation.z = 1.5+0.23*cos(beat)
				a.anim(true,dt,2.5)
			continue
		a.hand_at = Vector3(0.38,1.12+0.29*sin(beat+a.position.x),0.17)
		a.anim(true,dt,1.38)
		a.inner.rotation.z = 0.1*sin(beat+a.position.x)
	if pair.size()==2:
		for i in 2:
			_dancer(i,dt)
		_dance_camera()

# One phrase per accepted arrow, in the same beat units as the lane. The two
# guests are temporary models. Start with their actual stance, then articulate
# the feet and hands in local space so a turn never pulls the shoes apart.
func _dancer(i: int,dt: float) -> void:
	var a = pair[i]
	var ui = q.panel
	var side := 2*i-1
	var phase: float = ui.pulse()
	var act: int = ui.step_move
	var style: int = ui.variant
	var u := clampf((phase-ui.last_beat)/minf(1.82,ui._spacing()*0.94),0.0,1.0)
	var beat := sin(phase*PI)
	var weight := sin(u*PI)
	var flourish := weight*weight
	var quiet := i==1 and partner=="venancio"
	var flair := 1.18 if i==1 and partner=="arturito" else (0.72 if quiet else 1.0)
	var sway := beat*(1.0-weight)
	var yaw := PI+side*(0.46+0.07*sway)
	var lean := side*0.055*sway
	var stride := 0.0
	var depth := 0.0
	var lift := 0.0
	var reach: float = a._hx
	var left := Vector3(-reach,0.83+0.11*beat,0.18)
	var right := Vector3(reach,0.83-0.11*beat,0.18)
	a.anim(false,dt,0,false)
	var l = a._fl
	var r = a._fr
	l.rotation = Vector3.ZERO
	r.rotation = Vector3.ZERO
	l.position.y += 0.075*maxf(0,sway)
	r.position.y += 0.075*maxf(0,-sway)
	# Facing the camera, local +X is screen right. The lateral figures travel
	# together. Turns and one-foot balances mirror each other across the pair.
	var dir := (act*2-1) if act in [0,1] else side
	if act==3 and style==1: dir = -dir
	var lead = r if dir>0 else l
	var follow = l if dir>0 else r
	if act in [0,1]:
		var travel := 0.28 if style==0 else 0.19
		stride = -dir*travel*flourish
		yaw -= side*0.27*flourish
		lean -= dir*0.105*weight
		# Step out, transfer weight and collect. The trailing shoe stays down
		# until the leading one lands. Reverse the transfer on the way back.
		var leg := minf(u,1.0-u)*2
		var place := smoothstep(0,0.51,leg)
		var collect := smoothstep(0.50,1,leg)
		lead.position.x += dir*travel*(place-flourish)
		follow.position.x += dir*travel*(collect-flourish)
		lead.position.y += 0.095*sin(PI*place)
		follow.position.y += 0.085*sin(PI*collect)
		if style==0: # open with one hand in the air
			left += Vector3(-0.13,0.41-0.33*dir,0.04)*weight
			right += Vector3(0.13,0.41+0.33*dir,0.04)*weight
		elif style==1: # cross behind and clap in front
			follow.position += Vector3(0.20*dir,0.06,-0.27)*flourish
			left = left.lerp(Vector3(-0.12,1.00,0.57),flourish)
			right = right.lerp(Vector3(0.12,1.00,0.57),flourish)
		else: # flick the toe, swing the opposite hand
			lead.position += Vector3(0.10*dir,0.20,0.28)*flourish
			lead.rotation.x = -0.5*flourish
			left += Vector3(-0.11,0.32+dir*0.26,dir*0.26)*weight
			right += Vector3(0.11,0.32-dir*0.26,-dir*0.26)*weight
	elif act==2:
		var turn := smoothstep(0,1,u)
		yaw += TAU*side*(turn if style!=1 else -turn)
		lean += side*0.09*weight
		lead.position += Vector3(0,0.16,0.15)*weight
		follow.rotation.y = -0.41*side*weight
		if style==0: # both hands high
			left += Vector3(-0.12,0.77,0)*weight
			right += Vector3(0.12,0.77,0)*weight
		elif style==1: # unwind with arms out
			left += Vector3(-0.28,0.23,0.05)*weight
			right += Vector3(0.28,0.23,0.05)*weight
		else: # a little jump at the top of the turn
			if not quiet: lift = 0.18*maxf(0.0,1.0-pow((u-0.5)/0.31,2))
			left += Vector3(-0.09,0.79,0)*weight
			right += Vector3(0.08,-0.14,0.27)*weight
	elif act==3:
		# Hold the pose on one foot before pushing off to the next beat.
		var hold := smoothstep(0,0.34,u)*(1-smoothstep(0.66,1,u))
		lean += dir*0.24*hold
		lead.position += Vector3(0.11*dir,0.21,0.32 if style!=2 else -0.29)*hold
		lead.rotation.x = -0.39*hold if style!=2 else 0.64*hold
		stride = 0.13*dir*hold
		left += Vector3(-0.26,0.26+0.25*dir,0.08)*hold
		right += Vector3(0.26,0.26-0.25*dir,0.08)*hold
		if style==2:
			depth = -0.14*hold
			yaw += side*0.69*hold
	else: # a missed step makes the couple recoil, then find the beat again
		lean += 0.16*side*sin(u*TAU)*weight
		stride = 0.11*side*weight
		left += Vector3(-0.12,0.32,0.14)*weight
		right += Vector3(0.12,0.32,0.14)*weight
	if i==1 and partner=="felipe":
		yaw += 0.64*maxf(0,sin(phase*0.75))
	elif i==1 and partner=="paca":
		right.y += 0.27*maxf(0,beat)*(1-weight)
	elif i==1 and partner=="asuncion" and act==-1:
		left = left.lerp(Vector3(-reach,0.72,0.07),weight)
		right.y += weight*0.37
	a.position = Vector3(side*0.88+stride,lift*flair,6.89+depth)
	a.rotation.y = yaw
	lean *= flair
	a.inner.rotation.z = lean
	a.inner.scale.y = 1.0-0.038*absf(beat)
	a.box_hands(left,right)
	# Counter-rotate the shoes at the ankles when the torso sways.
	for shoe in [l,r]:
		shoe.position = shoe.position.rotated(Vector3.BACK,-lean)
		shoe.rotation.z = -lean
