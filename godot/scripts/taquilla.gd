extends RefCounted
## The ticket seller behind the window of the bus station (estacion.gd and estacion_dentro.gd are Pretil's; she is ours).
##
## What the user asked for, 28 November 2026 (through Pretil): «Entrar al edificio, que haya una ventanilla con una
## "vendedora de tickets" como placeholder hasta que se me ocurra algo. Que diga que a donde quiere viajar en bus? Si
## los han quitado todos, o conduces o compartes coche o te jodes.»
##
## A placeholder: no name of her own (shown as «La de la taquilla»), a plain look, the one line. The user will make her
## into somebody, or into something else, later.
##
## Two of them since the user, 9 Dec 2026 (the buses round the clock, «Que haya dos NPCs (parecido a los Correa) para la
## mañana y para la noche. Por el día la que hay es amable bien hablada y simpática, y abnegada. La de por la noche una
## punkarra un poco choni que habla con muchas faltas de respeto y como si te perdonase la vida. Que se queje mucho del
## turno de noche, porque no puede irse de fiesta»): «La de la taquilla» from 7:00 to 21:00 and «La del turno de noche»
## (id "taquinoche") from 21:00 to 7:00, each behind the window in her shift. Neither changes while you are inside.
##   - She is behind the window whenever the inside is there (it is always open: estacion_dentro.gd `open`), at its
##     clerk_spot looking clerk_h; you stand at client_spot, client_h.
##   - Until the inside is built, she is not anywhere.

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

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("taquillera", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.still = true
	n.away = true
	n.visible = false
	n2 = G._make_npc("taquinoche", LOOK_NOCHE.duplicate(), "adult_f", _clerk_spot())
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

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if n == null or not is_instance_valid(n):
		return
	var d = _inside()
	var inside: bool = G.indoors and G.inside_of == d
	for c in [n, n2]:
		if c == null or not is_instance_valid(c):
			continue
		var here: bool = open() and shift_of(c)
		if here and (c.away or (c == n and G.paseos.back(c))) and not inside:      # (back from a walk with the shop shut: paseos.gd)
			var at := _clerk_spot()
			c.away = false
			c.visible = true
			c.p = at
			c.home = at
			c.h = float(d.clerk_h) if d.get("clerk_h") != null else c.h
			c.sync()
		elif not here and not inside and not c.away and not (c == n and G.paseos.take(c, G.paseos.door_of(d))):
			c.away = true
			c.visible = false

func talk(who) -> bool:
	if who == null or not (who.id == "taquillera" or who.id == "taquinoche"):
		return false
	if not G.stats.has(String(who.id)):
		G.stats[String(who.id)] = int(G.day_n)
		G.folk.meet(String(who.id))
	if G.get("autobuses") != null and G.autobuses.ticket(who):      # (the station restored: where to? autobuses.gd)
		return true
	G.say(who.shown_name(), Loc.t(String(who.id) + "_nada") if Loc.raw(String(who.id) + "_nada") != null else Loc.t("taquillera_line"), who.voice)
	return true
