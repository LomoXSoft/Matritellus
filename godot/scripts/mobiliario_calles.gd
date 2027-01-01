extends RefCounted
## Survey of Madridejos only. Keys are metre cells of the original placements,
## not object indices. Keep the RNG sequence and the hand-built sites intact.
const Parts = preload("res://scripts/parts.gd")
const PUBLIC := 2

# Random positions on carriageways, gates, inside walls and isolated on rural verges.
const OMIT := {
	Vector2i(325,466):1, Vector2i(719,1741):1, Vector2i(651,1579):1, Vector2i(659,1589):1, Vector2i(-222,-402):1,
	Vector2i(895,-1061):1, Vector2i(12,-598):1, Vector2i(483,671):1, Vector2i(-675,-286):1, Vector2i(216,1254):1,
	Vector2i(1219,-344):1, Vector2i(-748,-18):1, Vector2i(298,-269):1, Vector2i(923,266):1, Vector2i(345,512):1,
	Vector2i(167,543):1, Vector2i(1243,651):1, Vector2i(1257,646):1, Vector2i(1287,623):1, Vector2i(52,435):1,
	Vector2i(62,450):1, Vector2i(-205,-64):1, Vector2i(231,-379):1, Vector2i(-863,-1701):1, Vector2i(-880,-1732):1,
	Vector2i(1303,477):1, Vector2i(-1251,343):1, Vector2i(-1225,343):1, Vector2i(-1203,333):1, Vector2i(269,-1572):1,
	Vector2i(280,-1648):1, Vector2i(256,1578):1, Vector2i(360,1637):1, Vector2i(705,1875):1, Vector2i(979,-1245):1,
	Vector2i(721,-1682):1, Vector2i(10,-1564):1, Vector2i(-1437,602):1, Vector2i(224,1235):1, Vector2i(802,-1392):1,
	Vector2i(774,-1635):1, Vector2i(887,-1178):1, Vector2i(903,-1159):1, Vector2i(931,-1168):1, Vector2i(152,1274):1,
	Vector2i(205,1313):1, Vector2i(-1078,353):1, Vector2i(1338,-1475):1, Vector2i(770,-968):1, Vector2i(1504,612):1,
	Vector2i(-1888,466):1, Vector2i(449,-1604):1, Vector2i(-1770,437):1, Vector2i(380,-1804):1, Vector2i(300,-1819):1,
	Vector2i(14,-1629):1, Vector2i(1650,679):1,
}

# Public squares and promenades. Other owners, park furniture and bespoke
# variants such as the ironwork on Los Arcos keep their original recipes.
const SQUARES := {
	Vector2i(-110,-679):1, Vector2i(-103,-677):1, Vector2i(-88,-673):1, Vector2i(-84,-672):1, Vector2i(-71,-665):1,
	Vector2i(-70,-655):1, Vector2i(-72,-648):1, Vector2i(-73,-645):1, Vector2i(-102,-661):1, Vector2i(-114,-668):1,
	Vector2i(-112,-667):1, Vector2i(-86,-662):1, Vector2i(-529,-394):1, Vector2i(-532,-395):1, Vector2i(-522,-403):1,
	Vector2i(-507,-403):1, Vector2i(-509,-401):1, Vector2i(-506,-394):1, Vector2i(-514,-403):1, Vector2i(-544,-702):1,
	Vector2i(-536,-700):1, Vector2i(-527,-699):1, Vector2i(-519,-697):1, Vector2i(-511,-696):1, Vector2i(-503,-695):1,
	Vector2i(-494,-693):1, Vector2i(-485,-692):1, Vector2i(-479,-671):1, Vector2i(-531,-691):1, Vector2i(-523,-691):1,
	Vector2i(-488,-677):1, Vector2i(741,307):1, Vector2i(742,305):1, Vector2i(742,299):1, Vector2i(150,441):1,
	Vector2i(186,454):1, Vector2i(227,469):1, Vector2i(250,477):1, Vector2i(165,453):1, Vector2i(214,471):1,
	Vector2i(242,481):1, Vector2i(-73,98):1, Vector2i(-82,12):1, Vector2i(-86,63):1, Vector2i(-84,34):1,
	Vector2i(-38,7):1, Vector2i(-76,-15):1,
}

# Previously half inside the raised promenade or standing below a paved apron.
const ON_PAVEMENT := {
	Vector2i(895,126):1, Vector2i(909,168):1, Vector2i(-845,-533):1, Vector2i(-843,-532):1, Vector2i(-841,-530):1,
	Vector2i(-838,-528):1, Vector2i(-836,-527):1, Vector2i(531,-753):1, Vector2i(532,-754):1, Vector2i(305,-1348):1,
	Vector2i(415,-651):1, Vector2i(-212,-40):1, Vector2i(-213,-38):1, Vector2i(-214,-36):1, Vector2i(-215,-35):1,
	Vector2i(-216,-33):1,
}

# No room for their footprint and a walking lane at these narrow façades.
const NO_BAY := {
	Vector2i(-378,-50):1, Vector2i(-376,-52):1, Vector2i(-374,-53):1, Vector2i(63,-376):1,
}

const MOVE := {
	Vector2i(-54,391): Vector2(-55.86,390.51), # Calle de las Viñas
	Vector2i(112,-546): Vector2(111.77,-545.84), # Calle de Victor Pradera
	Vector2i(748,618): Vector2(748.24,618.26), # Calle de Miguel Hernández
	Vector2i(-332,252): Vector2(-331.64,252.15), # Calle del Arroyuelo Bajo
	Vector2i(-302,248): Vector2(-301.67,248.70), # Calle del Arroyuelo Bajo
	Vector2i(-37,-1247): Vector2(-36.67,-1249.00), # Camino Viejo de Tembleque
	Vector2i(-462,-676): Vector2(-462.69,-672.23), # Calle de Úrsula Mayorga
	Vector2i(-232,-32): Vector2(-230.57,-35.45), # Calle del Arroyuelo Medio
	Vector2i(-615,-812): Vector2(-615.15,-814.21), # Carretera de Madridejos a Turleque
	Vector2i(668,590): Vector2(670.50,589.65), # Calle de Rafael Alberti
}

const ADD := [
	["bench", Vector2(-579.23,-721.42), -1.18842], # Carretera de Madridejos a Turleque
	["bench", Vector2(730.17,601.21), -0.22366], # Calle de Rafael Alberti
	["mailbox", Vector2(-231.42,-33.87), 1.07850], # Calle del Arroyuelo Medio
	["bin", Vector2(-299.84,248.46), -3.03206], # Calle del Arroyuelo Bajo
	["bin", Vector2(748.15,620.23), -1.60204], # Calle de Miguel Hernández
]

func place(props, kind: String, p: Vector2, heading: float, variant: int, manual := false) -> void:
	var cell := Vector2i(p.round())
	if manual:
		# Paseo del Cristo. Leave the end of the iron bench clear.
		if kind == "bin" and cell == Vector2i(242,481):
			p -= Vector2(1.23,0.44)
		if kind == "container" and NO_BAY.has(cell):
			return
		if kind in ["bench","bin"] and variant == 0 and SQUARES.has(cell):
			variant = PUBLIC
		var placed = props._prop(kind,p,heading,variant,(kind == "container" and ON_PAVEMENT.has(cell)) or (kind in ["bench","bin"] and variant == PUBLIC))
		if kind == "container":
			props.containers.append(placed)
		return
	if OMIT.has(cell):
		return
	p = MOVE.get(cell,p)
	if not props.bare(p):
		props._prop(kind,p,heading,variant if kind == "sign" else PUBLIC,kind != "sign")

func add(props) -> void:
	for row in ADD:
		if not props.bare(row[1]):
			props._prop(row[0],row[1],row[2],PUBLIC,true)

# A single coloured mesh per street model, shared by every matching body.
# Keep the normal break/repair cycle and the seat height used by asientos.gd.
var _street_meshes := {}

func model(body: RigidBody3D, kind: String) -> void:
	if _street_meshes.has(kind):
		var mi := MeshInstance3D.new()
		mi.mesh = _street_meshes[kind]
		body.add_child(mi)
		return
	if kind == "bench":
		const IRON := 0x303d3b
		for i in 4:
			body.add_child(Parts.part("box", 0xb37442 if i % 2 else 0xa66438, Vector3(0,0.458,0.216-0.123*i), Vector3(1.7,0.064,0.111)))
		for i in 3:
			var slat := Parts.part("box", 0xb97844 if i % 2 else 0xa66438, Vector3(0,0.61+0.112*i,-0.202-0.022*i), Vector3(1.7,0.098,0.048))
			slat.rotation.x = -0.19
			body.add_child(slat)
		for x in [-0.69,0.69]:
			for z in [-0.16,0.19]:
				body.add_child(Parts.part("box", IRON, Vector3(x,0.21,z), Vector3(0.065,0.42,0.076)))
			body.add_child(Parts.part("box", IRON, Vector3(x,0.392,0.023), Vector3(0.075,0.07,0.49)))
			var back := Parts.part("box", IRON, Vector3(x,0.627,-0.247), Vector3(0.064,0.47,0.055))
			back.rotation.x = -0.19
			body.add_child(back)
			body.add_child(Parts.part("box", IRON, Vector3(x,0.567,0.152), Vector3(0.044,0.19,0.05)))
			body.add_child(Parts.part("box", IRON, Vector3(x,0.66,-0.005), Vector3(0.052,0.038,0.41)))
	elif kind == "bin":
		for x in [-0.223,0.223]:
			body.add_child(Parts.part("box", 0x203c37, Vector3(x,0.425,0), Vector3(0.048,0.85,0.065)))
		body.add_child(Parts.part("cyl", 0x22624e, Vector3(0,0.399,0), Vector3(0.21,0.525,0.21)))
		body.add_child(Parts.part("cyl", 0x163832, Vector3(0,0.667,0), Vector3(0.221,0.044,0.221)))
		body.add_child(Parts.part("cyl", 0x2a7259, Vector3(0,0.864,0), Vector3(0.25,0.07,0.25)))
		body.add_child(Parts.part("cyl", 0xd7b676, Vector3(0,0.58,0), Vector3(0.214,0.025,0.214)))
	elif kind == "mailbox":
		const YELLOW := 0xe7a621
		const DARK := 0x203956
		body.add_child(Parts.part("cyl", DARK, Vector3(0,0.07,0), Vector3(0.315,0.14,0.315)))
		body.add_child(Parts.part("cyl", YELLOW, Vector3(0,0.74,0), Vector3(0.284,1.22,0.284)))
		body.add_child(Parts.part("cyl", DARK, Vector3(0,0.94,0), Vector3(0.292,0.054,0.292)))
		body.add_child(Parts.part("cyl", 0xf3b731, Vector3(0,1.37,0), Vector3(0.332,0.105,0.332)))
		body.add_child(Parts.part("ball", YELLOW, Vector3(0,1.41,0), Vector3(0.30,0.105,0.30)))
		body.add_child(Parts.part("box", DARK, Vector3(0,1.18,0.264), Vector3(0.37,0.105,0.064)))
		body.add_child(Parts.part("box", 0x101925, Vector3(0,1.18,0.298), Vector3(0.30,0.047,0.01)))
		body.add_child(Parts.part("box", DARK, Vector3(0,0.72,0.271), Vector3(0.264,0.17,0.04)))
		body.add_child(Parts.part("box", 0xfff5dd, Vector3(0,0.72,0.293), Vector3(0.228,0.14,0.01)))
		for side in [-1,1]:
			var flap := Parts.part("box", DARK, Vector3(side*0.055,0.755,0.301), Vector3(0.126,0.013,0.01))
			flap.rotation.z = side*0.57
			body.add_child(flap)
	Parts.merge_under(body)
	_street_meshes[kind] = (body.get_child(0) as MeshInstance3D).mesh

