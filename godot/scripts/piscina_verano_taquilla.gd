extends RefCounted
## A pass belongs to the current save, independent of the scene and the weekday.
const KEY := "piscina_verano_pase"
const DAY := 1
const MONTH := 30
const PRICES := {DAY: 1, MONTH: 20}
var _warning_day := -1
var _key: String

func _init(pass_key := KEY) -> void:
	_key = pass_key

static func hours(day: int) -> Vector2:
	if day==5:
		return Vector2(11,23.5)
	return Vector2(11,21) if day==6 else Vector2(12,20)

static func night(g) -> bool:
	return g.weekday==5 and g.clock>=21.0 and g.clock<23.5

static func bathing(g) -> bool:
	var window := hours(g.weekday)
	return g.clock>=window.x and g.clock<window.y

func remaining(g) -> int:
	var ticket: Dictionary = g.stats.get(_key,{})
	var age: int = g.day_n-int(ticket.get("start",-1))
	var length := int(ticket.get("days",0))
	return length-age if PRICES.has(length) and age>=0 and age<length else 0

func request(g,place) -> void:
	if not place.open:
		return
	if _key!=KEY and g.chavisca:
		g._use_door(true,place)
		return
	if remaining(g)>0:
		_admit(g,place)
		return
	var before: String = g.phase
	var choices := []
	for days in [DAY,MONTH]:
		var price: int = PRICES[days]
		var label: String = Loc.t("verano_hoy" if days==DAY else "verano_mes") % price
		choices.append([label,_buy.bind(g,place,before,days) if g.money>=price else Callable()])
	choices.append([Loc.t("verano_volver"),func(): g.phase = before])
	var line: String = Loc.t("verano_turno") % g.money if g.money>=PRICES[DAY] else Loc.t("verano_pelado")
	if _key==KEY and g.weekday==5:
		line = Loc.t("vs_saturday")+" "+line
	g.ask(null,Loc.t("verano_taquilla" if _key==KEY else "cubierta_taquilla"),line,choices)

func _buy(g,place,before: String,days: int) -> void:
	g.phase = before
	# Recheck at confirmation, including the clock and the player's position.
	if g.indoors or not place.open or g.player.p.distance_to(g.entradas.spot(place,false))>g.entradas.STEP*1.35:
		return
	if remaining(g)==0:
		var price: int = PRICES[days]
		if g.money<price:
			return
		var previous = g.stats.get(_key)
		g.money -= price
		g.stats[_key] = {"start":g.day_n,"days":days}
		if not g.coop and not g._save(g.save_si):
			g.money += price
			if previous==null:
				g.stats.erase(_key)
			else:
				g.stats[_key] = previous
			return
		g._refresh_counts()
	_admit(g,place)

func _admit(g,place) -> void:
	g._use_door(true,place)
	var left := remaining(g)
	var message: String = Loc.t("verano_valida")
	if int(g.stats[_key].days)==MONTH:
		message = Loc.t("verano_ultimo") if left==1 else Loc.t("verano_quedan") % left
	g.hud.toast(Loc.t("vs_saturday") if _key==KEY and g.weekday==5 else message,3.0)

func closing(g,place) -> void:
	if g.chavisca or g.paused or not g.phase in ["play","free"] or g.dlg!=null or g.menu.visible or g.in_cutscene():
		return
	if not place.open:
		if not g.sitting.is_empty():
			g.stand_up()
		g._use_door(false,place)
		g.hud.toast(Loc.t("verano_fin"),4.0)
	elif _warning_day!=g.day_n and g.clock>=(hours(g.weekday).y if _key==KEY else place.closing(g.weekday))-0.25:
		_warning_day = g.day_n
		g.hud.toast(Loc.t("verano_aviso"),4.0)
