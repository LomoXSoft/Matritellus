extends "res://scripts/obra.gd"
## Paso desde las escaleras del Arroyuelo. X recorre el arco, -Z mira al pasillo.
const R := 2.45
const SPRING := 1.94
const PINE := 0x134937
const RED := 0xa92d38
const GOLD := 0xe9b35d
const NEEDLES := [0x1e644c,0x184c43,0x246659,0x1b5245]

func build(lights) -> void:
	body = StaticBody3D.new()
	add_child(body)
	var batch = lights._group(self,Vector3.ZERO)
	for side in [-1,1]:
		var p := Vector3(side*R,0,0)
		cbox(p+Vector3.UP*0.32,Vector3(0.78,0.64,0.75),RED)
		cbox(p+Vector3.UP*0.63,Vector3(0.82,0.085,0.8),GOLD)
		cbox(p+Vector3.UP*0.32,Vector3(0.125,0.64,0.76),GOLD)
		var cs := CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(0.8,2.4,0.78)
		cs.position = p+Vector3.UP*1.2
		body.add_child(cs)
	# Espumillón de pino, dos vueltas de bombillas y paquetes atados por los dos lados.
	var stem := SPRING-0.65
	var length := 2*stem+PI*R
	var prev := Vector3(-R,0.65,0)
	for i in 81:
		var s := length*i/80
		var a := clampf((s-stem)/R,0,PI)
		var out := Vector3(-cos(a),sin(a),0)
		var p := out*R+Vector3.UP*(SPRING+minf(0,minf(s,length-s)-stem))
		if i>0: bar(prev,p,0.45,0.45,PINE)
		prev = p
		for k in 3:
			var dir := out.rotated(out.cross(Vector3.BACK),i*2.39+k*TAU/3)
			ball(p+dir*0.175,0.166,NEEDLES[(i+k)%4],0.88,6,4)
		for side in [-1,1]:
			var face: Vector3 = Vector3.BACK*side
			for j in 2:
				var pos := p+out*(0.154*sin(i*0.73+j*PI))+face*0.334
				lights._line(pos,pos+Vector3.UP*0.03,0.031,lights.WARM if (i+j)%3 else lights.ICE)
			if i%10==5:
				ball(p+face*0.323,0.095,RED if i%20==5 else GOLD,1,8,5)
			if i in [20,40,60]:
				var box_at := p+face*0.365
				cbox(box_at,Vector3(0.37,0.34,0.19),0xb2e3d7 if i!=40 else RED)
				cbox(box_at,Vector3(0.061,0.353,0.21),GOLD)
				cbox(box_at,Vector3(0.38,0.056,0.21),GOLD)
				for k in [-1,1]:
					ball(box_at+Vector3(k*0.078,0.205,0),0.087,GOLD,0.62,7,4)
	lights._finish(batch,88)
	_commit()
