extends RefCounted
## Por dos palmos. The two holdings share an unfenced edge off Camino de las Sierras.
## x goes towards the huerta, z goes away from the track. The survey stone is x=0.
const EDGE := Vector2(-765.25,770.7)
const ALONG := Vector2(0.9396926,0.3420201)
const INTO := Vector2(-0.3420201,0.9396926)
const STONE := 3.8
const WELL := 9.6
const SERIAL := "M-417"
const TREE := 17.0
const BACK := 43.1
# The back stone is two handspans off the white centre mark of the front one.
const PALM := 0.20
const BACK_X := -2.0*PALM
const LOOKS := {
	"rufino":{"shirt":0xa64532,"top":3,"bottom":2,"shoes":0x54351e,"shoe_type":1,
		"build":0.86,"scale":1.02,"skin":0xe1a070,"hair":0xafa69b,"hair_style":10,
		"hat":"straw","hat_band":0x654222,"face":4,"brows":1,"bags":1,"folding_rule":true},
	"gumersindo":{"shirt":0x254967,"top":14,"bottom":8,"shoes":0x2d3727,"shoe_type":1,
		"scale":0.96,"physique":"ternesco","skin":0xeeaf86,"hair":null,"brows":2,"eyes":2,
		"hat":"cap","hat_color":0x326b47,"emblem":0xffda73}
}

static func point(x: float,z: float) -> Vector2:
	return EDGE+ALONG*x+INTO*z

static func spawn(g) -> void:
	for id in LOOKS:
		var side := 1.0 if id=="rufino" else -1.0
		var n = g._make_npc(id,LOOKS[id].duplicate(),"old_m",point(side*1.21,STONE-0.18))
		n.still = true
		n.h = (point(0,STONE-1.0)-n.p).angle_to(Vector2.DOWN)
		n.sync()

## Each walks up his own side, checks the tractor and comes back to the hito.
## Returning counts as another encounter for the normal corrillos system.
static func rounds(id: String) -> Array:
	var s := 1.0 if id=="rufino" else -1.0
	return [{"p":point(5.1*s,4.0),"look":point(7.5*s,5.6)},
		{"p":point(2.1*s,WELL-1.3),"look":point(0,WELL)}]

## Tucked under the belt, with the three boxwood leaves and a brass rivet.
## Built before merging clothes so it stays on his model in the Agenda too.
static func ruler(c) -> void:
	var a := -0.62
	var frame := Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,-0.16)
	var centre := Basis(Vector3.UP,a)*Vector3(0,0.49,c._r(0.49)+0.051)
	var piece := func(pos: Vector3,dims: Vector3,colour: int):
		var m = c._acc("box",colour,centre+frame*pos,dims)
		m.basis = frame*m.basis
	for i in 3:
		piece.call(Vector3((i-1)*0.036,0,0),Vector3(0.032,0.27,0.027),0xf3be45 if i!=1 else 0xffdf8f)
	for j in 4:
		piece.call(Vector3(-0.027,0.028+j*0.022,0.015),Vector3(0.043 if j%2==0 else 0.024,0.006,0.005),0x6a371c)
	piece.call(Vector3(0,-0.063,0.016),Vector3(0.144,0.13,0.042),0x583524)
	piece.call(Vector3(0,-0.022,0.042),Vector3(0.144,0.023,0.012),0xa46639)
	c._acc("ball",0xbb812e,centre+frame*Vector3(0,0.113,0.018),Vector3.ONE*0.017)
