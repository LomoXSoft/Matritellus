extends RefCounted
## Subida al Molino. A single racing line along the farm track, roof and
## loading bay. The Panda only gets throttle and steering inputs.
const Site := preload("res://scripts/vuelo_aspas.gd")
const ENTRY := Vector2(-685,-678.3)
const TURN := Vector2(-641,-779)
const EXIT := Vector2(-601,-746.5)
const CONTROLS := [Vector2(-693,-692.3),Site.LIP-Site.F*19.0,TURN,Vector2(-621,-753.6)]

static func line() -> Array[Vector3]:
	var pts: Array[Vector3] = [
		Vector3(ENTRY.x,ENTRY.y,10), Vector3(-693,-692.3,9),
		Vector3(-695.45,-699.5,9), Vector3(-696,-706,9),
		Vector3(-694.85,-713,11), Vector3(-692,-720,14)]
	for d: float in [-32.,-24.,-19.,-12.,-6.4,0.,6.,11.,16.,21.]:
		var p := Site.LIP+Site.F*d
		pts.append(Vector3(p.x,p.y,16 if d<=6 else (12 if d<16 else 9)))
	pts.append_array([Vector3(-653,-774.9,8.5),Vector3(-647,-778.2,8),
		Vector3(TURN.x,TURN.y,7.3),Vector3(-635.8,-778.3,6.6),
		Vector3(-631.4,-775.5,6.5),Vector3(-628,-771,6.6),
		Vector3(-625,-764,6), Vector3(-623,-758.5,5.4),
		Vector3(-621,-753.6,5.2),Vector3(-618,-750.3,5.4),
		Vector3(-614,-748.9,7),Vector3(-607,-747.5,7.5),Vector3(EXIT.x,EXIT.y,5.8)])
	return pts

# Brake before merging at the end of the dirt shortcut. Its approach
# inherits the speed at the junction, which is straight on the main line.
static func approaches(pts: Array, lane: PackedFloat32Array, vlim: PackedFloat32Array) -> void:
	for k in range(1,pts.size()):
		var p: Vector2 = pts[k]
		if p.distance_to(Vector2(-314,-625)) < 2:
			vlim[k] = minf(vlim[k],10.0)
		# Enter the first left and the roundabout in line. The circle
		# loops across its own entry, a poor place to try an outside pass.
		var turn := p.distance_to(Vector2(460.4,-987.7))
		var circle := p.distance_to(Vector2(25.4,-566))
		if turn < 41.0:
			lane[k] = 0.0
			vlim[k] = minf(vlim[k],10.0 if turn < 12 else 18.0)
		elif circle < 31.0:
			lane[k] = 0.0
			vlim[k] = minf(vlim[k],8.0 if circle < 13.0 else 13.5)

static func gate(props, opened: bool) -> void:
	var yard = props.get_node_or_null("VueloAspas")
	if yard != null:
		yard.race_open = opened
