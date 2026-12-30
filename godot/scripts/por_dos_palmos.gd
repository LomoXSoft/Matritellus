extends RefCounted
## Only the leads survive a visit. Release the rope, papers and camera between stops.
const P := preload("res://scripts/palmos.gd")
const Cord := preload("res://scripts/cordel.gd")
const Papers := preload("res://scripts/papeles_palmos.gd")
# Stand clear of the low boughs, with the trunk still between the two hats.
const TREE_ROW := P.TREE-3.0
var G
var before := "free"
var cord: Cord
var papers: Papers
var homes := {}
var inspection := false
var was_visible := true
var prior_fov := 0.0
var reminder := false
var stone: Node3D
var thread: MeshInstance3D
var moving: Tween

func _init(game):
	G = game
	if MapData.town=="":
		var marker := preload("res://scripts/fincas_palmos.gd").new()
		G.add_child(marker)
		marker.build_marker(G.world)
		stone = marker
		restore()

func done() -> bool:
	return G.stats.get("palmos_fin",false)

func active() -> bool:
	return G.side!=null and G.side.get("id")=="palmos"

func available() -> bool:
	return not G.coop and not G.chavisca and MapData.town=="" and G.registro().ok("stat:curro")

func _together(radius := 6.0) -> bool:
	for id in P.LOOKS:
		var n = G.named.get(id)
		if n==null or n.away or n.walker or n.state in ["down","fly"] or G.eventos.keeper_at(id): return false
		if n.p.distance_to(P.point(0,P.STONE))>radius: return false
	return true

func givers(free_hands: bool) -> Array:
	if not free_hands or done() or not available() or G.stats.get("palmos_paso") in ["medida","cuentas","aceituna"]: return []
	# One map pin for both plots. Either farmer can hand over the reel.
	return [G.named.rufino] if _together() else []

func objective() -> String:
	if done(): return Loc.t("log_done")
	if active() and Cord.Z.has(G.side.stage):
		if G.side.stage=="oliva" and not cord.carrying: return Loc.t("palmos_recoger")
		return Loc.t("palmos_obj_"+G.side.stage)
	if active() and G.side.stage in ["pozo","placa"]: return Loc.t("palmos_ir_pozo")
	match G.stats.get("palmos_paso"):
		"medida": return Loc.t("palmos_pista")
		"plano","pozo": return Loc.t("palmos_volver")
		"cuentas": return Loc.t("palmos_linde")
		"aceituna": return Loc.t("palmos_al_arbol")
	return Loc.t("palmos_ir")

func offer(n) -> bool:
	if n.id not in P.LOOKS or G.phase not in ["free","play"] or G.in_car!=null: return false
	if active():
		G.say(n.shown_name(),objective(),n.voice,null,n)
		return true
	if givers(G.side==null and not G.in_mission() and G.comida.faint==null).is_empty(): return false
	before = G.phase
	var plan: bool = G.stats.get("palmos_paso") in ["plano","pozo"]
	var action := "palmos_retomar" if G.stats.has("palmos_paso") else "palmos_titulo"
	G.ask(n,n.shown_name(),Loc.t("palmos_pregunta" if plan else "palmos_voz_"+n.id),[
		[Loc.t("palmos_traigo" if plan else action),_start],
		[Loc.t("jg_charlar"),_chat.bind(n)],
		[Loc.t("jg_adios"),_back]])
	return true

func _back() -> void:
	G.phase = before

func _chat(n) -> void:
	_back()
	G._chat(n,{})

func _start() -> void:
	_back()
	if givers(G.side==null and not G.in_mission()).is_empty(): return
	_reserve("inicio")
	if G.stats.get("palmos_paso")=="plano":
		_lines("cartera",_walk_to_well)
	elif G.stats.get("palmos_paso")=="pozo":
		_walk_to_well()
	elif G.stats.has("palmos_paso"):
		_prepare()
	else:
		G.hud.show_card(Loc.t("palmos_titulo"),Loc.t("palmos_camino"))
		_lines("intro",_prepare)

func _reserve(stage: String) -> void:
	G.side = {"id":"palmos","stage":stage,"who":"rufino"}
	G.marcas.sync_hours()
	for id in P.LOOKS:
		var n = G.named[id]
		G.paseos.interrupt(n)
		G.paseos.untether(n)
		n.tick_bark(30.0)
		homes[id] = n.home

func _lines(key: String,done: Callable,i := 0) -> void:
	if not active(): return
	var lines: Array = Loc.t("palmos_"+key)
	if i>=lines.size():
		done.call()
		return
	var n = G.named[lines[i][0]]
	G.phase = "talking"
	G.talk_npc = n
	G.say(n.shown_name(),lines[i][1],n.voice,_lines.bind(key,done,i+1),n)

func _prepare() -> void:
	if not active(): return
	# Make room for the second gauge while the player walks up the field.
	G.named.gumersindo.home = P.point(-1.04,P.STONE+2.55)
	cord = Cord.new()
	G.add_child(cord)
	cord.build()
	# Rejoin a line already tied at the back by picking it up at the olive.
	var tied: bool = G.stats.get("palmos_paso")=="camino"
	_step("oliva" if tied else "fondo",tied)

func _step(stage: String, pick_up := false) -> void:
	_back()
	G.talk_npc = null
	G.side.stage = stage
	reminder = false
	cord.step(stage,pick_up)
	cord.carry(G.player)
	show()
	if not pick_up and G.stats.get("palmos_paso")!=stage:
		G.stats.palmos_paso = stage
		G._save(G.save_si)

func _pump() -> Vector2:
	return P.point(0,P.WELL-1.6)

func show() -> void:
	if Cord.Z.has(G.side.stage):
		G.hud.set_objective(G._tag(),objective())
		G.set_target(Cord.point(G.side.stage),false)
	elif G.side.stage=="pozo":
		G.hud.set_objective(G._tag(),objective())
		G.set_target(_pump(),false)
	elif G.side.stage=="aceituna":
		G.hud.set_objective(G._tag(),objective())
		G.set_target(_tree(),false)

func here() -> bool:
	if G.phase not in ["play","free"] or G.in_car!=null or G.recadera.riding!=null or G.indoors or G.phone_call!=null: return false
	if not active():
		var stop = stop_at()
		if stop==null or G.player.p.distance_to(stop)>=1.85: return false
		return G.stats.palmos_paso=="medida" or _together(P.TREE)
	if G.side.stage=="aceituna": return G.player.p.distance_to(_tree())<1.85
	if G.side.stage=="pozo": return G.player.p.distance_to(_pump())<1.8
	return Cord.Z.has(G.side.stage) and G.player.p.distance_to(Cord.point(G.side.stage))<1.85

func prompt() -> String:
	match G.stats.get("palmos_paso"):
		"medida": return Loc.t("palmos_timbre")
		"cuentas": return Loc.t("palmos_mover")
		"aceituna": return Loc.t("palmos_ver_oliva")
	if G.side.stage=="pozo": return Loc.t("palmos_mirar")
	if G.side.stage=="oliva" and not cord.carrying: return Loc.t("palmos_retomar")
	return Loc.t("palmos_atar_"+G.side.stage)

func interact() -> void:
	if not here(): return
	Sfx.jingle([523,784],0.07)
	if not active():
		if to_archive():
			_at_desk()
			return
		before = G.phase
		_reserve(G.stats.palmos_paso)
	match G.side.stage:
		"cuentas": _align()
		"aceituna": _olive()
		"pozo": _plate()
		"fondo": _step("oliva")
		"oliva": _step("camino")
		"camino": _inspect()

func tick(pp: Vector2) -> void:
	if G.in_car!=null or G.recadera.riding!=null or G.indoors or pp.distance_to(P.point(0,22))>39.0:
		abort()
		G._show_step()
		return
	if cord==null: return
	cord.carry(G.player)
	if G.side.stage!="camino": return
	var z := (pp-P.EDGE).dot(P.INTO)
	# The reel catches on the well if carried round the wrong side.
	if absf(z-P.WELL)<1.55 and (pp-P.EDGE).dot(P.ALONG)>-1.08:
		_step("oliva",true)
		G.hud.toast(Loc.t("palmos_lio"),4.0)
	elif P.WELL-1.6<z and z<P.WELL+1.6 and not reminder:
		reminder = true
		G.named.gumersindo.bark(Loc.t("palmos_tira"),2.4)

func _inspect() -> void:
	G.side.stage = "leer"
	G.named.gumersindo.tick_bark(30.0)
	cord.step("leer")
	G.set_target(null,false)
	# Frame the inlaid divisions above the bubble, to the left of the answers.
	var centre := MapData.at(P.point(-2.51,P.STONE-0.18),Cord.HEIGHT)
	var distance := 0.79/tan(deg_to_rad(G.cam.fov*0.5))
	_inspect_from(centre+(Vector3.UP*0.91-Vector3(P.INTO.x,0,P.INTO.y)*0.415)*distance,centre)
	_count("contar")

func _count(key: String) -> void:
	var answers := []
	for i in range(1,4):
		answers.append([Loc.t("palmos_cuenta")[i-1],_answer.bind(i)])
	G.ask(null,"",Loc.t("palmos_"+key),answers)

func _answer(answer: int) -> void:
	if not active(): return
	var difference := cord.reading()
	if answer!=difference:
		_count("corto" if answer<difference else "largo")
		return
	# Gather the line before the player turns to face either neighbour.
	cord.visible = false
	_close_view()
	Sfx.jingle([523,659,784],0.09)
	_lines("resultado",_finish.bind("medida"))

func _tree() -> Vector2:
	return P.point(0,TREE_ROW+0.38)

# Off-duty stops are selectable on the map even after loading an old lead.
func stop_at():
	var step = G.stats.get("palmos_paso")
	if step not in ["medida","cuentas","aceituna"] or G.side!=null or done(): return null
	if not available() or G.comida.faint!=null or G.in_mission(): return null
	if step=="cuentas": return P.point(P.BACK_X,P.BACK)
	if step=="aceituna": return _tree()
	return G.world.plaza.archive_desk() if G.world.plaza!=null else null

func to_archive() -> bool:
	return G.stats.get("palmos_paso")=="medida" and stop_at()!=null

func _at_desk() -> void:
	before = G.phase
	G.talk_npc = null
	var hall = G.world.plaza
	var desk: Vector2 = hall.archive_desk()
	# Look between the piers, with the bell and folders to the left of the answers.
	var centre: Vector3 = Vector3(desk.x,hall.level+1.43,desk.y)+hall.global_basis*Vector3(0.55,0,-0.5)
	var distance := 1.53/tan(deg_to_rad(G.cam.fov*0.5))
	_inspect_from(centre+hall.global_basis*Vector3(-0.49,0.34,distance),centre)
	var options: Array = Loc.t("palmos_solicitud")
	G.ask(null,Loc.t("palmos_archivo"),Loc.t("palmos_ventanilla"),[
		[options[0],_clerk.bind(0)],[options[1],_clerk.bind(1)],[Loc.t("jg_adios"),_leave_desk]])

func _leave_desk() -> void:
	_close_view()
	_back()

func _clerk(i: int) -> void:
	G.say(Loc.t("palmos_archivo"),Loc.t("palmos_funcionaria")[i],"adult_f",_plan)

func _papers(receipts: bool) -> void:
	papers = Papers.new()
	papers.receipts = receipts
	G.hud.root.add_child(papers)
	G.hud.root.move_child(papers,G.hud.dlg_slot.get_index())
	papers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	papers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Sfx.beep(412,0.05,1,-22.0)

func _plan() -> void:
	_papers(false)
	G.say(Loc.t("palmos_archivo"),Loc.t("palmos_expediente"),"adult_f",_take_plan)

func _take_plan() -> void:
	_leave_desk()
	G.stats.palmos_paso = "plano"
	G.marcas.sync_hours()
	G._show_step()
	if G.track_pick in ["auto","palmos"]: G.select_mission("giver:rufino",false,true)
	G.hud.toast(objective(),4.5)
	G._save(G.save_si)

func _walk_to_well() -> void:
	if not active(): return
	_back()
	G.talk_npc = null
	G.side.stage = "pozo"
	for id in P.LOOKS:
		var side := 1.0 if id=="rufino" else -1.0
		G.named[id].home = P.point(1.63*side,P.WELL-2.67)
	show()
	if G.stats.palmos_paso!="pozo":
		G.stats.palmos_paso = "pozo"
		G._save(G.save_si)

func _plate() -> void:
	G.side.stage = "placa"
	G.set_target(null,false)
	var well := MapData.at(P.point(0,P.WELL))
	var front := -Vector3(P.INTO.x,0,P.INTO.y)
	var centre := well+Vector3.UP*0.09+front*1.52
	var dist := 0.41/tan(deg_to_rad(G.cam.fov*0.5))
	_inspect_from(centre+(front*0.89+Vector3.UP*0.46)*dist,centre)
	# While the plate fills the frame, step back from the pipes to compare
	# the slips. Even at a sprint both owners must be in shot after the cut.
	_gather(P.WELL-2.67,P.STONE+1.56)
	G.phase = "talking"
	G.say("",Loc.t("palmos_serie")%P.SERIAL,"adult_m",_compare)

func _gather(row: float,player_z: float) -> void:
	G.player.p = P.point(0,player_z)
	G.player.h = -P.ALONG.angle()
	G.player.sync()
	G.player.reset_physics_interpolation()
	for id in P.LOOKS:
		var n = G.named[id]
		n.home = P.point(1.63 if id=="rufino" else -1.63,row)
		n.p = n.home
		n.h = (G.player.p-n.p).angle_to(Vector2.DOWN)
		n.sync()
		n.reset_physics_interpolation()

func _compare() -> void:
	if not active(): return
	_frame_pair(P.WELL-2.67)
	_lines("recibos",_both)

func _frame_pair(row: float) -> void:
	# The normal reverse angle puts the well's crank across the speaker.
	var half := maxf(1.58,2.59/G.cam.get_viewport().get_visible_rect().size.aspect())
	var distance := half/tan(deg_to_rad(G.cam.fov*0.5))
	# A narrow lens would back into the windlass when looking at the tree.
	if row==TREE_ROW and distance>3.0:
		prior_fov = G.cam.fov
		distance = 3.0
		G.cam.fov = rad_to_deg(2.0*atan(half/distance))
	var centre := MapData.at(P.point(0,row),1.04)
	_inspect_from(centre+Vector3.UP*0.7-Vector3(P.INTO.x,0,P.INTO.y)*distance,centre)

func _both() -> void:
	if not active(): return
	_papers(true)
	_lines("cotejo",_sum)

func _sum() -> void:
	if not active(): return
	_put_away()
	var n = G.named.gumersindo
	var options: Array = Loc.t("palmos_respuestas")
	G.talk_npc = n
	G.ask(n,n.shown_name(),Loc.t("palmos_cuanto"),[
		[options[0],_lines.bind("una",_reveal)],[options[1],_lines.bind("doble",_reveal)]])

func _reveal() -> void:
	_lines("viudo",_finish.bind("cuentas"))

# At the far end the whitewashed stone must meet the straight line through
# the well. The same saved position is used on arrival and after an interruption.
func _marker_position(x: float) -> Vector3:
	return MapData.at(P.point(x,P.BACK),-0.115)

func restore() -> void:
	if stone==null: return
	if moving!=null:
		moving.kill()
		moving = null
	var aligned: bool = done() or G.stats.get("palmos_paso")=="aceituna"
	stone.position = _marker_position(0 if aligned else P.BACK_X)
	stone.reset_physics_interpolation()
	if is_instance_valid(thread):
		thread.queue_free()
		thread = null

func _align() -> void:
	G.set_target(null,false)
	# The camera looks up the row from the track. The trees are on the
	# left, the furrows on the right, and the old red stripe is on the right.
	var centre := MapData.at(P.point(-0.49,P.BACK-0.14),0.52)
	var front := -Vector3(P.INTO.x,0,P.INTO.y)
	var distance := 0.97/tan(deg_to_rad(G.cam.fov*0.5))
	_inspect_from(centre+(front*0.48+Vector3.UP*0.88)*distance,centre)
	thread = preload("res://scripts/parts.gd").part("box",Cord.TWINE,MapData.at(P.point(0,P.BACK),0.708),Vector3(0.026,0.026,4.0))
	thread.rotation.y = -P.ALONG.angle()
	G.add_child(thread)
	_push(false)

func _push(retry: bool) -> void:
	var opts: Array = Loc.t("palmos_lados")
	G.ask(null,"",Loc.t("palmos_desvio" if retry else "palmos_alinear"),[
		[opts[0],_shift],[opts[1],_push.bind(true)]])

func _shift() -> void:
	if not active() or G.side.stage!="cuentas": return
	G.side.stage = "moviendo"
	# A player approaching from the left can be standing on the new footprint.
	if G.player.p.distance_to(P.point(0,P.BACK))<0.92:
		G.player.p = P.point(0,P.BACK-1.22)
		G.player.sync()
		G.player.reset_physics_interpolation()
	moving = stone.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in [1,2]:
		var place := _marker_position(P.BACK_X+P.PALM*i)
		moving.tween_property(stone,"position",place+Vector3.UP*0.055,0.21)
		moving.tween_property(stone,"position",place,0.09)
		moving.tween_callback(Sfx.beep.bind(156.0,0.08,1,-17.0))
	G.say("",Loc.t("palmos_recta"),"adult_m",_to_olive)

func _to_olive() -> void:
	if not active(): return
	G.stats.palmos_paso = "aceituna"
	restore()
	_close_view()
	_back()
	G.side.stage = "aceituna"
	for id in P.LOOKS:
		var s := 1.0 if id=="rufino" else -1.0
		G.named[id].home = P.point(1.63*s,TREE_ROW)
	show()
	G._save(G.save_si)

func _olive() -> void:
	G.side.stage = "reparto"
	G.set_target(null,false)
	# Both owners face the fork of the tree and each other. Leave the trunk,
	# the two faces and the speaker's name clear of the answer buttons.
	_gather(TREE_ROW,TREE_ROW-1.67)
	_frame_pair(TREE_ROW)
	_lines("ramas",_share)

func _share() -> void:
	if not active(): return
	var n = G.named.rufino
	var opts: Array = Loc.t("palmos_repartir")
	G.talk_npc = n
	G.ask(n,n.shown_name(),Loc.t("palmos_de_quien"),[
		[opts[0],_lines.bind("medias",_tomorrow)],
		[opts[1],_lines.bind("turnos",_tomorrow)]])

func _tomorrow() -> void:
	_lines("manana",_complete)

func _complete() -> void:
	if not active() or G.side.stage!="reparto" or done(): return
	G.stats["palmos_fin"] = true
	G.stats.erase("palmos_paso")
	abort()
	G.add_pc(3,true)
	G.chismes.mission_over("palmos")
	if not G.diario.has_issue("palmos"): G.diario.publish("palmos")
	G._mission_done()
	G._save(G.save_si)
	G._show_step()
	Sfx.jingle([523,659,784,1047],0.1)

func _inspect_from(eye: Vector3,focus: Vector3) -> void:
	if not inspection: was_visible = G.player.visible
	inspection = true
	G.player.visible = false
	G.talk_npc = null
	G.cam_fixed = [eye,focus]
	G.cam_pos = eye
	G.cam_look = focus

func _put_away() -> void:
	if is_instance_valid(papers):
		papers.hide()
		papers.queue_free()
		papers = null

func _close_view() -> void:
	_put_away()
	if not inspection: return
	G.cam_fixed = null
	if prior_fov>0:
		G.cam.fov = prior_fov
		prior_fov = 0.0
	G.player.visible = was_visible
	inspection = false

func _finish(step: String) -> void:
	if not active(): return
	G.stats.palmos_paso = step
	abort()
	G._show_step()
	if step in ["medida","cuentas"]:
		if G.track_pick in ["auto","giver:rufino"]: G.select_mission("palmos",false,true)
		G.hud.toast(objective(),4.5)
	G._save(G.save_si)

func abort() -> void:
	# The archive is an independent stop, with no side slot to release.
	_close_view()
	if not active(): return
	restore()
	if is_instance_valid(cord):
		cord.queue_free()
		cord = null
	for id in homes:
		G.paseos.untether(G.named[id])
		G.named[id].home = homes[id]
	homes.clear()
	G.side = null
	G.talk_npc = null
	if G.phase=="talking": _back()
	G.set_target(null,false)
	G.marcas.sync_hours()
