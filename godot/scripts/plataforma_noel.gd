extends "res://scripts/carroza_desfile.gd"
const RED := 0xcd293d
const GOLD := 0xffc33e
const GREEN := 0x126c53
const SNOW := 0xfff1dc
var song := preload("res://scripts/altavoz_cabalgata.gd").new()

func deck(paint: int) -> void:
	cbox(Vector3(0,0.802,0.2),Vector3(2.5,0.5,4.4),paint)
	cbox(Vector3(0,1.024,0.2),Vector3(2.57,0.151,4.45),SNOW)
	for i in 4:
		_xf = Transform3D(Basis(Vector3.UP,i*PI/2),Vector3(0,0,0.2))
		var r := 2.23 if i%2==0 else 1.29
		var count := 12 if i%2==0 else 21
		for j in count:
			var x := (j-(count-1)*0.5)*0.207
			ball(Vector3(x,0.97-0.174*absf(sin(PI*j/5)),r),0.061,LAMPS,1.0,7,4)
			if j%5==0: cbox(Vector3(x,0.745,r-0.053),Vector3(0.078,0.39,0.07),GOLD)
	_xf = Transform3D.IDENTITY
