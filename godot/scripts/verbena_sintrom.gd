extends Node3D
## Temporary sets live in the room's local coordinate system, independent of NPC routines.
const Fair = preload("res://scripts/feria_mazo.gd")
const Centre = preload("res://scripts/centro_dia_sala.gd")
const Art = preload("res://scripts/petanca.gd")
const C := [0xd83956,0xefaa28,0x208b95,0xffefb8]
const BEGO := {"top":3,"shirt":0xd44056,"hair_style":1,"hair":0x832e27,"glasses":8,"glasses_color":0xac2432,"earrings":2,"lashes":2,"skin":0xf1ba8c}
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
	guest("bego",7.36,1.27,0.0)
	coat = Fair.group(self,Vector3(6.18,1.1,1.23))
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
	elif k=="ropero":
		from = Vector3(6.94,1.79,4.43)
		to = Vector3(6.91,1.2,1.18)
	elif k=="gusano":
		from = Vector3(0.3,2.34,2.25)
		to = Vector3(0,0.84,7.23)
	q.frame(to_global(from),to_global(to),51.0 if k=="baile" else 45.0)

func dance(id: String) -> void:
	partner = id
	if id in cast:
		cast[id].hide()
	pair = [guest("player",-0.83,6.89,PI-0.6),guest("partner",0.83,6.89,PI+0.6,id)]
	_inside(pair[1])
	shot("baile")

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
	coat.visible = q.stage()=="abrigo"
	for key in marks:
		marks[key].visible = not down and pair.is_empty() and not q.fixed and (q.done() or (key=="ropero" if q.stage()=="abrigo" else key not in q.shifts()))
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
		var phase: float = q.panel.pulse()
		for i in 2:
			var a = pair[i]
			var side := 2*i-1
			var action: int = q.panel.step_move
			var progress := clampf((phase-q.panel.last_beat)/2,0,1)
			var leap := sin(PI*progress)
			var twist := TAU*smoothstep(0,1,progress) if action==2 else 0.0
			a.position.x = side*(0.83-0.18*leap)+0.34*leap*(action*2-1 if action<2 else 0)
			a.position.y = 0.056*absf(sin(phase*PI))
			a.rotation.y = PI+side*(0.58+twist)
			if i==1 and partner=="felipe":
				a.rotation.y += 0.62*maxf(0,sin(phase*0.75))
			if i==1 and partner=="venancio":
				a.position.y = 0
			a.hand_at = Vector3(0.38,1.02+0.36*leap,0.28)
			a.anim(true,dt,2.15)
			a.inner.rotation.z = (0.32 if action==3 else 0.09)*sin(phase*PI)*side
