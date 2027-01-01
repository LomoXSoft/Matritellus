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
	# Virginia's bag is a held item under the hand, not a layer on the torso.
	if c.look.get("pendant",0)==20:
		var bag = c._hl.get_node_or_null("Bolso")
		if bag==null or bag.get_child_count()==0: return false
		layers["pendant"] = true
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

# Measure both sides of the actual seam. A whole-mesh bounding box also
# includes the shoulders on Mazao and the widest part of Ternesco's belly.
func _waist_radius(c, height: float) -> float:
	var radius := 0.0
	for part in c.inner.get_children():
		if not part is MeshInstance3D or part.get_meta("layer","") not in ["body","top"]:
			continue
		var bounds: AABB = part.transform*part.mesh.get_aabb()
		if height<bounds.position.y or height>bounds.end.y: continue
		var faces: PackedVector3Array = part.transform*part.mesh.get_faces()
		for i in range(0,faces.size(),3):
			for j in 3:
				var p := faces[i+j]
				var q := faces[i+(j+1)%3]
				if (p.y<height)==(q.y<height): continue
				radius = maxf(radius,absf(lerpf(p.x,q.x,(height-p.y)/(q.y-p.y))))
	return radius

func _waists(t,vp: SubViewport) -> void:
	var c := Ch.new()
	c.track_layers = true
	vp.add_child(c)
	c.setup_body()
	var sel := Cr.defaults()
	sel[34] = 1 # jeans
	for top in [0,14,28,34,43,58,69,Ch.Confeccion.X_PROPIACION]:
		sel[15] = Cr.OPTIONS[15].values.find(top)
		for i in 5:
			sel[16] = [1,0,2,0,0][i]
			var outfit := Cr.look(sel)
			outfit.physique = ["","","","mazao","ternesco"][i]
			c.set_look(outfit)
			var above := _waist_radius(c,Ch.Silhouette.BELT_EDGE+0.0001)
			var below := _waist_radius(c,Ch.Silhouette.BELT_EDGE-0.0001)
			t._check(outfit.bottom==1 and above>0 and absf(below-above)<above*0.03,
				"Waist step, top %d build %d: %.4f to %.4f" % [top,i,above,below])
	c.free()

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

# Probe the outside of the scalp at the temples and nape, where the cropped
# locks used to leave skin exposed. Run even when no pictures are requested.
func _covered(c,hat: String) -> bool:
	var faces := PackedVector3Array()
	for n in c.neck.get_children():
		if n.get_meta("layer","")=="hair":
			faces.append_array(n.transform*n.mesh.get_faces())
	var angles := [-1.52,1.52,2.4,3.10]
	if hat=="beisbol_atras": angles.append(0.0)
	for angle in angles:
		for height in ([0.281,0.321] if angle==0.0 else [0.119,0.194]):
			var ray := Vector3(sin(angle),0,cos(angle))
			var origin: Vector3 = Vector3.UP*(1.38+height)+ray*sqrt(0.25-height*height)
			var found := false
			for i in range(0,faces.size(),3):
				if Geometry3D.segment_intersects_triangle(origin,origin+ray*0.25,faces[i],faces[i+1],faces[i+2])!=null:
					found = true
					break
			if not found: return false
	return true

func _cropped_hair(t,c) -> void:
	var o := Cr.look(Cr.defaults())
	o.hair = 0x452415
	for hat in ["invierno","duende","lana","beret","cap","cinta","copa","beisbol_atras"]:
		o.hat = hat
		var gaps := []
		for style in [0,13,14,15,16,18,19,20,21,22,23,24,25,26,27,28,29,30,Ch.RULOS,Ch.MATA,52,53,54,55,Ch.Peinados.RAPADO_NUDO]:
			o.hair_style = style
			c.set_look(o)
			if not _covered(c,hat): gaps.append(style)
		t._check(gaps.is_empty(),"Temple and nape coverage under %s, gaps %s"%[hat,gaps])

func _hat_hair(t,vp: SubViewport,shots: bool) -> void:
	var c := Ch.new()
	c.track_layers = true
	vp.add_child(c)
	c.setup_body()
	_cropped_hair(t,c)
	var hats := ["beret","lana","cap","straw"] + Ch.Peinados.PANOS
	for hat in hats:
		var o := Cr.look(Cr.defaults())
		o.merge({"hat":hat,"hair_style":0,"hair":0x502718},true)
		c.set_look(o)
		var front := false
		var side := false
		var back := false
		for n in c.neck.get_children():
			if n.get_meta("layer","")!="hair": continue
			for v in n.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = n.transform*v-Vector3.UP*1.38
				if p.length()<=0.50: continue
				front = front or (p.z>0.34 and p.y<0.30)
				side = side or (absf(p.x)>0.46 and p.y<0.03)
				back = back or (p.z < -0.4 and p.y<0)
		t._check(side and back and (front or Ch.hat_cut(hat)!=3),"Hair follows the visible scalp under "+hat)
		for style in [Ch.CALVO,Ch.CUATRO_PELOS]:
			o.hair_style = style
			c.set_look(o)
			t._check(not c.neck.get_children().any(func(n): return n.get_meta("layer","")=="hair"),"Bald crown preserved under %s, style %d"%[hat,style])
		var bare := o.duplicate()
		bare.merge({"hair":null,"hair_style":0},true)
		c.set_look(bare)
		t._check(not c.neck.get_children().any(func(n): return n.get_meta("layer","")=="hair"),"No hair added to a bald NPC with "+hat)
	for style in range(52,56):
		var sel := Cr.defaults()
		sel[10] = style
		t._check(not Cr.skipped(10,style) and Cr.look(Cr.clean(sel)).hair_style==style,"New cut survives creation and reload %d"%style)
		for hat in Ch.Peinados.PANOS:
			sel[0] = Cr.OPTIONS[0].values.find(hat)
			var wrapped := Cr.look(sel)
			wrapped.hair = 0xa39e92
			c.set_look(wrapped)
			var tucked = c.neck.get_children().filter(func(n): return n.get_meta("layer","")=="hair")
			t._check(tucked.size()==1 and tucked[0].mesh.get_aabb().size.z<1.04,"No loose locks through %s · %d"%[hat,style])
	for colour in [0xf2efe6,0x24212a]:
		var lace := Ch.Peinados._fabric(2,colour)
		t._check(lace.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED,"Opaque backing on printed lace %x"%colour)
	var bun := Cr.look(Cr.defaults())
	bun.merge({"hat":"panoleta","hair_style":1,"hair":0x6a4830,"canas":2},true)
	c.set_look(bun)
	var tucked := c.neck.get_children().filter(func(n): return n.get_meta("layer","")=="hair")
	t._check(tucked.size()==1 and tucked.front().material_override is ShaderMaterial,"Scarf tucks in the bun and keeps the grey streaks")
	bun.hat = ""
	c.set_look(bun)
	t._check(c.neck.get_children().any(func(n): return n.get_meta("layer","")=="hair" and n.position.z < -0.4),"Removing the scarf restores the bun")
	c.free()
	if not shots: return
	var models := []
	var cam := vp.get_camera_3d()
	var original_size := vp.size
	vp.size = Vector2i(2112,922)
	cam.size = 5.18
	for i in hats.size():
		var o := Cr.look(Cr.defaults())
		o.merge({"hat":hats[i],"hair_style":0,"hair":[0x362116,0xb5651d,0x542a13,0x463222,0xd9d9de,0xb6aea7,0x78493c,0x41241a][i],"hat_color":[0x303030,0x803353,0x155932,0xb18457,0x2c4a7a,0x855446,0xf2efe6,0x222222][i],"glasses":1 if i in [0,4] else 0},true)
		for j in 3:
			var actor := Ch.new()
			vp.add_child(actor)
			actor.setup(o.duplicate())
			for part in actor.inner.get_children():
				if part!=actor.neck: part.hide()
			actor.position = Vector3((i-3.5)*1.44,(1-j)*1.69-1.49,0)
			actor.rotation.y = [0.0,1.05,PI][j]
			models.append(actor)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	t._check(img.save_png(OUT+"gorros.png")==OK,"Hat and hair contact sheet")
	for actor in models: actor.free()
	vp.size = original_size
	cam.size = 10

func run(t,g,shots: bool) -> void:
	_list()
	var saved := Cr.defaults()
	saved[15] = Cr.manchega_index
	saved[34] = 6
	var worn := Cr.clean(saved)
	t._check(worn[34]==0 and Cr.look(worn).top==Ch.Confeccion.MANCHEGA and Cr.look(saved).bottom==0,"Old shirt outfits migrate to the jumpsuit without a skirt")
	worn[34] = 1
	Cr.match_bottom(worn,15)
	t._check(worn[34]==0 and worn[15]==Cr.manchega_index,"The jumpsuit replaces trousers")
	worn[34] = 2
	Cr.match_bottom(worn,34)
	t._check(worn[34]==2 and Cr.look(worn).top==Cr.PENA_TEE,"Choosing separate trousers removes the jumpsuit")
	t._check(_all_stock(),"Every store, weekly and market item is represented")
	t._check(coverage[33].size()==3 and coverage[15].size()==Cr.OPTIONS[15].values.size(),"Three masks and all tops")
	g.phase = "selfshot"
	var vp := _studio(g)
	_waists(t,vp)
	t._check(_crowns(vp),"Open hats keep hair on top and respect shaved and bald heads")
	var manifest := []
	if shots:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	await _hat_hair(t,vp,shots)
	if shots: await _hair_grid(t,vp)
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

# Comparar el recorte de los modelos de tienda con el que se ve en la calle.
func _hair_grid(t,vp: SubViewport) -> void:
	var cam := vp.get_camera_3d()
	var original_size := vp.size
	var original_zoom := cam.size
	vp.size = Vector2i(1680,1080)
	cam.size = 9.72
	var rows := [
		[[0,1,2,7,10,16,24,35,37,42],["lana","invierno","beret"]],
		[[13,14,15,16,18,19,20,21,22,23],["lana","beret","cap"]],
		[[24,25,26,27,28,29,30,31,35,39],["duende","beret","cap"]],
		[[36,37,38,39,40,41,42,43,44,45],["invierno","beret","copa"]],
		[[0,4,8,11,13,16,24,35,37,44],["copa","cinta","pescador"]],
		[[0,14,15,19,21,24,28,30,31,35],["beisbol_atras","parpusa","fedora"]],
		[[0,14,15,19,21,24,28,30,31,35],["straw","chef","visera"]],
		[[1,9,16,27,35,51,52,53,54,55],["panoleta","panoleta_lunares","panoleta_encaje"]]]
	for page in rows.size():
		var models := []
		for i in 10:
			for j in 6:
				var c := Ch.new()
				c.merge_ok = true
				vp.add_child(c)
				c.setup({"shirt":0x304568,"pants":0x305265,"shoes":0x554433,"skin":0xf6c9a0,"hat":rows[page][1][j/2],"hat_color":0x304568,"hair":0x452415,"hair_style":rows[page][0][i]})
				for part in c.inner.get_children():
					if part!=c.neck: part.hide()
				c.position = Vector3((i-4.5)*1.50,(2.5-j)*1.62-1.52,0)
				c.rotation.y = (0.55 if j%2==0 else 2.45) if page<5 else (0.0 if j%2==0 else PI)
				models.append(c)
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		t._check(vp.get_texture().get_image().save_png(OUT+"pelo_gorros_%d.png"%page)==OK,"Hair under hats on neighbours %d"%page)
		for c in models: c.free()
	vp.size = original_size
	cam.size = original_zoom
