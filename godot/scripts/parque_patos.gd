extends "res://scripts/obra.gd"
## Camino Viejo de Tembleque. Map paths, present-day gates and pre-2017 pond.
const GATE := Vector2(-14.8,-1495.8)
const LAKE := Vector2(-171.82,-1485.28)
const GREEN := 0x185141
const TIMBER := 0x75472e
const HONEY := 0xbd8048
var lake
var picnic_seats: Array[Dictionary] = []

static func replace_tree(t) -> bool:
	# Two map symbols coincide with the roof and the middle sand court.
	return MapData.town=="" and ((absf(t[0]+45.7)<0.05 and absf(t[1]+1562.4)<0.05) or (absf(t[0]+188.2)<0.05 and absf(t[1]+1521.2)<0.05))

func build(world) -> void:
	W = world
	name = "ParquePatos"
	position = MapData.at(Vector2(-105,-1508))
	level = position.y
	set_meta("landscaped_outdoors",true)
	W.add_child(self)
	_mats["hedge"] = W._tmat(0x60803b,"leaf",1.17)
	_mats["sand"] = W._tmat(0xf6daab,"tierra",3.0)
	_mats["ivy"] = W._tmat(0x528540,"leaf",1.45)
	_edges()
	_entry()
	_commit()
	_picnic()
	_playground()
	_commit()
	_gazebo()
	_garden()
	_commit()
	_plant()
	_furniture()
	lake = preload("res://scripts/estanque_patos.gd").new()
	lake.build(W,LAKE)

func _p(point: Vector2, h := 0.0) -> Vector3:
	return MapData.at(point,h)-position

func _frame(point: Vector2, turn := 0.0) -> void:
	_xf = Transform3D(Basis(Vector3.UP,turn),_p(point))

func _block(mid: Vector3, size: Vector3) -> void:
	solid(_xf * mid,size,_xf.basis.get_euler().y)

# Follow the fall towards the parking area, including at the gates.
func _row(a: Vector2, b: Vector2, height := 1.48, fence := false) -> void:
	home()
	var count := ceili(a.distance_to(b)/4.0)
	var dir := a.direction_to(b)
	var side := Vector3(dir.y,0,-dir.x)
	for i in count:
		var u := _p(a.lerp(b,float(i)/count))
		var v := _p(a.lerp(b,float(i+1)/count))
		var inset := side*0.49 if fence else Vector3.ZERO
		var lift := Vector3.UP*(height*0.5-0.16)
		bar(u+lift-inset,v+lift-inset,0.87,height+0.32,"hedge")
		solid((u+v)*0.5+lift-inset*0.65,Vector3(u.distance_to(v),height+0.38,1.14 if fence else 0.8),-dir.angle())
		if fence:
			bar(u+Vector3.UP*0.1,v+Vector3.UP*0.1,0.26,0.67,0xad7550)
			bar(u+Vector3.UP*0.44,v+Vector3.UP*0.44,0.33,0.095,0xe0bb8f)
			for h in [0.61,1.48]:
				bar(u+Vector3.UP*h,v+Vector3.UP*h,0.05,0.055,GREEN)
			var n := ceili(u.distance_to(v)/0.15)
			for j in n:
				var w := 0.075 if j==0 else 0.024
				cbox(u.lerp(v,float(j)/n)+Vector3.UP*1.06,Vector3(w,1.21,w),GREEN)
	if fence:
		cbox(_p(b,1.06),Vector3(0.075,1.21,0.075),GREEN)

func _edges() -> void:
	for pair in [[-1575.6,-1570],[-1565,-1497.92],[-1493.68,-1468.4],[-1461.8,-1455.4],[-1448.5,-1445.2]]:
		var a: float = pair[0]-GATE.y
		var b: float = pair[1]-GATE.y
		_row(GATE+Vector2(-a*0.13,a),GATE+Vector2(-b*0.13,b),1.81,true)
	for r in [
		[-4.43,-1575.6,-91,-1563],[-95.5,-1562.6,-104.5,-1561.1],
		[-109,-1559.8,-160.9,-1545],[-160.9,-1545,-195.8,-1539.7],
		[-195.8,-1539.7,-201.1,-1499.6],[-201.1,-1499.6,-202.9,-1467.1],
		[-202.9,-1467.1,-163,-1462.3],[-158.8,-1461.8,-21.38,-1445.2],
		[-89.5,-1559.1,-89.5,-1535],[-89.5,-1535,-83,-1527.4],
		[-83,-1527.4,-64,-1525.5],[-59.6,-1525,-38,-1522.45],[-34,-1522,-14.5,-1519.9],
		[-77.88,-1453.6,-75.1,-1478.65],[-75.1,-1478.65,-42,-1474.7],[-37.8,-1474.2,-19.2,-1472]]:
		_row(Vector2(r[0],r[1]),Vector2(r[2],r[3]))

func _entry() -> void:
	_frame(GATE,PI*0.5-0.129)
	for s in [-1,1]:
		cbox(Vector3(s*2.08,0.8,0),Vector3(0.15,1.93,0.15),GREEN)
		ball(Vector3(s*2.08,1.79,0),0.105,GREEN)
	cbox(Vector3(3.64,1.48,0.13),Vector3(2.93,0.78,0.05),0x212925)
	cbox(Vector3(3.64,1.48,0.16),Vector3(2.87,0.72,0.03),0xfff9e9)
	_text("PARQUE MUNICIPAL",Vector3(3.64,1.635,0.19),61,0x151d1a,0.0044)
	_text("ADOLFO SUÁREZ GONZÁLEZ",Vector3(3.64,1.335,0.19),51,0x151d1a,0.0041)
	cbox(Vector3(-3.16,1.27,0.14),Vector3(1.97,1.24,0.05),0xffd645)
	cbox(Vector3(-3.16,1.79,0.18),Vector3(1.98,0.24,0.04),GREEN)
	_text("PARQUE MUNICIPAL",Vector3(-3.16,1.79,0.21),40,0xffffff,0.0032)
	cbox(Vector3(-3.16,0.74,0.18),Vector3(1.98,0.2,0.04),GREEN)
	_text("¡CUIDÉMOSLO ENTRE TODOS!",Vector3(-3.16,0.74,0.21),29,0xffffff,0.003)
	for i in 5:
		var q := Vector3(-3.16+(i-2)*0.38,1.39,0.2)
		for j in 16:
			var a := Vector3.RIGHT.rotated(Vector3.BACK,j*PI/8)
			var b := a.rotated(Vector3.BACK,PI/8)
			tri(q,q+a*0.15,q+b*0.15,0xfffaeb,Vector3.BACK)
			quad(q+a*0.132,q+b*0.132,q+b*0.164,q+a*0.164,0xc7371f,Vector3.BACK)
		bar(q+Vector3(-0.109,0.109,0.032),q+Vector3(0.109,-0.109,0.032),0.022,0.029,0xc7371f)
		_text(["P","B","♫","!","M"][i],q+Vector3.BACK*0.01,41,0x332a1a,0.0038)
	cbox(Vector3(-3.16,0.998,0.18),Vector3(1.72,0.16,0.036),0xbf3824)
	_text("AVISO DE SANCIÓN",Vector3(-3.16,0.998,0.209),35,0xffffff,0.0032)
	cbox(Vector3(-4.51,1.21,0.13),Vector3(0.55,0.8,0.04),0x763981)
	_text("RESPETA\nEL\nENTORNO",Vector3(-4.51,1.21,0.16),26,0xffffff,0.0033)
	_frame(Vector2(-21.85,-1493.8),PI*0.5-0.46)
	for s in [-1,1]:
		cbox(Vector3(s,1.07,0),Vector3(0.14,2.52,0.16),TIMBER)
	cbox(Vector3(0,1.51,0),Vector3(2.1,1.29,0.11),TIMBER)
	cbox(Vector3(0,1.51,0.061),Vector3(1.84,1.1,0.02),0xf8e8bd)
	_text("PARQUE DE LOS PATOS",Vector3(0,1.93,0.092),40,GREEN,0.0033)
	for x in [-0.74,-0.41,-0.08,0.25,0.58]:
		for y in [1.21,1.61]:
			cbox(Vector3(x,y,0.08),Vector3(0.276,0.31,0.016),0x88af54)
	cbox(Vector3(-0.74,1.21,0.093),Vector3(0.13,0.26,0.01),0x348eae)
	for s in [-1,1]:
		bar(Vector3(-1.28,2.23,s*0.39),Vector3(1.28,2.23,s*0.39),0.83,0.11,TIMBER,-s*0.32)
	_block(Vector3(0,1,0),Vector3(2.15,2.36,0.23))
	home()
	for z in [-1525,-1519,-1510,-1502,-1495.8,-1489,-1482,-1476]:
		var pt := Vector2(GATE.x-(z-GATE.y)*0.13+(0.37 if z==-1495.8 else 1.24),z)
		ball(_p(pt,0.105),0.52,0xa48b71,0.74,7,4)
		solid(_p(pt,0.14),Vector3(0.7,0.56,0.65))

func _picnic() -> void:
	# Compacted earth between the tables follows the hillside.
	home()
	for i in 18:
		for j in 9:
			var a := _clearing(i,j)
			var b := _clearing(i+1,j)
			var c := _clearing(i+1,j+1)
			var d := _clearing(i,j+1)
			quad(a,b,c,d,"sand",Vector3.UP)
	_frame(Vector2(-44.5,-1561.4),0.12)
	box(-5.95,-0.47,-2.61,11.9,3.04,5.22,"white")
	box(-6.01,-0.46,-2.67,12.02,0.89,5.34,0xbc8253)
	_block(Vector3(0,1.14,0),Vector3(11.9,3.37,5.25))
	for s in [-1,1]:
		cbox(Vector3(1.13*s,1.05,2.68),Vector3(1.23,2.22,0.14),TIMBER)
		cbox(Vector3(1.13*s,1,2.765),Vector3(1.07,2.07,0.04),GREEN)
		ball(Vector3(0.75*s,1.02,2.825),0.06,0xddb34c)
		cbox(Vector3(3.88*s,1.63,2.66),Vector3(2.42,0.77,0.12),0x2d3f40)
		for j in 12:
			cbox(Vector3(3.88*s-1.11+j*0.2,1.63,2.76),Vector3(0.035,0.83,0.035),GREEN)
	_frame(Vector2(-44.5,-1561.4),0.12+PI/2)
	_hip(-2.61,2.61,-5.95,5.95,2.57,1.26,0.49,6.86)
	for v in [[-83,-1544,1.6],[-69.8,-1551,1.62],[-65.3,-1534,0.21],[-50,-1540,1.46],[-37,-1544,-0.35],[-30,-1556,1.4],[-25.6,-1532,0.08],[-57.2,-1555,0.29]]:
		_frame(Vector2(v[0],v[1]),v[2])
		for j in 5:
			cbox(Vector3(0,0.815,(j-2)*0.188),Vector3(2.52,0.088,0.177),HONEY)
		for s in [-1,1]:
			cbox(Vector3(s*0.88,0.365,0),Vector3(0.133,0.123,2),TIMBER)
			for k in [-1,1]:
				bar(Vector3(s*0.88,-0.19,k*0.83),Vector3(s*0.88,0.79,k*0.26),0.14,0.14,TIMBER)
				cbox(Vector3(0,0.47,s*0.84+k*0.1),Vector3(2.52,0.091,0.188),HONEY)
			var forward := Vector3(0,0,-s)
			seat(0,0.51,s*0.84,1.04,forward)
			var frame := transform * _xf
			var p := frame * Vector3(0,0.51,s*0.84)
			var f := frame.basis * forward
			picnic_seats.append({"p":Vector2(p.x,p.z),"h":atan2(f.x,f.z)})
		_block(Vector3(0,0.28,0),Vector3(2.46,0.93,1.96))

func _clearing(i: int, j: int) -> Vector3:
	var t := i/18.0
	var s := j/9.0
	var a := Vector2(-88,-1562).lerp(Vector2(-6.3,-1574),t)
	var b := Vector2(-88,-1534).lerp(Vector2(-14,-1521.3),t)
	return _p(a.lerp(b,s),-0.037)

func _playground() -> void:
	_frame(Vector2(-111,-1546))
	flat(PackedVector2Array([Vector2(-16,-4),Vector2(15,-9.6),Vector2(15,7.45),Vector2(-16,4.6)]),-0.057,"sand")
	_frame(Vector2(-120,-1547),0.9)
	for s in [-1,1]:
		for t in [-1,1]:
			cbox(Vector3(s*0.69,1.35,t*0.64),Vector3(0.14,3.22,0.14),HONEY)
		bar(Vector3(s*0.68,1.43,0.61),Vector3(s*0.68,0.28,3.32),0.125,0.38,0xf5b22f)
		cbox(Vector3(s*0.69,2.04,0),Vector3(0.14,0.62,1.25),0x2e9db5)
		bar(Vector3(0,3.61,0),Vector3(s*1.04,2.91,0),1.99,0.134,0xcf4836)
		bar(Vector3(s*0.46,-0.2,-1.47),Vector3(s*0.46,1.35,-0.59),0.1,0.1,0x378b77)
	for i in 5:
		cbox(Vector3(0,i*0.26,-1.35+i*0.15),Vector3(0.93,0.074,0.16),HONEY)
	cbox(Vector3(0,1.28,0),Vector3(1.45,0.15,1.45),0xbf7137)
	bar(Vector3(0,1.315,0.6),Vector3(0,0.14,3.28),1.36,0.09,0x309ec3)
	cbox(Vector3(0,0.14,3.56),Vector3(1.39,0.09,0.66),0x309ec3)
	_block(Vector3(0,0.66,-0.33),Vector3(1.43,1.78,2.12))
	_block(Vector3(0,0.36,2.24),Vector3(1.39,1.02,3.03))
	_frame(Vector2(-104,-1552),0.1)
	cbox(Vector3(0,2.4,0),Vector3(5,0.2,0.2),0xe25434)
	for s in [-1,1]:
		for k in [-1,1]:
			bar(Vector3(s*2.18,2.53,0),Vector3(s*2.18,-0.24,k*1.24),0.17,0.17,0x3497ab)
			bar(Vector3(s*1.01+k*0.34,2.41,0),Vector3(s*1.01+k*0.34,0.47,0),0.031,0.031,IRON)
		cbox(Vector3(s*1.01,0.48,0),Vector3(0.8,0.095,0.4),0xf7ba2c)
		_block(Vector3(s*2.18,0.72,0),Vector3(0.19,1.83,1.87))
		_block(Vector3(s*1.01,0.32,0),Vector3(0.73,0.66,0.4))
	_frame(Vector2(-108.5,-1543.4),-0.15)
	drum(Vector3(0,-0.2,0),0.38,0.28,0.8,0x378b77)
	bar(Vector3(-2,0.29,0),Vector3(2,0.97,0),0.3,0.17,0xf3b22e)
	for s in [-1,1]:
		cbox(Vector3(s*1.76,0.72+s*0.3,0),Vector3(0.58,0.12,0.49),0xd54d31)
		cbox(Vector3(s*1.29,0.85+s*0.22,0),Vector3(0.08,0.5,0.08),GREEN)
		cbox(Vector3(s*1.29,1.1+s*0.22,0),Vector3(0.09,0.085,0.54),GREEN)
	_block(Vector3(0,0.39,0),Vector3(3.97,0.78,0.37))
	home()
	for r in [[-126.7,-1549.6,-126.4,-1542],[-126.4,-1542,-116,-1541],[-111,-1540.5,-97,-1539.15],[-96,-1541,-96,-1555]]:
		var a := Vector2(r[0],r[1])
		var b := Vector2(r[2],r[3])
		var n := ceili(a.distance_to(b)/1.8)
		for i in n+1:
			cbox(_p(a.lerp(b,float(i)/n),0.31),Vector3(0.112,1.05,0.112),TIMBER)
		bar(_p(a,0.73),_p(b,0.73),0.13,0.1,HONEY)
		solid(_p((a+b)*0.5,0.3),Vector3(a.distance_to(b),1,0.15),-a.direction_to(b).angle())
	for p in [Vector2(-188.77,-1512.4),Vector2(-187.8,-1519.7),Vector2(-186.8,-1532.95)]:
		_frame(p,-0.1)
		box(-5.75,-0.26,-2.64,11.5,0.21,5.28,"sand")
		for s in [-1,1]:
			cbox(Vector3(s*5.74,-0.04,0),Vector3(0.14,0.25,5.4),TIMBER)
			cbox(Vector3(0,-0.04,s*2.68),Vector3(11.54,0.25,0.13),HONEY)

func _bench(p: Vector2, facing: Vector2) -> void:
	W.extra_props.append(["bench",p,atan2(facing.x,facing.y),0])

func _gazebo() -> void:
	const C := Vector2(-145.67,-1523.14)
	_frame(C)
	drum(Vector3(0,-0.23,0),7.36,7.36,0.223,"sand",36)
	for i in 12:
		var a := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*5.7
		var b := a.rotated(Vector3.UP,TAU/12)
		var up := Vector3.UP*3.1
		drum(a-Vector3.UP*0.2,0.27,0.24,0.63,"granite",8)
		drum(a,0.105,0.095,3.2,GREEN,8)
		_block(a+Vector3.UP*1.35,Vector3(0.35,3.45,0.35))
		bar(a+up,b+up,0.17,0.2,GREEN)
		bar(a+up,Vector3.UP*4.29,0.14,0.15,GREEN)
		for s: float in [0.34,0.68,0.97]:
			var h := Vector3.UP*(4.29-1.19*s)
			bar(a*s+h,b*s+h,0.14,0.12,GREEN)
			for k in 3:
				var p := a.lerp(b,k/3.0)*s+h
				ball(p,1.31 if s>0.5 else 1.12,"ivy" if k!=1 else 0x699640,0.42,8,4)
		for j in 5:
			ball(a.lerp(b,j/5.0)+up,0.55,"ivy",1.0+0.29*sin(i*8+j),7,4)
			if (i+j)%3==0:
				ball(a.lerp(b,j/5.0)*1.08+Vector3.UP*2.83,0.116,0xb18cc5,1.3,6,4)
		if i%3==0:
			var dir := Vector2(a.x+b.x,a.z+b.z).normalized()
			_bench(C+dir*4.83,-dir)

func _flowers(p: Vector3, color: int) -> void:
	ball(p,0.66,"ivy",0.76,8,4)
	for j in 7:
		var a := float(j)*2.399
		var q := p+Vector3(sin(a)*0.46,0.34+(j%3)*0.052,cos(a)*0.46)
		ball(q,0.134,color,0.86,6,4)
		ball(q+Vector3.UP*0.1,0.055,0xffd66a,0.54,5,3)

func _garden() -> void:
	const C := Vector2(-104.1,-1487)
	_frame(C)
	drum(Vector3(0,-0.23,0),6.8,6.8,0.223,"sand",36)
	drum(Vector3(0,-0.13,0),3.22,3.22,0.41,0xb69270,36)
	drum(Vector3(0,0.28,0),3.26,3.26,0.12,0xe7d2aa,36)
	drum(Vector3(0,0.4,0),3.01,3.01,0.1,0x775035,36)
	_block(Vector3(0,0.21,0),Vector3(4.69,0.67,4.69))
	for i in 16:
		var dir := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16)
		_flowers(dir*2.48+Vector3.UP*0.62,0xd64667 if i%2 else 0xfff0be)
		if i%4==0:
			var v := Vector2(dir.x,dir.z).rotated(0.49)
			_bench(C+v*5.87,-v)
	for i in 7:
		ball(Vector3.RIGHT.rotated(Vector3.UP,i*TAU/7)*1.29+Vector3.UP*0.85,0.88,"hedge",1.09,8,5)
	ball(Vector3.UP*1.47,1.06,"ivy",1.31)

func _plant() -> void:
	home()
	var trees := []
	var i := 0
	for p in [[-66,-1468],[-57,-1467],[-48,-1466],[-39,-1465],[-30,-1463.5],[-23,-1463],
		[-21.1,-1505],[-22.6,-1491.7],[-13,-1508],[-24,-1479],[-24,-1503],[-30,-1493],[-35,-1506],[-46,-1495],[-53,-1507],[-63,-1489],[-78,-1515],
		[-33,-1512],[-55,-1514],[-85,-1534.6],[-67,-1560],[-52,-1546],[-27,-1547],[-17,-1555],
		[-126,-1534],[-128,-1518],[-116.7,-1517],[-117,-1492],[-97,-1500],[-95,-1476],[-119,-1468],
		[-132,-1482],[-138,-1477],[-153,-1489],[-156,-1498],[-155,-1528],[-158,-1539],
		[-169,-1535],[-172,-1520],[-174,-1527],[-165,-1536],[-169,-1516],[-147,-1537],
		[-190,-1481],[-196,-1491],[-181.5,-1496.6],[-162.2,-1480],[-169,-1504.4],[-178.4,-1465.3]]:
		var v := Vector2(p[0],p[1])
		trees.append([v.x,v.y,3 if i%3!=1 else 0,1.08+0.19*sin(i*7.7),float(i)])
		if i>=6 and not (v.x<-160 and v.y>-1502):
			for j in 3:
				var pt := v+Vector2.from_angle(i+j*1.36)*1.24
				ball(_p(pt,0.19),0.97,"ivy" if j else 0x799a41,0.86,7,4)
		i += 1
	for v in [[-23,-1499.45],[-24,-1493.3],[-34,-1501.6],[-34,-1495.3],[-43,-1502.4],[-44,-1496.6],[-162.3,-1490.4],[-181.3,-1480],[-178.3,-1470],[-166,-1503],[-128,-1532],[-131,-1532]]:
		_flowers(_p(Vector2(v[0],v[1]),0.19),0xe95366 if v[0]<-50 else 0xffba39)
	# A gap between tamarisks on the western bank, opposite the reeds.
	for v in [[-182.27,-1489.73,1.08],[-181.36,-1490.16,0.93],[-181.02,-1488.67,0.83],[-180.91,-1489.43,0.59]]:
		ball(_p(Vector2(v[0],v[1]),v[2]*0.43),v[2]*0.82,"ivy",1.14,8,5)
	W.add_trees(trees)
	_commit()

func _furniture() -> void:
	for v in [[-30,-1500.4,0,1],[-47,-1497.3,0,-1],[-60,-1503.5,0,1],[-80,-1501.8,0,-1],
		[-104,-1506,0,-1],[-125,-1504.62,0.5,1],[-121,-1537,0,-1],[-108,-1535.7,0,-1],
		[-181.6,-1483.5,1,0],[-180.27,-1491,1,0.15],[-162.15,-1488,-1,0],[-162.15,-1482,-1,0],
		[-176,-1521,-1,0],[-179,-1532,-1,0]]:
		_bench(Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	for v in [[-22,-1494.32],[-52,-1502.8],[-84,-1502.6],[-62,-1533],[-121,-1535],[-154,-1511.5],[-181.7,-1481.9],[-162.8,-1494],[-111,-1480]]:
		W.extra_props.append(["bin",Vector2(v[0],v[1]),0,0])
	for v in [[-21.4,-1499.2],[-36,-1496.4],[-55,-1502.9],[-74,-1500.9],[-91,-1508.3],[-111,-1507.1],
		[-127,-1503.6],[-144,-1491],[-114,-1487],[-95,-1483],[-118,-1536],[-131,-1530],
		[-155,-1517],[-164,-1499],[-181.1,-1487.5],[-174,-1465.1],[-162.3,-1486.7],[-69,-1540],[-40,-1554],[-25,-1538]]:
		preload("res://scripts/farola_calle.gd").make(W,Vector2(v[0],v[1]))
