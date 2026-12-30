extends "res://scripts/variante_sur.gd"
## The south access by the old road (point 11 of the third round, guion/tercera_vuelta_urbana.html; for 0.6.3): the
## roundabout where the old Madrid-Cádiz road meets the bypass, and its arms. Hard shoulders, dirt and guard rails in
## place of the town's pavement and shade trees; the four splitters with their striped kerbs, their paint and their
## green posts; the paved middle with its cobbles, its stone and bronze monument and its mast of lamps; one zebra, on
## the town's side. From the IGN's aerial photo and Street View (November 2024). The traffic's lanes are the map's own.
##
## Hooked from entradas_norte.gd (plans, build); pasos_cebra.gd, world.gd (_lane_marks) and matojos.gd (_avenue_trees)
## ask `sin_paso`, `sin_rayas` and `sin_arboles`. The signs and lamps are senales_urbanas.gd's, which fall when hit.
## acceso_trazo.gd has the outlines. No street names or numbers, no real town names on the boards.

const Trazo := preload("res://scripts/acceso_trazo.gd")
const C := Vector2(758.42,929.21)        # the middle of the ring
const R := 21.0                          # to the outside of the kerb
const PEANA := 4.2                       # the round step in the middle
const KERB := 0.14
const ALTO := 0.44                       # its top over the ground
const MONUMENTO := Vector2(759.0,928.5)
const MASTIL := Vector2(757.6,929.75)
const VERDE := 0x3c7d54
const BLANCO := 0xe6e2d4
const RADIOS := [0.21,1.52,2.86,3.87,5.15]          # the cobbled ways out from the middle

static func _pts(flat: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(0,flat.size(),2):
		out.append(Vector2(flat[i],flat[i+1]))
	return out

## the point of an arm nearest to p, `off` metres to the right of who leaves the town or the roundabout; and that way
static func en(arm: String,p: Vector2,off := 0.0) -> Array:
	var best := INF
	var at := Vector2.ZERO
	var way := Vector2.RIGHT
	var line: Array = Trazo.EJES[arm]
	for i in line.size()-1:
		var q := Geometry2D.get_closest_point_to_segment(p,line[i],line[i+1])
		if q.distance_to(p)<best:
			best = q.distance_to(p)
			at = q
			way = (line[i] as Vector2).direction_to(line[i+1])
	return [at+Vector2(-way.y,way.x)*off,way]

static func _sobre(p: Vector2,arm: String,wide: float) -> bool:
	return p.distance_to(en(arm,p)[0])<wide

static func sin_paso(p: Vector2) -> bool:
	return Rect2(696,866,140,126).has_point(p) or Rect2(712,1100,30,40).has_point(p)

static func sin_rayas(p: Vector2) -> bool:
	return Rect2(700,868,133,116).has_point(p) or (p.y>694.0 and _sobre(p,"norte",3.0)) or (p.x<1226.0 and _sobre(p,"este",3.0))

static func sin_arboles(p: Vector2) -> bool:
	return p.y>693.0 and p.y<1136.0 and p.x>690.0 and p.x<840.0

# [place, the way it looks (or its arm shows), kind]
static func _postes() -> Array:
	var out := []
	for row in [["norte",Vector2(775,866),7.9,-1,"walk"],["norte",Vector2(775,879),-7.6,1,"walk"]]:
		var e := en(row[0],row[1],row[2])
		out.append([e[0],(e[1] as Vector2)*float(row[3]),row[4]])
	for row in [[762.0,887.6,Vector2(0.55,-0.83),"yield"],[801.0,914.6,Vector2(0.98,-0.2),"yield"],[773.4,968.6,Vector2(-0.5,0.86),"yield"],
			[733.2,960.4,Vector2(-0.75,0.66),"yield"],
			[770.75,895.4,Vector2(0.2,-0.98),"no"],[769.75,895.9,Vector2(0.2,-0.98),"keep"],
			[796.9,928.3,Vector2(0.97,-0.22),"no"],[796.7,927.2,Vector2(0.97,-0.22),"keep"],
			[758.9,964.0,Vector2(-0.05,1.0),"no"],[759.95,964.0,Vector2(-0.05,1.0),"keep"],
			[730.6,949.4,Vector2(-0.8,0.6),"keep"]]:
		out.append([Vector2(row[0],row[1]),(row[2] as Vector2).normalized(),row[3]])
	return out

static func _farolas() -> Array:
	var out := []
	for row in [[730,-1],[788,-1],[845,-1],[882,-1],[768,1],[826,1],[879,1]]:
		var e := en("norte",Vector2(775+(874-row[0])*0.19,row[0]),row[1]*8.35)
		out.append([e[0],-Vector2(-e[1].y,e[1].x)*float(row[1])])
	return out

# --- trees: [x, z, kind, size, turn] ---
const OLMOS := [[738.6,973.2,0,1.9,0.4],[734.6,979.8,0,1.7,2.0],[740.6,980.6,0,2.05,3.3],[736.8,987.6,0,1.8,4.6],[740.4,994.4,0,1.66,1.2],[733.8,995.2,0,1.5,5.4]]
const PINOS := [[796.0,988.4,3,1.5,0.7],[805.4,983.0,3,1.62,2.4],[817.6,988.6,3,1.44,4.0]]
const SUELTOS := [[738.4,898.6,0,1.0,1.1],[757.6,884.4,0,0.7,3.0],[823.6,829.2,0,1.75,0.5],[754.9,1040.1,0,1.5,2.2],[753.4,1048.1,0,1.36,4.1],
	[752.0,1055.3,0,1.2,0.9],[727.0,1077.4,0,1.1,3.7]]
const RIBERA := [[943.1,874.5,0,1.0,0.6],[1002.0,829.6,0,1.5,2.6],[1012.4,823.0,0,1.3,4.2],[1021.6,816.4,0,1.1,1.5],[994.6,798.4,0,1.2,5.0],[1006.8,789.6,0,1.35,3.2]]

static func plans() -> Array:
	var out := [
		{"id":"acceso_glorieta","acceso":"glorieta","grove":OLMOS+PINOS+SUELTOS,"signs":_postes()},
		{"id":"acceso_norte","acceso":"norte","lamps":_farolas()},
		{"id":"acceso_este","acceso":"este","grove":RIBERA.duplicate()},
		{"id":"acceso_antigua","acceso":"sur"}]
	for site in out:
		site["approach"] = true
		site["variante"] = true
		site["cleared"] = _pts(Trazo.DESPEJADO[site.acceso])
	return out

func build(world,site: Dictionary) -> Node3D:
	W = world
	set_meta("landscaped_outdoors",true)
	set_meta("weeds_by_ring",true)
	name = String(site.id).to_pascal_case()
	_paints()
	_mats["calzada"] = W._tmat(0x77727a,"asphalt",3.0)
	home()
	var arm: String = site.acceso
	for flat in Trazo.CUNETA[arm]:
		_lay_map(_pts(flat),-0.05,"cuneta")
	for flat in Trazo.ARCEN[arm]:
		_lay_map(_pts(flat),-0.026,"arcen")
	for flat in Trazo.CALZADA[arm]:
		_lay_map(_pts(flat),-0.012,"calzada")
	for flat in Trazo.LINEA[arm]:
		_lay_map(_pts(flat),0.02,WORN)
	_sin_trastos(arm)
	match arm:
		"glorieta":
			_isla()
			_monumento()
			_mastil()
			for key in Trazo.ISLETAS:
				_isleta(Trazo.ISLETAS[key])
			_cedas()
			_paso()
			_vallas(func(p): return p.x<836.0 and p.y>=862.0 and p.y<990.0)
		"norte":
			_raya("norte",Vector2(808.7,697),Vector2(775.9,867.4),0.0)
			_raya("norte",Vector2(808,701),Vector2(778.4,857),-0.3,0.12,3.4,8.0)
			for z in [733,766,790,814,829,841,866]:
				_bandas("norte",Vector2(775+(874-z)*0.19,z),2.6,8,0.24)
			_vallas(func(p): return p.x<836.0 and p.y<862.0)
			for off in [-8.5,8.5]:
				_a_pie("norte",Vector2(780.6,843),off,-1.0,"40")
			_a_pie("norte",Vector2(791.0,795),9.9,-1.0,"croquis")
			_a_pie("norte",Vector2(797.0,762),8.5,-1.0,"glorieta")
		"este":
			_raya("este",Vector2(812,927),Vector2(1212,659),0.0)
			for x in [831,844,857,870,886,907]:
				_bandas("este",Vector2(x,920-(x-826)*0.45),-2.6,3,0.62)
			_vallas(func(p): return p.x>=836.0)
			_a_pie("este",Vector2(848,911),8.0,1.0,"40")
			_a_pie("este",Vector2(838,915),-8.0,1.0,"40")
			_a_pie("este",Vector2(862,904),8.3,-1.0,"80")
			_a_pie("este",Vector2(893,888),-9.4,1.0,"croquis")
			_a_pie("este",Vector2(960,840),-8.0,1.0,"glorieta")
		"sur":
			_raya("sur",Vector2(755.6,980),Vector2(749.4,1012),0.0)
			_bandas("sur",Vector2(754,989),-2.6,8,0.24)
			_vallas(func(p): return p.x<836.0 and p.y>=990.0)
			_a_pie("sur",Vector2(741,1052),-9.2,1.0,"glorieta")
			_a_pie("sur",Vector2(750,1010),-8.3,1.0,"40")
	_hierba(arm)
	home()
	_commit()
	return self

## no town benches, bins or parked cars along it (props.gd still throws their dice)
func _sin_trastos(arm: String) -> void:
	if arm=="glorieta":
		for x in range(700,836,12):
			for z in range(866,990,12):
				W.sin_muebles.append(Rect2(x,z,12,12))
		return
	var line: Array = Trazo.EJES[arm]
	for i in line.size()-1:
		var parts := ceili(line[i].distance_to(line[i+1])/12.0)
		for k in parts:
			var p: Vector2 = line[i].lerp(line[i+1],(k+0.5)/parts)
			if p.y>700.0 or arm!="norte":
				W.sin_muebles.append(Rect2(p,Vector2.ZERO).grow(9.0))

# ---------------- paint ----------------
func _trazo(a: Vector2,b: Vector2,wide: float,key = WORN,lift := 0.02) -> void:
	var n := a.direction_to(b).orthogonal()*wide*0.5
	_lay_map(PackedVector2Array([a+n,b+n,b-n,a-n]),lift,key)

## a line along an arm from the point nearest to `from` to the one nearest to `to`; broken if `dash` is given
func _raya(arm: String,from: Vector2,to: Vector2,off: float,wide := 0.13,dash := 0.0,pitch := 0.0) -> void:
	var a: Vector2 = en(arm,from,off)[0]
	var pts := [a]
	for q: Vector2 in Trazo.EJES[arm]:
		var e := en(arm,q,off)
		if (q-en(arm,from)[0]).dot(e[1])>0.5 and (en(arm,to)[0]-q).dot(e[1])>0.5:
			pts.append(e[0])
	pts.append(en(arm,to,off)[0])
	for i in pts.size()-1:
		if dash<=0.0:
			_trazo(pts[i],pts[i+1],wide)
			continue
		var ln: float = pts[i].distance_to(pts[i+1])
		var s := 1.0
		while s+dash<ln:
			_trazo(pts[i].lerp(pts[i+1],s/ln),pts[i].lerp(pts[i+1],(s+dash)/ln),wide)
			s += pitch

## the two rough bands across the lane that comes in, of little blocks set like a chessboard
func _bandas(arm: String,p: Vector2,off: float,n: int,deep: float) -> void:
	var e := en(arm,p,off)
	var u: Vector2 = e[1]
	var v := Vector2(-u.y,u.x)
	var w := 4.0/n
	for pair in [-0.95,0.95]:
		for row in 2:
			for i in n:
				if n<5 and (i+row)%2==1:
					continue
				var m: Vector2 = e[0]+u*(pair+(row-0.5)*deep*1.12)+v*(-2.0+(i+0.5+(0.22 if row==1 and n>4 else 0.0))*w)
				_trazo(m-v*w*0.36,m+v*w*0.36,deep*0.86)

func _paso() -> void:
	var e := en("norte",Vector2(775.3,870.6))
	var u: Vector2 = e[1]
	var v := Vector2(-u.y,u.x)
	for i in 11:
		var m: Vector2 = e[0]+v*(i-5.0)*0.9
		_trazo(m-u*1.75,m+u*1.75,0.46,BLANCO,0.024)
	_trazo(e[0]-u*2.5+v*0.4,e[0]-u*2.5+v*4.7,0.36,BLANCO,0.024)
	_trazo(e[0]+u*2.5-v*0.4,e[0]+u*2.5-v*4.7,0.36,BLANCO,0.024)

## the broken lines where each arm gives way, along the ring, and the triangle before them
func _cedas() -> void:
	for row in [[Vector2(763.2,899.5),30.5,Vector2(766.4,890.2),"n"],[Vector2(786.4,920.2),30.2,Vector2(796.0,919.6),"e"],
			[Vector2(770.4,956.3),30.4,Vector2(768.6,963.0),"s"],[Vector2(737.5,949.4),29.6,Vector2(729.8,956.4),"o"]]:
		var from: float = (row[0]-C).angle()
		for i in 6:
			var a := from-(0.55+i*0.95)/float(row[1])
			_trazo(C+Vector2.from_angle(a+0.0095)*row[1],C+Vector2.from_angle(a-0.0095)*row[1],0.34,BLANCO)
		# (seen by who comes in: point towards them)
		var m: Vector2 = C+Vector2.from_angle(from-3.1/float(row[1]))*(float(row[1])+2.3)
		var back := (row[2]-m as Vector2).normalized()
		var side := back.orthogonal()
		for s in [-1.0,1.0]:
			_trazo(m+side*s*0.62,m+back*2.1,0.14)
		_trazo(m-side*0.68,m+side*0.68,0.14)

# ---------------- ground that is raised a little ----------------
## a polygon cut on the relief's own triangles: [[corners], ...]
func _facetas(poly: PackedVector2Array) -> Array:
	var out := []
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	var bx := Rect2(poly[0],Vector2.ZERO)
	for q in poly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(floori((bx.position.x-MapData.rx0)/g),floori((bx.end.x-MapData.rx0)/g)+1):
		for j in range(floori((bx.position.y-MapData.rz0)/g),floori((bx.end.y-MapData.rz0)/g)+1):
			var o := Vector2(MapData.rx0+i*g,MapData.rz0+j*g)
			for tri3 in [PackedVector2Array([o,o+Vector2(g,0),o+Vector2(g,g)]),PackedVector2Array([o,o+Vector2(g,g),o+Vector2(0,g)])]:
				if Geometry2D.is_polygon_clockwise(tri3):
					tri3.reverse()
				for piece in Geometry2D.intersect_polygons(poly,tri3):
					if piece.size()>2 and not Geometry2D.is_polygon_clockwise(piece):
						out.append([piece,tri3])
	return out

## what is walked and driven on: the raised top, and a short slope down from its edge all round
func _firme(poly: PackedVector2Array,lift: float,apron := 0.3) -> void:
	var faces := PackedVector3Array()
	for e in _facetas(poly.duplicate()):
		var piece: PackedVector2Array = e[0]
		var t: PackedVector2Array = e[1]
		for k in range(1,piece.size()-1):
			for q in [piece[0],piece[k],piece[k+1]]:
				faces.append(MapData.at(q,lift))
		var pa: Vector2 = t[0]*0.98+(t[1]+t[2])*0.01
		var v1: Vector2 = t[1]*0.98+(t[0]+t[2])*0.01-pa
		var v2: Vector2 = t[2]*0.98+(t[0]+t[1])*0.01-pa
		var ha := MapData.height(pa)
		var hb := MapData.height(pa+v1)-ha
		var hc := MapData.height(pa+v2)-ha
		var det := v1.cross(v2)
		var grad := Vector2(hb*v2.y-hc*v1.y,v1.x*hc-v2.x*hb)/det
		var o := Vector2.ZERO
		for q in piece:
			o += q/piece.size()
		var r2 := 0.0
		for q in piece:
			r2 = maxf(r2,o.distance_squared_to(q))
		MapData.decks.append({"o":o,"poly":piece,"r2":r2+1.0,"top":ha+grad.dot(o-pa)+lift,"grad":grad,"acceso":true})
	var mid := Vector2.ZERO
	for q in poly:
		mid += q/poly.size()
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i+1)%poly.size()]
		var parts := maxi(1,ceili(a.distance_to(b)/1.5))
		for k in parts:
			var p := a.lerp(b,float(k)/parts)
			var q := a.lerp(b,float(k+1)/parts)
			var p2 := p+mid.direction_to(p)*apron
			var q2 := q+mid.direction_to(q)*apron
			var low := MapData.at(p2,-0.04)
			var low2 := MapData.at(q2,-0.04)
			for v in [MapData.at(p,lift),low,low2,MapData.at(p,lift),low2,MapData.at(q,lift)]:
				faces.append(v)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_solids().add_child(cs)

## the kerb round a polygon, its blocks painted green and white by turns; `inner` is the same outline, a hand's width in
func _bordillo(outer: PackedVector2Array,inner: PackedVector2Array,first := 0) -> void:
	for i in outer.size():
		var j := (i+1)%outer.size()
		var hex := VERDE if (i+first)%2==0 else BLANCO
		var n := (outer[j]-outer[i]).orthogonal().normalized()
		if n.dot(outer[i]-inner[i])<0.0:
			n = -n
		var out := Vector3(n.x,0,n.y)
		quad(MapData.at(outer[i],-0.08),MapData.at(outer[j],-0.08),MapData.at(outer[j],KERB-0.03),MapData.at(outer[i],KERB-0.03),hex,out)
		var bi := outer[i].lerp(inner[i],0.2)
		var bj := outer[j].lerp(inner[j],0.2)
		quad(MapData.at(outer[i],KERB-0.03),MapData.at(outer[j],KERB-0.03),MapData.at(bj,KERB),MapData.at(bi,KERB),hex,(out+Vector3.UP).normalized())
		quad(MapData.at(bi,KERB),MapData.at(bj,KERB),MapData.at(inner[j],KERB),MapData.at(inner[i],KERB),hex,Vector3.UP)

static func _corro(c: Vector2,r: float,n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		out.append(c+Vector2.from_angle(TAU*i/n)*r)
	return out

# ---------------- the middle ----------------
func _isla() -> void:
	_mats["canto"] = Tex.mat("square_cobblestone@0.95",Color(1.1,1.12,1.32),false)      # (the photograph is of yellow stone)
	_mats["solera"] = Tex.mat("granular_concrete",Color(0.73,0.61,0.5))
	_mats["rosa"] = W._tmat(0xc88a74,"pavement",1.2)
	# the step first: MapData.foot takes the first floor it finds
	var step := _corro(C,PEANA,40)
	_firme(step,ALTO,0.55)
	_firme(_corro(C,R,96),KERB)
	_bordillo(_corro(C,R,98),_corro(C,R-0.24,98))
	_lay_map(_corro(C,R-0.24,96),KERB-0.012,"canto")
	var n := RADIOS.size()
	for i in n:
		var a: float = RADIOS[i]
		var b: float = RADIOS[(i+1)%n]
		if b<a:
			b += TAU
		var poly := PackedVector2Array()
		for row in [[6.3,1],[17.6,-1]]:
			var r: float = row[0]
			var g := asin(1.2/r)
			var steps := 5 if r<10.0 else 14
			var arc := PackedVector2Array()
			for k in steps+1:
				arc.append(C+Vector2.from_angle(lerpf(a+g,b-g,float(k)/steps))*r)
			if row[1]<0:
				arc.reverse()
			poly.append_array(arc)
		_lay_map(poly,KERB+0.012,"solera")
	var inner := _corro(C,PEANA-0.22,40)
	for i in 40:
		var j := (i+1)%40
		var m := (step[i]+step[j])*0.5-C
		quad(MapData.at(step[i],0.0),MapData.at(step[j],0.0),MapData.at(step[j],ALTO),MapData.at(step[i],ALTO),0xb9b2a2,Vector3(m.x,0,m.y).normalized())
		quad(MapData.at(step[i],ALTO),MapData.at(step[j],ALTO),MapData.at(inner[j],ALTO),MapData.at(inner[i],ALTO),0xb9b2a2,Vector3.UP)
	_lay_map(inner,ALTO-0.008,"rosa")
	# the blue disc and the chevrons that meet who comes in by each arm
	for row in [[764.9,911.9,Vector2(0.38,-0.92)],[777.0,929.7,Vector2(0.96,-0.27)],[764.1,946.7,Vector2(0.3,0.95)],[742.3,938.2,Vector2(-0.83,0.56)]]:
		var p := Vector2(row[0],row[1])
		var look: Vector2 = row[2].normalized()
		_disco_azul(p,look)
		_galones(p+look.orthogonal()*1.55-look*0.3,look,KERB)

func _marco(p: Vector2,look: Vector2,lift: float) -> void:
	_xf = Transform3D(Basis(Vector3.UP,atan2(look.x,look.y)),MapData.at(p,lift))

func _disco_azul(p: Vector2,look: Vector2) -> void:
	_street_post(_draw_disco_azul.bind(p,look))

func _draw_disco_azul(p: Vector2,look: Vector2) -> void:
	home()
	solid(MapData.at(p,1.1),Vector3(0.12,2.1,0.12),atan2(look.x,look.y))
	_marco(p,look,KERB)
	drum(Vector3(0,-0.06,0),0.04,0.038,2.1,0x8b9396,8)
	slab(oval(0,1.78,0.42,0.42,28),0.05,0.03,BLANCO)
	slab(oval(0,1.78,0.39,0.39,28),0.062,0,0x1659bd)
	for i in 3:
		var a := i*TAU/3.0+0.2
		var arc := PackedVector2Array()
		for j in 9:
			arc.append(Vector2(0,1.78)+Vector2.from_angle(a+j*0.16)*0.285)
		for j in range(8,-1,-1):
			arc.append(Vector2(0,1.78)+Vector2.from_angle(a+j*0.16)*0.215)
		slab(arc,0.074,0,0xfffcf4)
		var u := Vector2.from_angle(a+1.28)
		var tip := Vector2(0,1.78)+u*0.25
		slab(PackedVector2Array([tip-u*0.1,tip+u*0.1,tip+u.orthogonal()*-0.16]),0.075,0,0xfffcf4)
	home()

## the low black board with white chevrons, pointing to the right of who looks at it
func _galones(p: Vector2,look: Vector2,lift: float,wide := 1.6) -> void:
	_street_post(_draw_galones.bind(p,look,lift,wide))

func _draw_galones(p: Vector2,look: Vector2,lift: float,wide := 1.6) -> void:
	home()
	solid(MapData.at(p,lift+0.45),Vector3(wide,0.9,0.12),atan2(look.x,look.y))
	_marco(p,look,lift)
	for x in [-wide*0.3,wide*0.3]:
		box(x-0.035,-0.06,-0.045,0.07,0.86,0.05,0x9aa0a2)
	box(-wide/2,0.5,0.012,wide,0.42,0.028,0x1d1d20)
	box(-wide/2,0.5,-0.002,wide,0.42,0.01,0x8b9396)
	for k in 5:
		var x := -wide/2+wide*(k+0.32)/5.0
		var w := wide*0.075
		var q := wide*0.085
		slab(PackedVector2Array([Vector2(x,0.52),Vector2(x+w,0.52),Vector2(x+w+q,0.71),Vector2(x+w,0.9),Vector2(x,0.9),Vector2(x+q,0.71)]),0.052,0,BLANCO)
	home()

## the stone pillar, the bronze on it and the stone it carries, and the stay that holds them
func _monumento() -> void:
	_mats["piedra"] = Tex.mat("granite_tile_04@2.6",Color(0.93,0.82,0.7))
	home()
	var foot := MapData.at(MONUMENTO,ALTO)
	var turn := Basis(Vector3.UP,0.36)
	_xf = Transform3D(turn,foot)
	cbox(Vector3(0,1.24,0),Vector3(0.78,2.52,0.7),"piedra")
	cbox(Vector3(0,0.5,0),Vector3(0.784,0.018,0.704),0xb79b86)
	cbox(Vector3(0,4.74,0),Vector3(0.8,1.52,0.72),"piedra")
	cbox(Vector3(0.05,2.12,-0.356),Vector3(0.26,0.34,0.02),0x37322c)
	# the bronze: a knot of broken planes, narrow at the waist
	for row in [[0.0,2.62,0.02,0.44,0.3,0.38,0.2,0.0],[-0.05,2.86,0.0,0.36,0.34,0.3,0.6,0.14],[0.05,3.06,0.03,0.42,0.26,0.24,-0.3,-0.2],
			[0.0,3.3,-0.02,0.3,0.4,0.3,0.9,0.1],[0.07,3.42,0.05,0.2,0.46,0.34,0.3,-0.16],[-0.06,3.62,0.0,0.34,0.36,0.26,-0.5,0.12],
			[0.02,3.82,0.0,0.42,0.34,0.34,0.15,0.0],[0.17,2.98,0.1,0.1,0.5,0.16,0.2,-0.5],[-0.16,3.46,-0.08,0.1,0.56,0.16,-0.4,0.35]]:
		tbox(Transform3D(Basis(Vector3.UP,row[6])*Basis(Vector3.BACK,row[7])*Basis.from_scale(Vector3(row[3],row[4],row[5])),Vector3(row[0],row[1],row[2])),0x2e3236)
	home()
	solid(foot+Vector3.UP*2.7,Vector3(0.8,5.5,0.72),0.36)
	var pin := MapData.at(MONUMENTO+Vector2(1.95,-1.4),ALTO)
	bar(pin,foot+Vector3(0.36,5.05,-0.3),0.045,0.045,0x9aa0a2)
	cbox(pin+Vector3.UP*0.02,Vector3(0.2,0.05,0.2),0x7d8386)

var luz: StandardMaterial3D = null

func _mastil() -> void:
	luz = StandardMaterial3D.new()
	luz.albedo_color = Color(0.93,0.93,0.88)
	luz.emission_enabled = true
	luz.emission = Color(1.0,0.93,0.77)
	luz.emission_energy_multiplier = 0.0
	_mats["luz_acceso"] = luz
	home()
	var foot := MapData.at(MASTIL,ALTO)
	drum(foot+Vector3.DOWN*0.04,0.17,0.15,0.5,0x8b9294,12)
	drum(foot+Vector3.UP*0.44,0.115,0.06,11.4,0x9aa1a4,12)
	solid(foot+Vector3.UP*3.0,Vector3(0.26,6.0,0.26))
	for i in 4:
		var a := Basis(Vector3.UP,0.5+i*PI/2)
		bar(foot+Vector3.UP*11.7,foot+a*Vector3(0,11.86,0.62),0.05,0.05,0x8b9294)
		_xf = Transform3D(a*Basis(Vector3.RIGHT,-0.12),foot+a*Vector3(0,11.9,0.95))
		cbox(Vector3.ZERO,Vector3(0.32,0.1,0.74),0x6d7375)
		cbox(Vector3.DOWN*0.058,Vector3(0.27,0.03,0.6),"luz_acceso")
		home()
	var bajo := foot+Vector3.UP*8.6
	W.lamp_spots.append(bajo)                           # (lower than the lamps, so that it reaches the cobbles...)
	W.lamp_glow_up[bajo] = 3.25                         # (...and the glow seen from afar, up at the lamps)
	W.acceso_sur = self

func set_night(dark: float) -> void:
	if luz!=null:
		luz.emission_energy_multiplier = dark*1.7

# ---------------- the splitters ----------------
func _isleta(e: Dictionary) -> void:
	var rim := _pts(e.borde)
	for i in rim.size():
		_trazo(rim[i],rim[(i+1)%rim.size()],0.15)
	for flat in e.rayas:
		_lay_map(_pts(flat),0.018,WORN)
	# the kerb in blocks of a metre or so
	var k := _pts(e.bordillo)
	if Geometry2D.is_polygon_clockwise(k):
		k.reverse()
	var outer := PackedVector2Array()
	var run := 0.0
	for i in k.size():
		var a := k[i]
		var b := k[(i+1)%k.size()]
		var ln := a.distance_to(b)
		if ln<0.5:
			run += ln
			if run>0.45:
				outer.append(a)
				run = 0.0
			continue
		for s in maxi(1,roundi(ln/1.15)):
			outer.append(a.lerp(b,s/maxf(1.0,roundf(ln/1.15))))
	var mid := Vector2.ZERO
	for q in outer:
		mid += q/outer.size()
	var inner := PackedVector2Array()
	for i in outer.size():
		var u := (outer[i]-outer[i-1]).normalized()
		var v := (outer[(i+1)%outer.size()]-outer[i]).normalized()
		var m := (u+v).normalized().orthogonal()
		if m.dot(mid-outer[i])<0.0:
			m = -m
		inner.append(outer[i]+m*0.2)
	_bordillo(outer,inner)
	_mats["verde"] = Tex.mat("granular_concrete",Color(0.5,0.62,0.44))
	_lay_map(inner,KERB-0.01,"verde")
	_firme(outer,KERB,0.22)
	# the board across its nose, and the green posts on the paint
	var nose := rim[0]
	for q in rim:
		if q.distance_to(C)>nose.distance_to(C):
			nose = q
	var look := (nose-mid).normalized()
	var tip := mid
	for q in inner:
		if (q-mid).dot(look)>(tip-mid).dot(look):
			tip = q
	_galones(mid.lerp(tip,0.32),look,KERB,1.45)
	for q in [nose.lerp(mid,0.2),nose.lerp(mid,0.34)+look.orthogonal()*0.35,nose.lerp(mid,0.34)-look.orthogonal()*0.35]:
		_baliza(q)
	for q in rim:
		if q!=nose and absf((q-mid).normalized().dot(look))<0.9:
			_baliza(q.lerp(mid,0.16))

func _baliza(p: Vector2) -> void:
	var o := MapData.at(p,-0.02)
	drum(o,0.13,0.12,0.05,0x2f5a40,10)
	drum(o+Vector3.UP*0.04,0.1,0.1,0.72,VERDE,10)
	for y in [0.42,0.6]:
		drum(o+Vector3.UP*y,0.104,0.104,0.08,BLANCO,10)

# ---------------- rails and signs ----------------
func _vallas(mine: Callable) -> void:
	for flat in Trazo.RAILES:
		var pts := _pts(flat)
		var run := PackedVector2Array()
		for i in pts.size()-1:
			if mine.call((pts[i]+pts[i+1])*0.5):
				if run.is_empty():
					run.append(pts[i])
				run.append(pts[i+1])
			elif not run.is_empty():
				_bionda(run)
				run = PackedVector2Array()
		if not run.is_empty():
			_bionda(run)

## a sign beside an arm; `way` 1: seen by who comes in towards the roundabout from outside, -1: the other way
func _a_pie(arm: String,p: Vector2,off: float,way: float,kind: String) -> void:
	var e := en(arm,p,off)
	var look: Vector2 = e[1]*way
	if kind.is_valid_int():
		_street_post(func():
			_poste(e[0],look,2.5)
			_disco(2.15,0.42,0xc5352e,0xfffcf4)
			_sign(kind,Vector3(0,2.15,0.045),96,0x1c1c1e,0.0046))
	else:
		_senal(kind,e[0],look)
	home()

# ---------------- dry grass behind the rails ----------------
func _hierba(arm: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1100+arm.length()
	var list := []
	for flat in Trazo.CUNETA[arm]:
		var ring := _pts(flat)
		var bx := Rect2(ring[0],Vector2.ZERO)
		for q in ring:
			bx = bx.expand(q)
		var n := mini(1500,roundi(bx.get_area()*0.35))
		for i in n*4:
			var p := Vector2(rng.randf_range(bx.position.x,bx.end.x),rng.randf_range(bx.position.y,bx.end.y))
			var size := rng.randf_range(0.5,1.15)
			var k := rng.randi()%4
			var dry := rng.randf()<0.7
			if not Geometry2D.is_point_in_polygon(p,ring) or MapData.road_edge_dist(p)<2.55:
				continue
			if p.distance_to(Vector2(786.5,812))<9.0 or p.distance_to(Vector2(905,882))<10.0:
				continue                                # (the track across it)
			list.append([MapData.at(p,-0.09),size,(REED if dry else BLADE)[k]*rng.randf_range(0.85,1.12)])
	_siembra(_mata(9,0.55,0.3,0),list,75.0)
