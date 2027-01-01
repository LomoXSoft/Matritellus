extends RefCounted
## Retail goods share inventory IDs with Tuesday errands when they refer to
## the very same object. Story deliveries (Josefa, Javi) keep separate IDs.
const STALLS := {
	"fruta": ["m_melocoton","m_naranja","m_tomate","m_manzana","m_platano","m_uvas","m_fresa"],
	"verdura": ["m_acelgas","m_tomate","m_espinaca","m_pimientos","m_ajo","m_cebolla","m_patata","m_calabacin","m_zanahoria","m_champi"],
	"bacalao": ["m_bacalao","m_aceitunas"],
	"churros": ["m_churros","m_porra","m_chocolate"],
	"helados": ["m_helado","m_polo","m_horchata"],
	"bocadillos": ["m_lomo","m_panceta","m_bocachorizo","m_barra","m_fritas","m_pincho"],
	"pollos": ["m_pollo","m_medio"],
	"quesos": ["m_queso","m_chorizo"],
	"frutos_secos": ["m_pipas","m_quicos","m_cacahuetes","m_garrapinas","m_gominolas","m_piruleta"],
	"melones": ["m_melon","m_sandia"],
	"dulces": ["m_rosquillas","m_torta","m_mantecao","m_flor","m_miel","m_cruasan","m_tableta","m_magdalena"],
	"aceitunas": ["m_aceitunas","m_berenjena","m_aceite"],
	"especias": ["m_pimenton","m_comino","m_te","m_curcuma","m_ras"],
	"flores": ["m_geranio","m_claveles","m_albahaca","m_cactus"],
	"juguetes": ["m_oso","m_pelota","m_muneca","m_agua","m_patito","m_consola","m_baraja","m_bolido","m_tractor","m_domino"],
	"ropa_nino": ["m_chandal"],
	"bragas": ["m_bragas","m_bragas4","m_pijama"],
	"menaje": ["m_sarten","m_cubo","m_olla","m_mortero","m_rodillo"],
	"telas": ["m_tela","m_hule"],
	"merceria": ["m_cremallera","m_hilo","m_tijeras","m_cinta"],
	"cinturones": ["m_cinturon","m_bolso"],
	"bolsos": ["m_bolso","m_monedero"],
	"calcetines": ["m_calcetines"],
	"mantas": ["m_manta"],
	"vino": ["vino"],
	"animales": ["galletas_perro","m_pienso"],
	"estraperlo": ["cajetilla"],
	"alfombras": ["m_alfombra","m_babuchas"],
}
## The twelve errand prices come from Recao.GOODS. Established market
## prices for tobacco, biscuits and wine are calculated by Mercao.price.
const GREENS := ["m_tomate","m_pimientos","m_cebolla","m_ajo","m_patata","m_calabacin","m_melocoton","m_naranja","m_acelgas","m_espinaca","m_manzana","m_platano","m_uvas","m_fresa","m_zanahoria","m_champi"]
const GROCERIES := ["m_huevos","m_almortas","m_chorizo","m_queso","m_pimenton","m_aceitunas","m_bacalao","m_miel","m_aceite","m_barra"]
const NIGHT := ["m_cruasan","m_tableta","m_magdalena","m_piruleta","m_fritas"]
const BAZAAR := ["m_mortero","m_rodillo","m_patito","m_pinceles","m_cuaderno","m_consola","m_raqueta","m_pala","m_baraja","m_libros","m_bolido","m_tractor","m_domino"]
const PRICES := {
	"m_manzana": 1, "m_platano": 1, "m_uvas": 3, "m_fresa": 1,
	"m_zanahoria": 1, "m_champi": 1, "m_miel": 5, "m_aceite": 7,
	"m_barra": 1, "m_cruasan": 2, "m_tableta": 3, "m_magdalena": 2,
	"m_piruleta": 1, "m_fritas": 2, "m_pincho": 3, "m_mortero": 6,
	"m_rodillo": 4, "m_patito": 3, "m_pinceles": 5, "m_cuaderno": 2,
	"m_consola": 15, "m_raqueta": 12, "m_pala": 14, "m_baraja": 3,
	"m_libros": 6, "m_bolido": 7, "m_tractor": 8, "m_domino": 4,
	"m_cebolla": 1, "m_ajo": 1, "m_patata": 2, "m_calabacin": 2, "m_huevos": 3, "m_almortas": 3,
	"m_espinaca": 2,
	"m_pimientos": 3,
	"m_cacahuetes": 2,
	"m_garrapinas": 3,
	"m_gominolas": 2,
	"m_bocachorizo": 4,
	"m_chocolate": 2,
	"m_horchata": 2,
	"m_te": 2,
	"m_mantecao": 2,
	"m_flor": 3,
	"m_cactus": 2,
	"m_muneca": 6,
	"m_agua": 3,
	"m_tijeras": 4,
	"m_cinta": 2,
	"m_cubo": 3,
	"m_olla": 15,
	"m_pienso": 4,
	"m_curcuma": 2,
	"m_ras": 3,
	"m_babuchas": 6,
	"m_melocoton": 4,
	"m_naranja": 3,
	"m_tomate": 2,
	"m_churros": 4,
	"m_porra": 2,
	"m_helado": 4,
	"m_polo": 2,
	"m_lomo": 4,
	"m_panceta": 4,
	"m_pollo": 4,
	"m_medio": 2,
	"m_queso": 4,
	"m_chorizo": 5,
	"m_pipas": 4,
	"m_quicos": 2,
	"m_melon": 4,
	"m_sandia": 3,
	"m_rosquillas": 4,
	"m_torta": 3,
	"m_aceitunas": 4,
	"m_berenjena": 3,
	"m_geranio": 2,
	"m_albahaca": 2,
	"m_oso": 8,
	"m_pelota": 3,
	"m_chandal": 3,
	"m_bragas": 3,
	"m_bragas4": 5,
	"m_pijama": 7,
	"m_tela": 2,
	"m_hilo": 2,
	"m_comino": 2,
	"m_monedero": 5,
}
const MEALS := [
	"m_manzana","m_platano","m_uvas","m_fresa","m_zanahoria","m_champi","m_miel","m_barra","m_cruasan","m_tableta","m_magdalena","m_piruleta","m_fritas","m_pincho",
	"gaseosa","m_espinaca","m_pimientos","m_cacahuetes","m_garrapinas","m_gominolas","m_bocachorizo","m_chocolate","m_horchata","m_te","m_mantecao","m_flor","m_melocoton","m_naranja","m_tomate","m_churros","m_porra","m_helado","m_polo","m_lomo","m_panceta","m_pollo","m_medio","m_queso","m_chorizo","m_pipas","m_quicos","m_melon","m_sandia","m_rosquillas","m_torta","m_aceitunas","m_berenjena","m_acelgas","m_bacalao"]
const HOME := ["m_geranio","m_albahaca","m_oso","m_pelota","m_alfombra","m_claveles","m_cactus","m_muneca"]
const ATLAS := {"m_espinaca":"m_acelgas","m_bocachorizo":"bocata","m_curcuma":"m_pimenton","m_ras":"m_pimenton","m_pienso":"galletas_perro","m_pollo":"pollo","m_medio":"medio","m_bragas":"bragas","m_bragas4":"bragas","m_lomo":"bocata","m_panceta":"bocata","m_comino":"m_pimenton"}

static func effect(id: String) -> String:
	if id in ["m_cebolla","m_ajo","m_patata","m_calabacin","m_huevos","m_almortas"]:
		return "gc_ingredient"
	if id in MEALS:
		return "puesto_eat"
	if id in HOME:
		return "puesto_home"
	if id == "galletas_perro":
		return "puesto_dog"
	if id.begins_with("m_"):
		return "puesto_trade"
	return ""
