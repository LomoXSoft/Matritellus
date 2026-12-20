extends RefCounted
## Render pairs from wardrobe indices (including weekly rails and the masks).
## Each cell contains Ternesco on the left and Mazao on the right.
const Ch := preload("res://scripts/chara.gd")
const Cr := preload("res://scripts/creator.gd")
const Catalog := preload("res://scripts/catalogo_moda.gd")
const SHAPES := ["ternesco","mazao"]
const OPTIONS := [15,34,17,0,12,13,32,33,14,28,29,27,20,30,31]
const OUT := "res://shots/ajustes/"
const PAGE := 12
const Bath := preload("res://scripts/bano.gd")
var items := []
var coverage := {}

func _list() -> void:
	for opt in OPTIONS:
		coverage[opt] = []
		var vals: Array = Cr.OPTIONS[opt]["values"]
		for i in vals.size():
			if i==Cr.NOTHING.get(opt,-1) or (opt in [27,30,31] and i==0):
				continue
			var sel := Cr.defaults()
			sel[2] = 9 if opt in [14,17,34] else 1
			sel[18] = 3 if opt==17 else 1
			sel[opt] = i
			if opt==27:
				sel[15] = Cr.OPTIONS[15]["values"].find(22)
			if opt==20:
				sel[11] = 2
			var label: String = Loc.TX.c_values.es[opt][i]
			items.append([Loc.TX.c_names.es[opt],label,Cr.look(sel)])
			coverage[opt].append(vals[i])
	# Accessories worn together and over the thickest tops.
	for row in [
		["Gabán y cámara",28,10,0,0,3,0],["Plumas y bolso",14,14,0,0,0,0],
		["Chal y mandil",25,0,6,2,0,0],["Abrigo y bufanda",38,9,0,0,0,0],
		["Vestido y perlas",22,4,0,0,5,0],["Traje y flor",27,11,0,0,0,0],
		["Jersey y medalla",13,2,0,0,0,0],["Cámara y toquilla",25,10,3,2,1,0],
		["Bandolera y abrigo",66,18,0,0,0,5],["Delantal y falda",41,8,0,0,0,6],
		["Chaleco y riñonera",43,13,0,0,0,8],["Camiseta y pañuelo",21,0,0,0,0,0],
		["Misa con mantilla",29,3,1,0,2,0],["Corbata y chaqueta",27,6,0,0,0,3],
		["Vestido y bolso",68,18,0,0,13,0],["Gargantilla y chal",87,17,4,0,0,0],
		["Pichi y mandil",22,0,0,3,0,0],["Parka y pañuelo",20,5,0,0,0,0],
		["Gafas y aros",0,15,0,0,6,4],["Gafas y pendientes",19,12,0,0,11,7]]:
		var s := Cr.defaults()
		s[15] = Cr.OPTIONS[15]["values"].find(row[1])
		s[14] = row[2]
		s[28] = row[3]
		s[29] = row[4]
		s[13] = row[5]
		s[34] = row[6]
		if row[1]==21:
			s[20] = 1
		if row[1]==29:
			s[0] = 14
		if row[0].begins_with("Gafas"):
			s[12] = 15 if row[1]==0 else 12
		items.append(["Conjuntos",row[0],Cr.look(s)])
	for i in Bath.SUITS.size():
		var look := Cr.look(Cr.defaults())
		look.review_suit = i
		items.append(["Bañador",["Azul","Coral","Verde"][i],look])
	for i in range(1,Cr.OPTIONS[8].values.size()):
		if i==Cr.STUBBLE_FACE:
			continue
		var sel := Cr.defaults()
		sel[8] = i
		items.append(["Barba",Loc.TX.c_values.es[8][i],Cr.look(sel)])
	var stubble := Cr.look(Cr.defaults())
	stubble.barba3 = 1
	items.append(["Barba","De tres días",stubble])

func _all_stock() -> bool:
	for store in Catalog.STOCK.values():
		for opt in store:
			for value in store[opt]:
				if value not in coverage.get(opt,[]):
					return false
	for rail in Catalog.WEEKLY.values()+[Catalog.MARKET]:
		for value in rail:
			if value not in coverage[15]:
				return false
	return true

func _studio(g) -> SubViewport:
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(1584,1200)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	vp.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	g.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("dce7e6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.55
	var cam := Camera3D.new()
	cam.environment = env
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 10
	cam.position = Vector3(0,0,8)
	vp.add_child(cam)
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34,-37,0)
	sun.light_energy = 0.29
	vp.add_child(sun)
	return vp

func _accessories(c) -> bool:
	var layers := {}
	var rigid := 0
	var shoulders := 0
	for part in c.neck.get_children()+c.inner.get_children():
		var layer: String = part.get_meta("layer","")
		layers[layer] = true
		if layer=="earrings" and c.physique=="ternesco":
			# Test each stud, wire and drop against the cheek at its own height.
			var dy: float = part.position.y-1.38
			var edge := Ch.Silhouette.cheek_point(Vector3(sqrt(maxf(0,0.25-dy*dy)),dy,0))
			if absf(part.position.x)<=edge.x:
				return false
		if part.has_meta("fitted_rigid"):
			if not part.mesh is BoxMesh:
				return false
			rigid += 1
		if c.physique=="mazao" and c.look.top in [98,99] and is_equal_approx(absf(part.position.x),0.531):
			if part.material_override!=Ch.Parts.mat(0xffc124 if c.look.top==98 else 0x222134):
				return false
			shoulders += 1
	if c.physique=="mazao" and c.look.top in [98,99] and shoulders!=2:
		return false
	if c.look.get("pendant",0) in [13,14,18] and rigid!=2:
		return false
	if c.look.get("careta","")!="" and not c.neck.has_node("careta"):
		return false
	for opt in [0,12,13,14,20,28,29]:
		var name: String = Cr.OPTIONS[opt].key
		var empty = Cr.OPTIONS[opt].values[Cr.NOTHING[opt]]
		if c.look.get(name,empty)!=empty and not layers.has(name):
			return false
	return true

func _valid(c) -> bool:
	if not c._hr.position.is_finite() or not c._hl.position.is_finite():
		return false
	var todo := [c.inner]
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		todo.append_array(n.get_children())
		if n is MeshInstance3D:
			if n.mesh==null or n.mesh.get_surface_count()==0:
				return false
			var box: AABB = (c.inner.global_transform.affine_inverse()*n.global_transform)*n.get_aabb()
			if not box.is_finite() or box.size.length()>4.5 or box.get_center().length()>3.5:
				return false
	return true

func _crowns(vp: SubViewport) -> bool:
	var c := Ch.new()
	c.track_layers = true
	vp.add_child(c)
	c.setup_body()
	var ok := true
	for hat in ["visera","cinta"]:
		for shape in [""]+SHAPES:
			for style in [0,Ch.CALVO,Ch.RASURADO,Ch.CORTITO]:
				var o := Cr.look(Cr.defaults())
				o.merge({"hat":hat,"physique":shape,"hair_style":style},true)
				c.set_look(o)
				var crown := false
				for n in c.neck.get_children():
					if n is MeshInstance3D and n.get_meta("layer","")=="hair":
						var box: AABB = n.transform*n.get_aabb()
						crown = crown or box.end.y>1.91
				ok = ok and crown==(style==0)
	c.free()
	return ok

func run(t,g,shots: bool) -> void:
	_list()
	t._check(_all_stock(),"Every store, weekly and market item is represented")
	t._check(coverage[33].size()==3 and coverage[15].size()==99,"Three masks and all tops")
	g.phase = "selfshot"
	var vp := _studio(g)
	t._check(_crowns(vp),"Open hats keep hair on top and respect shaved and bald heads")
	var manifest := []
	if shots:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for first in range(0,items.size(),PAGE):
		var models := []
		var bad := []
		var page := first/PAGE
		for i in mini(PAGE,items.size()-first):
			var entry: Array = items[first+i]
			manifest.append(entry.slice(0,2))
			for j in 2:
				var c := Ch.new()
				vp.add_child(c)
				var o: Dictionary = entry[2].duplicate()
				o.physique = SHAPES[j]
				c.track_layers = true
				c.setup(o)
				if o.has("review_suit"):
					var bath := Bath.new()
					bath.G = {"player":c}
					bath.suit = o.review_suit
					bath._wear()
				c.anim(false,0,0,false)
				c.set_blink(0)
				c.position = Vector3((i%3*2+j-2.5)*2.2,(1.5-i/3)*2.5-1.08,0)
				c.collision_mask = 0
				c.collision_layer = 0
				if not _valid(c) or not _accessories(c) or c.physique!=SHAPES[j]:
					bad.append([entry[1],SHAPES[j]])
				models.append(c)
		t._check(bad.is_empty(),"Sheet %02d, %d figures, invalid %s" % [page,models.size(),str(bad)])
		if shots:
			for angle in 2:
				for c in models:
					c.rotation.y = (PI if c.look.get("panuelo",0)==1 else 0.84) if angle else 0.0
				vp.render_target_update_mode = SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				var img := vp.get_texture().get_image()
				var path := OUT+"%02d_%d.jpg" % [page,angle]
				if img.save_jpg(path,0.96)!=OK:
					t._check(false,"Saving "+path)
				img.resize(792,600,Image.INTERPOLATE_LANCZOS)
				img.save_jpg(OUT+"mini_%02d_%d.jpg" % [page,angle],0.92)
		for c in models:
			c.free()
		await t._frames(1)
	if shots:
		var file := FileAccess.open(OUT+"index.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(manifest))
		file.close()
	print("Outfits per body: ",items.size())
	vp.free()
