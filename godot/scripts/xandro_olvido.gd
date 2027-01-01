extends RefCounted
## Eslalon de la Estación. Both roads run between the same two controls.
const FORK := Vector2(526.2,339.3)
const JOIN := Vector2(460.4,495.9)
# Place an existing sample of the long straight in front of the grey gate.
# It stays at least 10 m east of the beginning of the Bienvenida shortcut.
static func align_merge(dense: Array) -> void:
	var ib := dense.find(JOIN)
	if ib > 1 and dense.has(FORK):
		dense[ib-1] = JOIN.move_toward(dense[ib-2],18.3)

const LINE := [
	Vector3(FORK.x,FORK.y,11), Vector3(520.5,356.2,19), Vector3(509.1,396.8,22),
	Vector3(500.9,428,20), Vector3(496,446,15), Vector3(493.9,457.3,12),
	Vector3(493.65,465.1,11), Vector3(492.8,470.6,10.5), Vector3(492.05,475,10),
	Vector3(491.4,478.4,7), Vector3(489.1,480.7,6), Vector3(485.4,482.6,6),
	Vector3(481.8,484.3,6), Vector3(479.7,486.2,5.8), Vector3(478,490,5),
	Vector3(476.8,495.8,4.2), Vector3(475.3,498.15,4.6), Vector3(472.3,498.6,5),
	Vector3(466,497,6), Vector3(JOIN.x,JOIN.y,6)
]

static func gates(props, opened: bool) -> void:
	var site = props.get_node_or_null("BajadaOlvido")
	if site:
		site.race_open = opened

static func branch(dense: Array, lane: PackedFloat32Array) -> Dictionary:
	var ia := dense.find(FORK)
	var ib := dense.find(JOIN,ia+1)
	if ia < 0 or ib <= ia+1:
		return {}
	# File through the tight turn before splitting up and before La Prensa.
	for k in range(1,ib+1):
		# Two passing cars can wedge each other against the facade in Juan XXIII.
		var street: Vector2 = dense[k]
		if street.distance_squared_to(Vector2(455,29)) < 45*45 or (k>=ia-3 and k<=ia) or k>=ib-5:
			lane[k] = 0.0
	var pts := PackedVector2Array()
	var cum := PackedFloat32Array()
	var vlim := PackedFloat32Array()
	var dirt := PackedByteArray()
	var hw := PackedFloat32Array()
	var centre := PackedFloat32Array()
	var dist := 0.0
	for p: Vector3 in LINE:
		var q := Vector2(p.x,p.y)
		if not pts.is_empty():
			dist += pts[-1].distance_to(q)
		pts.append(q)
		cum.append(dist)
		vlim.append(p.z)
		centre.append(0)
		dirt.append(0)
		hw.append(2.0)
	for k in range(pts.size()-2,-1,-1):
		vlim[k] = minf(vlim[k],sqrt(vlim[k+1]*vlim[k+1]+14.0*(cum[k+1]-cum[k])))
	return {"olvido":true,"ia":ia,"ib":ib,"pts":pts,"cum":cum,"len":dist,
		"hw":hw,"lane":centre,"dirt":dirt,"vlim":vlim,"centre":Vector2(490,454)}

