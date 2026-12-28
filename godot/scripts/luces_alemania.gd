extends RefCounted
## Luces de Navidad de tres casas de la calle de Alemania (fotos de quien dirige el juego, 26 dic 2026). Usan el material
## y el encendido de luces_real.gd. Los adornos de tela y espumillon van aparte, con el material mate de luces_navidad.gd:
## dos superficies por casa, sin sombras y solo de cerca.
const COLD := Color("dcebff")
const WARM := Color("ffd58a")
const BLUE := Color("1f48ff")
const RED := Color("d80f08")
const PARTY := [Color("e81226"),Color("f0a000"),Color("10c84a"),Color("1478ff"),Color("b028ff")]
const LEAF := Color("2f6b3c")
const GOLD := Color("c99a3c")
const SEE := 52.0
var meshes: Array[MeshInstance3D] = []
var done: Array[String] = []
var L                              # luces_real.gd: _strip, _begin y _mount
var F := Transform3D.IDENTITY      # el plano en que se dibuja, dentro del marco de la casa
var cloth: SurfaceTool
var rng := RandomNumberGenerator.new()

func build(lights,matte: Material) -> void:
	L = lights
	rng.seed = 1226
	for h in MapData.houses:
		var id := String(h.id)
		if not id in ["alemania_16","alemania_7","alemania_3"]: continue
		cloth = SurfaceTool.new()
		cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
		cloth.set_material(matte)
		L._begin()
		match id:
			"alemania_16": _brick(h.len)
			"alemania_7": _cream()
			"alemania_3": _chequer(h.len)
		var u := Vector2(h.u[0],h.u[1]).normalized()
		var place := Transform3D(Basis(Vector3.UP,-u.angle()),Vector3(h.o[0],h.base,h.o[1]))
		for mesh in [cloth.commit(),L.surface.commit()]:
			if mesh.get_surface_count()==0: continue
			var m: MeshInstance3D = L._mount(mesh,SEE)
			m.global_transform = place
			meshes.append(m)
		done.append(id)
	L._begin()
	cloth = null

func _at(x: float,y: float,z: float) -> void:
	F = Transform3D(Basis.IDENTITY,Vector3(x,y,z))

# ---------------- luces ----------------
## una tira de bombillas: `gap` entre una y otra, `r` el ancho del halo
func _beads(pts: Array,c: Color,gap := 0.1,r := 0.055) -> void:
	for i in pts.size()-1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i+1]
		if a.distance_to(b)<0.004: continue
		L._strip(a,b,c,r,maxi(1,roundi(a.distance_to(b)/gap)),F)

func _bead(p: Vector2,c: Color,r := 0.055) -> void:
	L._strip(p-Vector2(0,r*0.9),p+Vector2(0,r*0.9),c,r,1,F)

## la claridad que dejan en la pared: el borde del halo, sin nucleo, apagado de dia
func _haze(a: Vector2,b: Vector2,r: float,c: Color) -> void:
	var st: SurfaceTool = L.surface
	var u := a.direction_to(b)
	var ring: Array[Vector2] = []
	var axis: Array[Vector2] = []
	for i in 9:
		ring.append(b+u.rotated(-PI/2+PI*i/8)*r)
		axis.append(b)
	for i in 9:
		ring.append(a+u.rotated(PI/2+PI*i/8)*r)
		axis.append(a)
	st.set_color(c)
	var first: int = L.vertex
	for i in ring.size():
		for v in [[axis[i],0.34],[ring[i],1.0]]:
			st.set_uv(Vector2(v[1],0))
			st.add_vertex(F*Vector3(v[0].x,v[0].y,0))
	for i in ring.size():
		var p := first+i*2
		var q := first+((i+1)%ring.size())*2
		for k in [p,p+1,q+1,p,q+1,q]: st.add_index(k)
	L.vertex += ring.size()*2

func _star_pts(c: Vector2,r: float,inner := 0.45,turn := 0.0) -> Array:
	var pts := []
	for i in 11: pts.append(c+Vector2.UP.rotated(turn+PI*i/5)*Vector2(1,-1)*r*(inner if i%2 else 1.0))
	return pts

func _arc(a: Vector2,b: Vector2,sag: float,n: int) -> Array:
	var pts := []
	for i in n+1:
		var t := float(i)/n
		pts.append(a.lerp(b,t)-Vector2(0,4.0*sag*t*(1.0-t)))
	return pts

# ---------------- adornos sin luz ----------------
func _tri(a: Vector3,b: Vector3,c: Vector3,col: Color) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n.z<0: n = -n
	cloth.set_color(col)
	for p in [a,b,c]:
		cloth.set_normal((n+Vector3(0,0.35,0.5)).normalized())
		cloth.add_vertex(F*p)

func _quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: Color) -> void:
	_tri(a,b,c,col)
	_tri(a,c,d,col)

## espumillon: hojas cruzadas a lo largo de una linea
func _tinsel(pts: Array,r: float,col: Color,step := 0.045) -> void:
	for i in pts.size()-1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i+1]
		var n := maxi(1,roundi(a.distance_to(b)/step))
		for j in n:
			var p := a.lerp(b,(j+0.5)/n)
			for k in 3:
				var ang := rng.randf()*TAU
				var tip := Vector3(cos(ang)*r,sin(ang)*r,rng.randf_range(-0.2,0.9)*r)
				var side := Vector3(-sin(ang),cos(ang),0)*r*0.45
				var o := Vector3(p.x,p.y,0)
				_tri(o-side,o+side,o+tip,col.lerp(Color.WHITE if k==0 else Color.BLACK,rng.randf()*0.22))

func _bow(p: Vector2,s: float,col: Color) -> void:
	var o := Vector3(p.x,p.y,0.03)
	var dark := col.darkened(0.25)
	for k in [-1.0,1.0]:
		_tri(o,o+Vector3(k*s,s*0.55,0.03),o+Vector3(k*s*0.9,-s*0.25,0.03),col)
		_tri(o+Vector3(0,0,0.004),o+Vector3(k*s*0.8,s*0.3,0.045),o+Vector3(k*s*0.75,-s*0.08,0.045),dark)
		_quad(o,o+Vector3(k*s*0.25,-s*0.1,0),o+Vector3(k*s*0.72,-s*1.35,0.02),o+Vector3(k*s*0.3,-s*1.25,0.02),col)
	_quad(o+Vector3(-s*0.2,-s*0.2,0.05),o+Vector3(s*0.2,-s*0.2,0.05),o+Vector3(s*0.2,s*0.2,0.05),o+Vector3(-s*0.2,s*0.2,0.05),dark)

func _ball(p: Vector2,r: float,col: Color) -> void:
	var o := Vector3(p.x,p.y,0)
	for i in 6:
		var a := TAU*i/6
		var b := TAU*(i+1)/6
		_tri(o+Vector3(0,0,r),o+Vector3(cos(a),sin(a),0)*r,o+Vector3(cos(b),sin(b),0)*r,col.lightened(0.12) if i in [0,1,2] else col.darkened(0.18))

## un tronco de `sides` caras entre dos alturas
func _bell(p: Vector3,h0: float,h1: float,r0: float,r1: float,col: Color,sides := 7) -> void:
	for i in sides:
		var a := TAU*i/sides
		var b := TAU*(i+1)/sides
		var ea := Vector3(cos(a),0,sin(a)*0.8)
		var eb := Vector3(cos(b),0,sin(b)*0.8)
		_quad(p+ea*r0+Vector3.UP*h0,p+eb*r0+Vector3.UP*h0,p+eb*r1+Vector3.UP*h1,p+ea*r1+Vector3.UP*h1,col.darkened(0.14 if i%2 else 0.0))

## un Rey Mago de trapo que trepa, de espaldas a la calle: capa, cuello de piel, pelo, corona y las manos arriba
func _king(x: float,y: float,lean: float,cape: Color,trim: Color,hair: Color,skin: Color) -> void:
	_at(x,y,0.0)
	F = F*Transform3D(Basis(Vector3.BACK,lean),Vector3.ZERO)
	F.origin.z = _king_z
	var o := Vector3.ZERO
	for k in [-1.0,1.0]:
		_bell(Vector3(k*0.045,0,0),-0.2,-0.07,0.026,0.034,Color("3a2a22"),5)                       # las botas
		var hand := Vector3(k*0.115,0.235 if k>0 else 0.185,-0.02)
		var sh := Vector3(k*0.06,0.1,0)
		var w := Vector3(0.024,0.008*k,0)
		_quad(sh-w,sh+w,hand+w,hand-w,cape)
		_quad(sh-w+Vector3(0,0,0.03),sh+w+Vector3(0,0,0.03),hand+w,hand-w,cape.darkened(0.12))
		_ball_at(hand,0.022,skin)
	_bell(o,-0.13,-0.1,0.105,0.1,trim)
	_bell(o,-0.1,0.09,0.1,0.066,cape)
	_bell(o,0.09,0.125,0.078,0.06,trim)
	_bell(o,0.115,0.19,0.05,0.052,hair)
	_bell(o,0.19,0.225,0.054,0.03,hair)
	_bell(o,0.185,0.215,0.057,0.06,Color("d9a52f"))
	for i in 6:
		var a := TAU*i/6
		var b := TAU*(i+1)/6
		var pa := Vector3(cos(a)*0.06,0.215,sin(a)*0.048)
		var pb := Vector3(cos(b)*0.06,0.215,sin(b)*0.048)
		_tri(pa,pb,(pa+pb)*0.5*Vector3(1.08,1,1.08)+Vector3.UP*0.035,Color("e7b842"))
var _king_z := 0.0

func _ball_at(p: Vector3,r: float,col: Color) -> void:
	_bell(p,-r,0,r*0.5,r,col,5)
	_bell(p,0,r,r,r*0.4,col,5)

# ---------------- las casas ----------------
## Ladrillo rojo con piedra: guirnalda blanca fria con lazo en los balcones de fuera, estrella fugaz sobre azul en el del
## medio, y abajo la ventana con guirnalda verde, luces rojas y lazo dorado. (casas.gd, "alemania_16")
func _brick(l: float) -> void:
	const FLOOR := 3.02
	const FLY := 0.3
	for b in [[0.14*l,1.5],[0.74*l,2.4]]:
		var x0: float = b[0]-b[1]/2+0.05
		var x1: float = b[0]+b[1]/2-0.05
		_at(0,FLOOR,FLY+0.012)
		_haze(Vector2(x0+0.1,0.5),Vector2(x1-0.1,0.5),1.0,Color("6d9bff"))
		_at(0,FLOOR,FLY+0.38+0.035)
		# la tira sube y baja por los barrotes, en ondas desiguales
		var pts := [Vector2(x0,0.08)]
		var n := roundi(b[1]/0.2)
		for i in n+1:
			var x := lerpf(x0,x1,float(i)/n)
			var high := 0.9+rng.randf_range(-0.05,0.04)
			var low := 0.14+rng.randf_range(-0.04,0.2)
			for y in ([high,low] if i%2==0 else [low,high]): pts.append(Vector2(clampf(x+rng.randf_range(-0.035,0.035),x0,x1),y))
		_beads(pts,COLD,0.115,0.062)
		F.origin.z += 0.02
		var mid := Vector2((x0+x1)/2,0.16)
		_tinsel(_arc(Vector2(x0,0.93),Vector2(x1,0.93),0.76,14),0.06,LEAF)
		_bow(mid,0.13,Color("c8632a"))
		for x in [x0,x1]: _bow(Vector2(x,0.93),0.075,Color("9c2b2b"))
	# el del medio: ventana con su barandilla baja
	var c := 0.42*l
	var y := FLOOR-0.02+1.0
	_at(0,y,FLY+0.012)
	_haze(Vector2(c-0.4,0.15),Vector2(c+0.4,0.15),0.95,BLUE)
	_at(0,y,FLY+0.165)
	_tinsel(_arc(Vector2(c-0.72,0.5),Vector2(c+0.72,0.5),0.62,14),0.06,Color("6f7fb8"))
	_beads(_arc(Vector2(c-0.72,0.5),Vector2(c+0.72,0.5),0.6,12),BLUE.lerp(Color("9a6bff"),0.3),0.09,0.06)
	_beads([Vector2(c-0.72,0.49),Vector2(c+0.72,0.49)],BLUE,0.12,0.055)
	# la estrella, por delante del espumillon, y su cola: tres lineas que salen de ella y se abren hacia el otro lado
	F.origin.z += 0.075
	var star := Vector2(c+0.36,0.17)
	_beads(_star_pts(star,0.21,0.42,0.25),Color("ffc83a"),0.05,0.046)
	_bead(star,WARM,0.06)
	var k := 0
	for path in [_tail(star+Vector2(-0.13,0.09),Vector2(c-0.12,0.56),Vector2(c-0.58,0.34)),
			_tail(star+Vector2(-0.15,0.03),Vector2(c-0.12,0.38),Vector2(c-0.5,0.16)),
			_tail(star+Vector2(-0.14,-0.04),Vector2(c-0.1,0.2),Vector2(c-0.4,-0.02))]:
		for s in path.size()-1:
			_beads([path[s],path[s+1]],PARTY[[0,2,3][k%3]],0.055,0.046)
			k += 1
	F.origin.z -= 0.06
	_bow(Vector2(c,-0.13),0.09,Color("b9bec9"))
	for x in [c-0.62,c+0.62]: _ball(Vector2(x,0.18),0.035,GOLD)
	_ball(Vector2(c,-0.3),0.035,Color("c9ced8"))
	# la ventana de abajo: su reja sale 9 cm
	c = 0.38*l
	_at(0,2.36,0.13)
	var top := [Vector2(c-0.86,0.1),Vector2(c-0.72,-0.06),Vector2(c-0.4,-0.1),Vector2(c-0.16,0.02),Vector2(c,0.13),Vector2(c+0.16,0.02),Vector2(c+0.4,-0.1),Vector2(c+0.72,-0.06),Vector2(c+0.86,0.1)]
	_tinsel(top,0.075,LEAF.darkened(0.1))
	for x in [-0.72,-0.4,0.4,0.72]: _ball(Vector2(c+x,-0.17),0.032,Color("c9ced8"))
	F.origin.z += 0.045
	for p in [[-0.86,0.12],[-0.72,0.0],[-0.56,0.05],[-0.46,-0.05],[-0.34,0.04],[-0.2,0.02],[-0.06,0.2],[0.05,0.15],[0.06,0.25],[0.2,0.05],[0.33,0.09],[0.42,-0.03],[0.55,0.02],[0.7,0.03],[0.83,0.14]]:
		_bead(Vector2(c+p[0],p[1]),RED,0.06)
	_bow(Vector2(c,0.03),0.15,GOLD)

func _tail(a: Vector2,ctrl: Vector2,b: Vector2) -> Array:
	var pts := []
	for i in 7:
		var t := i/6.0
		pts.append(a.lerp(ctrl,t).lerp(ctrl.lerp(b,t),t))
	return pts

## Crema con tres balcones: una sola tira blanca de punta a punta, estrellas calidas en los de fuera y, en el del medio,
## la cortina de luz con los tres Reyes trepando por su esquina. (casas.gd, _alemania_7)
func _cream() -> void:
	const RAIL := 3.22+0.96
	const OUT := 0.6
	const Z := OUT+0.38+0.02
	_at(0,RAIL,OUT+0.012)
	_haze(Vector2(1.5,-0.05),Vector2(4.2,-0.05),0.75,Color("7fa6ff"))
	_haze(Vector2(6.4,-0.05),Vector2(9.1,-0.05),0.75,Color("7fa6ff"))
	_haze(Vector2(4.5,-0.45),Vector2(6.1,-0.45),0.65,Color("ffb65c"))
	_at(0,RAIL,Z)
	for x in [2.3,8.3]:
		_beads([Vector2(x-1.0,0.02),Vector2(x+1.0,0.02)],COLD,0.13,0.07)
	_beads(_arc(Vector2(3.3,0.02),Vector2(4.3,0.02),0.05,5),COLD,0.1,0.065)
	_beads(_arc(Vector2(6.3,0.02),Vector2(7.3,0.02),0.06,5),COLD,0.1,0.065)
	# las estrellas cuelgan por dentro de los barrotes
	_at(0,RAIL,Z-0.075)
	for s in [[1.98,-0.36,0.27,0.1],[7.95,-0.4,0.3,-0.12]]:
		_beads(_star_pts(Vector2(s[0],s[1]),s[2],0.43,s[3]),Color("ffbf55"),0.05,0.047)
		_beads([Vector2(s[0],0),Vector2(s[0],s[1]+s[2])],WARM.darkened(0.2),0.12,0.02)
	# la cortina del medio, con su guirnalda oscura por el pasamanos
	_at(0,RAIL,Z)
	for i in 11:
		var x := 4.42+i*0.183
		var end := -0.9+rng.randf_range(-0.03,0.12)
		_beads([Vector2(x,-0.05),Vector2(x+rng.randf_range(-0.02,0.02),end)],WARM,0.135,0.05)
	_tinsel([Vector2(4.32,0.02),Vector2(6.28,0.02)],0.05,LEAF.darkened(0.3))
	F.origin.z += 0.03
	for i in 14: _bead(Vector2(4.4+i*0.14,rng.randf_range(-0.02,0.05)),PARTY[i%5] if i%2 else WARM,0.05)
	for i in 7: _bead(Vector2(6.27+rng.randf_range(-0.09,0.05),rng.randf_range(-0.12,0.08)),COLD,0.075)
	# la escala de cuerda y los tres Reyes
	_at(0,RAIL,Z+0.012)
	var rope := Color("b89b6a")
	for x in [4.2,4.36]: _quad(Vector3(x,0.02,0),Vector3(x+0.014,0.02,0),Vector3(x+0.014,-1.38,0),Vector3(x,-1.38,0),rope)
	for i in 9: _quad(Vector3(4.2,-0.08-i*0.155,0.002),Vector3(4.374,-0.08-i*0.155,0.002),Vector3(4.374,-0.095-i*0.155,0.002),Vector3(4.2,-0.095-i*0.155,0.002),rope)
	_king_z = Z+0.1
	_king(4.27,RAIL-0.1,0.06,Color("a3202c"),Color("f1ece0"),Color("e9e6df"),Color("e0b292"))
	_king(4.29,RAIL-0.57,-0.08,Color("2c6a45"),Color("e3b23c"),Color("7a4a2a"),Color("dba883"))
	_king(4.27,RAIL-1.05,0.07,Color("2b4b9b"),Color("dfe5ee"),Color("231a17"),Color("5b3a2a"))

## Ladrillo oscuro con recuadros blancos: un arbol de luces con su estrella en la barandilla mas cercana a la casa crema.
## (casas.gd, "alemania_3")
func _chequer(l: float) -> void:
	const FLOOR := 3.02
	var x: float = 0.85*l-0.3
	_at(0,FLOOR,0.012)
	_haze(Vector2(x,0.35),Vector2(x,0.75),0.95,Color("7d9cff"))
	_at(0,FLOOR,0.38+0.03)
	for s in [-1,1]:
		_beads([Vector2(x,1.0),Vector2(x+0.2*s,0.6),Vector2(x+0.42*s,0.17)],COLD,0.07,0.054)
		_beads([Vector2(x+0.07*s,0.16),Vector2(x+0.07*s,0.02)],Color("ffbf55"),0.07,0.045)
	_beads(_arc(Vector2(x-0.42,0.17),Vector2(x+0.42,0.17),0.03,4),COLD,0.075,0.054)
	# las guirnaldas de colores que lo cruzan
	var tone := 0
	for g in [[0.78,0.1],[0.58,0.2],[0.38,0.3]]:
		var row := _arc(Vector2(x-g[1],g[0]),Vector2(x+g[1],g[0]-0.06),0.05,3 if g[1]>0.15 else 2)
		for s in row.size()-1:
			_beads([row[s],row[s+1]],PARTY[tone%5],0.09,0.054)
			tone += 1
	_beads(_star_pts(Vector2(x,1.15),0.15,0.42),Color("ffc83a"),0.045,0.045)
	_bead(Vector2(x,1.15),WARM,0.07)
	# las lucecitas de alrededor
	for i in 18:
		var a := TAU*i/18
		var p := Vector2(x+cos(a)*rng.randf_range(0.5,0.68),0.56+sin(a)*rng.randf_range(0.4,0.5))
		if p.y<0.06 or absf(p.x-x)<0.2 and p.y>0.85: continue
		_bead(p,[COLD,BLUE.lightened(0.15),COLD,PARTY[4]][i%4],rng.randf_range(0.045,0.065))
