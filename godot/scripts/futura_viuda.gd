extends RefCounted
## La Futura Viuda. One actor throughout, including the Tuesday market.
const Outfit = preload("res://scripts/pintas_viuda.gd")
const Oasis = preload("res://scripts/oasis_deportes.gd")
const Parts = preload("res://scripts/parts.gd")
const Wear = preload("res://scripts/jovenes.gd")
const ID := "viuda"
var n
var activity := ""
var scan := 0.0
var sports := false
var panel
var drill
var doubles
var court_index := 0
var paddle: Node3D
var ball: Node3D
var bounce := 0.0
var phones := false
var next_chat := 0.0

func setup(g) -> void:
	n = g._make_npc(ID,Outfit.outfit(false),"adult_f",g.world.plaza.spot(-6.1,50.7))
	n.still = true
	n.walker = false
	n.away = true
	n.visible = false
	n.line_i = 0

func plan(g) -> String:
	var hour: float = g.clock
	if hour>=10 and hour<13:
		if g.weekday==1:
			var fair = g.eventos.get_event("mercao")
			if fair!=null and fair.open() and not fair.recao.keeps_home(ID): return "mercao"
		if g.weekday in [2,5]: return "pelu"
		return "compra" if g.weekday==3 and g.world.mercamona!=null and g.world.mercamona.open_at(g.weekday,hour) else "cafe"
	if hour>=16.5 and hour<20.5: return "padel"
	if g.weekday in [1,3] and hour>=21 and hour<22.5: return "terraza"
	return "barrio"

func goal(g,kind: String) -> Vector2:
	match kind:
		"padel":
			# Public strip just outside the gate on the north side.
			return Oasis.at(63.9,-9.85)
		"pelu":
			var shop = preload("res://scripts/real_salvador.gd")
			var u: Vector2 = shop.P_E.direction_to(shop.P_S)
			return shop.P_E+u*1.6-u.orthogonal()*1.45
		"mercao":
			var spots: Array = g.eventos.get_event("mercao").unique_spots()
			return spots.pick_random() if not spots.is_empty() else Vector2.INF
		"compra":
			return g.world.mercamona.spot(9.4,2.4)
		"cafe","terraza": return g.world.plaza.spot(-6.1,50.7)
	return n.p

func together(t) -> bool:
	var husband = t.men[1]
	return activity=="terraza" and t.activity.get(husband.id)=="espera" and not n.away and not husband.away \
		and n.still and husband.still and n.p.distance_squared_to(husband.p)<12.25

func chat_key(t) -> String:
	if together(t): return "viuda_terraza"
	return "viuda_"+activity if activity in ["padel","pelu","mercao","cafe","compra"] else ID

func offer(g) -> bool:
	if activity!="padel" or not sports or not is_instance_valid(paddle) or not n.still or g.coop or g.indoors \
			or g.in_car or g.recadera.riding or g.police.chasing or g.phone_call!=null:
		return false
	var tracks := g.get_tree().get_nodes_in_group("pistas_padel") as Array
	if tracks.is_empty(): return false
	var track = tracks[court_index%tracks.size()]
	_menu(g,g.phase,track)
	return true

func _menu(g,previous: String,track) -> void:
	var words: Array = Loc.t("padel_dobles")
	var options := [
		[words[1],_teams.bind(g,previous,track)],
		[Loc.t("padel_practica")[1],_open.bind(g,previous,track,0)],
		[Loc.t("jg_charlar"),_leave.bind(g,previous,true)],
		[Loc.t("jg_adios"),_leave.bind(g,previous,false)]]
	if g.hipoteca!=null and n in g.hipoteca.givers(g.side==null and not g.in_mission() and g.comida.faint==null):
		options.insert(0,[Loc.t("hip_resume" if g.stats.has("hip_etapa") else "hip_title"),g.hipoteca.start.bind(previous)])
	g.ask(n,n.shown_name(),words[0],options)

func _leave(g,previous: String,chat: bool) -> void:
	g.phase = previous
	if chat: g._chat(n,{})

func _teams(g,previous: String,track) -> void:
	var words: Array = Loc.t("padel_dobles")
	g.ask(n,n.shown_name(),words[2],[
		[words[3],_open.bind(g,previous,track,1)],
		[words[4]+" · "+Loc.t("voc_maite"),_open.bind(g,previous,track,2)],
		[Loc.t("jg_volver"),_menu.bind(g,previous,track)]])

func _open(g,previous: String,track,mode: int) -> void:
	g.phase = previous
	if not sports or not is_instance_valid(track): return
	if mode==0:
		if drill==null:
			drill = preload("res://scripts/padel_panel.gd").new()
			g.hud.root.add_child(drill)
		panel = drill
	else:
		if doubles==null:
			doubles = preload("res://scripts/padel_dobles.gd").new()
			g.hud.root.add_child(doubles)
		panel = doubles
		doubles.with_viuda = mode==1
	panel.open(g,track)
	court_index += 1

func _change(kit: bool) -> void:
	if sports==kit: return
	sports = kit
	n.hand_at = null
	n.set_look(Outfit.outfit(true) if kit else n.look_data)
	if kit:
		paddle = Outfit.racket()
		n._hr.add_child(paddle)
		ball = Parts.part("ball",0xeafa35,Vector3.ZERO,Vector3.ONE*0.066)
		n.inner.add_child(ball)
		bounce = 0
	else:
		paddle = null
		ball = null

func _practice(dt: float,active: bool) -> void:
	if not sports: return
	ball.visible = active
	if not active:
		paddle.rotation = Vector3(0,0,-0.65)
		n.hand_at = null
		return
	bounce = fposmod(bounce+dt/0.75,1.0)
	var up := 4*bounce*(1-bounce)
	var lift := 0.055*cos(TAU*bounce)
	n.hand_at = Vector3(0.52,0.65+lift,0.32)
	# The flat face points up, with the grip to her right.
	var swing := Basis(Vector3.UP,-0.3)*Basis(Vector3.BACK,-PI/2)*Basis(Vector3.UP,-PI/2+up*0.68)
	paddle.basis = swing.scaled(Vector3.ONE/0.12)
	ball.position = Vector3(0.923,0.805+up*0.90,0.445)

func _mobiles(t,show: bool) -> void:
	if phones==show: return
	phones = show
	for person in [n,t.men[1]]:
		var root = person._hr.get_node_or_null("Videos")
		if not show:
			if root!=null:
				root.queue_free()
				person.hand_at = null
				person.neck.rotation.x = 0
				person.neck.position = Vector3.ZERO
			continue
		root = Node3D.new()
		root.name = "Videos"
		Wear._phone(root,0x8c619c if person==n else 0x30574f)
		Parts.merge_under(root)
		person._hr.add_child(root)
		root.scale = Vector3.ONE/0.12
		root.position = Vector3(-0.034,0.109,0.093)/0.12
		root.rotation = Vector3(0.31,0.44,-0.12)
		person.hand_at = Vector3(0.37,0.66,0.535)
		var d: Vector2 = t.G.world.plaza.spot(-10,51.4)-person.p
		person.h = atan2(d.x,d.y)
		person.sync()
		var pivot := Vector3.UP*1.38
		person.neck.rotation.x = 0.28
		person.neck.position = pivot-person.neck.basis*pivot

func _stop(t) -> void:
	_mobiles(t,false)
	_change(false)
	if activity=="cafe":
		var cup = n._hr.get_node_or_null("CafeViuda")
		if cup!=null: cup.queue_free()
	activity = ""

func _outing(t) -> void:
	var g = t.G
	var p = g.paseos
	var h = p.horarios
	if not p.out(n):
		_stop(t)
		h.clear(ID)
		if not n.away or not p.take(n,g.world.plaza.spot(-6.1,50.7),false) or not p.out(n): return
	var kind := plan(g)
	if kind==activity and (kind=="barrio" or n.still): return
	_stop(t)
	if kind=="barrio":
		h.cancel(n)
		if not p.stroll(n,n.p,p.SHOP_R): n.still = false
		activity = kind
		return
	var key := "viuda_"+kind
	var dest: Vector2 = h.destination(n,key,func(_key): return goal(g,kind))
	if not dest.is_finite(): return
	var until := 20.5 if kind=="padel" else (22.5 if kind=="terraza" else 13.0)
	var move: int = h.trip(n,key,dest,until,true)
	if move==h.WAIT: return
	p.settle(n)
	if move==h.PLACE: p._put(n,dest)
	activity = kind
	n.still = true
	n.home = dest
	var face: Vector2 = g.world.plaza.spot(-10,51.4)-dest
	if kind=="padel":
		_change(true)
		face = Oasis.U.orthogonal()
	elif kind=="pelu":
		face = preload("res://scripts/real_salvador.gd").P_E-dest
	elif kind=="cafe":
		var cup = preload("res://scripts/trasgo_servicio.gd").cups(true)
		cup.name = "CafeViuda"
		cup.scale = Vector3.ONE/0.12
		cup.position = Vector3(-0.035,-0.06,0.19)/0.12
		n._hr.add_child(cup)
	elif kind=="mercao" or kind=="compra":
		face = Vector2(sin(n.h),cos(n.h))
	n.h = atan2(face.x,face.y)
	n.sync()

func tick(t,dt: float) -> void:
	var g = t.G
	var p = g.paseos
	if sports and not is_instance_valid(paddle):
		sports = false
		activity = ""
		ball = null
	if sports:
		_practice(dt,n.visible and n.still and not n.away and n.state=="idle" and not p._in_dialogue(n) and not n.phone and not g.indoors)
	scan -= dt
	if scan>0: return
	scan = p.EVERY
	if not p.on or not p.hours() or g.phase not in ["play","free"] or g.cine_lock or t._reserved(n):
		_mobiles(t,false)
		if n.away or g.eventos.keeper_at(ID):
			_stop(t)
			p.horarios.clear(ID)
		return
	_outing(t)
	var husband = t.men[1]
	var both: bool = together(t) and not t._reserved(husband) and not husband.phone and not n.phone
	var share: bool = both and fposmod(g.time,28.0)<11
	_mobiles(t,share)
	if both and not share and g.time>=next_chat and not g.indoors and n.p.distance_to(g.player.p)<13 \
			and p._free_for_corro(ID,n) and p._free_for_corro(husband.id,husband) and p._street_free(n) and p._street_free(husband):
		p.start_corrillo(husband,n)
		next_chat = g.time+45
