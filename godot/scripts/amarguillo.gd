extends "res://scripts/variante_sur.gd"
## The river Amarguillo from the bridge of the Camino de las Sierras, by the bridge of the Paseo del Cristo, to the
## south bypass (the user, 23 Dec 2026: «deberíamos seguir con el río amarguillo y alrededores, para que quede todo
## homogéneo»; for 0.6.3): the picture of its bed and banks with their reeds, the path along the north one, what is under
## and beside the two bridges, and the huts, gardens and trees of its banks.
## Up from there (stretch 2, the same night: «me gustaría terminar el río para el próximo parche»), the river as far as
## the bridge of the Avenida de Juan Carlos I, with the ford of the farm track and the ditch that comes in; then from
## the old road round the elbow to the motorway (stretch 3), and out to both edges of the map (stretch 4).
## The course is amarguillo_trazo.gd's and the ground itself variante_cauce.gd's. From the IGN's aerial photo and, at the
## bridges, Street View (2024). No house numbers or plates; the only name on a sign is the river's.

const Trazo := Cauce.Trazo
const PARTES := 6
## the other stretches: [id, rows, in how many parts, trees, which bank has the path (the map's own track runs along
## the north one past the motorway)]
const TRAMOS := [["lejos",Trazo.LEJOS,7,Trazo.ARBOLES_LEJOS,"n"],["alto",Trazo.ALTO,3,Trazo.ARBOLES_ALTO,"n"],
	["tres",Trazo.TRES,2,Trazo.ARBOLES_TRES,"n"],["cuatro",Trazo.CUATRO,5,Trazo.ARBOLES_CUATRO,"s"],["cinco",Trazo.CINCO,3,Trazo.ARBOLES_CINCO,"s"]]
const HUTS := [["caseta",CASETA],["nave",NAVE],["balsa",BALSA],["chamizo",CHAMIZO],["nave_rio",Trazo.NAVE_RIO],["casilla",Trazo.CASILLA_E],
	["choza_s",Trazo.CHOZA_S],["choza_o",Trazo.CHOZA_O],["remolque_a",Trazo.REMOLQUE_A],["remolque_b",Trazo.REMOLQUE_B]]

const CASETA := [Vector2(-269.6,618.9),Vector2(-251.0,622.75),Vector2(-252.05,627.85),Vector2(-270.65,624.0)]
const NAVE := [Vector2(-155.5,868.5),Vector2(-150.6,869.6),Vector2(-153.2,882.4),Vector2(-158.1,881.3)]
const BALSA := [Vector2(-153.0,886.6),Vector2(-140.6,890.4),Vector2(-143.2,899.0),Vector2(-155.6,895.2)]
const CHAMIZO := [Vector2(-172.4,839.6),Vector2(-167.4,841.2),Vector2(-168.7,845.4),Vector2(-173.7,843.8)]
const GALVA := 0x8f9aa1
const ROOF_BLUE := 0x8fa9b8

## part `i` of `parts` of a table or of its rows; each starts on the row the one before ended on
static func _tramo(list: Array,i: int,parts: int) -> Array:
	var n := list.size()-1
	return list.slice(n*i/parts,n*(i+1)/parts+1)

static func _plan(id: String,more: Dictionary) -> Dictionary:
	return {"id":"amarguillo_"+id,"approach":true,"variante":true,"rio":true}.merged(more)

static func plans() -> Array:
	var out := []
	for i in PARTES:
		out.append(_plan(str(i),{"part":i,"cleared":_despejado(_tramo(Trazo.RIO,i,PARTES),"n")}))
	out[0]["grove"] = Trazo.ARBOLES.duplicate()
	for k in TRAMOS.size():
		var t: Array = TRAMOS[k]
		for i in t[2]:
			out.append(_plan("%s_%d"%[t[0],i],{"tramo":k,"part":i,"cleared":_despejado(_tramo(t[1],i,t[2]),t[4])}))
			if i==0:
				out.back()["grove"] = t[3].duplicate()
	for place in [["avenida",Trazo.CABO],["sierras",Trazo.ALTO.slice(-2)],["paseo",Trazo.PASEO],["consuegra",Trazo.LEJOS.slice(-2)],
			["viejo",Trazo.TRES.slice(0,2)],["autovia",Trazo.CUATRO.slice(0,2)],["paso",Trazo.CINCO.slice(0,2)]]:
		out.append(_plan(place[0],{"cleared":Cauce.ring(place[1])}))
	for road in [["camino_vado",Trazo.CAMINO_VADO],["camino_tres",Trazo.CAMINO_TRES]]:
		out.append(_plan(road[0],{"camino":road[1],"cleared":_faja(road[1],2.0)}))
	for hut in HUTS:
		out.append(_plan(hut[0],{"boundary":PackedVector2Array(hut[1])}))
	return out

## where nothing wild grows: the cut and the path on top of one bank
static func _despejado(table: Array,side: String) -> PackedVector2Array:
	var wide := []
	for i in table.size():
		var n: Vector2 = table[i][0]
		var s: Vector2 = table[i][1]
		wide.append([n+_afuera(table,i)*3.4 if side=="n" else n,s-_afuera(table,i,1)*3.4 if side=="s" else s])
	return Cauce.ring(wide)

static func _faja(line: Array,half: float) -> PackedVector2Array:
	var rows := []
	for i in line.size():
		var n := _ancho(line,i)*half
		rows.append([line[i]-n,line[i]+n])
	return Cauce.ring(rows)

func build(world,site: Dictionary) -> Node3D:
	W = world
	set_meta("landscaped_outdoors",true)
	set_meta("weeds_by_ring",true)
	name = "Variante_"+site.id
	_paints()
	_mats["lecho"] = W._tmat(0x6b7038,"leaf",2.6)
	_mats["guijo"] = W._tmat(0x94866a,"tierra",1.7)
	_mats["piedra"] = Tex.mat("stone_wall",Color(0.93,0.87,0.76))
	_mats["cal"] = Tex.mat("painted_plaster_wall",Color(0.97,0.94,0.87))      # (the huts and garden walls are whitewashed)
	_mats["escollera"] = Tex.mat("stone_wall",Color(0.86,0.82,0.76))
	_mats["vado"] = Tex.mat("granular_concrete",Color(0.8,0.72,0.6))
	_mats["acera"] = Tex.mat("granular_concrete",Color(0.8,0.8,0.7))
	if site.has("tramo"):
		var t: Array = TRAMOS[site.tramo]
		_orillas(_tramo(Cauce.rows(t[1]),site.part,t[2]),_tramo(t[1],site.part,t[2]),30+10*int(site.tramo)+int(site.part),t[4])
		match site.id:
			"amarguillo_alto_1":
				_arroyo()
			"amarguillo_alto_2":
				_seto_huertos()
	elif site.has("part"):
		_orillas(_tramo(Cauce.rows(Trazo.RIO),site.part,PARTES),_tramo(Trazo.RIO,site.part,PARTES),site.part)
		if site.part==3:
			_jardin()
	elif site.has("camino"):
		_camino(site.camino)
		if site.id=="amarguillo_camino_tres":
			_torres()
	else:
		match site.id:
			"amarguillo_avenida":
				_orillas(Cauce.rows(Trazo.CABO),Trazo.CABO,20)
				_puente_avenida()
			"amarguillo_sierras":
				_puente_sierras()
			"amarguillo_paseo":
				_orillas(Cauce.rows(Trazo.PASEO),Trazo.PASEO,21)
				_puente_paseo()
				_camino_sur()
			"amarguillo_consuegra":
				_paso(Trazo.LEJOS,Trazo.CABO)
			"amarguillo_paso":
				_paso(Trazo.CUATRO,Trazo.CINCO)
			"amarguillo_viejo":
				_tres_arcos(Trazo.TRES[0][1],Trazo.TRES[0][0],Trazo.TRES[0][4])
			"amarguillo_autovia":
				_puente_autovia()
			"amarguillo_nave_rio":
				_choza(Trazo.NAVE_RIO,3.6,"cal",ROOF_BLUE,0.05,true)
			"amarguillo_casilla":
				_choza(Trazo.CASILLA_E,2.9,"cal",0xb5b2a8,0.08,false)
			"amarguillo_choza_s":
				_choza(Trazo.CHOZA_S,2.2,"bloque",0xaab0b0,0.1,false)
			"amarguillo_choza_o":
				_choza(Trazo.CHOZA_O,2.2,"cal",0xaab0b0,0.1,false)
			"amarguillo_remolque_a":
				_remolque(Trazo.REMOLQUE_A,0xd9d8d0)
			"amarguillo_remolque_b":
				_remolque(Trazo.REMOLQUE_B,0xa9b4b8)
			"amarguillo_caseta":
				ring_now = site.boundary
				_caseta()
			"amarguillo_nave":
				_choza(NAVE,3.1,"bloque",ROOF_BLUE,0.09,true)
			"amarguillo_balsa":
				ring_now = site.boundary
				_balsa()
			"amarguillo_chamizo":
				_choza(CHAMIZO,2.3,"cal",ROOF_BLUE,0.12,false)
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

# ---------------- the bed and the banks ----------------
## how thick the reeds grow in the bed there: next to nothing in the stones by the west bridge, a green carpet in the
## bends, dry weeds by the Paseo
static func _junco(x: float) -> float:
	if x>700.0:
		return 0.95 if x<1000.0 else 0.8
	if x<-1000.0:
		return 0.6
	if x<-770.0:
		return 1.25
	if x<-548.0:
		return 0.85
	if x<-470.0:
		return 0.12
	if x<-385.0:
		return 0.3
	if x<-90.0:
		return 1.25
	return 0.75 if x<230.0 else 0.35

# Split the two existing triangles at the wheel tracks, including their
# diagonal. A second flat strip here would clip through the changing slope.
func _rodadas(a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	const CUT := [0.0,.085,.21,.33,.655,.785,.92,1.0]
	const DIRT := ["guijo","camino","guijo","camino","guijo","camino","guijo"]
	for i in DIRT.size():
		var l: float = CUT[i]
		var r: float = CUT[i+1]
		_patch(a.lerp(b,l),a.lerp(b,r),a.lerp(c,r),a.lerp(c,l),DIRT[i])
		_patch(a.lerp(c,l),a.lerp(c,r),d.lerp(c,r),d.lerp(c,l),DIRT[i])

func _ribazo(a: PackedVector3Array,b: PackedVector3Array,shelf: int,rng: RandomNumberGenerator) -> void:
	# Pockets of scrub, exposed cobbles and rough stone facing on the high
	# edge of each bench. Leave the low route and all wheel tracks clear.
	for j: int in [1,5]:
		var scrub := j!=shelf
		var edge := (2 if j==1 else 4) if not scrub else j
		var u := a[edge]
		var v := a[edge+1]
		if absf(u.y-v.y)<.64 or (scrub and rng.randf()<.44):
			continue
		for i in (5 if scrub else 10):
			var f := rng.randf()
			var q := _down(u.lerp(v,f).lerp(b[edge].lerp(b[edge+1],f),rng.randf()))
			if scrub and i<3:
				ball(q,rng.randf_range(.43,.86),[0x646e35,0x899042,0x718539][i],.86,6,4)
			else:
				ball(q,rng.randf_range(.18,.48),[0x806c54,0xad9678,0x988263][i%3],.75,6,3)

func _orillas(list: Array,table: Array,seed_n: int,side := "n") -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7700+seed_n
	var river := RandomNumberGenerator.new()
	river.seed = 1153+seed_n
	var reeds := []
	var grass := []
	for i in list.size()-1:
		var a: PackedVector3Array = list[i][0]
		var b: PackedVector3Array = list[i+1][0]
		var x := (a[0].x+a[7].x)*0.5
		var stony := x>-548.0 and x<-392.0
		if _en_vado((a[0]+b[7])*0.5):                          # the ford: concrete from one bank to the other
			for j in 7:
				_patch(a[j],a[j+1],b[j+1],b[j],"vado")
			continue
		var reach := seed_n in [40,41,42] and a[0].x>-785 and a[0].x<-526
		var shelf := Cauce.Descenso.bank(a[0].x) if reach else -1
		var x0 := a[0].x
		var merge := (x0>=-741 and x0<-732) or (x0>=-621 and x0<-612) or (x0>=-557 and x0<-551)
		if reach:
			_ribazo(a,b,shelf,river)
		for j in 7:
			if j==3:
				continue
			if reach and merge and j in [shelf,0 if shelf==1 else 6]:
				_patch(a[j],a[j+1],b[j+1],b[j],"camino")
				continue
			if j==shelf:
				_rodadas(a[j],a[j+1],b[j+1],b[j])
				continue
			if reach and j in [2,4]:
				_patch(a[j],a[j+1],b[j+1],b[j],"guijo" if shelf==j-1 or shelf==j+1 else "lecho")
				continue
			_patch(a[j],a[j+1],b[j+1],b[j],"escollera" if j!=2 and j!=4 and _en_escollera(a[0]) else ("talud" if j in [0,6] else "orilla"))
		# the bed: green, with the bare thread the water leaves winding along it
		var sa := 0.5+0.2*sin((a[3].x+a[3].z)*0.09)
		var sb := 0.5+0.2*sin((b[3].x+b[3].z)*0.09)
		var wa := 0.13+0.05*sin((a[3].x-a[3].z)*0.17)
		var wb := 0.13+0.05*sin((b[3].x-b[3].z)*0.17)
		if reach:
			wa *= .64+.39*sin(a[3].x*.37)
			wb *= .64+.39*sin(b[3].x*.37)
		var cuts := [[0.0,0.0],[sa-wa,sb-wb],[sa+wa,sb+wb],[1.0,1.0]]
		for k in 3:
			_patch(a[3].lerp(a[4],cuts[k][0]),a[3].lerp(a[4],cuts[k+1][0]),b[3].lerp(b[4],cuts[k+1][1]),b[3].lerp(b[4],cuts[k][1]),
				("guijo" if stony else "fango") if k==1 else ("guijo" if reach else "lecho"))
		var ln := a[3].distance_to(b[3])
		for k in roundi(ln*_junco(x)*5.0):
			var j: int = 3 if rng.randf()<0.5 else (2 if rng.randf()<0.5 else 4)
			var p: Vector3 = a[j].lerp(a[j+1],rng.randf())
			p = p.lerp(b[j].lerp(b[j+1],rng.randf()),rng.randf())
			var reed := [_down(p)-Vector3.UP*0.05,rng.randf_range(0.45,1.05),REED[rng.randi()%4]*rng.randf_range(0.8,1.05)]
			if not reach or (j!=3 and abs(j-shelf)>1 and k%3==0):
				reeds.append(reed)
		for k in roundi(ln*4.2):
			var j: int = [0,1,3,5,6][rng.randi()%5]
			var g := rng.randf()
			var p: Vector3 = a[j].lerp(a[j+1],g).lerp(b[j].lerp(b[j+1],g),rng.randf())
			var tuft := [_down(p)-Vector3.UP*0.03,rng.randf_range(0.5,1.3),(BLADE if rng.randf()<0.62 else REED)[rng.randi()%4]*rng.randf_range(0.85,1.15)]
			if not reach or (j!=3 and j!=shelf):
				grass.append(tuft)
		if stony and not reach:
			for k in 3:                                       # stones and lumps of old concrete
				var p: Vector3 = a[3].lerp(a[4],rng.randf()).lerp(b[3].lerp(b[4],rng.randf()),rng.randf())
				ball(_down(p),rng.randf_range(0.14,0.42),0xa39a88 if k else 0xb8b2a4,0.55,6,4)
		elif i%9==4 and x<-100.0 and not reach:              # a bush at the water's edge
			var j := 2 if i%2==0 else 5
			var p := _down(a[j].lerp(b[j],0.5))
			for k in 3:
				ball(p+Vector3(sin(k*2.3+i)*0.7,0.45+0.2*k,cos(k*2.3+i)*0.7),0.95-0.13*k,0x5d6f33 if k%2==0 else 0x6b7a3c,0.8,7,5)
	# the edges, and the path along the top of the north bank
	for i in table.size()-1:
		if _en_vado(Cauce._on((table[i][0]+table[i+1][1])*0.5,0.0)):
			continue
		_lip(table[i][0],table[i+1][0],1.5)
		_lip(table[i+1][1],table[i][1],0.65)
		var x: float = table[i][0].x
		if (x>300.0 and x<700.0) or (x<-781.0 and x>-860.0):
			continue
		var k := 0 if side=="n" else 1
		var n0 := _afuera(table,i,k)*(1.0 if k==0 else -1.0)
		var n1 := _afuera(table,i+1,k)*(1.0 if k==0 else -1.0)
		var p: Vector2 = table[i][k]
		var q: Vector2 = table[i+1][k]
		_lay([p+n0*1.75,q+n1*1.75,q+n1*3.2,p+n0*3.2],"camino",-0.13)
	_siembra(_mata(11,1.7,0.42,3),reeds,120.0)
	_siembra(_mata(9,0.5,0.3,0),grass,70.0)

## the elbow by the waterworks, whose banks are of loose stone
static func _en_escollera(p: Vector3) -> bool:
	return p.x>895.0 and p.x<925.0 and p.z>1156.0 and p.z<1206.0

static func _en_vado(p: Vector3) -> bool:
	return Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),PackedVector2Array(Trazo.VADO))

## away from the river at the top of the north bank (`k` 1: along the south one, and towards the river there)
static func _afuera(table: Array,i: int,k := 0) -> Vector2:
	var a: Vector2 = table[maxi(i-1,0)][k]
	var b: Vector2 = table[mini(i+1,table.size()-1)][k]
	var d := (b-a).normalized()
	return Vector2(d.y,-d.x)

# ---------------- the bridges ----------------
## Under a road the ground stays; this draws what shows of the bridge from the bed: the slab, the two abutments, the
## piers and the edge on each face, and shuts the way in under it. `up`, `down`: the rows of the bed at either face.
func _vano(up: PackedVector3Array,down: PackedVector3Array,deck: float,piers: Array,key,edge) -> Array:
	home()
	var wn := Vector2(up[0].x,up[0].z)
	var ws := Vector2(up[7].x,up[7].z)
	var en := Vector2(down[0].x,down[0].z)
	var es := Vector2(down[7].x,down[7].z)
	var deep: float = minf(up[3].y,down[3].y)-0.6
	for i in 6:
		var f0 := i/6.0
		var f1 := (i+1)/6.0
		quad(_roadside(ws.lerp(wn,f0),-deck),_roadside(ws.lerp(wn,f1),-deck),_roadside(es.lerp(en,f1),-deck),_roadside(es.lerp(en,f0),-deck),"obra2",Vector3.DOWN)
	# (the abutments stand where the banks reach the bed, not at their tops)
	for f in [0.16,0.84]:
		var a := ws.lerp(wn,f)
		var b := es.lerp(en,f)
		var inward := (wn-ws).normalized()*(1.0 if f<0.5 else -1.0)
		quad(Cauce._on(a,deep),Cauce._on(b,deep),_roadside(b,-deck),_roadside(a,-deck),key,Vector3(inward.x,0,inward.y))
	for f in piers:
		var a := ws.lerp(wn,f)
		var b := es.lerp(en,f)
		var u := (b-a).normalized()
		a += u*0.15
		b -= u*0.15
		var w := face(a,b,deep)
		box(0,0,-0.3,w,(MapData.height(a)+MapData.height(b))*0.5-deck+0.03-deep,0.6,key)
		home()
	for j in range(1,6):
		_patch(up[j],up[j+1],down[j+1],down[j],"fango")
	var faces := [[wn,ws],[es,en]]
	for ends in faces:
		var a: Vector2 = ends[0]
		var b: Vector2 = ends[1]
		var ln := a.distance_to(b)
		for i in 10:
			var p := a.lerp(b,i/10.0)
			var q := a.lerp(b,(i+1)/10.0)
			var y := MapData.height((p+q)*0.5)
			var w := face(p,q,y)
			box(-0.02,-deck-0.04,-0.25,w+0.04,deck-0.02,0.27,edge)
			if i in [0,1,8,9]:                                # the abutment's front, down into the bank
				box(-0.012,deep-y,-0.242,w+0.024,y-deep-deck,0.21,key)
		home()
		var back := Vector2(-(b-a).y,(b-a).x).normalized()*-0.16
		for i in 5:
			var m := a.lerp(b,(i+0.5)/5.0)
			var y := MapData.height(m)-deck
			solid(Vector3(m.x+back.x,(y+deep-0.2)*0.5,m.y+back.y),Vector3(ln/5.0+0.04,y-deep+0.2,0.24),-(b-a).angle())
	return faces

func _puente_sierras() -> void:
	# (its stone walls and iron railings are the map's own: sie_pu_*)
	_vano(Cauce.rows(Trazo.ALTO).back()[0],Cauce.rows(Trazo.RIO)[0][0],0.42,[0.5],"piedra","obra")

## the bridge of the Avenida de Juan Carlos I: one concrete span, and on each side a guard rail and a railing of three
## painted tubes
func _puente_avenida() -> void:
	var faces := _vano(Cauce.rows(Trazo.CABO).back()[0],Cauce.rows(Trazo.ALTO)[0][0],0.62,[],"obra2","obra")
	for ends in faces:
		var a: Vector2 = ends[0]
		var b: Vector2 = ends[1]
		var u := (b-a).normalized()
		var v := Vector2(-u.y,u.x)
		if v.dot((faces[0][0]+faces[1][1])*0.5-a)<0.0:
			v = -v                                         # (towards the road)
		_lay([a-u*1.6,b+u*1.4,b+u*1.4+v*1.5,a-u*1.6+v*1.5],"acera",0.078)
		_tubos(a-u*0.9+v*0.3,b+u*0.9+v*0.3)
		var c := a-u*1.8+v*1.15
		var d := b+u*1.3+v*1.15
		_bionda(PackedVector2Array([c,d]),1.0 if v.dot(Vector2(-(d-c).y,(d-c).x))>0.0 else -1.0)
	home()

const GRANATE := 0x7c4a60

## the railing: flat posts, three tubes, and the two upper ones joined by a bend at each end
func _tubos(a: Vector2,b: Vector2) -> void:
	home()
	var ln := a.distance_to(b)
	var parts := roundi(ln/2.6)
	var d3 := Vector3((b-a).x/ln,0,(b-a).y/ln)
	for i in parts+1:
		var f := clampf(float(i)/parts,0.3/ln,1.0-0.3/ln)
		var p := MapData.at(a.lerp(b,f),0.07)
		bar(p,p+Vector3.UP*0.93,0.06,0.12,GRANATE)
	for i in parts:
		var p := MapData.at(a.lerp(b,float(i)/parts),0.07)
		var q := MapData.at(a.lerp(b,float(i+1)/parts),0.07)
		for h in [0.34,0.64,0.94]:
			bar(p+Vector3.UP*h,q+Vector3.UP*h,0.075,0.075,GRANATE)
	for e in [[a,-1.0],[b,1.0]]:
		var o := MapData.at(e[0],0.07)+Vector3.UP*0.79
		for k in 4:
			var t0 := -PI/2.0+PI*k/4.0
			var t1 := -PI/2.0+PI*(k+1)/4.0
			bar(o+(d3*cos(t0)*e[1]+Vector3.UP*sin(t0))*0.15,o+(d3*cos(t1)*e[1]+Vector3.UP*sin(t1))*0.15,0.075,0.075,GRANATE)
	for i in 4:
		var m := a.lerp(b,(i+0.5)/4.0)
		solid(MapData.at(m,0.45),Vector3(ln/4.0+0.04,1.5,0.16),-(b-a).angle())

## where a track of the map goes over the bed: a low slab on two walls, with a kerb on each side
func _paso(up: Array,down: Array) -> void:
	for ends in _vano(Cauce.rows(up).back()[0],Cauce.rows(down)[0][0],0.55,[0.36,0.64],"obra2","obra"):
		var a: Vector2 = ends[0]
		var b: Vector2 = ends[1]
		for i in 5:
			var p := a.lerp(b,i/5.0)
			var q := a.lerp(b,(i+1)/5.0)
			bar(MapData.at(p,0.06),MapData.at(q,0.06),0.3,0.34,"obra")
			solid(MapData.at((p+q)*0.5,0.0),Vector3(p.distance_to(q)+0.03,0.5,0.3),-(q-p).angle())
	home()

## the motorway: two carriageways on one long slab, the piers in line with the stream, a rail along each side
func _puente_autovia() -> void:
	var up: PackedVector3Array = Cauce.rows(Trazo.TRES).back()[0]
	var down: PackedVector3Array = Cauce.rows(Trazo.CUATRO)[0][0]
	for ends in _vano(up,down,0.8,[0.5],"obra2","obra"):
		var u: Vector2 = (ends[1]-ends[0] as Vector2).normalized()
		var mid := Vector2(up[0].x+down[7].x,up[0].z+down[7].z)*0.5
		var v := Vector2(-u.y,u.x)
		if v.dot(mid-ends[0])<0.0:
			v = -v
		var c: Vector2 = ends[0]-u*9.0+v*0.55
		var d: Vector2 = ends[1]+u*9.0+v*0.55
		_bionda(PackedVector2Array([c,d]),1.0 if v.dot(Vector2(-(d-c).y,(d-c).x))>0.0 else -1.0)
	home()

## the two pylons of the line that crosses the fields, and its three wires
func _torres() -> void:
	const ALTO_T := 15.0
	var tops := []
	var along: Vector2 = (Trazo.TORRES[1]-Trazo.TORRES[0] as Vector2).normalized()
	for p: Vector2 in Trazo.TORRES:
		var y := MapData.height(p)
		face(p-along.orthogonal(),p+along.orthogonal(),y)
		_xf.origin = Vector3(p.x,y,p.y)
		var half := func(h: float) -> float: return lerpf(0.85,0.2,h/ALTO_T)
		for i in 7:
			var h0 := -0.3 if i==0 else ALTO_T*i/7.0
			var h1 := ALTO_T*(i+1)/7.0
			var r0: float = half.call(h0)
			var r1: float = half.call(h1)
			for k in 4:
				var a := Vector3(1 if k in [0,3] else -1,0,1 if k<2 else -1)
				var b := Vector3(1 if k in [2,3] else -1,0,1 if k in [0,3] else -1)
				bar(a*r0+Vector3.UP*h0,a*r1+Vector3.UP*h1,0.09,0.09,GALVA)
				bar(a*r0+Vector3.UP*h0,b*r1+Vector3.UP*h1,0.045,0.045,GALVA)
		bar(Vector3(-2.0,ALTO_T-1.6,0),Vector3(2.0,ALTO_T-1.6,0),0.12,0.16,GALVA)
		bar(Vector3(0,ALTO_T-0.2,0),Vector3(0,ALTO_T+0.7,0),0.1,0.1,GALVA)
		var ends := []
		for q in [Vector3(-1.9,ALTO_T-1.35,0),Vector3(1.9,ALTO_T-1.35,0),Vector3(0,ALTO_T+0.8,0)]:
			drum(q-Vector3.UP*0.12,0.07,0.07,0.3,0x6d4a35,8)
			ends.append(_xf*q+Vector3.UP*0.12)
		tops.append(ends)
		home()
		solid(Vector3(p.x,y+1.5,p.y),Vector3(1.7,3.6,1.7),-along.angle())
	for k in 3:
		for i in 12:
			var f0 := i/12.0
			var f1 := (i+1)/12.0
			var a: Vector3 = (tops[0][k] as Vector3).lerp(tops[1][k],f0)-Vector3.UP*2.4*4.0*f0*(1.0-f0)
			var b: Vector3 = (tops[0][k] as Vector3).lerp(tops[1][k],f1)-Vector3.UP*2.4*4.0*f1*(1.0-f1)
			bar(a,b,0.028,0.028,0x2b2b2e)

## an old lorry's box left in the yard, on two blocks
func _remolque(ring: Array,hex: int) -> void:
	var a: Vector2 = ring[1]
	var b: Vector2 = ring[2]
	var y := MapData.height((ring[0]+ring[2])*0.5)
	var w := face(a,b,y)
	var deep: float = (ring[0] as Vector2).distance_to(ring[1])
	# (the frame's z looks out of the ring: the box goes to the other side)
	var back := -1.0 if Vector2(-(b-a).y,(b-a).x).dot(ring[0]-a)<0.0 else 1.0
	var z0 := -deep if back<0.0 else 0.0
	for x in [0.9,w-2.1]:
		box(x,-0.6,z0+0.25,1.2,1.25,deep-0.5,0x3a3835)
	box(0,0.65,z0,w,2.35,deep,hex)
	box(-0.03,0.6,z0-0.03,w+0.06,0.14,deep+0.06,0x74706a)
	for i in roundi(w/1.1):
		for z in [z0-0.02,z0+deep-0.01]:
			box(0.5+i*1.1,0.75,z,0.05,2.15,0.03,0x8b8a84)
	home()
	var m: Vector2 = (ring[0]+ring[2])*0.5
	solid(Vector3(m.x,y+1.2,m.y),Vector3(w,3.6,deep),-(b-a).angle())

func _puente_paseo() -> void:
	var faces := _vano(Cauce.rows(Trazo.RIO).back()[0],Cauce.rows(Trazo.PASEO)[0][0],0.6,[0.5],"obra","obra")
	var o := Vector2(295.7,1036.5)
	var u := (Vector2(285.2,1061.0)-o).normalized()
	var v := Vector2(-u.y,u.x)                            # (towards the west)
	W.sin_muebles.append(Rect2(o+u*11.0,Vector2.ZERO).grow(17.0))
	for side in [-1.0,1.0]:
		for k in 4:
			var s0 := -1.5+k*6.5
			var s1 := s0+6.5
			_lay([o+u*s0+v*side*3.95,o+u*s1+v*side*3.95,o+u*s1+v*side*5.42,o+u*s0+v*side*5.42],"acera",-0.02)
			_lay([o+u*s0+v*side*3.78,o+u*s1+v*side*3.78,o+u*s1+v*side*3.95,o+u*s0+v*side*3.95],WORN,-0.012)
		for s in [-1.2,24.2]:                              # the short concrete posts at the ends of the pavements
			var p: Vector2 = o+u*s+v*side*4.3
			face(p-u*0.17,p+u*0.17,MapData.height(p))
			box(0,-0.3,-0.17,0.34,0.8,0.34,"pretil")
			home()
			solid(MapData.at(p,0.2),Vector3(0.36,0.9,0.36),-u.angle())
	for ends in faces:
		_barandilla(ends[0],ends[1])
	_senal("rio",Vector2(294.6,1064.1),Vector2(-0.62,0.78))
	_senal("croquis",Vector2(278.2,1059.2),-u)
	home()

## the galvanised railing of the Paseo: posts bent outwards at their middle and tubes from one to the next
func _barandilla(a: Vector2,b: Vector2) -> void:
	home()
	var ln := a.distance_to(b)
	var parts := roundi(ln/1.5)
	var d := (b-a)/ln
	var out := Vector3(-d.y,0,d.x)
	var at_h := func(h: float) -> float: return lerpf(-0.2,0.04,h/0.52) if h<0.52 else lerpf(0.04,-0.24,(h-0.52)/0.56)
	for i in parts+1:
		var p := MapData.at(a.lerp(b,float(i)/parts))
		var low: Vector3 = p+out*at_h.call(0.0)-Vector3.UP*0.06
		var mid: Vector3 = p+out*at_h.call(0.52)+Vector3.UP*0.52
		var top: Vector3 = p+out*at_h.call(1.08)+Vector3.UP*1.08
		bar(low,mid,0.035,0.13,GALVA)
		bar(mid,top,0.035,0.11,GALVA)
		if i==parts:
			break
		var q := MapData.at(a.lerp(b,float(i+1)/parts))
		for h in [0.12,0.27,0.42,0.57,0.72,0.87]:
			var o: Vector3 = out*at_h.call(h)+Vector3.UP*h
			bar(p+o,q+o,0.032,0.032,0xa7b1b6)
		var o: Vector3 = out*at_h.call(1.08)+Vector3.UP*1.09
		bar(p+o,q+o,0.075,0.06,0xb4bdc1)
	for i in 4:
		var m := a.lerp(b,(i+0.5)/4.0)
		solid(MapData.at(m,0.45)-out*0.12,Vector3(ln/4.0+0.04,1.5,0.24),-(b-a).angle())

## a farm track: the one that goes down to the ford, or the one from the old road to the yard by the motorway
func _camino(line: Array) -> void:
	for i in line.size()-1:
		if _en_vado(Cauce._on((line[i]+line[i+1])*0.5,0.0)):
			continue
		var n := _ancho(line,i)*1.75
		var m := _ancho(line,i+1)*1.75
		var parts := ceili((line[i] as Vector2).distance_to(line[i+1])/6.0)
		for k in parts:
			var p: Vector2 = line[i].lerp(line[i+1],float(k)/parts)
			var q: Vector2 = line[i].lerp(line[i+1],float(k+1)/parts)
			var np := n.lerp(m,float(k)/parts)
			var nq := n.lerp(m,float(k+1)/parts)
			_lay([p-np,q-nq,q+nq,p+np],"camino",-0.075)

## the ditch of the Valdespino, a green line across the ploughed field that ends in the river by the west bridge: too
## shallow to be cut, its weeds say where it goes
func _arroyo() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7790
	var line: Array = Trazo.VALDESPINO
	var reeds := []
	for i in line.size()-1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i+1]
		var parts := ceili(a.distance_to(b)/6.0)
		var n := _ancho(line,i)
		var m := _ancho(line,i+1)
		for k in parts:
			var p := a.lerp(b,float(k)/parts)
			var q := a.lerp(b,float(k+1)/parts)
			var np := n.lerp(m,float(k)/parts)
			var nq := n.lerp(m,float(k+1)/parts)
			for band in [[-2.5,-1.5,"talud"],[-1.5,1.5,"lecho"],[1.5,2.5,"talud"]]:
				_lay([p+np*band[0],q+nq*band[0],q+nq*band[1],p+np*band[1]],band[2],-0.06)
			for j in roundi(p.distance_to(q)*2.6):
				var at := p.lerp(q,rng.randf())+np*rng.randf_range(-1.7,1.7)
				reeds.append([MapData.at(at,-0.12),rng.randf_range(0.4,0.8),REED[rng.randi()%4]*rng.randf_range(0.8,1.05)])
	_siembra(_mata(11,1.7,0.42,3),reeds,120.0)

## the clipped hedge at the foot of the gardens, from the end of the cypresses to the road
func _seto_huertos() -> void:
	const LINEA := [Vector2(-550.6,399.2),Vector2(-531.5,422.5),Vector2(-513.4,444.4),Vector2(-504.6,438.2)]
	ring_now = PackedVector2Array(LINEA+[Vector2(-520.0,405.0)])
	for i in LINEA.size()-1:
		_run(LINEA[i],LINEA[i+1],3.0,func(k: int,w: float) -> void: _hedge(w,1.75+0.18*sin(k*1.9+i),0.9,"seto" if k%3 else "seto2"))

## the lengths of a hedge overlap by 4 cm: those of the other green stand 1 cm inside, not in the same plane
func _hedge(w: float,h: float,deep: float,key) -> void:
	var less := 0.01 if key is String and key=="seto2" else 0.0
	box(-0.02,-0.4,-0.08-deep+less,w+0.04,h+0.26,deep-2.0*less,key)

## the dirt track along the south bank from the bridge, and where it turns off between the fields
func _camino_sur() -> void:
	const EJE_C := [Vector2(288.6,1065.6),Vector2(296,1067.6),Vector2(315,1070.2),Vector2(335,1073.8),Vector2(352,1075.9),Vector2(362,1077.6),
		Vector2(365.4,1080.6),Vector2(363.6,1088),Vector2(357,1103),Vector2(350.6,1119)]
	for i in EJE_C.size()-1:
		var n: Vector2 = _ancho(EJE_C,i)*1.45
		var m: Vector2 = _ancho(EJE_C,i+1)*1.45
		_lay([EJE_C[i]-n,EJE_C[i+1]-m,EJE_C[i+1]+m,EJE_C[i]+n],"camino",-0.125)

static func _ancho(line: Array,i: int) -> Vector2:
	var before: Vector2 = (line[i]-line[maxi(i-1,0)]).normalized()
	var after: Vector2 = (line[mini(i+1,line.size()-1)]-line[i]).normalized()
	var m := (before+after).normalized()
	return Vector2(-m.y,m.x)/maxf(0.6,m.dot(after if i<line.size()-1 else before))

# ---------------- huts and gardens ----------------
## a plain hut on the ring's four corners under one sloping sheet roof; the ring's first side looks to the river
func _choza(ring: Array,h: float,key,roof: int,fall: float,doors: bool,x0 := 0.0,x1 := -1.0) -> void:
	var a: Vector2 = ring[1]
	var b: Vector2 = ring[0]
	var y := MapData.height((ring[0]+ring[2])*0.5)
	var w := face(a,b,y)
	var deep: float = (ring[1] as Vector2).distance_to(ring[2])
	if x1<0.0:
		x1 = w
	var wide := x1-x0
	box(x0,-0.7,-deep,wide,h+0.7,deep,key)
	box(x0-0.02,-0.7,-deep-0.02,wide+0.04,1.0,deep+0.04,"bloque")
	# the wedge under the sheet, and the sheet with its ribs
	var rise := deep*fall
	for x in [x0,x1]:
		tri(Vector3(x,h,0),Vector3(x,h,-deep),Vector3(x,h+rise,0),key,Vector3.LEFT if x==x0 else Vector3.RIGHT)
	quad(Vector3(x0,h,0),Vector3(x1,h,0),Vector3(x1,h+rise,0),Vector3(x0,h+rise,0),key,Vector3.BACK)
	var up := Vector3(0,1,-fall).normalized()
	var lo := Vector3(0,h-0.25*fall,-deep-0.25)
	var hi := Vector3(0,h+rise+0.25*fall,0.25)
	for s in [0.03,0.075]:
		var n := up if s>0.05 else -up
		quad(Vector3(x0-0.2,0,0)+lo+up*s,Vector3(x1+0.2,0,0)+lo+up*s,Vector3(x1+0.2,0,0)+hi+up*s,Vector3(x0-0.2,0,0)+hi+up*s,roof,n)
	quad(Vector3(x0-0.2,0,0)+hi+up*0.03,Vector3(x1+0.2,0,0)+hi+up*0.03,Vector3(x1+0.2,0,0)+hi+up*0.075,Vector3(x0-0.2,0,0)+hi+up*0.075,roof,Vector3.BACK)
	var ribs := roundi(wide/0.55)
	for i in ribs+1:
		var x := x0-0.15+(wide+0.3)*i/ribs
		bar(Vector3(x,0,0)+lo+up*0.085,Vector3(x,0,0)+hi+up*0.085,0.07,0.03,roof)
	if doors:
		box(x0+0.9,-0.02,0.022,2.3,2.25,0.05,0x5f7f6a)
		for k in 7:
			box(x0+1.05+k*0.31,0.05,0.075,0.05,2.1,0.012,0x52705d)
		box(x1-1.4,1.25,0.0,0.85,0.7,0.035,0x39444a)
	else:
		box(x0+0.7,-0.02,0.022,0.92,1.9,0.05,0x6d5138)
		box(x1-1.6,1.05,0.0,0.7,0.6,0.035,0x39444a)
	home()
	var d := (a-b).normalized()
	var c := b.lerp(a,1.0-(x0+x1)*0.5/w)+Vector2(-d.y,d.x)*deep*0.5
	solid(Vector3(c.x,y+h*0.5,c.y),Vector3(wide,h+1.6,deep),-d.angle())

func _caseta() -> void:
	_choza(CASETA,2.6,"cal",0xaab0b0,0.11,false,8.0)
	var a: Vector2 = CASETA[1].lerp(CASETA[0],8.0/19.0)
	var b: Vector2 = CASETA[2].lerp(CASETA[3],8.0/19.0)
	for side in [[a,CASETA[1]],[CASETA[1],CASETA[2]],[CASETA[2],b]]:
		_run(side[0],side[1],4.5,func(i: int,w: float) -> void: _tapia(i,w,1.75,"cal",0xa9a398))
	# a barred window in the end the track comes to
	var w := face(CASETA[0],CASETA[3],MapData.height((CASETA[0]+CASETA[2])*0.5))
	box(w*0.5-0.5,1.05,0.0,1.0,0.95,0.04,0x6d5138)
	box(w*0.5-0.42,1.13,0.02,0.84,0.79,0.03,0x39444a)
	for k in 5:
		box(w*0.5-0.36+k*0.17,1.1,0.06,0.025,0.85,0.025,0x26262a)
	home()
	drum(MapData.at(Vector2(-254.6,625.2),-0.2),0.55,0.55,1.3,0x2f6f9c,14)

func _balsa() -> void:
	for i in 4:
		_run(BALSA[i],BALSA[(i+1)%4],3.2,func(k: int,w: float) -> void:
			_red(k,w,{})
			if i in [0,3]:
				_hedge(w,1.5+0.2*sin(k*2.1+i),0.8,"seto" if k%2==0 else "seto2"))
	var c := Vector2(-146.4,892.8)
	var p := MapData.at(c)
	drum(p-Vector3.UP*0.5,2.3,2.3,2.1,"bloque",22)
	drum(p+Vector3.UP*1.6,2.38,2.38,0.07,0xb9b4a8,22)
	drum(p+Vector3.UP*1.61,2.1,2.1,0.07,"agua",22)
	solid(p+Vector3.UP*0.6,Vector3(3.9,2.2,3.9))
	box(p.x-7.0,p.y-0.4,p.z-0.9,2.2,2.3,1.9,"cal")
	box(p.x-7.15,p.y+1.9,p.z-1.05,2.5,0.08,2.2,0xaab0b0)
	solid(p+Vector3(-5.9,0.8,0.05),Vector3(2.2,2.4,1.9))

## the house with the pool in the bend: its white wall to the north, the hedge and the gate on the track
func _jardin() -> void:
	ring_now = PackedVector2Array([Vector2(-222.0,699.4),Vector2(-200.0,704.2),Vector2(-196.1,718.0),Vector2(-195.3,727.0),Vector2(-196.9,740.5),Vector2(-212,748),Vector2(-232,744),Vector2(-229,715)])
	_run(Vector2(-222.0,699.4),Vector2(-200.0,704.2),4.0,func(_i: int,w: float) -> void: _tapia(0,w,1.9,"cal",0xe9e2d2))
	var line := [Vector2(-199.4,705.2),Vector2(-196.8,713.0),Vector2(-196.1,718.0)]
	for i in 2:
		_run(line[i],line[i+1],3.0,func(k: int,w: float) -> void: _hedge(w,2.0+0.15*sin(k*1.7),0.8,"seto"))
	_verja(Vector2(-196.1,718.0),Vector2(-195.7,721.6),0x2f3a36,false)
	for pair in [[Vector2(-195.7,721.6),Vector2(-195.3,727.0)],[Vector2(-195.3,727.0),Vector2(-196.9,740.5)]]:
		_run(pair[0],pair[1],3.0,func(k: int,w: float) -> void: _hedge(w,2.0+0.15*sin(k*1.7+1.0),0.8,"seto" if k%3 else "seto2"))
	_lay([Vector2(-222.4,701.6),Vector2(-207.6,704.8),Vector2(-208.6,717.6),Vector2(-218.0,717.0)],"losa",-0.12)
	_pool(Vector2(-215.6,709.4),Vector2(0.54,0.84),10.0,4.6)
