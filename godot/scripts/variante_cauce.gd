extends RefCounted
## The bed of the stream where the south bypass crosses it (point 10 of the third round,
## guion/tercera_vuelta_urbana.html; for 0.6.3). The relief is a grid of 12 m and knows nothing of a ditch three
## metres deep, so the ground's own triangles are cut along the banks (carve, from world.gd's _terrain) and the bed is
## laid lower down. Nothing under the road is touched: the strip between the two faces of the bridge stays as it was,
## and that is what cars and people cross on.
##
## The same rows give the picture (variante_sur.gd), the solid ground (carve) and where people stand (decks), so the
## three cannot disagree. Traced from the IGN's aerial photo and Street View (2013 from the track, 2024 from the
## road). Map coordinates: x east, z south.

const Trazo := preload("res://scripts/amarguillo_trazo.gd")      # the rest of the river, from one edge of the map to the other (amarguillo.gd)

# rows down the stream: [top of the north bank, top of the south bank, how far each bank runs in to the bed, and in
# the river's own tables the bed's level too]
const OESTE := [
	[Vector2(347,1058),Vector2(347,1071.6),4.4,4.4],
	[Vector2(368,1057.8),Vector2(368,1071.8),4.6,4.6],
	[Vector2(390,1057.2),Vector2(390,1071.8),4.8,4.8],
	[Vector2(410,1059.6),Vector2(407,1073.6),4.8,4.8],
	[Vector2(430,1065.4),Vector2(425,1079.6),5,4.8],
	[Vector2(450,1072.2),Vector2(444,1086),5,4.8],
	[Vector2(470,1079.2),Vector2(465,1093.4),5,4.8],
	[Vector2(490,1084),Vector2(486,1098.2),5,4.8],
	[Vector2(510,1088.2),Vector2(507,1101.6),4.8,4.6],
	[Vector2(528,1090.2),Vector2(521,1104.4),4.8,4.6],
	[Vector2(544,1089.8),Vector2(529,1108.2),4.4,4],
	[Vector2(553.5,1088.8),Vector2(533,1110),2.6,2],
	[Vector2(559.41,1092.55),Vector2(535.64,1110.84),0.3,0.3]]
const ESTE := [
	[Vector2(574.92,1097.94),Vector2(553.38,1114.22),0.3,0.3],
	[Vector2(579.6,1097.7),Vector2(551.98,1119.78),1.2,3.6],
	[Vector2(582,1098.3),Vector2(556.06,1125.09),2,7.5],
	[Vector2(584.2,1099.3),Vector2(557.65,1127.15),2.6,8.5],
	[Vector2(586.4,1101),Vector2(559.29,1129.29),3.2,9],
	[Vector2(588.8,1104.2),Vector2(568.2,1122.8),3.8,7],
	[Vector2(592.5,1106.6),Vector2(575.2,1119.2),4.4,5],
	[Vector2(600,1108.8),Vector2(586.5,1119),4.8,4.6],
	[Vector2(608,1110.9),Vector2(600,1122),4.8,4.6],
	[Vector2(622,1114.6),Vector2(617,1126.2),4.8,4.6],
	[Vector2(640,1118.6),Vector2(636,1131),4.8,4.6],
	[Vector2(660,1122.4),Vector2(656,1135.9),4.8,4.8],
	[Vector2(680,1126.6),Vector2(676,1140.8),4.8,4.8],
	[Vector2(697,1130),Vector2(693,1144.8),4.8,4.6],
	[Vector2(707,1132.6),Vector2(704,1150.2),3.6,3.2],
	[Vector2(713.2,1135.3),Vector2(711.8,1152.3),0.3,0.3]]
const LECHO := [Vector2(347,-23.85),Vector2(368,-23.98),Vector2(390,-24.1),Vector2(470,-24.3),Vector2(556,-24.65),
	Vector2(620,-24.95),Vector2(660,-25.15),Vector2(713,-25.2)]          # the bed's level, by x
# the concrete ditch beside the bypass, in the bridge's frame: t along the road, n away from it
const O := Vector2(556.0,1103.69)
const D := Vector2(0.7926,-0.6097)
const V := Vector2(0.6097,0.7926)
const ACEQUIA_T := [-116.0,-108.0,-100.0,-88.0,-76.0,-64.0,-52.0,-40.0,-28.0,-20.0,-13.0]
const ACEQUIA_N := [10.3,17.0,19.6,22.3]
const ACEQUIA_Y := [Vector2(-116,-20.6),Vector2(-108,-21.7),Vector2(-88,-22.1),Vector2(-52,-22.6),Vector2(-28,-23.35),Vector2(-13,-23.9)]
const PASO := 5.0

## every stretch of the bed, down the river
static func tablas() -> Array:
	return [Trazo.LEJOS,Trazo.CABO,Trazo.ALTO,Trazo.RIO,Trazo.PASEO,OESTE,ESTE,Trazo.TRES,Trazo.CUATRO,Trazo.CINCO]

static func at(t: float,n: float) -> Vector2:
	return O+D*t+V*n

static func _curve(list: Array,x: float) -> float:
	if x<=list[0].x:
		return list[0].y
	for i in range(1,list.size()):
		if x<=list[i].x:
			return lerpf(list[i-1].y,list[i].y,(x-list[i-1].x)/(list[i].x-list[i-1].x))
	return list.back().y

static func ring(rows: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for r in rows:
		p.append(r[0])
	for i in range(rows.size()-1,-1,-1):
		p.append(rows[i][1])
	return p

static func ring_acequia() -> PackedVector2Array:
	var p := PackedVector2Array()
	for t in ACEQUIA_T:
		p.append(at(t,ACEQUIA_N[0]))
	for i in range(ACEQUIA_T.size()-1,-1,-1):
		p.append(at(ACEQUIA_T[i],ACEQUIA_N[3]))
	return p

static func _on(p: Vector2,y: float) -> Vector3:
	return Vector3(p.x,y,p.y)

## one row across the stream: eight points from the north bank's top to the south one's. `run`: how far down the river,
## for the small unevenness of the banks
static func _row(n: Vector2,s: Vector2,sn: float,ss: float,ys: float,bed: float,run: float) -> PackedVector3Array:
	var u := (s-n).normalized()
	var y0 := MapData.height(n)
	var wide := n.distance_to(s)
	sn *= 1.0+0.11*sin(run*0.13)*clampf(sn-1.0,0.0,1.0)
	ss *= 1.0+0.11*sin(run*0.11+2.0)*clampf(ss-1.0,0.0,1.0)
	bed = minf(bed,minf(y0,ys))
	var foot := minf(bed+0.26,minf(y0,ys))
	var step := minf(0.95,(wide-sn-ss)*0.2)
	var mn := 0.5-0.09*sin(run*0.15) if sn>2.7 else 0.5
	var ms := 0.5+0.09*sin(run*0.12+1.0) if ss>2.7 else 0.5
	return PackedVector3Array([_on(n,y0),_on(n+u*sn*0.5,lerpf(y0,foot,mn)),_on(n+u*sn,foot),_on(n+u*(sn+step),bed),
		_on(s-u*(ss+step),bed),_on(s-u*ss,foot),_on(s-u*ss*0.5,lerpf(ys,foot,ms)),_on(s,ys)])

const Descenso := preload("res://scripts/perfil_descenso.gd")

## the stream's rows every PASO metres or so: [points, whether the stretch that starts here has concrete banks (n, s)]
static func rows(table: Array) -> Array:
	var out := []
	var by_x: bool = table.back()[0].x>300.0           # (the banks' unevenness goes by x there; by the metres run up the river)
	var run := 0.0
	var mouth := at(-13,ACEQUIA_N[1])
	var levels := []
	for r in table:
		var s: Vector2 = r[1]
		levels.append(ACEQUIA_Y.back().y if s.distance_to(mouth)<0.1 or s.distance_to(at(-13,ACEQUIA_N[2]))<0.1 else NAN)
	for i in table.size()-1:
		var a: Array = table[i]
		var b: Array = table[i+1]
		var hard := [minf(a[2],b[2])<2.7,minf(a[3],b[3])<2.1]
		var ln := ((a[0]+a[1]) as Vector2).distance_to(b[0]+b[1])*0.5
		var parts := maxi(1,ceili(maxf((a[0] as Vector2).distance_to(b[0]),(a[1] as Vector2).distance_to(b[1]))/PASO))
		for k in parts+(1 if i==table.size()-2 else 0):
			var f := float(k)/parts
			var n: Vector2 = (a[0] as Vector2).lerp(b[0],f)
			var s: Vector2 = (a[1] as Vector2).lerp(b[1],f)
			var x := (n.x+s.x)*0.5
			var ys := MapData.height(s)
			if not (is_nan(levels[i]) and is_nan(levels[i+1])):
				ys = lerpf(MapData.height(a[1]) if is_nan(levels[i]) else levels[i],MapData.height(b[1]) if is_nan(levels[i+1]) else levels[i+1],f)
			var bed: float = lerpf(a[4],b[4],f) if a.size()>4 else _curve(LECHO,x)
			out.append([_row(n,s,lerpf(a[2],b[2],f),lerpf(a[3],b[3],f),ys,bed,x if by_x else run+f*ln),hard[0],hard[1]])
		run += ln
	if table.size()==Trazo.ALTO.size() and table[0][0]==Trazo.ALTO[0][0]:
		for row in out:
			Descenso.cut(row[0])
	return out

## the ditch: four points a row, from the road's side to the track's
static func rows_acequia() -> Array:
	var out := []
	for i in ACEQUIA_T.size()-1:
		var parts := ceili((ACEQUIA_T[i+1]-ACEQUIA_T[i])/PASO)
		for k in parts+(1 if i==ACEQUIA_T.size()-2 else 0):
			var t := lerpf(ACEQUIA_T[i],ACEQUIA_T[i+1],float(k)/parts)
			var y := _curve(ACEQUIA_Y,t)
			var pts := PackedVector3Array()
			for j in 4:
				var p := at(t,ACEQUIA_N[j])
				pts.append(_on(p,MapData.height(p) if j in [0,3] else minf(y,MapData.height(p))))
			out.append(pts)
	return out

## every triangle of the bed and the banks, wound as the relief's own (its shape is solid from above only)
static func triangles() -> PackedVector3Array:
	var out := PackedVector3Array()
	var strips := [rows_acequia()]
	for table in tablas():
		strips.append(rows(table).map(func(r): return r[0]))
	for list in strips:
		for i in list.size()-1:
			for j in list[i].size()-1:
				var a: Vector3 = list[i][j]
				var b: Vector3 = list[i][j+1]
				var c: Vector3 = list[i+1][j+1]
				var d: Vector3 = list[i+1][j]
				for t in [[a,b,c],[a,c,d]]:
					var n := ((t[1]-t[0]) as Vector3).cross(t[2]-t[0])
					if n.length_squared()>1e-6:
						out.append_array(t if n.y<0.0 else [t[0],t[2],t[1]])
	return out

## where people stand down there (MapData.decks): a floor for every few rows, whose height at a spot is that of the
## very triangles they fall on (pisa, which MapData.foot asks). One each per slope would be some hundreds, and every car
## at speed goes through the whole list.
static func decks() -> Array:
	var out := []
	var strips := [rows_acequia()]
	for table in tablas():
		strips.append(rows(table).map(func(r): return r[0]))
	for list: Array in strips:
		var last: int = list[0].size()-1
		for i in range(0,list.size()-1,6):
			var part := list.slice(i,i+7)
			var poly := PackedVector2Array()
			for r in part:
				poly.append(Vector2(r[0].x,r[0].z))
			for k in range(part.size()-1,-1,-1):
				poly.append(Vector2(part[k][last].x,part[k][last].z))
			var o := Vector2.ZERO
			for p in poly:
				o += p/poly.size()
			var r2 := 0.0
			for p in poly:
				r2 = maxf(r2,o.distance_squared_to(p))
			out.append({"o":o,"r2":r2+0.1,"poly":poly,"top":part[0][last/2].y,"filas":part,"pisa":pisa,"cauce":true})
	return out

## the height of floor `d` at p, on the two triangles between each pair of points of its rows (as triangles() splits them)
static func pisa(d: Dictionary,p: Vector2) -> float:
	var list: Array = d.filas
	var best := INF
	var y: float = d.top
	for i in list.size()-1:
		var r0: PackedVector3Array = list[i]
		var r1: PackedVector3Array = list[i+1]
		var a := Vector2(r0[0].x,r0[0].z)
		var b := Vector2(r1[0].x,r1[0].z)
		var ea := Vector2(r0[-1].x,r0[-1].z)-a
		var eb := Vector2(r1[-1].x,r1[-1].z)-b
		var sa := ea.cross(p-a)/ea.length()
		var sb := eb.cross(p-b)/eb.length()
		var out := 0.0 if sa*sb<=0.0 else minf(absf(sa),absf(sb))       # (0 between the two rows)
		if out>=best:
			continue
		best = out
		var f := absf(sa)/maxf(absf(sa)+absf(sb),0.001) if out==0.0 else (0.0 if absf(sa)<absf(sb) else 1.0)
		# across: the last band whose edge is still short of p
		var u := ea.normalized()
		var j := 0
		while j<r0.size()-2 and (p-Vector2(lerpf(r0[j+1].x,r1[j+1].x,f),lerpf(r0[j+1].z,r1[j+1].z,f))).dot(u)>0.0:
			j += 1
		var q := [r0[j],r0[j+1],r1[j+1],r1[j]]
		var diag := Vector2(q[2].x-q[0].x,q[2].z-q[0].z)
		var side := diag.cross(p-Vector2(q[0].x,q[0].z))*diag.cross(Vector2(q[1].x-q[0].x,q[1].z-q[0].z))
		y = _plano(q[0],q[1] if side>=0.0 else q[3],q[2],p,d.top)
	return y

static func _plano(a: Vector3,b: Vector3,c: Vector3,p: Vector2,otherwise: float) -> float:
	var n := (b-a).cross(c-a)
	if absf(n.y)<1e-5:
		return otherwise
	return clampf(a.y-(n.x*(p.x-a.x)+n.z*(p.y-a.z))/n.y,minf(a.y,minf(b.y,c.y)),maxf(a.y,maxf(b.y,c.y)))

## Cuts the relief's triangles along the banks and lays the bed for whoever falls in. It goes before anything else
## that adds to these lists (`idx` and `faces` must still run side by side).
static func carve(verts: PackedVector3Array,norms: PackedVector3Array,idx: PackedInt32Array,faces: PackedVector3Array) -> void:
	if MapData.town!="":
		return
	var cuts := [ring_acequia()]
	# in pieces of a few rows, so that each cell is cut by what crosses it only. They overlap by a row: pieces that
	# only touched left ground between them that could not be split into triangles
	for table in tablas():
		for i in range(0,table.size()-1,6):
			cuts.append(ring(table.slice(i,i+8)))
	var origin := Vector2(MapData.rx0,MapData.rz0)
	var cells := {}
	for cut: PackedVector2Array in cuts:
		var lo := cut[0]
		var hi := lo
		for p in cut:
			lo = lo.min(p)
			hi = hi.max(p)
		var c0 := Vector2i(((lo-origin)/MapData.rg).floor())
		var c1 := Vector2i(((hi-origin)/MapData.rg).floor())
		for j in range(c0.y,c1.y+1):
			for i in range(c0.x,c1.x+1):
				cells.get_or_add(Vector2i(i,j),[]).append(cut)
	var gone := []
	for c: Vector2i in cells:
		for half in 2:
			var f := 6*(c.y*(MapData.rnx-1)+c.x)+3*half
			if _cut(f,cells[c],verts,norms,idx,faces):
				gone.append(f)
	gone.sort()
	for i in range(gone.size()-1,-1,-1):              # (the last triangle takes the place of the one that goes)
		var f: int = gone[i]
		var last := faces.size()-3
		for k in 3:
			idx[f+k] = idx[last+k]
			faces[f+k] = faces[last+k]
		idx.resize(last)
		faces.resize(last)
	faces.append_array(triangles())

## true if the triangle is to go: what is left of it has been added at the end
static func _cut(f: int,cuts: Array,verts: PackedVector3Array,norms: PackedVector3Array,idx: PackedInt32Array,faces: PackedVector3Array) -> bool:
	var a := faces[f]
	var b := faces[f+1]
	var c := faces[f+2]
	var na := norms[idx[f]]
	var nb := norms[idx[f+1]]
	var nc := norms[idx[f+2]]
	var tri := PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)])
	var left := [tri]
	var touched := false
	for cut: PackedVector2Array in cuts:
		if Geometry2D.intersect_polygons(tri,cut).is_empty():
			continue
		touched = true
		var next := []
		for piece in left:
			next.append_array(Geometry2D.clip_polygons(piece,cut))
		left = next
	if not touched:
		return false
	var whole := (tri[1]-tri[0]).cross(tri[2]-tri[0])
	for piece: PackedVector2Array in left:
		var ids := Geometry2D.triangulate_polygon(piece)
		if ids.is_empty():
			var area := 0.0
			for i in piece.size():
				area += (piece[i]-piece[0]).cross(piece[(i+1)%piece.size()]-piece[0])*0.5
			if absf(area)>0.05:
				push_warning("variante_cauce: a piece of %.2f m2 of ground left out at %s"%[area,str(piece[0])])
			continue
		var base := verts.size()
		for p in piece:
			var wb := (p-tri[0]).cross(tri[2]-tri[0])/whole
			var wc := (tri[1]-tri[0]).cross(p-tri[0])/whole
			var wa := 1.0-wb-wc
			verts.append(Vector3(p.x,a.y*wa+b.y*wb+c.y*wc,p.y))
			norms.append((na*wa+nb*wb+nc*wc).normalized())
		for k in range(0,ids.size(),3):
			var t := [base+ids[k],base+ids[k+1],base+ids[k+2]]
			# wound as the relief's own (seen from above)
			if (verts[t[1]]-verts[t[0]]).cross(verts[t[2]]-verts[t[0]]).dot((b-a).cross(c-a))<0.0:
				t = [t[0],t[2],t[1]]
			for v: int in t:
				idx.append(v)
				faces.append(verts[v])
	return true
