extends RefCounted
## --descansemos: chapter 21 from the Maruja to the empty square, without the walking. NEVER RUN yet.
## what is photographed, by the card it is taken at: [name, frames to wait first]
const SHOTS := {
	"qp_r1_0":[["qp_r1_cobro",10]], "qp_r1_2":[["qp_r1_sobre",6]], "qp_r1_4":[["qp_r1_rebobina",5],["qp_r1_corregido",70]],
	"qp_r2_0":[["qp_r2_llamada",10]], "qp_r2_2":[["qp_r2_apunta",20]], "qp_r2_4":[["qp_r2_corregido",70]],
	"qp_r3_0":[["qp_r3_viaje1",10]], "qp_r3_6":[["qp_r3_viaje4",10]], "qp_r3_9":[["qp_r3_vacio",10]], "qp_r3_11":[["qp_r3_muebles",70]],
	"qp_r4_0":[["qp_r4_silla_alta",10]], "qp_r4_2":[["qp_r4_silla_suelo",70]], "qp_r4_4":[["qp_r4_silla_sola",70]],
	"qp_r5_0":[["qp_r5_salon",10]],
	"qp_c0_0":[["qp_c0_golpe",10]], "qp_c1_0":[["qp_c1_llave",10]], "qp_c1_4":[["qp_c1_silla",2],["qp_c1_abre",6],["qp_c1_entran",30]],
	"qp_c2_0":[["qp_c2_pano",12]], "qp_c2_1":[["qp_c2_lampara",18]], "qp_c2_2":[["qp_c2_sillon",22]],
	"qp_c2_3":[["qp_c2_comoda",18]], "qp_c2_4":[["qp_c2_reloj",25]], "qp_c2_5":[["qp_c2_vison",22]], "qp_c2_6":[["qp_c2_tele",22]],
	"qp_c2_7":[["qp_c2_aparador",25]], "qp_c2_8":[["qp_c2_carpeta",60]], "qp_c2_9":[["qp_c2_espejo",14]],
	"qp_c2_10":[["qp_c2_maquina",22]], "qp_c2_11":[["qp_c2_paca",1,1.0],["qp_c2_negro",4,0.0]]}
var seen := {}                                  # the film's cards passed, by key: how many

func skip(g) -> void:
	for i in 80:
		if g.dlg==null: return
		g.dlg.cool = 0
		g.dlg.shown = 10000
		g.dialog_advance()

## on with whatever is on the screen until the papers are asked for again, a question is put, or the square empties
func drive(t,g,q) -> void:
	for i in 900:
		if g.dlg!=null:
			skip(g)
		elif q.film.visible:
			if q.film.cards.is_empty():
				await t._frames(1)
				continue
			var card: Array = q.film.cards[0]
			for shot in SHOTS.get("%s_%d" % [card[3],card[2]],[]):
				if shot.size()>2:                      # (a third number: once the tape's last seconds are down to it)
					for k in 900:
						if q.film.dark_t<=shot[2]: break
						await t._frames(1)
					var left: float = q.film.dark_t
					if left>0.0:                         # (the picture takes its time: the count waits for it)
						q.film.dark_t = 99.0
						await t._frames(shot[1])
						await t._shot(shot[0])
						q.film.dark_t = left
						continue
				await t._frames(shot[1])
				await t._shot(shot[0])
			seen[card[3]] = int(seen.get(card[3],0))+1
			q.film._next()
		elif q.panel.visible and q.panel.page=="rub":
			await t._frames(4)
			await t._shot("qp_letras")
			q.panel.action(0)
		elif g._ask!=null or q.panel.visible or not q.staged:
			return
		else:
			await t._frames(2)

func pick(q,paper: String) -> void:
	var i: int = q.panel.papers.map(func(p): return p[0]).find(paper)
	q.panel.action(i)

func run(t,g) -> void:
	g.chavisca = false
	g.save_prefix = "user://selftest_descansemos_"
	g.slot = 0
	g.start_game(g._idx("tbc"))
	await t._frames(18)
	g.fondo_casa.ocio_quiet = true
	g.eventos.set_paused(true)
	var q = g.descansemos
	var film = q.film
	var ui = q.panel
	var language := Loc.lang
	for lang in Loc.LANGS:
		Loc.lang = lang
		var ok := true
		for table in [q.WHO,film.WHO]:
			for key in table:
				var a = Loc.t(key)
				ok = ok and a is Array and a.size()==table[key].size()
		for key in film.AT:
			ok = ok and Loc.t(key).size()==film.AT[key].size()
		ok = ok and Loc.t("qp_f4").size()==4 and Loc.t("qp_c2_jos").size()==1 and Loc.t("qp_p4_alt") is String
		for id in ["cinta","plaza","uno","otro","bego"]:
			ok = ok and Loc.t("qp_n_"+id)!="qp_n_"+id
		t._check(ok,"Texts as they are · "+lang)
	Loc.lang = language
	t._check(not q.available() and q.stage()=="","Locked before the 20")
	g._dev_side("descansemos")
	await t._frames(12)
	t._check(q.available() and q.stage()=="maruja" and q.active() and g._story_card()=="qp_title","Open the morning after the 20")
	var mar = g.named.maruja
	# out of her hours
	g.set_time(22.0)
	t._check(q.givers(true).is_empty() and q.talk(mar) and g.dlg!=null,"At night she sends you to bed")
	skip(g)
	t._check(q.stage()=="maruja" and not q.staged,"…and nothing begins")
	g.set_time(11.0)
	g.player.p = mar.p+Vector2(0.9,0.6)
	g.player.sync()
	await t._frames(4)
	t._check(q.givers(true)==[mar] and q.visit()[2]==mar,"The Maruja, in the square")
	var pc: int = g.pc
	var trust: int = g.folk.trust("paca")
	t._check(q.talk(mar),"She takes the tape")
	skip(g)
	for i in 200:
		if q.staged and not q._coming: break
		await t._frames(2)
	t._check(q.staged and q.stage()=="sube" and q.figs.size()==q.ROW.size()+q.UP.size()+1 and q.crowd.size()==q.CROWD-1,"Ten minutes later: the square full")
	t._check(g.clock_hold and not mar.visible and g.named.eusebio.visible,"The clock held; the real ones away, all but the Eusebio")
	t._check(g._load_slot(0).stats.descansemos=="sube","Saved")
	await t._frames(20)
	await t._shot("qp_plaza_llena")
	q._far()
	await t._frames(4)
	await t._shot("qp_plano_lejos")
	q._free_camera()
	# up the steps
	t._check(q.visit()[1]==q.spot(0.0,1.5),"The arrow, on the bandstand")
	g.player.p = q.spot(0.0,1.7)
	g.player.sync()
	await t._frames(6)
	t._check(g.player.global_position.y>float(g.world.plaza.level)+0.8,"The bandstand holds you up")
	t._check(q.running and g.dlg!=null,"Up: the Juani speaks first")
	await t._frames(4)
	await t._shot("qp_templete_juani")
	await drive(t,g,q)
	t._check(q.stage()=="p1" and ui.visible and ui.page=="show" and ui.papers.size()==9 and g.phase=="descansemos","«¿Qué enseñas?»: nine papers")
	await t._frames(4)
	await t._shot("qp_papeles")
	# the shots, one of each kind
	ui.close()
	for e in [["maruja","qp_plano_maruja"],["juani","qp_plano_juani"],["paca","qp_plano_paca"],["alcalde","qp_plano_alcalde"],
			["multiusos","qp_plano_multiusos"],["justi","qp_plano_justi"],["plaza","qp_plano_fila"]]:
		q._shot(e[0])
		await t._frames(4)
		await t._shot(e[1])
	q._wide()
	await t._frames(4)
	await t._shot("qp_plano_templete")
	t._check(g.phase in ["play","free"] and not ui.visible,"The papers put away: loose on the bandstand")
	g.player.p = q.spot(0.0,9.0)
	g.player.sync()
	q.tick(0.1)
	t._check(q._local(g.player.p).y<3.0,"…and nobody comes down from it")
	q._ask()
	# a paper before its turn, four times: each time somebody else
	var said := []
	for i in 4:
		pick(q,"cinta_entrada")
		said.append(g.hud.dlg_text.text if g.dlg!=null else "")
		await drive(t,g,q)
	t._check(q.stage()=="p1" and ui.visible and said.size()==4 and said[0]!=said[1] and said[1]!=said[2] and said[2]!=said[3],"Before its turn: «eso es de después», four voices")
	# the eight, in their order
	var order := [["p1","libreta_eufrasia","p2"],["p2","albaran_eufrasia","p3"],["p3","ficha_sintrom","p4"],
		["p4","reclamacion_coartadas","p5"],["p5","acta_coartadas","p6"],["p6","entrada_autos","p7"],["p7","dibujo_mazo","p8"],
		["p8","cinta_entrada","despues"]]
	for step in order:
		if step[0]=="p8": break
		pick(q,step[1])
		if step[0]=="p3":
			await t._frames(4)
			await t._shot("qp_p3_plaza")
		await drive(t,g,q)
		t._check(q.stage()==step[2] and ui.visible and g._load_slot(0).stats.descansemos==step[2],"%s shown: on to %s, saved" % [step[1],step[2]])
		if step[0]=="p2":                              # one already read
			pick(q,"libreta_eufrasia")
			t._check(g.dlg!=null,"«Ese ya está leío»")
			await drive(t,g,q)
			t._check(q.stage()=="p3" and ui.visible and ui.done_ids.size()==2,"…and the papers again, two of them marked")
			await t._frames(3)
			await t._shot("qp_papeles_leidos")
		if step[0]=="p4":                              # a game shut here and loaded: back on the bandstand
			ui.close()
			q.reset()
			t._check(not q.staged and q.figs.is_empty() and not g.clock_hold and mar.visible,"Struck: the square as it is every day")
			g.player.p = q.spot(0.0,30.0)
			g.player.sync()
			for i in 300:
				if q.staged and ui.visible: break
				await t._frames(2)
			t._check(q.staged and q.stage()=="p5" and ui.visible and q._local(g.player.p).distance_to(q.YOU)<0.5,"Loaded half way: the square full again, you on the bandstand")
	t._check(seen.get("qp_r1",0)==6 and seen.get("qp_r2",0)==6 and seen.get("qp_r3",0)==13,"Three memories told, card by card")
	t._check(q.read().size()==8 and q.stage()=="p8" and q.objective()==Loc.t("qp_obj_cinta"),"Seven papers read (the fourth is two): the tape is left")
	var tapes: int = g.rosco.tapes().size()
	pick(q,"cinta_entrada")
	await drive(t,g,q)
	t._check(seen.get("qp_c0",0)==2 and seen.get("qp_c1",0)==5 and seen.get("qp_r4",0)==6 and seen.get("qp_r5",0)==7 and seen.get("qp_c2",0)==12 and seen.get("qp_c2_jos",0)==1,"The tape and its two memories, whole")
	t._check(g.stats.get("qp_justi",false) and g.rosco.tapes().size()==tapes-1,"The Justi has her tape back")
	t._check(q.stage()=="despues" and g._ask!=null and g._ask.options.size()==2 and not is_instance_valid(film.set_node) and not film.visible,"Afterwards: Edmundo's offer")
	await t._frames(4)
	await t._shot("qp_edmundo")
	t._check(g._load_slot(0).stats.descansemos=="despues","Saved")
	g._ask_pick(1)
	await drive(t,g,q)
	for i in 300:
		if not q.staged and not q._coming: break
		await t._frames(2)
	t._check(q.done() and not q.staged and q.figs.is_empty() and q.crowd.is_empty() and not g.clock_hold and mar.visible and not mar.away,"The square empties: everybody back")
	t._check(g.pc==pc+q.PC and g.folk.trust("paca")==trust+q.TRUST,"10 PC, and +20 with those who spoke")
	t._check(g.diario.issues().filter(func(x): return x.id=="descansemos").size()==1,"The front page")
	var bag: Array = g.inventario.key_items()
	var tape: Array = bag.filter(func(x): return x.id=="cinta_entrada")
	var book: Array = bag.filter(func(x): return x.id=="libreta_eufrasia")
	t._check(tape.size()==1 and not tape[0].usable and tape[0].desc==Loc.t("qp_cinta_desc"),"The tape: seen by everybody, nothing to watch")
	t._check(book.size()==1 and book[0].desc==Loc.t("qp_lib_desc") and bag.filter(func(x): return x.id=="cinta_programa").is_empty(),"The notebook: nobody owes her anything")
	t._check(g.stats.get("cierre","")=="duerme" and g.stats.qp_dia==g.day_n,"The close is next")
	q._finish()
	t._check(g.pc==pc+q.PC and g._load_slot(0).stats.descansemos=="done","Single reward, saved")
	await t._frames(30)
	await t._shot("qp_plaza_vacia")
	t._check(g.phase in ["play","free"] and g.cam_fixed==null and not g.cine_lock,"The control is yours")
