extends RefCounted
## The Agenda (the user, 30 Nov 2026: "Haremos una cosa, que la Agenda se llame Misiones y solo dejamos eso y a
## Comunidad lo llamamos Agenda y que sea un objeto clave que te da la tía Paca en la primera conversación porque hay
## mucha gente, sitios y mucho lío y los árboles genealógicos se enredan demasiado en pueblo. Desde el inventario usar
## la Agenda te abrirá este menú"): a key item in the bag (inventario.gd), and an entry in the pause menu once you have
## it (stats["agenda"]: from Tía Paca at the end of the opening, in the Golismeo from the start, an old game on loading).
## Its pages: Vecinos, Ubicaciones, the figures' Colección, the Radio, Eventos (eventos.gd), Miscelánea (game.gd AGENDA). Each neighbour's
## card has their family too, among the people you have met (KIN, from guion/relaciones.json).
##
## Written first as "la Comunidad": the guide to the town in the pause menu (the user, 30 Nov 2026: "Habrá una nueva sección en el menú
## dentro del juego: "Comunidad": Hasta la primera vez que hables con un NPC único en persona aparecerán como "???" Y
## una figura con sombra ennegrecida, como "bloqueados". La primera vez que hables con ellos saldrá "[nombre] ha sido
## desbloqueado y añadido a la guía" y ya aparecerá con su nombre e foto normal. Habrá sección de Vecinos, Ubicaciones
## (edificios y lugares emblemáticos) y Miscelánea (Azafranes totales recogidos, mierdas de perro limpiada, dinero total
## ganado, kilómetros recorridos, charlas tenidas,...)"; and to the questions: the Agenda's neighbours move here; a
## "???" once seen from afar gets a hint of where they go about ("??? Con la pista"); a place opens on passing by it
## ("Al pasar"); on the big map's Vecinos view whoever you have not met is a black shape ("Sale una silueta"); the
## counters, theirs and mine ("Los tuyos"); in the Modo Golismeo everyone starts locked too, and talking opens them).
##
## Three pages of a notebook of their own (game.gd _comunidad_page): Vecinos, Ubicaciones, Miscelánea.
## Kept in G.stats["com"]: met {id: true} (talked to in person), seen {id: {street: times}} (the hint), places
## {world field: true}; and the counters in G.stats: com_talks, com_earned, com_m_foot, com_m_car, com_secs,
## com_arrests, com_escapes, com_steals, com_broken.
##
## Unlocking: talk_to (you go up to them), or a talk in a scene where they stand by you (say(): the speaker within
## TALK_NEAR, not on the phone), kept until the talk is over and opened then, the notice after the bubble has gone.
## Rodolfo, the vet's cocker, opens with his hello (perros.gd).

const GachaS = preload("res://scripts/gacha.gd")
const ToroS = preload("res://scripts/toro.gd")

const TALK_NEAR := 8.0           # in a scene: the one talking stands this near you (not a voice on the phone)
const SEE := 35.0                # a "???" this near, on the screen: their hint
const CHECK := 0.4               # seconds between looks round (the hints, the places)
const STEP_MAX := 6.0            # a step longer than this between two frames is a jump (a door, the rescue, the arrest...), not a walk
## A place is found close to its door (the user, 5 Dec 2026: «Reduciría la zona que activa que has descubierto un lugar,
## solo conduciendo recto en algunas calles "descubres" 4 o 5 sitios del tirón sin ni siquiera saber cuáles son»):
## within clampf(its size * NEAR_K, NEAR_MIN, NEAR_MAX) + NEAR_ADD metres (10 to 24) of its door, or of its middle if it
## has none; on foot or in a car going slower than SLOW; and with it on the screen. The scenery past the edge (REACH)
## from as far as before, on the screen too, at any speed.
const NEAR_K := 0.4
const NEAR_MIN := 4.0
const NEAR_MAX := 18.0
const NEAR_ADD := 6.0
const SLOW := 3.0                # m/s (about 11 km/h)
const NOTE_STALE := 3000         # ms: a "place found" still waiting its turn after this long is dropped (not shown late)

## the places of the guide: [the world's field (world.gd), Spanish, English]. Only the hand-built places with a name
## of their own: not the plain houses, the traffic lights or the signs.
const PLACES := [
	["plaza", "Plaza del Ayuntamiento", "Town Hall Square", "Plaza del Ayuntamiento", "役場前広場", "Plaza del Ayuntamiento", "Place de la mairie"],
	["church", "Iglesia parroquial", "Parish church", "Igreja paroquial", "教区教会", "Chiesa parrocchiale", "Église paroissiale"],
	["petril", "El Petril", "El Petril", "El Petril", "ペトリル", "El Petril", "El Petril"],
	["coop", "La Cooperativa", "The co-op", "A Cooperativa", "農協", "La Cooperativa", "La coopérative"],
	["salud", "Centro de Salud", "Health centre", "Centro de Saúde", "診療所", "Ambulatorio", "Centre de santé"],
	["toros", "Plaza de toros vieja", "The old bullring", "Praça de touros velha", "古い闘牛場", "Vecchia arena dei tori", "Anciennes arènes"],
	["molino", "Molino del Tío Gerardo", "Tío Gerardo's windmill", "Moinho do Tio Gerardo", "ヘラルドおじさんの風車", "Mulino di Zi' Gerardo", "Moulin de l’oncle Gerardo"],
	["calasanz", "Escuela infantil «S. José de Calasanz»", "«S. José de Calasanz» nursery school", "Escola infantil «S. José de Calasanz»", "「S・ホセ・デ・カラサンス」保育園", "Asilo «S. José de Calasanz»", "Maternelle « S. José de Calasanz »"],
	["farmacia", "La farmacia", "The pharmacy", "A farmácia", "薬局", "La farmacia", "La pharmacie"],
	["real_garra", "Droguería Garra", "The Garra hardware shop", "Drogaria Garra", "ガラ雑貨店", "Mesticheria Garra", "Droguería Garra"],
	["palma_estanco", "El estanco", "The tobacconist’s", "A tabacaria", "タバコ屋", "La tabaccheria", "Le bureau de tabac"],
	["caridad", "Ermita de la Caridad", "Hermitage of the Caridad", "Ermida da Caridad", "カリダの礼拝堂", "Eremo della Caridad", "Chapelle de la Caridad"],
	["santaana", "Convento de Santa Ana", "Convent of Santa Ana", "Convento de Santa Ana", "サンタ・アナ修道院", "Convento di Santa Ana", "Couvent de Santa Ana"],
	["colegio", "El viejo colegio", "The old school", "A escola velha", "古い学校", "La vecchia scuola", "La vieille école"],
	["colegiopub", "Colegio Público", "The state school", "Escola pública", "公立小学校", "Scuola pubblica", "École publique"],
	["ies", "IES Valdeacero", "IES Valdeacero", "IES Valdeacero", "バルデアセロ高校", "IES Valdeacero", "IES Valdeacero"],
	["cuartel", "Cuartel de los Tricornios", "The Tricornios' barracks", "Quartel dos Tricórnios", "三角帽の屯所", "Caserma dei Tricorni", "Caserne des Tricornes"],
	["rotonda", "Rotonda de los Tricornios", "The Tricornios' roundabout", "Rotunda dos Tricórnios", "三角帽のロータリー", "Rotonda dei Tricorni", "Rond-point des Tricornes"],
	["comunal", "Universidad Comunal y Papelería Rocas", "Universidad Comunal and Papelería Rocas", "Universidad Comunal e Papelería Rocas", "町民大学とロカス文具店", "Universidad Comunal e Papelería Rocas", "Universidad Comunal et Papelería Rocas"],
	["toledano", "La plazuela", "The little square", "A praceta", "小広場", "La piazzetta", "La placette"],
	["cultura", "Casa Grande, biblioteca y escuela de música", "Casa Grande, library and music school", "Casa Grande, biblioteca e escola de música", "カサ・グランデ（図書館と音楽学校）", "Casa Grande, biblioteca e scuola di musica", "Casa Grande, bibliothèque et école de musique"],
	["correos", "Correa", "Correa", "Correa", "コレア", "Correa", "Correa"],
	["bancosancho", "Banco Cantabria y Copistería Sancho Panza", "Banco Cantabria and Copistería Sancho Panza", "Banco Cantabria e Copistería Sancho Panza", "カンタブリア銀行とコピー屋サンチョ・パンサ", "Banco Cantabria e Copistería Sancho Panza", "Banco Cantabria et Copistería Sancho Panza"],
	["real_banco", "Ahorros Rurales y el kiosco de los cupones", "Ahorros Rurales and the coupon kiosk", "Ahorros Rurales e o quiosque das cautelas", "アオロス・ルラレス銀行と宝くじ売り場", "Ahorros Rurales e il chiosco della lotteria", "Ahorros Rurales et le kiosque de la loterie"],
	["real_joya", "La Antigua Joya", "La Antigua Joya", "La Antigua Joya", "ラ・アンティグア・ホヤ", "La Antigua Joya", "La Antigua Joya"],
	["real_bar", "La Bondiguilla", "La Bondiguilla", "La Bondiguilla", "ラ・ボンディギーリャ", "La Bondiguilla", "La Bondiguilla"],
	["real_chuches", "La Barruda, Mercería Juanete y Fotos Aguilar", "La Barruda, Mercería Juanete and Fotos Aguilar", "La Barruda, Mercería Juanete e Fotos Aguilar", "ラ・バルーダ、フアネテ手芸店、アギラル写真館", "La Barruda, Mercería Juanete e Fotos Aguilar", "La Barruda, Mercería Juanete et Fotos Aguilar"],
	["real_salvador", "Chuches de la esquina", "The corner sweet shop", "A loja de gulodices da esquina", "角の駄菓子屋", "Il negozio di caramelle all'angolo", "Confiserie du coin"],      # (the barber's and sweet shop on the Salvador's corner: the user's name, 1 Dec 2026)
	["real_dany", "Pastelería Dany", "Dany’s pastry shop", "Pastelaria Dany", "ダニのケーキ屋", "Pasticceria Dany", "Pastelería Dany"],      # (real_18, Pretil's real_dany.gd: approved by the user, 2 Dec 2026)
	["real_paso", "El Hato", "El Hato", "El Hato", "エル・アト", "El Hato", "El Hato"],                       # (the draper's under the brick house; approved 30 Nov 2026)
	["real_mirador", "Seguros Santamaría", "Seguros Santamaría", "Seguros Santamaría", "サンタマリア保険", "Seguros Santamaría", "Seguros Santamaría"],      # (the insurance office of the glazed bays: the user's name, 30 Nov 2026)
	["real_esquina", "BBUVA y Frutos Secos", "BBUVA and Frutos Secos", "BBUVA e Frutos Secos", "BBUVAとナッツ屋", "BBUVA e Frutos Secos", "BBUVA et Frutos Secos"],      # (the bank on the Salvador's corner and the little shop beside it: the user's names, 30 Nov 2026)
	["real_parroquia", "Acogida y Economato Parroquial, capilla de la Adoración Perpetua", "The parish shelter and food bank, Perpetual Adoration chapel", "Acolhimento e Economato Paroquial, capela da Adoração Perpétua", "教区の救護所と食料配給所、永久礼拝の礼拝堂", "Accoglienza ed Economato Parrocchiale, cappella dell'Adorazione Perpetua", "Entraide paroissiale, épicerie et chapelle de l’Adoration perpétuelle"],      # (the white corner of the Salvador: approved 30 Nov 2026)
	["mercamona", "Mercamona", "Mercamona", "Mercamona", "メルカモナ", "Mercamona", "Mercamona"],
	["masahorro", "MasAhorro", "MasAhorro", "MasAhorro", "マスアオロ", "MasAhorro", "MasAhorro"],
	["maxiprecio", "MaxiPrecio", "MaxiPrecio", "MaxiPrecio", "マキシプレシオ", "MaxiPrecio", "MaxiPrecio"],
	["merkocarry", "Merkocarry", "Merkocarry", "Merkocarry", "メルコキャリー", "Merkocarry", "Merkocarry"],
	["noche", "Noche", "Noche", "Noche", "ノチェ", "Noche", "Noche"],
	["boyo", "Cá Boyo", "Boyo’s", "Boyo", "ボヨ", "Da Boyo", "Chez Boyo"],
	["chinos", "El bazar", "The bazaar", "O bazar", "雑貨屋", "Il bazar", "Le bazar"],
	["todopizza", "Todopizza", "Todopizza", "Todopizza", "トドピザ", "Todopizza", "Todopizza"],
	["teledurum", "Tele Dürum", "Tele Dürum", "Tele Dürum", "テレ・デュルム", "Tele Dürum", "Tele Dürum"],
	["kebabdeluxe", "Kebab Deluxe", "Kebab Deluxe", "Kebab Deluxe", "ケバブ・デラックス", "Kebab Deluxe", "Kebab Deluxe"],
	["toti", "Pizzería Toti", "Pizzería Toti", "Pizzería Toti", "ピッツェリア・トティ", "Pizzería Toti", "Pizzería Toti"],
	["miguelangel", "Burger Pizzería Miguel Ángel", "Burger Pizzería Miguel Ángel", "Burger Pizzería Miguel Ángel", "バーガー・ピッツェリア・ミゲル・アンヘル", "Burger Pizzería Miguel Ángel", "Burger Pizzería Miguel Ángel"],
	["asador", "Pollos Asados Javi", "Pollos Asados Javi", "Pollos Asados Javi", "ハビのローストチキン", "Pollos Asados Javi", "Pollos Asados Javi"],
	["rize", "Cafetería Rize", "Cafetería Rize", "Cafetería Rize", "カフェ・リゼ", "Cafetería Rize", "Cafetería Rize"],
	["sorpasso", "Los Sorpasso", "Los Sorpasso", "Los Sorpasso", "ロス・ソルパッソ", "Los Sorpasso", "Los Sorpasso"],
	["tetoqa", "Tetoqa", "Tetoqa", "Tetoqa", "テトカ", "Tetoqa", "Tetoqa"],
	["pisacastana", "Pisacastaña", "Pisacastaña", "Pisacastaña", "ピサカスターニャ", "Pisacastaña", "Pisacastaña"],
	["optica", "Óptica Corsa", "Óptica Corsa", "Óptica Corsa", "コルサ眼鏡店", "Óptica Corsa", "Óptica Corsa"],
	["tinf_optica", "Óptica Calia", "Óptica Calia", "Óptica Calia", "カリア眼鏡店", "Óptica Calia", "Óptica Calia"],
	["tinf_c22", "Tatuajes Veneno", "Tatuajes Veneno", "Tatuajes Veneno", "タトゥアヘス・ベネノ", "Tatuajes Veneno", "Tatuajes Veneno"],
	["lapiz", "Taller Lápiz y Dulces San Paquito", "Taller Lápiz and Dulces San Paquito", "Taller Lápiz e Dulces San Paquito", "ラピス工房とサン・パキート菓子店", "Taller Lápiz e Dulces San Paquito", "Taller Lápiz et Dulces San Paquito"],
	["sopiss", "Seguros Sopiss", "Seguros Sopiss", "Seguros Sopiss", "ソピス保険", "Seguros Sopiss", "Seguros Sopiss"],
	["clinica", "Clínica Dental", "The dentist's", "Clínica Dentária", "歯医者", "Studio dentistico", "Cabinet dentaire"],
	["veterinario", "Clínica Veterinaria Matritellus", "Matritellus Vet Clinic", "Clínica Veterinária Matritellus", "マトリテルス動物病院", "Clinica Veterinaria Matritellus", "Clinique vétérinaire Matritellus"],
	["cuevas", "Sala Cavernas KAE", "Sala Cavernas KAE", "Sala Cavernas KAE", "サラ・カベルナスKAE", "Sala Cavernas KAE", "Sala Cavernas KAE"],
	["almazara", "Almazara González de la Ruz", "González de la Ruz oil mill", "Lagar González de la Ruz", "ゴンサレス・デ・ラ・ルス搾油所", "Frantoio González de la Ruz", "Huilerie González de la Ruz"],
	["silo", "Silo del Tío Anaranjao", "Tío Anaranjao's silo", "Silo do Tio Anaranjao", "アナランハオおじさんのサイロ", "Silo di Zi' Anaranjao", "Silo du Tío Anaranjao"],
	["vivero", "Vivero de Empresas", "Business incubator", "Viveiro de Empresas", "起業支援センター", "Incubatore d'impresa", "Pépinière d’entreprises"],
	["sebastian", "Ermita de San Sebastián", "Hermitage of San Sebastián", "Ermida de San Sebastián", "サン・セバスティアン礼拝堂", "Eremo di San Sebastián", "Chapelle de San Sebastián"],
	["cristobal", "Ermita de San Cristóbal", "Hermitage of San Cristóbal", "Ermida de San Cristóbal", "サン・クリストバル礼拝堂", "Eremo di San Cristóbal", "Chapelle de San Cristóbal"],
	["cristoprado", "Ermita del Cristo del Prado", "Hermitage of the Cristo del Prado", "Ermida do Cristo del Prado", "クリスト・デル・プラド礼拝堂", "Eremo del Cristo del Prado", "Chapelle du Cristo del Prado"],
	["residencia", "La Residencia", "The old people's home", "O lar de idosos", "老人ホーム", "La casa di riposo", "La maison de retraite"],
	["paseo", "Parque del Paseo del Cristo", "Paseo del Cristo park", "Parque do Paseo del Cristo", "パセオ・デル・クリスト公園", "Parco del Paseo del Cristo", "Parc du Paseo del Cristo"],
	["requejo", "El parque de la cruz", "The park by the cross", "O parque da cruz", "十字架の公園", "Il parco della croce", "Parc de la croix"],
	["travesia", "El atajo de las flores", "The flower shortcut", "O atalho das flores", "花の抜け道", "La scorciatoia dei fiori", "Le raccourci des fleurs"],
	["ferial", "Recinto ferial y mercadillo", "Fairground and market", "Recinto da feira e mercado", "祭り広場と青空市", "Recinto della fiera e mercato", "Champ de foire et marché"],
	["polideportivo", "Polideportivo Municipal", "Sports centre", "Pavilhão Municipal", "町営体育館", "Palazzetto dello sport", "Complexe sportif municipal"],
	["camponuevo", "Campo nuevo de fútbol", "The new football ground", "O campo de futebol novo", "新しいサッカー場", "Il nuovo campo da calcio", "Nouveau terrain de foot"],
	["estacion", "Estación de autobuses", "Bus station", "Estação de autocarros", "バスターミナル", "Stazione degli autobus", "Gare routière"],
	["rotonda_estacion", "Rotonda de la estación", "The station roundabout", "Rotunda da estação", "バスターミナルのロータリー", "Rotonda della stazione", "Rond-point de la gare"],
	["rotonda_norte", "Rotonda de la entrada norte", "The north entrance roundabout", "Rotunda da entrada norte", "北口のロータリー", "Rotonda dell'ingresso nord", "Rond-point de l’entrée nord"],
	["entrada", "Los carteles de la entrada", "The signs at the way in", "As placas da entrada", "町の入口の看板", "I cartelli all'ingresso", "Panneaux à l’entrée du village"],
	["cementerio", "Cementerio", "Cemetery", "Cemitério", "墓地", "Cimitero", "Cimetière"],
	["torre_agua", "Torre del depósito del agua", "The water tower", "Torre do depósito da água", "給水塔", "La torre dell'acqua", "Château d’eau"],
]
## found from further off: scenery past the map's edge, seen rather than walked to
const REACH := {"torre_agua": 450.0, "toro": 450.0}
## places outside the world node (game.gd fields), same rows
const PLACES_GAME := [
	["bridge", "El puente del Alberto", "Alberto’s bridge", "A ponte do Alberto", "アルベルトの橋", "Il ponte di Alberto", "Le pont d’Alberto"],
	["vip", "V.I.P.", "V.I.P.", "V.I.P.", "V.I.P.", "V.I.P.", "V.I.P."],
	["recress", "Galaxy Recress", "Galaxy Recress", "Galaxy Recress", "ギャラクシー・レクレス", "Galaxy Recress", "Galaxy Recress"],           # (its front on the street: recress.gd sala)
	["toro", "El toro de la carretera", "The roadside bull", "O touro da estrada", "道沿いの雄牛", "Il toro sulla strada", "Le taureau au bord de la route"],
]

var G
var _talk = null                 # who you have been talking to in a scene, opened when the talk is over
var _cash := -1                  # money last seen (-1: take it as it is, a game just loaded)
var _broken := -1                # props.broken_count last seen
var _last = null                 # where you were the frame before (Vector2), for the kilometres
var _t := 0.0
var _boxes := {}                 # place field -> [centre (Vector2), radius] (measured once, one a look, as they come)
var _spots := {}                 # place field -> [where it is found from (Vector2), how near, seen only (REACH)] (trigger)
var _queue: Array = []           # (the place fields still to measure)
var _notes: Array = []           # notices waiting for the one on screen to go (hud.gd has one slot: never over another)

func setup(game) -> void:
	G = game

func data() -> Dictionary:
	if not (G.stats.get("com") is Dictionary):
		G.stats["com"] = {"met": {}, "seen": {}, "places": {}}
	var d: Dictionary = G.stats["com"]
	for k in ["met", "seen", "places"]:
		if not (d.get(k) is Dictionary):
			d[k] = {}
	return d

## a new game: nobody yet (but Tía Paca, who has just met you at the bus; none in the Golismeo); the Agenda in your bag
func fresh(paca: bool) -> void:
	G.stats[G.NovedadesS.STAMPS] = {}
	G.stats["com"] = {"met": {}, "seen": {}, "places": {}}
	if MapData.town != "":                       # (a town to travel to: the Agenda is of Madridejos's people; none to carry here, for now)
		G.stats["agenda"] = false
		rebase()
		return
	if paca:
		data()["met"]["paca"] = true
	G.stats["agenda"] = true
	note(Loc.t("com_agenda_got" if paca else "com_agenda_have"))
	rebase()

func has_agenda() -> bool:
	return bool(G.stats.get("agenda", false))

## a game saved before the Comunidad: everyone it already knows is met (their trust is in the Agenda's old page)
func loaded() -> void:
	if not (G.stats.get("com") is Dictionary):
		var met := {}
		for id in G.folk.ids():
			met[String(id)] = true
		G.stats["com"] = {"met": met, "seen": {}, "places": {}}
	# Older saves already record ordinary conversations by id, but these
	# encounters took place outside G.named. Only infer meetings with evidence.
	if G.stats.get("conoce_chema",false):
		meet("chema",true)
	# The old ticket window recorded the clerk's first conversation, even on day zero.
	for id in ["taquillera","taquinoche"]:
		if G.stats.has(id):
			meet(id,true)
	if G.stats.has("gc_pet"):
		meet("croqueta",true)
	var records: Dictionary = G.stats.get("noria_partidas", {})
	var chapter := int(G.stats.get("noria_hermanos", 0))
	if chapter > 0:
		meet("facundo", true)
		meet("raimundo", true)
	if chapter > 1:
		meet("lola_tute", true)
	for game in records:
		if records[game] is Array and not records[game].is_empty() and int(records[game][0]) > 0:
			meet_table(game, true)
	if int(G.stats.get("petanca", 0)) >= 3:
		meet("asuncion", true)
	if int(G.stats.get("petanca", 0)) > 0 or int(G.stats.get("arturito_chat", 0)) > 0 or not G.stats.get("petanca_juegos", {}).is_empty():
		meet("arturito", true)
	if G.stats.get("recress",{}).get("stage","")=="hecho":
		meet("alcaldesa",true)
	# Only completed rounds prove that the corresponding window was visited.
	var photo := int(G.stats.get("sin_bego",0))
	if photo>0 or "ropero" in G.stats.get("sin_turnos",[]) or G.stats.get("sintrom","") in ["gusano","abrigo","done"]:
		meet("bego",true)
	if photo>=2: meet("manolo",true)
	var archive := String(G.stats.get("archivo_maruja",""))
	if archive in ["paquetes","radio","maruja","done"]:
		meet("salva",true)
	if archive in ["radio","maruja","done"]:
		meet("chechu",true)
	if archive in ["maruja","done"] or G.stats.has("ar_best"):
		meet("wences",true)
		meet("justi",true)
	var bullring := String(G.stats.get("mazo", ""))
	if bullring in ["ensayo", "padre", "final", "maquina", "salida", "entrega", "done"]:
		meet("nico", true)
		meet("modesto", true)
		meet("reme", true)
	elif bullring in ["obra", "entradas"]:
		meet("reme", true)
	G.stats["agenda"] = true                     # (a game saved after the opening: Tía Paca gave it you then)
	rebase()

# The same seats count in a new game and in the records of an old save.
func meet_table(game: String, quiet := false) -> void:
	for id in table_neighbours(game):
		meet(id,quiet)

static func table_neighbours(game: String) -> Array:
	if game not in ["tute", "brisca", "parejas", "cinquillo", "pocha"]:
		return []
	var people := ["lola_tute" if game=="tute" else "asuncion"]
	if game!="brisca":
		people.append_array(["facundo","raimundo"])
	return people

## the money and the broken things as they are now are not earned or broken now
func rebase() -> void:
	_cash = -1
	_broken = -1
	_last = null

func met(id: String) -> bool:
	return data()["met"].has(id)

## the people in the guide, in its order (the same as the gumball machines': everyone with a name, Rodolfo too)
static func roster() -> Array:
	return GachaS.FIGURES

## the cards of the guide: the roster's, and your two pigs' once they have a yard (the epilogue). They are not neighbours:
## out of the count, of the gumball machines and of everything else that goes through the roster
const PIGS := ["chris","bamboleos"]
func cards() -> Array:
	return roster() + (PIGS if int(G.stats.get("epilogo",0)) >= 2 else [])

func count_met() -> int:
	return roster().filter(func(id): return met(id)).size()

## opened: in the guide with their name and photo, and the notice
func meet(id: String, quiet := false) -> void:
	if id == "" or met(id):
		return
	data()["met"][id] = true
	if quiet or G.hud == null or not (in_guide(id) or id in PIGS):
		return
	note(Loc.t("com_unlocked_f" if female(id) else "com_unlocked") % name_of(id), true)

## a woman: by her voice (the game keeps no other mark of it); Rodolfo and anybody not in the town, no
func female(id: String) -> bool:
	if id in ["asuncion", "lola_tute", "reme", "chechu", "croqueta", "gaseosas"]:
		return true
	var n = G.named.get(id)
	return n != null and is_instance_valid(n) and String(n.voice).ends_with("_f")

## Named characters only enter the guide once they have a collectible figure.
static func in_guide(id: String) -> bool:
	return GachaS.FIGURES.has(id)

## a notice, after whatever is on screen now (`stale`: one that is no news if it waits long -- a place found -- is
## dropped after NOTE_STALE rather than shown late)
func note(text: String, chime := false, stale := false) -> void:
	_notes.append([text, chime, Time.get_ticks_msec() if stale else -1])
	_show_note()

func _show_note() -> void:
	if _notes.is_empty() or G.hud == null or float(G.hud._toast_t) > 0.0:
		return
	var now := Time.get_ticks_msec()
	while not _notes.is_empty():
		var nt: Array = _notes.pop_front()
		if nt.size() > 2 and int(nt[2]) >= 0 and now - int(nt[2]) > NOTE_STALE:
			continue
		G.hud.toast(String(nt[0]), 4.0)
		if nt[1]:
			Sfx.jingle([523, 659, 784], 0.1)
		return

func name_of(id: String) -> String:
	if id in PIGS:
		return Loc.t("n_"+id)
	if GachaS.FIGURES.has(id):
		return GachaS.short_name(id)
	return G.folk_name(id)

## you went up to them and spoke (talk_to)
func talked(n) -> void:
	if n == null or not is_instance_valid(n):
		return
	G.stats["com_talks"] = int(G.stats.get("com_talks", 0)) + 1      # (anybody: a neighbour without a name is a chat too)
	if String(n.id) == "":
		return
	_talk = n                                    # (opened when the talk is over: the notice after the bubble; a word with
	                                             # no bubble -- Vasile's mumble -- opens on the next frame, tick)

## a talk begins (say): somebody with a name, beside you and not on the phone, is somebody you have talked to
func said(from) -> void:
	if from == null or not is_instance_valid(from) or String(from.get("id")) == "" or met(String(from.id)):
		return
	if not (G.phase == "play" or G.phase == "talking" or G.phase == "free"):
		return                                   # (the opening's scenes: Tía Paca is in it from the start, fresh())
	if G.phone_call != null and G.phone_call.get("on", false):
		return
	if not from.visible or (from.p as Vector2).distance_to(G.player.p) > TALK_NEAR:
		return
	_talk = from

## the talk is over (dialog_advance, the last line)
func talk_over() -> void:
	if _talk != null and is_instance_valid(_talk):
		var id := String(_talk.id)
		if not G.coop and (id=="emir_kaya" or GachaS.Pizza.UNIFORMS.has(id) or GachaS.VAN_DRIVERS.has(id) or GachaS.POSTAL_LOOKS.has(id)):
			G.folk.amistad.encounter(id)
		else:
			meet(id)
	_talk = null

## every frame of play (game.gd _tick_game, by the street's name): the kilometres, the money, the hours, and now and
## then the hints and the places
func tick(dt: float, map_p: Vector2) -> void:
	var st: Dictionary = G.stats
	st["com_secs"] = float(st.get("com_secs", 0.0)) + dt
	if _talk != null and G.dlg == null:          # (a talk that closed by some other door than the last line)
		talk_over()
	_show_note()
	var here: Vector2 = G.in_car.p if G.in_car != null else G.player.p
	if _last != null and not G.indoors:
		var step: float = (here - (_last as Vector2)).length()
		if step < STEP_MAX:
			var k := "com_m_car" if G.in_car != null else "com_m_foot"
			st[k] = float(st.get(k, 0.0)) + step
	_last = here
	if _cash >= 0 and G.money > _cash:
		st["com_earned"] = int(st.get("com_earned", 0)) + (G.money - _cash)
	_cash = G.money
	var bc: int = G.props.broken_count if G.props != null else 0
	if _broken >= 0 and bc > _broken:
		st["com_broken"] = int(st.get("com_broken", 0)) + (bc - _broken)
	_broken = bc
	_t -= dt
	if _t > 0.0:
		return
	_t = CHECK
	if G.indoors:
		return
	_look_round(here)
	_pass_by(map_p)

func add(key: String, by := 1) -> void:
	G.stats[key] = int(G.stats.get(key, 0)) + by

# ---------------- the family ----------------
## [a, b, a's line, b's line] (Spanish, English, Portuguese, Japanese, Italian, French): what each one's card says of the other, shown once you have met both;
## b "" = somebody who is not in the town (or you), shown on a's card as soon as you have met them. From the
## relationship tree's family links (guion/relaciones.json): add a row when a link is added there.
const CANASTON_RIVAL := ["Se pica con %s al Canastón","Plays Canastón against %s","Rival de %s no Canastón","カナストンのライバルは%s","Sfida %s a Canastón", "Défie %s au Canastón"]
const COFFEE_RIVAL := ["Se pica por el café con %s","Coffee rival of %s","Rival de %s no café","コーヒーのライバルは%s","Rivale di %s per il caffè","Rival de %s pour le café"]
const FRUIT_RIVAL := ["Se pica por los precios con %s","Trades jabs over prices with %s","Discute preços com %s","値段で張り合う相手は%s","Fa a gara sui prezzi con %s","Se chamaille sur les prix avec %s"]
const SUNDAY_COFFEE := ["Café los domingos con %s", "Sunday coffee with %s", "Café aos domingos com %s", "日曜は%sとコーヒー", "Caffè la domenica con %s", "Café du dimanche avec %s"]
const GRUTA_MATE := ["Trabaja con %s en La Gruta", "Works with %s at La Gruta", "Trabalha com %s na Gruta", "ラ・グルータで%sと働く", "Lavora con %s alla Gruta", "Travaille avec %s à La Gruta"]
const RADIO_DUO := ["Presenta Radio Patio con %s","Hosts Radio Patio with %s","Apresenta a Rádio Patio com %s","%sとラジオ・パティオの司会を務める","Conduce Radio Patio con %s","Présente Radio Patio avec %s"]
const TICKET_RELIEF := ["Le da el relevo a %s","Takes over from %s","Rende a %s","%sと交代する","Dà il cambio a %s","Prend la relève de %s"]
const KIN := [
	["reparto_toti","reparto_miguelangel",CANASTON_RIVAL,CANASTON_RIVAL],
	["divorciado","viuda",["Casado con %s","Married to %s","Casado com a %s","%sの夫","Sposato con %s", "Mari de %s"],["Casada con el %s","Married to %s","Casada com o %s","%sの妻","Sposata con %s", "Épouse de %s"]],
	["felipe","asuncion",["Casado con %s","Married to %s","Casado com %s","%sの夫","Sposato con %s", "Mari de %s"],["Casada con %s","Married to %s","Casada com %s","%sの妻","Sposata con %s", "Épouse de %s"]],
	["facundo","raimundo",["Hermano de %s","Brother of %s","Irmão de %s","%sの兄弟","Fratello di %s", "Frère de %s"],["Hermano de %s","Brother of %s","Irmão de %s","%sの兄弟","Fratello di %s", "Frère de %s"]],
	["modesto","nico",["Padre de %s","Father of %s","Pai de %s","%sの父","Padre di %s", "Père de %s"],["Hijo de %s","Son of %s","Filho de %s","%sの息子","Figlio di %s", "Fils de %s"]],
	["ruz_padre","",["Beltrán Ricardo González de la Ruz Martin-Delgado","Beltrán Ricardo González de la Ruz Martin-Delgado","Beltrán Ricardo González de la Ruz Martin-Delgado","ベルトラン・リカルド・ゴンサレス・デ・ラ・ルス・マルティン＝デルガド","Beltrán Ricardo González de la Ruz Martin-Delgado", "Beltrán Ricardo González de la Ruz Martin-Delgado"]],
	["ruz_madre","",["María Purificación De la Llave De la Llave","María Purificación De la Llave De la Llave","María Purificación De la Llave De la Llave","マリア・プリフィカシオン・デ・ラ・ジャベ・デ・ラ・ジャベ","María Purificación De la Llave De la Llave", "María Purificación De la Llave De la Llave"]],
	["ruz_hijo","",["Borja Francisco González de la Ruz de la Llave","Borja Francisco González de la Ruz de la Llave","Borja Francisco González de la Ruz de la Llave","ボルハ・フランシスコ・ゴンサレス・デ・ラ・ルス・デ・ラ・ジャベ","Borja Francisco González de la Ruz de la Llave", "Borja Francisco González de la Ruz de la Llave"]],
	["ruz_hija","",["Carlota Cayetana González de la Ruz de Llave","Carlota Cayetana González de la Ruz de Llave","Carlota Cayetana González de la Ruz de Llave","カルロタ・カジェタナ・ゴンサレス・デ・ラ・ルス・デ・ジャベ","Carlota Cayetana González de la Ruz de Llave", "Carlota Cayetana González de la Ruz de Llave"]],
	["ruz_padre","ruz_madre",["Casado con %s","Married to %s","Casado com a %s","%sの夫","Sposato con %s", "Mari de %s"],["Casada con %s","Married to %s","Casada com o %s","%sの妻","Sposata con %s", "Épouse de %s"]],
	["ruz_hijo","ruz_hija",["Hermano mayor de %s","Older brother of %s","Irmão mais velho da %s","%sの兄","Fratello maggiore di %s", "Grand frère de %s"],["Hermana pequeña de %s","Younger sister of %s","Irmã mais nova do %s","%sの妹","Sorella minore di %s", "Petite sœur de %s"]],
	["ruz_padre","ruz_hijo",["Padre de %s","Father of %s","Pai do %s","%sの父","Padre di %s", "Père de %s"],["Hijo de %s","Son of %s","Filho do %s","%sの息子","Figlio di %s", "Fils de %s"]],
	["ruz_padre","ruz_hija",["Padre de %s","Father of %s","Pai da %s","%sの父","Padre di %s", "Père de %s"],["Hija de %s","Daughter of %s","Filha do %s","%sの娘","Figlia di %s", "Fille de %s"]],
	["ruz_madre","ruz_hijo",["Madre de %s","Mother of %s","Mãe do %s","%sの母","Madre di %s", "Mère de %s"],["Hijo de %s","Son of %s","Filho da %s","%sの息子","Figlio di %s", "Fils de %s"]],
	["ruz_madre","ruz_hija",["Madre de %s","Mother of %s","Mãe da %s","%sの母","Madre di %s", "Mère de %s"],["Hija de %s","Daughter of %s","Filha da %s","%sの娘","Figlia di %s", "Fille de %s"]],
	["luis", "chiki", ["Hermano de %s", "%s's brother", "Irmão da %s", "%sのきょうだい", "Fratello di %s", "Frère de %s"], ["Hermana de %s", "%s's sister", "Irmã de %s", "%sのきょうだい", "Sorella di %s", "Sœur de %s"]],
	["gachitas", "chiki", ["Pareja de %s", "%s’s partner", "Companheiro da %s", "%sの恋人", "Compagno di %s", "En couple avec %s"], ["Pareja de %s", "%s’s partner", "Companheira do %s", "%sの恋人", "Compagna di %s", "En couple avec %s"]],
	["jonathan", "moha", ["Rival de %s", "%s’s rival", "Rival de %s", "%sのライバル", "Rivale di %s", "Rival de %s"], ["Rival de %s", "%s’s rival", "Rival de %s", "%sのライバル", "Rivale di %s", "Rival de %s"]],
	["maximiliano", "saturnino", ["Primo segundo de %s", "%s’s second cousin", "Primo em segundo grau de %s", "%sのはとこ", "Cugino di secondo grado di %s", "Petit-cousin de %s"], ["Primo segundo de %s", "%s’s second cousin", "Primo em segundo grau de %s", "%sのはとこ", "Cugino di secondo grado di %s", "Petit-cousin de %s"]],
	["alcalde", "alcaldesa", ["Casado con %s, treinta años ya", "Married thirty years to %s", "Casado com a %s, há trinta anos já", "%sと結婚して、もう三十年", "Sposato con %s, da trent'anni ormai", "Marié à %s depuis trente ans"], ["Casada con %s, treinta años ya", "Married thirty years to %s", "Casada com o %s, há trinta anos já", "%sと結婚して、もう三十年", "Sposata con %s, da trent'anni ormai", "Mariée à %s depuis trente ans"]],
	["foski", "pochi", ["Primo de %s", "%s's cousin", "Primo do %s", "%sのいとこ", "Cugino di %s", "Cousin de %s"], ["Primo de %s", "%s's cousin", "Primo do %s", "%sのいとこ", "Cugino di %s", "Cousin de %s"]],
	["alberto", "josefa", ["Sobrino de una prima segunda de %s", "Nephew of a second cousin of %s", "Sobrinho de uma prima em segundo grau da %s", "%sのはとこの甥", "Nipote di una cugina di secondo grado di %s", "Neveu d’une petite-cousine de %s"], ["Una prima segunda suya es tía de %s", "A second cousin of hers is %s's aunt", "Uma prima em segundo grau dela é tia do %s", "はとこの一人が%sのおば", "Una sua cugina di secondo grado è zia di %s", "Une de ses petites-cousines est la tante de %s"]],
	["paca", "", ["Tu tía: prima segunda de tu madre, «o algo»", "Your aunt: your mother's second cousin, «or summat»", "A tua tia: prima em segundo grau da tua mãe, «ou coisa que o valha»", "あんたのおば：母ちゃんのはとこ、「かなんか」", "Tua zia: cugina di secondo grado di tua madre, «o quarcosa der genere»"]],
	["moda_gruta_juanma", "moda_gruta_josemi", GRUTA_MATE, GRUTA_MATE],
	["moda_dario", "moda_tinf_barberia", SUNDAY_COFFEE, SUNDAY_COFFEE],
	["frutera_cajal","frutero_zaragoza",FRUIT_RIVAL,FRUIT_RIVAL],
	["camarero_rize","camarero_onis",COFFEE_RIVAL,COFFEE_RIVAL],
	["taquillera","taquinoche",TICKET_RELIEF,TICKET_RELIEF],
	["wences","justi",RADIO_DUO,RADIO_DUO],
	["bego","manolo",["Casada con %s","Married to %s","Casada com %s","%sの妻","Sposata con %s","Mariée à %s"],
		["Casado con %s","Married to %s","Casado com %s","%sの夫","Sposato con %s","Marié à %s"]],
	["dependiente_vet","croqueta",
		["Le guarda galletas a %s","Saves biscuits for %s","Guarda biscoitos para %s","%sにおやつを残す","Tiene i biscotti per %s","Garde des biscuits pour %s"],
		["Le pide galletas a %s","Begs %s for biscuits","Pede biscoitos a %s","%sにおやつをねだる","Chiede biscotti a %s","Réclame des biscuits à %s"]],
	["chema", "", ["Cronista del pueblo. Lleva toa la vida con la cámara a cuestas.", "Town chronicler. Never without his camera.", "Cronista da vila. Anda sempre com a máquina fotográfica.", "町の記録係。いつもカメラを持ち歩いている。", "Cronista del paese. Sempre con la macchina fotografica."]],
	["eusebio", "", ["Tu primo, dice Tía Paca (de qué grado, ni ella lo sabe)", "Your cousin, says Tía Paca (how far removed, not even she knows)", "O teu primo, diz a Tia Paca (de que grau, nem ela sabe)", "あんたのいとこだって、パカおばさんが言う（何親等かは本人も知らねえ）", "Tuo cugino, dice Zi' Paca (di che grado, nemmeno lei lo sa)"]],
	["alcalde", "", ["Su madre aún va a verle a los torneos", "His mother still goes to watch him at the tournaments", "A mãe dele ainda o vai ver aos torneios", "母親がいまだに大会を見に来る", "Sua madre va ancora a vederlo ai tornei"]],
	["henry", "", ["La receta es de su madre", "The recipe is his mother's", "A receita é da mãe dele", "レシピは母親のもの", "La ricetta è di sua madre"]],
	["tomasa", "", ["Sus hijos le vigilan el dinero pa que no lo gaste en vicios", "Her children keep an eye on her money so she won't spend it on vices", "Os filhos vigiam-lhe o dinheiro pra nã o gastar em vícios", "悪い遊びに使わねえよう、子どもたちが金を見張ってる", "I figli le controllano i soldi perché non li spenda in vizi"]],
	["kevin", "", ["Su abuelo dice que el azafrán vale más que él", "His grandad says saffron is worth more than he is", "O avô diz que o açafrão vale mais do que ele", "じいちゃんいわく、サフランのほうが本人より値打ちがある", "Suo nonno dice che lo zafferano vale più di lui"]],
	["vip", "", ["Tiene una hija o un hijo en edad de casar, y tierras", "Has a daughter or a son of marrying age, and land", "Tem uma filha ou um filho em idade de casar, e terras", "年頃の娘か息子と、土地がある", "Ha una figlia o un figlio in età da marito, e terreni"]],
	["luis", "", ["Descendiente, no se sabe cómo, de Nazario", "A descendant, nobody knows quite how, of Nazario", "Descendente, não se sabe bem como, de Nazario", "どういうわけか、ナサリオの子孫", "Discendente, non si sa come, di Nazario"]],
]

const CASHIERS := ["cajera_noche","cajera_mercamona","cajera_masahorro"]

## Relationships on each neighbour's card
func kin(id: String) -> Array:
	var out: Array = []
	var col: int = {"es": 0, "pt": 2, "br": 2, "ja": 3, "it": 4, "fr": 5}.get(Loc.lang, 1)      # (a language with no column of its own: the English)
	var pick := func(l: Array) -> String: return Loc.own(String(l[col] if l.size() > col else l[1]))
	if id in ["rufino","gumersindo"] and met(id):
		out.append(Loc.t("palmos_ficha_"+id))
	if id in CASHIERS and met(id):
		var friends := []
		for other in CASHIERS:
			if other!=id and met(other):
				friends.append(Loc.t("voc_"+other))
		if friends.size()==1:
			out.append(pick.call(SUNDAY_COFFEE) % friends[0])
		elif friends.size()==2:
			out.append(pick.call(["Los domingos con %s y %s","Sundays with %s and %s","Domingos com %s e %s","日曜は%s、%sと一緒","La domenica con %s e %s","Le dimanche avec %s et %s"]) % friends)
	for row in KIN:
		var a: String = row[0]
		var b: String = row[1]
		if b == "":
			if a == id:
				out.append(pick.call(row[2]))
			continue
		if not (met(a) and met(b)):
			continue
		if a == id:
			out.append(pick.call(row[2]) % _in_line(b))
		elif b == id:
			out.append(pick.call(row[3]) % _in_line(a))
	return out

## a name inside a sentence: "el Pochi", "la mujer del alcalde" (the article in small letters, as one says it)
func _in_line(id: String) -> String:
	if id.begins_with("ruz_"):
		return name_of(id).get_slice(" ",0)
	var nm := name_of(id)
	if Loc.lang in ["pt", "br", "it", "fr"]:   # (the Portuguese lines carry the article themselves: «Irmão da %s»; the Italian none)
		for art in ["El ", "La ", "O ", "A "]:
			if nm.begins_with(art):
				return nm.substr(art.length())
		return nm
	for art in ["El ", "La "]:
		if nm.begins_with(art) and Loc.base() != "en":
			return art.to_lower() + nm.substr(3)
	return nm

# ---------------- the hints ----------------
## a "???" near you and on the screen: the street they were on, counted (the one they are seen on most is the hint)
func _look_round(here: Vector2) -> void:
	var vc: Camera3D = G.get_viewport().get_camera_3d()
	if vc == null:
		return
	var rect: Rect2 = G.get_viewport().get_visible_rect()
	var seen: Dictionary = data()["seen"]
	for id in G.named:
		if met(id) or not GachaS.FIGURES.has(id):
			continue
		var n = G.named[id]
		if n == null or not is_instance_valid(n) or not n.visible or bool(n.away) or (n.p as Vector2).distance_to(here) > SEE:
			continue
		var head: Vector3 = n.global_position + Vector3(0, 1.4, 0)
		if vc.is_position_behind(head) or not rect.has_point(vc.unproject_position(head)):
			continue
		var street := street_at(n.p)
		if street == "":
			continue
		if not (seen.get(id) is Dictionary):
			seen[id] = {}
		seen[id][street] = int(seen[id].get(street, 0)) + 1

static func street_at(p: Vector2, reach := 14.0) -> String:
	if MapData.road_edge_dist(p) < reach and MapData.road_hit != null:
		return String(MapData.road_hit.road["n"])
	return ""

## the hint on a "???"'s card: the street they have been seen on most ("" if never)
func hint(id: String) -> String:
	var s = data()["seen"].get(id)
	if not (s is Dictionary) or s.is_empty():
		return ""
	var best := ""
	var most := -1
	for k in s:
		if int(s[k]) > most:
			most = int(s[k]); best = String(k)
	return best

## where somebody you know goes about: the street of their home
func haunt(id: String) -> String:
	var n = G.named.get(id)
	if n == null or not is_instance_valid(n):
		return ""
	return street_at(n.home, 30.0)

# ---------------- the places ----------------
func places() -> Array:
	var out: Array = []
	for row in PLACES:
		if G.world != null and G.world.get(row[0]) != null:
			out.append(row)
	for row in PLACES_GAME:
		if place_node(row[0]) != null or row[0] == "toro":
			out.append(row)
	return out

func place_node(field: String):
	if field == "recress":
		return G.recress.sala if G.recress != null and G.recress.get("sala") is Node3D and is_instance_valid(G.recress.sala) else null
	if field == "toro":
		return null
	var n = G.world.get(field) if G.world != null else null
	if n == null:
		n = G.get(field)
	return n if n is Node3D and is_instance_valid(n) else null

func place_name(row: Array) -> String:
	var i: int = {"es": 1, "pt": 3, "br": 3, "ja": 4, "it": 5, "fr": 6}.get(Loc.lang, 2)        # [id, es, en, pt, ja, it, fr]; the English where a row has no more
	return String(row[i] if row.size() > i else row[2])

## Names on the enamel tile. Use the same landmarks as the tourist map, plus
## public places already measured by _pass_by. Never use a road as a label.
const Plan = preload("res://scripts/plano_turistico.gd")
const PUBLIC_AREAS := ["ferial", "estacion", "cementerio", "camponuevo", "requejo", "toros", "caridad", "salud", "santaana"]
var _map_places: Dictionary
var _map_town := "-"
var _area := ""

func area_label(pos: Vector2) -> String:
	if _map_town != MapData.town:
		_map_town = MapData.town
		_map_places = Plan.landmark_points()
		_area = ""
	var best := INF
	var name := ""
	var area := ""
	for id in _map_places:
		var key: String = Plan.LEGENDS[id]
		var d := pos.distance_to(_map_places[id]) - (12.0 if _area == key else 0.0)
		if d < best and d < (85.0 if key == "plan_square" else 65.0):
			best = d
			area = key
			name = Loc.t(key)
	for row in PLACES:
		var key: String = row[0]
		if key not in PUBLIC_AREAS or not _boxes.has(key):
			continue
		var place: Array = _boxes[key]
		var d := pos.distance_to(place[0]) - (12.0 if _area == key else 0.0)
		if d < best and d < float(place[1]) + 25.0:
			best = d
			area = key
			name = place_name(row)
	if name.is_empty():
		var edge := MapData.town_radius + (-15.0 if _area == "outside" else 15.0)
		if pos.distance_to(MapData.town_centre) > edge:
			area = "outside"
			name = Loc.t("hud_outskirts")
		else:
			name = "Camuñas" if MapData.town == "camunas" else "Madridejos"
	_area = area
	return name

## The save keeps the old sighting keys. In the address book give directions
## by nearby landmarks, including for sightings saved before the redesign.
func landmarks() -> Dictionary:
	var points := {}
	for row in places():
		var key: String = row[0]
		if not place_open(key) and key not in ["plaza","church","molino","ferial","estacion","cementerio","torre_agua"]:
			continue
		var point = trigger(key)
		if point != null:
			points[key] = [point[0],place_name(row)]
	return points

func nearby(pos: Vector2, points: Dictionary, skip := "") -> String:
	var distance := INF
	var label := ""
	for field in points:
		if field == skip:
			continue
		var d := pos.distance_squared_to(points[field][0])
		if d < distance:
			distance = d
			label = points[field][1]
	return label

func neighbour_area(id: String, known: bool, points: Dictionary) -> String:
	if id == "croqueta":
		return Loc.t("croqueta_agenda")
	if id in ["rufino","gumersindo"]: return Loc.t("palmos_camino")
	if known and id in ["bego","manolo"]: return Loc.t(id+"_agenda")
	if known and id in ["wences","justi"]: return Loc.t("patio_agenda")
	if known and id=="chema": return Loc.t("chema_agenda")
	if id in PIGS:
		return Loc.t("mob_patio")
	if known:
		if id in ["taquillera","taquinoche"]:
			const WindowShift = preload("res://scripts/taquilla.gd")
			var day := id=="taquillera"
			var start := WindowShift.DAY_FROM if day else WindowShift.DAY_TO
			var end := WindowShift.DAY_TO if day else WindowShift.DAY_FROM
			for row in PLACES:
				if row[0]=="estacion": return "%s · %02d:00–%02d:00"%[place_name(row),start,end]
		if id=="dependiente_vet": return Loc.t("vet2_agenda")
		if id=="camarero_onis": return preload("res://scripts/salv_bar.gd").NAME
		if id in CASHIERS or id=="camarero_rize":
			var store := id.trim_prefix("cajera_").trim_prefix("camarero_")
			for row in PLACES:
				if row[0]==store: return place_name(row)
		if GachaS.Centre.TABLE_LOOKS.has(id) or id == "arturito":
			return place_name(["centro_dia","Centro de día","Day centre","Centro de dia","デイセンター","Centro diurno"])
		if GachaS.Fair.NEIGHBOURS.values().has(id):
			return Loc.t("inaug_sitio_toros")
		if id == "marciano" and G.marciano != null:
			var venue := "rize" if G.marciano.dance.is_empty() else "cuevas"
			for row in PLACES:
				if row[0] == venue:
					return place_name(row)
		if id == "ecoletas" and G.eco != null:
			var venue: String = G.eco.venue
			if venue == "casa":
				return place_name(["casa","Descansando","Resting","A descansar","休憩中","A riposo"])
			if venue == "paseo" and G.eco.local_walk:
				venue = "plaza"
			if venue == "banco":
				venue = "paseo"
			if venue == "mercao":
				venue = "ferial"
			for row in PLACES:
				if row[0] == venue:
					return place_name(row)
		if id == "xandro" and G.xandro != null:
			match G.xandro.venue:
				"taller":
					return "Talleres Xandro"
				"casa":
					return place_name(["casa","Descansando","Resting","A descansar","休憩中","A riposo"])
				"gasolinera":
					return place_name(["gasolinera","Gasolinera","Petrol station","Posto de combustível","ガソリンスタンド","Distributore"])
			for row in PLACES:
				if row[0] == G.xandro.venue:
					return place_name(row)
		if id == "koke" and G.koke != null:
			if G.koke.venue == "kueva":
				return "Sala Cavernas KAE · La Kueva"
			for row in PLACES:
				if row[0] == G.koke.venue:
					return place_name(row)
		if id == "emir_kaya":
			return "Tele Dürum"
		if id=="gaseosas" or GachaS.POSTAL_LOOKS.has(id):
			return Loc.t(id+"_agenda")
		if id == "brofost":
			return place_name([id,"Brofost · De noche, en la terraza","Brofost · Café terrace at night","Brofost · À noite na esplanada","Brofost · 夜はテラス席","Brofost · Di sera ai tavolini del bar"])
		if id == "primo":
			return place_name([id,"Primo Armazón · De noche, en la plaza","Primo Armazón · Town square at night","Primo Armazón · À noite na praça","Primo Armazón · 夜は広場","Primo Armazón · Di sera in piazza"])
		if id in ["frutera_cajal","frutero_zaragoza"]:
			return Loc.t(id+"_agenda")
		if id == "boyo" or GachaS.Pizza.UNIFORMS.has(id):
			var shop := id.trim_prefix("reparto_")
			for row in PLACES:
				if row[0] == shop:
					return place_name(row)
		if id in ["moda_gruta_juanma","moda_gruta_josemi"]:
			return Loc.t("moda_gruta")
		if id.begins_with("moda_"):
			return Loc.t(id)
		var n = G.named.get(id)
		if is_instance_valid(n):
			return nearby(n.home,points)
	else:
		var street := hint(id)
		if street != "":
			for road in MapData.roads:
				if road.n == street and not road.p.is_empty():
					return nearby(MapData.nodes[road.p[floori(road.p.size()*0.5)]],points)
	return ""

func place_open(field: String) -> bool:
	return data()["places"].has(field)

func count_places() -> int:
	return places().filter(func(r): return place_open(r[0])).size()

## [centre, radius] of a place: the box round its meshes (the hand-built ones often sit at the town's origin, their
## pieces placed where they go), as game.gd _place_shot measures them
func box(field: String):
	if _boxes.has(field):
		return _boxes[field]
	if field == "toro":
		_boxes[field] = [ToroS.WHERE, 12.0 + float(REACH["toro"])]
		return _boxes[field]
	var node = place_node(field)
	if node == null:
		return null
	var all_b: Array = []
	var town_b: Array = []                       # (the pieces by a street: a set inside, built far off the town, left out)
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		if bb.size.x > 250.0 or bb.size.z > 250.0:
			continue
		all_b.append(bb)
		var cc := bb.get_center()
		if MapData.road_edge_dist(Vector2(cc.x, cc.z)) < 60.0:
			town_b.append(bb)
	var use: Array = town_b if not town_b.is_empty() else all_b      # (past the map's edge -- the cemetery, the water tower -- all of it)
	var c := Vector3(node.global_position)
	var r := 12.0
	if not use.is_empty():
		var b: AABB = use[0]
		for bb in use:
			b = b.merge(bb)
		c = b.get_center()
		r = clampf(maxf(b.size.x, b.size.z) / 2.0, 8.0, 70.0)
	_boxes[field] = [Vector2(c.x, c.z), r + float(REACH.get(field, 0.0))]
	return _boxes[field]

## [where a place is found from, how near you must be, seen only]: its door (or gate) on the map if it has one by it,
## else the middle of its box; scenery past the edge (REACH) its middle and its long reach
func trigger(field: String):
	if _spots.has(field):
		return _spots[field]
	var bx = box(field)
	if bx == null:
		return null
	var c: Vector2 = bx[0]
	if REACH.has(field):
		_spots[field] = [c, float(bx[1]), true]
		return _spots[field]
	var r: float = float(bx[1])
	var at := c
	var node = place_node(field)
	if node != null:
		for k in ["door", "door_out", "gate"]:
			var d = node.get(k)
			# (a Vector2 that has been set, by the place: not a gate that is a body, nor one never put anywhere)
			if d is Vector2 and d != Vector2.ZERO and (d as Vector2).distance_to(c) < r + 30.0:
				at = d
				break
	var near := clampf(r * NEAR_K, NEAR_MIN, NEAR_MAX) + NEAR_ADD
	if at == c:                                  # (no door: from the middle of a big place the street may lie further off
		near = minf(maxf(near, MapData.road_edge_dist(c) + 4.0), r + 20.0)      # than that -- it reaches the street at least)
	_spots[field] = [at, near, false]
	return _spots[field]

## a point on the screen (the camera in use: a scene's, the shop's...)
func _in_sight(at: Vector2, up: float) -> bool:
	var vc: Camera3D = G.get_viewport().get_camera_3d()
	if vc == null:
		return false
	var w := Vector3(at.x, MapData.height(at) + up, at.y)
	return not vc.is_position_behind(w) and G.get_viewport().get_visible_rect().has_point(vc.unproject_position(w))

## passing by: near its door, slowly, with it before your eyes, it is found (`speed`: how fast you go, m/s; -1 as you go)
func _pass_by(p: Vector2, speed := -1.0) -> void:
	if _queue.is_empty() and _boxes.size() < places().size():
		for row in places():
			if not _boxes.has(row[0]):
				_queue.append(row[0])
	if not _queue.is_empty():
		box(_queue.pop_front())                  # (one measured a look: no stall)
	if speed < 0.0:
		speed = (G.in_car.vel as Vector2).length() if G.in_car != null else 0.0
	var pl: Dictionary = data()["places"]
	for row in places():
		var f: String = row[0]
		if pl.has(f) or not _boxes.has(f):
			continue
		var tg = trigger(f)
		if tg == null or p.distance_to(tg[0]) >= float(tg[1]):
			continue
		var far: bool = tg[2]
		if not far and speed >= SLOW:
			continue                             # (driving by: not seen, not found)
		if not _in_sight(tg[0], 10.0 if far else 2.0):
			continue
		pl[f] = true
		note(Loc.t("com_place_found") % place_name(row), false, true)

## the street a place is on
func place_street(field: String) -> String:
	var bx = box(field)
	return street_at(bx[0], 40.0) if bx != null else ""

# ---------------- the counters (Miscelánea) ----------------
## [label key, value as shown]
## [found, all] of the shortcuts (Pretil's atajo.gd, read when asked: the kit is Pretil's)
func _atajos() -> Array:
	if not ResourceLoader.exists("res://scripts/atajo.gd"):
		return [0, 0]
	var r = load("res://scripts/atajo.gd").found_total(G)
	return [int(r[0]), int(r[1])] if r is Array and r.size() >= 2 else [0, 0]

func counters() -> Array:
	var st: Dictionary = G.stats
	var km := func(m: float) -> String: return ("%.1f km" % (m / 1000.0)).replace(".", "," if Loc.comma() else ".")
	var secs := int(float(st.get("com_secs", 0.0)))
	var cuartos: Dictionary = st.get("cuartos", {}) if st.get("cuartos") is Dictionary else {}
	var out: Array = [
		["com_c_folk", "%d / %d" % [count_met(), roster().size()]],
		["com_c_places", "%d / %d" % [count_places(), places().size()]],
		["com_c_saffron", str(int(st.get("azafran_cogido", G.saffron)))],
		["com_c_atajos", "%d / %d" % _atajos()],      # (the shortcuts found: Pretil's atajo.gd; the user, 12 Dec 2026)
		["com_c_cacas", str(int(st.get("cacas", 0)))],
		["com_c_earned", "%d €" % int(st.get("com_earned", 0))],
		["com_c_foot", km.call(float(st.get("com_m_foot", 0.0)))],
		["com_c_car", km.call(float(st.get("com_m_car", 0.0)))],
		["com_c_talks", str(int(st.get("com_talks", 0)))],
		["com_c_days", str(int(G.day_n) + 1)],
		["com_c_hours", "%d h %02d min" % [secs / 3600, (secs / 60) % 60]],
		["com_c_letters", str(G.cartas.letters().size() if G.cartas != null else 0)],
		["com_c_arrests", str(int(st.get("com_arrests", 0)))],
		["com_c_escapes", str(int(st.get("com_escapes", 0)))],
		["com_c_steals", str(int(st.get("com_steals", 0)))],
		["com_c_bumped", str(int(G.bumped))],
		["com_c_broken", str(int(st.get("com_broken", 0)))],
		["com_c_box", str(int(st.get("box_wins", 0)))],
		["com_c_jamon", str(int(st.get("jamon_wins", 0)))],
		["com_c_chess", str(int(st.get("ajedrez_wins", 0)))],
		["com_c_bets", Loc.t("com_c_bets_v") % [int(cuartos.get("n", 0)), int(cuartos.get("won", 0))]],
		["com_c_gacha", "%d / %d" % [G.gacha.owned() if G.gacha != null else 0, G.gacha.total() if G.gacha != null else GachaS.FIGURES.size()]],
	]
	return out
