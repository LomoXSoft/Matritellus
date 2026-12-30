extends "res://scripts/parcela.gd"
## Public payphone. Everything including the lettering travels with the body.
const SILVER := 0xc3cdd0
const EDGE := 0x74828a
const DARK := 0x263344
const BLUE := 0x1683cf
const WHITE := 0xf6fcff
var at: Vector2
var facing: Vector2
var kiosk: RigidBody3D
var serial := 0
var previous: String
var wall_mounted := false

func build(world,p: Vector2,out: Vector2,wall := false) -> void:
	wall_mounted = wall
	W = world
	name = "CabinaTelefono"
	at = p
	facing = out.normalized()
	world.add_child(self)
	position = MapData.at(p,0.07)
	rotation.y = atan2(facing.x,facing.y)
	kiosk = RigidBody3D.new()
	kiosk.name = "Cabina"
	kiosk.freeze = true
	kiosk.mass = 31 if wall else 145
	if wall:
		# Use the finished floor under the arches. Keep the centre of mass
		# inside the case, so a detached unit lands on the tiles.
		position.y = W.plaza.level+0.04+1.41
	add_child(kiosk)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.956,1.405,0.65) if wall else Vector3(1.34,2.77,1.31)
	collider.shape = shape
	collider.position.y = 0.0 if wall else 1.385
	kiosk.add_child(collider)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.39,0.78,0.87,0.19)
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.roughness = 0.21
	_mats["pane"] = glass
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Parts.col(BLUE)
	glow.emission_enabled = true
	glow.emission = Parts.col(BLUE)
	glow.emission_energy_multiplier = 0.54
	_mats["band"] = glow
	if wall:
		_wall_case()
	else:
		_kiosk_case()
	_phone()
	home()
	_commit_merged(kiosk)

func _wall_case() -> void:
	# Two short glass cheeks, the lime canopy and the deep blue coin shelf.
	# Bring the same handset and dial out from the back of the street booth.
	cbox(Vector3(0,0,-0.28),Vector3(0.942,1.348,0.092),0x215273)
	cbox(Vector3(0,0.616,0),Vector3(1.018,0.193,0.727),0xa4b538)
	cbox(Vector3(0,0.716,0),Vector3(1.034,0.029,0.74),0x6a8026)
	cbox(Vector3(0,0.505,0.128),Vector3(0.81,0.027,0.31),WHITE)
	cbox(Vector3(0,0.622,0.37),Vector3(0.762,0.153,0.017),"band")
	_label("Teléfono",Vector3(0,0.623,0.387),0.00177)
	cbox(Vector3(0,-0.668,0),Vector3(0.987,0.102,0.719),0x1e3960)
	for s: int in [-1,1]:
		cbox(Vector3(s*0.453,-0.054,0.027),Vector3(0.023,1.139,0.61),"pane")
		cbox(Vector3(s*0.453,-0.054,0.327),Vector3(0.033,1.139,0.026),EDGE)
		cbox(Vector3(s*0.453,0.405,0.027),Vector3(0.029,0.192,0.599),0x2384a8)
	_xf = Transform3D(Basis(),Vector3(0,-1.384,0.229))

func _kiosk_case() -> void:
	cbox(Vector3(0,0.052,0),Vector3(1.39,0.104,1.36),EDGE)
	cbox(Vector3(0,0.111,0),Vector3(1.24,0.025,1.22),0x445159)
	cbox(Vector3(0,2.528,0),Vector3(1.352,0.444,1.352),SILVER)
	cbox(Vector3(0,2.777,0),Vector3(1.39,0.055,1.39),EDGE)
	for s: int in [-1,1]:
		for t: int in [-1,1]:
			cbox(Vector3(s*0.616,1.2,t*0.616),Vector3(0.109,2.24,0.109),SILVER)
	for i in 4:
		_xf = Transform3D(Basis(Vector3.UP,i*PI/2),Vector3.ZERO)
		cbox(Vector3(0,2.546,0.679),Vector3(1.192,0.318,0.018),EDGE)
		cbox(Vector3(0,2.546,0.696),Vector3(1.155,0.285,0.023),"band")
		_label("Teléfono",Vector3(0.052,2.552,0.712),0.00242)
		for point: Vector2 in [Vector2(-1,1),Vector2(0,1),Vector2(1,1),Vector2(0,0),Vector2(0,-1)]:
			slab(oval(-0.435+point.x*0.046,2.546+point.y*0.049,0.018,0.018,8),0.713,0,WHITE)
		if i!=0:
			_panel(1.13)
	home()
	# Two slightly folded leaves reveal the old coin telephone.
	for s: int in [-1,1]:
		_xf = Transform3D(Basis(Vector3.UP,-s*0.39),Vector3(0.333*s,0,0.502))
		_panel(0.502)
		cbox(Vector3(-0.184*s,1.31,0.093),Vector3(0.022,0.383,0.036),DARK)
	home()
	cbox(Vector3(0,1.193,-0.489),Vector3(0.826,2.124,0.164),BLUE)

func _label(words: String,p: Vector3,pixel: float) -> void:
	var l := _sign(words,p,68,WHITE,pixel)
	l.shaded = false
	l.visibility_range_end = 48
	l.reparent(kiosk,false)

func _panel(width: float) -> void:
	var depth := 0.612 if width>1 else 0.0
	for s: int in [-1,1]:
		cbox(Vector3((width/2-0.022)*s,1.216,depth),Vector3(0.044,2.18,0.061),SILVER)
	for y in [0.173,0.977,2.25]:
		cbox(Vector3(0,y,depth),Vector3(width-0.088,0.143 if y<1.1 else 0.085,0.058),SILVER)
	var l := width*0.5-0.04
	quad(Vector3(-l,0.24,depth),Vector3(l,0.24,depth),Vector3(l,2.24,depth),Vector3(-l,2.24,depth),"pane",Vector3.BACK)

func _phone() -> void:
	cbox(Vector3(0,1.36,-0.331),Vector3(0.723,1.163,0.176),EDGE)
	cbox(Vector3(0.021,1.382,-0.229),Vector3(0.642,0.955,0.046),SILVER)
	cbox(Vector3(0.07,1.602,-0.201),Vector3(0.387,0.119,0.04),DARK)
	cbox(Vector3(0.07,1.602,-0.178),Vector3(0.353,0.08,0.011),0x85cd84)
	cbox(Vector3(0.088,1.75,-0.196),Vector3(0.161,0.023,0.028),DARK)
	cbox(Vector3(0.062,1.344,-0.184),Vector3(0.271,0.313,0.058),DARK)
	for i in 12:
		cbox(Vector3(-0.016+(i%3)*0.079,1.448-(i/3)*0.069,-0.145),Vector3(0.064,0.051,0.037),0x56b6b8 if i>=9 else SILVER)
	cbox(Vector3(0.082,1.051,-0.178),Vector3(0.207,0.089,0.072),DARK)
	cbox(Vector3(0,0.766,-0.241),Vector3(0.83,0.061,0.446),EDGE)
	for s: int in [-1,1]:
		cbox(Vector3(-0.236,1.506+s*0.179,-0.123),Vector3(0.108,0.108,0.142),DARK)
	bar(Vector3(-0.236,1.31,-0.048),Vector3(-0.236,1.701,-0.048),0.074,0.072,DARK)
	var last := Vector3(-0.236,1.31,-0.083)
	for i in range(1,15):
		var q := Vector3(-0.236-i*0.013,1.31-0.44*sin(i*PI/14)-0.011*i,-0.084)
		bar(last,q,0.022,0.022,0x293440)
		last = q
	bar(last,Vector3(-0.334,1.156,-0.226),0.022,0.022,0x293440)
	cbox(Vector3(-0.329,1.156,-0.207),Vector3(0.056,0.066,0.061),DARK)

func near(g) -> bool:
	if at.distance_squared_to(g.player.p)>=3.65:
		return false
	if not kiosk.freeze or not kiosk.visible or g.indoors or g.in_car!=null or not g.sitting.is_empty():
		return false
	var delta: Vector2 = g.player.p-at
	if wall_mounted and absf(delta.cross(facing))>0.94:
		return false
	return delta.dot(facing)>0.26 and g.phase in ["play","free"] and g.phone_call==null and g.dlg==null and g._ask==null and not g.in_cutscene() and not g.player.is_knocked() and g.comida.faint==null and not g.recadera.riding

func use(g) -> void:
	previous = g.phase
	serial += 1
	var rows: Array = g.outgoing_calls(true)
	if g.named.has("paca") and not rows.any(func(r): return r.caller=="paca"):
		rows.append({"text":Loc.t("cab_home"),"do":_home_call.bind(g)})
	var opts := []
	for row in rows:
		opts.append([row.text,_pick.bind(g,serial,row["do"])])
	opts.append([Loc.t("cab_end"),_pick.bind(g,serial,Callable())])
	g.ask(null,Loc.t("cab_title"),Loc.t("cab_dial"),opts)

func _pick(g,id: int,dial: Callable) -> void:
	if serial!=id:
		return
	serial += 1
	g.phase = previous
	if not dial.is_valid() or not near(g):
		return
	dial.call()
	if g.phone_call!=null:
		g.player.phone = false

func _home_call(g) -> void:
	g.phone_call = {"npc":"paca","plain":true,"say":Loc.t("cab_paca").pick_random()}
	g._answer_call()
