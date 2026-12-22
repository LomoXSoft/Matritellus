extends "res://scripts/carroza_reyes.gd"
## Sobre el mismo remolque, dos patines de madera dorada y un asiento corrido.
const RED := 0xc01830
const WINE := 0x791b35
const GREEN := 0x0b6449

func _init() -> void:
	noel = true

func _deck() -> void:
	cbox(Vector3(0,0.784,0.2),Vector3(2.5,0.596,4.4),GREEN)
	cbox(Vector3(0,1.076,0.2),Vector3(2.52,0.094,4.43),FUR)
	cbox(Vector3(0,1.49,1.23),Vector3(2.13,0.77,2.13),WINE)
	cbox(Vector3(0,1.892,1.23),Vector3(2.19,0.131,2.17),RED)
	for s in [-1,1]:
		var x: float = s*1.164
		# El tiro va por delante. El banco mira hacia atrás para saludar a las aceras.
		var profile := [Vector2(-1.85,1.65),Vector2(-1.72,1.39),Vector2(-1.49,1.22),
			Vector2(-0.88,1.16),Vector2(-0.12,1.45),Vector2(0.35,1.95),Vector2(1.46,2.28),Vector2(1.91,2.77),Vector2(2.31,2.84)]
		for j in range(1,profile.size()):
			var a: Vector2 = profile[j-1]
			var b: Vector2 = profile[j]
			var p := Vector3(x,a.y,a.x)
			var q := Vector3(x,b.y,b.x)
			var lo := Vector3(x,1.087,a.x)
			var hi := Vector3(x,1.087,b.x)
			quad(lo,hi,q,p,RED,Vector3.RIGHT*s)
			quad(p,q,hi,lo,WINE,Vector3.LEFT*s)
			bar(p,q,0.101,0.098,GOLD)
			ball(p,0.071,LAMPS)
		var prev := Vector3(x,0.467,2.28)
		bar(prev,Vector3(x,0.467,-1.62),0.108,0.12,GOLD)
		prev = Vector3(x,0.467,-1.62)
		for j in range(1,17):
			var a := PI*1.49*j/16
			var tip := Vector3(x,0.826-0.36*cos(a),-1.62-0.36*sin(a))
			bar(prev,tip,0.101,0.122,GOLD)
			prev = tip
		for j in 17:
			ball(Vector3(s*1.268,0.88-0.159*absf(sin(PI*j/8)),-1.79+j*0.25),0.058,LAMPS)
		for j in 4:
			var p := Vector3(s*(0.283+0.538*(j%2)),1.356,-1.713+j/2*0.487)
			cbox(p,Vector3.ONE*0.462,[RED,BLUE,0x138954,0xef9263][j])
			cbox(p,Vector3(0.074,0.485,0.479),GOLD)
			cbox(p,Vector3(0.471,0.487,0.075),FUR)
			for k in [-1,1]: ball(p+Vector3(k*0.076,0.263,0),0.089,GOLD,0.61)
	for j in 11:
		ball(Vector3((j-5)*0.229,0.789,-2.015),0.062,LAMPS)
	cbox(Vector3(0,2.256,2.266),Vector3(2.32,1.133,0.131),RED)
	for j in 3:
		_star(Vector3((j-1)*0.71,2.36,2.36),0.245,LAMPS)
	_commit_merged(trailer)

func _seat(i: int) -> void:
	var seat := Node3D.new()
	trailer.add_child(seat)
	seat.position = [Vector3(0,1.961,0.98),Vector3(0.637,1.128,-0.558),Vector3(-0.637,1.128,-0.558)][i]
	seat.rotation.y = [PI,PI-0.52,PI+0.52][i]
	var k := 1.0 if i==0 else 0.79
	seat.scale = Vector3.ONE*k
	cbox(Vector3(0,0.234,0),Vector3(1.03,0.468,0.78),GREEN)
	cbox(Vector3(0,0.494,0),Vector3(1.09,0.107,0.846),FUR)
	cbox(Vector3(0,0.884,-0.483),Vector3(1.121,1.43,0.205),RED)
	for side in [-1,1]:
		cbox(Vector3(side*0.516,0.845,-0.46),Vector3(0.09,1.54,0.232),GOLD)
		ball(Vector3(side*0.516,1.635,-0.46),0.101,LAMPS)
	_commit_merged(seat)
	var n := Actor.new()
	n.merge_ok = true
	var figure := n.sit(wardrobe.noel_costume(i),false)
	seat.add_child(n)
	n.add_child(figure)
	n.position = Vector3(0,0.285,0.156)
	wardrobe.dress_noel(n,i)
	kings.append(n)
