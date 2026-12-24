extends RefCounted
## Each scene has a fixed first speaker and four alternating bubbles.
## Pair keys are alphabetical. The first speaker need not be.
const PAIRS := {
	"loli|ruz_padre": ["loli","loli_ruz"],
	"loli|ruz_madre": ["ruz_madre","loli_puri"],
	"loli|moda_amv": ["loli","loli_ana"],
	"loli|moda_aldonza": ["loli","loli_aldonza"],
	"boyo|chino": ["boyo","boyo_pilas"],
	"chiki|gachitas": ["gachitas","visita","gc_chiki","gc_chiki_rolls","gc_chiki_perra"],
	"gachitas|henry": ["gachitas","gc_henry","gc_henry_mandil"],
	"gachitas|paca": ["gachitas","pote","gc_paca"],
	"gachitas|maximiliano": ["maximiliano","maxicome","gc_maximiliano"],
	"gachitas|saturnino": ["saturnino","pato","gc_saturnino"],
	"mariajo|sinai_padre": ["mariajo","siesta","ronquidos"],
	"miriam|sinai_hijo": ["miriam","polo"],
	"abraham|victoria_heredia": ["victoria_heredia","partida"],
	"ruz_hijo|victoria_heredia": ["ruz_hijo","toalla"],
	"ruz_hija|ruz_hijo": ["ruz_hija","hermana"],
	"ruz_madre|ruz_padre": ["ruz_madre","cata"],
	"mariajo|ruz_madre": ["ruz_madre","sombra"],
	"chiki|luis": ["luis","persiana"],
	"josefa|paca": ["josefa","audio"],
	"maruja|pili": ["pili","secreto","medias"],
	"izan_pre|ruben_macros": ["izan_pre","pesas"],
	"jonathan|moha": ["jonathan","cuesta_rula","aparcamiento_patin","gasto_patin","ruido"],
	"felisa_tesorera|toni_pato": ["toni_pato","largos"],
	"maximiliano|saturnino": ["saturnino","reclamo"],
	"koke|xandro": ["koke","taxi"],
	"diurno|nocturno": ["diurno","turno"],
	"alberto|alcalde": ["alberto","bache"],
	"henry|luis": ["henry","clientela"],
}
const LOCAL := ["pan","banco","persianas","medias","hora","silla","perro","recado","secreto","cola"]
const NEWS := {
	"pisto":["gachitas","chiki"],
	"puente":["alberto","alcalde"], "movil":["josefa"], "olivas":["paca"],
	"toalla_heredia":["mariajo","ruz_madre"], "perdices":["saturnino"],
	"mototruca":["jonathan"], "paseito":["maximiliano"], "hermanos_noria":["facundo","raimundo"]
}
const GACHITAS_STREET := {
	"kid":["gc_pan_kid","gc_perra_kid"],
	"young":["gc_foto_young","gc_directo_young"],
	"adult":["gc_taper_adult","gc_silla_adult","invitacion"],
	"old":["gc_ajos_old","gc_pan_old"],
}
const VOICES := {
	"loli":"loli_aceite",
	"boyo":"boyo_cambio","vasile":"euro","edut":"cabras","chino":"tienda","alcalde":"instancia",
	"ruz_padre":"cortesia","ruz_madre":"cortesia","ruz_hijo":"cortesia","ruz_hija":"bronca",
	"mariajo":"marido","sinai_padre":"sueno","victoria_heredia":"pasota","abraham":"nivel"
}

var recent: Array = []
var last := {}

func snub(key: String, stats: Dictionary) -> bool:
	return key in ["alberto|alcalde","henry|luis"] or (key == "mariajo|ruz_madre" and not _known(stats,"toalla_heredia"))

func _known(stats: Dictionary, id: String) -> bool:
	return id in stats.get("chismes_pool",[]) or stats.get("chismes",[]).any(func(item): return item.id == id)

# Read the actual queue without spending a single chance of a player greeting.
func news(stats: Dictionary, a: String, b: String) -> Array:
	var fresh := []
	var past := []
	for id in NEWS:
		if a in NEWS[id] or b in NEWS[id]:
			continue
		if id in stats.get("chismes_pool",[]):
			past.append(id)
		elif _known(stats,id):
			fresh.append(id)
	return past if fresh.is_empty() else fresh

func _pick(options: Array, key: String) -> String:
	var pool := options.filter(func(id): return id != last.get(key))
	if pool.is_empty():
		pool = options
	var unseen := pool.filter(func(id): return id not in recent)
	return (pool if unseen.is_empty() else unseen).pick_random()

func choose(c: Dictionary, key: String, g) -> void:
	var a = c.a
	var b = c.b
	var topic := ""
	var first = a
	if PAIRS.has(key):
		var row: Array = PAIRS[key]
		first = a if a.id == row[0] else b
		topic = _pick(row.slice(1),key)
		if key == "mariajo|ruz_madre" and _known(g.stats,"toalla_heredia"):
			topic = "merienda"
	elif a.id == "gachitas" or b.id == "gachitas":
		# The four older pairings above keep their own opening speakers.
		# For everyone else the cook opens, even if the other has a VOICES entry.
		first = a if a.id == "gachitas" else b
		var other = b if first == a else a
		topic = "gc_" + other.id
		if other.id == "" or not Loc.TX.has("cruce_" + topic):
			topic = _pick(GACHITAS_STREET.get(other.age_group,GACHITAS_STREET.adult),key)
	else:
		for n in [a,b]:
			if VOICES.has(n.id):
				topic = VOICES[n.id]
				first = n
				break
		if topic == "" and (a.age_group == "kid" or b.age_group == "kid"):
			first = a if a.age_group == "kid" else b
			topic = _pick(["balon","caramelo"],key)
		if topic == "" and (a.age_group == "young" or b.age_group == "young"):
			first = a if a.age_group == "young" else b
			topic = _pick(["movil_roto","aura"],key)
		if topic == "":
			var market = g.eventos.get_event("mercao")
			var events := news(g.stats,a.id,b.id)
			if market != null and market.open():
				events.append("mercao")
			if not events.is_empty() and randf() < 0.4:
				topic = _pick(events,key)
			if topic == "" or topic == last.get(key) or topic in recent:
				topic = _pick(LOCAL,key)
	if first == b:
		c.a = b
		c.b = a
	last[key] = topic
	recent.append(topic)
	if recent.size() > 5:
		recent.pop_front()
	c.topic = topic
	c.scripted = Loc.t("cruce_" + topic)
