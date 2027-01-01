extends RefCounted

const Creator = preload("res://scripts/creator.gd")
const Chara = preload("res://scripts/chara.gd")

static func run(t,g) -> void:
	g.menu.close()
	t.shots = t.shots or OS.get_cmdline_user_args().has("--window")
	g.look_sel = Creator.defaults()
	g._start_creator()
	await t._frames(55)
	var old := Creator.defaults().slice(0,35)
	old[10] = 45
	old[26] = 2
	var restored := Creator.clean(old)
	t._check(restored.slice(0,35)==old and restored.slice(35)==[0,0,0,0,0,0] and Creator.look(old).scale==1.0,"Lustre | older saves keep their features")
	var with_wool := Creator.defaults().slice(0,38)
	with_wool[37] = 2
	with_wool.append({"gorro":151,"bufanda":342})
	var migrated := Creator.clean(with_wool)
	t._check(migrated.back()==with_wool.back() and migrated.slice(38,41)==[0,0,0] and Creator.look(with_wool).scale==1.07,"Lustre | original height and knit colours survive migration")
	t._check(Creator.OPTIONS[16].values==[1.0,0.86,1.2] and not Creator.look(restored).has("physique"),"Lustre | fitness still earned in play")
	var language := Loc.code()
	for lang in Loc.LANGS:
		Loc.lang = lang
		var labels: Array = Loc.t("c_values")
		t._check(labels.size()==Creator.OPTIONS.size() and Loc.t("c_names").size()==labels.size(),"Lustre | labels "+lang)
		for opt in [3,4,5,6,7,8,10,25,26,35,36,37,38,39,40]:
			t._check(labels[opt].size()==Creator.OPTIONS[opt].values.size(),"Lustre | values "+lang+str(opt))
	Loc.lang = language
	for opt in [3,4,5,6,7,8,10,25,26,35,36,38,39,40,37]:
		g.creator_goto(opt)
		g.look_sel[opt] = 0
		g._creator_input("left")
		var last: int = Creator.OPTIONS[opt].values.size()-1
		t._check(g.look_sel[opt]==last and g.creator_tab==0,"Lustre | last option "+str(opt))
	g.look_sel = Creator.defaults()
	g.look_sel[37] = 2
	g.look_sel[38] = 1
	g.look_sel[39] = 2
	g.look_sel[40] = 2
	g.look_sel[5] = 10
	g.look_sel[4] = 9
	g.look_sel[6] = 7
	g.look_sel[7] = 12
	g.look_sel[10] = 46
	g.look_sel[35] = 7
	g.look_sel[26] = 7
	g.creator_goto(38)
	g._refresh_creator()
	t._check(g.hud.creator_shown().contains(Loc.t("c_names")[38]),"Lustre | head shape on screen")
	await t._frames(3)
	var picture: Rect2 = g.hud.ficha.portrait_rect()
	var crown := INF
	for part in g.player.neck.get_children():
		if part is MeshInstance3D and part.visible:
			var box: AABB = part.global_transform*part.get_aabb()
			var point: Vector3 = box.get_center()
			point.y = box.end.y
			crown = minf(crown,g.cam.unproject_position(point).y)
	t._check(crown>picture.position.y+5 and g.cam.unproject_position(g.player.global_position).y<picture.end.y,"Lustre | tall head and quiff fit in photo")
	await t._shot("lustre_forma")
	g.look_sel = Creator.defaults()
	g.look_sel[37] = 2
	g.creator_goto(37)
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
	# Start with the same shirt, skin and haircut. The last two rows mix
	# headwear and glasses with the earned body shapes and the merged NPC path.
	var faces := [
		{"head_shape":1,"eyes":10,"brows":12,"mark":7,"nose":8,"ears":2,"blush":1},
		{"head_shape":2,"eyes":11,"brows":13,"mark":1,"nose":7,"ears":1,"blush":2},
		{"head_shape":3,"eyes":12,"brows":15,"mark":8,"nose":9,"ears":3,"blush":4},
		{"head_shape":4,"eyes":13,"brows":14,"mark":6,"ears":0,"blush":3}]
	for j in 4:
		for i in 4:
			var a = actors[i]
			var o := Creator.look(Creator.defaults())
			o.merge(faces[i],true)
			o.hair_style = 17
			if j>=1:
				o.hair = Creator.OPTIONS[4].values[9+i]
				o.hair_style = [46,53,56,52][i]
				o.eye_color = Creator.OPTIONS[6].values[7+i%3]
				o.skin = Creator.OPTIONS[3].values[[6,0,7,5][i]]
				o.lashes = i
				o.shirt = [0x457764,0xfdd368,0x3569b3,0xba4860][i]
				o.face = [15,0,0,0][i]
			if j>=2:
				o.hat = ["cap","beret","panama","diadema"][i]
				o.glasses = [1,8,18,0][i]
				o.earrings = [2,5,1,7][i]
				o.physique = "mazao" if i%2 else "ternesco"
			a.merge_ok = j>=2
			a.set_look(o)
			a.rotation.y = -0.78 if j==3 else -0.11*(i-1.5)
			a.reset_physics_interpolation()
			var expected: Vector3 = Chara.Rasgos.HEADS[i+1]
			a.set_blink(0.5)
			a.set_blink(1.0)
			a.set_blink(0.0)
			a.glad_eyes(true)
			a.glad_eyes(false)
			t._check(a._eyes_open.scale.is_equal_approx(expected) and a._eyes_closed.scale.is_equal_approx(expected) and a._eyes_glad.scale.is_equal_approx(expected),"Lustre | blink and joyful eyes keep head proportions %s/%s"%[j,i])
		await t._view_at(centre+Vector3(0,0.52,6.99),centre+Vector3(0,0.10,0),"lustre_caras_"+str(j),27.0)
	for a in actors: a.merge_ok = false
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
