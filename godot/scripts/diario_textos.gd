extends RefCounted
## The edition is rebuilt from its facts when opened, including after a language change.
## Section, scene, inset portrait, headline, report, pull quote and optional caption and attribution.
const NEWS := {
	"aceite": ["m1", "almuerzo", ""],
	"oil": ["m1", "botella", ""],
	"time": ["m1", "motin", ""],
	"velatorio": ["m2","camposanto","maruja","La Maruja llega a tiempo de las pastas","La Maruja ha llegao al velatorio en coche. Pa la vuelta ha pedío una bolsa. Dice que tiene gente en casa.","«De las de almendra no quedaba ni el papel»."],
	"movil": ["d1_m1","plaza","josefa","Vuelve a dar señal la Josefa","Arreglao el móvil, la Josefa ha llamao a media agenda pa preguntar si se la oía. La otra media la ha oío desde la plaza.","«Que dice que si me oyes»."],
	"puente": ["d1_m2","plaza","alberto","El puente se queda donde estaba","Después de tanto papel y tanta firma, ya se puede cruzar otra vez. Hay quien ha ido y ha vuelto tres veces por el gusto de pasar.","«Decían que se caía y aquí estamos»."],
	"herencia": ["reg_herencia","casa","paca","La herencia traía letra pequeña","La Paca ha echao las cuentas de la cá la Eufrasia. Traía llaves, corral y diez mil euros de deuda. Las llaves son lo de menos.","«Mañana, a buscar faena»."],
	"vizum": ["reg_vizum","plaza","josefa","La Josefa descubre el Vizum","Han llegao veinte euros por el móvil. La Josefa ha mirao dos veces en el monedero, por si acaso.","«¿Y ahora por dónde salen?»."],
	"koke": ["koke_story_title","noche","koke","El Kokas ya tiene quien lo lleve","Termina el primer turno al volante del taxi. A los pasajeros les han preguntao por el viaje y han dicho que mu corto.","«Si llego a saberlo, me siento delante»."],
	"xandro": ["xandro_story_title","noche","xandro","Hay premio en la primera carrera","El Xandro ya ha repartío el dinero. En la meta hay más gente explicando cómo se toma la curva que gente que la ha tomao.","«Yo la habría cogío más abierta»."],
	"eco": ["eco_title","plaza","ecoletas","Los abuelos estrenan mascarilla","El Ecoletas da por terminao el reparto. En el banco de la plaza se conocen tos por las cejas y a uno por la forma de resoplar.","«Ese que protesta es el mismo de ayer»."],
	"estacion": ["est_title","estacion","alberto","¡La estación se queda abierta!","Celebración en la estación tras tanto viaje de despacho en despacho. El primero en llegar ha preguntao si toavía daba tiempo a irse.","«Ahora que abre, me quedo»."],
	"juani": ["ju_title","camposanto","juani","La Juani vuelve con pruebas","La cámara ha vuelto del cementerio con una aparición grabá. En el pueblo hay dos bandos y los dos quieren ver la cinta otra vez.","«Ponlo despacio, que ese me suena»."],
	"careta": ["careta_title","plaza","eusebio","El Eusebio ya tiene otra cara","Hay careta nueva en el kiosco. Los del almuerzo aseguran que, con tal de que siga apuntando lo que deben, le conocen igual.","«Por el bigote, mayormente»."],
	"trapos": ["trapos_title","aparador","eufrasia","APARECE EL APARADOR DE LA EUFRASIA",
		"El mueble de la difunta ha aparecío en una tienda de segunda mano. Nadie recuerda haberlo sacao de su casa, aunque medio pueblo sabía ande estaba.",
		"«Yo de eso no sé ná»,","La Eufrasia, en vida. El aparador, en Cash Mover.","aseguran catorce vecinos."],
	"descansemos": ["qp_title","plaza","","NADIE LA MATÓ: GANÓ LA TELE"],
	"rosco": ["ro_title","archivo","","RADIO PATIO ESTRENA ROSCO: VEINTICUATRO LETRAS Y NINGUNA X"],
	"coartadas": ["co_title","plaza","","FUENTEOVEJUNA: nadie sabe quién entró primero, pero tos saben quién entró detrás"],
	"autos": ["au_title","autos","","El transporte público de Madridejos registra su mejor noche en décadas"],
	"olivas": ["ol_title","olivas","","Una familia de Madridejos consigue repartir una herencia sin dejarse de hablar"],
	"archivo": ["ar_title","archivo","","Dos mellizas nacidas en días distintos\nprovocan una crisis en la radio local"],
	"sintrom": ["sin_title","sintrom","","El IMSERSO toma Cavernas"],
	"mazo": ["mazo_title","costura","","La plaza vuelve a abrir y la Josefa\nrecupera la máquina de coser",
		"Tras años de abandono, Madridejos recupera su plaza de toros. La inauguración ha terminao con una devolución de mobiliario y tres vecinos que han preferío no hacer declaraciones.",
		"«Yo venía a ver los toros».","La Josefa, la Reme y Modesto el Chato en la taquilla.","Un aficionado"],
	"menu": ["josefa_menu_title","plaza","josefa","El menú llega a la mesa","Tras el revuelo en lo del Henry, la Josefa ya tiene su menú. Se abre el debate de si el pan cuenta como cubierto.","«A mí dame la punta»."],
	"luis": ["luis_title","noche","luis","Don Luis gana clientela","Corren rumores sobre las salsas de la competencia. Don Luis, preguntao por la redacción, ha ofrecío una servilleta.","«¿Con tó?»."],
	"recress": ["rec_title","recress","katakumba","Vuelven a abrir los Recress","Se encienden las máquinas y ya hay cola. Varios padres han entrao a buscar a sus hijos y ahora son los hijos los que esperan fuera.","«Una partida y nos vamos»."],
	"ajedrez": ["aj_title","plaza","alcalde","El alcalde mueve ficha","En la plaza se juega al ajedrez con gente de carne y hueso. Un vecino al que l'á tocao torre pregunta si se puede sentar.","«En diagonal me mareo»."],
	"tomasa": ["tomasa_title","plaza","tomasa","La Tomasa recibe su paquete","El paquete ha llegao a manos de la Tomasa. Tres vecinas han coincidío en el portal por pura casualidad.","«Yo bajaba a por el pan»."],
	"pili": ["pili_title","plaza","pili","Ya hay bacaladitos pa la Pili","El recao de la Pili se ha resuelto. Ha llegao el pescao y detrás, sin que nadie los llamara, dos gatos y un cuñao.","«Solo venía a saludar»."],
	"bragas": ["bragas_title","plaza","josefa","Recao discreto en el mercao","La Josefa ya tiene lo que había encargao. Por deseo expreso de la interesada, este diario se abstiene de publicar la talla.","«Que no se entere nadie»."],
	"pintadas": ["chiki_title","noche","chiki","La peña deja su firma","La Chiki da la faena por terminá. A juzgar por las manos de los presentes, casi toa la pintura ha ido a parar a la pared.","«Esto con dos lavaos se quita»."],
	"casa": ["casa_title","casa","paca","¡La casa ya está pagá!","Liquidada la deuda de la herencia. Por primera vez desde que se abrió el testamento, el buzón da menos miedo que el tejao.","«La llave era lo más barato»."],
	"rey_bomba": ["vs_bomb","verano_bomba","","Se vació la piscina.\nEl agua se quedó dentro",
		"Los testigos del salto de 1987 coinciden por fin. Cuando Sinaí Heredia cayó al agua, el resto ya había salío a merendar. La repetición ha dejao una marca en el metro del socorrista y otra en el bocadillo del fotógrafo.",
		"«Jolines, macho. Ha salío hasta el del flotador».","Reconstrucción del salto en el vaso grande.","Julito Tomate"],
	"toalla_heredia": ["vs_towel","verano_familias","","Treinta años de disputa\ny una sola sombrilla",
		"Los Heredia y los González de la Ruz han comparao dos fotos de 1996. Las dos familias tenían la sombra prometía. Una antes de comer y la otra después. El acuerdo se ha firmao con pan, tomate y aceite de la casa.",
		"«Pa esto no hacía falta un notario, troncos».","Los González de la Ruz, junto al lugar de los hechos.","Carlota"],
	"petanca": ["petanca_titulo","petanca","","El VAR llega a la petanca\n28 años tarde",
		"El subcampeón de 1998 exige que se revise el milímetro que decidió la final. El árbitro, que era él mismo, se niega a declarar. El municipal de este año se ha resuelto sin incidentes.",
		"«A mí que me mida otro».","Arturito el Bolas en la pista del centro de día.","Arturito el Bolas"],
	"hermanos_noria": ["noria_titulo","del_alamo","","Dos hermanos hacen las paces\ntras cuarenta años de discusión",
		"Una partida de tute ha servío pa esclarecer una disputa familiar que se remontaba a finales de los setenta. Los hermanos ya han quedao pa tomar café mañana.",
		"«Las cuentas estaban bien. Lo que estaba mal era mi hermano».","Facundo y Raimundo Del Álamo, en el centro de día.","Facundo, el Bocachancla"],
	"jamon": ["ham_title","plaza","henry","Llega el jamón de los jueves","La entrega ha terminao con éxito. Ya hay una barra de pan abierta de par en par.","«El cuscurro es mío»."],
	"recao": ["recao_title","plaza","josefa","Recao del martes resuelto","Del puesto a su destino y con el cambio bien contao. El mercao sigue abierto por si falta algo.","«Si vuelves, tráeme perejil»."],
	"trabajos": ["di_jobs","plaza","faenas","Otra faena despachá","Se ha cobrao el jornal. En la plaza preguntan si mañana habrá más trabajo.","«Mañana te digo»."],
	"javi": ["reg_javi","plaza","javi","El reparto del Javi llega a destino","Encargo entregao y jornal en el bolsillo. En el asador ya están preparando el siguiente.","«Y sin sentarse a comer»."],
	"box": ["mg_box","noche","vip","Victoria en el cuadrilátero","El combate tiene ganador. En primera fila aseguran que el mejor golpe lo han visto venir tos menos uno.","«Yo estaba mirando el reloj»."],
	"riña": ["mg_jamon","plaza","henry","El jamón sale de la montonera","Se ha resuelto la disputa por el asao. El jamón ha salío entero, que era lo que más preocupaba.","«Ahora a ver quién lo corta»."],
	"tablero": ["mg_ajedrez","plaza","alcalde","Jaque mate en la plaza","Terminada la partida, el rey vuelve a casa por su propio pie.","«Que alguien despierte al alfil»."],
	"taxi": ["mg_kokas","noche","koke","El taxi cierra la jornada","El Kokas ha hecho caja. El último cliente ha pedío parar donde siempre y tos sabían ande era.","«Aquí mismo, a la sombrita»."],
	"carrera": ["reg_carreras","noche","xandro","Otra carrera con premio","Se ha repartío el premio de la carrera. La afición ya discute el resultado con una precisión de medio coche.","«Desde aquí se veía mejor»."],
	"apuestas": ["mg_apuestas","plaza","cuartos","Acierto en la porra","El Cuartos ha echao las cuentas y toca cobrar. Hay tres testigos que ya lo sabían desde ayer.","«Lo dije antes del descanso»."],
	"maquina": ["reg_recress_juegos","recress","katakumba","Se oyen aplausos en los Recress","Una partida pa recordar. El público ha esperao a que terminara pa explicar cómo se juega.","«Déjame una, que ahora ya sé»."],
	"perchos": ["di_match","plaza","","Los perchos tienen ganador","Se ha terminao la partida. Los que miraban han pedío otra pa resolver la discusión.","«La próxima, a dobles»."]
}
const OIL := {
	6:["¡Seis de seis y ni una gota fuera!", "El Eusebio ha contao las botellas dos veces. A la tercera le han quitao la caja, que se enfriaban las tostás.", "El Eusebio, que aún no se lo cree.", "«Te daba un abrazo, pero he visto cómo conduces».", "El Eusebio, testigo del milagro"],
	5:["Cinco botellas y una baja", "Han llegao cinco botellas al kiosco. A la que falta le han guardao un minuto de silencio y una rebaná.", "El Eusebio ha hecho las cuentas.", "«Las otras estarán con Dios, digo yo».", "El Eusebio, conforme"],
	4:["Se salva el almuerzo por cuatro", "Cuatro botellas han llegao al kiosco. De las otras dos se sabe que salieron juntas de la Cooperativa.", "El Eusebio da por bueno el recuento.", "«Las otras estarán con Dios, digo yo».", "El Eusebio, conforme"],
	3:["Media caja pa un almuerzo entero", "Tres botellas han llegao sanas y salvas. El Eusebio ha dao la vuelta a la caja por si había otro piso.", "El Eusebio, a mitad de cuentas.", "«Las otras estarán con Dios, digo yo».", "El Eusebio, conforme"],
	2:["Dos botellas pa dos turnos", "El Eusebio ha abierto una botella en la barra y otra en la terraza. Los que estaban en la puerta se han tenío que decidir.", "El Eusebio organiza la cola.", "«A tostá por cabeza y a rezar».", "El Eusebio, al mando del reparto"],
	1:["Una botella pa tó el pueblo", "El Eusebio ha cogío un pincel y va untando el pan mesa por mesa. El que pida doble, que se ponga otra vez a la cola.", "El Eusebio pide calma. Y un pincel más chico.", "«A tostá por cabeza y a rezar».", "El Eusebio, al mando del reparto"]
}

static func failed(id: String) -> bool:
	return id in ["oil","time"]

static func _title(issue: Dictionary) -> String:
	if issue.id=="mazo" and issue.get("previa",false):
		return "Primer concurso de recortes y la Josefa\nrecupera la máquina de coser"
	return Loc.own(NEWS[issue.id][3])

static func headline(issue: Dictionary) -> String:
	var id := String(issue.id)
	if id=="descansemos": return Loc.t("qp_news")
	if id=="rosco": return Loc.t("ro_news")
	if id=="coartadas": return Loc.t("co_news")
	if id=="autos": return Loc.t("au_news")
	if id=="olivas": return Loc.t("ol_news")
	if id=="archivo": return Loc.t("ar_news")
	if id=="sintrom":
		return Loc.t("sin_news")
	if failed(id):
		return Loc.t("fail_" + id + "_t")
	var n := int(issue.get("n", 0))
	if Loc.lang == "es":
		return Loc.own(OIL[n][0]) if id == "aceite" else _title(issue).replace("\n"," ")
	if id == "aceite":
		return Loc.t("di_oil") % n
	return Loc.t(NEWS[id][0])

static func article(issue: Dictionary) -> Dictionary:
	var id := String(issue.id)
	var row: Array = NEWS[id]
	var section: String = Loc.t(row[0])
	var n := int(issue.get("n", 0))
	var article_text := {"scene":row[1], "person":row[2], "title":headline(issue), "section":section,
		"bad":failed(id), "lead":Loc.t("mission_done"), "caption":section, "credit":Loc.t("di_staff"),
		"quote":Loc.t("di_word"), "body":Loc.t("di_report") % section}
	if id in ["coartadas","rosco","descansemos"]:
		var pre: String = {"coartadas":"co","rosco":"ro"}.get(id,"qp")
		article_text.body = Loc.t(pre+"_report")
		article_text.quote = Loc.t(pre+"_quote")
		article_text.caption = Loc.t(pre+"_caption")
		article_text.credit = Loc.t({"coartadas":"n_alcalde","rosco":"n_justi"}.get(id,"n_maruja"))
	elif id=="autos":
		article_text.body = Loc.t("au_report")
		article_text.quote = Loc.t("au_quote")
		article_text.caption = Loc.t("au_caption")
		article_text.credit = Loc.t("n_koke")
	elif id=="olivas":
		article_text.body = Loc.t("ol_report")
		article_text.quote = Loc.t("ol_quote")
		article_text.caption = Loc.t("ol_caption")
		article_text.credit = Loc.t("n_paca")
	elif id=="archivo":
		article_text.body = Loc.t("ar_report")
		article_text.quote = Loc.t("ar_quote")
		article_text.caption = Loc.t("ar_caption")
		article_text.credit = Loc.t("n_maruja")
	elif id=="sintrom":
		article_text.body = Loc.t("sin_report")
		article_text.quote = "«"+Loc.t("sin_worm")[0]+"»"
		article_text.caption = Loc.t("sin_caption")
		article_text.credit = Loc.t("n_genaro")
	elif failed(id):
		article_text.lead = Loc.t("di_" + id + "_lead")
		article_text.body = Loc.t("fail_" + id)
		article_text.caption = Loc.t("di_" + id + "_photo")
		article_text.quote = Loc.t("di_" + id + "_quote")
		article_text.credit = Loc.t("di_" + id + "_credit")
	elif id == "aceite":
		article_text.lead = Loc.t("di_full" if n == 6 else "di_some") % n
		if Loc.lang == "es":
			var oil: Array = OIL[n].map(func(s): return Loc.own(s))
			article_text.body = oil[1]
			article_text.caption = oil[2]
			article_text.quote = oil[3]
			article_text.credit = oil[4]
		else:
			article_text.body = Loc.t("eusebio_thanks")
			article_text.caption = Loc.t("n_eusebio")
			article_text.quote = Loc.t("eusebio_6") if n == 6 else Loc.t("eusebio_mid" if n >= 3 else "eusebio_low") % n
			article_text.credit = Loc.t("n_eusebio")
	elif Loc.lang == "es":
		var title := _title(issue)
		if "\n" in title:
			article_text.title = title.to_upper()
		article_text.body = Loc.own(row[4])
		if id=="mazo" and issue.get("previa",false):
			article_text.body = Loc.own("El primer concurso de recortes de la plaza restaurada ha terminao con una devolución de mobiliario y tres vecinos que han preferío no hacer declaraciones.")
		article_text.quote = Loc.own(String(row[5])).strip_edges()
		if row.size() >= 8:
			article_text.caption = row[6]
			article_text.credit = row[7]
	elif Loc.TX.has("chisme_" + id + "_bien"):
		article_text.body = " ".join(Loc.t("chisme_" + id + "_bien")[0])
	return article_text
