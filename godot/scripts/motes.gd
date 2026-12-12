extends RefCounted
## Motes con historia (the user, 12 Dec 2026: «A veces los apodos de pueblo tienen muy mala ostia. Como el Sobaborricos
## porque le pillaron de pequeño tocándole el pene a un burro, La Gacela porque es coja, Bocamiel porque dice muchos
## tacos»; the children cruel too, «los críos en los pueblos no se cortan»; what is of the body, seen; a page in the
## Agenda). guion/motes.md has them all.
##
## Loc "motes_<voice>" runs beside "nombres_<voice>", index for index: [] for a name with no story, or
## [[what a neighbour tells you of it], [what the one with the nickname snaps back]]. A language whose list is not as
## long as the Spanish's falls back to the Spanish, index for index. SE_VE: the nicknames that show on the body.
## game.gd: spawn_neighbour dresses the look (dress), _chat has them told and snapped (_mote_talk), and the Agenda's
## "com_motes" page lists the stories you have been told (stats "motes": "voice:index" → true).

const VOICES := ["old_m", "old_f", "adult_m", "adult_f", "kid", "kid_f"]
const SE_VE := {"old_m:12": "muleta", "old_f:5": "barriga", "old_f:31": "parche", "adult_m:9": "parche",
	"adult_m:12": "vendaje", "adult_m:26": "barriga", "adult_f:3": "muleta", "adult_f:7": "barriga", "kid:2": "barriga"}
const TELL := 0.35         # a neighbour with one of them close by tells you the story, so often
const SNAP := 0.3          # the one with the nickname snaps back, so often
const NEAR := 16.0         # how close by (m)
const RETELL := 0.25       # a story you already know, told again, so often (of the times it would be)
const BELLY := 1.42        # the build of a nickname for a belly

## a name's story in the language being played: [] or [[told], [snapped]]
static func story(voice: String, i: int) -> Array:
	var k := "motes_" + voice
	if i < 0 or not Loc.TX.has(k):
		return []
	var es: Array = Loc.TX[k]["es"]
	if i >= es.size() or (es[i] as Array).is_empty():
		return []
	var here = Loc.t(k)
	if here is Array and (here as Array).size() == es.size() and here[i] is Array and (here[i] as Array).size() == 2:
		return here[i]
	return es[i]

static func body(voice: String, i: int) -> String:
	return String(SE_VE.get("%s:%d" % [voice, i], ""))

## the look of one whose nickname shows: a belly, or a crutch, a patch, a bandaged hand (chara.gd "mote_se_ve")
## (a copy; one that wore another's crutch, the driver of a car getting out with a new name, takes it off)
static func dress(look: Dictionary, voice: String, i: int) -> Dictionary:
	var se := body(voice, i)
	var l: Dictionary = look.duplicate()
	l.erase("mote_se_ve")
	if se == "barriga":
		l["build"] = maxf(float(l.get("build", 1.0)), BELLY)
	elif se != "":
		l["mote_se_ve"] = se
	return l

## every name that has a story: ["voice", index] pairs, in the lists' order
static func all() -> Array:
	var out: Array = []
	for v in VOICES:
		var es: Array = Loc.TX.get("motes_" + v, {}).get("es", [])
		for i in range(es.size()):
			if not (es[i] as Array).is_empty():
				out.append([v, i])
	return out

static func id(voice: String, i: int) -> String:
	return "%s:%d" % [voice, i]
