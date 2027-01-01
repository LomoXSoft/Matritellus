extends "res://scripts/obra.gd"
## Off-map recreation hall. Only built on the first visit.
const ORIGIN := Vector2(2370,-1620)
const HALF := 7.6
const D := 13.8
const TALL := 4.25
const INDOORS := 1<<10
const PETROL := 0x164758
const MINT := 0x39998c
const SUN := 0xffb534
const TOMATO := 0xe15a43
const PAPER := 0xfff0d7
const OAK := 0xbc7446
const BLUE := 0x2d669e
const BOARD := Vector2(0,13.4)
const RODS := Vector2(3.95,6.35)
const NET := Vector2(-3.85,6.35)
const KEYS := ["ci_board","ci_rods","ci_net"]
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door := ORIGIN+Vector2(0,0.45)
var in_spawn := ORIGIN+Vector2(0,2.38)
var open := false
var enter_key := "ci_enter"
var closed_key := "ci_shut"
var panel
var visitors := []
var table_props: Node3D
var site: Dictionary
var radius2: float
var G

func build(world,at: Vector2,normal: Vector2) -> void:
	W = world
	G = W.get_parent()
	name = "SalaJuventud"
	door_out = at
	out_spawn = at+normal*1.85
	out_h = atan2(normal.x,normal.y)
	level = MapData.height(ORIGIN)
	for x in [-8,0,8]:
		for z in [-1,7,15]:
			level = maxf(level,MapData.height(ORIGIN+Vector2(x,z)))
	level += 0.23
	position = Vector3(ORIGIN.x,level,ORIGIN.y)
	W.add_child(self)
	site = _poly_deck(PackedVector2Array([Vector2(-8,-1),Vector2(8,-1),Vector2(8,15),Vector2(-8,15)]),level)
	radius2 = site.r2
	visible = false

func prepare_visit(on: bool) -> void:
	if visible==on:
		return
	if body==null:
		_hall()
		_counter(-1)
		_counter(1)
		_commit()
		for child in get_children():
			if child is VisualInstance3D:
				child.layers = INDOORS
		# The wheel's reverse angle looks through the games tables. Keep
		# their visuals together so the broadcast can fold them away.
		table_props = Node3D.new()
		add_child(table_props)
		_tables()
		_commit_merged(table_props)
		for child in table_props.get_children():
			if child is VisualInstance3D: child.layers = INDOORS
		MapData.decks.append(site)
		panel = preload("res://scripts/recreo.gd").new()
		panel.setup(G,self)
	site.r2 = radius2 if on else 0.0
	body.collision_layer = 1 if on else 0
	visible = on
	if on and visitors.is_empty():
		_extra("adult_f",Vector2(4.4,12.41),PI,"ci_info")
		_extra("adult_m",Vector2(-4.2,12.4),PI,"ci_bar")
		_extra("kid",Vector2(-6.48,6.31),PI/2,"ci_fan")
		_extra("adult_f",Vector2(6.39,6.01),-PI/2,"ci_fan")
	for n in visitors:
		n.away = not on
		n.visible = on
		if not on and G.near_npc==n:
			G.near_npc = null

func _extra(voice: String,p: Vector2,h: float,key: String) -> void:
	var look: Dictionary = G._neighbour_look(voice)
	look.voice_i = G.NEIGHBOUR_VOICES.find(voice)
	look.erase("carro")
	look.smoke = false
	if look.get("hat","") in ["straw","pamela"]:
		look.hat = ""
	if key=="ci_fan" and voice=="adult_f":
		look.hat = "diadema"
		look.top = [0,4,19].pick_random()
		look.shoe_type = 5
		look.scale = 0.94
	var n = G.spawn_neighbour(ORIGIN+p,true,look)
	n.lines_key = key
	n.h = h
	n.sync()
	for mesh in n.find_children("*","MeshInstance3D",true,false):
		mesh.layers = INDOORS
	visitors.append(n)

func _near() -> int:
	if G.phase not in ["free","play"] or G.dlg!=null or not G.sitting.is_empty():
		return -1
	var p: Vector2 = G.player.p-ORIGIN
	if p.distance_to(BOARD)<2.1:
		return 0
	if not open or (G.near_npc!=null and G.near_npc.p.distance_to(G.player.p)<1.55):
		return -1
	for i in [1,2]:
		var delta: Vector2 = (p-(RODS if i==1 else NET)).abs()
		var half := Vector2(1.12,0.72) if i==1 else Vector2(1.59,0.91)
		if (delta-half).max(Vector2.ZERO).length()<1.47:
			return i
	return -1

func prompt() -> String:
	var i := _near()
	return Loc.t(KEYS[i]) if i>=0 else ""

func interact() -> bool:
	var i := _near()
	if i<0:
		return false
	if i==0:
		_board()
	else:
		panel.start(i)
	return true

# Bits 1 and 2 are the two stamps. 0 is a fresh card, -1 not enrolled, 4 paid.
func stage() -> int:
	return int(G.stats.get("ci_doblete",-1))

func _board() -> void:
	var before: String = G.phase
	var state := stage()
	var opts := []
	var line: String = ["ci_both","ci_left_net","ci_left_rods","ci_won","ci_done","ci_story"][state]
	if G.coop:
		line = "ci_solo"
	elif state in [-1,3]:
		opts.append([Loc.t("ci_join" if state==-1 else "ci_collect"),func():
			G.phase = before
			if stage()!=state:
				return
			G.stats["ci_doblete"] = 0 if state==-1 else 4
			if state==3:
				G.add_pc(3,true)
			G.hud.toast(Loc.t("ci_both" if state==-1 else "ci_done"),4.5)
			G._save(G.save_si)])
	opts.append([Loc.t("ci_back"),func(): G.phase = before])
	G.ask(null,Loc.t("ci_title"),Loc.t(line),opts)

func finish(kind: int,won: bool) -> String:
	if not won or G.coop:
		return Loc.t("ci_victory" if won else "ci_defeat")
	var state := stage()
	if state>=0 and state<3 and (state & kind)==0:
		G.stats["ci_doblete"] = state | kind
		G._save(G.save_si)
		return Loc.t(["","ci_left_net","ci_left_rods","ci_return"][stage()])
	return Loc.t("ci_victory")

func _block(p: Vector3,d: Vector3,col: int) -> void:
	cbox(p,d,col)
	solid(p,d)

func _hall() -> void:
	box(-HALF,-0.13,0,HALF*2,0.13,D,0xdec99d)
	for i in range(-10,11):
		box(i*0.72,0.001,0,0.011,0.003,D,0xbca97f)
	for j in 19:
		box(-HALF,0.003,0.72*j,HALF*2,0.003,0.012,0xbca97f)
	box(-HALF,TALL,0,HALF*2,0.13,D,PAPER)
	for z in [-0.09,D+0.09]:
		_block(Vector3(0,TALL/2,z),Vector3(HALF*2,TALL,0.18),PAPER)
	for s in [-1,1]:
		var x: float = HALF*s
		_block(Vector3(x+s*0.09,TALL/2,D/2),Vector3(0.18,TALL,D),PAPER)
		box(x-0.03,0,-0.025,0.06,1.14,D+0.05,MINT)
		box(x-0.05,1.155,-0.025,0.1,0.11,D+0.05,SUN)
		for j in 4:
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(x,0,1.99+3.18*j))
			box(-1.25,1.31,0.013,2.5,2.07,0.082,PETROL)
			box(-1.18,1.38,0.1,2.36,1.93,0.041,0xa4dbed)
			box(-1.18,1.39,0.145,2.36,0.52,0.02,0x82b774)
			for k in 4:
				ball(Vector3(-0.88+k*0.57,1.87+0.17*sin(k+j),0.17),0.33,0x579760,1.08,8,5)
			for a in [-0.59,0.59]:
				box(a-0.56,2.4,0.205,1.12,0.85,0.021,0xc1e8f4)
			box(-0.04,1.39,0.51,0.08,1.91,0.041,PAPER)
			box(-1.3,1.29,0.075,2.6,0.08,0.53,OAK)
			box(-1.28,3.04-0.09*(j%3),0.18,2.56,0.42+0.09*(j%3),0.08,SUN)
			home()
	box(-1.15,0,0.01,2.3,2.65,0.096,PETROL)
	for i in 2:
		box(-1.07+i*1.11,0.37,0.12,1.03,2.17,0.032,0x9ac4d3)
		box(-1.07+i*1.11,1.1,0.16,1.03,0.11,0.04,MINT)
	_text("SALIDA",Vector3(0,2.95,0.045),50,PETROL,0.006)
	for s in [-1,1]:
		var x: float = 4.3*s
		box(x-1.11,0,0.04,2.22,2.57,0.15,OAK)
		box(x-0.92,1.15,0.205,1.84,1.13,0.094,0x395265)
		box(x-0.052,0.03,0.21,0.104,2.5,0.119,PETROL)
		_text("ENSAYOS" if s==1 else "AUDIOVISUALES",Vector3(x,2.92,0.065),46,PETROL,0.0058)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,D))
	box(-2.01,0.87,0.02,4.02,2.43,0.13,PETROL)
	box(-1.91,0.97,0.167,3.82,2.23,0.056,OAK)
	for i in 7:
		var x := -1.78+(i%4)*0.921
		var y := 2.13 if i<4 else 1.14
		box(x,y,0.247,0.75,0.872,0.046,[PAPER,SUN,MINT,TOMATO][i%4])
		for j in 4:
			box(x+0.1,y+0.13+0.13*j,0.302,0.39+0.057*j,0.039,0.017,PETROL)
		ball(Vector3(x+0.37,y+0.796,0.317),0.049,0xb6392b)
	_text("EL DOBLETE",Vector3(1.35,1.62,0.28),49,PAPER,0.00292)
	_text("TABLÓN",Vector3(0,3.69,0.09),64,PETROL,0.0066)
	home()
	for z in [3.15,7.99,11.67]:
		for x in [-4,0,4]:
			box(x-1.0,TALL-0.116,z-0.26,2,0.117,0.52,PETROL)
			box(x-0.93,TALL-0.15,z-0.2,1.86,0.04,0.4,0xfff8d3)
		var light := OmniLight3D.new()
		light.light_cull_mask = INDOORS
		light.position = Vector3(0,3.8,z)
		light.light_color = Parts.col(0xffefd7)
		light.omni_range = 10
		light.omni_attenuation = 0.58
		light.light_energy = 0.72
		light.shadow_enabled = false
		add_child(light)

func _counter(s: int) -> void:
	var x := s*4.86
	var col := TOMATO if s<0 else MINT
	_block(Vector3(x,0.525,10.96),Vector3(4.03,1.05,0.83),col)
	box(x-2.11,1.06,10.41,4.22,0.094,1.09,OAK)
	for i in 10:
		box(x-1.83+i*0.4,0.12,10.491,0.084,0.82,0.074,PAPER)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(x,0,D))
	box(-2.43,2.61,0.03,4.86,0.87,0.125,col)
	_text("CANTINA" if s<0 else "INFORMACIÓN",Vector3(0,3.04,0.18),64,PAPER,0.0075)
	for j in 3:
		box(-1.98,0.63+0.61*j,0.01,3.96,0.087,0.51,PETROL)
		for i in 10:
			var colour: int = [SUN,BLUE,PAPER,TOMATO,MINT][(i+j)%5]
			if s<0:
				drum(Vector3(-1.7+i*0.37,0.72+j*0.61,0.29),0.12,0.117,0.33,colour,9)
			else:
				box(-1.84+i*0.37,0.721+j*0.61,0.13,0.29,0.46,0.29,colour)
	home()
	if s<0:
		for i in 3:
			drum(Vector3(x-0.77+i*0.35,1.159,10.92),0.11,0.14,0.315,PAPER,10)
		box(x-1.67,1.161,10.68,0.97,0.46,0.54,PETROL)
	else:
		box(x+0.26,1.169,10.66,0.57,0.27,0.42,PETROL)
		box(x+0.04,1.42,10.88,1.01,0.66,0.11,0x253947)
		for i in 4:
			box(x-1.82,1.16+i*0.038,10.72,0.58,0.036,0.48,PAPER if i%2 else SUN)

func _tables() -> void:
	for p in [RODS,NET]:
		var w := 1.12 if p==RODS else 1.59
		var d := 0.72 if p==RODS else 0.91
		_xf = Transform3D(Basis(),Vector3(p.x,0,p.y))
		solid(Vector3(p.x,0.47,p.y),Vector3(w*2,0.94,d*2))
		box(-w-0.83,0.011,-d-1.04,w*2+1.66,0.014,d*2+2.08,0xe39c63 if p==RODS else 0x79bfa9)
		for sx in [-1,1]:
			for sz in [-1,1]:
				cbox(Vector3((w-0.16)*sx,0.436,(d-0.14)*sz),Vector3(0.114,0.87,0.114),PETROL)
		box(-w,0.824,-d,2*w,0.12,2*d,BLUE if p==NET else 0x398960)
		box(-w,0.946,-0.012,2*w,0.009,0.024,PAPER)
		for s in [-1,1]:
			box(-w,0.945,s*d-0.022,2*w,0.013,0.036,PAPER)
			box(s*w-0.019,0.945,-d,0.034,0.014,2*d,PAPER)
			if p==NET:
				drum(Vector3(s*1.22,0.963,s*0.33),0.179,0.179,0.048,TOMATO if s==1 else PETROL)
				box(s*1.22-0.044,0.966,s*0.33-0.31,0.088,0.042,0.26,OAK)
			else:
				cbox(Vector3(0,1.014,s*d),Vector3(2*w+0.16,0.355,0.091),OAK)
				cbox(Vector3(s*w,1.027,0),Vector3(0.095,0.395,2*d-0.085),PETROL)
				cbox(Vector3(s*w*0.97,1.063,0),Vector3(0.066,0.216,0.467),0x21242a)
		if p==NET:
			box(-0.019,0.97,-1,0.038,0.21,2,PETROL)
			box(-0.023,1.181,-1.03,0.046,0.031,2.06,PAPER)
		else:
			for i in 6:
				var x := (i-2.5)*0.353
				var col := TOMATO if i%2 else BLUE
				bar(Vector3(x,1.102,-1),Vector3(x,1.102,1),0.038,0.038,0xc9cebf)
				box(x-0.046,1.055,-1.06 if i%2 else 0.82,0.092,0.093,0.24,PETROL)
				for k in (1 if i in [0,5] else 3):
					var z := 0.0 if i in [0,5] else (k-1)*0.401
					box(x-0.057,0.971,z-0.059,0.114,0.213,0.118,col)
					ball(Vector3(x,1.233,z),0.069,PAPER,1,8,5)
		ball(Vector3(0.35,1.012,0.22),0.056,PAPER)
		home()
