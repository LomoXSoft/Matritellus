extends RefCounted
## Solo progression. All state, including unfinished metres and today's caps,
## belongs to the slot. There is deliberately no copy in the creator.
const Forms := preload("res://scripts/silueta.gd")
const KEY := "fisico"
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
		G.stats[KEY] = {"base":G.comida.width(),"excess":0,"fitness":0,"physique":"",
			"day":G.day_n,"loaded":0,"trained":0,"fraction":0.0,"wine":0,
			"last_excess":G.day_n,"last_training":G.day_n}
	return G.stats[KEY]

# Changed days include sleeping, time skips and travel. Only complete days
# after two rest days count. Time outside the game never counts.
func new_day() -> void:
	if G.coop or not G.stats.has(KEY):
		return
	var d: Dictionary = G.stats[KEY]
	var day := int(G.day_n)
	var old := int(d.day)
	if day<=old:
		return
	var calm := maxi(0,day-maxi(old,int(d.last_excess)+3))
	var idle := maxi(0,day-maxi(old,int(d.last_training)+3))
	d.excess = maxi(0,int(d.excess)-5*calm)
	d.fitness = maxi(0,int(d.fitness)-5*idle)
	d.day = day
	d.wine = 0
	d.loaded = 0
	d.trained = 0
	d.fraction = 0.0
	if calm>0 or idle>0:
		_update(d)

# The save still has a legal width at index 16 for older versions.
# Different thresholds on the way back prevent flicker near a boundary.
func _update(d: Dictionary) -> bool:
	var old := shape()
	var fat := int(d.excess)
	var fit := int(d.fitness)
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

# Completed repetitions and outdoor distances share the same daily budget.
func remaining() -> int:
	var d: Dictionary = G.stats.get(KEY,{})
	return TRAIN-int(d.trained) if int(d.get("day",-1))==G.day_n else TRAIN

func train(points: int) -> int:
	if G.coop or G.comida.faint!=null or points<=0:
		return 0
	new_day()
	var d := _record()
	points = mini(points,remaining())
	if points<=0:
		return 0
	d.trained = int(d.trained)+points
	d.fitness = mini(100,int(d.fitness)+points)
	d.excess = maxi(0,int(d.excess)-points)
	d.last_training = G.day_n
	if not _update(d) and d.trained==TRAIN:
		G.hud.toast(Loc.t("body_trained"),3.5)
	return points
