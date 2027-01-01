extends RefCounted
## Ruta de las Ermitas. The farm gate faces the southbound carriageway.
## The two lines share a start, a finish and every race checkpoint. Only
## their horizontal projections coincide between the roof and the arches.
const ENTRY := Vector2(158.5,-1242)
const FORK := Vector2(120,-1204)
const MERGE := Vector2(82,-1154)
const EXIT := Vector2(89,-1053)
const CONTROLS := [FORK, Vector2(82,-1132), Vector2(76,-1073.6), EXIT]
const LOWER := [
	Vector3(120,-1204,11), Vector3(107,-1199,12), Vector3(96,-1196,10),
	Vector3(88,-1191,9), Vector3(83,-1184,8), Vector3(82,-1178,9),
	Vector3(82,-1166,11), Vector3(82,-1154,12)
]

# Centre lines (x, z) and approach speeds (m/s). The ramp and gravity
# determine flight, including the drop off the north store.
static func line() -> Array[Vector3]:
	var pts: Array[Vector3] = [
		Vector3(ENTRY.x,ENTRY.y,18), Vector3(153,-1226,12), Vector3(149,-1218,8),
		Vector3(144,-1213.25,8), Vector3(134.5,-1210,10), Vector3(126,-1207,11),
		Vector3(FORK.x,FORK.y,11), Vector3(110,-1198,11), Vector3(103.5,-1190.4,11),
		Vector3(95,-1182,10), Vector3(89.03,-1176,9)]
	for j in range(1,7):
		var a := PI/4*(1-j/6.0)
		pts.append(Vector3(106-24*cos(a),-1159-24*sin(a),8.6))
	pts.append_array([Vector3(MERGE.x,MERGE.y,12), Vector3(82,-1142,14), Vector3(82,-1132,13),
		Vector3(84.9,-1120,12), Vector3(85,-1113,12), Vector3(83.8,-1107,14), Vector3(82.36,-1101,14),
		Vector3(79.4,-1089,13), Vector3(76,-1083,8), Vector3(73,-1079,6), Vector3(73,-1076,5.6),
		Vector3(76,-1073.6,5.6), Vector3(82,-1071.6,8), Vector3(87,-1070.1,8), Vector3(92,-1068,7),
		Vector3(93,-1064,7), Vector3(EXIT.x,EXIT.y,12)])
	return pts

static func underpass(dense: Array) -> Dictionary:
	var pts := PackedVector2Array()
	var speeds := PackedFloat32Array()
	var widths := PackedFloat32Array()
	var kind := PackedByteArray()
	var lane := PackedFloat32Array()
	var cum := PackedFloat32Array()
	var length := 0.0
	for goal in LOWER:
		var p := Vector2(goal.x,goal.y)
		if not pts.is_empty():
			length += p.distance_to(pts[-1])
		pts.append(p)
		speeds.append(goal.z)
		widths.append(1.85)
		kind.append(2)
		lane.append(0.0)
		cum.append(length)
	return {"ia":dense.find(FORK), "ib":dense.find(MERGE), "pts":pts, "cum":cum,
		"hw":widths, "dirt":kind, "vlim":speeds, "lane":lane, "len":length, "silos":true}

static func gate(props, opened: bool) -> void:
	var yard = props.get_node_or_null("RutaBascula")
	if yard != null:
		yard.race_open = opened
