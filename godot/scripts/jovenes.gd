extends RefCounted
## Two sets of street clothes. No new player items or catalogue IDs.
const P = preload("res://scripts/parts.gd")
const INK := 0x202335
const IVORY := 0xfff5dc
const SILVER := 0xc3cdd5
const MODELS := [
	{"age_years":16,"hair_style":21,"shirt":0xaaa9ae,"top":12,"bottom":8,"shoes":0xe9e5d9,"item":"phone","case":0xb79389},
	{"age_years":17,"hair_style":39,"hair":0x513124,"eyes":2,"shirt":0x335942,"top":45,"bottom":1,"shoes":0xf5ebd7,"item":"phone","case":0x30574f},
	{"age_years":15,"hair_style":28,"eyes":2,"shirt":0xba8cd7,"top":16,"bottom":3,"shoes":0xffedda,"item":"notes"},
	{"age_years":15,"hair_style":43,"shirt":0x243450,"top":45,"bottom":4,"shoes":0x9097a5,"skin":0x995d40,"hair":0x281e21},
	{"age_years":21,"hair_style":39,"youth_crop":true,"hair":0x302223,"brows":1,"shirt":0x343338,"top":58,"bottom":3,"shoes":0x24222a,"item":"phone","case":0x373746},
	{"age_years":20,"hair_style":13,"shirt":0x7044a5,"top":45,"bottom":3,"shoes":0x2c2833,"shoe_type":1,"item":"phone","case":0x8c619c},
	{"age_years":22,"hair_style":14,"shirt":0x262633,"top":45,"bottom":4,"shoes":0x777780,"skin":0xc48855,"hat":"beisbol_atras","hat_color":0x24232e,"item":"phone","case":0x243345},
	{"age_years":19,"hair_style":24,"shirt":0x353544,"top":12,"bottom":1,"shoes":0xe2e1d3,"hat":"gorro_joven","hat_color":0x272533,"eyes":2,"item":"roster"}]
const GIRLS := [0,2,5,7]
const ALTERNATE := [0x92a6bd,0x743c32,0xc67476,0x29443f,0x293950,0x315e84,0x493445,0x503745]

static func outfit(slot: int,cycle: int) -> Dictionary:
	# Slots 3 and 10 have a man's voice and name, 6 and 17 a woman's (game.gd NEIGHBOUR_MIX): both sets
	# must agree (a tester, 23 Dec 2026: plainly a girl, and called Iván).
	var index: int = ({3:1,6:0,10:3,17:2} if cycle%2==0 else {3:4,6:5,10:6,17:7})[slot]
	var o := model(index)
	if cycle>=2:
		o.shirt = ALTERNATE[index] if cycle<4 else [0xb89176,0x33605b,0x6a556f,0x303443][index%4]
		o.hair = [0x2f2220,0x865237,0xb68750,0x291e1a].pick_random()
		o.skin = [0xffd0ad,0xd78f62,0x9a6249,0xf2ae7b].pick_random()
		if index<4:
			o.age_years = randi_range(13,17)
		else:
			o.age_years = randi_range(18,25)
		o.scale = randf_range(0.85,0.91) if o.age_years<18 else randf_range(0.91,0.98)
		if index in [0,1,4,5,6]:
			o.item = ["","phone","roster"].pick_random()
	o.eyes = expression(o.age_years,randf())
	return o

static func expression(years: int,roll: float) -> int:
	# Pick once at spawn, not every time the look is rebuilt.
	return 2 if roll<(0.65 if years<18 else 0.35) else 0

static func model(index: int) -> Dictionary:
	var o: Dictionary = MODELS[index].duplicate()
	o.youth_style = index
	o.merge({"hair":0x543329,"skin":0xf4b995,"eye_color":0x53392b,"eyes":0,"brows":0,
		"scale":0.89 if index<4 else 0.94,"build":0.96,"shoe_type":5,"item":""})
	if index in GIRLS:
		o.lashes = 1
	return o

static func _part(root: Node3D,kind: String,colour: int,pos: Vector3,dims: Vector3) -> MeshInstance3D:
	var mesh := P.part(kind,colour,pos,dims)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mesh)
	return mesh

static func _box(root: Node3D,c: int,at: Vector3,dims: Vector3) -> MeshInstance3D:
	return _part(root,"box",c,at,dims)

static func _wire(root: Node3D,c: int,points: Array,r: float) -> void:
	for i in points.size()-1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i+1]
		var m := _part(root,"cyl",c,(a+b)*0.5,Vector3(r,a.distance_to(b)+0.006,r))
		m.quaternion = Quaternion(Vector3.UP,a.direction_to(b))

static func _pack(c,colour: int) -> void:
	var root: Node3D = c.inner
	var trim: int = c._mix(colour,INK,0.48)
	var at := Vector3(0,0.605,-0.442)
	_part(root,"ball",colour,at+Vector3.UP*0.144,Vector3(0.318,0.204,0.185))
	_box(root,colour,at,Vector3(0.58,0.48,0.319))
	_box(root,trim,at+Vector3(0,-0.065,-0.176),Vector3(0.48,0.235,0.084))
	_box(root,IVORY,at+Vector3(0,0.011,-0.222),Vector3(0.431,0.018,0.012))
	_box(root,0xe2a648,at+Vector3(-0.15,-0.018,-0.228),Vector3(0.034,0.06,0.012))
	for s in [-1,1]:
		var a: float = s*0.88
		c._strip(trim,a,0.54,0.964,0.068,0.065)
		c._strip(colour,a,0.57,0.953,0.044,0.077)
		_wire(root,trim,[Vector3(s*0.242,0.89,-0.39),Vector3(s*0.31,0.965,-0.09),Vector3(s*0.298,0.93,0.24)],0.036)

static func _bandolera(c,light: bool) -> void:
	var col := 0xf1d9a8 if light else 0x191922
	var points := []
	for i in 12:
		var y := 0.975-i*0.045
		var a := 0.97-0.16*i
		var radius: float = c._r(y)+0.094
		points.append(Vector3(sin(a)*radius,y,cos(a)*radius))
	_wire(c.inner,col,points,0.027)
	var at := Vector3(-0.295,0.493,0.398)
	var bag := _box(c.inner,col,at,Vector3(0.33,0.225,0.115))
	bag.rotation = Vector3(-0.15,-0.61,-0.15)
	_box(c.inner,0xb98c4e if light else SILVER,at+Vector3(-0.042,0.044,0.052),Vector3(0.27,0.017,0.012)).rotation = bag.rotation

static func _audio(c,wired: bool) -> void:
	for side in [-1,1]:
		var x: float = side
		if wired:
			_part(c.neck,"ball",IVORY,Vector3(x*0.492,1.31,0.081),Vector3(0.033,0.036,0.033))
			_part(c.neck,"cyl",IVORY,Vector3(x*0.503,1.27,0.091),Vector3(0.014,0.082,0.014))
			_wire(c.inner,IVORY,[Vector3(x*0.503,1.235,0.091),Vector3(x*0.474,1.055,0.2),
				Vector3(x*0.304,0.844,0.326),Vector3(0.024,0.641,0.46)],0.009)
		else:
			var cup := Vector3(x*0.302,0.913,0.257)
			_part(c.inner,"ball",INK,cup,Vector3(0.102,0.125,0.106))
			_part(c.inner,"ball",0x9ac462,cup+Vector3(0,0,0.068),Vector3(0.065,0.081,0.045))
			_part(c.inner,"ball",0x332a48,cup+Vector3(0,0,0.09),Vector3(0.054,0.068,0.034))
	if wired:
		_wire(c.inner,IVORY,[Vector3(0.024,0.641,0.46),Vector3(-0.015,0.385,0.535),Vector3(0.169,0.32,0.459),Vector3(0.18,0.346,0.361)],0.009)
	else:
		_part(c.inner,"ring_thin",INK,Vector3(0,0.905,0),Vector3(0.406,0.39,0.395))

static func _phone(root: Node3D,col: int) -> void:
	_box(root,col,Vector3.ZERO,Vector3(0.204,0.355,0.044))
	_box(root,0x171626,Vector3(0,0,-0.022),Vector3(0.193,0.339,0.009))
	_box(root,0x76b8ce,Vector3(0,0,-0.028),Vector3(0.174,0.311,0.005))
	_box(root,INK,Vector3(0,0.145,-0.034),Vector3(0.064,0.02,0.006))
	for i in 3:
		_box(root,IVORY if i!=1 else 0x316c94,Vector3(-0.014 if i!=1 else 0.014,0.073-i*0.063,-0.033),Vector3(0.119,0.043,0.007))
	_box(root,0xe6e1d5,Vector3(0,-0.14,-0.033),Vector3(0.082,0.009,0.006))
	_box(root,INK,Vector3(-0.036,0.111,0.029),Vector3(0.103,0.104,0.022))
	var floral := col in [0xb79389,0x8c619c]
	var lenses := [Vector2(-0.056,0.132),Vector2(-0.056,0.09),Vector2(-0.015,0.111)]
	if floral:
		lenses = [Vector2(-0.056,0.132),Vector2(-0.015,0.09)]
	for v in lenses:
		for j in 2:
			var r := 0.02 if not j else 0.015
			_part(root,"cyl",SILVER if not j else 0x101223,Vector3(v.x,v.y,0.044+j*0.006),Vector3(r,0.009,r)).rotation.x = PI/2
	_part(root,"ball",IVORY,Vector3(0.04,0.131,0.026),Vector3.ONE*0.012)
	_box(root,SILVER,Vector3(0.102,0.039,0),Vector3(0.012,0.073,0.017))
	if floral:
		for j in 6:
			var a := j*TAU/6
			_part(root,"ball",IVORY,Vector3(sin(a)*0.036,-0.023+cos(a)*0.036,0.023),Vector3(0.018,0.018,0.005))
		_part(root,"ball",0xffbc43,Vector3(0,-0.023,0.023),Vector3(0.024,0.024,0.009))
	else:
		_part(root,"ring_thin",IVORY,Vector3(0,-0.019,0.023),Vector3.ONE*0.049).rotation.x = PI/2

static var label_mesh: ArrayMesh
static var label_material: StandardMaterial3D

static func _can(root: Node3D) -> void:
	_part(root,"cyl",0x13181a,Vector3.ZERO,Vector3(0.103,0.324,0.103))
	for s in [-1,1]:
		_part(root,"cyl",0x303636,Vector3(0,s*0.163,0),Vector3(0.096,0.02,0.096))
		_part(root,"cyl",SILVER,Vector3(0,s*0.177,0),Vector3(0.089,0.012,0.089))
		_part(root,"ring_thin",IVORY,Vector3(0,s*0.182,0),Vector3(0.09,0.04,0.09))
	_part(root,"ball",INK,Vector3(0,0.184,0.035),Vector3(0.027,0.005,0.031))
	_part(root,"ring",IVORY,Vector3(0,0.191,-0.009),Vector3(0.025,0.02,0.041))
	# Project the printed can from the shop poster back onto a cylinder.
	if label_mesh==null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 12:
			for corner in [0,1,2,2,1,3]:
				var u := (i+int(corner)%2)/12.0
				var v := 1.0 if corner>1 else 0.0
				var a := (u-0.5)*2.65
				var normal := Vector3(sin(a),0,cos(a))
				st.set_normal(normal)
				st.set_uv(Vector2((102+127*u-46*v)/314.0,(110+29*u+192*v)/414.0))
				st.add_vertex(normal*0.105+Vector3.UP*(0.159-0.318*v))
		label_mesh = st.commit()
		label_material = StandardMaterial3D.new()
		label_material.albedo_texture = P.texture("res://assets/chinos/poster_roster.png")
		label_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var label := MeshInstance3D.new()
	label.mesh = label_mesh
	label.material_override = label_material
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(label)

static func _notes(root: Node3D) -> void:
	_box(root,0x366761,Vector3.ZERO,Vector3(0.31,0.38,0.066))
	_box(root,IVORY,Vector3(0.012,0,0),Vector3(0.297,0.367,0.051))
	_box(root,IVORY,Vector3(0,0.096,0.034),Vector3(0.176,0.068,0.007))
	for i in 7:
		_part(root,"ring_thin",INK,Vector3(-0.15,0.15-i*0.05,0),Vector3(0.034,0.061,0.049))

# Short textured crop over a fade. Follow the scalp with overlapping,
# tapered locks, using a fixed silhouette even when the colour changes.
static var _crop_mesh: ArrayMesh

static func _tuft(st: SurfaceTool,index: int,az: float,tip: float,sweep: float,w: float,high: float) -> void:
	var start := deg_to_rad(tip+44)
	var last := index*48
	for j in 6:
		var t := j/5.0
		var b := az+sweep*(t-0.64)+0.085*sin(t*PI)
		var e := lerpf(start,deg_to_rad(tip),t)
		var normal := Vector3(sin(b)*cos(e),sin(e),cos(b)*cos(e))
		var tangent := Vector3(cos(b),0,-sin(b))
		var fullness: float = [0.54,0.96,1.0,0.89,0.56,0.025][j]
		var centre := Vector3(0,1.38,0)+normal*(0.512+high*sin(PI*t)+0.032*t)
		for k in 8:
			var a := TAU*k/8
			var edge := normal*cos(a)+tangent*sin(a)
			st.set_normal((edge+normal*0.24).normalized())
			st.add_vertex(centre+fullness*(normal*0.056*cos(a)+tangent*w*sin(a)))
			if j>0:
				var p := last+(j-1)*8+k
				var q := last+(j-1)*8+(k+1)%8
				for v in [p,q,p+8,q,q+8,p+8]:
					st.add_index(v)

static func crop(c,colour: int) -> void:
	c._degradado(colour)
	if _crop_mesh==null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		# A broken fringe across the forehead and shorter locks at the temples.
		var index := 0
		for spec in [[-0.91,22,-0.36],[-0.66,26,-0.45],[-0.41,23,-0.59],[-0.11,22,-0.49],
				[0.17,24,-0.42],[0.44,24,-0.51],[0.71,28,-0.25],[0.92,24,0.08]]:
			_tuft(st,index,spec[0],spec[1],spec[2],0.116,0.058+0.013*cos(6*spec[0]))
			index += 1
		for j in 13:
			_tuft(st,index+j,1.2+0.325*j,19+3*cos(j*2.7),0.17,0.125,0.035)
		for j in 10:
			_tuft(st,index+13+j,j*TAU/10,51+4*sin(3.1*j),-0.51,0.133,0.044)
		_crop_mesh = st.commit()
	_part(c.neck,"ball",colour,Vector3(0,1.695,0),Vector3(0.422,0.27,0.424))
	var mi := MeshInstance3D.new()
	mi.mesh = _crop_mesh
	mi.material_override = P.mat(colour)
	c.neck.add_child(mi)

static func _earrings(c) -> void:
	for s in [-1,1]:
		var hoop := _part(c.neck,"ring_thin",SILVER,Vector3(s*0.49,1.238,0.058),Vector3(0.038,0.065,0.041))
		hoop.rotation = Vector3(0,s*0.53,PI/2)

static func _chain(c) -> void:
	var chain := []
	for j in 19:
		var a := (j-9)*0.111
		var y: float = 0.769+0.205*pow(absf(a),1.6)
		var radius: float = c._r(y)+0.068
		chain.append(Vector3(sin(a)*radius,y,cos(a)*radius))
	_wire(c.inner,SILVER,chain,0.008)
	_box(c.inner,SILVER,chain[9]+Vector3(0,-0.038,0.014),Vector3(0.04,0.078,0.014)).rotation.z = 0.15

# Open-face helmets. Keep the rider's face and outfit, tuck in hair
# and remove headwear/earphones that would stick through the shell.
static func _helmet(c,paint: int,trim: int,light: bool) -> void:
	var shell := Node3D.new()
	c.neck.add_child(shell)
	shell.position.y = 1.54
	_part(shell,"ball",INK,Vector3.ZERO,Vector3(0.555,0.077,0.57))
	_part(shell,"dome",paint,Vector3.ZERO,Vector3(0.57,0.45,0.592))
	_part(shell,"ball",trim,Vector3(0,0.033,0.47),Vector3(0.465,0.033,0.19))
	_part(shell,"dome",trim,Vector3.ZERO,Vector3(0.073,0.458,0.6))
	_part(shell,"ball",paint,Vector3(0,-0.099,-0.35),Vector3(0.45,0.24,0.244))
	for s in [-1,1]:
		if light:
			for j in 3:
				_part(shell,"ball",INK,Vector3(s*(0.206+j*0.095),0.413-j*0.048,0),Vector3(0.032,0.026,0.134))
			_wire(shell,INK,[Vector3(0.512*s,0,0.1),Vector3(0.481*s,-0.369,0.08),Vector3(0.19*s,-0.58,0.12)],0.019)
		else:
			_part(shell,"ball",paint,Vector3(0.47*s,-0.143,-0.071),Vector3(0.105,0.25,0.25))
			_part(shell,"ball",INK,Vector3(0.562*s,-0.114,-0.037),Vector3(0.02,0.092,0.092))
			_part(shell,"ball",trim,Vector3(0.58*s,-0.114,-0.037),Vector3(0.012,0.064,0.064))

static func dress(c,o: Dictionary) -> Node3D:
	var i: int = o.youth_style
	var helmet: Array = o.get("rider_helmet",[])
	if not helmet.is_empty():
		_helmet(c,helmet[0],helmet[1],helmet[2])
	elif i in [0,2,5]:
		_earrings(c)
	if i==5 and helmet.is_empty():
		for side in [-1,1]:
			var at := Vector3(side*0.337,1.805,-0.106)
			_part(c.neck,"ball",o.hair,at,Vector3(0.183,0.171,0.179))
			for j in 3:
				var loop := _part(c.neck,"ring",c._mix(o.hair,0xa47250,0.13),at,Vector3(0.189,0.144,0.179))
				loop.rotation = Vector3(0.23*j,0,side*(0.52*j-0.64))
	if i==7 and helmet.is_empty():
		_part(c.neck,"dome",o.hat_color,Vector3(0,1.61,-0.034),Vector3(0.541,0.463,0.542))
		_part(c.neck,"cyl",0x21202c,Vector3(0,1.676,-0.023),Vector3(0.551,0.146,0.55))
		_box(c.neck,IVORY,Vector3(0.091,1.671,0.521),Vector3(0.122,0.071,0.012)).rotation.y = 0.166
		_box(c.neck,INK,Vector3(0.091,1.671,0.53),Vector3(0.078,0.023,0.012)).rotation.y = 0.166
	if i in [0,7]:
		var ink := 0xe9e5e2 if i==0 else 0x8c8a9b
		var path := []
		for v in [Vector2(-0.175,0.68),Vector2(-0.081,0.68),Vector2(-0.04,0.735),Vector2(0,0.621),Vector2(0.044,0.709),Vector2(0.081,0.68),Vector2(0.175,0.68)]:
			var r: float = c._r(v.y)+0.061
			path.append(Vector3(v.x,v.y,sqrt(r*r-v.x*v.x)))
		_wire(c.inner,ink,path,0.012)
	if i in [0,3,5]:
		_pack(c,[0xc5ac90,0x22334b,0x312c3b][[0,3,5].find(i)])
	if i in [2,4,6,7]:
		_bandolera(c,i in [2,7])
	if i==5 or (i==1 and helmet.is_empty()):
		_audio(c,i==1)
	if i in [3,5,6]:
		var trim := 0xbada60 if i==5 else 0xe7eaf0
		for side in [-1,1]:
			for j in 2:
				c._strip(trim,side*(1.12+j*0.155),0.52,0.98,0.027,0.054)
		if i!=6:
			c._band(trim,0.742,0.086,0.051)
	if i==6:
		_chain(c)
	if o.get("racing","")=="rula":
		# Two chequered panels by the zipper and a gold zip pull.
		for s in [-1,1]:
			for row in 2:
				for col in 4:
					c._strip(IVORY if (row+col)%2==0 else INK,s*(0.154+col*0.16),0.687+row*0.062,0.75+row*0.062,0.066,0.065)
		_box(c.inner,0xffc241,Vector3(0,0.85,c._r(0.85)+0.085),Vector3(0.045,0.098,0.029))
	elif o.get("racing","")=="chispas":
		for s in [-1,1]:
			for j in 3:
				c._strip(0xe4fd57,s*(0.24+0.21*j),0.72-j*0.038,0.806-j*0.038,0.092,0.057)
	var item: String = o.item
	if item=="" or o.has("mote_se_ve"):
		return null
	var root := Node3D.new()
	root.name = item
	match item:
		"phone": _phone(root,o.case)
		"roster": _can(root)
		"notes": _notes(root)
	P.merge_under(root)
	c._hr.add_child(root)
	root.scale = Vector3.ONE/0.12
	root.position = Vector3(-0.034,0.109,0.093)/0.12
	root.rotation = Vector3(0.31,0.44,-0.12) if item=="phone" else Vector3(0,0.13,-0.063)
	c._hr.position = grip(item,0)
	return root

static func grip(item: String,bob: float) -> Vector3:
	if item=="notes":
		return Vector3(0.438,0.48+bob,0.301)
	if item=="roster":
		return Vector3(0.47,0.596+bob,0.337)
	return Vector3(0.359,0.652+bob,0.411)
