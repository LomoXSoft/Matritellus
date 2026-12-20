extends RefCounted
## Model review only. No slot writes and no extra selection in the creator.
const Ch := preload("res://scripts/chara.gd")
const Creator := preload("res://scripts/creator.gd")
const Forms := preload("res://scripts/silueta.gd")
const Parts := preload("res://scripts/parts.gd")
const STAGE := Vector3(-1800,52,-1534)
const SHAPES := [Forms.TERNESCO,Forms.MAZAO]

func _look(shape: String,top: int,build := 1.0) -> Dictionary:
	var o := Creator.look(Creator.defaults())
	o.merge({"top":top,"shirt":0x2587a6,"hair":0x603825,"build":build,"shoes":0x253548},true)
	if shape!="":
		o.physique = shape
	if top==2:
		o.shirt = 0x374662
		o.shirt2 = 0xb93138
	if top==22:
		o.merge({"shirt":0xad3256,"gender":1,"hair_style":4,"lashes":1,"earrings":1,"shirt2":0xffc549},true)
	if top==12:
		o.shirt = 0xe87532
	return o

func _mannequin(g,o: Dictionary):
	var c := Ch.new()
	g.add_child(c)
	c.setup(o)
	c.collision_mask = 0
	c.collision_layer = 0
	c.sync()
	return c

func _check_models(t,g) -> void:
	var c = _mannequin(g,_look("",0))
	var base = c.inner.get_child(1).mesh
	var size: Vector3 = base.get_aabb().size
	t._check(Creator.OPTIONS[16]["values"]==[1.0,0.86,1.2] and not Creator.look(Creator.random()).has("physique"),"Creator retains the three original builds")
	for shape in SHAPES:
		var natural := 0.86 if shape==Forms.TERNESCO else 1.2
		var o := _look(shape,0,natural)
		var copy := o.duplicate(true)
		c.set_look(o)
		var torso = c.inner.get_child(1)
		var vertices: PackedVector3Array = torso.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var waist := 0.0
		var chest := 0.0
		for point in vertices:
			var q: Vector3 = torso.transform*point
			if q.y>0.42 and q.y<0.56:
				waist = maxf(waist,absf(q.x))
			if q.y>0.82 and q.y<0.92:
				chest = maxf(chest,absf(q.x))
		t._check(waist>0.62 and chest<0.535 if shape==Forms.TERNESCO else waist<0.35 and chest>0.55,"Distinct outline %s waist %.3f chest %.3f" % [shape,waist,chest])
		t._check(o==copy and c.look.build==natural and torso.mesh!=base and base.get_aabb().size==size,"Natural build and original mesh preserved "+shape)
		var hand: Vector3 = c._hr.scale
		c.box_gloves(0x995522)
		c.box_gloves()
		t._check(c._hr.scale.is_equal_approx(hand),"Gloves come off at correct hand size "+shape)
		var checked := 0
		for top in Creator.OPTIONS[15]["values"]:
			var variant := _look(shape,top)
			c.set_look(variant)
			c.anim(true,0.05,6.5)
			if c.inner.get_child_count()>3 and c._hr.position.is_finite() and c._fl.position.x<c._fr.position.x and c._hl.position.x<0:
				checked+=1
		t._check(checked==Creator.OPTIONS[15]["values"].size(),"Clothed and posed %d tops on %s" % [checked,shape])
		for drive in [true,false]:
			var rider := Ch.new()
			var model := rider.sit(o,drive)
			t._check(model.get_child_count()>0 and rider._fr.visible!=drive,"Seated %s driving %s" % [shape,drive])
			model.free()
			rider.free()
		c.set_look(_look("",0,natural))
		t._check(c.physique=="" and c._girth==natural and c.inner.get_child(1).mesh==base and c._hl.scale==c.HAND_SIZE,"Restored original shape "+shape)
	c.free()

func _studio(t,g) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	g.set_time(13.0)
	var stage := Node3D.new()
	g.add_child(stage)
	stage.position = STAGE
	stage.add_child(Parts.part("box",0xd1c4aa,Vector3(0,-0.05,0),Vector3(28,0.1,44)))
	stage.add_child(Parts.part("box",0xa4c6c3,Vector3(0,4,-2.5),Vector3(28,9,0.1)))
	g.cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	for style in ["cinco","frente","perfil","traje","sudadera","vestido","estampado","carrera"]:
		var top: int = {"traje":2,"sudadera":12,"vestido":22,"estampado":35}.get(style,0)
		var row := [["",0.86],["",1.0],["",1.2],["ternesco",1.0],["mazao",1.0]] if style=="cinco" else [["",1.0],["ternesco",1.0],["mazao",1.0]]
		var people := []
		for i in row.size():
			var c = _mannequin(g,_look(row[i][0],top,row[i][1]))
			var x := (i-(row.size()-1)*0.5)*1.95
			c.position = STAGE+Vector3(x,0,0)
			c.h = PI/2 if style=="perfil" else (0.66 if style in ["carrera","sudadera"] else 0.0)
			if style=="carrera":
				for k in 24:
					c.anim(true,0.028,9.3)
			else:
				c.anim(false,0.0,0.0,false)
			c.set_blink(0)
			c.sync()
			people.append(c)
		g.cam.size = 5.57 if style=="cinco" else 3.42
		g.cam.position = STAGE+Vector3(0,1.99,8)
		g.cam.look_at(STAGE+Vector3(0,0.97,0))
		await t._shot("fisicos_"+style)
		for person in people:
			person.free()
	stage.free()
	g.cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	g.player.visible = true
	g.phase = "free"

func _swimsuits(t,g,shots: bool) -> void:
	var original: Dictionary = g.player.look.duplicate(true)
	var p = g.world.climatizada.dentro
	g.chavisca = true
	g.set_time(13)
	g._use_door(true,p)
	await t._frames(25)
	var b = p.bath
	for shape in SHAPES:
		var o := _look(shape,2,1.2)
		g.player.set_look(o)
		b._place(Vector2(30,2))
		b._change(1)
		t._check(g.player.physique==shape and g.player.look.top==0 and b.suit==1,"Swimwear keeps "+shape)
		b._place(Vector2(42,-1.0))
		g.player.h = p.in_h
		g.player.sync()
		b.basin = 0
		for k in 18:
			b.travel(Vector2.RIGHT,5,0.04)
			b.pose(0.04)
		t._check(g.player.inner.rotation.x>0.95 and g.player._hr.position.is_finite(),"Swimming stroke "+shape)
		if shots:
			g.phase = "selfshot"
			g.hud.play_ui.visible = false
			var focus := Vector3(g.player.p.x,p.level+0.45,g.player.p.y)
			g.cam.position = focus+Vector3(2.24,0.96,-2.39)
			g.cam.look_at(focus)
			await t._shot("fisicos_agua_"+shape)
			g.phase = "free"
		b._restore()
		t._check(g.player.physique==shape and g.player.look==o and b.suit<0,"Dry clothes restored "+shape)
	g._use_door(false,p)
	g.player.set_look(original)
	await t._frames(25)

func run(t,g,shots: bool) -> void:
	_check_models(t,g)
	if shots:
		await _studio(t,g)
	await _swimsuits(t,g,shots)
