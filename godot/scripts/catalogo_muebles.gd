extends RefCounted
const Home = preload("res://scripts/ajuar.gd")
## Stable IDs, name, model, price, width and depth in half metres, finish and trim.
const MARKET := {
	"m_cactus":["Cactus","Cactus","cactus",2,1,1,0x56984a,0xd66a33],
	"m_muneca":["Muñeca de trapo","Rag doll","doll",6,1,1,0xbc4d59,0xffd5a5],
	"m_geranio":["Geranio","Geranium","pot",2,1,1,0xe73947,0xb45630],
	"m_albahaca":["Albahaca","Basil","pot",2,1,1,0x6daa38,0x357383],
	"m_claveles":["Jarrón de claveles","Carnation vase","pot",6,1,1,0xf1789b,0x426aa0],
	"m_alfombra":["Alfombra del mercao","Market rug","rug",20,4,3,0x96403a,0xffd999],
	"m_oso":["Oso de peluche","Teddy bear","bear",8,1,1,0xbb743f,0xf6d8a1],
	"m_pelota":["Pelota de colores","Striped ball","ball",3,1,1,0xe85044,0xffcb50],
}
const HEIRLOOMS := {
	"banco_angelus":["Banco de pensar de Ángelus","Ángelus’ thinking bench","bench",0,3,1,0xb57740,0x18453e],
	"serijo":["Serijo de esparto","Esparto stool","pouf",0,1,1,0xc99245,0x71412d],
	"esterilla":["Estera de pleita","Woven mat","rug",0,3,2,0xd5a257,0x993d31],
	"espuerta":["Espuerta de esparto","Esparto basket","basket",0,1,1,0xc89142,0x865330],
	"manta":["Mantita de cuadros de abuela","Granny square blanket","blanket",0,1,1,0x2a9d8f,0xf8f8f8],
	"tapete":["Tapete de ganchillo","Crochet doily","crochet",0,1,1,0x2a9d8f,0xf8f8f8],
	"posavasos":["Posavasos de pleita","Woven coaster","coaster",0,1,1,0xd9a45a,0x964832],
	"copa_padel":["Subcampeón de pádel","Padel runner-up","trophy",0,1,1,0xc6deec,0x522645],
	"copa_petanca":["Copa municipal de petanca","Town pétanque cup","trophy",0,1,1,0xeeb53c,0x603827],
	"aparador_eufrasia":["Aparador de la Eufrasia","Eufrasia’s sideboard","chest",0,3,1,0x86412a,0x472818],
	"sillon_eufrasia":["Sillón de la Eufrasia","Eufrasia’s wing chair","wing",0,2,2,0x7c3f33,0x5f3027],
	"comoda_eufrasia":["Cómoda de la Eufrasia","Eufrasia’s chest of drawers","chest",0,2,1,0x7a5236,0x4a2e1c],
	"lampara_eufrasia":["Lámpara de la Eufrasia","Eufrasia’s lamp","tablelamp",0,1,1,0xe9dcb4,0xb99a55],
	"tele_eufrasia":["Tele de la Eufrasia","Eufrasia’s telly","telly",0,2,1,0x6f3d28,0x2b2622],
}
## Wall pieces take no floor space. Only La Chiki sells originals, one per day.
const PAINTINGS := ["ch_croqueta","ch_molino","ch_silla","ch_farola","ch_carro","ch_patos","ch_berlin",
	"ch_monda","ch_gachas","ch_vareo","ch_patatas","ch_fresca","ch_vacio","ch_tute"]
const CANVAS := [1.27,0.782]
const PORTRAITS := ["ch_clasico","ch_pop","ch_expresion","ch_abstracto"]
const FAMILY := "ch_familia"
const FRAMED := PORTRAITS + [FAMILY]
const WALL := {
	"boda":["Hasta que la hipoteca nos separe","Till mortgage do us part","painting",0,2,1,0x713a25,0xe5a44b],
	FAMILY:["Los cuatro","The four of us","painting",0,2,1,0x552c31,0xecbd6a],
	"ch_clasico":["Retrato clásico","Classic portrait","painting",35,2,1,0x713a25,0xe5a44b],
	"ch_pop":["Retrato pop","Pop art portrait","painting",40,2,1,0x20272e,0xf5c853],
	"ch_expresion":["Retrato expresionista","Expressionist portrait","painting",45,2,1,0x212945,0xd99048],
	"ch_abstracto":["Retrato abstracto","Abstract portrait","painting",50,2,1,0x612e24,0xf5d696],
	"ch_croqueta":["Mi gordita","My sweet girl","painting",38,2,1,0x713a25,0xe5a44b],
	"ch_silla":["Soledad contemporánea","Modern solitude","painting",18,2,1,0x713a25,0xe5a44b],
	"ch_carro":["Capitalismo tardío","Late capitalism","painting",24,2,1,0x713a25,0xe5a44b],
	"ch_berlin":["Berlín, 2019","Berlin, 2019","painting",15,2,1,0x713a25,0xe5a44b],
	"ch_gachas":["El amor en tiempos del colesterol","Love in the Time of Cholesterol","painting",45,2,1,0x713a25,0xe5a44b],
	"ch_patatas":["Raíces","Roots","painting",20,2,1,0x713a25,0xe5a44b],
	"ch_vacio":["El vacío IV","The Void IV","painting",8,2,1,0x713a25,0xe5a44b],
	"ch_molino":["El molino del Tío Gerardo","Uncle Gerardo’s windmill","painting",42,2,1,0x713a25,0xe5a44b],
	"ch_farola":["La Farola, de noche","La Farola by night","painting",34,2,1,0x713a25,0xe5a44b],
	"ch_patos":["Los dueños del estanque","Lords of the pond","painting",29,2,1,0x713a25,0xe5a44b],
	"ch_monda":["La monda del azafrán","Picking saffron threads","painting",40,2,1,0x713a25,0xe5a44b],
	"ch_vareo":["A la aceituna","Olive harvest","painting",36,2,1,0x713a25,0xe5a44b],
	"ch_fresca":["A la fresca","Out in the evening air","painting",32,2,1,0x713a25,0xe5a44b],
	"ch_tute":["La última mano","The last hand","painting",26,2,1,0x713a25,0xe5a44b],
	"espejo_eufrasia":["Espejo de la Eufrasia","Eufrasia’s mirror","mirror",0,2,1,0x86412a,0xb7d4da],
	"reloj_eufrasia":["Reloj de la Eufrasia","Eufrasia’s clock","clock",0,1,1,0x744026,0xfff0d7],
	"billete_enmarcado":["Medio billete enmarcado","Framed half banknote","frame",0,1,1,0x9a6a2e,0x8f6fae],
}
## ...how high its foot hangs, and how tall it is
const HUNG := {"espejo_eufrasia":[1.25,0.8],"reloj_eufrasia":[1.45,0.74],"billete_enmarcado":[1.5,0.34],
	"boda":CANVAS,FAMILY:CANVAS,"ch_clasico":CANVAS,"ch_pop":CANVAS,"ch_expresion":CANVAS,"ch_abstracto":CANVAS,
	"ch_croqueta":CANVAS,"ch_silla":CANVAS,"ch_carro":CANVAS,"ch_berlin":CANVAS,"ch_gachas":CANVAS,"ch_patatas":CANVAS,"ch_vacio":CANVAS,
	"ch_molino":CANVAS,"ch_farola":CANVAS,"ch_patos":CANVAS,"ch_monda":CANVAS,"ch_vareo":CANVAS,"ch_fresca":CANVAS,"ch_tute":CANVAS}
## The furniture that would cover it: pieces with a flat back, taller than the lowest thing hung
const TALL := {"armario":2.13,"nevera":1.85,"platos":1.95,"libreria":1.9,"cubos":1.415,"nacar":1.88,"forja":1.43,"serena":1.7}
## Small things that may stand on other furniture (the user, 25 Dec 2026: «que objetos pequeños se puedan poner encima de
## mesillas, aparadores, mesas...»).
const SMALL := ["manta","tapete","posavasos","m_cactus","m_muneca","m_geranio","m_albahaca","m_claveles","m_oso","m_pelota","copa_petanca","copa_padel","lampara_eufrasia","tele_eufrasia","na_flor","na_velas","na_portal"]
## One blanket per seat back. Tabletops remain available to small objects.
static func supports(sku: String,host: String) -> bool:
	if sku=="manta":
		return host in ["sillon_eufrasia","sofa_casa","butaca_casa"] or (ITEMS.has(host) and ITEMS[host][2] in ["sofa","armchair"])
	return sku in SMALL and TOPS.has(host)

## ...and what they stand on: how high its top is, how many places across and deep, how far apart, and the middle of them
const TOPS := {
	"tele":[0.447,3,2,0.47,0.45,0,0],"centro":[0.447,2,1,0.46,0,0,0],"auxiliar":[0.594,1,1,0,0,0,0],"marmol":[0.594,2,2,0.42,0.42,0,0],
	"arcón":[0.535,3,1,0.48,0,0,0],"zapatos":[0.88,2,1,0.46,0,0,0],"cajones":[0.88,2,1,0.46,0,0,0],"lacada":[0.88,3,1,0.48,0,0,0],
	"aparador":[0.88,4,1,0.48,0,0,0],"aparador_eufrasia":[0.88,3,1,0.48,0,0,0],"comoda_eufrasia":[0.88,2,1,0.46,0,0,0],"nogal":[0.814,4,1,0.48,0,0,0],"cubos":[1.412,3,1,0.48,0,0,0],
	"mesilla":[0.55,1,1,0,0,0.09,-0.09],"mesa_casa":[0.74,2,2,0.43,0.43,0,0],"comedor":[0.77,3,2,0.47,0.43,0,0],"mesa_salon":[0.4,2,1,0.48,0,0,0],
	"mesa_estudio":[0.4,2,1,0.44,0,0,0],"escritorio":[0.76,1,2,0,0.4,-0.6,0],"baul_casa":[0.55,2,1,0.5,0,0,0]
}
# Only used to render the window. It cannot appear in stock or saved inventory.
const WINDOW_SOFA := ["Sofá de Tulio","Tulio’s sofa","sofa",0,4,2,0xb78056,0xd1dfc5]
const ITEMS := {
	"turquesa":["Sofá turquesa","Teal sofa","sofa",185,5,2,0x59878d,0xe3aa52],
	"ceniza":["Sofá ceniza","Ash sofa","sofa",145,4,2,0x767479,0xe9dfc6],
	"tejano":["Sofá vaquero","Denim sofa","sofa",125,3,2,0x455b85,0xf2ba62],
	"cocina":["Silla de cocina","Kitchen chair","chair",16,1,1,0x6a7480,0xcaa174],
	"coral":["Silla coral","Coral chair","chair",19,1,1,0xbd5e46,0x733c24],
	"enea":["Silla de enea","Rush chair","chair",25,1,1,0xe4c26a,0x98603a],
	"tele":["Mesa de televisión","TV table","table",44,3,2,0xcaa174,0x76513b],
	"centro":["Mesa de centro","Coffee table","table",52,2,1,0x75513b,0x2b343a],
	"arcón":["Arcón de pino","Pine chest","chest",76,3,1,0xc89055,0x824529],
	"lectura":["Flexo de pie","Reading lamp","lamp",32,1,1,0xffcb65,0x374555],
	"auxiliar":["Mesita auxiliar","Side table","round",28,1,1,0xdfb57b,0x9f653a],
	"azul":["Puf azul","Blue pouffe","pouf",22,1,1,0x4267ae,0x243967],
	"oliva":["Cama Oliva","Olive bed","bed",190,4,5,0x84965d,0xbf915a],
	"infantil":["Cama juvenil","Junior bed","bed",99,2,4,0x5691b2,0xe3c68c],
	"cobre":["Cama Cobre","Copper bed","bed",155,3,4,0xc8744e,0x744831],
	"banco":["Banco de recibidor","Hall bench","bench",62,3,1,0xd39844,0x975e32],
	"zapatos":["Zapatero","Shoe cabinet","chest",79,2,1,0xdcc29b,0x7d5535],
	"cajones":["Cajonera","Drawer unit","chest",65,2,1,0x64819a,0xbb976a],
	"bosque":["Silla Bosque","Forest chair","chair",95,1,1,0x21544f,0xb38a51],
	"lino":["Silla de lino","Linen chair","chair",72,1,1,0xe7d2ab,0x855539],
	"vino":["Silla de terciopelo","Velvet chair","chair",110,1,1,0x913e54,0xbd975c],
	"cuero":["Butaca de cuero","Leather armchair","armchair",265,2,2,0xbd6d4b,0xecce8e],
	"marfil":["Butaca marfil","Ivory armchair","armchair",315,2,2,0xe9d8bd,0x61877a],
	"petroleo":["Butaca petróleo","Petrol armchair","armchair",380,2,2,0x275662,0xcc955c],
	"jade":["Sofá Jade","Jade sofa","sofa",680,5,2,0x24594e,0xeac88b],
	"azafran":["Sofá Azafrán","Saffron sofa","sofa",540,4,2,0xe1a943,0x843d39],
	"granate":["Sofá Granate","Burgundy sofa","sofa",790,6,2,0x803945,0xffe6c6],
	"nogal":["Consola de nogal","Walnut console","console",390,4,1,0x744026,0xd1a762],
	"lacada":["Cómoda lacada","Lacquered chest","chest",480,3,1,0x36645b,0xc79a59],
	"aparador":["Aparador de roble","Oak sideboard","chest",520,4,1,0xbc8453,0x79502c],
	"luna":["Lámpara Luna","Moon lamp","lamp",98,1,1,0xffefd0,0xc69751],
	"marmol":["Velador de mármol","Marble side table","round",125,2,2,0xeee3d1,0xc39c57],
	"ocre":["Puf de terciopelo","Velvet pouffe","pouf",65,1,1,0xc89045,0x8c633e],
	"imperial":["Cama Imperial","Imperial bed","bed",880,4,5,0x24544c,0x6d432a],
	"alba":["Cama Alba","Dawn bed","bed",690,3,5,0xe4b179,0x88624d],
	"anil":["Cama Añil","Indigo bed","bed",740,4,4,0x424e7e,0xb18a5c],
	"pales":["Sofá de palés","Pallet sofa","sofa",115,3,2,0x358e93,0xc4915c],
	"tijera":["Silla de tijera","Folding chair","chair",14,1,1,0xe3aa38,0x374658],
	"vinilos":["Mueble pa vinilos","Record console","records",89,2,1,0x995937,0x344c55],
	"perchero":["Perchero de pie","Coat stand","coatstand",24,1,1,0x5b7977,0xd79449],
	"forja":["Cama de forja","Iron bed","bed",139,3,4,0x5782ac,0x343b47],
	"cubos":["Estantería modular","Cube shelving","shelves",69,3,1,0xc69762,0x34716b],
	"husillos":["Silla de husillos","Spindle chair","chair",84,1,1,0xb86645,0x613b29],
	"mecedora":["Mecedora de nogal","Walnut rocking chair","armchair",340,2,2,0xd9ac68,0x683923],
	"damasco":["Diván Damasco","Damask chaise","sofa",610,4,2,0x8e3c56,0xc7964c],
	"nacar":["Tocador Nácar","Pearl vanity","vanity",445,3,1,0xe9dbc6,0xb58248],
	"trio":["Lámpara Trío","Trio floor lamp","globes",148,1,1,0xffe6af,0xae7e3c],
	"serena":["Cama Serena","Serena bed","bed",815,4,5,0x286266,0xc19957]
}
const POOLS := {
	"cash_mover":[["turquesa","ceniza","tejano","pales"],["cocina","coral","enea","tijera"],["tele","centro","arcón","vinilos"],["lectura","auxiliar","azul","perchero"],["oliva","infantil","cobre","forja"],["banco","zapatos","cajones","cubos"]],
	"alameda_decoracion":[["bosque","lino","vino","husillos"],["cuero","marfil","petroleo","mecedora"],["jade","azafran","granate","damasco"],["nogal","lacada","aparador","nacar"],["luna","marmol","ocre","trio"],["imperial","alba","anil","serena"]]
}
const REPEAT := ["chair","lamp","round","pouf","coatstand","globes"]

const NAVIDAD := {
	"na_abeto":["Abeto","Fir","festive",42,2,2,0x19563e,0xd13631],
	"na_flor":["Flor de Pascua","Poinsettia","festive",9,1,1,0x316542,0xc22332],
	"na_portal":["Portal de Belén","Nativity","festive",28,2,1,0x875534,0xeabb63],
	"na_velas":["Centro de velas","Candles","festive",12,1,1,0x185437,0xb42b22]
}

static func wall(id: String) -> bool:
	return WALL.has(id)

static func model(id: String) -> Array:
	if WALL.has(id): return WALL[id]
	if NAVIDAD.has(id): return NAVIDAD[id]
	if MARKET.has(id):
		return MARKET[id]
	if id=="sofa_tulio":
		return WINDOW_SOFA
	return HEIRLOOMS[id] if HEIRLOOMS.has(id) else ITEMS[id]

static func title(id: String) -> String:
	if NAVIDAD.has(id): return Loc.t(id)
	if MARKET.has(id):
		return Loc.t("inv_n_"+id)
	return Loc.t("mueble_"+id.replace("ó","o"))       # (the names in the tables are only there to read them by)

static func known(id: String) -> bool:
	return NAVIDAD.has(id) or MARKET.has(id) or ITEMS.has(id) or Home.INFO.has(id) or HEIRLOOMS.has(id) or WALL.has(id)

static func price(id: String) -> int:
	return model(id)[3]

static func cells(id: String,r := 0) -> Vector2i:
	if Home.INFO.has(id):
		var dims: Vector3 = Home.INFO[id][2]
		var grid := Vector2i(ceili(dims.x*2),ceili(dims.z*2))
		return grid if r%2==0 else Vector2i(grid.y,grid.x)
	var it: Array = model(id)
	return Vector2i(it[4],it[5]) if r%2==0 else Vector2i(it[5],it[4])

static func repeatable(id: String) -> bool:
	return ITEMS.has(id) and ITEMS[id][2] in REPEAT

## Shuffle each bay separately without touching the game's random sequence.
## Reserve the first slot so adjacent cycles never repeat their boundary item.
static func stock(shop: String,day: int,seed_value: int) -> Array:
	var result := []
	for pool in POOLS[shop]:
		var key := "%s/%s/%s" % [seed_value,shop,pool[0]]
		var count: int = pool.size()
		if count<=2:
			result.append(pool[posmod(day+key.hash(),count)])
			continue
		var cycle := floori(float(day)/count)
		var digest := (key+str(cycle)).sha256_text()
		var next := (key+str(cycle+1)).sha256_text()
		var order := range(count)
		var first := digest.left(6).hex_to_int()%count
		order[0] = first
		order[first] = 0
		var rng := RandomNumberGenerator.new()
		rng.seed = digest.substr(6,12).hex_to_int()
		for i in range(count-1,1,-1):
			var j := rng.randi_range(1,i)
			var temp = order[i]
			order[i] = order[j]
			order[j] = temp
		if order[-1]==next.left(6).hex_to_int()%count:
			var last = order[-1]
			order[-1] = order[-2]
			order[-2] = last
		result.append(pool[order[posmod(day,count)]])
	return result
