extends RefCounted
## Run alongside --lote=vizum,javi,hechuras to check both kinds of conversations.
var g
var t

func _head(n) -> Vector2:
	return g.cam.unproject_position(n.global_position+Vector3.UP*1.55*float(n.look_data.get("scale",1.0)))

func _points_to(n, stage: String) -> void:
	var p = g.hud.dlg_pointer
	var head := _head(n)
	var box: Rect2 = g.hud.dlg_bubble.get_global_rect()
	var error: float = p.at.distance_to(head) if p.at!=null else INF
	# On the top edge the outline starts with the nine points of the left corner.
	var outline: PackedVector2Array = p._outline(box.size,p.to_local(p.at) if p.at!=null else null)
	var tip: Vector2 = p.to_global((outline[10]+outline[11])*0.5)
	var base: Vector2 = p.to_global((outline[9]+outline[12])*0.5)
	var up: bool = outline.size()==40 and tip.y < box.position.y
	var correct: bool = (tip-base).normalized().dot((head-base).normalized())>0.95
	t._check(error<2.0 and up and correct,"%s: %s head %s, bubble points from %s to %s, projection error %.2f px" % [stage,n.id,head.round(),base.round(),tip.round(),error])

func _done() -> void:
	g.phase = "free"

func run(test, game) -> void:
	t = test
	g = game
	var ui = g.hud
	var before := [g.player.p,g.player.h,g.weekday,g.clock,ui.play_ui.visible,g.chavisca]
	await t._hush_phone("speech bubbles")
	g.chavisca = true
	ui.play_ui.show()
	g.weekday = 1
	g.set_time(11.0)
	await t._frames(8)
	var javi = g.javi.n
	var counter = g.javi._inside()
	g._use_door(true,counter)
	g.player.p = counter.client_spot
	g.player.sync()
	await t._frames(38)
	g.say(javi.shown_name(),Loc.t("food_sold_javi"),javi.voice,null,javi)
	g.dlg.cool = 0.0
	g.dialog_advance()
	await t._frames(6)
	_points_to(javi,"Across the counter")
	if t.shots:
		ui.toast_slot.hide()
		await t._shot("pico_javi")
	await t._skip_dialog(false)
	# If the phone UI is still showing an unrelated caller, the clerk still speaks here.
	var aunt = g.named.paca
	ui.phone(true,aunt.shown_name(),Loc.t("ph_talking"),aunt.look_data)
	g.ask(javi,javi.shown_name(),Loc.t("ask_food_javi"),[[Loc.t("food_talk"),_done]])
	await t._frames(22)
	_points_to(javi,"Unrelated handset")
	g._ask_pick(0)
	ui.phone(false)
	g._use_door(false,counter)
	g.player.p = g._pavement(aunt.p+Vector2(1.4,0.3))
	g.player.sync()
	await t._frames(26)
	g.talk_npc = aunt
	g.ask(aunt,aunt.shown_name(),"¿Tiés prisa?",[[Loc.t("offer_si"),_done],[Loc.t("offer_no"),_done]])
	var first := _head(aunt)
	await t._frames(58)
	t._check(first.distance_to(_head(aunt))>5.0,"The camera has moved during the choice")
	_points_to(aunt,"While choosing")
	if t.shots:
		ui.toast_slot.hide()
		await t._shot("pico_paca")
	g._ask_pick(1)
	g.ask(null,Loc.t("expo_think"),"…",[["…",_done]])
	g._ask.from = aunt
	await t._frames(5)
	t._check(ui.dlg_pointer.at==null,"A thought while facing an NPC has no tail")
	g._ask_pick(0)
	g.talk_npc = null
	g.chavisca = false
	g.phone_call = {"npc":"josefa","plain":true,"say":[Loc.t("josefa_vizum_call")[0]]}
	g._answer_call()
	g.dlg.cool = 0.0
	g.dialog_advance()
	await t._frames(30)
	t._check(g.player.phone and ui.phone_talking() and ui.dlg_pointer.at!=null and ui.dlg_pointer.at.distance_to(ui.phone_point())<2,"An actual call points to the handset")
	if t.shots:
		ui.toast_slot.hide()
		await t._shot("pico_llamada")
	await t._skip_dialog(false)
	t._check(not g.player.phone and not ui.phone_talking(),"Hanging up clears the handset")
	g.player.p = before[0]
	g.player.h = before[1]
	g.player.sync()
	g.weekday = before[2]
	g.set_time(before[3])
	ui.play_ui.visible = before[4]
	g.chavisca = before[5]
