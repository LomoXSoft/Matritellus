extends "res://scripts/fincas_sierras.gd"
## The south bypass between its two roundabouts (point 10 of the third round, guion/tercera_vuelta_urbana.html; for
## 0.6.3): the bridge over the stream with its concrete barriers and purple handrail, the stream's sunken bed with its
## reeds, the concrete ditch along the road, the old three-arched bridge of the other road, the hard shoulder in place
## of the town's chequered pavement, guard rails, and the plot of the poplars by the track.
## The ground itself is variante_cauce.gd's. From the IGN's aerial photo and Street View (2013 and 2024).
##
## Hooked from entradas_norte.gd (plans, build) and world.gd's _terrain (Cauce.carve). No house numbers or plates; the
## only name on a sign is the stream's.

const Cauce := preload("res://scripts/variante_cauce.gd")

const FINCA := [Vector2(518.5,1168.2),Vector2(528,1160.6),Vector2(563.4,1133.4),Vector2(567.2,1136.4),Vector2(563,1153),
	Vector2(557.4,1172),Vector2(539.4,1212.6),Vector2(533.6,1223.6),Vector2(506.2,1217.6),Vector2(515.6,1175.4)]
const EJE := [Vector2(297.3,1264.4),Vector2(318,1257.9),Vector2(337.7,1250.6),Vector2(361.4,1240.1),Vector2(384,1228.8),
	Vector2(406.7,1215.1),Vector2(427.2,1201.5),Vector2(463.6,1174.9),Vector2(540,1116.2),Vector2(579.1,1086.4),
	Vector2(621.1,1054.2),Vector2(642.6,1037.1),Vector2(661.1,1021.7),Vector2(675,1008.9),Vector2(687.4,996.9),
	Vector2(703.5,979.5)]
const CAMINO_AGUA := [Vector2(461.7,1207.5),Vector2(569.6,1125.1),Vector2(576.5,1122.5),Vector2(587.4,1122.3),Vector2(696.2,1149.3)]
# the four corners of the bridge: north and south on the west face, north and south on the east one
const WN := Vector2(559.41,1092.55)
const WS := Vector2(535.64,1110.84)
const EN := Vector2(574.92,1097.94)
const ES := Vector2(553.38,1114.22)
# the old bridge's face, seen from the bed
const VN := Vector2(713.2,1135.3)
const VS := Vector2(711.8,1152.3)
const S0 := 306.8                    # how far along EJE the bridge's middle is

const RAIL := 0x8a4b62
const WORN := 0xcfcbc0
const BRICK := 0x9a5a42
const REED := [Color(0.62,0.5,0.3),Color(0.7,0.6,0.38),Color(0.52,0.45,0.25),Color(0.42,0.45,0.2)]
const BLADE := [Color(0.3,0.4,0.13),Color(0.38,0.44,0.17),Color(0.46,0.45,0.22),Color(0.26,0.35,0.12)]

# --- trees: [x, z, kind, size, turn] ---
const ORILLA := [[525.6,1112.4,0,1.72,0.4],[578.3,1070.4,0,1.86,2.1],[573.2,1073.0,0,0.8,1.2],[511.6,1126.0,0,0.82,3.0],[502.4,1127.6,0,0.74,4.4],
	[538.2,1127.4,0,0.86,1.8],[495.6,1160.2,0,0.76,5.1],[451.0,1174.6,0,0.6,0.7],[632.6,1031.8,0,1.1,2.6],[641.0,1026.4,0,1.3,3.9]]
const ALAMOS := [[560.4,1141.2,0,1.72,0.3],[555.4,1146.4,0,1.5,1.7],[552.6,1144.2,0,1.62,2.9],[547.0,1149.0,0,1.54,4.1],[541.6,1152.8,0,1.6,5.0],
	[536.2,1157.4,0,1.42,0.9],[545.6,1155.6,0,1.36,2.2],[539.4,1161.4,0,1.3,3.3]]
const HUERTO := [[524.4,1187.0,0,1.2,0.5],[529.6,1186.2,0,0.8,1.9],[519.4,1194.6,0,1.32,2.8],[526.6,1199.0,0,1.4,4.0],[534.6,1200.2,0,1.2,5.3],
	[540.6,1193.2,0,0.8,0.2],[533.4,1176.0,0,0.72,3.6],[521.4,1181.0,2,0.9,1.1]]

static func plans() -> Array:
	return [
		{"id":"variante_rio","approach":true,"variante":true,"cleared":Cauce.ring(Cauce.OESTE),"grove":ORILLA.duplicate()},
		{"id":"variante_este","approach":true,"variante":true,"cleared":Cauce.ring(Cauce.ESTE)},
		{"id":"variante_acequia","approach":true,"variante":true,"cleared":Cauce.ring_acequia()},
		{"id":"variante_finca","approach":true,"variante":true,"boundary":PackedVector2Array(FINCA),
			"grove":ALAMOS+HUERTO,"fit_trees":fit_alamos}]

static func fit_alamos(world,first: int,_grove: Array) -> void:
	for i in ALAMOS.size():
		_stretch(world,first+i,ALAMOS[i],Vector3(0.6,1.5,0.6),1.3)

func build(world,site: Dictionary) -> Node3D:
	W = world
	set_meta("landscaped_outdoors",true)
	set_meta("weeds_by_ring",true)
	name = String(site.id).to_pascal_case()
	_paints()
	match site.id:
		"variante_rio":
			_cauce()
			_arcenes()
			_puente()
			_puente_viejo()
			_biondas()
			_senales()
			_matas()
			MapData.decks = MapData.decks+Cauce.decks()
		"variante_finca":
			ring_now = site.boundary
			_finca()
	home()
	_commit()
	if not fine.is_empty():
		var near := Node3D.new()
		near.name = "Alambres"
		add_child(near)
		_tools = fine
		fine = {}
		_commit_merged(near)
		for mi in near.get_children():
			Parts._range(mi,58.0)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return self

func _paints() -> void:
	_mats["camino"] = W._tmat(0xb79a74,"tierra",3.1)
	_mats["cuneta"] = W._tmat(0xa98d66,"tierra",2.6)
	_mats["talud"] = W._tmat(0x8a8a50,"grass",2.3)
	_mats["orilla"] = W._tmat(0x6c7038,"leaf",1.9)
	_mats["fango"] = W._tmat(0x5d5140,"tierra",2.1)
	_mats["arcen"] = W._tmat(0x918b84,"asphalt",3.0)
	_mats["cesped"] = W._tmat(0x5f8a3e,"leaf",1.5)
	_mats["seto"] = W._tmat(0x476b35,"leaf",1.1)
	_mats["seto2"] = W._tmat(0x55702f,"leaf",1.2)
	_mats["grava"] = Tex.mat("granular_concrete",Color(0.78,0.75,0.69))
	_mats["bloque"] = Tex.mat("granular_concrete",Color(0.72,0.7,0.66))
	_mats["enfoscado"] = Tex.mat("granular_concrete",Color(0.97,0.93,0.85))
	_mats["obra"] = Tex.mat("granular_concrete",Color(0.9,0.85,0.77))
	_mats["pretil"] = Tex.mat("granular_concrete",Color(1.0,0.97,0.9))
	_mats["obra2"] = Tex.mat("granular_concrete",Color(0.72,0.66,0.58))
	_mats["losa"] = Tex.mat("granular_concrete",Color(0.83,0.75,0.64))
	_mats["velo"] = _veil(Color(0.8,0.84,0.84,0.16))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.28,0.31,0.23)          # (little and still: the sky in it, but not a blue pool)
	water.roughness = 0.45
	water.metallic_specular = 0.3
	_mats["agua"] = water

# ---------------- the bed ----------------
const SOBRE := 0.12                  # the picture lies this far under the solid ground (the open fields, 0.18)

func _down(p: Vector3) -> Vector3:
	return p-Vector3.UP*SOBRE

func _cauce() -> void:
	home()
	for table in [Cauce.OESTE,Cauce.ESTE]:
		var list := Cauce.rows(table)
		for i in list.size()-1:
			var a: PackedVector3Array = list[i][0]
			var b: PackedVector3Array = list[i+1][0]
			for j in 7:
				var key := "fango"
				if j<2:
					key = "obra" if list[i][1] else ("talud" if j==0 else "orilla")
				elif j>4:
					key = "obra" if list[i][2] else ("talud" if j==6 else "orilla")
				elif j!=3:
					key = "orilla"
				_patch(a[j],a[j+1],b[j+1],b[j],key)
			if a[0].x+a[7].x>718.0:
				_water(a,b)
	var ditch := Cauce.rows_acequia()
	for i in ditch.size()-1:
		var a: PackedVector3Array = ditch[i]
		var b: PackedVector3Array = ditch[i+1]
		_patch(a[0],a[1],b[1],b[0],"losa")
		_patch(a[1],a[2],b[2],b[1],"fango")
		_patch(a[2],a[3],b[3],b[2],"talud")
		if i>1:
			var w0 := 0.5+0.12*sin(i*1.7)
			var w1 := 0.5+0.12*sin((i+1)*1.7)
			_patch(a[1].lerp(a[2],0.12)+Vector3.UP*0.03,a[1].lerp(a[2],0.12+w0)+Vector3.UP*0.03,
				b[1].lerp(b[2],0.12+w1)+Vector3.UP*0.03,b[1].lerp(b[2],0.12)+Vector3.UP*0.03,"agua")
		# the joints between the slabs
		var up := (b[0]-a[0]).cross(a[1]-a[0]).normalized()
		up = up if up.y>0.0 else -up
		bar(_down(a[0].lerp(a[1],0.02))+up*0.002,_down(a[0].lerp(a[1],0.98))+up*0.002,0.05,0.02,0x8d8272)
	# a trodden strip along the top of both banks, over the edge of the cut
	for cut in [Cauce.ring(Cauce.OESTE),Cauce.ring(Cauce.ESTE)]:
		var half := (cut as PackedVector2Array).size()/2
		for i in cut.size()-1:
			if i==half-1:
				continue
			var a: Vector2 = cut[i]
			var b: Vector2 = cut[i+1]
			if minf(_n(a),_n(b))<8.0 and maxf(_n(a),_n(b))>-8.0 and absf(_t(a))<24.0:
				continue
			if absf(_t(a)+13.0)<0.6 and absf(_t(b)+13.0)<0.6:       # (the mouth of the ditch)
				continue
			_lip(a,b,0.5 if i>=half and a.x>556.0 else 1.5)
	for k in [[0],[3]]:
		var ends := [Cauce.at(-116,Cauce.ACEQUIA_N[k[0]]),Cauce.at(-13,Cauce.ACEQUIA_N[k[0]])]
		if k[0]==0:
			_lip(ends[0],ends[1],1.2)
		else:
			_lip(ends[1],ends[0],0.5)

func _t(p: Vector2) -> float:
	return (p-Cauce.O).dot(Cauce.D)

func _n(p: Vector2) -> float:
	return (p-Cauce.O).dot(Cauce.V)

func _patch(a: Vector3,b: Vector3,c: Vector3,d: Vector3,key) -> void:
	for t in [[a,b,c],[a,c,d]]:
		var n := ((t[1]-t[0]) as Vector3).cross(t[2]-t[0])
		if n.length_squared()<1e-6:
			continue
		n = n.normalized()
		tri(_down(t[0]),_down(t[1]),_down(t[2]),key,n if n.y>0.0 else -n)

## a strip outside the cut from a to b (its ring runs with the ground on the left hand side)
func _lip(a: Vector2,b: Vector2,wide: float) -> void:
	var out := (b-a).normalized()
	out = Vector2(out.y,-out.x)*wide
	_lay([a,b,b+out,a+out],"talud",-SOBRE)

func _water(a: PackedVector3Array,b: PackedVector3Array) -> void:
	var line := []
	for p in [a,b]:
		var y: float = p[3].y+0.17
		var l: Vector3 = p[2].lerp(p[3],0.66)
		var r: Vector3 = p[5].lerp(p[4],0.66)
		line.append([Vector3(l.x,y,l.z),Vector3(r.x,y,r.z)])
	_patch(line[0][0],line[0][1],line[1][1],line[1][0],"agua")

# ---------------- the road ----------------
## the axis between two distances along it, `off` metres to the south-east of it
static func eje(s0: float,s1: float,off: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var s := 0.0
	for i in EJE.size()-1:
		var a: Vector2 = EJE[i]
		var b: Vector2 = EJE[i+1]
		var ln := a.distance_to(b)
		var n := _bisel(i,off)
		if s>=s0 and s<=s1:
			out.append(a+n)
		var side := (b-a)/ln
		side = Vector2(-side.y,side.x)*off
		if s0>s and s0<s+ln:
			out.append(a.lerp(b,(s0-s)/ln)+side)
		if s1>s and s1<s+ln:
			out.append(a.lerp(b,(s1-s)/ln)+side)
		s += ln
	return out

static func _bisel(i: int,off: float) -> Vector2:
	var before: Vector2 = (EJE[i]-EJE[i-1]).normalized() if i>0 else (EJE[1]-EJE[0]).normalized()
	var after: Vector2 = (EJE[i+1]-EJE[i]).normalized() if i<EJE.size()-1 else before
	var m := (before+after).normalized()
	return Vector2(-m.y,m.x)*(off/maxf(0.5,m.dot(after)))

func _tira(s0: float,s1: float,l0: float,l1: float,key,lift: float) -> void:
	var a := eje(s0,s1,l0)
	var b := eje(s0,s1,l1)
	for i in a.size()-1:
		_lay([a[i],a[i+1],b[i+1],b[i]],key,lift)

func _arcenes() -> void:
	const FROM := 24.0
	const TO := 498.0
	# no town benches, bins or parked cars along it (props.gd still throws their dice)
	var axis := eje(FROM,TO,0.0)
	for i in axis.size()-1:
		var parts := ceili(axis[i].distance_to(axis[i+1])/12.0)
		for k in parts:
			W.sin_muebles.append(Rect2(axis[i].lerp(axis[i+1],(k+0.5)/parts),Vector2.ZERO).grow(9.0))
	for side in [-1.0,1.0]:
		_tira(FROM,TO,side*4.94,side*6.62,"arcen",-0.022)
		_tira(FROM,TO,side*4.42,side*4.57,WORN,0.02)
		_tira(FROM,S0-24.0,side*6.3,side*8.3,"cuneta",-0.04)
		_tira(S0+24.0,TO,side*6.3,side*8.3,"cuneta",-0.04)

# ---------------- the bridge ----------------
func _roadside(p: Vector2,y := 0.0) -> Vector3:
	return MapData.at(p,y)

func _puente() -> void:
	const DECK := 0.52
	home()
	# underneath: the slab, the two abutments and the three walls between the openings
	for i in 8:
		var f0 := i/8.0
		var f1 := (i+1)/8.0
		quad(_roadside(WS.lerp(WN,f0),-DECK),_roadside(WS.lerp(WN,f1),-DECK),_roadside(ES.lerp(EN,f1),-DECK),_roadside(ES.lerp(EN,f0),-DECK),"obra2",Vector3.DOWN)
	for f in [0.0,1.0]:
		var a := WS.lerp(WN,f)
		var b := ES.lerp(EN,f)
		var inward := (WN-WS).normalized()*(1.0 if f==0.0 else -1.0)
		quad(Cauce._on(a,-25.0),Cauce._on(b,-25.1),_roadside(b,-DECK),_roadside(a,-DECK),"obra2",Vector3(inward.x,0,inward.y))
	for row in [[0.25,0.34],[0.5,0.86],[0.75,0.34]]:
		var a := WS.lerp(WN,row[0])
		var b := ES.lerp(EN,row[0])
		var u := (b-a).normalized()
		a += u*0.12
		b -= u*0.12
		var y := (MapData.height(a)+MapData.height(b))*0.5-DECK+0.03
		var w := face(a,b,-25.1)
		box(0,0,-row[1]/2,w,y+25.1,row[1],"obra")
		home()
	# the bed and the water go on through
	var from: PackedVector3Array = Cauce.rows(Cauce.OESTE).back()[0]
	var to: PackedVector3Array = Cauce.rows(Cauce.ESTE)[0][0]
	for j in range(2,5):
		_patch(from[j],from[j+1],to[j+1],to[j],"fango")
	_water(from,to)
	# each side: the edge of the slab, the barriers and the handrail
	for ends in [[WN,WS],[ES,EN]]:
		var a: Vector2 = ends[0]
		var b: Vector2 = ends[1]
		var ln := a.distance_to(b)
		var parts := 15
		for i in parts:
			var p := a.lerp(b,float(i)/parts)
			var q := a.lerp(b,float(i+1)/parts)
			var w := face(p,q,MapData.height((p+q)*0.5))
			box(-0.03,-DECK-0.04,-0.62,w+0.06,DECK+0.02,0.72,"obra")
			box(-0.03,-0.16,0.1,w+0.06,0.1,0.05,"obra2")
			_barrera(0.03,w-0.03,-0.36)
			cbox(Vector3(w*0.5,0.86,-0.36),Vector3(0.07,0.26,0.07),RAIL)
			cbox(Vector3(w*0.5,1.02,-0.36),Vector3(w+0.02,0.09,0.09),RAIL)
			if i%4==1:                                    # rust and damp down the face
				for k in 3:
					box(w*0.4+k*0.13,-DECK-0.045,0.1,0.07,0.42-0.12*k,0.012,0x86644c if k else 0x7c4f38)
		home()
		for i in 5:
			var p := a.lerp(b,i/5.0)
			var q := a.lerp(b,(i+1)/5.0)
			var m := (p+q)*0.5
			var back := Vector2(-(b-a).y,(b-a).x).normalized()*-0.36
			solid(MapData.at(m+back,0.5),Vector3(ln/5.0+0.04,1.3,0.6),-(b-a).angle())
			# nobody goes in under the slab: the reeds and the mud stop them
			var y := MapData.height(m)-DECK
			solid(Vector3(m.x+back.x,(y-25.4)*0.5,m.y+back.y),Vector3(ln/5.0+0.04,y+25.4,0.5),-(b-a).angle())

## one block of precast barrier from x0 to x1, its middle at z: wide foot, narrow top, two pale marks on each face
func _barrera(x0: float,x1: float,z: float) -> void:
	var half := [[0.0,0.28],[0.09,0.28],[0.34,0.13],[0.82,0.085]]
	for i in 3:
		var a: Array = half[i]
		var b: Array = half[i+1]
		for s in [-1.0,1.0]:
			var n := Vector3(0,a[1]-b[1],s*(b[0]-a[0])).normalized()
			quad(Vector3(x0,a[0],z+s*a[1]),Vector3(x1,a[0],z+s*a[1]),Vector3(x1,b[0],z+s*b[1]),Vector3(x0,b[0],z+s*b[1]),"pretil",n)
	quad(Vector3(x0,0.82,z-0.085),Vector3(x1,0.82,z-0.085),Vector3(x1,0.82,z+0.085),Vector3(x0,0.82,z+0.085),"pretil",Vector3.UP)
	for x in [x0,x1]:
		var n := Vector3.LEFT if x==x0 else Vector3.RIGHT
		for i in 3:
			quad(Vector3(x,half[i][0],z-half[i][1]),Vector3(x,half[i][0],z+half[i][1]),Vector3(x,half[i+1][0],z+half[i+1][1]),Vector3(x,half[i+1][0],z-half[i+1][1]),"pretil",n)
	for k in [0.3,0.7]:
		var x := lerpf(x0,x1,k)
		var n := Vector3(0,0.15,-0.25).normalized()
		var lift := n*0.012
		quad(Vector3(x-0.11,0.11,z-0.268)+lift,Vector3(x+0.11,0.11,z-0.268)+lift,Vector3(x+0.09,0.31,z-0.148)+lift,Vector3(x-0.09,0.31,z-0.148)+lift,WORN,n)

# ---------------- the old bridge ----------------
func _puente_viejo() -> void:
	_tres_arcos(VN,VS,-25.2)

## one face of it, from a to b as it is seen from the stream, whose bed there is at `bed`
func _tres_arcos(a: Vector2,b: Vector2,bed: float) -> void:
	var y := MapData.height((a+b)*0.5)
	var w := face(a,b,y)
	const R := 2.08
	const PILAR := 1.02
	var spring := bed-y+0.72
	var crown := spring+R
	var x := (w-6.0*R-2.0*PILAR)*0.5
	var edge := -0.4
	for i in 3:
		var cx := x+R
		box(edge,bed-1.0-y,-0.45,x-edge,crown+1.0-bed+y,0.45,"obra")
		edge = cx+R
		spandrels(cx,spring,R,0.0,"obra",9)
		ring(cx,spring,R,R+0.3,0.03,0.4,"obra2",12)
		# the barrel, going off into the dark
		for k in 12:
			var a0 := PI*k/12.0
			var a1 := PI*(k+1)/12.0
			var m := (a0+a1)*0.5
			quad(Vector3(cx+R*cos(a0),spring+R*sin(a0),0),Vector3(cx+R*cos(a1),spring+R*sin(a1),0),
				Vector3(cx+R*cos(a1),spring+R*sin(a1),-5.0),Vector3(cx+R*cos(a0),spring+R*sin(a0),-5.0),"obra2",Vector3(-cos(m),-sin(m),0))
		for s in [-1.0,1.0]:
			quad(Vector3(cx+s*R,bed-1.0-y,-0.45),Vector3(cx+s*R,bed-1.0-y,-5.0),Vector3(cx+s*R,spring,-5.0),Vector3(cx+s*R,spring,-0.45),"obra2",Vector3(-s,0,0))
		quad(Vector3(cx-R,bed-1.0-y,-5.0),Vector3(cx+R,bed-1.0-y,-5.0),Vector3(cx+R,spring+R,-5.0),Vector3(cx-R,spring+R,-5.0),0x15181a,Vector3.BACK)
		quad(Vector3(cx-R,bed+0.05-y,0.4),Vector3(cx+R,bed+0.05-y,0.4),Vector3(cx+R,bed+0.05-y,-5.0),Vector3(cx-R,bed+0.05-y,-5.0),"agua",Vector3.UP)
		x = cx+R+PILAR
	box(edge,bed-1.0-y,-0.45,w+0.4-edge,crown+1.0-bed+y,0.45,"obra")
	box(-0.4,crown,-0.45,w+0.8,0.14-crown,0.45,"obra")
	box(-0.5,0.14,-0.5,w+1.0,0.12,0.58,"obra2")
	box(-0.4,0.26,-0.42,w+0.8,0.5,0.32,"obra")
	box(-0.46,0.76,-0.46,w+0.92,0.09,0.4,"obra2")
	home()
	var m := (a+b)*0.5
	var turn := -(b-a).angle()
	solid(Vector3(m.x+0.2,y-1.4,m.y),Vector3(w+0.8,4.6,0.5),turn)

# ---------------- guard rails ----------------
func _bionda(pts: PackedVector2Array,face_side := 1.0) -> void:
	home()
	for i in pts.size()-1:
		var a := pts[i]
		var b := pts[i+1]
		var parts := maxi(1,roundi(a.distance_to(b)/4.0))
		for k in parts:
			var p := a.lerp(b,float(k)/parts)
			var q := a.lerp(b,float(k+1)/parts)
			var v := (q-p).normalized()
			v = Vector2(-v.y,v.x)*face_side
			var out := Vector3(v.x,0,v.y)
			var p3 := MapData.at(p)
			var q3 := MapData.at(q)
			bar(p3+Vector3.UP*0.6,q3+Vector3.UP*0.6,0.022,0.31,0x9aa2a5)
			for h in [0.51,0.69]:
				bar(p3+Vector3.UP*h+out*0.03,q3+Vector3.UP*h+out*0.03,0.05,0.1,0xb3babc)
			var post := p3-out*0.075
			cbox(post+Vector3.UP*0.2,Vector3(0.09,1.1,0.09),0x8b9396)
			cbox(p3-out*0.02+Vector3.UP*0.6,Vector3(0.07,0.12,0.07),0xc98a2c if k%3==0 else 0x8b9396)
			var m := (p+q)*0.5
			solid(MapData.at(m,0.35),Vector3(p.distance_to(q)+0.03,1.1,0.14),-(q-p).angle())

func _biondas() -> void:
	for side in [-1.0,1.0]:
		var skew := -6.0 if side<0.0 else 6.0               # (the west side of the bridge starts further south)
		_bionda(eje(S0-108.0,S0-14.0+skew,side*6.86),-side)
		_bionda(eje(S0+12.9+skew*0.72,S0+92.0,side*6.86),-side)
	# along the track, between it and the water
	var pts := PackedVector2Array()
	for i in range(1,4):
		pts.append(CAMINO_AGUA[i])
	var line := PackedVector2Array([(CAMINO_AGUA[0] as Vector2).lerp(CAMINO_AGUA[1],0.2)])
	line.append_array(pts)
	line.append((CAMINO_AGUA[3] as Vector2).lerp(CAMINO_AGUA[4],0.22))
	var shifted := PackedVector2Array()
	for i in line.size():
		var before := (line[i]-line[i-1]).normalized() if i>0 else (line[1]-line[0]).normalized()
		var after := (line[i+1]-line[i]).normalized() if i<line.size()-1 else before
		var m := (before+after).normalized()
		shifted.append(line[i]+Vector2(m.y,-m.x)*(2.26/m.dot(after)))
	_bionda(shifted,1.0)

# ---------------- signs ----------------
## a post at p whose face looks along `look`; leaves the frame set, z out of the plate
func _poste(p: Vector2,look: Vector2,tall: float,wide := 0.0) -> void:
	home()
	solid(MapData.at(p,1.0),Vector3(0.12+wide,2.0,0.12),atan2(look.x,look.y))
	_xf = Transform3D(Basis(Vector3.UP,atan2(look.x,look.y)),MapData.at(p))
	for x in ([-wide/2,wide/2] if wide>0.0 else [0.0]):
		box(x-0.03,-0.4,-0.075,0.06,tall+0.4,0.06,0x868d90)

func _disco(y: float,r: float,rim: int,plate: int) -> void:
	slab(oval(0,y,r,r,24),0.02,0.03,rim)
	slab(oval(0,y,r*0.8,r*0.8,24),0.032,0.0,plate)
	var keep := _xf
	_xf = _xf*Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	slab(oval(0,y,r*0.98,r*0.98,24),0.012,0.0,0x8b9396)
	_xf = keep

func _senal(kind: String,p: Vector2,look: Vector2) -> void:
	_street_post(_draw_senal.bind(kind,p,look))

func _draw_senal(kind: String,p: Vector2,look: Vector2) -> void:
	match kind:
		"adelantar":
			_poste(p,look,2.5)
			_disco(2.15,0.42,0xc5352e,0xfffcf4)
			for x in [-0.15,0.15]:
				var hex := 0xc5352e if x<0.0 else 0x26262a
				cbox(Vector3(x,2.13,0.042),Vector3(0.21,0.09,0.012),hex)
				cbox(Vector3(x,2.2,0.042),Vector3(0.13,0.07,0.012),hex)
				for k in [-0.065,0.065]:
					cbox(Vector3(x+k,2.07,0.042),Vector3(0.045,0.05,0.012),hex)
		"setenta":
			_poste(p,look,2.5)
			_disco(2.15,0.42,0xc5352e,0xfffcf4)
			_sign("70",Vector3(0,2.15,0.045),96,0x1c1c1e,0.0046)
		"glorieta":
			_poste(p,look,2.4)
			var t := PackedVector2Array([Vector2(-0.48,1.78),Vector2(0,2.62),Vector2(0.48,1.78)])
			slab(t,0.02,0.03,0xc5352e)
			slab(PackedVector2Array([Vector2(-0.33,1.87),Vector2(0,2.45),Vector2(0.33,1.87)]),0.032,0.0,0xfffcf4)
			for k in 3:
				var a := TAU*k/3.0+0.3
				bar(Vector3(0.12*cos(a),2.05+0.12*sin(a),0.044),Vector3(0.12*cos(a+1.4),2.05+0.12*sin(a+1.4),0.044),0.04,0.012,0x1c1c1e)
			var keep := _xf
			_xf = _xf*Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
			slab(t,0.012,0.0,0x8b9396)
			_xf = keep
		"rio":
			_poste(p,look,1.95,1.1)
			box(-0.86,1.3,-0.01,1.72,0.78,0.03,0x8b9396)
			box(-0.86,1.3,0.02,1.72,0.78,0.012,0xfffcf4)
			box(-0.82,1.34,0.032,1.64,0.7,0.012,0x6b2f24)
			_sign("río",Vector3(0,1.86,0.058),64,0xfffcf4,0.0032)
			_sign("Amarguillo",Vector3(0,1.6,0.058),64,0xfffcf4,0.0042)
		"croquis":
			_poste(p,look,3.7,2.0)
			box(-1.5,1.75,-0.01,3.0,1.9,0.04,0x8b9396)
			box(-1.46,1.79,0.03,2.92,1.82,0.012,0x26262a)
			box(-1.42,1.83,0.042,2.84,1.74,0.012,0xfffcf4)
			for k in 16:
				var a := TAU*k/16.0
				var b := TAU*(k+1)/16.0
				bar(Vector3(0.32*cos(a),2.72+0.32*sin(a),0.062),Vector3(0.32*cos(b),2.72+0.32*sin(b),0.062),0.1,0.012,0x26262a)
			for d in [Vector2(0,-1),Vector2(1,0.12),Vector2(-1,0.2),Vector2(0.25,1)]:
				bar(Vector3(d.x*0.34,2.72+d.y*0.34,0.064),Vector3(d.x*(0.98 if d.y<0.9 and d.y>-0.9 else 0.72),2.72+d.y*0.74,0.064),0.1,0.012,0x26262a)

func _senales() -> void:
	var go: Vector2 = Cauce.D                        # (the way to the north-east)
	for row in [["adelantar",-31.0,7.7,-1.0],["adelantar",-31.0,-7.7,-1.0],["setenta",27.0,-7.7,1.0],["setenta",-46.0,7.7,-1.0],
			["rio",15.5,-8.1,1.0],["rio",-19.5,8.1,-1.0]]:
		_senal(row[0],Cauce.at(row[1],row[2]),go*float(row[3]))
	_senal("glorieta",eje(S0+51.0,S0+52.0,7.8)[0],-go)
	_senal("croquis",eje(S0+67.0,S0+68.0,8.6)[0],-go)
	home()

# ---------------- reeds and grass ----------------
## a clump of blades, one mesh; `heads`: the brown ones of the bulrush
static func _mata(blades: int,tall: float,spread: float,heads: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = blades*31+heads
	for i in blades:
		var a := TAU*i/blades+rng.randf()*0.5
		var foot := Vector3(cos(a),0,sin(a))*spread*rng.randf_range(0.1,1.0)
		var lean := Vector3(cos(a),0,sin(a))*tall*rng.randf_range(0.06,0.3)
		var h := tall*rng.randf_range(0.62,1.0)
		var side := Vector3(-sin(a),0,cos(a))*0.022*tall
		var mid := foot+lean*0.35+Vector3.UP*h*0.58
		var tip := foot+lean+Vector3.UP*h
		var shade := rng.randf_range(0.78,1.0)
		st.set_normal(Vector3(cos(a)*0.5,0.86,sin(a)*0.5).normalized())
		for v in [[foot-side,0.55],[mid-side*0.8,0.85],[foot+side,0.55],[foot+side,0.55],[mid-side*0.8,0.85],[mid+side*0.8,0.85],[mid-side*0.8,0.85],[tip,1.0],[mid+side*0.8,0.85]]:
			var c: float = v[1]*shade
			st.set_color(Color(c,c,c))
			st.add_vertex(v[0])
		if i<heads:
			var d := side.normalized()*0.035
			var up := (tip-mid).normalized()
			var lo := tip-up*0.1
			for w in [d,d.cross(up)]:
				for v in [lo-w,tip+up*0.16-w,lo+w,lo+w,tip+up*0.16-w,tip+up*0.16+w]:
					st.set_color(Color(0.42,0.27,0.18))
					st.add_vertex(v)
	return st.commit()

## `list`: [place, size, colour]; one MultiMesh every 40 m of stream, seen from near only
func _siembra(mesh: ArrayMesh,list: Array,far: float) -> void:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.metallic_specular = 0.0
	var blocks := {}
	for e in list:
		var k := Vector2i(floori(e[0].x/40.0),floori(e[0].z/40.0))
		if not blocks.has(k):
			blocks[k] = []
		blocks[k].append(e)
	for k in blocks:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = blocks[k].size()
		var mid := Vector3.ZERO
		for e in blocks[k]:
			mid += e[0]/blocks[k].size()
		for i in blocks[k].size():
			var e: Array = blocks[k][i]
			var b := Basis(Vector3.UP,e[0].x*7.3+e[0].z*3.1).scaled(Vector3(1.0,1.0+0.25*sin(e[0].x*5.0),1.0)*e[1])
			mm.set_instance_transform(i,Transform3D(b,e[0]-mid))
			mm.set_instance_color(i,e[2])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.position = mid
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		Parts._range(mi,far)

func _matas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1010
	var reeds := []
	var grass := []
	for table in [Cauce.OESTE,Cauce.ESTE]:
		var list := Cauce.rows(table)
		for i in list.size()-1:
			var a: PackedVector3Array = list[i][0]
			var b: PackedVector3Array = list[i+1][0]
			var x := (a[0].x+a[7].x)*0.5
			var ln := a[3].distance_to(b[3])
			# thick below the bridge and by the old one, thin and only at the edges elsewhere
			var thick := 0.35
			if x>560.0 and x<612.0:
				thick = 3.4
			elif x>612.0 and x<650.0 or x>690.0 and x<709.0 or x>500.0 and x<549.0:
				thick = 1.0
			for k in roundi(ln*thick*5.0):
				var f := rng.randf()
				var side := rng.randf()
				var j := 2 if side<0.5 else 4
				var g := rng.randf()
				if thick>2.0 and rng.randf()<0.42 and x<598.0:
					j = 3
					g = rng.randf_range(0.0,0.62) if rng.randf()<0.7 else rng.randf()
				var p: Vector3 = (a[j] as Vector3).lerp(a[j+1],g).lerp((b[j] as Vector3).lerp(b[j+1],g),f)
				reeds.append([_down(p)-Vector3.UP*0.05,rng.randf_range(0.7,1.15),REED[rng.randi()%4]*rng.randf_range(0.85,1.1)])
			for k in roundi(ln*3.4):
				var f := rng.randf()
				var j: int = [0,1,5,6][rng.randi()%4]
				if list[i][1 if j<2 else 2]:
					continue
				var g := rng.randf()
				var p: Vector3 = (a[j] as Vector3).lerp(a[j+1],g).lerp((b[j] as Vector3).lerp(b[j+1],g),f)
				grass.append([_down(p)-Vector3.UP*0.03,rng.randf_range(0.5,1.3),BLADE[rng.randi()%4]*rng.randf_range(0.85,1.15)])
	var ditch := Cauce.rows_acequia()
	for i in range(3,ditch.size()-1):
		for k in 9:
			var j := 1 if k<3 else 2
			var g := rng.randf()
			var p: Vector3 = (ditch[i][j] as Vector3).lerp(ditch[i][j+1],g).lerp((ditch[i+1][j] as Vector3).lerp(ditch[i+1][j+1],g),rng.randf())
			if j==1:
				reeds.append([_down(p)-Vector3.UP*0.05,rng.randf_range(0.35,0.6),REED[rng.randi()%4]])
			else:
				grass.append([_down(p)-Vector3.UP*0.03,rng.randf_range(0.5,1.2),BLADE[rng.randi()%4]])
	_siembra(_mata(11,2.0,0.42,4),reeds,130.0)
	_siembra(_mata(9,0.5,0.3,0),grass,75.0)
	# two grey willows in the bed, where the photo has them
	for row in [[408.0,1062.4,1.9],[472.0,1085.6,1.7]]:
		var q := Vector3(row[0],-23.7,row[1])
		for k in 5:
			var a := TAU*k/5.0
			bar(q,q+Vector3(cos(a)*0.9,1.5,sin(a)*0.9)*row[2]*0.7,0.09,0.09,0x6f6455)
			ball(q+Vector3(cos(a)*0.95,1.55+0.2*sin(k*2.0),sin(a)*0.95)*row[2]*0.7,row[2]*0.62,0x7f8a66 if k%2==0 else 0x8c9474,0.85,7,5)

# ---------------- the plot of the poplars ----------------
func _finca() -> void:
	_lay([Vector2(530.0,1165.0),Vector2(551.0,1171.5),Vector2(539.4,1204.0),Vector2(531.0,1201.5),Vector2(531.5,1183.0),Vector2(526.0,1181.0)],"camino",-0.14)
	_lay([Vector2(519.6,1168.8),Vector2(528.4,1161.8),Vector2(531.4,1165.6),Vector2(526.0,1180.0),Vector2(517.4,1175.4)],"camino",-0.13)
	var a: Vector2 = FINCA[0]
	var b: Vector2 = FINCA[1]
	# the front on the track: rendered walls under a course of tile, the owner's gate and the red one of the yard
	_run(a,a.lerp(b,0.22),9.0,_teja)
	_verja(a.lerp(b,0.22),a.lerp(b,0.4),0x26262a,true)
	_run(a.lerp(b,0.4),a.lerp(b,0.58),9.0,_teja)
	_verja(a.lerp(b,0.58),b,0x8c2f2a,false)
	# oleanders pressed against a wire fence, all along the poplars
	_run(b,FINCA[2],3.1,func(i: int,w: float) -> void:
		_red(i,w,{})
		_hedge(w,1.75+0.22*sin(i*1.7),0.95,"seto" if i%4!=1 else "seto2"))
	_run(FINCA[2],FINCA[3],9.0,func(_i: int,w: float) -> void: _tapia(0,w,1.15,"bloque",0x7d7a74))
	for i in range(3,FINCA.size()):
		var p: Vector2 = FINCA[i]
		var q: Vector2 = FINCA[(i+1)%FINCA.size()]
		if i==7:
			_run(p,q,3.4,func(k: int,w: float) -> void: _seto(k,w,1.8))
		else:
			_run(p,q,3.4,func(k: int,w: float) -> void:
				_base(w,0.5)
				_red(k,w,{}))
	_caseta_ladrillo()
	_caseta_bloque()

func _teja(_i: int,w: float) -> void:
	_tapia(0,w,2.0,"enfoscado",0x9a6a4c)
	var k := ceili(w/0.24)
	for j in k:
		bar(Vector3((j+0.5)*w/k,2.12,-0.2),Vector3((j+0.5)*w/k,2.12,0.2),0.13,0.09,0xa9714f if j%3 else 0x8f5d44)

## two leaves of plain bars; `porch`: a little tiled roof on two posts over it
func _verja(a: Vector2,b: Vector2,hex: int,porch: bool) -> void:
	_run(a,b,99.0,func(_i: int,w: float) -> void:
		box(-0.05,-0.4,-0.4,w+0.1,0.36,0.8,"grava")
		for x in [0.0,w-0.08]:
			box(x,-0.2,-0.04,0.08,2.3 if not porch else 2.75,0.08,hex)
		for y in [0.14,1.0,1.92]:
			box(0.08,y,-0.02,w-0.16,0.045,0.04,hex)
		box(w/2-0.03,0.1,-0.03,0.06,1.9,0.06,hex)
		var k := roundi(w/0.14)
		for j in range(1,k):
			box(j*w/k-0.009,0.14,-0.009,0.018,1.9,0.018,hex)
		if porch:
			box(-0.2,2.72,-0.35,w+0.4,0.07,0.7,0x4a3a2c)
			var m := ceili(w/0.24)
			for j in m:
				bar(Vector3((j+0.5)*w/m,2.83,-0.38),Vector3((j+0.5)*w/m,2.83,0.38),0.15,0.1,0xa9714f if j%3 else 0x8f5d44)
		else:
			for s in [0.0,1.0]:
				bar(Vector3(w/2+(s*2-1)*0.06,0.2,0),Vector3(w*s-(s*2-1)*0.12,1.9,0),0.035,0.03,hex))

## the brick shed and its old concrete water tank, in the corner by the bend of the track
func _caseta_ladrillo() -> void:
	var u := (FINCA[2]-FINCA[1] as Vector2).normalized()
	var o: Vector2 = FINCA[2]-u*3.9+Vector2(-u.y,u.x)*1.35
	var y := MapData.height(o)
	face(o,o+u,y)
	# (its front, z, looks into the plot; its back, to the track, is what is seen)
	box(0,-0.5,0,2.9,2.55,2.4,BRICK)
	for x in [-0.03,1.4,2.8]:
		box(x,-0.5,-0.03,0.13,2.6,0.05,"bloque")
	var t := Transform3D(Basis(Vector3.RIGHT,0.12),Vector3(1.45,2.2,1.2))
	tbox(t*Transform3D(Basis.from_scale(Vector3(3.3,0.07,2.9)),Vector3.ZERO),0x8f8d86)
	drum(Vector3(-1.05,-0.4,1.0),0.86,0.86,3.1,"bloque",14)
	ball(Vector3(-1.05,2.67,1.0),0.86,"bloque",0.4,14,6)
	home()
	var c := o+u*0.9+Vector2(-u.y,u.x)*1.2
	solid(MapData.at(c,1.0),Vector3(4.6,3.4,2.4),-u.angle())

## the grey block hut by the gate and the steel tank behind it
func _caseta_bloque() -> void:
	var o := Vector2(517.0,1177.0)
	var u := Vector2(0.96,0.28).normalized()
	var y := MapData.height(o)
	face(o,o+u,y)
	box(0,-0.5,0,3.4,2.45,2.2,"bloque")
	box(-0.2,1.95,-0.2,3.8,0.06,2.6,0xb9b9b2)
	box(2.35,0.0,2.2,0.8,1.8,0.04,0xe4e5e2)
	box(0,-0.1,2.2,2.2,0.45,0.03,0xb4623c)
	drum(Vector3(4.7,-0.3,1.0),0.95,0.95,2.9,0x9fa7a8,16)
	ball(Vector3(4.7,2.6,1.0),0.95,0x9fa7a8,0.32,16,6)
	home()
	var c := o+u*2.8+Vector2(-u.y,u.x)*1.05
	solid(MapData.at(c,1.0),Vector3(5.7,3.4,2.2),-u.angle())
