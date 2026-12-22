extends RefCounted
## Marciano (the user, 21 November 2026, through Pretil, who builds the café and its alley): "Enfrente habrá un NPC
## con bigote, hermoso, y peinado tupé negro que se llamará Marciano. De momento será solo un NPC que hablará que los
## jóvenes de hoy no tienen ni idea de lo que es una verdadera fiesta, y hablará de las locuras de los 80 y la ruta del
## bacalao."
##
##   He keeps his place opposite the Rize until a night at Cavernas. The same
##   neighbour takes a guest spot on the dance floor and keeps his story order.

const LOOK := {
	"top": 1, "shirt": 0x5b3a6e, "skin": 0xe8b98f, "hair": 0x141210, "hair_style": 8, "face": 4, "brows": 1,
	"eyes": 0, "eye_color": 0x2a1c14, "glasses": 0, "scale": 0.98, "build": 1.3, "hat": "", "pendant": 3,
}

var G
var n
var _i := 0
var dance := {}  # Separate from the anonymous crowd, which is deleted at closing.

func setup(game) -> void:
	G = game
	var c = G.world.get("rize") if G.get("world") != null else null
	if c == null or not (c.get("marciano_spot") is Vector2):
		return
	n = G._make_npc("marciano", LOOK.duplicate(), "adult_m", c.marciano_spot)
	n.still = true
	n.home = c.marciano_spot
	if c.get("marciano_h") != null:
		n.h = float(c.marciano_h)
	n.sync()

func sync_venue(hall, force: bool) -> void:
	if not is_instance_valid(n) or n.away or n.state not in ["idle", "walk"]:
		return
	if G.rondas._talking(n) or G.paseos.corrillo_with(n):
		return
	# Marciano keeps the regular weekend schedule even when Golismeo opens the doors all week.
	var visit: bool = hall.on and hall.open(true) and hall.dentro != null and not G.rondas.wanted(n)
	if visit == (not dance.is_empty()):
		return
	var cafe = G.world.rize
	var to: Vector2 = cafe.marciano_spot
	var facing: float = cafe.marciano_h
	if visit:
		var spots: Array = hall.unique_spots()
		if spots.is_empty():
			return
		to = spots.front()
		var decks: Vector2 = hall.dentro.dj_spot
		facing = atan2(decks.x - to.x, decks.y - to.y)
	if not force and ((G.indoors and is_same(G.inside_of, hall.dentro)) or G.sees(n.p) or G.sees(to)):
		return
	# The interior is off the street graph. Never send him there on foot.
	G.paseos.untether(n)
	G.paseos.settle(n)
	n.hand_at = null
	n.inner.rotation.z = 0.0
	n.h = facing
	G.rondas._move(n, to, true, true)
	dance = {"n":n, "h":facing, "ph":0.0, "sway":0.32, "arm":true, "jump":false, "last":0} if visit else {}

func talk(who) -> bool:
	if who == null or who.id != "marciano":
		return false
	if G.folk.amistad.chat(who): return true
	var pool: Array = Loc.t("marciano_talk")
	G.say(who.shown_name(), pool[_i % pool.size()], who.voice, null, who)
	_i += 1
	G.folk.meet("marciano")
	return true
