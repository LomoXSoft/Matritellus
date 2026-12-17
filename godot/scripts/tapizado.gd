extends "res://scripts/obra.gd"

func _pad(mid: Vector3,size: Vector3,colour: int,tilt := 0.0) -> void:
	# Rounded upholstery, bevelled top and bottom, with the crease between adjacent cushions left visible.
	var old := _xf
	_xf = old*Transform3D(Basis(Vector3.RIGHT,tilt),mid)
	var h := size.y*0.5
	var w := size.x*0.5
	var d := size.z*0.5
	var r := minf(0.072,minf(h,minf(w,d))*0.56)
	var outline := PackedVector2Array([Vector2(-w+r,-d),Vector2(w-r,-d),Vector2(w,-d+r),Vector2(w,d-r),Vector2(w-r,d),Vector2(-w+r,d),Vector2(-w,d-r),Vector2(-w,-d+r)])
	for i in 8:
		var p := outline[i]
		var q := outline[(i+1)%8]
		var n := Vector3(q.y-p.y,0,p.x-q.x).normalized()
		var a := Vector3(p.x,0,p.y)
		var b := Vector3(q.x,0,q.y)
		var rise := Vector3.UP*(h-r*0.5)
		quad(a-rise,b-rise,b+rise,a+rise,colour,n)
		for s in [-1.0,1.0]:
			var up: Vector3 = Vector3.UP*s
			var v := a-a.sign()*r*0.44+up*h
			var u := b-b.sign()*r*0.44+up*h
			quad(a+rise*s,b+rise*s,u,v,colour,(n+up).normalized())
			tri(up*h,v,u,colour,up)
	_xf = old
