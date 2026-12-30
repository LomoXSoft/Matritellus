extends RefCounted

const Creator = preload("res://scripts/creator.gd")
const Chara = preload("res://scripts/chara.gd")

static func run(t,g) -> void:
	g.menu.close()
	g.look_sel = Creator.defaults()
	g._start_creator()
	await t._frames(55)
	var old := Creator.defaults().slice(0,35)
	old[10] = 45
	old[26] = 2
	var restored := Creator.clean(old)
	t._check(restored.slice(0,35)==old and restored.slice(35)==[0,0,0] and Creator.look(old).scale==1.0,"Lustre | older saves keep their features")
	for lang in ["es","en"]:
		var labels: Array = Loc.TX.c_values[lang]
		t._check(labels.size()==Creator.OPTIONS.size() and Loc.TX.c_names[lang].size()==labels.size(),"Lustre | labels "+lang)
		for opt in [7,8,10,26,35,36,37]:
			t._check(labels[opt].size()==Creator.OPTIONS[opt].values.size(),"Lustre | values "+lang+str(opt))
	for opt in [7,8,10,26,35,36,37]:
		g.creator_goto(opt)
		g._creator_input("left")
		var last: int = 49 if opt==10 else Creator.OPTIONS[opt].values.size()-1
		t._check(g.look_sel[opt]==last and g.creator_tab==0,"Lustre | last option "+str(opt))
	g.look_sel[26] = 3
	g.look_sel[35] = 1
	g.look_sel[36] = 0
	g.look_sel[7] = 9
	g.look_sel[8] = 14
	g.look_sel[10] = 46
	g._refresh_creator()
	t._check(g.player.size>1.0 and g.hud.creator_shown().contains(Loc.t("c_names")[37]),"Lustre | height on screen")
	await t._shot("rasgos_lustre")
	g.hud.hide_creator()
	g.phase = "selfshot"
	g.player.hide()
	g.hud.play_ui.hide()
	g.set_time(12)
	var plaza := Vector2(-161.85,-54.4)
	var centre := Vector3(plaza.x,MapData.foot(plaza)+1.08,plaza.y)
	var actors := []
	for i in 4:
		var actor := Chara.new()
		g.add_child(actor)
		actor.setup(Creator.look(Creator.defaults()))
		actor.collision_layer = 0
		actor.collision_mask = 0
		actor.position = centre+Vector3((i-1.5)*1.45,-1.08,0)
		actors.append(actor)
	var examples := [
		{"hair_style":46,"brows":9,"face":14,"nose":3,"scale":1.07,"mark":2},
		{"hair_style":47,"canas":2,"brows":11,"face":16,"nose":4,"build":1.2,"bags":2,"scale":0.93},
		{"hair_style":49,"hair":0x9e422a,"brows":10,"nose":6,"mark":1,"lashes":1},
		{"hair_style":48,"brows":7,"face":15,"nose":5,"mark":5,"bags":1}]
	for j in 3:
		for i in 4:
			var a = actors[i]
			var o := Creator.look(Creator.defaults())
			o.merge(examples[i],true)
			if j==1:
				o.mark = [4,3,1,5][i]
				o.face = 0
				o.skin = [0x8d5a3b,0xf6c9a0,0xfbd7b5,0xc98e5f][i]
			if j==2:
				o.hat = ["cap","diadema","visera","panama"][i]
				o.glasses = [18,1,0,0][i]
				o.physique = ["mazao","ternesco","ternesco","mazao"][i]
			a.set_look(o)
			a.rotation.y = -0.85 if j==1 else -0.1*(i-1.5)
			a.reset_physics_interpolation()
			t._check(a.look==o and is_equal_approx(a.size,float(o.scale)),"Lustre | model "+str(i)+" view "+str(j))
		await t._view_at(centre+Vector3(0,0.92,7.15),centre,"rasgos_"+str(j),27.0)
	# Keep saved beard IDs, including the independent stubble conversion.
	for kind in range(25):
		var sel := Creator.defaults()
		sel[8] = kind
		var saved := Creator.clean(sel)
		t._check((saved[8]==0 and saved[23]==1) if kind==5 else (saved[8]==kind and Creator.look(saved).face==kind),"Lustre | beard ID "+str(kind))
	for row in 2:
		for i in 4:
			var kind := 17+4*row+i
			var actor = actors[i]
			var look := Creator.look(Creator.defaults())
			look.merge({"face":kind,"hair_style":[8,14,46,33][i],"hair":[0x563222,0x272224,0x8c4122,0x483220][i],
				"skin":[0xf6c9a0,0xe9b58c,0xfbd7b5,0xc98e5f][i],"physique":"ternesco" if i%2 else "mazao","hat":""},true)
			actor.set_look(look)
			actor.rotation.y = 0
			actor.reset_physics_interpolation()
			var beard := Chara.Rasgos.beard(actor,kind)
			t._check(beard.get_surface_count()==1 and beard.get_aabb().has_volume() and beard==Chara.Rasgos.beard(actor,kind),"Lustre | cached beard mesh "+str(kind))
		await t._view_at(centre+Vector3(0,.39,6.85),centre+Vector3(0,.24,0),"barbas_grupo_"+str(row),27.0)
		for actor in actors:
			actor.rotation.y = -.95
			actor.reset_physics_interpolation()
		await t._view_at(centre+Vector3(0,.39,6.85),centre+Vector3(0,.24,0),"barbas_lado_"+str(row),27.0)
	# A comb-over must render strands above the crown, even after mesh indexing.
	var hair: Dictionary = Chara.Rasgos.meshes
	var bald: ArrayMesh = hair[Vector2i(47,90)]
	var comb: ArrayMesh = hair[Vector2i(48,90)]
	t._check(comb.get_aabb().end.y>1.88 and comb.get_aabb().end.y>bald.get_aabb().end.y,"Lustre | strands above the crown")
	for a in actors: a.queue_free()
