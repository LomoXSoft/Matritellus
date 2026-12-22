extends Node
## Poolside stories. Only durable steps live in stats. An attempt, a photo
## comparison and the diving glint belong to this particular visit.
const Evidence := preload("res://scripts/pruebas_verano.gd")
const Props := preload("res://scripts/merienda_ruz.gd")
const IDS := ["ruz_padre","ruz_madre","ruz_hija","ruz_hijo"]
const VOICES := ["adult_m","adult_f","kid","adult_m"]
const SPOTS := [Vector2(36.35,14.45),Vector2(34.85,15.97),Vector2(36.48,18.95),Vector2(34.85,17.53)]
const SHADE := Vector2(33.8,18.6)
const MARK := Vector2(-11.63,-16.2)
const BOMB := "rey_bomba"
const TOWEL := "toalla_heredia"
const TEETH := "verano_dientes"
var G
var pool
var kit
var family := []
var homes := []
var visiting := false
var clock := 0.0
var check := 0.0
var pending := false
var power := 0.0
var released := false
var photo
var hunting := false
var treasure := Vector2.ZERO

func setup(game) -> void:
	G = game
	name = "HistoriasVerano"
	process_priority = 105
	G.add_child(self)
	var looks := [
		{"shirt":0x284370,"top":27,"hair_style":8,"hair":0x996238,"skin":0xffd6b3,"eye_color":0x558f82,"canas":4,"brows":1,"face":1,"build":1.09,"shoes":0x744624},
		{"shirt":0x0d775e,"top":29,"hair_style":1,"hair":0xc48e45,"skin":0xffdfbf,"eye_color":0x529375,"earrings":1,"pendant":1,"lashes":1,"shoes":0xb3843b},
		{"shirt":0xf083a3,"top":29,"hair_style":35,"hair":0xf6c84d,"skin":0xffe6cf,"eye_color":0x327fcd,"eyes":1,"nina":true,"scale":0.74,"lashes":1,"shoes":0xfcf7e9},
		{"shirt":0xa2d3eb,"top":1,"hair_style":8,"hair":0xa66e32,"skin":0xffd6b1,"eye_color":0x418fa7,"brows":0,"shoes":0x805133}]
	for i in IDS.size():
		var n = G._add_npc(IDS[i],looks[i],VOICES[i],Vector2(281.9,-539.66),i*2.15-2.15)
		family.append(n)
		homes.append(n.home)

func available() -> bool:
	return not G.coop and not G.chavisca

func step(id: String) -> int:
	return int(G.stats.get(id,0))

func bomb_done() -> bool:
	return step(BOMB)>=6

func towel_done() -> bool:
	return step(TOWEL)>=5

func bomb_active() -> bool:
	return step(BOMB)>0 and not bomb_done()

func towel_active() -> bool:
	return step(TOWEL)>0 and not towel_done()

func objective(id: String) -> String:
	if id==BOMB:
		if bomb_done():
			return Loc.t("log_done")
		if step(BOMB)==2:
			return Loc.t("vs_b2a" if step("verano_testigo")==1 else "vs_b2b")
		return Loc.t("vs_b"+str(step(BOMB)))
	if towel_done():
		return Loc.t("log_done")
	if step(TOWEL)==2:
		return Loc.t("vs_t2")%_pending_windows()
	return Loc.t("vs_t"+str(step(TOWEL)))

func _pending_windows() -> String:
	var times := PackedStringArray()
	for i in 3:
		if (step("verano_horas") & (1<<i))==0:
			times.append(Loc.t("vs_window"+str(i)))
	return ", ".join(times)

func _towel_hint() -> String:
	if Loc.lang != "es":
		return objective(TOWEL)
	var line: String = Loc.t("mariajo_pista"+str(step(TOWEL)))
	return line%_pending_windows() if step(TOWEL)==2 else line

func _save() -> void:
	G._save(G.save_si)

func _advance(id: String,stage: int) -> void:
	if not available() or step(id)!=stage-1:
		return
	G.stats[id] = stage
	if (id==BOMB and bomb_done()) or (id==TOWEL and towel_done()):
		G.add_pc(3,true)
		for who in (["julito","sinai_padre"] if id==BOMB else ["mariajo","ruz_madre"]):
			G.folk.add(who,5)
		G.chismes.mission_over(id)
		G.diario.publish(id)
		G._mission_done()
	else:
		G.hud.toast(objective(id),5.5)
	_save()

func _here() -> bool:
	return pool!=null and pool.shown and G.inside_of==pool and pool.taquilla.bathing(G)

func _schedule() -> void:
	if G.phase not in ["free","play"] or G.dlg!=null or G.in_cutscene():
		return
	var want: bool = pool.taquilla.bathing(G)
	if want!=visiting:
		for i in family.size():
			var n = family[i]
			if n.state in ["down","fly"] or G.paseos.corrillo_with(n) or (not n.away and G.sees(n.p if want else homes[i])):
				return
		visiting = want
		for i in family.size():
			var n = family[i]
			G.paseos.untether(n)
			G.paseos.settle(n)
			n.still = want
			n.state = "busy" if want else "idle"
			n.aparte = null
			n.away = false
			n.tick_bark(30)
			n.home = pool.spot(SPOTS[i].x,SPOTS[i].y) if want else homes[i]
			n.p = n.home
			n.h = pool.out_h
			n.anim(false,0,0)
			n.sync()
			n.reset_physics_interpolation()
			if G.near_npc==n:
				G.near_npc = null
	if not visiting and G.paseos.on:
		for i in family.size():
			var n = family[i]
			if VOICES[i]=="kid" and G.ninos!=null:
				var home: bool = not G.ninos.street_time()
				if n.away!=home and not G.sees(n.p):
					n.away = home
					n.visible = not home
			if not n.away and not n.walker and n.state=="idle":
				G.paseos.stroll(n,homes[i],210.0)

func _process(dt: float) -> void:
	if G.paused or G.player==null or G.world==null or G.world.piscina_verano==null:
		return
	pool = G.world.piscina_verano.dentro
	if pool==null or G.phase not in ["free","play","talking","selfshot"]:
		return
	check -= dt
	if check<=0:
		check = 0.55
		_schedule()
	if not pool.shown:
		return
	if kit==null:
		kit = Props.new()
		kit.build(pool,SHADE,MARK)
	clock += dt
	kit.table.visible = visiting
	kit.book.visible = visiting and family[3].state=="busy"
	kit.shared.visible = towel_done()
	kit.flag.visible = available() and step(BOMB)==4
	kit.ribbon.visible = available() and step(TOWEL) in [2,3,4]
	kit.glint.visible = hunting
	if visiting:
		for i in family.size():
			var n = family[i]
			if n.state in ["down","fly"]:
				continue
			n.state = "busy"
			n.p = n.home
			if G.dlg==null or G.dlg.get("from")!=n:
				n.h = pool.out_h+[0.45,0.20,-0.28,-0.17][i]
				# Fran keeps glancing at the other family's eldest.
				if i==3 and sin(clock*0.86)>0.3:
					var v = G.named.get("victoria_heredia")
					if v!=null and pool.contains(v.p):
						var d: Vector2 = v.p-n.p
						n.h = atan2(d.x,d.y)
			n.anim(false,dt,0)
			if i==3:
				kit.book.position = Vector3(SPOTS[i].x,0.72,SPOTS[i].y)+Basis(Vector3.UP,n.h-pool.rotation.y)*Vector3(0,0,0.56)
				kit.book.rotation = Vector3(-0.25,n.h-pool.rotation.y,0)
				n.box_hands(Vector3(-0.29,0.7,0.54),Vector3(0.29,0.7,0.54))
			n.sync()
	if kit.flag.visible:
		kit.napkin.rotation.x = 0.18*sin(clock*2.7)
	if hunting:
		kit.glint.position = Vector3(treasure.x,0.16,treasure.y)
		kit.glint.rotation.y = clock*1.9
		kit.glint.scale = Vector3.ONE*(0.78+0.22*sin(clock*6))
		if pool.bath.basin!=0 or pool.bath.games.mode!="":
			hunting = false
	if pending and not G.indoors_busy() and not G.menu.visible and not G.map_open:
		power = fposmod(power+dt*0.68,1.0)
		photo.value = strength()
		photo.queue_redraw()

func finish() -> void:
	pending = false
	released = false
	hunting = false
	if kit!=null:
		kit.glint.hide()
	_clear_photo()

func _clear_photo() -> void:
	if is_instance_valid(photo):
		photo.hide()
		photo.queue_free()
	photo = null

func _show(style: String) -> void:
	_clear_photo()
	photo = Evidence.new()
	photo.style = style
	G.hud.play_ui.add_child(photo)

func _say(n,key: String,after = null) -> void:
	G.say(n.shown_name(),Loc.t("vs_"+key),n.voice,after,n)

func _menu(n,actions: Array) -> void:
	var opts := []
	for key in actions+["chat","bye"]:
		opts.append([Loc.t("vs_opt_"+key),_choose.bind(G.phase,n,key)])
	G.ask(n,n.shown_name(),Loc.t("vs_hi_"+n.id),opts)

func talk(n) -> bool:
	if not available():
		return false
	if n.id=="venancio" and step(TEETH)==3 and G.target_npc!=n and not G.indoors:
		_say(n,"return_teeth",_thanks)
		return true
	if not _here() or n.away or not pool.contains(n.p) or n.state in ["down","fly"]:
		return false
	var actions := []
	match n.id:
		"julito":
			actions.append("bomb")
			if pool.taquilla.night(G):
				actions.append("night")
		"mariajo":
			actions.append("towel")
			if _needs_witness(1):
				actions.append("witness")
		"ruz_padre":
			if _needs_witness(2):
				actions.append("witness")
		"sinai_padre":
			if step(BOMB)>=3:
				actions.append("legend")
		"ruz_madre":
			if step(TOWEL)>0:
				actions.append("catalogue")
		"ruz_hijo":
			actions.append("fran")
		"victoria_heredia":
			if step("verano_fran")>0:
				actions.append("victoria")
		"ruz_hija":
			if step(TOWEL)>=2:
				actions.append("compare")
	if actions.is_empty():
		return false
	_menu(n,actions)
	return true

func _needs_witness(bit: int) -> bool:
	return step(BOMB) in [1,2] and (step("verano_testigo") & bit)==0

func _witness(bit: int) -> void:
	if not _needs_witness(bit):
		return
	G.stats.verano_testigo = step("verano_testigo") | bit
	_advance(BOMB,step(BOMB)+1)

func _choose(phase: String,n,key: String) -> void:
	G.phase = phase
	if not _here():
		return
	match key:
		"chat":
			G.talk_to(n,true)
		"night":
			_say(n,"night")
		"fran":
			var first := step("verano_fran")==0
			_say(n,"fran"+str(step("verano_fran")),_aside.bind(1) if first else null)
		"victoria":
			_say(n,"victoria",_aside.bind(2))
		"bomb":
			match step(BOMB):
				0: _say(n,"start_b",_advance.bind(BOMB,1))
				5: _say(n,"finish_b",_advance.bind(BOMB,6))
				6: _say(n,"after_b")
				_: G.say(n.shown_name(),objective(BOMB),n.voice,null,n)
		"witness":
			_say(n,"saw_"+n.id,_witness.bind(1 if n.id=="mariajo" else 2))
		"legend":
			if step(BOMB)==3:
				_say(n,"snore",_advance.bind(BOMB,4))
			else:
				_say(n,"after_snore")
		"towel":
			match step(TOWEL):
				0:
					_show("album")
					_say(n,"start_t",_end_photo.bind(1))
				4: _solution(n)
				5: _say(n,"after_t")
				_: G.say(n.shown_name(),_towel_hint(),n.voice,null,n)
		"catalogue":
			if towel_done():
				_say(n,"after_oil")
			else:
				_show("oil")
				_say(n,"oil",_end_photo.bind(2))
		"compare":
			if step(TOWEL)==2:
				G.say(n.shown_name(),objective(TOWEL),n.voice,null,n)
			else:
				_show("both")
				_say(n,"compare" if not towel_done() else "after_compare",_end_photo.bind(4))

func _aside(index: int) -> void:
	if step("verano_fran")<index:
		G.stats.verano_fran = index
		_save()

func _end_photo(next: int) -> void:
	_clear_photo()
	_advance(TOWEL,next)

func _solution(n) -> void:
	_show("both")
	var options := []
	for key in ["faked","sun","later"]:
		options.append([Loc.t("vs_opt_"+key),_solve.bind(G.phase,n,key)])
	G.ask(n,n.shown_name(),Loc.t("vs_question"),options)

func _solve(phase: String,n,key: String) -> void:
	G.phase = phase
	_clear_photo()
	if key=="sun":
		_say(n,"finish_t",_advance.bind(TOWEL,5))
	elif key=="faked":
		_say(n,"hint_t")

# Observations can be made in any order and on different days.
func window() -> int:
	if not _here() or G.clock>=20:
		return -1
	return 0 if G.clock<15 else (1 if G.clock<17 else 2)

func spot(q: Vector2) -> String:
	if not available() or not _here():
		return ""
	if pending:
		return "launch"
	if step(TOWEL)==2 and q.distance_squared_to(SHADE)<3.04:
		return "measure"
	if step(BOMB)==4 and q.distance_squared_to(MARK)<1.17:
		return "attempt"
	return ""

func observe() -> void:
	var i := window()
	if i<0 or G.raining or G.rain>0.25:
		G.hud.toast(Loc.t("vs_cloud"),3.5)
		return
	if (step("verano_horas") & (1<<i))!=0:
		G.hud.toast(objective(TOWEL),4.5)
		return
	_show("hour"+str(i))
	G.say(Loc.t("vs_post"),Loc.t("vs_watch"+str(i)),"adult_f",_mark.bind(i))

func _mark(i: int) -> void:
	_clear_photo()
	if step(TOWEL)!=2 or not available():
		return
	G.stats.verano_horas = step("verano_horas") | (1<<i)
	if step("verano_horas")==7:
		_advance(TOWEL,3)
	else:
		G.hud.toast(objective(TOWEL),4.5)
		_save()

func strength() -> float:
	return 1.0-absf(power*2.0-1.0)

func attempt(bath) -> void:
	if bath.suit<0:
		G.hud.toast(Loc.t("bath_lockers"),3)
		return
	if pending:
		pending = false
		released = true
		for i in [7,11]:
			if pool.visitors.active.has(i):
				pool.visitors._hide(i)
		_clear_photo()
		bath._bomb()
	else:
		pending = true
		power = 0
		_show("jump")

func cancel() -> void:
	if pending:
		pending = false
		_clear_photo()

func splash() -> void:
	if not released:
		return
	released = false
	if not _here() or step(BOMB)!=4:
		return
	var height := 1.1+strength()*2.2
	pool.bath.splash_height = height
	if height>=2.7:
		G.stats.verano_salpicon = height
		_advance(BOMB,5)
		G.hud.toast(Loc.t("vs_pass")%height,5.0)
	else:
		G.hud.toast(Loc.t("vs_retry")%height,4.5)

# A chance discovery in free swimming, never in the timed ring hunt.
func dive(bath) -> void:
	if not available() or not _here() or hunting or step(TEETH)>=3 or bath.games.mode!="":
		return
	if step(TEETH)==0 and randf()>0.33:
		return
	var q: Vector2 = bath._at()
	if step(TEETH)==2:
		var near := INF
		for ladder in bath.ladders:
			if ladder.basin==0 and q.distance_to(ladder.point)<near:
				near = q.distance_to(ladder.point)
				treasure = ladder.point-Vector2(ladder.side*1.1,0)
		G.hud.toast(Loc.t("vs_step"),4)
	else:
		var forward: Vector2 = pool._to_frame(G.player.p+Vector2(sin(G.cam_yaw),cos(G.cam_yaw)))-q
		treasure = (q+forward*2.7).clamp(Vector2(-9.5,-23),Vector2(9.5,23))
		G.hud.toast(Loc.t("vs_glint"),3.0)
	hunting = true

func underwater(bath) -> void:
	if not hunting or bath._under<=0 or bath._depth<0.86 or bath._at().distance_to(treasure)>1.15 or not available():
		return
	hunting = false
	var index := step(TEETH)
	if index<3:
		G.stats[TEETH] = index+1
		G.hud.toast(Loc.t("vs_find"+str(index)),5.3)
		_save()

func _thanks() -> void:
	if available() and step(TEETH)==3:
		G.stats[TEETH] = 4
		G.folk.add("venancio",5)
		_save()
