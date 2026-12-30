extends RefCounted
## Dorotea and Bea share the bus station window. Keep the shift stable while
## the player is inside. The other clerk is in town once the station reopens.
const LOOK := {
	"top": 2, "shirt": 0x2f4f86, "skin": 0xe9bf98, "hair": 0x3b2a20, "hair_style": 22, "brows": 0,
	"eyes": 0, "face": 0, "shoe_type": 5, "shoes": 0x1b1b1f, "build": 1.04, "scale": 0.96, "hat": "",
}

const LOOK_NOCHE := {
	"top": 9, "shirt": 0x141417, "skin": 0xeac3a0, "hair": 0xc2187a, "hair_style": 5, "brows": 0, "eyes": 2, "face": 0,
	"earrings": 2, "piercing": 1, "lashes": 2, "tatu_manos": 5, "pendant": 1, "shoe_type": 0, "shoes": 0xf2f2f2,
	"build": 0.98, "scale": 0.95, "hat": "", "glasses": 0,
}
const DAY_FROM := 7.0
const DAY_TO := 21.0

var G
var n                           # her (npc.gd)
var n2                          # the one of the night shift
var _t := 0.0
var relief                       # outgoing clerk, only during a visit at shift change
var _exchange := false

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("taquillera", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.lines_key = "taquillera_calle"
	n.still = true
	n.away = true
	n.visible = false
	n2 = G._make_npc("taquinoche", LOOK_NOCHE.duplicate(), "adult_f", _clerk_spot())
	n2.lines_key = "taquinoche_calle"
	n2.still = true
	n2.away = true
	n2.visible = false

## whose shift it is now: the day's from 7 to 21, the night's the rest
func shift_of(c) -> bool:
	var day: bool = float(G.clock) >= DAY_FROM and float(G.clock) < DAY_TO
	return day if c == n else not day

func _station():
	return G.world.get("estacion") if G != null and G.get("world") != null else null

func _inside():
	var s = _station()
	return s.get("dentro") if s != null else null

## the window's hours (mine: the user, 30 Nov 2026, "Todos deben de tener horarios"); shut, she is out for a walk (paseos.gd)
const OPEN_FROM := 7.0
const OPEN_TO := 21.0

func open() -> bool:
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	return d != null and (bool(G.chavisca) or (float(G.clock) >= OPEN_FROM and float(G.clock) < OPEN_TO) or (n != null and G.paseos._wanted(n)))

## where she stands: behind the window; until the inside says, a few steps in from the door
func _clerk_spot() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	if d.get("clerk_spot") != null:
		return d.clerk_spot
	return G.entradas.spot(d, true) + Vector2(0.0, -3.0)

## Alberto rings outdoors, sometimes far from the station. Show the real window on
## entering the waiting room, whether the player got here before or after his call.
func entered(place) -> void:
	if place != _inside() or G.chavisca or G.coop or not G.stats.has("est_open_h"):
		return
	if G.stats.has("est_taquilla") or int(G.stats.get("bus_viajes", 0)) > 0 or G.stats.get("ju_on", false) or G.stats.get("ju_done", false):
		return
	if G.cine_lock or G.dlg != null or G.phone_call != null or G.side != null or not G.phase in ["play", "free"]:
		return
	G.stats["est_taquilla"] = true
	# Pull back from the VENTA DE BILLETES sign and the open window to the aisle.
	# Look down past the intercom grille so the clerk's eyes stay in view.
	var near_desk := MapData.at(place.client_spot + Vector2(-0.6, -2.35), 2.66)
	var aisle := MapData.at(place.in_spawn + Vector2(0.4, -0.65), 2.9)
	var sign := MapData.at(place.clerk_spot + Vector2(-0.9, -0.8), 1.95)
	var counter := MapData.at(place.clerk_spot, 1.52)
	var show_ui: bool = G.hud.play_ui.visible
	G.hud.play_ui.hide()
	G.escenas.play([[near_desk, aisle, sign, counter, 2.5]], func():
		G.escenas.end()
		G.hud.play_ui.visible = show_ui)

func _desk(c, d, offset := 0.0) -> void:
	c.away = false
	c.visible = true
	c.p = _clerk_spot()+Vector2(offset,0)
	c.home = c.p
	c.h = d.clerk_h
	c.still = true
	c.sync()
	c.reset_physics_interpolation()

# Under the door fade, recall only the people who belong in this room.
func entering(d) -> void:
	if not open(): return
	var day := shift_of(n)
	var seller = n if day else n2
	var other = n2 if day else n
	var elapsed: float = G.clock-(DAY_FROM if day else DAY_TO)
	relief = other if elapsed>=0 and elapsed<0.25 and G.paseos.on else null
	_exchange = relief!=null
	G.mostrador.off_shift(seller,d,true,true)
	_desk(seller,d)
	if relief!=null:
		G.mostrador.off_shift(other,d,true,true)
		_desk(other,d,-1.45)
	elif not G.paseos.out(other):
		other.away = true
		other.visible = false

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or not is_instance_valid(n) or not is_instance_valid(n2):
		return
	_t = 0.5
	var d = _inside()
	var p = G.paseos
	if G.indoors and G.inside_of==d:
		if _exchange and G.phase in ["play","free"] and not G.cine_lock and G.dlg==null and G._ask==null and G.phone_call==null:
			_exchange = false
			if p._free_for_corro(n.id,n) and p._free_for_corro(n2.id,n2):
				p.start_corrillo(n,n2)
		return
	if relief!=null:
		p.interrupt(relief)
		relief = null
		_exchange = false
	var active := open()
	for c in [n,n2]:
		var here := active and shift_of(c)
		if not active:
			# No staff at the boarded-up station.
			G.mostrador.off_shift(c,d,true,true)
		elif G.mostrador.off_shift(c,d,here,false):
			continue
		if here and (c.away or c.p!=_clerk_spot()):
			_desk(c,d)
		elif not here and not c.away:
			c.away = true
			c.visible = false

func talk(who) -> bool:
	if who == null or not (who.id == "taquillera" or who.id == "taquinoche"):
		return false
	if not G.stats.has(String(who.id)):
		G.stats[String(who.id)] = int(G.day_n)
		G.folk.meet(String(who.id))
	if who==relief or G.paseos.out(who):
		G._chat(who,{})
		return true
	if G.get("autobuses") != null and G.autobuses.ticket(who):      # (the station restored: where to? autobuses.gd)
		return true
	G.say(who.shown_name(), Loc.t(String(who.id) + "_nada") if Loc.raw(String(who.id) + "_nada") != null else Loc.t("taquillera_line"), who.voice)
	return true
