extends "res://scripts/variante_sur.gd"
## The road to the hermitage of Valdehierro, from the bridge of the stream up its bank and over to the bypass, and the
## bypass itself between its two roundabouts (second tour with Street View, fifth place; the user, 26 Dec 2026:
## «Puede seguir»). The game drew both with the town's chequered pavement and nothing else. From Street View
## (November 2024) and the IGN's aerial photo kept in tools/ign/sie_ancho.jpg:
##   the verges   trodden earth beside the asphalt, then dry grass; hard shoulders with a white line on the bypass
##   the rails    a galvanised guard rail along each side of the bank, before the bypass and after it
##   the trees    the tall one by the bridge, the big ones of both banks, the few loose in the field
##   the tracks   the one along the west foot of the bank, that turns off beside the bypass; the rusty gate of the field
##
## In the real place the road passes over the bypass on a bridge; here they cross on the level (MapData knows one height
## for each spot). The rails stand at the outer edge of the old pavement, not at the asphalt's: people walk there.
## Everything laid is a sheet under the ground one stands on, as the town's own (-0.18 to 0): no floor changes.

## the road's middle, south-westwards from the bridge, 7.5 m wide (map.json's own points)
const EJE_V := [Vector2(-528.7,497.9),Vector2(-559.4,548.7),Vector2(-595.9,616.6),Vector2(-624.8,678.1),Vector2(-649.7,739.3),
	Vector2(-662.7,782.2),Vector2(-668.6,807.7),Vector2(-681.7,864.3),Vector2(-683.7,887.1),Vector2(-694.3,1085.3),
	Vector2(-702.9,1262.9),Vector2(-710.1,1313.8),Vector2(-767.6,1493.2),Vector2(-845.9,1729.6)]
## the bypass, eastwards from the roundabout of Juan Carlos I, 10 m wide
const VARIANTE := [Vector2(-980,401),Vector2(-914,433),Vector2(-840,469),Vector2(-790,493),Vector2(-773.7,502.0),
	Vector2(-747.4,517.6),Vector2(-733.9,526.9),Vector2(-721.0,536.0),Vector2(-703.6,550.0),Vector2(-685.9,565.1),
	Vector2(-668.6,581.9),Vector2(-650.9,600.6),Vector2(-632.5,622.3),Vector2(-597.6,665.2),Vector2(-421.1,885.1),
	Vector2(-294.0,1042.6),Vector2(-269.7,1069.8),Vector2(-244.1,1094.5),Vector2(-230.4,1106.4),Vector2(-215.1,1118.3),
	Vector2(-200.2,1129.1),Vector2(-184.2,1140.2),Vector2(-70.0,1208.5),Vector2(-41.8,1224.3),Vector2(-30.1,1230.6),
	Vector2(-18.6,1236.8),Vector2(-3.2,1243.9),Vector2(13.4,1251.0),Vector2(29,1257),Vector2(43,1262),Vector2(60,1266),
	Vector2(76,1270),Vector2(91,1274),Vector2(104,1276),Vector2(123,1279),Vector2(143,1281)]
const CRUCE := Vector2(-610.9,648.8)          # where they cross
## the track of the west foot
const VEREDA := [Vector2(-536.6,502.4),Vector2(-546.8,511.8),Vector2(-556.9,523.8),Vector2(-566.9,540.0),Vector2(-580.0,558.1),
	Vector2(-593.8,574.4),Vector2(-600.0,583.1),Vector2(-605.0,598.8),Vector2(-611.9,608.1),Vector2(-620.0,611.9),
	Vector2(-628.8,610.0),Vector2(-637.5,602.5),Vector2(-650.0,588.1),Vector2(-663.8,572.5),Vector2(-680.0,555.0)]
## from the wing walls of the bridge to the first metres of the road; and the trodden gravel of its west side, by the start of the track
const ENTRADA := [Vector2(-523.0,489.3),Vector2(-527.0,495.1),Vector2(-528.7,497.9),Vector2(-530.0,500.0)]
const APARTADERO := [Vector2(3.0,5.7),Vector2(6.0,8.2),Vector2(12.0,9.3),Vector2(19.0,9.0),Vector2(25.0,7.4),Vector2(29.0,5.7)]
## tracks that come out onto the road: no grass across their mouths
const BOCAS := [Vector2(-683.7,887.1),Vector2(-694.3,1085.3),Vector2(-668.6,807.7),Vector2(-845.9,1729.6)]
## the stretch of the sheep pens (z 867 to 1185) is Texturas's (corrales.gd), who lays its verges: the same earth and width as
## here, at +0.02; these rise to meet them
const CORRALES := [402.3,720.8]
const FUERA_V := 5.5                          # the rails, out of the road's middle
## the rails of the road: [from, to, side (1 west, -1 east)]; each stops short of the bypass by itself
const TRAMOS := [[30.0,172.0,1],[37.0,172.0,-1],[296.0,172.0,1],[290.0,172.0,-1]]
## [along the road, out of its middle (+ west), kind, size, turn, how it is drawn up (wide, tall, lifted)]
const ARBOLES := [[14.3,-5.55,0,1.7,0.4,0.85,1.7,2.6],[38.0,-13.9,0,2.5,1.9,1.0,1.12,0.4],[43.5,7.3,0,1.9,3.1,1.0,1.1,0.3],
	[67.6,-7.4,0,1.5,0.9,1.0,1.0,0.0],[84.9,19.3,0,1.45,2.2,1.0,1.0,0.0],[104.0,12.9,0,2.0,4.0,1.0,1.0,0.0],
	[128.5,11.8,0,0.7,5.1,1.0,0.9,-0.3],[128.1,-11.5,0,0.8,1.2,1.0,0.9,-0.3],
	[201.8,8.5,0,1.6,0.2,1.0,1.0,0.0],[196.9,-17.7,0,0.9,2.7,1.0,1.0,0.0],[210.5,-7.8,0,0.8,3.6,1.0,0.9,-0.3],
	[124.1,79.4,0,1.5,4.4,1.0,1.0,0.0],
	[58.4,46.6,0,0.75,0.6,1.0,1.0,0.0],[53.6,43.7,0,0.7,1.5,1.0,1.0,0.0],[53.9,34.4,0,0.7,2.9,1.0,1.0,0.0],[53.5,28.3,0,0.85,3.8,1.0,1.0,0.0]]
## the field between the two tracks, by the bridge: its fence along the east one, and in it the rusty gate, one leaf fallen
## open against the grass and the way in between
const VERJA := [Vector2(-521.3,514.6),Vector2(-518.6,518.2),Vector2(-516.3,521.2),Vector2(-514.0,524.2),Vector2(-511.7,527.2),Vector2(-506.2,533.9),Vector2(-488.0,548.6)]
const HERRUMBRE := 0x8a3a2a
const PAJA_C := [Color(0.72,0.6,0.36),Color(0.64,0.53,0.31),Color(0.58,0.5,0.28),Color(0.5,0.47,0.25)]

var trees_put: Array = []                     # [x, z, kind, size, number in world.tree_info]
var rails: Array = []                         # [from, to] of each, as put

## the length of a line of points
static func largo(l: Array) -> float:
	var s := 0.0
	for i in l.size()-1:
		s += (l[i] as Vector2).distance_to(l[i+1])
	return s

## the line `l` between two distances along it, `off` metres to its right as one looks along it on the map (west, for the road)
static func linea(l: Array,s0: float,s1: float,off: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var s := 0.0
	for i in l.size()-1:
		var a: Vector2 = l[i]
		var b: Vector2 = l[i+1]
		var ln := a.distance_to(b)
		var u := (b-a)/ln
		var n := Vector2(-u.y,u.x)*off
		if s>=s0 and s<=s1:
			var before: Vector2 = (a-(l[i-1] as Vector2)).normalized() if i>0 else u
			var m := (before+u).normalized()
			out.append(a+Vector2(-m.y,m.x)*(off/maxf(0.5,m.dot(u))))
		if s0>s and s0<s+ln:
			out.append(a.lerp(b,(s0-s)/ln)+n)
		if s1>s and s1<s+ln or i==l.size()-2 and s1>=s+ln-0.001:
			out.append(a.lerp(b,minf(1.0,(s1-s)/ln))+n)
		s += ln
	return out

static func rc(s: float,off := 0.0) -> Vector2:
	return linea(EJE_V,s,s+0.01,off)[0]

static func a_la(l: Array,p: Vector2) -> float:
	var best := INF
	for i in l.size()-1:
		best = minf(best,Geometry2D.get_closest_point_to_segment(p,l[i],l[i+1]).distance_to(p))
	return best

func levanta(world) -> void:
	W = world
	name = "Valdehierro"
	set_meta("landscaped_outdoors",true)
	set_meta("weeds_by_ring",true)
	W.add_child(self)
	_paints()
	_mats["arcen_t"] = W._tmat(0x8f7c62,"tierra",2.7)
	_mats["rodada"] = W._tmat(0xb49d78,"tierra",2.6)
	_mats["paja"] = W._tmat(0xa8955f,"grass",2.3)
	_mats["vereda"] = W._tmat(0xc2a87f,"tierra",3.6)
	_margenes()
	_vereda()
	_quitamiedos()
	_puerta()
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
	_hierba()
	_arboles()

# ---------------- the ground ----------------
func _franja(l: Array,s0: float,s1: float,l0: float,l1: float,key,lift: float) -> void:
	var a := linea(l,s0,s1,l0)
	var b := linea(l,s0,s1,l1)
	for i in mini(a.size(),b.size())-1:
		_lay([a[i],a[i+1],b[i+1],b[i]],key,lift)

func _margenes() -> void:
	# neither benches, bins nor cars left at random along either road (props.gd still throws their dice)
	for l: Array in [EJE_V,VARIANTE]:
		for i in l.size()-1:
			var a: Vector2 = l[i]
			var parts := ceili(a.distance_to(l[i+1])/12.0)
			for k in parts:
				if l==EJE_V and en_corrales(a.lerp(l[i+1],(k+0.5)/parts)):
					continue
				W.sin_muebles.append(Rect2(a.lerp(l[i+1],(k+0.5)/parts),Vector2.ZERO).grow(9.0))
	var fin := largo(EJE_V)-3.0
	for side: float in [1.0,-1.0]:
		_franja(EJE_V,2.5,CORRALES[0]-6.0,side*3.6,side*5.85,"arcen_t",-0.02)
		_franja(EJE_V,CORRALES[1]+6.0,fin,side*3.6,side*5.85,"arcen_t",-0.02)
		for k: Array in [[6.0,3.0,3.6,-0.01],[3.0,0.0,3.74,0.01]]:
			_franja(EJE_V,CORRALES[0]-k[0],CORRALES[0]-k[1],side*k[2],side*5.85,"arcen_t",k[3])
			_franja(EJE_V,CORRALES[1]+k[1],CORRALES[1]+k[0],side*k[2],side*5.85,"arcen_t",k[3])
		_franja(ENTRADA,0.0,largo(ENTRADA),side*3.6,side*5.85,"arcen_t",-0.02)
		# the dry grass, its outer edge never straight; not over the tracks that run beside it at both ends of the bank
		var s := 24.0 if side>0.0 else 44.0
		var i := 0
		while s<fin-6.0:
			var e := s+6.0
			var mid := rc((s+e)*0.5)
			var shut := BOCAS.any(func(b: Vector2) -> bool: return b.distance_to(mid)<8.0)
			if s>(320.0 if side>0.0 else 310.0) and s<352.0:
				shut = true
			if e>float(CORRALES[0]) and s<float(CORRALES[1]):
				shut = true
			if not shut:
				var w0 := 6.6+0.45*sin(i*2.399)
				var w1 := 6.6+0.45*sin((i+1)*2.399)
				var a := rc(s,side*5.2)
				var b := rc(e,side*5.2)
				_lay([a,b,rc(e,side*w1),rc(s,side*w0)],"paja",-0.036)
			s = e
			i += 1
	# the bypass: its hard shoulders, their white lines (not across the road that crosses it), the earth beyond
	var total := largo(VARIANTE)
	for side: float in [1.0,-1.0]:
		_franja(VARIANTE,36.0,total-24.0,side*4.94,side*6.62,"arcen",-0.022)
		_franja(VARIANTE,36.0,total-24.0,side*6.3,side*7.7,"cuneta",-0.04)
		var c := s_cruce()
		_franja(VARIANTE,36.0,c-8.0,side*4.42,side*4.57,WORN,0.02)
		_franja(VARIANTE,c+8.0,total-24.0,side*4.42,side*4.57,WORN,0.02)

static func en_corrales(p: Vector2) -> bool:
	return p.y>867.0 and p.y<1185.0 and p.x>-745.0 and p.x<-633.0

static func s_cruce() -> float:
	var s := 0.0
	for i in VARIANTE.size()-1:
		var a: Vector2 = VARIANTE[i]
		var b: Vector2 = VARIANTE[i+1]
		var q := Geometry2D.get_closest_point_to_segment(CRUCE,a,b)
		if q.distance_to(CRUCE)<1.5:
			return s+a.distance_to(q)
		s += a.distance_to(b)
	return -1.0

func _vereda() -> void:
	var fin := largo(VEREDA)
	_franja(VEREDA,0.0,fin,-1.55,1.55,"vereda",-0.075)
	for side: float in [1.0,-1.0]:                 # (the two ruts, paler)
		_franja(VEREDA,3.0,fin,side*0.5,side*0.95,"rodada",-0.06)
	var ring := PackedVector2Array()
	for q: Vector2 in APARTADERO:
		ring.append(rc(q.x,q.y))
	_lay(Array(ring),"vereda",-0.045)
	W.street_plots.append({"id":"valdehierro_apartadero","cleared":ring})
	# (matojos.gd keeps the dry plants off what is told as `cleared`)
	var a := linea(VEREDA,0.0,fin,2.0)
	var b := linea(VEREDA,0.0,fin,-2.0)
	b.reverse()
	a.append_array(b)
	W.street_plots.append({"id":"valdehierro","cleared":a})

# ---------------- the rails ----------------
func _quitamiedos() -> void:
	for t: Array in TRAMOS:
		var off := FUERA_V*float(t[2])
		var s0: float = t[0]
		var s1: float = t[1]
		var way := signf(s1-s0)
		var s := s0
		while (s1-s)*way>0.0 and a_la(VARIANTE,rc(s+way,off))>8.6:      # (short of the bypass and its shoulder)
			s += way
		var pts := linea(EJE_V,minf(s0,s),maxf(s0,s),off)
		_bionda(pts,-signf(off))
		rails.append([minf(s0,s),maxf(s0,s),off])
		# its two ends, bent down into the ground
		home()
		for q: Array in [[pts[0],pts[1]],[pts[-1],pts[-2]]]:
			var d: Vector2 = ((q[0] as Vector2)-(q[1] as Vector2)).normalized()
			bar(MapData.at(q[0],0.6),MapData.at((q[0] as Vector2)+d*2.2,-0.05),0.03,0.3,0xa6adaf)
	# the low kerb of old concrete at the foot of the east one
	home()
	for r: Array in rails:
		if float(r[2])<0.0:
			var line := linea(EJE_V,r[0],r[1],r[2]+0.28)
			for i in line.size()-1:
				var n := maxi(1,ceili(line[i].distance_to(line[i+1])/4.0))
				for k in n:
					bar(MapData.at(line[i].lerp(line[i+1],float(k)/n),0.0),MapData.at(line[i].lerp(line[i+1],float(k+1)/n),0.0),0.14,0.13,0x8f7a62)

# ---------------- the field's fence and its rusty gate ----------------
func _hoja(a: Vector2,b: Vector2) -> void:
	var y := MapData.height((a+b)*0.5)
	var w := face(a,b,y)
	box(0,0.12,-0.025,w,1.62,0.05,HERRUMBRE)
	for k in 5:                                    # (the frame, and what the paint has lost)
		box(w*k/4.0-0.03,0.1,-0.045,0.06,1.68,0.09,0x5b2a20)
	box(0,1.7,-0.045,w,0.06,0.09,0x5b2a20)
	box(0,0.85,-0.04,w,0.05,0.08,0x5b2a20)
	for q: Array in [[0.12,0.3,0.34,0.4],[0.55,1.0,0.3,0.5],[0.7,0.2,0.22,0.3]]:
		for z: float in [0.028,-0.036]:
			box(w*float(q[0]),q[1],z,w*float(q[2]),q[3],0.008,0xa0674c)
	for x: float in [-0.06,w-0.02]:
		box(x,-0.4,-0.06,0.09,2.35,0.12,0x4e3a34)
	home()
	var m := (a+b)*0.5
	solid(Vector3(m.x,y+0.9,m.y),Vector3(w+0.1,1.9,0.16),-(b-a).angle())

func _puerta() -> void:
	_hoja(VERJA[1],VERJA[2])
	_hoja(VERJA[3],VERJA[4])
	home()
	for r: Array in [[VERJA[0],VERJA[1]],[VERJA[4],VERJA[5]],[VERJA[5],VERJA[6]]]:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var n := maxi(1,ceili(a.distance_to(b)/4.0))
		for k in n+1:
			var p := a.lerp(b,float(k)/n)
			cbox(MapData.at(p,0.45),Vector3(0.07,1.7,0.07),0x8d8a80)
		for k in n:
			var p := a.lerp(b,float(k)/n)
			var q := a.lerp(b,float(k+1)/n)
			var keep := _tools
			_tools = fine
			for h: float in [0.35,0.75,1.15]:
				bar(MapData.at(p,h),MapData.at(q,h),0.014,0.014,0x77787a)
			_tools = keep
			solid(MapData.at((p+q)*0.5,0.6),Vector3(p.distance_to(q)+0.04,1.5,0.1),-(q-p).angle())

# ---------------- grass and trees ----------------
func _hierba() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1726
	var list := []
	for r: Array in rails:
		for k in roundi((float(r[1])-float(r[0]))*3.2):
			var off: float = float(r[2])+signf(r[2])*(0.12+pow(rng.randf(),1.6)*2.6)
			var p := rc(rng.randf_range(r[0],r[1]),off)
			if a_la(VEREDA,p)<2.0 or MapData.road_edge_dist(p)<1.5:       # (the tracks are roads of the map too)
				continue
			list.append([MapData.at(p,-0.12),rng.randf_range(0.6,1.5),PAJA_C[rng.randi()%4]*rng.randf_range(0.85,1.12)])
	# at the feet of the big trees and of the gate
	for t: Array in ARBOLES.slice(0,6):
		for k in 16:
			var p := rc(t[0],t[1])+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(0.5,1.9)
			if a_la(VEREDA,p)<1.7 or MapData.road_edge_dist(p)<0.5:
				continue
			list.append([MapData.at(p,-0.12),rng.randf_range(0.5,1.2),PAJA_C[rng.randi()%4]])
	for i in VERJA.size()-1:
		if i==2:
			continue
		for k in 14:
			var p: Vector2 = (VERJA[i] as Vector2).lerp(VERJA[i+1],rng.randf())+Vector2(rng.randf_range(-0.4,0.4),rng.randf_range(-0.4,0.4))
			list.append([MapData.at(p,-0.14),rng.randf_range(0.6,1.4),PAJA_C[rng.randi()%4]])
	_siembra(_mata(9,0.5,0.3,0),list,75.0)

func _arboles() -> void:
	var rows := []
	for t: Array in ARBOLES:
		var p := rc(t[0],t[1])
		rows.append([p.x,p.y,t[2],t[3],t[4]])
	var first: int = W.tree_info.size()
	W.add_trees(rows)
	for i in rows.size():
		var t: Array = ARBOLES[i]
		if float(t[5])!=1.0 or float(t[6])!=1.0:
			_stretch(W,first+i,rows[i],Vector3(t[5],t[6],t[5]),t[7])
		trees_put.append([rows[i][0],rows[i][1],t[2],t[3],first+i])
