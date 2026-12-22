extends "res://scripts/parcela.gd"
## A pair of cabinets, by default against the local -X wall, facing +X.
## The host owns the static bodies, so closing the room releases them too.
const NAMES := ["La Vendimia","Oro Líquido","Siete Leguas","El Último Bus"]
const PAINT := [0x852456,0x166353,0x172b6a,0xb6252a]
const NEON := [0xffafde,0xffdc62,0x60edff,0xffd379]
const DARK := 0x171a29
const GOLD := 0xf6b640
const STEEL := 0xc3c7c7
const WHITE := 0xfff2d6
const INK := 0x253447
const SYMBOLS := ["7","BAR","★","♦","♥","♣","♠"]
const COLORS := [0xdc3147,0x272339,0xcd8313,0x137668,0x902954,0x278037,0x3849a5]
const PERIOD := [0.29,0.245,0.211,0.265]
const BONUS := [4,2,0,0]
const OFFSET := 1.15
const COST := 1
const TRIPLE := [5,5,6,5]
const SPECIAL := [10,15,20,12]
const LINES := [[0,1,2],[3,4,5],[6,7,8],[0,4,8],[6,4,2]]
const LINE_COUNT := [1,3,5,2]
const FLIP_TIME := 1.52
var won_lines: Array = []
var prize := 0
var pick := -1
var side := -1
var flight := 0.0
var flipping := false
var host
var G
var with_tobacco := true
var model: int
var values := [0,2,4]
var faces: Array[Label3D] = []
var fixed := -1
var timer := 0.0
var serial := 0
var previous := ""
var panel: Control
var panel_script: Script = preload("res://scripts/rodillos.gd")
var record_key: String

func build(room,kind: int,where: Vector2,angle := PI/2) -> void:
	host = room
	W = room.W
	G = W.get_parent()
	model = kind
	record_key = "premio_rodillos_"+str(kind)
	if kind==3:
		values = [0,1,2,3,4,0]
	elif kind>0:
		values = [0,2,4,1,kind,3,2,0,1]
	name = "MaquinasBar"
	room.add_child(self)
	transform = Transform3D(Basis(Vector3.UP,angle),Vector3(where.x,0,where.y))
	for x in ([0.0,OFFSET] if with_tobacco else [0.0]):
		room.solid(transform*Vector3(x,1.04,0.416),Vector3(1.024,2.08,0.854),angle)
	for key in ["lit","rim"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Parts.col(NEON[model] if key=="rim" else WHITE)
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 0.72
		_mats[key] = m
	_slots()
	if with_tobacco:
		_xf.origin.x = OFFSET
		_tobacco()
	home()
	_commit()
	for m in get_children():
		if m is VisualInstance3D:
			m.layers = 1<<10
	set_process(false)

func _letters(s: String,x: float,y: float,z: float,color: int,px: float) -> Label3D:
	var text := _sign(s,Vector3(x,y,z),64,color,px)
	text.shaded = false
	return text

func _slots() -> void:
	var paint: int = PAINT[model]
	box(-0.49,0.021,0,0.98,1.963,0.608,DARK)
	box(-0.474,0.09,0.609,0.948,0.632,0.174,paint)
	box(-0.437,0.134,0.79,0.874,0.52,0.027,DARK)
	box(-0.319,0.229,0.822,0.638,0.131,0.031,STEEL)
	box(-0.27,0.272,0.856,0.54,0.074,0.022,DARK)
	_letters("1 €  /  TIRADA",0,0.503,0.844,NEON[model],0.00123)
	box(-0.515,0.748,0.457,1.03,0.134,0.479,paint)
	box(-0.49,0.884,0.58,0.98,0.027,0.354,GOLD)
	for i in 5:
		drum(Vector3(-0.374+i*0.185,0.918,0.805),0.065,0.057,0.051,["lit",0xec3340,"rim",0x34ad77,"lit"][i],10)
	box(-0.462,0.97,0.616,0.924,0.494,0.047,paint)
	for i in values.size():
		var x := (i%3-1)*0.283
		var y := 1.207 if model==0 else 1.359-floori(i/3.0)*0.151
		var height := 0.321 if model==0 else 0.138
		box(x-0.131,y-height/2,0.667,0.262,height,0.031,"lit")
		faces.append(_letters("",x,y,0.721,DARK,0.0025))
	_set_faces()
	for side in [-1,1]:
		var x: float = side*0.48
		box(x-0.029,0.954,0.602,0.058,1.035,0.091,"rim")
		for j in 6:
			ball(Vector3(side*0.438,1.522+0.089*j,0.708),0.027,"lit" if j%2 else GOLD,1,7,4)
	box(-0.428,1.502,0.618,0.856,0.462,0.053,paint)
	match model:
		0:
			slab(oval(0,1.984,0.421,0.309,20),0.685,0.08,paint)
			for i in 3:
				for j in 3-i:
					ball(Vector3((j-1+i*0.5)*0.113,2.13-i*0.091,0.716),0.067,0xbd6ae2 if j%2 else 0x833db9,1,9,6)
			slab(oval(0.117,2.213,0.108,0.044,10),0.738,0.032,0x86cd54)
		1:
			for i in 3:
				box(-0.431+i*0.077,1.961+i*0.093,0.068,0.862-i*0.154,0.088,0.616,GOLD if i%2==0 else paint)
			slab(oval(0,2.078,0.179,0.177),0.707,0.019,GOLD)
			slab(oval(0,2.078,0.148,0.146),0.732,0.021,paint)
			_letters("★",0,2.082,0.751,0xffda49,0.00368)
		2:
			for i in 3:
				var x := (i-1)*0.251
				var y := 2.035 if i!=1 else 2.142
				slab(oval(x,y,0.155,0.17),0.691+i*0.013,0.06,"rim")
				_letters("7",x,y,0.742,0xe52e4e,0.00398)
	_letters(NAMES[model].to_upper(),0,1.751,0.719,WHITE,0.0014)
	_letters("•  •  •",0,1.595,0.724,NEON[model],0.00152)

func _tobacco() -> void:
	box(-0.468,0.016,0.01,0.936,1.904,0.632,INK)
	box(-0.436,0.066,0.647,0.872,1.81,0.042,0x9ca5a6)
	box(-0.411,1.556,0.691,0.822,0.276,0.027,0x992d35)
	_letters("TABACO",0,1.697,0.744,WHITE,0.00264)
	box(-0.401,0.711,0.696,0.802,0.793,0.034,DARK)
	for row in 3:
		for col in 5:
			var x := -0.309+col*0.154
			var y := 0.767+row*0.251
			box(x-0.056,y+0.048,0.736,0.112,0.156,0.039,WHITE)
			box(x-0.054,y+0.131,0.777,0.108,0.071,0.016,[0x982e37,0x31548b,0xcb964a,0x4a806f][(row+col)%4])
			box(x-0.045,y,0.752,0.09,0.027,0.056,"lit")
	box(-0.361,0.264,0.695,0.722,0.211,0.063,DARK)
	box(-0.312,0.289,0.764,0.624,0.072,0.047,STEEL)
	box(0.166,0.515,0.697,0.221,0.142,0.053,INK)
	_letters(str(G.mostrador.GOODS.cajetilla.price)+" €",0.276,0.58,0.773,0x98ffad,0.00142)
	_letters("18+",-0.24,0.583,0.725,0x902638,0.00183)

func near() -> int:
	if not host.open or G.inside_of!=host or not G.sitting.is_empty() or G.in_car!=null:
		return -1
	var point := to_local(Vector3(G.player.p.x,global_position.y,G.player.p.y))
	var q := Vector2(point.x,point.z)
	if q.y<0.76 or q.y>2.05 or q.x< -0.64 or q.x>OFFSET+0.64:
		return -1
	if not with_tobacco:
		return 0 if q.x<=0.64 else -1
	return 0 if q.x<OFFSET/2 else 1

func prompt() -> String:
	match near():
		0: return Loc.t("maq_play")%NAMES[model]
		1: return Loc.t("maq_tobacco")
	return ""

func interact() -> bool:
	var id := near()
	if id<0 or G.phase not in ["free","play"] or G.dlg!=null or G._ask!=null:
		return false
	previous = G.phase
	if id==1:
		var ready: bool = G.estanquera!=null and G.estanquera.stocked()
		var price: int = G.mostrador.GOODS.cajetilla.price
		var line: String = Loc.t("maq_pack")%[price,G.money] if ready else Loc.t("maq_empty")
		var buy := _answer.bind("buy",serial) if ready and G.money>=price else Callable()
		G.ask(null,Loc.t("venta_n_tabaco"),line,[[Loc.t("maq_buy")%price,buy],[Loc.t("tr_back"),_answer.bind("end",serial)]])
		G._ask["cabinet"] = self
	else:
		var rules: String = Loc.t(["maq_easy","maq_medium","maq_hard","maq_bus"][model])%G.money
		_replay(rules if G.money>=COST else Loc.t("maq_broke"),true)
	return true

func _ask(line: String,options: Array) -> void:
	G.ask(null,NAMES[model],line,options)
	G._ask["cabinet"] = self

func _option(label: String,action: String) -> Array:
	return [Loc.t(label),_answer.bind(action,serial)]

func _replay(line: String,first := false) -> void:
	var play := _option("maq_start" if first else "maq_again","start")
	if G.money<COST or not host.open:
		play[1] = Callable()
	_ask(line,[play,_option("maq_leave","end")])

func view() -> Array:
	var tobacco := near()==1
	var x := OFFSET if tobacco else 0.0
	var eye := Vector3(x+(-1.81 if tobacco else 1.81),2.18,2.52)
	return [to_global(eye),to_global(Vector3(x,1.23,0.64))]

func _cash(amount: int) -> void:
	G.money += amount
	G._refresh_counts()

func _answer(action: String,token: int) -> void:
	if token!=serial:
		return
	serial += 1
	G.phase = previous
	# Once paid, finish the hand even if closing time falls during the spin.
	if action=="end" or G.inside_of!=host:
		reset()
		return
	match action:
		"buy":
			var price: int = G.mostrador.GOODS.cajetilla.price
			if near()==1 and G.estanquera.stocked() and G.money>=price:
				_cash(-price)
				G.inventario.add_item("cajetilla")
				G.hud.toast(Loc.t("maq_bought"),2.6)
			reset()
		"start":
			if near()!=0 or G.money<COST:
				reset()
				return
			_cash(-COST)
			fixed = 0
			timer = 0.0
			prize = 0
			won_lines.clear()
			pick = -1
			side = -1
			flight = 0.0
			for i in values.size():
				values[i] = _symbol()
			_set_faces()
			_show_panel()
			set_process(true)
			_next_column()
		"stop","finish":
			fixed = 3 if action=="finish" else fixed+1
			panel.queue_redraw()
			if fixed<3:
				_next_column()
			else:
				_finish_spin()
		"take":
			_receipt()
		"risk":
			_ask(Loc.t("maq_guess")%[2*prize,prize],[_option("maq_heads","heads"),_option("maq_tails","tails"),[Loc.t("maq_take")%prize,_answer.bind("take",serial)]])
		"heads","tails":
			if model!=2 or prize<=0 or G.money<prize or pick!=-1:
				_receipt()
				return
			pick = 0 if action=="heads" else 1
			# The original payout is already in the wallet. Stake only that payout.
			_cash(-prize)
			side = randi_range(0,1)
			flipping = true
			_ask(Loc.t("maq_flip")%_side_name(pick),[_option("maq_skip","reveal")])
			panel.queue_redraw()
		"reveal":
			if not flipping:
				return
			flipping = false
			flight = FLIP_TIME
			if side==pick:
				prize *= 2
				_award()
				_replay(Loc.t("maq_won")%[_side_name(side),prize,G.money])
			else:
				_replay(Loc.t("maq_lost")%[_side_name(side),prize,G.money])
				prize = 0
			panel.queue_redraw()

func _side_name(index: int) -> String:
	return Loc.t("maq_heads" if index==0 else "maq_tails")

func _next_column() -> void:
	var line: String = Loc.t("maq_reel")%[fixed+1,SYMBOLS[BONUS[model]],G.money]
	var opts := [_option("maq_stop","stop")]
	if fixed<2:
		opts.append(_option("maq_finish","finish"))
	_ask(line,opts)

func _finish_spin() -> void:
	prize = payout(values,model,won_lines)
	if prize>0:
		_award()
		if model==2:
			_ask(Loc.t("maq_risk")%[prize,2*prize],[[Loc.t("maq_take")%prize,_answer.bind("take",serial)],_option("maq_double","risk")])
			return
	_receipt()

func _award() -> void:
	_cash(prize)
	if not G.chavisca and not G.coop:
		G.stats[record_key] = maxi(prize,int(G.stats.get(record_key,0)))

func _receipt() -> void:
	if prize>0:
		var best := maxi(prize,int(G.stats.get(record_key,0)))
		_replay(Loc.t("maq_result")%[prize,G.money,best])
	else:
		_replay(Loc.t("maq_loss")%G.money)

## Row-major. Only the easy cabinet refunds a pair. A special triple
## replaces a normal triple, and each winning payline is counted once.
static func payout(v: Array,kind: int,hits: Array) -> int:
	hits.clear()
	var total := 0
	for k in LINE_COUNT[kind]:
		var line: Array = LINES[k]
		var a: int = v[line[0]]
		var b: int = v[line[1]]
		var c: int = v[line[2]]
		if a==b and b==c:
			total += SPECIAL[kind] if a==BONUS[kind] else TRIPLE[kind]
			hits.append(k)
		elif kind==0 and (a==b or a==c or b==c):
			total = COST
			hits.append(k)
	return total

func _symbol() -> int:
	return randi_range(0,6 if model>=2 else 4)

func _set_faces() -> void:
	for i in values.size():
		faces[i].text = SYMBOLS[values[i]]
		faces[i].pixel_size = (0.00153 if values[i]==1 else 0.00316) if model==0 else (0.00118 if values[i]==1 else 0.00181)
		faces[i].modulate = Parts.col(COLORS[values[i]])

func _process(dt: float) -> void:
	if G.inside_of!=host or G._ask==null or G._ask.get("cabinet")!=self:
		reset()
		return
	if G.paused or G.menu.visible:
		return
	if flipping:
		flight += dt
		panel.queue_redraw()
		if flight>=FLIP_TIME:
			G._ask_pick(0)
		return
	if fixed>=3:
		return
	timer += dt
	if timer>=PERIOD[model]:
		timer = fmod(timer,PERIOD[model])
		for col in range(fixed,3):
			for row in range(values.size()/3-1,0,-1):
				values[row*3+col] = values[(row-1)*3+col]
			values[col] = _symbol()
		_set_faces()
		panel.queue_redraw()

func _show_panel() -> void:
	if not is_instance_valid(panel):
		panel = panel_script.new()
		panel.machine = self
		G.hud.root.add_child(panel)
	panel.z_index = 40
	panel.visible = true
	panel.queue_redraw()

func reset() -> void:
	serial += 1
	fixed = -1
	flipping = false
	pick = -1
	side = -1
	prize = 0
	won_lines.clear()
	set_process(false)
	if is_instance_valid(panel):
		panel.queue_free()
		panel = null

func _exit_tree() -> void:
	reset()
