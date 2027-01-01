extends RefCounted
## Each win unlocks the following heat. A replay can only improve that heat's time.
enum { SPRINT, REVERSE, HONDO, FINAL }
const NAMES := ["cup_clavel","cup_rafael","cup_hondo","cup_final"]
# Save keys are independent of menu order. Old slots keep their two-lap final.
const KEYS := ["0","1","hondo","2"]
const EAST := Vector2(102,-166)
const CROSS := Vector2(86.7,-241.5)
const NORTH := Vector2(86,-250)
# The two interior controls are beyond the reach of the public street.
# Keep both on common ground, before the split and after the landing.
const DESCENT := [Vector2(68.4,-338.8), Vector2(157.8,-313.5), Vector2(203,-392),
	Vector2(226.6,-433), Vector2(295.2,-421.9), Vector2(349,-386.5),
	Vector2(375,-384), Vector2(409.55,-336.5), Vector2(418.7,-307.5), Vector2(468.5,-236.9)]

static func course(stage: int, lap: Array) -> Array:
	match stage:
		SPRINT: return lap.slice(0,3)
		REVERSE: return [lap[1],lap[0],CROSS,lap[3],lap[4]]
		HONDO: return DESCENT
		FINAL: return lap+lap
	return lap

static func record(g, stage: int) -> int:
	return int(g.stats.get("mototruca_cup",{}).get(KEYS[stage],0))

static func progress(g) -> int:
	var won := 0
	for i in NAMES.size():
		if record(g,i)>0:
			won += 1
	return won

static func next_heat(g) -> int:
	for i in NAMES.size():
		if record(g,i)<=0:
			return i
	return NAMES.size()

static func unlocked(g, stage: int) -> bool:
	return stage>=0 and stage<NAMES.size() and (record(g,stage)>0 or stage==next_heat(g))

static func finish(g,stage: int,ms: int) -> String:
	var times: Dictionary = g.stats.get("mototruca_cup",{})
	var previous := record(g,stage)
	var first := previous<=0
	var best := first or ms<previous
	if best:
		times[KEYS[stage]] = ms
		g.stats.mototruca_cup = times
	if stage==FINAL and first and progress(g)==NAMES.size():
		g.chismes.mission_over("mototruca")
		if not g.garaje_casa.owns("mototruca"):
			g.garaje_casa.prize("mototruca")
			return "cup_champion"
	if first and record(g,FINAL)<=0:
		return ["cup_first","cup_second","cup_third"][stage]
	return "cup_record" if best else "cup_won"

static func menu(g, race, line: String = "") -> void:
	var n = g.named.jonathan
	var pending := next_heat(g)
	if line.is_empty():
		line = Loc.t("cup_rematch" if record(g,FINAL)>0 else "cup_invite")
	var opts := []
	for i in NAMES.size():
		var label := "%d. %s" % [i+1,Loc.t(NAMES[i])]
		var time := record(g,i)
		if time>0:
			label += "  ·  %.2f s" % (time/1000.0)
		elif i==pending:
			label += "  ·  "+Loc.t("cup_race")
		else:
			label += "  ·  "+Loc.t("cup_locked")
		opts.append([label,_select.bind(g,race,g.phase,i) if unlocked(g,i) else Callable()])
	opts.append([Loc.t("moto_later"),_select.bind(g,race,g.phase,-1)])
	g.ask(n,n.shown_name(),line,opts)
	if pending>0 and pending<NAMES.size():
		g._ask.sel = pending
		g.hud.set_answer(pending)

static func _select(g,race,prior: String,stage: int) -> void:
	g.phase = prior
	g.talk_npc = null
	if unlocked(g,stage) and g.recadera.available() and not g.police.chasing:
		race.start(g,true,-1,stage)
