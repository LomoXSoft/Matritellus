extends "res://scripts/parcela.gd"
## One interaction point for the HUD. Each phone owns its calls and breakage.
const Phone = preload("res://scripts/cabina_telefono.gd")
const CORNER := Vector2(109.53,-108.73)
const ALONG := Vector2(0.08294148,0.99655442) # From Regidor towards Madrid
const OUT := Vector2(-ALONG.y,ALONG.x)
var terradas := Phone.new()
var constitucion := Phone.new()
var arcos := Phone.new()

func build(world,p: Vector2,out: Vector2) -> void:
	W = world
	name = "Cabinas"
	W.add_child(self)
	terradas.build(W,p,out)
	var street := CORNER+ALONG*4.12+OUT*1.82
	W.sin_muebles.append(Rect2(street-Vector2(1.7,2.4),Vector2(3.4,4.8)))
	_pavement()
	constitucion.build(W,street,-ALONG)
	# Between the last two barred windows as seen from Calle Zaragoza.
	var hall = W.plaza
	var bay: float = (hall.BAYS/2-1)*hall.BAY
	var wall: Vector2 = hall.spot(bay,-hall.ARCADE)
	var mount: Vector2 = hall.spot(bay,-hall.ARCADE+0.332)
	arcos.build(W,mount,mount-wall,true)

func register(g) -> void:
	for phone in [terradas,constitucion,arcos]:
		g.props.adopt(phone.kiosk,phone.at,"cabina",0.48 if phone.wall_mounted else 0.85,5.0)

func near(g) -> bool:
	return terradas.near(g) or constitucion.near(g) or arcos.near(g)

func use(g) -> void:
	for phone in [terradas,constitucion,arcos]:
		if phone.near(g):
			phone.use(g)
			return

# The generic road ribbons leave only a metre of pavement here. Restore
# the chequered strip in the photo, keeping the shopfront side walkable.
func _pavement() -> void:
	_frame(CORNER,ALONG,MapData.height(CORNER))
	var step := 0.445
	for row in 18:
		var a := row*step
		var b := a+step
		var width_a := _width(a)
		var width_b := _width(b)
		for col in 6:
			var l := col*step
			if l>=maxf(width_a,width_b):
				break
			var r := l+step
			var p := CORNER+ALONG*a
			var q := CORNER+ALONG*b
			var ink := 0xaf8b84 if (row+col)%2==0 else 0xcac1b6
			quad(_on(p+OUT*minf(l,width_a),0.065),_on(q+OUT*minf(l,width_b),0.065),
				_on(q+OUT*minf(r,width_b),0.065),_on(p+OUT*minf(r,width_a),0.065),ink,Vector3.UP)
		var v := _on(CORNER+ALONG*a+OUT*width_a,0.065)
		var w := _on(CORNER+ALONG*b+OUT*width_b,0.065)
		var lip := Vector3.BACK*0.13
		quad(v,w,w+lip,v+lip,0xb7b2a7,Vector3.UP)
		quad(v+lip,w+lip,w+lip-Vector3.UP*0.119,v+lip-Vector3.UP*0.119,0x948f88,Vector3.BACK)
	# Finish the short return along Regidor.
	var end := _on(CORNER,0.065)
	var corner := _on(CORNER+OUT*(_width(0.0)+0.13),0.065)
	quad(end,corner,corner-Vector3.UP*0.12,end-Vector3.UP*0.12,0x948f88,Vector3.LEFT)
	_commit()

static func kerb(row: int) -> Vector2:
	var x := row * 0.445
	return CORNER + ALONG * x + OUT * (_width(x) + 0.13)

static func _width(x: float) -> float:
	return 2.67-1.42*smoothstep(5.33,8.01,x)-0.58*(1.0-smoothstep(0.0,0.89,x))
