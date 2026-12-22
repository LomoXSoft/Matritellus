extends RefCounted
## Each win unlocks the following heat. A replay can only improve that heat's time.
enum { SPRINT, REVERSE, FINAL }
const NAMES := ["cup_clavel","cup_rafael","cup_final"]
const EAST := Vector2(102,-166)
const CROSS := Vector2(86.7,-241.5)

static func course(stage: int, lap: Array) -> Array:
	match stage:
		SPRINT: return lap.slice(0,3)
		REVERSE: return [lap[1],lap[0],CROSS,lap[3],lap[4]]
		FINAL: return lap+lap
	return lap

static func progress(g) -> int:
	var times: Dictionary = g.stats.get("mototruca_cup",{})
	for i in NAMES.size():
		if int(times.get(str(i),0))<=0:
			return i
	return NAMES.size()

static func finish(g,stage: int,ms: int) -> String:
	var times: Dictionary = g.stats.get("mototruca_cup",{})
	var key := str(stage)
	var first := not times.has(key)
	var best := first or ms<int(times[key])
	if best:
		times[key] = ms
		g.stats.mototruca_cup = times
	if progress(g)==NAMES.size():
		g.chismes.mission_over("mototruca")
		if not g.garaje_casa.owns("mototruca"):
			g.garaje_casa.prize("mototruca")
			return "cup_champion"
	if first:
		return "cup_first" if stage==SPRINT else "cup_second"
	return "cup_record" if best else "cup_won"

static func menu(g, race, line: String = "") -> void:
	var n = g.named.jonathan
	var done := progress(g)
	var times: Dictionary = g.stats.get("mototruca_cup",{})
	if line.is_empty():
		line = Loc.t("cup_invite" if done<NAMES.size() else "cup_rematch")
	var opts := []
	for i in NAMES.size():
		var label := "%d. %s" % [i+1,Loc.t(NAMES[i])]
		if i<done:
			label += "  ·  %.2f s" % (int(times[str(i)])/1000.0)
		elif i>done:
			label += "  ·  "+Loc.t("cup_locked")
		else:
			label += "  ·  "+Loc.t("cup_race")
		opts.append([label,_select.bind(g,race,g.phase,i) if i<=done else Callable()])
	opts.append([Loc.t("moto_later"),_select.bind(g,race,g.phase,-1)])
	g.ask(n,n.shown_name(),line,opts)
	if done>0 and done<NAMES.size():
		g._ask.sel = done
		g.hud.set_answer(done)

static func _select(g,race,prior: String,stage: int) -> void:
	g.phase = prior
	g.talk_npc = null
	if stage>=0 and stage<=progress(g) and g.recadera.available() and not g.police.chasing:
		race.start(g,true,-1,stage)
