extends "res://scripts/rampa_patio.gd"
## El vuelo de las Aspas. The old dirt road remains the low route.
## Heights are world elevations. The only gap is directly over that road.
const Turleque := preload("res://scripts/turleque.gd")
const ID := "vuelo_aspas"
const LIP := Vector2(-669.55,-752.78)
const F := Vector2(.5881717,-.8087361)
const RIGHT := Vector2(-F.y,F.x)
const RUN := 6.4
const HALF := 3.8
const BASE := 32.08
const RISE := .76
const AIR := 6.2
const LAND := 10.1
const STEEL := 0x484b47
const ZINC := 0x919ca1
const TRIM := 0xc3c6be
var skirt := PackedVector3Array()
var climb: Array[Vector2] = []
var descent: Array[Vector2] = []

# Baked footprint anchors. Leave the walls at street level in place, but
# remove the extra collision above the sheds, the little store and its pier.
static func wall_cap(p: Vector2) -> float:
	if p.x< -704 or p.x> -655 or p.y< -794 or p.y> -746:
		return INF
	if p.distance_squared_to(Vector2(-703.55,-746.69))<.01:
		return 30.87
	if p.distance_squared_to(Vector2(-660.66,-792.96))<.01:
		return 27.72
	if p.distance_squared_to(Vector2(-656.15,-763.61))<.01:
		return 26.78
	if p.distance_squared_to(Vector2(-666.11,-760.15))<.01:
		return 26.29
	return INF

func build(owner_props) -> void:
	props = owner_props
	W = props.world
	name = "VueloAspas"
	props.add_child(self)
	_mats["paja"] = W._tmat(0xc69b56,"tierra",1.3)
	_mats["trigo"] = W._tmat(0xd7b569,"tierra",1.6)
	_mats["tierra"] = W._tmat(0xb49b77,"tierra",3.1)
	_mats["arena"] = W._tmat(0xbfaa86,"tierra",2.3)
	_mats["chapa"] = W._tmat(0x9ca5a6,"asphalt",2.35)
	_mats["marca"] = W._tmat(0x86745e,"tierra",2.3)
	home()
	var gate := Turleque.aspas_gate(Turleque.route())
	_approach()
	_reception((gate[0]+gate[1])*.5)
	_details()
	_store()
	_collision(skirt,Vector3.ZERO,0).get_child(0).shape.backface_collision = true
	skirt.clear()
	_commit()
	_door(gate[0],gate[1])
	_air_flower(ID,LIP+F*AIR,BASE+RISE-.27)

# Cross sections share the same vertices for tyre rays, walking and metal
# sheets. On the farm side they spread into the earth around the foot.
func _row(p: Vector2,axis: Vector2,y: float,half: float) -> PackedVector3Array:
	var n := Vector3(-axis.y,0,axis.x)
	var q := Vector3(p.x,y,p.y)
	return PackedVector3Array([q-n*half,q+n*half])

func _join(prev: PackedVector3Array,row: PackedVector3Array,key,faces: PackedVector3Array) -> void:
	_facet(prev[0],prev[1],row[1],key,faces)
	_facet(prev[0],row[1],row[0],key,faces)

func _side(a: Vector3,b: Vector3,out: Vector3,key) -> void:
	var c := Vector3(b.x,20,b.z)
	var d := Vector3(a.x,20,a.z)
	quad(a,b,c,d,key,out)
	skirt.append_array(PackedVector3Array([a,b,c,a,c,d]))

func _approach() -> void:
	var road := Vector2(-693.0,-692.3)
	var back := LIP-F*32.0
	var rows := []
	for i in 12:
		var u := i/12.0
		var p := road.bezier_interpolate(Vector2(-699.4,-704.6),back-F*11,back,u)
		rows.append([p,lerpf(25.28,29.88,u*u*(1.9-.9*u))])
	for pair in [[32.0,29.88],[24.0,31.25],[19.0,31.94],[14.5,BASE],[RUN,BASE],[0.,BASE+RISE]]:
		rows.append([LIP-F*pair[0],pair[1]])
	var bed := PackedVector3Array()
	var wedge := PackedVector3Array()
	var prev := PackedVector3Array()
	var skirts := PackedVector3Array()
	for i in rows.size():
		var p: Vector2 = rows[i][0]
		var f: Vector2 = F if i>=12 else (rows[i+1][0]-rows[maxi(0,i-1)][0]).normalized()
		climb.append(p)
		var row := _row(p,f,rows[i][1],HALF)
		if i>0:
			_join(prev,row,"arena" if i<=13 else "chapa",wedge if i==rows.size()-1 else bed)
		for j in 2:
			var n := Vector2(-f.y,f.x)*(2*j-1)
			if i<=13:
				var foot := MapData.at(p+n*(HALF+minf(i*.45,3.8)),-.24)
				if i>0:
					_join(PackedVector3Array([prev[j],skirts[j]]),PackedVector3Array([row[j],foot]),"tierra",bed)
				else:
					skirts.append(foot)
				skirts[j]=foot
			elif i==14:
				_side(prev[j],row[j],Vector3(n.x,0,n.y),"hormigon")
		prev = row
	var mid := LIP-F*(RUN*.5)
	var origin := Vector3(mid.x,BASE,mid.y)
	var yaw := atan2(F.x,F.y)
	_collision(bed,origin,yaw)
	var launch := _collision(wedge,origin,yaw)
	props.ramps.append({"p":mid,"h":yaw,"width":HALF*2,"length":RUN,"height":RISE,"body":launch,"aspas":true})

func _reception(exit: Vector2) -> void:
	var rows := []
	for q in [[LAND,29.03],[15.0,29.36],[21.0,29.73]]:
		rows.append([LIP+F*q[0],q[1],5.55])
	var a := LIP+F*21.0
	var b := Vector2(-641,-779)
	for i in range(1,10):
		var u := i/9.0
		rows.append([a.bezier_interpolate(a+F*9,b-Vector2(7.5,0),b,u),29.73,5.55])
	var end := exit-Vector2(1.55,3.75)
	for i in range(1,14):
		var u := i/13.0
		var p := b.bezier_interpolate(b+Vector2(12,0),end-Vector2(4,11),end,u)
		var fall := u*u*(2.03-1.03*u)
		rows.append([p,lerpf(29.73,22.26,fall),lerpf(5.55,2.52,smoothstep(.15,.92,u))])
	rows.append([exit,MapData.height(exit)-.15,2.57])
	var faces := PackedVector3Array()
	var prev := PackedVector3Array()
	for i in rows.size():
		var p: Vector2 = rows[i][0]
		var axis: Vector2 = (rows[mini(i+1,rows.size()-1)][0]-rows[maxi(i-1,0)][0]).normalized()
		var row := _row(p,axis,rows[i][1],rows[i][2])
		descent.append(p)
		if i>0:
			_join(prev,row,"chapa" if i<=11 else "hormigon",faces)
			for j in 2:
				var n := Vector3(-axis.y,0,axis.x)*(2*j-1)
				_side(prev[j],row[j],n,"hormigon" if i>11 else "chapa")
				_cladding(prev[j],row[j],n)
				if i<23:
					_rim(prev[j],row[j],j==0)
				if i>11:
					bar(prev[j]-Vector3.UP*.38,row[j]-Vector3.UP*.38,.10,.53,0x928779)
			if i<=11:
				for j in 17:
					var v := (j+.5)/17
					bar(prev[0].lerp(prev[1],v),row[0].lerp(row[1],v),.042,.036,0x7d8c91)
			else:
				bar(row[0],row[1],.035,.023,0x736962)
		else:
			_side(row[0],row[1],-Vector3(F.x,0,F.y),"hormigon")
			bar(row[0]-Vector3.UP*.47,row[1]-Vector3.UP*.47,.11,.95,ZINC)
			bar(row[0],row[1],.17,.085,TRIM)
		prev=row
	_collision(faces,Vector3(LIP.x,BASE,LIP.y),atan2(F.x,F.y))

# Bundles of straw tied in blue twine, recycled railway sleepers and
# patchwork sheets. Only the working surfaces receive tyre wear.
func _bales(p: Vector2,axis: Vector2,count: int) -> void:
	var y := MapData.height(p)-.22
	face(p,p+axis)
	for i in count:
		var x := -.97+.045*sin(i*3+.4)
		var dy := y+.827*i
		var straw := "trigo" if i%2 else "paja"
		box(x,dy,0,1.94,.816,1.14,straw)
		for j in 4:
			var line := x+.21+j*.5
			box(line,dy,-.012,.025,.83,1.165,0x597366)
		for j in 5:
			var end := dy+.127+j*.143
			box(x-.006,end,.015,.013,.022,.92,0xb38a43)
			box(x+.097,end+.026,1.14,.91,.023,.013,0xb28b47)
	solid(_xf*Vector3(0,y+.4135*count,.57),Vector3(1.94,.827*count,1.14),_xf.basis.get_euler().y)
	home()

func _rim(a: Vector3,b: Vector3,outside: bool) -> void:
	var d := b-a
	var n := maxi(1,ceili(d.length()/2.9))
	var cap := Vector3.UP*.66
	bar(a-Vector3.UP*.07,b-Vector3.UP*.07,.16,.28,IRON_EDGE)
	bar(a+cap,b+cap,.083,.087,TRIM)
	for j in n:
		var p := a.lerp(b,float(j)/n)
		bar(p-Vector3.UP*.14,p+cap,.084,.085,STEEL)
	if outside:
		bar(a+Vector3.UP*.37,b+Vector3.UP*.37,.085,.29,0x9ca6a6)
		for j in n:
			var p := a.lerp(b,float(j)/n)+Vector3.UP*.37
			bar(p,p+d*(.28/n),.10,.28,0x985434)
	# A single hull follows the gradient along the entire rail.
	var side := Vector3(-d.z,0,d.x).normalized()*.075
	var hull := []
	for p in [a,b]:
		for s in [-side,side]:
			hull.append(p+s+Vector3.UP*.68)
			hull.append(p+s-Vector3.UP*.15)
	_hull(hull)

const IRON_EDGE := 0x5f6869

# Behind the farm wall a lower store squares off the bend. Its own roof
# stays below the steelwork, even at the start of the sloping loading bay.
func _store() -> void:
	const TOP := 26.56
	const X := -656.0
	const Z := -788.0
	var dims := Vector3(24,TOP-21,18)
	box(X,21,Z,dims.x,dims.y,dims.z,"brick")
	solid(Vector3(X,21,Z)+dims*.5,dims)
	var roof := PackedVector2Array([Vector2(X,Z),Vector2(X+24,Z),Vector2(X+24,Z+18),Vector2(X,Z+18)])
	MapData.decks.append(_poly_deck(roof,TOP))
	flat(roof,TOP+.005,"chapa")
	for i in 5:
		var x := X+6*i
		box(x-.1,21,Z-.1,.2,TOP-21,.24,"hormigon")
		if i<4:
			box(x+1.87,TOP+.007,Z+.22,.86,.025,4.7,TRIM)
			box(x+.69,TOP-1.09,Z-.045,4.62,.56,.06,STEEL)
			for j in 5:
				box(x+.75+.9*j,TOP-1.04,Z-.06,.85,.46,.03,0x849b9e)
	for dz in [-.08,17.92]:
		box(X-.1,TOP-.19,Z+dz,24.2,.19,.16,TRIM)
	box(X+23.95,TOP-.19,Z,.16,.19,18,TRIM)
	# Ribbed feed bins, inspection rings and the auger to the store.
	for i in 2:
		var q := Vector3(-629.4+i*3.35,23.8,-786.2+i*3.03)
		for j in 4:
			var base := q+Vector3((j%2-.5)*2.25,0,(j/2-.5)*2.25)
			bar(base-Vector3.UP*2.7,base+Vector3.UP*1.04,.18,.18,STEEL)
		drum(q,.26,1.81,1.07,0x8b908c,16)
		drum(q+Vector3.UP*1.07,1.81,1.81,3.8,TRIM,16)
		for j in 6:
			drum(q+Vector3.UP*(1.07+j*.75),1.85,1.85,.075,ZINC,16)
		drum(q+Vector3.UP*4.87,1.88,.41,.81,ZINC,16)
		drum(q+Vector3.UP*5.68,.46,.46,.15,STEEL,12)
		var hull := []
		for j in 12:
			var edge := q+Vector3(1.81,0,0).rotated(Vector3.UP,j*TAU/12)
			hull.append(edge-Vector3.UP*2.7)
			hull.append(edge+Vector3.UP*4.89)
		_hull(hull)
		bar(q+Vector3.UP*5.9,Vector3(-633,TOP,-786.6+i*1.2),.21,.23,STEEL)
	_bales(Vector2(-642,-767.6),Vector2.RIGHT,3)
	_bales(Vector2(-644.04,-767.6),Vector2.RIGHT,2)
	_bales(Vector2(-619.4,-764.7),Vector2(1,.17),2)
	_bales(Vector2(-617.33,-764.36),Vector2(1,.17),1)

func _cladding(a: Vector3,b: Vector3,normal: Vector3) -> void:
	var y := Vector3.UP
	var low := minf(a.y,b.y)
	if low<23.5:
		return
	var d := a+normal*.075
	bar(d,d-y*(a.y-21),.22,.21,"hormigon")
	bar(a-y*.87,b-y*.87,.13,.10,STEEL)
	if low<26.8:
		return
	var count := ceili(a.distance_to(b)/.52)
	var e := normal*.045-y*.91
	quad(a+e,b+e,b+e-y*.48,a+e-y*.48,STEEL,normal)
	for j in count:
		var p := a.lerp(b,(j+.5)/count)+normal*.035
		bar(p-y*.17,p-y*.86,.062,.062,TRIM)
		bar(p+e,p+e-y*.49,.04,.04,ZINC)

func _details() -> void:
	_wheel_marks([Vector2(-690,-686)]+climb.slice(0,14))
	_wheel_marks([descent[17],descent[20],descent[23],descent[25],Vector2(-617,-749.8)])
	_bales(Vector2(-688.95,-699.5),Vector2(.14,-1),2)
	_bales(Vector2(-688.61,-701.6),Vector2(.14,-1),3)
	_bales(Vector2(-688.4,-703.72),Vector2(.14,-1),2)
	_bales(Vector2(-684,-710),Vector2(1,-1),2)
	_bales(Vector2(-682.45,-711.56),Vector2(1,-1),2)
	_bales(Vector2(-702.4,-706.8),Vector2(.23,1),2)
	_bales(Vector2(-701.8,-704.7),Vector2(.23,1),1)
	for j in range(5,13):
		var n := climb[j-1].direction_to(climb[j+1]).orthogonal()
		for s: int in [-1,1]:
			var p := climb[j]+n*(s*3.47)
			var q := Vector3(p.x,MapData.foot(p)-.19,p.y)
			bar(q,q+Vector3.UP*.85,.14,.15,0x705038)
			bar(q+Vector3.UP*.70,q+Vector3.UP*.81,.162,.166,0xe1c7a6)
			if j<12:
				var p2 := climb[j+1]+n*(s*3.47)
				bar(q+Vector3.UP*.31,Vector3(p2.x,MapData.foot(p2)+.12,p2.y),.11,.22,0x89654b)
	var prev := PackedVector3Array()
	for d in [24.,19.,14.5,RUN,0.]:
		var y := BASE+RISE if d==0 else (31.25 if d==24 else (31.94 if d==19 else BASE))
		var row := _row(LIP-F*d,F,y,HALF)
		if not prev.is_empty():
			for j in 2:
				_rim(prev[j],row[j],false)
				bar(prev[j]-Vector3.UP*.54,row[j]-Vector3.UP*.54,.14,.94,ZINC)
			for j in 19:
				var u := (j+.5)/19
				var a := prev[0].lerp(prev[1],u)
				var b := row[0].lerp(row[1],u)
				bar(a,b,.055,.048,0x7d8c91)
			bar(prev[0],prev[1],.075,.044,TRIM)
		prev=row
	bar(prev[0]-Vector3.UP*.85,prev[1]-Vector3.UP*.85,.18,1.68,ZINC)
	bar(prev[0],prev[1],.164,.09,TRIM)
	for s: float in [-1.,1.]:
		var q := LIP+RIGHT*3.71*s
		var edge := Vector3(q.x,BASE+RISE,q.y)
		for j in 4:
			bar(edge+Vector3.UP*(.24*j),edge+Vector3.UP*(.24*j+.24),.135,.135,0xb05634 if j%2 else 0xe7d8b8)


func _door(a: Vector2,b: Vector2) -> void:
	var w := face(a,b)
	var y := minf(MapData.height(a),MapData.height(b))
	var h := 2.45+absf(MapData.height(a)-MapData.height(b))
	var rail := _xf.basis
	var centre := _xf*Vector3(w*.5,y-.12,-.39)
	for x in [-.24,w]:
		box(x,y-.55,-.33,.24,h+.62,.45,"hormigon")
		box(x-.04,y+h+.07,-.38,.32,.09,.55,0xad8064)
	home()
	_commit()
	_sliding_gate(rail,centre,w,h,0x686f69,0x545e5d,STEEL)

func _physics_process(dt: float) -> void:
	var g = props.game
	if g.player==null:
		return
	var car = g.in_car
	var pos: Vector3 = g.player.global_position if car==null else car.global_position
	if (pos.x< -710 or pos.x> -590 or pos.z< -805 or pos.z> -700) and not race_open and gates[0].slide==0:
		reveal.hide()
		return
	var p := Vector2(pos.x,pos.z)
	_slide(gates[0],p,car,dt)
	_check_air_flower(g,car,pos,p,LIP,F,AIR,"aspas")

