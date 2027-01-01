extends RefCounted
## Pinar → Camino de las Sierras. Both the threaded flood builder and the
## terrain call this, so the profile must not depend on nodes or game state.
const LIP := Vector2(-676.0,312.1)
const AXIS := Vector2(-0.18,0.9836666)
const WIDTH := 5.6
const RUN := 6.9
const RISE := 2.62
# Wheel marks on the two fields and along the existing towpath. First and
# last section of each line meet the edge of a bench in the river mesh.
const TRACKS := [
	[Vector2(-735.6,287.25),Vector2(-726,285.2),Vector2(-715,282),Vector2(-700,275.7),
		Vector2(-692,273.5),Vector2(-685.8,273.7),Vector2(-680,275.8),Vector2(-675.6,279.5),
		Vector2(-672.7,284.5),Vector2(-671.75,288.9),LIP-AXIS*18,LIP-AXIS*RUN],
	[Vector2(-678.32,324.8),Vector2(-680.2,334.5),Vector2(-679.6,340),Vector2(-677.2,345.4),
		Vector2(-673,349.8),Vector2(-667.3,352.3),Vector2(-660.1,353.3),Vector2(-644,353.3),
		Vector2(-632,354.6),Vector2(-622,357.2),Vector2(-615.6,361.9)],
	[Vector2(-554.7,413.95),Vector2(-545.2,417.8),Vector2(-538,424.9),Vector2(-530,435.4),
		Vector2(-521,446.1),Vector2(-515.5,450.3),Vector2(-510.0,453.9),Vector2(-507.6,455.45)]
]

# Smooth transition into and out of a ledge. x is the abscissa of the
# north bank, strictly increasing over the entire reach.
static func bank(x: float) -> int:
	if (x>=-767 and x<=-729) or (x>=-582 and x<=-550):
		return 1
	return 5 if x>=-621 and x<=-588 else -1

static func cut(q: PackedVector3Array) -> void:
	var x := q[0].x
	if x<=-785 or x>=-522:
		return
	var bed := q[3].y
	var span := q[7]-q[0]
	span.y = 0
	var width := span.length()
	var u := span/width
	var blend := smoothstep(-785,-772,x)*(1.0-smoothstep(-534,-522,x))
	# Keep the surveyed banks, thalweg level and the concrete ford.
	# Each side retains three bands. No overlapping ramp bodies under water.
	for south in [false,true]:
		var start := 7 if south else 0
		var step := -1 if south else 1
		var edge := q[start]
		var along := u*step
		var toe := minf(3.1+0.22*sin(x*.13+start),width*.248)
		var a := edge+along*toe*.49
		var b := edge+along*toe
		var c := edge+along*(toe+.7)
		a.y = lerpf(edge.y,bed,.49)
		b.y = bed+.14
		c.y = bed
		var shelf := 0.0
		var climb := 0.0
		if south:
			# Compact the far bank for the rear wheels of a short jump.
			var landing := smoothstep(-688,-679,x)*(1.0-smoothstep(-669,-661,x))
			a = a.lerp(edge+along*2.15+Vector3.DOWN*.06,landing)
			b = b.lerp(edge+along*3.65+Vector3.UP*(bed-edge.y+.55),landing)
			c = c.lerp(edge+along*4.54+Vector3.UP*(bed-edge.y),landing)
			shelf = smoothstep(-642,-630,x)*(1.0-smoothstep(-590,-581,x))
			climb = 1.0-smoothstep(-612,-593,x)
		elif x < -700:
			shelf = smoothstep(-773,-759,x)*(1.0-smoothstep(-721,-709,x))
			climb = smoothstep(-755,-735,x)
		else:
			shelf = smoothstep(-587,-576,x)*(1.0-smoothstep(-541,-531,x))
			climb = smoothstep(-572,-554,x)
		var level := lerpf(bed+.06,edge.y,climb)
		a = a.lerp(edge+along*.72+Vector3.UP*(level-edge.y+.035),shelf)
		b = b.lerp(edge+along*4.12+Vector3.UP*(level-edge.y-.045),shelf)
		c = c.lerp(edge+along*minf(5.85,width*.52)+Vector3.UP*(bed-edge.y),shelf)
		q[start+step] = q[start+step].lerp(a,blend)
		q[start+step*2] = q[start+step*2].lerp(b,blend)
		q[start+step*3] = q[start+step*3].lerp(c,blend)
