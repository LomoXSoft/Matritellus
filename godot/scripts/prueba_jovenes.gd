extends RefCounted

const Youth = preload("res://scripts/jovenes.gd")
const Ages = preload("res://scripts/edades.gd")

func _view(t,g,focus: Vector3,eye: Vector3,key: String,angle := 37.0) -> void:
	g.cam.global_position = eye
	g.cam.look_at(focus)
	g.cam.fov = angle
	g.cam.reset_physics_interpolation()
	await t._shot("jovenes_"+key)

func _mix(t,g,total: int,expected: Array) -> void:
	var counts := [0,0,0,0]
	var models := {}
	for i in total:
		var look: Dictionary = g.street_look(i)
		var voice: String = g.NEIGHBOUR_VOICES[g.NEIGHBOUR_MIX[i%g.NEIGHBOUR_MIX.size()]]
		var group := Ages.group(look.get("age_years",-1),voice)
		counts[["kid","young","adult","old"].find(group)] += 1
		if group=="young":
			models[look.youth_style] = true
	t._check(counts==expected and models.size()==mini(8,expected[1]),"street mix "+str(total)+" "+str(counts)+" and "+str(models.size())+" looks")

func _conversations(t,g,street: Dictionary) -> void:
	# Leave the usual dialogue route in place, without a festival, a nickname or mission news overriding it.
	var events = g.eventos
	var news := {}
	for key in ["chismes","chismes_pool"]:
		if g.stats.has(key):
			news[key] = g.stats[key]
		g.stats[key] = []
	g.eventos = null
	var lang := Loc.lang
	var recent: Array = g._recent_generic
	for language in ["es","en"]:
		Loc.lang = language
		var shared: Array = Loc.t("generic_young")
		for index in [3,23]:
			var n = street[index]
			var name_before: String = n.display_name
			var line_before: int = n.line_i
			n.display_name = "Dani"
			n.line_i = shared.size()
			g._recent_generic = []
			g._chat(n,{})
			var own: Array = Loc.t("generic_teen" if index==3 else "generic_young_adult")
			t._check(shared.size()+own.size()>20 and g.dlg!=null and g.dlg.lines==own[0] and g.dlg.from==n,"youth dialogue by age "+language+" "+str(index))
			t._check(g.whisper_pool(n).has(Loc.t("whisper_young")[0]),"youth asides "+language+" "+str(index))
			g.dlg = null
			g.hud.dlg_slot.hide()
			n.display_name = name_before
			n.line_i = line_before
	g._recent_generic = recent
	Loc.lang = lang
	g.eventos = events
	for key in ["chismes","chismes_pool"]:
		g.stats.erase(key)
	g.stats.merge(news)

func run(t,g) -> void:
	g.phase = "selfshot"
	g.dev_blind = true
	g.set_time(11.25)
	g.set_rain(false,1e9)
	g.player.hide()
	g.hud.play_ui.hide()
	for age in [17,18]:
		var sleepy := 0
		for i in 100:
			if Youth.expression(age,(i+0.5)/100.0)==2:
				sleepy += 1
		t._check(sleepy==(65 if age==17 else 35),"half-closed eyes at "+str(age))
	_mix(t,g,96,[10,19,29,38])
	_mix(t,g,48,[5,10,14,19])
	_mix(t,g,20,[2,4,6,8])
	for v in [[12,"kid"],[13,"young"],[17,"young"],[18,"young"],[25,"young"],[26,"adult"],[59,"adult"],[60,"old"]]:
		t._check(Ages.group(v[0],"adult_f")==v[1],"age boundary "+str(v[0]))
	for id in Ages.YEARS:
		var who = g.named.get(id)
		t._check(who!=null and who.age_group=="young" and who.age_years==Ages.YEARS[id] and who.is_minor()==(id=="abraham"),"unique youth "+id)
	for id in ["sinai_hijo","miriam","ruz_hija","julio_jogan","mariajo"]:
		t._check(g.named[id].age_group==("old" if id=="julio_jogan" else ("adult" if id=="mariajo" else "kid")),"existing age "+id)
	var street := {}
	var census := [0,0,0,0]
	var school: Array = g.ninos._street_kids()
	var young := []
	for n in g.npcs:
		if not n.has_meta("street_index"):
			continue
		street[n.get_meta("street_index")] = n
		census[["kid","young","adult","old"].find(n.age_group)] += 1
		if n.age_group=="young":
			young.append(n)
	t._check(census==([5,10,14,19] if Settings.lean() else [10,19,29,38]),"actual street roster "+str(census))
	t._check(young.all(func(n): return n.is_minor()==school.has(n) and not n.look_data.get("smoke",false)),"school schedule only for minors, no random cigarettes")
	_conversations(t,g,street)
	var pl = g.world.plaza
	var hub: Vector2 = pl.spot(0.6,8.75)
	var middle := Vector3(hub.x,pl.level+0.052,hub.y)
	var axis: Vector2 = (pl.spot(1,1)-pl.spot(0,1)).normalized()
	var along := Vector3(axis.x,0,axis.y)
	var out := Vector3(-axis.y,0,axis.x)
	g.player.p = hub+Vector2(7,7)
	g.player.sync()
	g.lights.tick(0.5,hub)
	for n in g.npcs:
		if n.p.distance_to(hub)<14:
			n.hide()
	var cast := []
	for i in 8:
		var n = g._make_npc("",Youth.model(i),"adult_f" if i in Youth.GIRLS else "adult_m",hub)
		n.state = "busy"
		n.still = true
		n.hide()
		n.anim(true,0.12,1.3,false)
		var prop: Node3D = n._handheld
		t._check(n.age_group=="young" and (prop==null if i==3 else prop!=null and prop.get_parent()==n._hr and prop.visible and prop.name==StringName(n.look_data.item)),"hand prop "+str(i))
		if prop!=null:
			n.phone = true
			n.anim(false,0.1,0,false)
			t._check(not prop.visible,"free hand for call "+str(i))
			n.phone = false
		n.anim(false,0.1,0,false)
		cast.append(n)
	if not t.shots:
		return
	var face := atan2(out.x,out.z)
	for group in 2:
		var key := "diario" if group==0 else "salir"
		for j in 4:
			var n = cast[group*4+j]
			n.global_position = middle+along*(j-1.5)*1.44+out*(0.1 if j in [1,2] else -0.07)
			n.h = face-(j-1.5)*0.29
			n.sync()
			n.vis.position.y = 0
			n.show()
		await _view(t,g,middle+Vector3.UP*0.94,middle+out*5.42+Vector3.UP*1.72,key)
		await _view(t,g,middle+Vector3.UP*0.88,middle-out*5.42+Vector3.UP*1.9,key+"_espalda")
		for j in 4:
			cast[group*4+j].hide()
	for side in [0,1]:
		for j in 2:
			var n = cast[1 if j==0 else 4]
			n.global_position = middle+along*(j-0.5)*1.59
			n.h = face+(1 if j==0 else -1)*(1.32 if side else 0.14)
			n.sync()
			n.vis.position.y = 0
			n.show()
		await _view(t,g,middle+Vector3.UP*1.14,middle+out*3.23+Vector3.UP*1.43,"perfil" if side else "cortes",34)
		cast[1].hide()
		cast[4].hide()
	for i in [1,7]:
		var n = cast[i]
		n.global_position = middle
		n.h = face
		n.sync()
		n.vis.position.y = 0
		n.show()
		var aim: Vector3 = n._handheld.global_position
		await _view(t,g,aim,aim+out*1.17+along*0.22+Vector3.UP*0.25,"roster" if i==7 else "movil",34)
		n.hide()
	for i in 4:
		var n = [street[2],cast[0],street[1],street[0]][i]
		n.global_position = middle+along*(i-1.5)*1.5
		n.h = face
		n.away = false
		n.sync()
		n.vis.position.y = 0
		n.anim(false,0.016,0,false)
		n.show()
	await _view(t,g,middle+Vector3.UP*0.98,middle+out*5.7+Vector3.UP*1.52,"edades")
	# Show the same four phone meshes from both sides on a tabletop.
	var desk := Node3D.new()
	g.add_child(desk)
	desk.position = middle+out*3+Vector3.UP*0.92
	desk.rotation.y = face
	for j in 9:
		Youth._box(desk,0xb47d59 if j%2 else 0xbe8966,Vector3(0,-0.021,(j-4)*0.151),Vector3(1.9,0.042,0.148))
	for j in 4:
		var object := Node3D.new()
		desk.add_child(object)
		Youth._phone(object,Youth.MODELS[[0,1,6,5][j]].case)
		object.position = Vector3((j-1.5)*0.266,0.036 if j!=2 else 0.058,0)
		object.rotation = Vector3(-PI/2,0.08-j*0.051,0)
		if j==2:
			object.rotate_object_local(Vector3.UP,PI)
	await _view(t,g,desk.position,desk.position+out*0.43+Vector3.UP*1.16,"pantalla",32)
	desk.free()
