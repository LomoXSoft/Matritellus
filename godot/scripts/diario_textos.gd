extends RefCounted
## Only the facts are saved. The front page and the archive read the current language.
## Section, scene and inset portrait.
const NEWS := {
	"aceite": ["m1", "almuerzo", ""],
	"oil": ["m1", "botella", ""],
	"time": ["m1", "motin", ""],
	"velatorio": ["m2", "camposanto", "maruja"],
	"movil": ["d1_m1", "plaza", "josefa"],
	"puente": ["d1_m2", "plaza", "alberto"],
	"herencia": ["reg_herencia", "casa", "paca"],
	"vizum": ["reg_vizum", "plaza", "josefa"],
	"koke": ["koke_story_title", "noche", "koke"],
	"xandro": ["xandro_story_title", "noche", "xandro"],
	"eco": ["eco_title", "plaza", "ecoletas"],
	"estacion": ["est_title", "estacion", "alberto"],
	"juani": ["ju_title", "camposanto", "juani"],
	"careta": ["careta_title", "plaza", "eusebio"],
	"trapos": ["trapos_title", "aparador", "eufrasia"],
	"descansemos": ["qp_title", "plaza", ""],
	"rosco": ["ro_title", "archivo", ""],
	"coartadas": ["co_title", "plaza", ""],
	"autos": ["au_title", "autos", ""],
	"olivas": ["ol_title", "olivas", ""],
	"archivo": ["ar_title", "archivo", ""],
	"sintrom": ["sin_title", "sintrom", ""],
	"mazo": ["mazo_title", "costura", ""],
	"menu": ["josefa_menu_title", "plaza", "josefa"],
	"luis": ["luis_title", "noche", "luis"],
	"recress": ["rec_title", "recress", "katakumba"],
	"ajedrez": ["aj_title", "plaza", "alcalde"],
	"tomasa": ["tomasa_title", "plaza", "tomasa"],
	"pili": ["pili_title", "plaza", "pili"],
	"bragas": ["bragas_title", "plaza", "josefa"],
	"pintadas": ["chiki_title", "noche", "chiki"],
	"casa": ["casa_title", "casa", "paca"],
	"rey_bomba": ["vs_bomb", "verano_bomba", ""],
	"toalla_heredia": ["vs_towel", "verano_familias", ""],
	"nadie": ["ns_title","camposanto",""],
	"asuntos": ["as_titulo", "asuntos", ""],
	"palmos": ["palmos_titulo", "palmos", ""],
	"petanca": ["petanca_titulo", "petanca", ""],
	"hermanos_noria": ["noria_titulo", "del_alamo", ""],
	"jamon": ["ham_title", "plaza", "henry"],
	"recao": ["recao_title", "plaza", "josefa"],
	"trabajos": ["di_jobs", "plaza", "faenas"],
	"javi": ["reg_javi", "plaza", "javi"],
	"box": ["mg_box", "noche", "vip"],
	"riña": ["mg_jamon", "plaza", "henry"],
	"tablero": ["mg_ajedrez", "plaza", "alcalde"],
	"taxi": ["mg_kokas", "noche", "koke"],
	"carrera": ["reg_carreras", "noche", "xandro"],
	"apuestas": ["mg_apuestas", "plaza", "cuartos"],
	"maquina": ["reg_recress_juegos", "recress", "katakumba"],
	"perchos": ["di_match", "plaza", ""]
}
const OIL := {
	1: "di_story_aceite1", 2: "di_story_aceite2", 3: "di_story_aceite3",
	4: "di_story_aceite4", 5: "di_story_aceite5", 6: "di_story_aceite6"
}
## Chapters with their own news, report, caption and quote keys, followed by the speaker.
const FEATURES := {
	"descansemos": ["qp", "n_maruja"], "rosco": ["ro", "n_justi"], "coartadas": ["co", "n_alcalde"],
	"autos": ["au", "n_koke"], "olivas": ["ol", "n_paca"], "archivo": ["ar", "n_maruja"],
	"sintrom": ["sin", "n_genaro"]
}

static func failed(id: String) -> bool:
	return id in ["oil","time"]

static func _story_key(issue: Dictionary) -> String:
	if issue.id=="nadie": return "di_story_nadie_"+str(issue.get("final","a"))
	if issue.id == "aceite":
		return OIL[int(issue.n)]
	if issue.id == "mazo" and issue.get("previa", false):
		return "di_story_previa"
	return "di_story_rina" if issue.id == "riña" else "di_story_" + String(issue.id)

static func _title(issue: Dictionary) -> String:
	var id := String(issue.id)
	if failed(id):
		return Loc.t("fail_" + id + "_t")
	if FEATURES.has(id):
		return Loc.t(FEATURES[id][0] + "_news")
	return Loc.t(_story_key(issue))[0]

static func headline(issue: Dictionary) -> String:
	# The archive wraps to its own width, independently of the front page.
	return _title(issue).replace("\n", " ")

static func article(issue: Dictionary) -> Dictionary:
	var id := String(issue.id)
	var row: Array = NEWS[id]
	var section: String = Loc.t(row[0])
	var text := {"scene":row[1], "person":row[2], "section":section, "bad":failed(id)}
	if failed(id):
		text.title = _title(issue)
		text.lead = Loc.t("di_" + id + "_lead")
		text.body = Loc.t("fail_" + id)
		text.caption = Loc.t("di_" + id + "_photo")
		text.quote = Loc.t("di_" + id + "_quote")
		text.credit = Loc.t("di_" + id + "_credit")
		return text

	if id=="nadie":
		text.scene = "nadie_"+str(issue.get("final","a"))
	text.lead = Loc.t("mission_done")
	if FEATURES.has(id):
		var prefix: String = FEATURES[id][0]
		text.title = _title(issue)
		text.body = Loc.t(prefix + "_report")
		if id == "sintrom":
			var quotes: String = {"en":"“%s”", "ja":"「%s」", "fr":"« %s »"}.get(Loc.lang, "«%s»")
			text.quote = quotes % Loc.t("sin_worm")[0]
		else:
			text.quote = Loc.t(prefix + "_quote")
		text.caption = Loc.t(prefix + "_caption")
		text.credit = Loc.t(FEATURES[id][1])
		return text

	# Headline, report, pull quote and (when supplied) photo caption and attribution.
	var story: Array = Loc.t(_story_key(issue))
	if id == "mazo" and issue.get("previa", false):
		story = story + Loc.t("di_story_mazo").slice(2)
	if id == "aceite":
		var n := int(issue.n)
		text.lead = Loc.t("di_full" if n == 6 else "di_some") % n
	var title: String = story[0]
	text.title = title.to_upper() if "\n" in title else title
	text.body = story[1]
	text.quote = story[2]
	text.caption = story[3] if story.size() > 3 else section
	text.credit = story[4] if story.size() > 4 else Loc.t("di_staff")
	return text
