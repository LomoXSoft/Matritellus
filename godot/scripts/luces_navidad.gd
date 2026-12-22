extends Node3D
## Alumbrado desmontable. Coordenadas de la plaza en el marco del Ayuntamiento.
const TREE := Vector3(-8.1,0.06,8.6)
const PORTAL := Vector3(15.6,0.45,49.75)
const WARM := Color("ffe6ac")
const AMBER := Color("ffaf55")
const BLUE := Color("77dfff")
const WIRE := Color("393e42")
const PALETTE := [Color("ff507b"),Color("67cfff"),Color("ffbc39"),Color("7dffb8"),Color("ca87ff")]
var bundles: Array[MeshInstance3D] = []
var spans: Array[Vector2] = []
var solid := StandardMaterial3D.new()
var bulbs := StandardMaterial3D.new()
var pin_lights: StandardMaterial3D
var glow := ShaderMaterial.new()
var batches: Array[SurfaceTool] = []
var night := -1.0
var magdalena := preload("res://scripts/belen_magdalena.gd").new()
var real := preload("res://scripts/luces_real.gd").new()

func build(plaza) -> void:
	solid.vertex_color_use_as_albedo = true
	solid.cull_mode = BaseMaterial3D.CULL_DISABLED
	bulbs.vertex_color_use_as_albedo = true
	bulbs.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulbs.cull_mode = BaseMaterial3D.CULL_DISABLED
	pin_lights = bulbs.duplicate()
	glow.shader = Shader.new()
	glow.shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform float strength;
void fragment(){
	float k = max(0., 1.-abs(UV.x));
	ALBEDO = COLOR.rgb;
	ALPHA = strength * k*k;
}"""
	var tree := _group(plaza,TREE)
	_batch(pin_lights)
	_tree()
	_finish(tree,180)
	_mailbox(plaza)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = 3.04
	shape.shape.height = 2
	shape.position.y = 1
	tree.add_child(body)
	body.add_child(shape)
	var crib := _group(plaza,PORTAL,PI/2)
	_crib()
	_finish(crib,105)
	_plaza(plaza)
	_street()
	add_child(real)
	real.build(plaza.W)
	add_child(magdalena)
	magdalena.build(self)

func illuminate(amount: float) -> void:
	var k := smoothstep(0.06,0.76,amount)
	if absf(k-night)<0.008 and k!=0 and k!=1: return
	if k==night: return
	night = k
	real.illuminate(k)
	bulbs.albedo_color = Color.WHITE * lerpf(0.59,1.46,k)
	pin_lights.albedo_color = Color("283531").lerp(Color(1.7,1.52,1.17),k)
	glow.set_shader_parameter("strength",0.47*k)
	for b in bundles: b.visible = k>0.01

func _group(plaza,p: Vector3,angle := 0.0) -> Node3D:
	var g := Node3D.new()
	add_child(g)
	g.global_transform = plaza.global_transform*Transform3D(Basis(Vector3.UP,angle),p)
	_begin()
	return g

func _begin() -> void:
	batches.clear()
	for mat in [solid,bulbs,glow]: _batch(mat)

func _batch(mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	batches.append(st)

func _finish(g: Node3D,limit: float) -> void:
	for i in batches.size():
		var b := MeshInstance3D.new()
		b.mesh = batches[i].commit()
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		b.visibility_range_end = limit
		b.visibility_range_end_margin = 6
		g.add_child(b)
		if i==2: bundles.append(b)
	batches.clear()

func _face(i: int,a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: Color) -> void:
	var st := batches[i]
	st.set_color(col)
	st.set_normal((b-a).cross(c-a).normalized())
	st.set_uv(Vector2(-1,0))
	st.add_vertex(a)
	st.add_vertex(b)
	st.set_uv(Vector2(1,0))
	st.add_vertex(c)
	st.set_uv(Vector2(-1,0))
	st.add_vertex(a)
	st.set_uv(Vector2(1,0))
	st.add_vertex(c)
	st.add_vertex(d)

func _strip(i: int,a: Vector3,b: Vector3,side: Vector3,c: Color) -> void:
	_face(i,a-side,b-side,b+side,a+side,c)

func _line(a: Vector3,b: Vector3,r: float,c: Color,lit := true) -> void:
	var u := a.direction_to(b)
	var v := Vector3(-u.y,u.x,0)
	if v.length_squared()<0.01: v = Vector3.UP
	v = v.normalized()*r
	var i := 1 if lit else 0
	_strip(i,a-u*r,b+u*r,v,c)
	_strip(i,a-u*r,b+u*r,u.cross(v),c)
	if lit: _strip(2,a-u*r,b+u*r,v*6,c)

func _star(p: Vector3,r: float,col: Color,thick: float) -> void:
	var prev := p+Vector3.UP*r
	for i in range(1,11):
		var cur := p+Vector3.UP.rotated(Vector3.BACK,PI*i/5)*r*(0.46 if i%2 else 1.0)
		_line(prev,cur,thick,col)
		prev = cur

func _tree() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1221
	# Las faldas irregulares se solapan para que de día se vea el ramaje.
	for j in 35:
		var h := 0.6+j*0.295
		var r := 2.64-j*0.074
		for i in 64:
			var u := Vector3.BACK.rotated(Vector3.UP,TAU*i/64)
			var v := u.rotated(Vector3.UP,TAU/64)
			var a := u*(r+rng.randf_range(-0.02,0.09))+Vector3.UP*(h-rng.randf()*0.16)
			var b := v*(r+0.03)+Vector3.UP*h
			var c := Vector3.UP*(h+0.58)
			var green := Color("194634").lerp(Color("407044"),rng.randf()*0.75)
			_face(0,a,b,c+v*(r-0.18),c+u*(r-0.18),green)
			_face(0,a,b,Vector3.UP*h+v*r*0.79,Vector3.UP*h+u*r*0.79,Color("153426"))
	# Líneas verticales de microbombillas y tubos largos blancos.
	for i in 88:
		var u := Vector3.BACK.rotated(Vector3.UP,TAU*i/88)
		var across := u.cross(Vector3.UP)
		for j in 62:
			var t := (j+rng.randf()*0.68)/62.0
			if t>0.75 and i%2: continue
			var p := u*(2.76-2.62*t)+Vector3.UP*(0.64+10.16*t)+across*rng.randf_range(-0.045,0.045)
			var c := WARM.lerp(Color.WHITE,rng.randf()*0.87)
			var s := rng.randf_range(0.019,0.038)
			_strip(3,p-Vector3.UP*s,p+Vector3.UP*s,across*s,c)
			_strip(2,p-Vector3.UP*0.085,p+Vector3.UP*0.085,across*0.135,Color("ffb04e"))
		if i%4==0:
			for j in 3:
				var t := (j+rng.randf_range(0.1,0.98))/3.3
				var p := u*(2.791-2.62*t)+Vector3.UP*(0.64+10.16*t)
				_line(p,p+Vector3.UP*0.48-u*0.12,0.029,Color.WHITE)
	_line(Vector3.UP*10.54,Vector3.UP*11.35,0.05,AMBER)
	for i in 2:
		_star(Vector3.UP*11.35,0.69-i*0.14,WARM,0.052)
	for j in 8:
		var u := Vector3.BACK.rotated(Vector3.UP,TAU*j/8)
		var v := u.rotated(Vector3.UP,PI/4)
		var side := (v-u).normalized()
		for h in [0.23,0.76]:
			_line(u*3.13+Vector3.UP*h,v*3.13+Vector3.UP*h,0.043,Color("854c29"),false)
		for i in 13:
			var p := u.lerp(v,i/13.0)*3.16
			var w := side*(0.072 if i==0 else 0.048)
			var top := p+Vector3.UP*(1.12 if i==0 else 0.94)
			_strip(0,p,top,w,Color("c67a43"))
			_face(0,top-w,top+w,top+w*0.15+Vector3.UP*0.07,top-w*0.15+Vector3.UP*0.07,Color("d99654"))

const ICE := Color("489bff")


func _plaza(plaza) -> void:
	var hall := _group(plaza,Vector3.ZERO)
	var edge := Vector3(-31.7,8.29,0.5)
	_line(edge,edge+Vector3.RIGHT*63.4,0.036,AMBER)
	for i in 453:
		var p := edge+Vector3.RIGHT*i*0.14
		_line(p,p-Vector3.UP*(0.105 if i%3 else 0.145),0.041,Color("ffde74"))
	# Las dos palabras se apoyan en las vertientes del frontón, dejando el reloj libre.
	for side in [-1,1]:
		var a := Vector3(side*2.42,10.46,0.19)
		_line(a,a-Vector3.UP*0.37,0.012,WIRE,false)
		_word("Felices" if side<0 else "Fiestas",a,-side*0.385)
	_finish(hall,155)
	var trees := _group(plaza,Vector3.ZERO)
	var first := Vector3(2.8,0,26.8)
	var second := Vector3(15.3,0,24.7)
	for foot in [first,second,Vector3(13.6,0,41.4),Vector3(20.4,0,53.4)]:
		_wrap(foot,0.345,4.55)
		for j in 7:
			var a := Vector3(3.55,4.72,0).rotated(Vector3.UP,j*TAU/7)
			_line(foot+a,foot+a*0.82+Vector3.UP*2.6,0.014,WIRE,false)
			_swag(foot+a,foot+a.rotated(Vector3.UP,TAU/7),1.0+0.12*(j%3))
	_swag(first+Vector3(3.55,4.72,0),second+Vector3(3.55,4.72,0).rotated(Vector3.UP,3*TAU/7),1.32)
	for z in [23,30,37,44,51]:
		_wrap(Vector3(plaza._edge_u(z)-2.2,0,z),0.14,2.1)
	_wrap(Vector3(27.6,0,9),0.14,2.4)
	_finish(trees,95)

# Las tiras cruzan el paseo de las carpas y giran con él hacia la chocolatería.
# Dos cables tensores a cada lado, con los mástiles dentro de los puestos.
const PEARL := Color("eeeefe")
func market_canopy(market: Node3D) -> void:
	var g := _group(market,Vector3.ZERO)
	var left := Vector3(-25.85,4.54,20.49)
	var right := Vector3(-25.85,4.54,25.39)
	var corner := Vector3(-7.52,4.54,24.9)
	var end := Vector3(-3.04,4.54,19.94)
	for p in [left,right,corner,end,Vector3(-7.52,4.54,33.8),Vector3(1.95,4.54,35.28)]:
		_line(Vector3(p.x,0.5,p.z),p,0.036,WIRE,false)
	_line(left,end,0.014,WIRE,false)
	_line(right,corner,0.014,WIRE,false)
	_line(corner,end,0.014,WIRE,false)
	for i in 11:
		var a := left.lerp(end,(i+1)/11.0)
		var b := right.lerp(corner,(i+1)/11.0)
		_swag(a,b,0.54+0.07*(i%3),PEARL)
		if i%3==1: _swag(a,b,0.96,PEARL)
	var tree := Vector3(2.8,4.61,26.8)
	var last := Vector3(-7.52,4.54,33.8)
	var van := Vector3(1.95,4.54,35.28)
	_line(corner,last,0.014,WIRE,false)
	_line(end,tree,0.014,WIRE,false)
	_line(tree,van,0.014,WIRE,false)
	for i in range(1,8):
		var b := end.lerp(tree,i/3.0) if i<=3 else tree.lerp(van,(i-3)/4.0)
		_swag(corner.lerp(last,i/7.0),b,0.55+0.13*(i%3),PEARL)
	_finish(g,96)

func _bead(a: Vector3,b: Vector3,i: int,tint := ICE) -> void:
	_line(a,b,0.009,WIRE,false)
	_line(a,a-Vector3.UP*(0.10 if i%5==1 else 0.045),0.028,Color("b0ddff") if i%4==0 else tint)

func _wrap(base: Vector3,r: float,h: float) -> void:
	var steps := ceili(h*28)
	var p := base+Vector3(r,0.4,0)
	for i in range(1,steps+1):
		var q := base+Vector3(r*cos(i*0.48),lerpf(0.4,h,float(i)/steps),r*sin(i*0.48))
		_bead(p,q,i)
		p = q

func _swag(a: Vector3,b: Vector3,sag: float,tint := ICE) -> void:
	var p := a
	var count := ceili(a.distance_to(b)*7)
	for j in range(1,count+1):
		var t := float(j)/count
		var q := a.lerp(b,t)-Vector3.UP*4*t*(1-t)*sag
		_bead(p,q,j,tint)
		p = q

# Tubo azul muy claro, en letra ligada. El primer valor es el avance de la letra.
const SCRIPT := {
	"F":[8,[0,7,1,9,4,9,9,9.5],[5,9,2,1,0,0,0,1.4],[2,4.5,7,5]],
	"e":[6,[0,1,4,3.8,4,5,2,4.7,0.5,2,1,0.3,3,0,6,2]],
	"l":[4,[0,2,3,6,4,9,3,9.6,1,6,0,1,1,0,4,2]],
	"i":[4,[0,2,1.6,5,0.6,0.6,1.7,0,4,2],[2,7,2.2,7.4]],
	"c":[6,[0,2,2,4.7,4.4,5,4.2,4,3.7,5,1.5,4,0.5,1,2,0,6,2]],
	"s":[5,[0,2,3.8,5.4,2.7,4,3.7,1.5,2,0,0,0.3,5,1.6]],
	"t":[5,[0,2,2.8,8,0.8,0.8,2,0,5,2],[0,5.2,4.6,5.5]],
	"a":[6,[0,2,2,4.6,4,4.6,1.6,0.2,0,1,1,4,4.4,5,3.5,0.4,6,2]]
}

func _word(word: String,center: Vector3,angle: float) -> void:
	var length_u := 0.0
	for ch in word: length_u += SCRIPT[ch][0]
	var left := -length_u/2
	for ch in word:
		for stroke in SCRIPT[ch].slice(1):
			var pts := PackedVector3Array()
			for i in range(0,stroke.size(),2):
				var v := Vector3((left+stroke[i])*2.77/length_u,(stroke[i+1]-3)*0.065,0)
				pts.append(center+v.rotated(Vector3.BACK,angle))
			_trace(pts,Color("b8e4ff"),true,0.026)
		left += SCRIPT[ch][0]

# Siluetas de tubo, trazadas en el plano del portal. Diez unidades por metro.
func _path(coords: Array,col := WARM,smooth := true,r := 0.026) -> void:
	var pts := PackedVector3Array()
	for i in range(0,coords.size(),2):
		pts.append(Vector3(coords[i]*0.1,coords[i+1]*0.1,0))
	_trace(pts,col,smooth,r)

func _trace(pts: PackedVector3Array,col: Color,smooth: bool,r: float) -> void:
	var prev := pts[0]
	var steps := 4 if smooth else 1
	for i in pts.size()-1:
		for j in range(1,steps+1):
			var cur := pts[i].cubic_interpolate(pts[i+1],pts[maxi(0,i-1)],pts[mini(pts.size()-1,i+2)],float(j)/steps)
			_line(prev,cur,r,col)
			prev = cur

func _crib() -> void:
	# La mula y el buey, vueltos hacia el pesebre.
	_path([-40,1,-38,6,-35,8,-27,8,-23,10,-21,14,-21,11,-19,13,-19,10,-17.8,5.7,-19,5,-22,6,-24,4,-22,1,-40,1])
	_path([-35,1,-33,4,-35,7])
	_path([-27,8,-25,5,-24,4])
	_path([21,1,23,5,20,6,18,8,21,10,21,13,23,11,26,11,28,13,28,11,30,9,37,8,40,5,41,1,21,1])
	_path([21,6,25,6,30,9])
	_path([31,1,33,5,36,8])
	# San José, cayado y aureola.
	_path([-17,0,-16,12,-16,20,-13,28,-10,29,-8,27,-9,24,-10,23,-9,19,-9,11,-7,0,-17,0])
	_path([-15,18,-10,15,-6,16,-6,18,-10,17,-14,20])
	_path([-7,0,-5,25,-5,29,-3,30,-1,28,-2,25,-2,23])
	_path([-14,29,-15,31,-12,32,-8,31,-8,29],AMBER)
	# Virgen arrodillada.
	_path([7,0,8,3,12,6,11,11,10,14,11,17,10,20,13,22,16,21,17,17,17,13,15,10,16,6,19,1,18,0,7,0])
	_path([11,9,9,14,10,16,12,13,14,15])
	_path([10,20,10,23,13,24,16,23,17,21],AMBER)
	_path([-6,6,-4,7,-2,6,0,8,2,7,3,9,5,8,6,5],BLUE)
	_path([-7,5,7,5,5,1,-5,1,-7,5],Color.WHITE,false)
	for i in range(-4,5,2): _path([i-1,5,i+1,1],WARM,false,0.017)
	_star(Vector3(-0.74,4.14,0),0.89,AMBER,0.035)
	_path([-1,44,9,45,19,43,29,37,21,38,23,33,12,39,-1,40],AMBER,false)
	_path([-1,42,10,42,21,38],AMBER)
	for x in [-3.6,-0.75,1.3,3.8]:
		_line(Vector3(x,0,-0.07),Vector3(x,4.3 if x==-0.75 else 0.7,-0.07),0.019,WIRE,false)
	_line(Vector3(-1,4.15,-0.08),Vector3(2.8,3.7,-0.08),0.019,WIRE,false)

# Buzón real al pie del árbol. El aro de latón y la corona enmarcan la ranura.
const POST := Vector3(-10.64,0.06,11.56)
const BRASS := Color("ffc461")
const RED := Color("f32614")
const WINE := Color("831725")
var post: Node3D
var envelope: MeshInstance3D

func _band(bottom: float,top: float,r0: float,r1: float,c: Color) -> void:
	for i in 24:
		var a := Vector3.BACK.rotated(Vector3.UP,TAU*i/24)
		var b := a.rotated(Vector3.UP,TAU/24)
		_face(0,a*r0+Vector3.UP*bottom,b*r0+Vector3.UP*bottom,b*r1+Vector3.UP*top,a*r1+Vector3.UP*top,c)

func _mailbox(plaza) -> void:
	post = _group(plaza,POST,0.11)
	_band(-0.06,0.12,0.45,0.45,WINE)
	_band(0.12,0.2,0.45,0.37,RED)
	_band(0.2,0.24,0.38,0.38,BRASS)
	_band(0.24,1.52,0.365,0.365,RED)
	_band(1.47,1.54,0.387,0.387,BRASS)
	_band(1.54,1.61,0.39,0.445,WINE)
	_band(1.61,1.66,0.445,0.445,BRASS)
	_band(1.66,1.78,0.445,0.24,RED)
	_band(1.78,1.82,0.24,0.06,WINE)
	_band(1.82,1.9,0.066,0.085,BRASS)
	_band(1.9,1.96,0.085,0.001,BRASS)
	# Ribetes, placa del sobre y boca con visera.
	_strip(0,Vector3(-0.19,0.73,0.368),Vector3(0.19,0.73,0.368),Vector3.UP*0.255,BRASS)
	_strip(0,Vector3(-0.164,0.73,0.374),Vector3(0.164,0.73,0.374),Vector3.UP*0.227,Color("fff0bb"))
	for side in [-1,1]:
		_line(Vector3(0,0.675,0.38),Vector3(side*0.157,0.81,0.38),0.009,WINE,false)
		_star(Vector3(side*0.205,1.38,0.321),0.05,BRASS,0.009)
	_star(Vector3(0,0.68,0.395),0.048,AMBER,0.009)
	_strip(0,Vector3(-0.25,1.175,0.372),Vector3(0.25,1.175,0.372),Vector3.UP*0.104,BRASS)
	_strip(0,Vector3(-0.215,1.18,0.378),Vector3(0.215,1.18,0.378),Vector3.UP*0.052,Color("321621"))
	_line(Vector3(-0.26,1.285,0.4),Vector3(0.26,1.285,0.4),0.025,BRASS,false)
	var crown := PackedVector2Array([Vector2(-0.1,0),Vector2(-0.13,0.1),Vector2(-0.052,0.046),Vector2(0,0.125),Vector2(0.052,0.046),Vector2(0.13,0.1),Vector2(0.1,0),Vector2(-0.1,0)])
	for j in crown.size()-1:
		var a := crown[j]
		var b := crown[j+1]
		_line(Vector3(a.x,1.322+a.y,0.38),Vector3(b.x,1.322+b.y,0.38),0.012,BRASS,false)
	_finish(post,80)
	# El esmalte conserva su rojo a la sombra del árbol.
	var enamel := solid.duplicate() as StandardMaterial3D
	enamel.emission_enabled = true
	enamel.emission = Color("7a0601")
	enamel.emission_energy_multiplier = 0.24
	(post.get_child(0) as MeshInstance3D).material_override = enamel
	var base := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = 0.39
	shape.shape.height = 1.8
	shape.position.y = 0.9
	post.add_child(base)
	base.add_child(shape)
	envelope = MeshInstance3D.new()
	var paper := BoxMesh.new()
	paper.size = Vector3(0.33,0.018,0.22)
	envelope.mesh = paper
	envelope.hide()
	post.add_child(envelope)

func send_letter() -> void:
	envelope.position = Vector3(0,1.01,0.86)
	envelope.rotation.x = 0.5
	envelope.show()
	var tween := post.create_tween()
	tween.tween_property(envelope,"position",Vector3(0,1.18,0.5),0.38)
	tween.parallel().tween_property(envelope,"rotation:x",0.0,0.38)
	tween.tween_property(envelope,"position:z",0.19,0.35)
	tween.tween_callback(envelope.hide)

# El tramo que sale del cruce hacia el antiguo Garcilaso figura en el mapa
# como Teniente Infante, Juan Carlos I y de nuevo Teniente Infante.
const EAST := "Calle de Santa Ana"
const WEST := ["Calle del Teniente Infante","Calle Juan Carlos I"]
const GREETING_X := 125
var west_start := 0

func _street() -> void:
	var east := []
	var west := []
	for s in MapData.segs:
		var street: String = s.road.get("n","")
		if street==EAST: east.append(s)
		elif street in WEST: west.append(s)
	_span(east,GREETING_X,true)
	for x in range(149,889,24): _span(east,x)
	west_start = spans.size()
	for x in range(94,-377,-24): _span(west,x)

func _span(pieces: Array,x: int,signboard := false) -> void:
	# Una sola fila sobre las dos calzadas del extremo este.
	var points: Array[Vector2] = []
	var room := 6.5
	var tangent := Vector2.ZERO
	for s in pieces:
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		if x<minf(a.x,b.x) or x>=maxf(a.x,b.x): continue
		var t := (x-a.x)/(b.x-a.x)
		points.append(a.lerp(b,t))
		room = minf(room,lerpf(MapData.clr[s.na],MapData.clr[s.nb],t))
		tangent += a.direction_to(b)*signf(b.x-a.x)
	if points.is_empty(): return
	var p: Vector2 = (points.front()+points.back())*0.5
	spans.append(p)
	var g := Node3D.new()
	add_child(g)
	g.global_position = Vector3(p.x,MapData.height(p)+5.65,p.y)
	g.global_rotation.y = atan2(tangent.x,tangent.y)
	_begin()
	var width: float = 6.5+points.front().distance_to(points.back())*0.5
	_line(Vector3(-width,0.85,0),Vector3(width,0.85,0),0.019,WIRE,false)
	var fit := clampf((room-0.42)/5.24,0.61,1.0) if points.size()==1 else 1.0
	if signboard: fit = 0.76
	# Los balcones vuelan sobre la calzada estrecha de Cervantes.
	elif x==94: fit = 0.46
	for side in [-1,1]:
		var anchor := Vector3((width-0.4)*side,0.85,0)
		_line(anchor,anchor-Vector3.UP*6.8,0.048,WIRE,false)
		_line(Vector3(3.1*side*fit,0.85,0),Vector3(3.1*side*fit,0,0),0.014,WIRE,false)
	if signboard:
		# Chapa central entre las dos caras. Las estrellas quedan al aire.
		_strip(0,Vector3(-4.48*fit,0,0),Vector3(4.48*fit,0,0),Vector3.UP*0.82,Color("152538"))
		_greeting()
	else:
		_scrolls(spans.size(),width)
	_finish(g,150)
	for i in [1,2]:
		var face := g.get_child(i) as MeshInstance3D
		face.scale.x = fit
		if signboard:
			face.position.z = 0.07
			var other := face.duplicate() as MeshInstance3D
			g.add_child(other)
			other.position.z = -0.07
			other.rotation.y = PI
			if i==2: bundles.append(other)

func _scrolls(index: int,w: float) -> void:
	for side in [-1,1]:
		for i in (3 if w>9 else 2):
			var sign_y := 1 if i%2==0 else -1
			var cx := 1.77+2.42*i
			var prev := Vector3((cx-1.21)*side,0,0)
			var col: Color = PALETTE[(index+2*i)%5]
			for j in range(1,45):
				var t := j/44.0
				var a := t*TAU*1.53
				var r := 1.21-t*1.1
				var p := Vector3((cx-r*cos(a))*side,sign_y*r*sin(a)*0.78,0)
				# La misma vuelta fundida que en las ferias.
				if index==5 and side==1 and i==1 and j in [9,10,11]:
					_line(prev,p,0.029,WIRE,false)
				else:
					_line(prev,p,0.035,col.lerp(PALETTE[(index+2*i+1)%5],t))
				prev = p
			_star(Vector3(side*(cx-0.22),0,0.04),0.19,WARM,0.021)
			if i>0: _line(Vector3(side*(cx-1.21),0.85,0),Vector3(side*(cx-1.21),0,0),0.012,WIRE,false)
	_star(Vector3.ZERO,0.63,WARM,0.041)
	_star(Vector3.ZERO,0.33,PALETTE[index%5],0.023)

func _greeting() -> void:
	var glyphs := {
		"F":[[0,0,0,6,4,6],[0,3,3,3]],"E":[[4,0,0,0,0,6,4,6],[0,3,3,3]],
		"L":[[0,6,0,0,4,0]],"I":[[2,0,2,6],[1,0,3,0],[1,6,3,6]],
		"C":[[4,5,3,6,1,6,0,5,0,1,1,0,3,0,4,1]],
		"S":[[4,5,3,6,1,6,0,5,0,4,1,3,3,3,4,2,4,1,3,0,1,0,0,1]],
		"T":[[0,6,4,6],[2,6,2,0]],"A":[[0,0,0,4,2,6,4,4,4,0],[0,2,4,2]]}
	var x := -44.0
	for ch in "FELICES FIESTAS":
		for path in glyphs.get(ch,[]):
			var coords := []
			for j in range(0,path.size(),2):
				coords.append(x+path[j])
				coords.append((path[j+1]-3)*1.5)
			_path(coords,WARM,false,0.033)
		x += 6
	for side in [-1,1]:
		_star(Vector3(5.01*side,0,0),0.53,BLUE,0.033)
		for i in 35:
			var p := Vector3(-4.25+i*0.25,side*0.73,0)
			_line(p,p+Vector3.RIGHT*0.09,0.037,PALETTE[i%5])
