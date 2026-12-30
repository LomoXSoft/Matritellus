extends Node
## The peñas' graffiti as La Chiki's mission (the user, 15 November 2026):
##   - Once you have made your character, the walls your peña had are another peña's: nobody of yours has painted
##     anything yet (assign). They are there to be seen, but not to be painted, until you have talked to La Chiki.
##   - The first time you talk to her once the protest at the bridge is over (talk): she is of the Nietos de Marzo and
##     says so, glad or sarcastic as your peña is hers or not; the philosophy of a peña (and the truth of it: getting
##     drunk together, and the Toro Loco at the fair); the walls all over town, shown in a scene that moves from one to
##     the next; "have you got a spray? -- I see you haven't"; hers lent (a Marzista) or a half-empty one, grudgingly
##     (anybody else). Then the walls can be painted, and she is in the Agenda.
##   - Once a day she can tell you she thinks she saw one in such a street (hint): it goes on the minimap.
##   - Painting a Nietos de Marzo logo: +1 of trust with her; covering one: -1 (on_paint).
##   - Every wall the town has yours: she rings (glad, or not glad but respecting it), and on hanging up the mission is
##     over, with +50 of trust.
##   - At 100 of trust she tells you that Don Luis from the kebab shop is her brother.
## What is saved, in stats: chiki_tags (day she told you), painted (the walls you have painted, by index), tag_hints,
## tag_hint_day, tags_done, chiki_maria.

const Creator = preload("res://scripts/creator.gd")
const NIETOS := 0                       # Creator.PENAS[0], La Chiki's peña
const TOUR_SHOT := 5.0                  # seconds the camera spends gliding past each wall in her scene

const Easel = preload("res://scripts/caballete_chiki.gd")
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Rolls = preload("res://scripts/rollos_chiki.gd")
var rolls: Rolls
var expo
var easel: Easel
var _hinted := false
var G
var _tween: Tween
var _before := "free"                   # the phase before her question (it goes back to it)

func setup(game) -> void:
	G = game
	expo = preload("res://scripts/exposicion_chiki.gd").new(game)
	process_priority = 116

func painting_now() -> bool:
	return easel!=null and easel.visible and not easel.red_dot.visible

func painting() -> String:
	return Cat.PAINTINGS[posmod(G.day_n,Cat.PAINTINGS.size())]

func exhibiting() -> bool:
	if G.clock<11 or G.clock>=14 or G.indoors or G.chavisca or not G._protest_over or not unlocked() or G.muebles==null or G.muebles.state.is_empty():
		return false
	if G.rondas==null or G.rondas._at.get("chiki",{}).get("kind")!="caballete":
		return false
	var n = G.named.get("chiki")
	return n!=null and not n.away and n.still and not n.walker and not n.has_meta("pool_guest") \
		and n.state in ["idle","walk"] and n.p.distance_squared_to(G.rondas._at.chiki.p)<0.81

func _process(dt: float) -> void:
	if G.paused:
		return
	var study: bool = G.gachitas!=null and G.gachitas.tarde.painting and not G.indoors
	if G.player==null or G.phase not in ["free","play","talking"] or not (study or exhibiting()) \
			or G.named.chiki.p.distance_squared_to(G.player.p)>75*75 or G.in_cutscene():
		if easel!=null and easel.visible:
			easel.hide()
			easel.brush.hide()
		return
	var n = G.named.chiki
	if n.inner==null:
		return
	var id: String = G.gachitas.tarde.STUDY if study else painting()
	if easel==null:
		easel = Easel.new()
		G.add_child(easel)
		easel.setup(n,id)
		easel.hide()
	if not easel.visible or easel.sku!=id:
		var origin: Vector2 = G.gachitas.tarde.spot if study else G.rondas._at.chiki.p
		var spot: Vector2 = origin+Vector2(Easel.OFFSET.x,Easel.OFFSET.z)
		easel.position = Vector3(spot.x,MapData.foot(spot),spot.y)
		easel.exhibit(id,not study and G.muebles.owned(id)>0)
		easel.show()
	if G.phase=="talking" or G.paseos.corrillo_with(n) or n.phone or n.hand_at!=null or not n.visible:
		easel.brush.hide()
		return
	if not study and not _hinted and n.p.distance_squared_to(G.player.p)<16 and not G.menu.visible:
		_hinted = true
		G.hud.toast(Loc.t("chiki_art_hint"),3.5)
	if not easel.red_dot.visible and n.p.distance_squared_to(G.player.p)<26*26:
		easel.stroke(n,G.time,dt)
	else:
		easel.brush.hide()

func unlocked() -> bool:
	return G.stats.has("chiki_tags")

func done() -> bool:
	return G.stats.has("tags_done")

## the walls as the game starts: each back to the peña that painted it, except your peña's, which go to the others
## (nobody of yours has painted anything yet); then the ones you have painted since, yours again
func assign(mine: int) -> void:
	var tags: Array = G.props.tags
	G.props.assign_tags(mine)
	var k := 0
	for t in tags:
		if t["owner"] == mine:
			t["owner"] = (mine + 1 + k % 5) % 6
			k += 1
			G.props._style_tag(t)
	for i in G.stats.get("painted", []):
		if int(i) >= 0 and int(i) < tags.size():
			G.props.paint(tags[int(i)], mine)

## the walls she has told you about that are not yours yet, for the minimap
func hinted() -> Array:
	var mine: int = G.look_sel[11]
	var out: Array = []
	for i in G.stats.get("tag_hints", []):
		if int(i) < G.props.tags.size() and G.props.tags[int(i)]["owner"] != mine:
			out.append(G.props.tags[int(i)]["p"])
	return out

## your peña's logo just went over one: kept, and La Chiki's opinion of it
func on_paint(index: int, was: int) -> void:
	var mine: int = G.look_sel[11]
	var painted: Array = G.stats.get("painted", [])
	if not (index in painted):
		painted.append(index)
	G.stats["painted"] = painted
	if not unlocked():
		return                                       # (before she has let you paint, nothing of hers: not even her name in the Agenda)
	if mine == NIETOS:
		G.folk.add("chiki", 1)
	elif was == NIETOS:
		G.folk.add("chiki", -1)
	if not done() and G.props.tags_owned(mine) >= G.props.tags.size():
		G.llamadas.ring({"npc": "chiki", "lines": "chiki_call_same" if mine == NIETOS else "chiki_call_other", "plain": true, "once": true, "after": _finish})

func _finish() -> void:
	if done():
		return
	G.stats["tags_done"] = int(G.day_n)
	G.chismes.mission_over("pintadas")        # (the town will talk about it: chismes.gd)
	G.folk.add("chiki", 50)
	G.add_pc(3, true)                            # (a side mission: three Puntos Cívicos)
	G.diario.publish("pintadas")
	G._refresh_counts()

## Talking to her. Returns true if it was handled here (otherwise she chats as ever).
func talk(n) -> bool:
	if not G._protest_over or G.dlg != null:
		return false
	if not unlocked():
		_intro(n)
		return true
	if G.folk.trust("chiki") >= 100 and not G.stats.has("chiki_maria"):
		_brother(n)
		return true
	# The original confidence also records reaching 100 on older saves.
	if G.stats.has("chiki_maria") and not G.stats.get("chiki_gift",false):
		_present(n)
		return true
	var options := []
	if exhibiting():
		options.append([Loc.t("chiki_q_art"),func():
			G.phase = _before
			G.muebles.inspect_painting()])
		options.append([Loc.t("chiki_q_portrait"),func():
			G.phase = _before
			G.muebles.inspect_painting(true)])
		expo.option(options)
	if not done():
		options.append([Loc.t("chiki_q_tag"),_hint.bind(n)])
	var snack := Rolls.available(G)
	if not snack and options.is_empty():
		return false
	_before = G.phase
	options.append([Loc.t("chiki_q_chat"),func():
		G.phase = _before
		G.talk_to(n,true)])
	if snack:
		if not is_instance_valid(rolls):
			rolls = Rolls.new()
			n.inner.add_child(rolls)
		rolls.offer(G,n,options)
	else:
		G.ask(n,n.shown_name(),Loc.t("ask_chiki"),options)
	return true

## the lines of a key with the peña and the street put in
func _lines(key: String, street := "") -> Array:
	var pena: String = Creator.PENAS[G.look_sel[11]]
	return (Loc.t(key) as Array).map(func(l): return String(l).replace("{pena}", pena).replace("{calle}", street))

func _say(n, key: String, then := Callable()) -> void:
	if then.is_valid():
		G.say(n.shown_name(), _lines(key), n.voice, then)
	else:
		G.say(n.shown_name(), _lines(key), n.voice)

func _intro(n) -> void:
	var same: bool = G.look_sel[11] == NIETOS
	_say(n, "chiki_intro_same" if same else "chiki_intro_other", func():
		_say(n, "chiki_intro_penas", func():
			_tour(n, func():
				_say(n, "chiki_intro_spray", func():
					_say(n, "chiki_spray_same" if same else "chiki_spray_other", _unlock)))))

func _unlock() -> void:
	G.stats["chiki_tags"] = int(G.day_n)
	G.folk.meet("chiki")
	G._refresh_counts()
	if G.pickups != null and G.named.has("chiki"):
		var cp: Vector2 = G.named["chiki"].p
		var dir: Vector2 = (G.player.p - cp).normalized() if G.player.p.distance_to(cp) > 0.2 else Vector2(0, 1)
		G.pickups.spawn("spray", cp + dir * 1.4, {"tag": "spray"})
	G.hud.toast(Loc.t("t_tags_unlocked"), 7.0)

## The scene while she tells you about the walls: the camera glides past one wall after another, each of a different
## peña, one of her lines over each
func _tour(n, then: Callable) -> void:
	var picks: Array = []
	var seen := {}
	var near: Vector2 = n.p
	var by_dist: Array = G.props.tags.duplicate()
	by_dist.sort_custom(func(a, b): return (a["p"] as Vector2).distance_to(near) < (b["p"] as Vector2).distance_to(near))
	for t in by_dist:
		if not seen.has(t["owner"]):
			seen[t["owner"]] = true
			picks.append(t)
		if picks.size() >= 3:
			break
	G.cine_lock = true
	G.hud.cine(true)
	_tour_step(n, picks, _lines("chiki_intro_tour"), 0, then)

func _tour_step(n, picks: Array, lines: Array, i: int, then: Callable) -> void:
	if i >= lines.size() or i >= picks.size():
		if _tween != null:
			_tween.kill()
		G.cam_fixed = null
		G.hud.cine(false)
		G.cine_lock = false
		then.call()
		return
	var shot := tour_shot(picks[i])
	var from_a: Vector3 = shot[0]
	var from_b: Vector3 = shot[1]
	var at: Vector3 = shot[2]
	G.cam_fixed = [from_a, at]
	G.cam_pos = from_a
	G.cam_look = at
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(func(k: float): G.cam_fixed = [from_a.lerp(from_b, k), at], 0.0, 1.0, TOUR_SHOT)
	G.say(n.shown_name(), [lines[i]], n.voice, _tour_step.bind(n, picks, lines, i + 1, then))

## the camera on one wall of her scene: [from_a, from_b, at], a glide past it from the street. Out along the wall's own
## facing when it is known, towards the nearest street otherwise; 7 m out was often inside the house across a narrow
## street, so the places go through G.scene_shot, which keeps them where the wall is seen (21 Nov 2026).
func tour_shot(t: Dictionary) -> Array:
	var p: Vector2 = t["p"]
	var out := Vector2.ZERO
	if t.get("n") is Vector2:
		out = (t["n"] as Vector2).normalized()
	if out.length() < 0.5:
		var road: Vector2 = MapData.nearest_road(p)["p"]
		out = (road - p).normalized() if road.distance_to(p) > 0.5 else Vector2(0, 1)
	var side := Vector2(-out.y, out.x)
	var at := MapData.at(p, 1.6)
	if t.get("node") is Node3D and is_instance_valid(t["node"]):
		at = (t["node"] as Node3D).global_position         # (the painting itself, on its wall)
	var s: Array = G.scene_shot(at, MapData.at(p + out * 7.0 + side * 2.5, 2.3), MapData.at(p + out * 6.0 - side * 2.5, 1.9))
	return [s[0], s[1], at]

## her mission for you, while it is still to be had: the green arrow over her (21 Nov 2026), and she waits where she is
func givers(free_hands: bool) -> Array:
	var n = G.named.get("chiki")
	if free_hands and n != null and is_instance_valid(n) and not n.away and G._protest_over and not unlocked():      # (not "visible": far off, nobody is drawn)
		return [n]
	return expo.targets() if free_hands else []

func expo_available() -> bool:
	return expo.available()

func expo_active() -> bool:
	return expo.active()

## once a day: a wall she thinks she saw, and where
func _hint(n) -> void:
	G.phase = _before                            # (what it was before the question: playing the story, or free)
	if int(G.stats.get("tag_hint_day", -1)) == int(G.day_n):
		_say(n, "chiki_hint_again")
		return
	var mine: int = G.look_sel[11]
	var hints: Array = G.stats.get("tag_hints", [])
	var free: Array = []
	for i in range(G.props.tags.size()):
		if G.props.tags[i]["owner"] != mine and not (i in hints):
			free.append(i)
	if free.is_empty():
		_say(n, "chiki_hint_none")
		return
	free.sort_custom(func(a, b): return (G.props.tags[a]["p"] as Vector2).distance_to(n.p) < (G.props.tags[b]["p"] as Vector2).distance_to(n.p))
	var pick: int = free[mini(free.size() - 1, randi() % 4)]      # (one of the nearer ones, not always the nearest)
	hints.append(pick)
	G.stats["tag_hints"] = hints
	G.stats["tag_hint_day"] = int(G.day_n)
	var r: Dictionary = MapData.nearest_road(G.props.tags[pick]["p"])
	var street: String = String(r["seg"].road.get("n", ""))
	if street == "":
		street = Loc.t("chiki_somewhere")
	G.say(n.shown_name(), _lines("chiki_hint", street), n.voice)

## Keep the original save flag so the family story is not repeated on older saves.
func _brother(n) -> void:
	G.stats["chiki_maria"] = true
	_say(n, "chiki_maria",_present.bind(n))

func _present(n) -> void:
	if G.stats.get("chiki_gift",false): return
	_say(n,"chiki_gift")
	var conversation = G.dlg
	var save: Dictionary = G.stats
	var art := preload("res://scripts/retrato_chiki.gd").new()
	add_child(art)
	art.setup(G.player.look,[n.look_data,G.named.gachitas.look_data])
	await art.select_style(0)
	var print_data := art.snapshot()
	art.queue_free()
	if not is_same(save,G.stats) or save.get("chiki_gift",false): return
	if print_data.is_empty() or not G.muebles.gift(Cat.FAMILY,print_data):
		G.hud.toast_warning(Loc.t("mob_write"),3.0)
		return # leave the gift available for another conversation
	var tops: Array = G.armario_owned()["15"]
	if Creator.chiki_index not in tops: tops.append(Creator.chiki_index)
	save.chiki_gift = true
	if is_same(G.dlg,conversation):
		G.hud.photo(true,{},Cat.title(Cat.FAMILY),art.print_of(print_data))
		G.dlg.on_done = _gift_notice
	else:
		_gift_notice()

func _gift_notice() -> void:
	G.hud.toast(Loc.t("chiki_gift_notice"),6.0)
