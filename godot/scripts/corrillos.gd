extends RefCounted
## Each scene has a fixed first speaker and four alternating bubbles.
## Pair keys are alphabetical. The first speaker need not be.
const PAIRS := {
	"eusebio|rufino": ["eusebio","palmos_eusebio"],
	"gumersindo|maruja": ["maruja","palmos_maruja"],
	"gumersindo|rufino": ["rufino","palmos_padre","palmos_tractor","palmos_oliva","palmos_agua"],
	"facundo|raimundo": ["facundo", "noria_lindes", "noria_verbena"],
	"arturito|facundo": ["facundo", "noria_milimetro"],
	"facundo|loli": ["facundo", "noria_plaza_fija"],
	"facundo|tiburcia": ["tiburcia", "noria_entrada_salida"],
	"paca|raimundo": ["paca", "noria_testigo"],
	"raimundo|venancio": ["raimundo", "noria_esquela","ven_raimundo"],
	"asuncion|felipe": ["asuncion", "noria_percho_cena", "noria_percho_casa"],
	"asuncion|lola_tute": ["asuncion", "noria_punto"],
	"asuncion|josefa": ["asuncion", "noria_puntilla"],
	"cuartos|lola_tute": ["lola_tute", "noria_baraja"],
	"lola_tute|tiburcia": ["lola_tute", "noria_senas"],
	"lola_tute|raimundo": ["lola_tute", "noria_pareja"],
	"frutera_cajal|frutero_zaragoza": ["frutero_zaragoza","vec_tomates","vec_espia","vec_fruta_paseo","che_pera","che_cine","che_flores","che_cena","che_dos","che_carta","che_paseo","che_ojos","che_boda"],
	"camarero_onis|camarero_rize": ["camarero_onis","vec_dos_barras","vec_dos_cafes"],
	"boyo|frutero_zaragoza": ["boyo","vec_comparar"],
	"cajera_mercamona|cajera_noche": ["cajera_noche","vec_pitido"],
	"cajera_masahorro|cajera_mercamona": ["cajera_mercamona","vec_moneda_carro","vec_primera_fila"],
	"cajera_masahorro|cajera_noche": ["cajera_masahorro","vec_ticket_largo"],
	"chiki|dependiente_vet": ["dependiente_vet","vec_peso_perra","vec_de_croqueta"],
	"dependiente_vet|tiburcia": ["tiburcia","vec_saludo_loro"],
	"cajera_masahorro|dependiente_vet": ["dependiente_vet","vec_pienso_oferta"],
	"frutera_cajal|paca": ["frutera_cajal","vec_cesta"],
	"frutero_zaragoza|sinai_hijo": ["frutero_zaragoza","vec_sandia"],
	"camarero_rize|marciano": ["camarero_rize","vec_cafe_ritmo"],
	"camarero_onis|vasile": ["camarero_onis","vec_ronda_fiada"],
	"moda_dario|moda_gruta_juanma": ["moda_gruta_juanma","vec_flequillo"],
	"kiko|moda_gruta_josemi": ["moda_gruta_josemi","vec_tinta"],
	"felipe|moda_tinf_barberia": ["moda_tinf_barberia","vec_patilla"],
	"maruja|moda_pelu": ["maruja","vec_permanente"],
	"dolores|moda_cantos": ["moda_cantos","vec_plantillas"],
	"cuartos|taquillera": ["cuartos","vec_quiniela"],
	"lucia|rufiano": ["rufiano","vec_cupon"],
	"arturito|multiusos": ["multiusos","vec_bolas"],
	"primo|salva": ["salva","vec_ausente"],
	"brofost|pescadera": ["brofost","vec_congelao"],
	"reparto_miguelangel|xandro": ["reparto_miguelangel","vec_atajo"],
	"reparto_toti|taquinoche": ["reparto_toti","vec_pizza_frio"],
	"emir_kaya|vip": ["emir_kaya","vec_timbre"],
	"ezequiel|gaseosas": ["gaseosas","vec_retorno"],
	"dalia|fatima": ["fatima","vec_ojo"],
	"maxi|moda_real_grados": ["maxi","vec_maxioferta"],
	"feliciano|henry": ["feliciano","vec_jueves"],
	"estanquera|pochi": ["estanquera","vec_mechero"],
	"faenas|sinai_padre": ["faenas","vec_jornal"],
	"dronero|genaro": ["dronero","vec_aire"],
	"moda_disfraces|moda_tetoqa": ["moda_disfraces","vec_joyas"],
	"boyo|moda_romeral": ["boyo","vec_cortina"],
	"alberto|copista": ["alberto","vec_firmas"],
	"abraham|chino": ["chino","vec_mando"],
	"miriam|ruz_hija": ["miriam","vec_chicle"],
	"moha|saturnino": ["saturnino","vec_reclamo_moha"],
	"saturnino|tiburcia": ["saturnino","vec_ojo_pato"],
	"frutera_cajal|tiburcia": ["tiburcia","vec_saludo_peras"],
	"frutero_zaragoza|ruben_macros": ["ruben_macros","vec_melon_peso"],
	"camarero_rize|koke": ["koke","vec_taxi_cafe"],
	"camarero_onis|solteron": ["solteron","vec_cafe_onis"],
	"moda_gruta_josemi|moda_gruta_juanma": ["moda_gruta_juanma","vec_nuca"],
	"moda_dario|moda_tinf_barberia": ["moda_tinf_barberia","vec_degradado"],
	"moda_pelu|pili": ["moda_pelu","vec_secador"],
	"manuela|moda_cantos": ["moda_cantos","vec_boda_tacon"],
	"juani|venancio": ["juani","vec_sombra_tumba","ven_juani","ju_venancio","ju_flores"],
	"juani|multiusos": ["juani","ju_multiusos","ju_barrido","ju_porton","ju_llaves"],
	"anselmo|juani": ["juani","ju_anselmo","ju_bendita","ju_pecado","ju_campana"],
	"juani|paca": ["juani","ju_paca","ju_gotera","ju_azulejo","ju_misa"],
	"juani|maruja": ["juani","ju_maruja","ju_esquela","ju_mentira"],
	"anselmo|venancio": ["anselmo","vec_colecta","ven_anselmo"],
	"dolores|venancio": ["dolores","vec_salud_entierro","ven_dolores"],
	"gachitas|venancio": ["gachitas","gc_venancio","ven_gachitas"],
	"tiburcia|venancio": ["tiburcia","ven_tiburcia"],
	"cuartos|rufiano": ["cuartos","vec_empate"],
	"arturito|felipe": ["arturito","vec_metro_perchos"],
	"juani|tiburcia": ["tiburcia","vec_saludo_espiritu","ju_tiburcia","ju_fila"],
	"maximiliano|tiburcia": ["tiburcia","vec_saludo_ruedas"],
	"josefa|tiburcia": ["tiburcia","vec_audio_largo"],
	"chema|chiki": ["chema","vec_retratista"],
	"alcalde|alcaldesa": ["alcalde","vicky_foto"],
	"alcaldesa|maruja": ["maruja","vicky_banco"],
	"alcalde|chema": ["chema","vec_corte_cinta"],
	"ecoletas|multiusos": ["ecoletas","vec_reciclaje"],
	"alcalde|ecoletas": ["ecoletas","vec_arboles"],
	"eusebio|salva": ["eusebio","vec_sellos"],
	"chechu|henry": ["chechu","vec_vaso_corto"],
	"manuela|primo": ["primo","vec_botas_primo"],
	"brofost|gaseosas": ["brofost","vec_hielo_reparto"],
	"reparto_miguelangel|reparto_toti": ["reparto_miguelangel","vec_pizza_portal"],
	"chechu|emir_kaya": ["emir_kaya","vec_perro_esquina"],
	"gaseosas|maximiliano": ["gaseosas","vec_reloj_carrera"],
	"kevin|nino_negro": ["kevin","vec_merienda"],
	"abraham|kevin": ["abraham","vec_dos_mandos"],
	"julito|mariajo": ["julito","vec_silbato"],
	"julito|toni_pato": ["julito","vec_cronometro"],
	"julio_jogan|toni_pato": ["julio_jogan","vec_ladrillos"],
	"anselmo|felisa_tesorera": ["felisa_tesorera","vec_cepillo"],
	"foski|frank": ["frank","vec_bombos"],
	"angelus|bego": ["angelus","an_bego","an2_bego","an3_bego"],
	"angelus|manolo": ["angelus","an_manolo","an2_manolo","an3_manolo"],
	"angelus|justi": ["angelus","an_justi","an2_justi","an3_justi"],
	"angelus|wences": ["angelus","an_wences","an2_wences","an3_wences"],
	"angelus|frank": ["angelus","vec_volumen","an_frank","an2_frank","an3_frank"],
	"angelus|ezequiel": ["ezequiel","vec_botellines","an_ezequiel","an2_ezequiel","an3_ezequiel"],
	"angelus|gachitas": ["gachitas","gc_angelus","an_gachitas","an2_gachitas","an3_gachitas"],
	"foski|kiko": ["foski","vec_tatuaje"],
	"josefa|vip": ["vip","vec_memoria"],
	"edut|vasile": ["edut","vec_cabra_plazo"],
	"jonathan|ramirez": ["ramirez","vec_escape"],
	"lucia|pochi": ["lucia","vec_manos"],
	"fatima|tomasa": ["tomasa","vec_gafas_tomasa"],
	"dalia|tomasa": ["dalia","vec_letra_chica"],
	"edmundo|venancio": ["venancio","ven_edmundo","ed_herederos"],
	"edmundo|maxi": ["edmundo","vec_descuento"],
	"feliciano|javi": ["javi","vec_pollo_jueves"],
	"estanquera|eusebio": ["estanquera","vec_cambio_suelto"],
	"faenas|genaro": ["faenas","vec_viento_trilla"],
	"moda_koketa|moda_tetoqa": ["moda_koketa","vec_pendientes"],
	"moda_disfraces|moda_romeral": ["moda_disfraces","vec_fantasma"],
	"moda_amv|moda_real_grados": ["moda_real_grados","vec_encoger"],
	"moda_aldonza|moda_koketa": ["moda_aldonza","vec_escaparates"],
	"javi|pescadera": ["pescadera","vec_olor_manos"],
	"copista|dronero": ["copista","vec_foto_aerea"],
	"bego|manolo": ["bego","vec_fichas"],
	"justi|wences": ["wences","vec_micro"],
	"taquillera|taquinoche": ["taquillera","vec_billete_vuelta"],
	"diurno|ramirez": ["diurno","vec_saludo_militar"],
	"nocturno|tiburcia": ["nocturno","vec_buenas_noches"],
	"chiki|tiburcia": ["chiki","vec_modelo_mano"],
	"edmundo|paca": ["paca","vec_cuenta_pan"],
	"chema|pili": ["pili","vec_foto_boda"],
	"ecoletas|edut": ["edut","vec_reciclaje_cabra"],
	"julito|nino_negro": ["julito","vec_merienda_piscina"],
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
	"maite|viuda": ["maite","padel_grupo","padel_cuenta"],
	"nuria|viuda": ["nuria","padel_perdona","padel_dentista"],
	"maite|nuria": ["maite","padel_seguro","padel_bote"],
	"divorciado|viuda": ["divorciado","cena_viuda","video_viuda","clausula_viuda"],
	"solteron|viuda": ["viuda","soltero_viuda","soltero_boda"],
	"izan_pre|solteron": ["izan_pre","soltero_aura","soltero_pre"],
	"ruben_macros|solteron": ["ruben_macros","soltero_deficit","soltero_pecho"],
	"julio_jogan|solteron": ["solteron","soltero_rodilla"],
	"maite|solteron": ["solteron","soltero_dobles"],
	"nuria|solteron": ["solteron","soltero_numero"],
	"koke|solteron": ["solteron","soltero_taxi"],
	"marciano|solteron": ["solteron","soltero_cortado"],
	"maximiliano|solteron": ["maximiliano","soltero_carrera"],
	"divorciado|solteron": ["solteron","tenis_faltas","tenis_pared"],
	"koke|xandro": ["koke","taxi"],
	"diurno|nocturno": ["diurno","turno"],
	"alberto|alcalde": ["alberto","bache"],
	"henry|luis": ["henry","clientela"],
}
const LOCAL := ["pan","banco","persianas","medias","hora","silla","perro","recado","secreto","cola"]
const NEWS := {
	"pisto":["gachitas","chiki"],
	"expo":["chiki","gachitas"],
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
# These scenes need a till, display or bar in front of the speakers.
const AT_POST := ["frutera_cajal|paca","frutera_cajal|tiburcia","frutero_zaragoza|sinai_hijo",
	"frutero_zaragoza|ruben_macros","camarero_rize|koke","camarero_rize|marciano"]
const COUNTERS := {
	"frutera_cajal":"vec_peras",
	"frutero_zaragoza":"vec_rabito",
	"camarero_rize":"vec_cortao",
	"camarero_onis":"vec_platillo",
}
const VOICES := {
	"loli":"loli_aceite",
	"boyo":"boyo_cambio","vasile":"euro","edut":"cabras","chino":"tienda","alcalde":"instancia",
	"ruz_padre":"cortesia","ruz_madre":"cortesia","ruz_hijo":"cortesia","ruz_hija":"bronca",
	"mariajo":"marido","sinai_padre":"sueno","victoria_heredia":"pasota","abraham":"nivel"
}

var _fruit_left := []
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

# Los recuerdos los inicia quien le conoció entonces. Alternan con lo de hoy.
const MONEDERO := {
	"paca":2, "ecoletas":2, "angelus":2, "alberto":2, "multiusos":2, "maruja":2,
	"foski":3, "marciano":3, "chema":3, "frank":3, "moda_tinf_barberia":3, "bego":3,
	"felisa_tesorera":4, "anselmo":4, "eusebio":4, "ramirez":4,
}

func choose(c: Dictionary, key: String, g) -> void:
	var a = c.a
	var b = c.b
	var topic := ""
	var first = a
	var witness = b if a.id=="edmundo" else (a if b.id=="edmundo" else null)
	if witness!=null and MONEDERO.has(witness.id) and g.folk.amistad.level("edmundo")>=MONEDERO[witness.id] and last.get(key)!="ed_antes_"+witness.id:
		first = witness
		topic = "ed_antes_"+witness.id
	elif key in ["koke|solteron","marciano|solteron"] and not g.tenis.soltero.dance.is_empty():
		first = a if a.id=="solteron" else b
		topic = "soltero_dj" if key=="marciano|solteron" else "soltero_vuelta"
	elif key=="divorciado|viuda" and g.stats.has("hip_fin"):
		first = a if a.id=="viuda" else b
		topic = "hip_"+str(g.stats.hip_fin)
	elif PAIRS.has(key) and (key not in AT_POST or not g.paseos.out(a if COUNTERS.has(a.id) else b)):
		var row: Array = PAIRS[key]
		first = a if a.id == row[0] else b
		if key=="frutera_cajal|frutero_zaragoza":
			# Solo dos citas por semana. Agotar las anécdotas antes de repetir.
			if _fruit_left.is_empty(): _fruit_left = row.slice(1)
			topic = _pick(_fruit_left,key)
			_fruit_left.erase(topic)
		else:
			topic = _pick(row.slice(1),key)
		if key=="taquillera|taquinoche" and g.taquilla.relief==g.taquilla.n2:
			topic = "vec_relevo_manana"
		if key == "mariajo|ruz_madre" and _known(g.stats,"toalla_heredia"):
			topic = "merienda"
	elif a.id=="angelus" or b.id=="angelus":
		first = a if a.id=="angelus" else b
		var other = b if first==a else a
		var partner: String = other.id
		if partner=="" or not Loc.TX.has("cruce_an_"+partner):
			partner = other.age_group if other.age_group in ["kid","young","adult","old"] else "adult"
			topic = _pick(["an_"+partner,"an2_"+partner,"an_calle"],key)
		else:
			var options := ["an_"+partner,"an2_"+partner]
			if Loc.TX.has("cruce_an3_"+partner): options.append("an3_"+partner)
			topic = _pick(options,key)
		if partner=="tiburcia": first = other
	elif a.id == "gachitas" or b.id == "gachitas":
		# The four older pairings above keep their own opening speakers.
		# For everyone else the cook opens, even if the other has a VOICES entry.
		first = a if a.id == "gachitas" else b
		var other = b if first == a else a
		topic = "gc_" + other.id
		if other.id=="frutera_cajal" and g.paseos.out(other):
			first = other # Fuera de la frutería pregunta Chelo por la receta.
			topic = "che_gachitas"
		elif other.id == "" or (COUNTERS.has(other.id) and g.paseos.out(other)) or not Loc.TX.has("cruce_" + topic):
			topic = _pick(GACHITAS_STREET.get(other.age_group,GACHITAS_STREET.adult),key)
	elif a.id=="venancio" or b.id=="venancio":
		first = a if a.id=="venancio" else b
		var other = b if first==a else a
		topic = "ven_"+other.id
		if other.id=="" or not Loc.TX.has("cruce_"+topic):
			var age: String = other.age_group if other.age_group in ["kid","young","old"] else "adult"
			topic = _pick(["ven_"+age,"ven_"+age+"_b"],key)
	elif a.id=="juani" or b.id=="juani":
		first = a if a.id=="juani" else b
		var other = b if first==a else a
		topic = "ju_"+other.id
		if other.id=="" or not Loc.TX.has("cruce_"+topic):
			var age: String = other.age_group if other.age_group in ["kid","young","old"] else "adult"
			topic = _pick(["ju_"+age,"ju_"+age+"_b"],key)
	elif a.id=="frutera_cajal" or b.id=="frutera_cajal":
		first = a if a.id=="frutera_cajal" else b
		var other = b if first==a else a
		topic = "che_"+other.id
		if other.id=="" and not g.paseos.out(first) and COUNTERS[first.id] not in recent and last.get(key)!=COUNTERS[first.id]:
			topic = COUNTERS[first.id]
		elif other.id=="" or not Loc.TX.has("cruce_"+topic):
			var age: String = other.age_group if other.age_group in ["kid","young","old"] else "adult"
			var options := ["che_"+age,"che_"+age+"_b"]
			if not g.paseos.out(first) and age=="adult": options.append("che_melon")
			topic = _pick(options,key)
	elif witness!=null:
		first = a if a.id=="edmundo" else b
		topic = "ed_"+witness.id
		if witness.id=="" or not Loc.TX.has("cruce_"+topic):
			var age: String = witness.age_group if witness.age_group in ["kid","young","old"] else "adult"
			topic = _pick(["ed_"+age,"ed_"+age+"_b"],key)
	else:
		if a.id=="solteron" or b.id=="solteron":
			var other = b if a.id=="solteron" else a
			var joke: String = "soltero_"+other.age_group
			# Si ya se ha oído el chiste, dejar sitio a la conversación habitual del pueblo.
			if joke not in recent and joke!=last.get(key) and Loc.TX.has("cruce_"+joke):
				first = a if a.id=="solteron" else b
				topic = joke
		# A passer-by can answer the vendor. Named neighbours retain their own voice.
		if a.id=="" or b.id=="":
			var seller = b if a.id=="" else a
			if COUNTERS.has(seller.id) and not g.paseos.out(seller) and COUNTERS[seller.id] not in recent:
				first = seller
				topic = COUNTERS[seller.id]
		for n in [a,b]:
			if topic!="": break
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
	if topic=="vicky_banco" and g.stats.get("asuntos_fin",false): topic = "vicky_paris"
	c.scripted = Loc.t("cruce_" + topic)

# Sitting figures and the bullring actors aren't street walkers. Share one
# bubble between the two speakers, leaving their poses and controls alone.
class Seated:
	var label: Label3D
	var turn := 0
	var wait := 2.0
	var index := 0

	func stop() -> void:
		if is_instance_valid(label): label.hide()
		turn = 0
		wait = 2.0

	func tick(dt: float,g,cast,scenes: Array) -> void:
		var row: Array = scenes[index%scenes.size()]
		var actor: Node3D = cast[row[turn%2]]
		var at := actor.global_position
		if g.phase not in ["free","play"] or g.cine_lock or g.dlg!=null or g._ask!=null or g.phone_call!=null \
				or not actor.is_visible_in_tree() or g.player.p.distance_squared_to(Vector2(at.x,at.z))>10*10:
			stop()
			return
		if g.paused: return
		wait -= dt
		if wait>0:
			return
		if turn==4:
			label.hide()
			turn = 0
			index += 1
			wait = 24.0
			return
		if not is_instance_valid(label):
			label = preload("res://scripts/murmullo.gd").new()
			label.width = 530
			label.pixel_size = 0.0068
			label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			actor.get_parent().add_child(label)
		label.global_position = at+Vector3.UP*2.08
		label.text = Loc.t("cruce_vec_"+row[2])[turn]
		label.show()
		turn += 1
		wait = g.paseos.CORRO_GAP
