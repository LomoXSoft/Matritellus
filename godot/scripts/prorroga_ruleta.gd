extends Control
## Single-zero European wheel. The stake is one game euro. Pay once,
## on reveal, whether the player waits or skips the animation.
const WHEEL := [0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26]
const BETS := ["pr_red","pr_black","pr_even","pr_odd","pr_zero"]
const DURATION := 3.12
const GOLD := Color("ffce72")
const STEP := TAU/37
var games
var G
var before: String
var token := 0
var selection := -1
var pocket := -1
var elapsed := 0.0
var spinning := false

func setup(room_games) -> void:
	games = room_games
	G = games.G
	G.hud.root.add_child(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 40
	get_viewport().size_changed.connect(_fit)
	_fit()
	reset()

func _fit() -> void:
	var size_px := get_viewport_rect().size
	scale = Vector2.ONE*minf(size_px.x/790.0,size_px.y/946.0)
	position = Vector2(size_px.x*0.5,size_px.y*0.298)

static func payout(bet: int,index: int) -> int:
	if index==0:
		return 36 if bet==4 else 0
	if bet==4:
		return 0
	if bet<2:
		return 2 if index%2!=bet else 0
	return 2 if WHEEL[index]%2==bet-2 else 0

func view() -> Array:
	return [games.to_global(Vector3(2.98,3.54,4.78)),games.to_global(Vector3(3.12,1,7.1))]

func begin() -> void:
	before = G.phase
	selection = -1
	pocket = -1
	var options := []
	if G.money>0:
		for i in BETS.size():
			options.append([Loc.t(BETS[i]),_answer.bind(i,token)])
	options.append([Loc.t("pr_exit"),_answer.bind(-1,token)])
	_ask(Loc.t("pr_rules")%G.money if G.money>0 else Loc.t("maq_broke"),options)

func _ask(line: String,options: Array) -> void:
	G.ask(null,Loc.t("pr_wheel"),line,options)
	G._ask["cabinet"] = self

func _answer(action: int,id: int) -> void:
	if id!=token:
		return
	token += 1
	G.phase = before
	if action==-1 or G.inside_of!=games.host:
		reset()
		return
	if action==-2 and spinning:
		spinning = false
		elapsed = DURATION
		var amount := payout(selection,pocket)
		G.money += amount
		G._refresh_counts()
		var result := "0" if pocket==0 else "%d · %s"%[WHEEL[pocket],Loc.t(BETS[1-pocket%2])]
		var again := _answer.bind(-3,token) if games.host.open and G.money>0 else Callable()
		_ask(Loc.t("pr_result")%[result,amount,G.money],[[Loc.t("pr_next"),again],[Loc.t("pr_exit"),_answer.bind(-1,token)]])
		queue_redraw()
		return
	if not games.at_wheel() or G.money<1:
		reset()
		return
	if action==-3:
		reset()
		begin()
		return
	G.money -= 1
	G._refresh_counts()
	selection = action
	pocket = randi_range(0,WHEEL.size()-1)
	elapsed = 0.0
	spinning = true
	show()
	set_process(true)
	_ask(Loc.t("pr_spinning")%Loc.t(BETS[selection]),[[Loc.t("pr_reveal"),_answer.bind(-2,token)]])
	queue_redraw()

func reset() -> void:
	token += 1
	spinning = false
	set_process(false)
	hide()

func _process(dt: float) -> void:
	if G._ask==null or G._ask.get("cabinet")!=self or G.inside_of!=games.host:
		reset()
		return
	if not spinning or G.paused or G.menu.visible:
		return
	elapsed += dt
	queue_redraw()
	if elapsed>=DURATION:
		G._ask_pick(0)

func _draw() -> void:
	if pocket<0:
		return
	var t := minf(1,elapsed/DURATION)
	var rot := -PI/2-STEP*pocket-TAU*1.63*pow(1-t,2)
	draw_circle(Vector2(0,6),185,Color("141225aa"))
	draw_circle(Vector2.ZERO,184,GOLD)
	draw_circle(Vector2.ZERO,180,Color("45232a"))
	draw_circle(Vector2.ZERO,169,GOLD)
	var f := get_theme_default_font()
	for i in WHEEL.size():
		var a := rot+i*STEP
		var color := Color("088a60") if i==0 else (Color("ce363b") if i%2 else Color("171b27"))
		draw_set_transform(Vector2.ZERO,a+PI/2)
		draw_colored_polygon(PackedVector2Array([Vector2(-13.6,-166),Vector2(13.6,-166),Vector2(9.7,-121),Vector2(-9.7,-121)]),color)
		draw_string(f,Vector2(-16,-141),str(WHEEL[i]),HORIZONTAL_ALIGNMENT_CENTER,32,16,Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2.ZERO,119,Color("62292a"))
	draw_circle(Vector2.ZERO,93,GOLD)
	draw_circle(Vector2.ZERO,88,Color("112f30"))
	var ball := Vector2.from_angle(-PI/2+TAU*3.2*pow(1-t,2.1))*(173-46*smoothstep(0.54,0.96,t))
	draw_circle(ball+Vector2(1,3),8,Color("241725"))
	draw_circle(ball,7,Color.WHITE)
	draw_string(f,Vector2(-85,-37),"EL PELOTAZO",HORIZONTAL_ALIGNMENT_CENTER,170,15,GOLD)
	draw_string(f,Vector2(-85,20),"1 €" if spinning else str(WHEEL[pocket]),HORIZONTAL_ALIGNMENT_CENTER,170,48,Color.WHITE)
	draw_string(f,Vector2(-85,52),str(Loc.t(BETS[selection])).to_upper(),HORIZONTAL_ALIGNMENT_CENTER,170,18,GOLD)
