extends "res://scripts/partida_bus.gd"
## Front court of atr_0005. Local +X follows the existing back wall to
## the right. The forecourt continues beyond the main building into the canvas dining area.
const O := Vector2(542.59,-896.80)
const U := Vector2(0.3078,0.9515)
const COVER := [Vector2(537.24,-891.87),Vector2(538.03,-890.69),Vector2(534.27,-879.88),Vector2(526.71,-887.60)]
const A := Vector2(0.36,21.5)
const B := Vector2(29.55,18.55)
const CENTER := 9.56
const WIDTH := 5.84
const OXIDE := 0x603529
const BLACK := 0x292c30
const GOLD := 0xf6a51a
const WHITE := 0xf7e6bd
const PRINT := 0xfffcf3
const PEACH := 0xd89562
const LIFT := 0.092
var axis := A.direction_to(B)
var gate := A+axis*CENTER
var leaves := []
var aperture := -1.0
var lit := false
var opened := false
var dentro
var tables: Array[Vector2] = []
var chairs: Array[Vector2] = []
var canopy := Node3D.new()
var porch := Node3D.new()
var board := Node3D.new()
var shutters := Node3D.new()
var crowns := Node3D.new()
var tent := Node3D.new()
var parasols := Node3D.new()
var parked := []
var traffic_wait := 0.0
const Automobile = preload("res://scripts/car.gd")
const BAYS := [[15.28,"cuatrolatas",0xc82220],[25.5,"z15",0xf4f4f0],[20.52,"edison",0x1f1f24],[2.65,"z15",0xc9ced3]]
const REAR := Vector2(19.55,4.52)
const EAST := Vector2(29.55,7.19)
var _tick := 0.0
var _face_font := SystemFont.new()

## Only replace the generic four-sided shed. The map uses an expanded
## polygon for the physical wall, do not match it by array index.
static func reserve() -> bool:
	if MapData.town!="" or MapData.walls.size()<2:
		return false
	var walls: Array = MapData.walls[1]
	var heights: Array = MapData.wall_y[1]
	var ids := []
	for i in heights.size():
		var j := i*7
		if walls[j]<526 or walls[j]>539:
			continue
		var k := COVER.find(Vector2(walls[j],walls[j+1]))
		if k>=0 and COVER[(k+1)%4]==Vector2(walls[j+2],walls[j+3]):
			ids.append(i)
	var cap := -1
	for i in MapData.roofs_flat.size():
		var r: Array = MapData.roofs_flat[i]
		if r.size()==10 and Vector2(r[2],r[3])==COVER[0] and Vector2(r[6],r[7])==COVER[2]:
			cap = i
			break
	var outline := -1
	for i in MapData.outlines.size():
		var ring: PackedVector2Array = MapData.outlines[i]
		if ring.size()!=4 or ring[0].distance_squared_to(COVER[3])>0.02:
			continue
		if ring[1].distance_squared_to(COVER[2])<0.02 and ring[2].distance_squared_to(COVER[1])<0.02 and ring[3].distance_squared_to(COVER[0])<0.02:
			outline = i
			break
	if ids.size()!=4 or cap<0 or outline<0:
		push_warning("Taperia: changed forecourt, leaving the map intact")
		return false
	ids.reverse()
	for i in ids:
		heights.remove_at(i)
		for j in 7:
			walls.remove_at(7*i)
	MapData.roofs_flat.remove_at(cap)
	MapData.outlines.remove_at(outline)
	return true

func build(world) -> void:
	W = world
	name = "LaPartida"
	W.add_child(self)
	_frame(O,U.normalized(),MapData.height(O))
	_face_font.font_names = PackedStringArray(["Arial Narrow","Arial","DejaVu Sans"])
	_face_font.font_weight = 900
	for node in [board,porch,canopy,shutters,crowns,tent,parasols]:
		add_child(node)
	for k in ["bulb","enamel","glass"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = Parts.col(0xfff3cf if k=="bulb" else (0x20232b if k=="enamel" else 0x253032))
		m.emission_enabled = true
		m.emission = Parts.col(0x505568 if k=="enamel" else 0xffd18c)
		_mats[k] = m
	var mesh_screen := StandardMaterial3D.new()
	mesh_screen.albedo_color = Color(0.20,0.185,0.15,0.52)
	mesh_screen.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh_screen.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats["shade"] = mesh_screen
	_surface()
	_apron()
	_tiles()
	_fence_run(A,gate-axis*WIDTH/2,true)
	_fence_run(gate+axis*WIDTH/2,B,false)
	_fence_run(Vector2(A.x,0),A,false)
	_fence_run(B,EAST,false)
	_fence_run(EAST,REAR,false)
	_fence_run(REAR,Vector2(REAR.x,0),false)
	_entrance()
	_back()
	_double_decker()
	_roof()
	_marquee()
	for q in [Vector2(3.2,3.09),Vector2(11.25,3.04),Vector2(16.55,3.04),Vector2(6.32,8.48),Vector2(6.26,12.78),Vector2(6.44,15.92),Vector2(12.54,8.45),Vector2(12.3,14.74),Vector2(17.5,9.43),Vector2(21.54,9.59),Vector2(25.84,10.22)]:
		_table(q)
	for x in [18.15,21.94,25.86]:
		for z in [13.52,16.79]:
			_table(Vector2(x,z))
	_tree(Vector2(16.18,6.1),0)
	_tree(Vector2(19.84,11.43),1)
	_tree(Vector2(23.62,8.01),0)
	_tree(Vector2(14.68,29.21),2)
	_planting()
	_crates()
	for q in [Vector2(6.74,10.76),Vector2(11.92,10.15),Vector2(17.23,8.08),Vector2(21.42,8.54),Vector2(26.02,9.2)]:
		_umbrella(q,true)
	for q in [Vector2(7.84,17.14),Vector2(8.12,15.28),Vector2(11.87,16.52),Vector2(14.07,14.07),Vector2(13.18,6.25)]:
		_umbrella(q,false)
	_chalk()
	_commit()
	_sliders()
	dentro = preload("res://scripts/partida_sala.gd").new()
	dentro.build(W,spot(5.92,0.54),Vector2(-U.y,U.x).normalized(),null)
	_process(0)

func _pt(q: Vector2,dy := 0.0) -> Vector3:
	return Vector3(q.x,ground(q.x,q.y)+LIFT+dy,q.y)

# Follow the same triangles that support the town. A single level
# deck would put the downhill tables ankle-deep into the paving.
func _surface() -> void:
	var lot := PackedVector2Array([spot(A.x,0),spot(REAR.x,0),spot(REAR.x,REAR.y),spot(EAST.x,EAST.y),spot(B.x,B.y),spot(A.x,A.y)])
	_no_furniture(lot)
	var r := Rect2(lot[0],Vector2.ZERO)
	for pt in lot:
		r = r.expand(pt)
	var step: float = MapData.rg
	var east := Vector2(step,0)
	var south := Vector2(0,step)
	for x in range(floori((r.position.x-MapData.rx0)/step),ceili((r.end.x-MapData.rx0)/step)):
		for z in range(floori((r.position.y-MapData.rz0)/step),ceili((r.end.y-MapData.rz0)/step)):
			var p := Vector2(MapData.rx0+step*x,MapData.rz0+step*z)
			for side in [east,south]:
				var facet := PackedVector2Array([p,p+side,p+east+south])
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for patch in Geometry2D.intersect_polygons(lot,facet):
					if patch.size()<3 or Geometry2D.is_polygon_clockwise(patch):
						continue
					var deck := _poly_deck(PackedVector2Array(_frame_pts(Array(patch))),0)
					var a := MapData.height(p)
					var b := MapData.height(p+side)
					var c := MapData.height(p+east+south)
					deck.grad = (Vector2(b-a,c-b) if side==east else Vector2(c-b,b-a))/step
					deck.top = MapData.height(deck.o)+LIFT
					MapData.decks.append(deck)

# The stock drive under the west half spans the grade in long strips.
# Clear its chord over the dip and taper back to the kerb.
func _slab(q: Vector2) -> Vector3:
	var p := _pt(q,-0.026)
	if q.x<20.6:
		var end := 32.12-0.10*q.x
		var sheet := lerpf(ground(q.x,-0.02),ground(q.x,end),q.y/end)
		p.y = maxf(p.y,sheet+0.063)
	return p

func _apron() -> void:
	# Continue the lot to the pavement and finish its exposed edge.
	var previous := Vector2.ZERO
	for i in 41:
		var x := B.x*i/40.0
		var z := 21.6
		for j in 8:
			var advance := MapData.road_edge_dist(spot(x,z))-(MapData.PAVEMENT_OUT*0.5-0.18)
			if advance<0.009:
				break
			z += advance
		var p := Vector2(x,z)
		if i>0:
			var from := Vector2(previous.x,A.y+axis.y/axis.x*(previous.x-A.x))
			var to := Vector2(x,A.y+axis.y/axis.x*(x-A.x))
			for row in 9:
				var p0 := float(row)/9
				var p1 := float(row+1)/9
				quad(_slab(from.lerp(previous,p0)),_slab(to.lerp(p,p0)),_slab(to.lerp(p,p1)),_slab(from.lerp(previous,p1)),"hormigon",Vector3.UP)
			quad(_pt(previous,-0.036),_pt(p,-0.036),_pt(p,-0.248),_pt(previous,-0.248),0xa99e8d,Vector3.BACK)
		previous = p
	# Pale concrete at the threshold, tapering into the asphalt apron.
	for i in 20:
		var u := A.lerp(B,i/20.0)
		var v := A.lerp(B,(i+1)/20.0)
		var width := 1.33 if i>=4 and i<9 else 0.53
		quad(_pt(u,-0.006),_pt(v,-0.006),_pt(v+Vector2(0,width),-0.019),_pt(u+Vector2(0,width),-0.019),0xc4b7a3,Vector3.UP)

func _tiles() -> void:
	# Follow the grade of the existing asphalt. Terracotta
	# courses stop exactly at the diagonal gate, leaving the apron.
	var colours := [0xb78369,0xb47d64,0xbf8970,0xb9826a,0xb88063]
	for i in 48:
		var x := A.x+(B.x-A.x)*i/48
		var x2 := A.x+(B.x-A.x)*(i+1)/48
		var end := A.y+axis.y/axis.x*(x-A.x)
		var end2 := A.y+axis.y/axis.x*(x2-A.x)
		for j in ceili(end/0.61):
			var z := j*0.61
			if x>=REAR.x and z<REAR.y+(x-REAR.x)*(EAST.y-REAR.y)/(EAST.x-REAR.x)-0.58:
				continue
			var a := _pt(Vector2(x,minf(z,end)))
			var b := _pt(Vector2(x2,minf(z,end2)))
			var c := _pt(Vector2(x2,minf(z+0.61,end2)))
			var d := _pt(Vector2(x,minf(z+0.61,end)))
			quad(a,b,c,d,colours[(i*i+17*j+i*j)%5],Vector3.UP)
		bar(_pt(Vector2(x,end),-0.058),_pt(Vector2(x2,end2),-0.058),0.103,0.12,PEACH)

func _fence_run(a: Vector2,b: Vector2,torn: bool) -> void:
	var count := ceili(a.distance_to(b)/2.3)
	for j in count:
		var p := a.lerp(b,float(j)/count)
		var q := a.lerp(b,float(j+1)/count)
		var y := (_pt(p).y+_pt(q).y)/2
		var w := face(p,q,y)
		box(0,-0.23,-0.09,w,0.53,0.18,PEACH)
		box(0,0.30,-0.105,w,0.055,0.21,WHITE)
		box(-0.034,0.34,-0.034,0.068,1.94,0.068,OXIDE)
		for h in [0.42,2.19]:
			box(0,h,-0.021,w,0.04,0.042,OXIDE)
		for k in 9:
			box(k*w/9,0.38,0,w*0.008,1.82,0.016,OXIDE)
		var low := 0.38
		if torn and q.distance_to(gate)<5:
			low = 1.10
			bar(Vector3(0,0.42,0.056),Vector3(w*0.55,0.21,0.12),0.037,0.168,0x444738)
			bar(Vector3(w*0.55,0.21,0.12),Vector3(w,0.64,0.07),0.037,0.17,0x444738)
		quad(Vector3(0,low,0.04),Vector3(w,low,0.04),Vector3(w,1.9,0.04),Vector3(0,1.94,0.04),"shade",Vector3.BACK)
		if j%2==0:
			bar(Vector3(0,0.37,-0.04),Vector3(w,2.14,-0.04),0.04,0.04,0x929184)
		home()
		solid(Vector3((p.x+q.x)/2,y+0.91,(p.y+q.y)/2),Vector3(w,2.32,0.19),-a.direction_to(b).angle())

func _letters(words: String,at: Vector3,w: float,colour: int,parent: Node3D,font: Font) -> void:
	var px := 96
	var size := font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var tag := _sign(words,at,px,colour,w/size,false,font)
	if parent!=self:
		tag.reparent(parent,false)
	tag.visibility_range_end = 108.0
	if parent==board and colour==PRINT:
		tag.outline_modulate = Parts.col(PRINT)
		tag.outline_size = 2
		tag.scale.y = 1.50 if w>2.0 else 1.05

func _entry_art() -> void:
	# Hand painted bus in perspective, over the charcoal signboard.
	var red := 0xbe292b
	var dark := 0x251f24
	var z := 0.111
	box(0.35,2.973,z,0.986,2.226,0.024,red)
	var v := Vector3.BACK
	quad(Vector3(1.33,2.973,z),Vector3(2.777,3.374,z),Vector3(2.777,4.76,z),Vector3(1.33,5.199,z),0x982121,v)
	for i in 2:
		var y := 3.65+1.178*i
		box(0.418,y,0.139,0.842,0.258,0.015,dark)
		for j in 4:
			var x := 1.36+j*0.348
			var yy := y+(j*0.076 if i==0 else -j*0.095)
			box(x,yy,0.139,0.297,0.238-0.017*j,0.017,dark)
	for x in [0.426,1.21,2.43]:
		ball(Vector3(x,3.13 if x<2 else 3.427,0.136),0.076,dark,1.74,9,4)
	for x in [0.48,1.13]:
		ball(Vector3(x,3.426,0.132),0.048,0xe68c5c,0.9,8,4)
	_letters("TAPERÍA  -  BAR",Vector3(-0.49,4.724,0.237),3.12,PRINT,board,_face_font)
	_letters("«LA PARTIDA»",Vector3(-0.16,4.046,0.237),4.45,PRINT,board,_face_font)
	_letters("RUTA",Vector3(-0.457,3.326,0.226),0.498,PRINT,board,_face_font)
	_letters("N-IV",Vector3(0.82,3.326,0.227),0.61,PRINT,board,_face_font)
	for j in 14:
		var a := j*TAU/14
		var b := (j+1)*TAU/14
		bar(Vector3(-1.43+0.307*cos(a),3.347+0.162*sin(a),0.157),Vector3(-1.43+0.307*cos(b),3.347+0.162*sin(b),0.157),0.022,0.021,PRINT)
	_letters("TAPAS",Vector3(-1.43,3.36,0.206),0.484,PRINT,board,_face_font)

func _entrance() -> void:
	var y := _pt(gate).y
	face(gate,gate+axis,y)
	for side in [-1,1]:
		var x: float = side*(WIDTH/2+0.045)
		box(x-0.059,-0.16,-0.059,0.118,5.26,0.118,OXIDE)
		bar(Vector3(x,3.41,0),Vector3(x,2.1,1.07),0.081,0.08,OXIDE)
		box(x-0.04,-0.12,1.03,0.08,2.26,0.08,OXIDE)
	home()
	_commit()
	for side in [-1,1]:
		var q: Vector2 = gate+axis*side*(WIDTH/2+0.045)
		solid(_pt(q,1.21),Vector3(0.17,2.7,0.17))
	face(gate,gate+axis,y)
	box(-2.975,2.897,-0.062,5.95,2.376,0.12,OXIDE)
	box(-2.82,2.924,0.049,5.64,2.339,0.06,"enamel")
	_entry_art()
	for side in [-1,1]:
		var x: float = side*1.52
		bar(Vector3(x,5.16,0),Vector3(x,5.619,0.69),0.049,0.05,BLACK)
		box(x-0.168,5.52,0.565,0.336,0.149,0.196,BLACK)
		box(x-0.132,5.514,0.565,0.264,0.03,0.13,"bulb")
	home()
	_commit_merged(board)

func _back() -> void:
	# Leave the existing tiled building and its signs behind the awning.
	var y := _pt(Vector2(6,0)).y
	for x in [0.71,5.02,8.52,14.88,19.22]:
		var bottom := ground(x,4.24)
		box(x-0.053,bottom,4.19,0.106,y+2.86-bottom,0.106,OXIDE)
		solid(Vector3(x,bottom+1.23,4.23),Vector3(0.13,2.7,0.13))
	# Deep brown wood on the original lower front, a pair of glazed
	# openings aligned to the baked windows and a shallow drinks ledge.
	box(0.39,y-0.58,0.057,19.04,1.34,0.083,0x7d4a2d)
	for i in 58:
		box(0.46+i*0.326,y-0.33,0.144,0.022,1.08,0.021,OXIDE)
	for x in [2.4,10.92,15.88]:
		box(x-1.42,y+0.69,0.071,2.84,1.62,0.103,OXIDE)
		for j in 3:
			box(x-1.34+j*0.915,y+0.77,0.184,0.851,1.45,0.036,"glass")
			box(x-1.34+j*0.915,y+1.93,0.223,0.851,0.039,0.042,OXIDE)
		box(x-1.49,y+0.64,0.082,2.98,0.10,0.275,0xa4724e)
	for x in [4.68,6.99]:
		box(x,y,0.07,0.16,2.51,0.18,OXIDE)
	for i in 2:
		var x := 4.86+1.06*i
		box(x,y,0.078,1.05,2.46,0.125,BLACK)
		box(x+0.052,y+0.24,0.202,0.94,2.09,0.025,"glass")
		box(x+0.05,y+1.03,0.231,0.95,0.08,0.031,OXIDE)
		box(x+0.87-i*0.75,y+0.91,0.276,0.045,0.42,0.047,0xd4be9e)
	box(4.63,y+2.5,0.18,2.58,0.41,0.13,OXIDE)
	_letters("LA PARTIDA",Vector3(5.92,y+2.7,0.267+0.06),1.98,WHITE,self,_face_font)
	_commit()
	for i in 22:
		box(4.75,y+i*0.113,0.33,2.35,0.105,0.041,0x676851)
	_commit_merged(shutters)
	bar(Vector3(0.28,y+3.26,0),Vector3(0.28,y+2.83,4.44),0.105,0.136,OXIDE)
	for i in 59:
		var x := 0.41+0.323*i
		bar(Vector3(x,y+3.27,0.01),Vector3(x,y+2.84,4.48),0.327,0.11,0xccc6af if i%2 else 0xdcd6c4)
		bar(Vector3(x,y+3.36,0.01),Vector3(x,y+2.93,4.48),0.033,0.066,0xb7b19f)
	box(0.25,y+2.67,4.39,19.24,0.224,0.138,0xb5af9c)
	for x in [2,6,10,14,18]:
		box(x-0.54,y+2.64,3.98,1.08,0.085,0.21,"bulb")
	_commit_merged(porch)

func _double_tri(a: Vector3,b: Vector3,c: Vector3,key) -> void:
	var n := (b-a).cross(c-a).normalized()
	tri(a,b,c,key,n)
	tri(a,b,c,key,-n)

func _garland(a: Vector3,b: Vector3,count: int) -> void:
	var from := a
	for i in range(1,count+1):
		var t := float(i)/count
		var to := a.lerp(b,t)-Vector3.UP*(1.42*t*(1-t))
		bar(from,to,0.015,0.015,BLACK)
		if i<count:
			drum(to-Vector3.UP*0.101,0.043,0.038,0.105,BLACK,6)
			ball(to-Vector3.UP*0.155,0.069,"bulb",1.24,7,4)
		from = to

func _roof() -> void:
	# The red canopy opens out towards the gate. Its front beam bridges
	# the two leaning yellow supports with small counters at their feet.
	var front_l := Vector3(4.32,4.35,18.58)
	var front_r := Vector3(13.45,4.35,17.92)
	var back_l := Vector3(4.21,4.06,6.27)
	var back_r := Vector3(7.84,4.06,5.87)
	var elbow := Vector3(15.82,4.20,11.83)
	for head in [front_l,front_r,back_l,back_r,elbow]:
		var place := Vector2(head.x,head.z)
		if head==front_l:
			place.x += 0.63
		if head==front_r:
			place.x -= 0.67
		var base := _pt(place)
		bar(base,head,0.151,0.151,GOLD)
		drum(base,0.162,0.144,0.18,OXIDE,9)
		if head==front_l or head==front_r:
			drum(base+Vector3.UP*1.04,0.51,0.51,0.084,OXIDE,16)
			drum(base+Vector3.UP*1.12,0.513,0.513,0.03,0xc3894e,16)
		solid(base+Vector3.UP*1.46,Vector3(0.315,3.16,0.315))
	_commit()
	var girders := 0x494647
	for half in 2:
		var l := front_l if half==0 else front_l.lerp(back_l,0.54)
		var r := front_r if half==0 else elbow
		var end_l := front_l.lerp(back_l,0.54) if half==0 else back_l
		var end_r := elbow if half==0 else back_r
		_double_tri(l,r,end_r,0xaf4934)
		_double_tri(l,end_r,end_l,0x9e412f)
		for j in 35:
			var u := float(j)/35
			# One rib across each sheet, split where the two roof planes meet.
			var joint := l.lerp(end_r,u)-Vector3.UP*0.014
			bar(l.lerp(end_l,u)-Vector3.UP*0.014,joint,0.035,0.039,0x743329)
			bar(joint,r.lerp(end_r,u)-Vector3.UP*0.014,0.035,0.039,0x743329)
		for j in 5:
			var u := j*0.25
			var joint := l.lerp(end_r,u)-Vector3.UP*0.112
			bar(l.lerp(end_l,u)-Vector3.UP*0.112,joint,0.127,0.162,girders)
			bar(joint,r.lerp(end_r,u)-Vector3.UP*0.112,0.127,0.162,girders)
		bar(l,r,0.15,0.198,GOLD if half==0 else girders)
		bar(l,end_l,0.15,0.214,GOLD)
		bar(r,end_r,0.15,0.214,GOLD)
		for j in 4:
			var u := 0.125+j*0.25
			bar(l.lerp(r,u)-Vector3.UP*0.17,end_l.lerp(end_r,u)-Vector3.UP*0.17,0.09,0.121,girders)
	bar(back_l,back_r,0.15,0.2,girders)
	_garland(Vector3(6,3.91,17.88),Vector3(6,3.71,6.42),9)
	_garland(Vector3(4.29,3.92,12.37),Vector3(15.76,3.88,11.8),10)
	_garland(Vector3(13.47,4.06,17.89),Vector3(21.3,3.43,12.33),7)
	_commit_merged(canopy)

func _umbrella(q: Vector2,spread: bool) -> void:
	var b := _pt(q)
	cbox(b+Vector3.UP*0.05,Vector3(0.596,0.092,0.596),0x6a6860)
	drum(b+Vector3.UP*0.071,0.096,0.063,0.31,0xb7b4a9,8)
	drum(b,0.036,0.035,2.77,0x776b59,8)
	solid(b+Vector3.UP*1.18,Vector3(0.22,2.41,0.22))
	_commit()
	var top := b+Vector3.UP*2.83
	drum(top,0.078,0.052,0.108,0x514b44,8)
	for i in 8:
		var a := PI/8+i*PI/4
		var edge := Vector3(cos(a),0,sin(a))
		var next := Vector3(cos(a+PI/4),0,sin(a+PI/4))
		if spread:
			var p := top+edge*1.754-Vector3.UP*0.55
			var r := top+next*1.754-Vector3.UP*0.55
			_double_tri(top,p,r,0xfff6df if i%2 else 0xe9dfca)
			bar(top-Vector3.UP*0.025,p-Vector3.UP*0.015,0.034,0.029,BLACK)
			bar(b+Vector3.UP*2.007,top.lerp(p,0.57),0.023,0.023,BLACK)
		else:
			var p := top+edge*0.205-Vector3.UP*1.05
			var v := top+next*0.205-Vector3.UP*1.05
			var tip := top+edge*0.323-Vector3.UP*(1.81+0.125*(i%2))
			_double_tri(top,p,v,0xfff6df if i%2 else 0xd4cab8)
			_double_tri(p,v,tip,0xe9dfca)
			_double_tri(v,tip,top+next*0.324-Vector3.UP*(1.81+0.125*((i+1)%2)),0xfff6df)
	if not spread:
		drum(top-Vector3.UP*1.078,0.222,0.213,0.093,0x9b8064,8)
	_commit_merged(parasols)

func _marquee() -> void:
	# Two bays of white canvas on the strip to the right of the trees.
	var y := _pt(Vector2(22.1,15.2)).y
	for x in [15.79,22.02,28.25]:
		for z in [12.42,18.06]:
			var foot := _pt(Vector2(x,z))
			box(x-0.049,foot.y,z-0.049,0.098,y+2.69-foot.y,0.098,0xede8d7)
			solid(foot+Vector3.UP*1.22,Vector3(0.23,2.5,0.23))
			# Gathered canvas around each upright.
			for j in 4:
				var k := j-1.5
				var tie := foot+Vector3(k*0.042,1.14,0.018*(j%2))
				var corner := Vector3(x+k*0.206,y+2.64,z)
				var hem := foot+Vector3(k*0.122,0.04,0)
				var tint := 0xf0e4cd if j%2 else 0xd7cbb4
				bar(tie,corner,0.208,0.123,tint)
				bar(hem,tie,0.137,0.114,tint)
			drum(foot+Vector3.UP*1.085,0.155,0.152,0.116,0xb39672,9)
	for x in [16.4,27.54]:
		var foot := _pt(Vector2(x,15.2))
		drum(foot,0.316,0.316,0.995,0xb22d29,12)
		for k in [0.09,0.33,0.66,0.92]:
			drum(foot+Vector3.UP*k,0.333,0.333,0.041,0x941b19,12)
		drum(foot+Vector3.UP,0.427,0.427,0.052,0xbe9061,14)
		solid(foot+Vector3.UP*0.5,Vector3(0.65,1.01,0.65))
	_commit()
	for s in [-1,1]:
		var z: float = 15.24+s*2.92
		bar(Vector3(15.59,y+2.67,z),Vector3(28.45,y+2.67,z),0.086,0.132,0xefe9dc)
		for j in 6:
			var x := 15.59+j*12.86/6
			var w := 12.86/6
			var a := Vector3(x,y+3.625,15.24)
			var b := Vector3(x,y+2.69,z)
			var tint := 0xfff8ea if j%2 else 0xf1eddd
			_double_tri(a,b,b+Vector3.RIGHT*w,tint)
			_double_tri(a,a+Vector3.RIGHT*w,b+Vector3.RIGHT*w,tint)
			bar(a,b,0.078,0.088,0xd1cabc)
			for k in 5:
				var dx := Vector3.RIGHT*w*0.2
				var p := b+k*dx
				var q := p+dx
				var v := p.lerp(q,0.5)-Vector3.UP*0.298
				_double_tri(p,q,v,WHITE)
				_double_tri(p,p-Vector3.UP*0.184,v,WHITE)
				_double_tri(q,q-Vector3.UP*0.184,v,WHITE)
	for x in [15.59,28.45]:
		_double_tri(Vector3(x,y+3.625,15.24),Vector3(x,y+2.69,12.32),Vector3(x,y+2.69,18.16),0xf9f4e3)
		bar(Vector3(x,y+2.67,12.32),Vector3(x,y+2.67,18.16),0.12,0.14,0xd4cbba)
	_garland(Vector3(15.8,y+3.51,15.24),Vector3(28.25,y+3.51,15.24),11)
	_commit_merged(tent)

func _tree(q: Vector2,variant: int) -> void:
	var base := _pt(q)
	var rim := 0.045 if variant==2 else 0.24
	drum(base-Vector3.UP*0.08,0.85,0.87,rim+0.08,0x8c8275 if variant==2 else PEACH,14)
	drum(base+Vector3.UP*rim,0.79,0.79,0.015,0x654733,14)
	drum(base,0.32,0.207,3.3,0xb3a38b,10)
	for i in 16:
		var a := i*2.399
		var r := 0.266-i*0.007
		ball(base+Vector3(r*cos(a),0.43+i*0.154,r*sin(a)),0.081,0x746554 if i%3 else 0xd4c9ad,2.1,6,4)
	if variant!=2:
		solid(base+Vector3.UP*0.36,Vector3(1.37,0.81,1.37))
	solid(base+Vector3.UP*1.68,Vector3(0.56,3.36,0.56))
	_commit()
	for j in 7:
		var a := j*2.399+variant
		var point := base+Vector3(sin(a)*1.32,4.55+(j%3)*1.33,cos(a)*1.29)
		bar(base+Vector3.UP*(2.2+0.113*j),point,0.18,0.19,0x948975)
		ball(point,1.34,[0x658842,0x496e38,0x80a343][j%3],1.53,8,5)
	_commit_merged(crowns)

func _table(q: Vector2) -> void:
	var b := _pt(q)
	tables.append(spot(q.x,q.y))
	drum(b,0.308,0.261,0.052,BLACK,10)
	drum(b,0.053,0.053,0.774,BLACK,9)
	cbox(b+Vector3.UP*0.781,Vector3(0.94,0.07,0.85),BLACK)
	cbox(b+Vector3.UP*0.824,Vector3(0.918,0.021,0.837),0xbdb7a7)
	cbox(b+Vector3(0.22,0.918,-0.23),Vector3(0.22,0.16,0.09),0xeee3cc)
	cbox(b+Vector3(0.22,0.999,-0.23),Vector3(0.17,0.045,0.071),0xfff6e1)
	solid(b+Vector3.UP*0.39,Vector3(0.93,0.88,0.84))
	for s in [-1,1]:
		var x: float = q.x+s*0.937
		var c := _pt(Vector2(x,q.y))
		var y := c.y
		var z := c.z
		for k in [-1,1]:
			for l in [-1,1]:
				bar(Vector3(x+0.245*l,y-0.035,z+k*0.219),Vector3(x+0.178*l,y+0.465,z+k*0.18),0.044,0.044,BLACK)
			bar(Vector3(x+s*0.19,y+0.45,z+k*0.214),Vector3(x+s*0.305,y+0.946,z+k*0.224),0.046,0.046,BLACK)
		cbox(c+Vector3.UP*0.46,Vector3(0.5,0.065,0.491),BLACK)
		for j in 3:
			cbox(c+Vector3(s*(0.255+0.022*j),0.704+0.101*j,0),Vector3(0.053,0.08,0.458),BLACK)
		solid(c+Vector3.UP*0.29,Vector3(0.439,0.58,0.45))
		seat(x,y+0.49,z,0.224,Vector3(-s,0,0))
		chairs.append(spot(x,z))

func _chalk() -> void:
	var b := _pt(Vector2(8.42,6.04))
	cbox(b+Vector3.UP*0.688,Vector3(0.85,1.12,0.083),0x93542c)
	cbox(b+Vector3(0,0.69,0.049),Vector3(0.76,1.01,0.026),0x263531)
	for s in [-1,1]:
		bar(b+Vector3(0.39*s,0,0),b+Vector3(0.39*s,1.25,0),0.069,0.069,OXIDE)
		bar(b+Vector3(0.39*s,0,-0.52),b+Vector3(0.39*s,1.25,0),0.06,0.065,OXIDE)
	for j in 3:
		_letters(["Hoy","Migas","y gachas"][j],b+Vector3(0,1.008-j*0.289,0.076),[0.4,0.62,0.69][j],0xffedb5 if j==0 else WHITE,self,preload("res://assets/fuentes/KaushanScript-Regular.ttf"))
	solid(b+Vector3(0,0.58,-0.18),Vector3(0.829,1.19,0.477))

func _sliders() -> void:
	var y := _pt(gate).y+0.12
	var w := WIDTH*0.5
	for side in [-1,1]:
		var leaf := Node3D.new()
		add_child(leaf)
		var left: Vector2 = gate+axis*(side-1)*w*0.5
		var d := 0.105
		face(left,left+axis,y)
		for j in 17:
			box(j*(w-0.032)/16,0,d,0.033,2.1,0.039,OXIDE)
		for b in [0,0.73,2.06]:
			box(0,b,d,w,0.057,0.048,OXIDE)
		bar(Vector3(0,0.04,d),Vector3(w,1.99,d),0.042,0.045,OXIDE)
		home()
		_commit_merged(leaf)
		var q := left+axis*w/2+Vector2(-axis.y,axis.x)*d
		var mid := Vector3(q.x,y+1.013,q.y)
		solid(mid,Vector3(w,2.2,0.112),-axis.angle())
		leaves.append([leaf,body.get_child(-1),mid,Vector3(axis.x,0,axis.y)*side*(w+0.08)])

func _inside(p: Vector2,pad: float) -> bool:
	var q := _to_frame(p)
	return q.x>A.x-pad and q.x<B.x+pad and q.y> -pad and (q.x<REAR.x or q.y>REAR.y-pad) and axis.cross(q-gate)<pad

func _hold(g) -> bool:
	# A customer still in the bar must be able to cross the court at closing.
	if g.indoors and g.inside_of==dentro:
		return true
	if g.player!=null and not g.indoors and _inside(g.player.p,1.15):
		return true
	if g.coop_local!=null and g.coop_local.active:
		for slot in g.coop_local.slots:
			if _inside(slot.chara.p,1.15):
				return true
	for car in g.cars:
		if car.p.distance_squared_to(spot(gate.x,gate.y))<52 and _inside(car.p,2.6):
			return true
	return false

func _process(dt: float) -> void:
	var g = W.get_parent()
	if g==null or g.get("clock")==null:
		return
	var start := 10 if g.weekday==6 else (8 if g.weekday==5 else 7)
	var on: bool = golismeo() or (g.weekday!=1 and g.clock>=start and (g.weekday!=0 or g.clock<16.5))
	var night: bool = on and (g.clock>=19 or g.clock<9)
	dentro.open = on
	dentro.update_service(dt)
	traffic_wait -= dt
	if traffic_wait<=0 and g.player!=null and not g.coop and g.phase in ["play","free"]:
		traffic_wait = 1.25
		if not parked.is_empty() or g.player.p.distance_squared_to(spot(15,24))<235*235:
			_parked(g,on)
	var init := aperture<0
	if init or on!=opened or lit!=night:
		opened = on
		lit = night
		shutters.visible = not on
		_mats.bulb.emission_energy_multiplier = 2.7 if night else 0.0
		_mats.enamel.emission_energy_multiplier = 0.66 if night else 0.0
		_mats.glass.emission_energy_multiplier = 0.37 if night else 0.0
		_tick = 0
	_tick -= dt
	if _tick>0:
		return
	_tick = 0.16
	var near: bool = g.player!=null and not g.indoors and g.player.p.distance_squared_to(spot(15,10))<441
	var p := _to_frame(g.player.p) if near else Vector2.INF
	# Keep the fabric and the ironwork in the viewfinder at eye level.
	var eye: float = g.cam.global_position.y-level if near and g.cam!=null else INF
	board.visible = not (near and eye>2.82 and p.x>5 and p.x<16 and p.y<21.5 and p.y>10)
	porch.visible = not (near and eye>2.55 and p.y<5.4)
	canopy.visible = not (near and eye>3.74 and p.x<16.6 and p.y<19.2 and p.y>1.3)
	crowns.visible = not (near and eye>2.51 and p.x>12 and p.y<13)
	tent.visible = not (near and eye>2.38 and p.x>14.45 and p.y<19 and p.y>9.2)
	parasols.visible = not (near and eye>2.2 and p.y<16 and p.y>1)
	if not opened and aperture==0 and not near and not g.coop:
		return
	var target := 1.0 if opened or _hold(g) else 0.0
	if aperture==target:
		return
	aperture = target if init else move_toward(aperture,target,dt*0.73)
	_tick = 0
	for entry in leaves:
		var shift: Vector3 = entry[3]*smoothstep(0,1,aperture)
		entry[0].position = shift
		entry[1].position = transform*(entry[2]+shift)

func _planting() -> void:
	for i in 12:
		var q := A+axis*(15.03+i*1.173)+Vector2(0,-0.587)
		var b := _pt(q)
		var h := 1.94+0.27*(i%3)
		drum(b,0.062,0.04,0.53,OXIDE,7)
		var leaf := 0x436937 if i%2 else 0x4d7136
		ball(b+Vector3.UP*(0.29+h*0.4),0.36,0x385531,h*1.17,7,5)
		for j in 3:
			var a := i+j*2.399
			ball(b+Vector3(0.137*cos(a),0.27+h*(0.33+0.113*j),0.137*sin(a)),0.223,leaf if j else 0x3e6132,h*1.53,7,4)
		ball(b+Vector3.UP*(0.34+h*0.70),0.205,leaf,h*1.71,7,5)
		solid(b+Vector3.UP*0.577,Vector3(0.512,1.3,0.461))
	for b in [_pt(Vector2(16.18,6.1)),_pt(Vector2(19.84,11.43)),_pt(Vector2(23.62,8.01))]:
		for i in 10:
			var a := i*TAU/10
			ball(b+Vector3(cos(a)*0.54,0.396,sin(a)*0.54),0.23,0x78914d if i%3 else 0x507140,1.11,7,4)
			if i%2:
				ball(b+Vector3(cos(a)*0.62,0.611,sin(a)*0.62),0.068,0xf1ad42 if i%3 else 0xe9dcba,1,6,3)

func _crates() -> void:
	for j in 4:
		var p := _pt(Vector2(3.55+j*0.717,19.83))
		for k in [3,2,2,4][j]:
			var b: Vector3 = p+Vector3.UP*(k*0.338)
			var col: int = [0x23488d,0xbc3624,0xe29b24][(k+j)%3]
			cbox(b+Vector3.UP*0.145,Vector3(0.632,0.29,0.47),col)
			cbox(b+Vector3.UP*0.305,Vector3(0.662,0.057,0.501),col)
			cbox(b+Vector3(0,0.202,0.242),Vector3(0.227,0.064,0.018),BLACK)
			for i in 5:
				cbox(b+Vector3(0.125*(i-2),0.103,0.239),Vector3(0.021,0.16,0.03),col)
		solid(p+Vector3.UP*0.373,Vector3(0.633,0.778,0.483))
	var ac := _pt(Vector2(2.15,6.5))
	cbox(ac+Vector3.UP*0.407,Vector3(1.33,0.782,0.554),0xd3cfc5)
	for j in 9:
		cbox(ac+Vector3(0.14,0.152+j*0.064,-0.284),Vector3(0.85,0.029,0.019),0x6a6b6b)
	solid(ac+Vector3.UP*0.37,Vector3(1.34,0.794,0.555))

# The parked vehicles belong to normal traffic once moved. Only the bus
# is scenery. Keep the centre of the concrete apron open to pedestrians.
func _parked(g,on: bool,force := false) -> void:
	for i in range(parked.size()-1,-1,-1):
		var old = parked[i]
		var car = old.car
		if not is_instance_valid(car) or not g.cars.has(car) or car.running or car==g.in_car or car.p.distance_squared_to(old.at)>1.21:
			parked.remove_at(i)
	var peak: bool = (g.clock>=12.5 and g.clock<16) or (g.clock>=20 and g.clock<23)
	var want := (4 if peak else 2) if on else 0
	if parked.size()>want:
		for e in parked:
			if force or (g.player.p.distance_to(e.car.p)>38 and not g.sees(e.car.p)):
				g.cars.erase(e.car)
				e.car.queue_free()
				parked.erase(e)
				break
		return
	if parked.size()>=want:
		return
	for bay in BAYS:
		var z: float = A.y+(bay[0]-A.x)*axis.y/axis.x+2.93
		var point := spot(bay[0],z)
		if not force and (g.player.p.distance_to(point)<38 or g.sees(point)):
			continue
		if g.cars.any(func(other): return is_instance_valid(other) and other.p.distance_to(point)<3.15):
			continue
		var dir := spot(bay[0]+axis.y,z-axis.x)-point
		var car := Automobile.new()
		g.add_child(car)
		car.setup(bay[1],bay[2],point,atan2(dir.x,dir.y))
		car.park()
		g.cars.append(car)
		parked.append({"at":point,"car":car})
		return
