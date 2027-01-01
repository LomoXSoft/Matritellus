extends "res://scripts/parcela.gd"
## Return walls at the entrances to the two farmyards on Camino de las
## Aspas. The tall street fronts and their existing gates are casas_calles.
const GREY := 0x7d8480
const EDGE := 0xc3b9a2
const STEEL := 0x514f48

func build(owner_props) -> void:
	W = owner_props.world
	name = "CorralesAspas"
	owner_props.add_child(self)
	_mats["polvo"] = W._tmat(0xc9ac83,"tierra",3.1)
	_west()
	_east()
	_barn()
	_commit()

# Step the panels to meet the old walls. One collision per straight run.
func _return_wall(a: Vector2,b: Vector2,h: float,key) -> void:
	var w := face(a,b)
	var n := ceili(w/3.3)
	var low := minf(MapData.height(a),MapData.height(b))-.35
	var top := low
	for i in n:
		var x := w*i/n
		var y := MapData.height(a.lerp(b,(i+.5)/n))+h
		top = maxf(top,y)
		box(x-.012,low,-.12,w/n+.024,y-low,.24,key)
		box(x,y,-.17,w/n,.105,.34,EDGE)
		box(x-.102,low,-.165,.204,y-low+.16,.33,"hormigon")
		if key=="white":
			box(x+.105,y-1.11,-.127,w/n-.21,.018,.254,GREY)
	box(w-.12,low,-.17,.24,top-low+.17,.34,"hormigon")
	solid(_xf*Vector3(w*.5,(top+low)*.5,0),Vector3(w+.2,top-low+.12,.29),_xf.basis.get_euler().y)
	home()

func _west() -> void:
	# The edge angles inwards to the corner of the brick store.
	var a := Vector2(-684.75,-665.06)
	var b := Vector2(-694.3,-666.68)
	var c := Vector2(-704.98,-670.06)
	_return_wall(a,b,3.54,"white")
	_return_wall(b,c,3.54,"white")
	_lay_map(PackedVector2Array([a,b,c,Vector2(-704.3,-672.4),Vector2(-708.25,-673.8),
		Vector2(-706.84,-686.8),Vector2(-694.7,-684.95)]),.034,"polvo")
	# Open bay against the store, a draining roof and stacks of timber.
	face(Vector2(-705.6,-685.6),Vector2(-706.85,-674.7))
	for x in [.12,5.48,10.77]:
		box(x,25.61,-4.59,.16,3.53,.16,STEEL)
		bar(Vector3(x,28.95,-4.68),Vector3(x,29.52,1.42),.13,.14,STEEL)
	bar(Vector3(-.2,28.91,-4.55),Vector3(11.02,28.91,-4.55),.18,.21,GREY)
	for j in 35:
		var x := -.15+j*.32
		bar(Vector3(x,29.08,-4.8),Vector3(x,29.67,1.43),.325,.095,0x939c9e if j%5 else 0x798486)
	for i in 2:
		for j in 6+i*2:
			box(.74+5.25*i,25.97+j*.165,-3.69,3.84,.147,1.51,0xa07b53 if j%2 else 0xb3986c)
	home()

func _east() -> void:
	var a := Vector2(-676.8,-672.77)
	var b := Vector2(-666.28,-677.75)
	var c := Vector2(-670.65,-687.2)
	_return_wall(a,b,2.38,"brick")
	_return_wall(b,c,2.38,"brick")
	_return_wall(Vector2(-680.34,-692.17),Vector2(-673.94,-693.79),2.18,"brick")
	_lay_map(PackedVector2Array([a,b,c,Vector2(-674.05,-693.72),Vector2(-680.35,-692.14),
		Vector2(-675.32,-683.75),Vector2(-681.45,-680.63)]),.034,"polvo")
	# Worn sheet roof with a slight pitch and two translucent strips.
	face(Vector2(-681.97,-680.42),Vector2(-675.37,-683.74))
	for i in 23:
		var x := i*.32+.19
		var far := 10.96-i*.057
		bar(Vector3(x,28.79,-.08),Vector3(x,28.61,-far),.325,.11,0xc0caca if i in [6,7,17,18] else GREY)
		bar(Vector3(x-.15,28.85,-.08),Vector3(x-.15,28.67,-far),.04,.04,EDGE)
	box(0,28.55,-.16,7.49,.25,.17,GREY)
	box(.13,25.33,.012,.12,3.31,.13,GREY)
	for i in 3:
		box(1.16+1.91*i,27.23,-.03,1.49,.66,.085,STEEL)
		for j in 3:
			box(1.22+1.91*i+j*.47,27.29,.061,.41,.54,.035,0x718182)
	home()

func _barn() -> void:
	# Existing whitewashed barn. Keep the field entrance beside it clear.
	var w := face(Vector2(-684.4,-637.39),Vector2(-680.02,-652.5))
	var y := MapData.height(Vector2(-681.4,-647.6))
	box(.06,y-.42,-.038,w-.12,.94,.13,0x978775)
	for x in [1.73,5.02]:
		box(x,y+1.63,-.04,2.11,.76,.14,STEEL)
		for i in 5:
			box(x+.08+.4*i,y+1.72,.114,.34,.58,.04,0x738288)
		box(x-.08,y+1.55,.09,2.27,.1,.19,EDGE)
	for j in 2:
		var x := 8.53+j*2.59
		box(x,y-.07,.014,2.56,2.95,.13,0x566660)
		for k in 13:
			box(x+.064+k*.2,y-.03,.15,.058,2.86,.043,0x475550)
		for dy in [.13,1.44,2.67]:
			box(x,y+dy,.183,2.56,.087,.055,STEEL)
	box(8.28,y+2.9,.04,5.64,.15,.31,STEEL)
	box(8.12,y-.16,.02,.17,3.22,.19,EDGE)
	box(14.03,y-.16,.02,.17,3.22,.19,EDGE)
	home()
