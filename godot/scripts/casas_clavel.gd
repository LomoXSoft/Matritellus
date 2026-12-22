extends "res://scripts/casas.gd"
## Clavel. Use the same lot batches, distance tiers, pavement and materials
## as the other houses; +X is to the right as seen from across the street.
const BRICK := "brick_pardo"
const DARK := 0x292321
const BUFF := 0xd8b18a
const TRIM := 0x9b6242
const CREAM := 0xffebbd
const IRONWORK := 0x252327
const FRONT := Vector3(0,0,1)
const PEAK := 9.88
const HALF := 6.05
const EAVE := 4.52
const PITCH := 0.41

var roof_area := 0.0
var roof_planes := 0
var lights_in_arch := 0
var balconies := 0
var threshold_error := 0.0

# Clip a single roof plane y = ax + bz + c to the cadastral ring. Close
# only the outside walls. The steps between the wings have their own gables.
func _pitch(bounds: Rect2, a: float, b: float, c: float) -> void:
	var ring: PackedVector2Array = pieces[0].ring
	var lo := bounds.position
	var hi := bounds.end
	var clip := PackedVector2Array([lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)])
	var normal := Vector3(-a,1,-b).normalized()
	var along := Vector3.UP.cross(normal).normalized()
	var down := normal.cross(along)
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(ring,clip):
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		var idx := Geometry2D.triangulate_polygon(poly)
		var pts := PackedVector3Array()
		var uv := PackedVector2Array()
		for q in poly:
			var p := Vector3(q.x,a*q.x+b*q.y+c,q.y)
			pts.append(p)
			uv.append(Vector2(p.dot(along),p.dot(down))/1.6)
		for j in range(0,idx.size(),3):
			var i := idx[j]
			var k := idx[j+1]
			var l := idx[j+2]
			tri(pts[i],pts[k],pts[l],"tiles",normal,[uv[i],uv[k],uv[l]])
			roof_area += absf((poly[k]-poly[i]).cross(poly[l]-poly[i]))/2.0
		roof_planes += 1
		for i in poly.size():
			var j: int = (i+1)%poly.size()
			if minf(poly[i].y,poly[j].y)>-0.02:
				continue
			var d: Vector2 = poly[i].direction_to(poly[j])
			var n := Vector2(d.y,-d.x)
			var mid: Vector2 = poly[i].lerp(poly[j],0.5)
			if Geometry2D.is_point_in_polygon(mid+n*0.03,ring):
				continue
			quad(Vector3(pts[i].x,FOOT,pts[i].z),Vector3(pts[j].x,FOOT,pts[j].z),
				pts[j],pts[i],BRICK,Vector3(n.x,0,n.y))

# Continuous threshold following the rise of the pavement under the full leaf.
func _sill(x: float, w: float, z: float, depth: float) -> void:
	var p := _ground(x,z,0.049)
	var q := _ground(x+w,z,0.049)
	var back := Vector3(0,0,-depth)
	quad(p,q,q+back,p+back,0xada498,Vector3.UP)
	threshold_error = maxf(threshold_error,absf((p.y+q.y)/2.0-_ground(x+w/2.0,z,0.03).y))

func _garage(r: Rect2, slatted: bool) -> void:
	var x := r.position.x
	var w := r.size.x
	var h := r.end.y
	var key := 0x393435 if slatted else 0x553229
	box(x,FOOT,-0.31,w,h-FOOT,0.08,key)
	if slatted:
		for i in 22:
			box(x+0.065+i*(w-0.13)/21.0,FOOT,-0.229,0.032,h-FOOT,0.028,DARK)
		box(x,h-0.38,-0.18,w,0.045,0.04,DARK)
	else:
		for i in 6:
			box(x,h-0.44*(i+1),-0.229,w,0.025,0.018,0x35211e)
		box(x+w*0.47,0.92,-0.21,0.22,0.04,0.034,DARK)
	_sill(x,w,0.09,0.34)

# Thin brick headers, with their narrow ends facing the street.
func _course(x: float, w: float, y: float, z: float, h: float, pitch := 0.104) -> void:
	var count := maxi(1,roundi(w/pitch))
	var dx := w/count
	for i in count:
		box(x+i*dx,y,z,dx-0.009,h,0.032,[0xb57751,0xc38963,0xad6d49,0xc8946e,0xb67c59][(i*7)%5])

func _cabinet(x: float, y: float, w: float, h: float) -> void:
	box(x,y,0.005,w,h,0.071,0x92867a)
	box(x+0.025,y+0.025,0.073,w-0.05,h-0.05,0.02,0xdedbc8)
	box(x+0.068,y+h*0.44,0.092,0.025,0.11,0.014,DARK)

# Fill the spandrels above a real recessed opening and turn the soffit
# behind its voussoirs. The gate on 54 has a shallower crown than the lights.
func _arch(x: float, y: float, r: float, rise: float, band: float, tint: int) -> void:
	var count := 14
	for i in count:
		var t0 := PI*i/count
		var t1 := PI*(i+1)/count
		var u0 := Vector3(cos(t0),sin(t0),0)
		var u1 := Vector3(cos(t1),sin(t1),0)
		var a := Vector3(x+r*u0.x,y+rise*u0.y,0)
		var b := Vector3(x+r*u1.x,y+rise*u1.y,0)
		var p := a+u0*band
		var q := b+u1*band
		var f := FRONT*0.085
		var n := (u0+u1).normalized()
		var stone := tint if i%3 else (0xb07c57 if tint==TRIM else 0xc49970)
		quad(a,b,b-FRONT*0.29,a-FRONT*0.29,0x73503b,-n)
		quad(a+f,b+f,q+f,p+f,stone,FRONT)
		quad(a,b,b+f,a+f,tint,-n)
		quad(p,q,q+f,p+f,tint,n)
		quad(a,b,Vector3(b.x,y+rise+0.02,0),Vector3(a.x,y+rise+0.02,0),BRICK,FRONT)

func _clavel_54() -> void:
	var garage := Rect2(0.52,FOOT,2.52,2.66-FOOT)
	var gate := Rect2(3.96,FOOT,1.58,2.88-FOOT)
	var low := Rect2(6.32,0.83,1.65,1.55)
	var center := Rect2(4.23,4.14,1.05,1.56)
	var holes := [garage,gate,low,center]
	for x in [1.71,7.53]:
		holes.append(Rect2(x-0.72,3.54,1.44,2.06))
	wall(0,length,FOOT,top,0,0.29,holes,BRICK)
	_garage(garage,true)
	_arch(4.75,2.48,0.79,0.38,0.16,TRIM)
	# Recessed wood behind a two-leaf arched wrought-iron gate.
	box(3.96,FOOT,-0.79,1.58,4.45,0.1,0x51362b)
	box(3.96,2.865,-0.73,1.58,0.11,0.45,0x614032)
	for x in [4.08,4.79]:
		box(x,FOOT,-0.685,0.63,4.06,0.044,0x39211c)
	for side in [3.96,5.48]:
		box(side,FOOT,-0.7,0.06,4.33,0.43,0x614032)
	for i in 15:
		var dx := (i-7)*0.103
		var h := 1.83+0.41*(1.0-dx*dx/0.55)
		box(4.75+dx-0.014,FOOT,-0.081,0.028,h-FOOT,0.03,IRONWORK)
		if i<14:
			var nx := dx+0.103
			_bar(Vector2(4.75+dx,h),Vector2(4.75+nx,1.83+0.41*(1.0-nx*nx/0.55)),-0.044,0.048,IRONWORK)
	var foot_l := _ground(3.99,0.093,0.12)
	var foot_r := _ground(5.51,0.093,0.12)
	_bar(Vector2(foot_l.x,foot_l.y),Vector2(foot_r.x,foot_r.y),-0.037,0.059,IRONWORK)
	for y in [0.08,0.56,1.12]:
		box(3.99,y,-0.066,1.52,0.042,0.037,IRONWORK)
	_sill(3.96,1.58,0.093,0.8)
	for r: Rect2 in [low,center]:
		window(r.position.x,r.position.y,r.size.x,r.size.y,0,0.4 if r==low else 0.96)
		grille(r.position.x,r.position.y,r.size.x,r.size.y,0,0.14)
		box(r.position.x-0.04,r.position.y-0.096,0,r.size.x+0.08,0.07,0.195,IRONWORK)
	_course(0.39,2.78,2.69,0.004,0.27)
	_course(6.14,1.98,2.46,0.004,0.26)
	_course(0,length,2.99,0.003,0.24)
	_cabinet(8.35,0.68,0.71,0.94)
	_cabinet(8.9,2.93,0.37,0.43)
	box(8.98,3.32,0.076,0.031,top-3.32,0.031,DARK)
	# Four stepped plaster panels and the pale inset over the portal.
	box(2.94,3.38,0.001,3.35,0.74,0.026,CREAM)
	for panel in [[0.10,0.74],[2.98,0.91],[5.61,0.84],[8.65,0.71]]:
		var x: float = panel[0]
		var w: float = panel[1]
		box(x,4.25,0.002,w,1.37,0.023,CREAM)
		box(x+0.042,5.73,0.002,w-0.084,0.39,0.023,CREAM)
		for edge in [x-0.094,x+w-0.006]:
			box(edge,4.69,0.001,0.1,0.53,0.023,CREAM)
		if x<1 or x>8:
			box(x,3.44,0.002,w,0.68,0.023,CREAM)
	for x in [1.71,7.53]:
		window(x-0.72,3.54,1.44,2.06,0,0.96)
		balcony(x,3.54,2.02,0,0.84,IRONWORK)
		for y in [3.33,6.43]:
			box(x-1.04,y,0,2.08,0.205,0.88,BRICK)
			box(x-0.98,y-0.036,0,1.96,0.042,0.82,CREAM)
			box(x-1.045,y+0.018,0,2.09,0.041,0.91,IRONWORK)
			_course(x-1.04,2.08,y+0.06,0.86,0.14)
		balconies += 1
	_course(0,length,6.22,0.004,0.145)
	box(-0.04,top-0.15,0,length+0.08,0.14,0.19,BRICK)
	_pitch(Rect2(-2,-7.5,14,8),0,-0.265,top)
	_pitch(Rect2(-2,-20,14,12.5),0,0.265,top+3.975)
	_lip(0,top,length,top,0.28)
	_acera(length,[])

# A tile overhang with a bed of mortar, terracotta ends and a stepped
# frieze. All teeth are short boxes in the normal near-detail batch.
func _lip(x0: float, y0: float, x1: float, y1: float, depth: float) -> void:
	var p := Vector3(x0,y0,0)
	var q := Vector3(x1,y1,0)
	var out := FRONT*depth
	var t := Vector3.DOWN*0.095
	var run := p.distance_to(q)
	var uv := [Vector2.ZERO,Vector2(run,0)/1.6,Vector2(run,depth)/1.6,Vector2(0,depth)/1.6]
	quad(p,q,q+out,p+out,"tiles",Vector3(y0-y1,x1-x0,0).normalized(),uv)
	quad(p+t,q+t,q+t+out,p+t+out,BUFF,Vector3.DOWN)
	quad(p+out,q+out,q+t+out,p+t+out,TRIM,FRONT)
	for end: Vector3 in [p,q]:
		quad(end,end+t,end+t+out,end+out,TRIM,Vector3.LEFT if end==p else Vector3.RIGHT)
	var count := roundi(run/0.205)
	for i in count:
		var at := p.lerp(q,(i+0.5)/count)
		box(at.x-0.058,at.y-0.052,depth-0.083,0.116,0.098,0.12,0xb46540)
		box(at.x-0.044,at.y-0.206,0.005,0.088,0.114,depth*0.64,BUFF)

func _trim74(x0: float,x1: float,y: float) -> void:
	box(x0,y-0.11,0,x1-x0,0.052,0.086,TRIM)
	box(x0,y+0.046,0,x1-x0,0.044,0.105,BUFF)
	var count := int((x1-x0)/0.18)
	for i in count:
		box(x0+(i+0.5)*(x1-x0)/count-0.041,y-0.057,0,0.082,0.101,0.09,0xb67a51)

func _frame74(r: Rect2, sill: bool) -> void:
	var x := r.position.x
	var w := r.size.x
	for edge in [x-0.155,x+w]:
		box(edge,r.position.y,0,0.155,r.size.y,0.148,BUFF)
		box(edge+0.03,r.end.y-0.21,0.132,0.095,0.19,0.05,0xbb895d)
		box(edge-0.032,r.end.y-0.077,0,0.22,0.069,0.2,0xd5a878)
	box(x-0.191,r.end.y,0,w+0.382,0.169,0.196,BUFF)
	box(x-0.22,r.end.y+0.141,0,w+0.44,0.067,0.226,0xc49970)
	if sill:
		box(x-0.16,r.position.y-0.112,0,w+0.32,0.102,0.176,BUFF)

func _pair74(cx: float) -> void:
	for offset: float in [-0.423,0.423]:
		var x: float = cx+offset
		_arch(x,4.935,0.371,0.405,0.108,BUFF)
		box(x-0.371,3.717,-0.305,0.742,1.66,0.027,0x243344)
		box(x-0.027,3.717,-0.268,0.054,1.56,0.049,0x553727)
		box(x-0.369,4.89,-0.267,0.738,0.047,0.04,0x5d422f)
		lights_in_arch += 1
	for pos in [cx-0.849,cx,cx+0.849]:
		box(pos-0.052,3.72,-0.284,0.104,1.224,0.367,BUFF)
		box(pos-0.079,4.83,0.064,0.158,0.091,0.059,0xe2be90)
		box(pos-0.076,3.72,0.049,0.152,0.097,0.078,0xc99565)
	box(cx-0.91,3.613,0,1.82,0.107,0.125,BUFF)

func _porch74() -> void:
	# Two deep reveals, a short flight of stone steps, shaded lintel,
	# timber double doors and a mailbox on the left return.
	var left := PEAK-1.42
	var right := PEAK+1.42
	var y := _ground(PEAK,0.04,0.05).y
	for i in 3:
		box(left,FOOT,-1.89,2.84,y+0.145*(i+1)-FOOT,1.9-0.34*i,0xb29a82)
		box(left,y+0.145*(i+1)-0.055,-0.34*i-0.29,2.84,0.06,0.319,0xd3c0aa)
	for x in [left-0.12,right]:
		box(x,FOOT,-1.92,0.12,4.33,1.65,BRICK)
		box(x-0.028,FOOT,-1.9,0.176,1.98,1.63,"stone")
	box(left,2.889,-1.9,2.84,0.13,1.62,0x80634c)
	box(left,y+0.4,-2.0,2.84,2.62-y,0.11,0x614738)
	box(PEAK-0.83,y+0.41,-1.895,1.66,2.53,0.086,0x37241c)
	for i in 2:
		var x := PEAK-0.77+0.79*i
		for h in [0.47,1.49]:
			box(x,h,-1.81,0.74,0.91,0.04,0x503329)
		box(x+0.35,1.19,-1.758,0.047,0.21,0.056,0xc9a267)
	box(left,1.17,-1.45,0.14,0.27,0.45,0x523c31)
	box(left+0.132,1.31,-1.42,0.022,0.034,0.39,DARK)
	box(left-0.085,2.95,0,3.01,0.102,0.126,BUFF)

func _clavel_74() -> void:
	var left := PEAK-HALF
	var right := PEAK+HALF
	var x0: float = pieces[0].ring[4].x
	var garage := Rect2(0.19,FOOT,3.04,2.59-FOOT)
	var side := Rect2(16.37,FOOT,0.93,1.81-FOOT)
	wall(x0,left,FOOT,3.39,0,0.29,[garage],BRICK)
	wall(right,length,FOOT,2.91,0,0.29,[side],BRICK)
	_garage(garage,false)
	_frame74(garage,false)
	_frame74(side,false)
	box(side.position.x,FOOT,-0.288,0.93,1.81-FOOT,0.06,0x56372b)
	for i in 8:
		box(16.4+0.112*i,FOOT,-0.229,0.037,1.79-FOOT,0.02,0x704638)
	box(16.49,0.44,-0.21,0.059,0.075,0.069,0xc5a26d)
	_sill(side.position.x,0.93,0.093,0.38)
	_trim74(x0,left,3.06)
	_trim74(right,length,2.48)
	_lip(x0,3.39,left,3.39,0.224)
	_lip(right,2.91,length,2.91,0.224)
	var porch := Rect2(PEAK-1.42,FOOT,2.84,2.91-FOOT)
	var windows := [Rect2(5.09,0.879,2.07,1.61),Rect2(12.81,0.879,1.92,1.61)]
	wall(left,right,FOOT,3.55,0,0.29,[porch]+windows,BRICK)
	for win: Rect2 in windows:
		window(win.position.x,win.position.y,win.size.x,win.size.y,0,0.18,0x493124,0x4c3a2f)
		grille(win.position.x,win.position.y,win.size.x,win.size.y,0,0.059)
		_frame74(win,true)
	for span in [[left,porch.position.x],[porch.end.x,right]]:
		var width: float = span[1]-span[0]
		box(span[0],FOOT,0,width,0.567-FOOT,0.056,"stone")
		box(span[0],0.554,0,width,0.064,0.08,0xb27f5d)
	_porch74()
	_trim74(left,right,3.277)
	box(left-0.058,FOOT,0,0.098,4.81,0.128,0x39271f)
	for h in [0.27,1.98,3.18]:
		box(left-0.073,h,0,0.128,0.058,0.158,DARK)
	_cabinet(left+0.41,3.54,0.295,0.57)

	# Flat-topped middle band between the two sloping sides of the gable.
	var holes := []
	for cx in [PEAK-1.039,PEAK+1.039]:
		for offset in [-0.423,0.423]:
			holes.append(Rect2(cx+offset-0.371,3.72,0.742,1.64))
		_pair74(cx)
	var half_band := 2.48
	var cap := top-half_band*PITCH
	wall(PEAK-half_band,PEAK+half_band,3.55,cap,0,0.29,holes,BRICK)
	var peak := Vector3(PEAK,top,0)
	tri(Vector3(PEAK-half_band,cap,0),peak,Vector3(PEAK+half_band,cap,0),BRICK,FRONT)
	for sign_x: float in [-1.0,1.0]:
		var inner := PEAK+half_band*sign_x
		var edge := PEAK+HALF*sign_x
		quad(Vector3(inner,3.55,0),Vector3(edge,3.55,0),Vector3(edge,EAVE,0),Vector3(inner,cap,0),BRICK,FRONT)
		var rear := lerpf(-12.47,-11.24,(edge+0.12)/23.81)
		quad(Vector3(edge,2.8,0),Vector3(edge,2.8,rear),Vector3(edge,EAVE,rear),Vector3(edge,EAVE,0),BRICK,Vector3.RIGHT*sign_x)
		_bar(Vector2(edge,EAVE-0.26),Vector2(PEAK,top-0.26),0.032,0.092,TRIM)
	oculus(PEAK,5.99,0.293,0,BUFF,0.121,DARK)
	_lip(left,EAVE,PEAK,top,0.31)
	_lip(PEAK,top,right,EAVE,0.31)
	_pitch(Rect2(-2,-18,left+2,19),0,-0.075,3.39)
	_pitch(Rect2(left,-18,HALF,19),PITCH,0,EAVE-PITCH*left)
	_pitch(Rect2(PEAK,-18,HALF,19),-PITCH,0,top+PITCH*PEAK)
	_pitch(Rect2(right,-18,12,19),0,-0.075,2.91)
	_acera(length,[])
