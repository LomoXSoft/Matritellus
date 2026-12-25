extends RefCounted

const MISSIONS := ["careta","trapos","mazo","hermanos_noria","petanca","sintrom"]

func run(t,g) -> void:
	var m = g.multiusos
	var c = g.chismes
	var original := [g.stats,g.chavisca,g.coop,g.folk.data]
	g.stats = {}
	g.chavisca = false
	g.coop = false
	g.folk.data = {"felipe":{}}
	var start: Array = m.available_secrets()
	t._check(start.size()==27 and "hermana" in start and "coronas" not in start and "pendientes" not in start,"27 early rumours, including Eufrasia’s sister")
	g.stats.multiusos = {"oidos":["maruja","bote","pan","julito","silla","copa","banco"],"ultimo":"pan"}
	t._check(m.secret_bark()==Loc.t("multiusos_secreto_seguro") and g.stats.multiusos.oidos==["maruja","seguro"],"Old save keeps the originals and gets the new life insurance story first")
	t._check(Loc.t("multiusos_niega").size()==7 and Loc.t("multiusos_niega").has(m.talk()),"Two old and five new denials")
	g.stats.multiusos.oidos = start.duplicate()
	g.stats.puente = true
	t._check(m.secret_bark()==Loc.t("multiusos_secreto_firmas"),"Alberto’s signatures after the bridge")
	g.stats.ju_done = true
	t._check(m.secret_bark()==Loc.t("multiusos_secreto_album"),"Juani’s album before any repeats")
	g.stats.careta_done = true
	var pool: Array = m.available_secrets()
	t._check("padres" in pool and "coronas" not in pool,"Maruja’s records after Camuñas")
	g.stats.trapos = "done"
	pool = m.available_secrets()
	t._check("coronas" in pool and "pendientes" not in pool,"Funeral wreaths once the ledger is found")
	g.stats.mazo = "done"
	g.stats.petanca = 5
	g.stats.noria_hermanos = 4
	pool = m.available_secrets()
	t._check(["estraperlo","cartas","pesetas","pendientes"].all(func(id):return id in pool),"Modesto, both Reme jokes and Paca’s earrings after the bullring")
	t._check("marcadas" not in pool and "patio" not in pool,"No spoilers before either final")
	g.stats.petanca = 6
	g.stats.noria_hermanos = 5
	pool = m.available_secrets()
	t._check(pool.size()==37 and "marcadas" in pool and "patio" in pool and "furgoneta" not in pool and "papeles" not in pool and "extras" not in pool,"37 before Cavernas including the deck and the patio")
	g.stats.multiusos.oidos = pool.duplicate()
	for pair in [["sintrom","furgoneta"],["archivo_maruja","papeles"],["olivas","tractor"],["coartadas","extras"]]:
		g.stats[pair[0]] = "active"
		var locked: bool = pair[1] not in m.available_secrets()
		g.stats[pair[0]] = "done"
		t._check(locked and m.secret_bark()==Loc.t("multiusos_secreto_"+pair[1]),"Unlock only after "+pair[0])
	t._check(m.available_secrets().size()==41 and m.SECRETS.size()==41,"All 41 after chapter 18")
	g.stats.multiusos.oidos = []
	var said := {}
	for i in m.SECRETS.size():
		said[m.secret_bark()] = true
	t._check(said.size()==m.SECRETS.size(),"Every unlocked observation once")
	var prev: String = g.stats.multiusos.ultimo
	var varied := true
	for i in 100:
		m.secret_bark()
		varied = varied and prev!=g.stats.multiusos.ultimo
		prev = g.stats.multiusos.ultimo
	t._check(varied and g.stats.multiusos.oidos.size()==m.SECRETS.size(),"No adjacent repeats, heard IDs stay unique")
	g.chavisca = true
	t._check("extras" not in m.available_secrets() and "pendientes" not in m.available_secrets(),"No story secrets in Golismeo")
	g.chavisca = false
	g.coop = true
	t._check("extras" not in m.available_secrets() and "pendientes" not in m.available_secrets(),"No story secrets in co-op")
	g.coop = false
	c.mission_over("careta")
	g.stats.chismes[0].n = 2
	c.restore_local_news()
	var once: Array = g.stats.chismes_pool.duplicate()
	c.restore_local_news()
	var late: Array = g.stats.chismes_pool      # (the six here, and chapters 16 and 17, whose flags the secrets have set above)
	t._check(g.stats.chismes.size()==1 and g.stats.chismes[0].n==2 and late==once and late.all(func(id):return late.count(id)==1) and MISSIONS.slice(1).all(func(id):return id in late) and "olivas" in late and "careta" not in late,"Restore past reactions without queuing old headlines or resetting attempts")
	t._check(c.whispers().size()==late.size()+1 and late.all(func(id):return Loc.t("murmullo_"+id) in c.whispers()),"All whispers on a late save")
	g.stats = {}
	c.restore_local_news()
	t._check(c.whispers().is_empty(),"No whispers on a fresh save")
	for id in MISSIONS:
		c.mission_over(id)
		c.mission_over(id)
	t._check(g.stats.chismes.size()==MISSIONS.size() and c.next_news(null)=="careta","Queue each new story once in order")
	var keys := ["multiusos_niega"]
	for id in m.SECRETS:
		keys.append("multiusos_secreto_"+id)
	for id in MISSIONS:
		keys.append("murmullo_"+id)
		for mood in c.CHARACTERS:
			keys.append("chisme_"+id+"_"+mood)
	for table in [Loc.TX,Loc.JA_SRC.JA,Loc.PT_SRC.PT,Loc.IT_SRC.IT,Loc.BR_SRC.BR]:
		t._check(keys.all(func(k):return table.has(k)),"Full set of rumours in locale table")
	g.stats = original[0]
	g.chavisca = original[1]
	g.coop = original[2]
	g.folk.data = original[3]
