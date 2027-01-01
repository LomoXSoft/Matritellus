extends RefCounted
## Las Avenidas. The two yards are private, so they don't belong in the town's
## routing graph. Leave Villacañas on the return leg and rejoin the N-IVa.
const GRID := Vector2(719.7, -394.74)
const AHEAD := Vector2(730.1, -370.9)
const BEHIND := Vector2(678.1, -490.1)
const TURN_SPEED := 6.0

# x, z, speed limit in m/s before skill and weather. Enter on a wide arc,
# line up on the rubber marks and leave space to settle after each landing.
const LINE := [
	Vector3(314, -552.1, 21), Vector3(333.3, -569.3, 14),
	Vector3(344, -578.8, 8), Vector3(349, -582.1, 6), Vector3(352.5, -581.9, 6),
	Vector3(356.15, -578.36, 7), Vector3(361, -573, 8), Vector3(374, -565.5, 10),
	Vector3(386, -558.5, 9), Vector3(390, -555, 9), Vector3(394, -550.4, 9),
	Vector3(400, -544.5, 9), Vector3(409, -542.6, 12), Vector3(426, -542.6, 16),
	Vector3(440, -542.6, 16), Vector3(454, -542.6, 16), Vector3(466, -542.6, 16),
	Vector3(474, -542.6, 14), Vector3(484, -542.6, 11), Vector3(493, -542.25, 9),
	Vector3(500, -540.8, 8), Vector3(505, -537.1, 7), Vector3(508, -532, 7),
	Vector3(508.6, -526, 8), Vector3(508.6, -517, 8), Vector3(509.7, -509, 7),
	Vector3(514, -502, 7), Vector3(518, -500.1, 7), Vector3(523, -499.1, 7),
	Vector3(528, -497, 7), Vector3(533, -494.9, 7), Vector3(538.2, -494.35, 7),
	Vector3(544, -494.7, 9), Vector3(550.45, -495.41, 10), Vector3(556, -496.1, 13),
	Vector3(562, -497.45, 15), Vector3(568, -497.8, 15), Vector3(575, -497.8, 15),
	Vector3(584, -497.8, 14), Vector3(590, -497.6, 11), Vector3(595, -496.35, 9),
	Vector3(600, -494.1, 9), Vector3(605, -491.2, 9), Vector3(610, -487.85, 9),
	Vector3(615, -485.85, 9), Vector3(621, -485.84, 11), Vector3(635, -487.85, 14),
	Vector3(651, -489.7, 12), Vector3(660, -489.45, 10), Vector3(668, -487.6, 8),
	Vector3(674, -485.5, 7), Vector3(679.5, -481.7, 7), Vector3(682.2, -476, 9),
	Vector3(688.5, -466.3, 13),
]

# The 14 m checkpoint radius mustn't let someone on the road skip a yard.
const CONTROLS := [Vector2(333.3, -569.3), Vector2(374, -565.5), Vector2(409, -542.6),
	Vector2(474, -542.6), Vector2(508.6, -517), Vector2(538.2, -494.35),
	Vector2(595, -496.35), Vector2(635, -487.85), Vector2(682.2, -476)]

static func gates(props, opened: bool) -> void:
	for site in ["SaltoVendimia", "AtajoPlacas"]:
		var yard = props.get_node_or_null(site)
		if yard != null:
			yard.race_open = opened
