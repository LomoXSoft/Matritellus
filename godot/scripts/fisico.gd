extends RefCounted
## Solo progression. All state, including unfinished metres and today's caps,
## belongs to the slot. There is deliberately no copy in the creator.
const Forms := preload("res://scripts/silueta.gd")
## Two bars since 26 Dec 2026 (a tester: "te puedes poner en forma solo corriendo"; the user: strength and stamina):
## the gym's weights give strength, the only way to Mazao; running, swimming and pedalling give stamina, which burns the
## excess and makes you run up to a tenth faster. Each has its own daily cap.
const KEY := "fisico"
const FASTER := 0.1
const MEAL := 34
const WINE := 17
const TRAIN := 25
# One point per 16 m on foot, 4 m in a pool or 32 m pedalling.
const RUN := 16.0
const SWIM := 4.0
const BIKE := 32.0
var G

func _init(game) -> void:
	G = game

func shape() -> String:
	if G.coop or not G.stats.has(KEY):
		return ""
	return Forms.profile(G.stats[KEY])

# Carry only the body, meal count and consumed food across town saves.
# Keep the rest of the original slot, including its mission inventory.
func pack_visit(save: Dictionary) -> void:
	var stats: Dictionary = save.get("stats",{})
	if G.stats.has(KEY):
		stats[KEY] = G.stats[KEY].duplicate(true)
		var build: int = G.comida.BUILD
		if save.has("look") and save.look.size()>build:
			save.look[build] = G.look_sel[build]
	if G.comida.day>=0:
		save.meals = [G.comida.day,G.comida.meals]
	var carried: Dictionary = stats.get("inv",{})
	var left: Dictionary = G.stats.get("inv",{})
	for id in ["vino","bocata","jamon_taper","kebab"]:
		if int(carried.get(id,0))>int(left.get(id,0)):
			if int(left.get(id,0))>0:
				carried[id] = int(left[id])
			else:
				carried.erase(id)
	save.stats = stats

func _record() -> Dictionary:
	if not G.stats.has(KEY):
		G.stats[KEY] = {"base":G.comida.width(),"excess":0,"strength":0,"stamina":0,"physique":"",
			"day":G.day_n,"loaded":0,"trained":0,"lifted":0,"fraction":0.0,"wine":0,
			"last_excess":G.day_n,"last_training":G.day_n,"last_lift":G.day_n}
	var d: Dictionary = G.stats[KEY]
	if not d.has("strength"):                    # (a game saved with the one bar: what it had, in both, so nobody loses their shape)
		d["strength"] = int(d.get("fitness",0))
		d["stamina"] = int(d.get("fitness",0))
		d["lifted"] = int(d.get("trained",0))
		d["last_lift"] = int(d.get("last_training",G.day_n))
		d.erase("fitness")
	return d

# Only a meal actually eaten at the counter counts. Delivered orders,
# food from the market and gifts in the bag are not restaurant visits.
func ate_at(id: String) -> void:
	if not G.coop and id in ["henry","javi"]:
		_record().get_or_add("regular",{})[id] = true

# All the clothes shops know the same gossip. Compare visible changes
# against the previous fitting, never the temporary clothes in the mirror.
func fitting() -> Array:
	if G.coop:
		return []
	var d := _record()
	var build := shape()
	var waist: int = 3 if build==Forms.TERNESCO else G.comida.width()
	var last: int = d.get("tailor_waist",waist)
	var was_strong: bool = d.get("tailor_strong",build==Forms.MAZAO)
	d.tailor_waist = waist
	d.tailor_strong = build==Forms.MAZAO
	var kind := ""
	if build==Forms.MAZAO and not was_strong:
		kind = "strong"
	elif waist!=last:
		kind = "gain" if waist>last else "slim"
	else:
		return []
	var quotes: Array = Loc.t("fit_"+kind)
	var choices: Array = []
	choices.assign(range(quotes.size()))
	if kind=="gain":
		var regular: Dictionary = d.get("regular",{})
		if regular.has("henry"): choices.append("henry")
		if regular.has("javi"): choices.append("javi")
		if regular.has("henry") and regular.has("javi"):
			if not d.get("heard_both",false):
				d.heard_both = true
				d.last_gain = "both"
				return Loc.t("fit_both")
			choices.append("both")
	var key := "last_"+kind
	var previous = d.get(key,-1)
	choices.erase(previous if previous is String else int(previous))
	var pick = choices.pick_random()
	d[key] = pick
	return Loc.t("fit_"+pick) if pick is String else [quotes[pick]]

## a bar for the bag: "strength", "stamina" or "excess"
func level(what: String) -> int:
	return int(_record()[what]) if G.stats.has(KEY) and not G.coop else 0

## how much faster your stamina makes you run; a stroll stays as it is
func pace(speed: float) -> float:
	return speed*(1.0+FASTER*level("stamina")/100.0*clampf((speed-5.2)/3.8,0.0,1.0))

# Changed days include sleeping, time skips and travel. Only complete days
# after two rest days count. Time outside the game never counts.
func new_day() -> void:
	if G.coop or not G.stats.has(KEY):
		return
	var d := _record()
	var day := int(G.day_n)
	var old := int(d.day)
	if day<=old:
		return
	var calm := maxi(0,day-maxi(old,int(d.last_excess)+3))
	var idle := maxi(0,day-maxi(old,int(d.last_training)+3))
	d.excess = maxi(0,int(d.excess)-5*calm)
	d.stamina = maxi(0,int(d.stamina)-5*idle)
	var unlifted := maxi(0,day-maxi(old,int(d.last_lift)+3))
	d.strength = maxi(0,int(d.strength)-5*unlifted)
	d.day = day
	d.wine = 0
	d.loaded = 0
	d.trained = 0
	d.lifted = 0
	d.fraction = 0.0
	if calm>0 or unlifted>0:
		_update(d)

# The save still has a legal width at index 16 for older versions.
# Different thresholds on the way back prevent flicker near a boundary.
func _update(d: Dictionary) -> bool:
	var old := shape()
	var fat := int(d.excess)
	var fit := int(d.strength)
	var before := int(G.comida.width())
	var base := clampi(int(d.base),0,2)
	var now := base
	if fat>=34 or (before>=base+1 and fat>17):
		now += 1
	if fat>=68 or (before>=base+2 and fat>51):
		now += 1
	now = mini(now,2)
	var next := ""
	if fat>=100 or (old==Forms.TERNESCO and fat>83):
		next = Forms.TERNESCO
	elif (fit>=100 and fat<=17) or (old==Forms.MAZAO and fit>75 and fat<34):
		next = Forms.MAZAO
	if before==now and old==next:
		return false
	d.physique = next
	G.look_sel[G.comida.BUILD] = G.comida.WIDTHS[now]
	G._apply_look()
	if G.pool_visit!=null:
		G.pool_visit.refit()
	if G.in_car!=null:
		G.in_car.seat(G.player.look)
	var key := "body_"+next if next!="" else ("body_wider" if now>before else "body_back")
	G.hud.toast(Loc.t(key),4.4)
	return true

func excess(points: int) -> bool:
	if G.coop:
		return false
	new_day()
	var d := _record()
	var add := mini(points,MEAL-int(d.loaded))
	if add<=0:
		return false
	d.loaded = int(d.loaded)+add
	d.excess = mini(100,int(d.excess)+add)
	d.last_excess = G.day_n
	return _update(d)

func drink(glass := "") -> void:
	new_day()
	var d := _record()
	d.wine = int(d.wine)+1
	if glass!="":
		if d.wine==1 or not excess(WINE):
			G.hud.toast(Loc.t("pr_first" if d.wine==1 else "pr_round")%glass,3.5)
	elif d.wine==1:
		G.hud.toast(Loc.t("body_wine"),3.5)
	elif not excess(WINE):
		G.hud.toast(Loc.t("body_wine_more"),3.5)

# Credit actual displacement only. Ignore teleports, pushing a wall,
# involuntary motion and travel in a motor vehicle.
func distance(metres: float,per_point: float) -> void:
	if metres<=0.0001 or metres>5.0 or G.coop or G.comida.faint!=null:
		return
	var d := _record()
	if int(d.day)!=G.day_n:
		new_day()
	if int(d.trained)>=TRAIN:
		return
	var effort := float(d.fraction)+metres/per_point
	if effort<0.999999:
		d.fraction = effort
		return
	var points := mini(TRAIN-int(d.trained),floori(effort+0.000001))
	d.fraction = maxf(0,effort-points)
	train(points)

# Weights and distances each have a daily budget of their own.
func remaining(lift := false) -> int:
	var d: Dictionary = G.stats.get(KEY,{})
	return TRAIN-int(d.get("lifted" if lift else "trained",0)) if int(d.get("day",-1))==G.day_n else TRAIN

func train(points: int,lift := false) -> int:
	if G.coop or G.comida.faint!=null or points<=0:
		return 0
	new_day()
	var d := _record()
	points = mini(points,remaining(lift))
	if points<=0:
		return 0
	var today := "lifted" if lift else "trained"
	d[today] = int(d[today])+points
	if lift:
		d.strength = mini(100,int(d.strength)+points)
		d.last_lift = G.day_n
	else:
		d.stamina = mini(100,int(d.stamina)+points)
		d.excess = maxi(0,int(d.excess)-points)
		d.last_training = G.day_n
	if not _update(d) and d[today]==TRAIN:
		G.hud.toast(Loc.t("body_lifted" if lift else "body_trained"),3.5)
	return points
