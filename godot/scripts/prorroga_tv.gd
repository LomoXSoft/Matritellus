extends Control
## Television presentation of the stadium highlights. The player and all
## collision decks stay in the pub. No second viewport or background match.
const Bets = preload("res://scripts/apuestas.gd")
const CHANNEL := "PELOTAZO TV"
const DARK := Color("102035")
const MINT := Color("6cf6cb")
const RED := Color("f34449")
var G
var room
var book
var film
var phase: String
var previous := {}
var token := 0
var board := ""

func setup(host) -> void:
	room = host
	G = host.G
	book = G.apuestas
	film = book.futbol
	G.hud.play_ui.add_child(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	set_process(false)

func near() -> bool:
	var q: Vector2 = G.player.p-room.origin
	return q.x< -5.89 and absf(q.y-room.D/2)<1.86 and G.inside_of==room and room.open and G.sitting.is_empty()

func view() -> Array:
	return [room.to_global(Vector3(-4.18,3.17,5.07)),room.to_global(Vector3(-7.52,2.07,6.91))]

func _data() -> Dictionary:
	if not G.stats.get("pelotazo_tv") is Dictionary:
		G.stats["pelotazo_tv"] = {"rival":book.first_rival}
	return G.stats.pelotazo_tv

func _odds(d: Dictionary) -> Dictionary:
	return Bets.odds_for(book.home_pop,book.pop_of(d.rival),int(d.get("n",0))==0)

func _ready_to_play(d: Dictionary) -> bool:
	return near() and not book.playing and not film.on and film.campo!=null and not d.has("bet") and (G.coop or book.now_h()>=float(d.get("next",-1)))

func _menu(text: String,opts: Array) -> void:
	opts.append([Loc.t("pr_tv_off"),_leave.bind(token)])
	G.ask(null,CHANNEL,text,opts)
	G._ask["cabinet"] = self

func _leave(id: int) -> void:
	if id==token:
		token += 1
		G.phase = phase

func begin() -> void:
	token += 1
	phase = G.phase
	var d := _data()
	var wait := ceili(float(d.get("next",-1))-book.now_h())
	if not _ready_to_play(d):
		_menu(Loc.t("pr_tv_next")%[d.rival,wait] if wait>0 else Loc.t("pr_tv_out"),[])
		return
	if G.money<=0:
		_menu(Loc.t("maq_broke"),[])
		return
	var o := _odds(d)
	_menu(Loc.t("pr_tv_fixture")%[d.rival,Bets.eur(G.money)],[
		["Madridejos  ·  "+book.xs(o.x0),_amount.bind(0,token)],
		[d.rival+"  ·  "+book.xs(o.x1),_amount.bind(1,token)]])

func _amount(team: int,id: int) -> void:
	if id!=token:
		return
	_leave(id)
	var d := _data()
	if not _ready_to_play(d):
		return
	var opts := []
	for a in Bets.AMOUNTS:
		if a<=mini(Bets.MAX_BET,G.money):
			opts.append([Bets.eur(a),_bet.bind(team,a,token)])
	if G.money>0 and G.money<Bets.MAX_BET and G.money not in Bets.AMOUNTS:
		opts.append([Loc.t("cuartos_todo")%Bets.eur(G.money),_bet.bind(team,G.money,token)])
	_menu(Loc.t("cuartos_cuanto")%["Madridejos" if team==0 else d.rival,Bets.eur(G.money)],opts)

func _bet(team: int,amount: int,id: int) -> void:
	if id!=token:
		return
	_leave(id)
	var d := _data()
	if not _ready_to_play(d):
		return
	var slip: Dictionary = book.book_match(d,d.rival,_odds(d),team,amount)
	if slip.is_empty():
		return
	previous = {"eye":G.cam_pos,"look":G.cam_look,"yaw":G.cam_yaw,"shown":film.campo.visible,"tally":G.hud.tally.visible}
	book.broadcast = self
	G.escenas.hold()
	G.escenas.fade(1.0,0.42,_start.bind(slip))

func _start(slip: Dictionary) -> void:
	if book.broadcast!=self or not is_same(_data().get("bet"),slip):
		return
	G.hud.tally.hide()
	film.campo.visible = true
	film._build()
	film.play_film(slip.rival,slip.goals,_finish.bind(slip))
	film._board.hide()
	board = ""
	show()
	set_process(true)

func _finish(slip: Dictionary) -> void:
	if book.broadcast!=self:
		return
	var pay: int = book.settle_match(_data(),slip)
	G._refresh_counts()
	G.escenas.end()
	stop()
	G.escenas.fade(0.0,0.43)
	G.hud.toast(Loc.t("pr_tv_final")%[slip.goals[0],slip.goals[1],slip.rival,Bets.eur(pay)],6.0)

func stop() -> void:
	token += 1
	hide()
	set_process(false)
	if book.broadcast!=self:
		return
	book.broadcast = null
	book.playing = false
	G.hud.tally.visible = previous.tally
	film.campo.visible = previous.shown
	if film.on:
		film.clear()
	if G.inside_of==room:
		G.cam_pos = previous.eye
		G.cam_look = previous.look
		G.cam_yaw = previous.yaw
		G.cam.position = G.cam_pos
		G.cam.look_at(G.cam_look)
	previous.clear()

func _process(_dt: float) -> void:
	if not film.film:
		return
	film._board.hide()
	var label: String = film._board_lbl.text
	if label!=board:
		board = label
		queue_redraw()

func _label(words: String,at: Vector2,w: float,px: int,ink: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var width := font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var scale_x := minf(1.0,w/maxf(1.0,width))
	draw_set_transform(at,0,Vector2(scale_x,1))
	draw_string(font,Vector2(0,px*0.36),words,HORIZONTAL_ALIGNMENT_CENTER,w/scale_x,px,ink)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not film.film:
		return
	# Light scanlines and a cool tint only while broadcasting.
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.13,0.38,0.56,0.063))
	for y in range(0,int(size.y),4):
		draw_line(Vector2(0,y),Vector2(size.x,y),Color(0.05,0.07,0.11,0.076),1)
	var k := minf(size.x/1280.0,size.y/720.0)
	var left := Vector2(size.x*0.044, maxf(54.0,64*k))
	var right := Vector2(size.x-left.x-206*k,left.y)
	var rival: String = film.rival.to_upper()
	var w := clampf(50+13*rival.length(),129,372)
	for part in [[0,79,MINT],[79,166,DARK],[245,90,Color.WHITE],[335,w,DARK]]:
		draw_rect(Rect2(left+Vector2(part[0],0)*k,Vector2(part[1],43)*k),part[2])
	var text_size := maxi(11,roundi(21*k))
	_label(Loc.t("futbol_final") if film.minute==90 else "%02d′"%film.minute,left+Vector2(7,21)*k,65*k,text_size,DARK)
	_label("MADRIDEJOS",left+Vector2(88,21)*k,148*k,text_size,Color.WHITE)
	_label("%d – %d"%film.score,left+Vector2(252,21)*k,76*k,text_size,DARK)
	_label(rival,left+Vector2(347,21)*k,(w-24)*k,text_size,Color.WHITE)
	draw_rect(Rect2(right,Vector2(206,43)*k),DARK)
	draw_rect(Rect2(right+Vector2(151,0)*k,Vector2(55,43)*k),RED)
	_label("PELOTAZO",right+Vector2(11,21)*k,129*k,text_size,Color.WHITE)
	_label("TV",right+Vector2(157,21)*k,43*k,text_size,Color.WHITE)
	draw_rect(Rect2(right+Vector2(76,43)*k,Vector2(130,27)*k),MINT)
	draw_circle(right+Vector2(92,56.5)*k,4.7*k,RED)
	_label(Loc.t("pr_tv_live"),right+Vector2(102,56)*k,97*k,roundi(16*k),DARK)
