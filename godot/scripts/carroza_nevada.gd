extends "res://scripts/plataforma_noel.gd"
## Muñeco de nieve con bufanda al viento y dos corros de copos.
const ICE := 0x82d2ee
const COAL := 0x20243c
var request := preload("res://scripts/murmullo.gd").new()
var spoken := -1
var head := Node3D.new()
var rings := []
var marchers := []
var snowballs := []

func build(parade) -> void:
	chassis(0x3980a9,ICE,"invierno",2)
	deck(0x286394)
	for i in 12:
		var a := TAU*i/12
		ball(Vector3(0.78*cos(a),1.146,0.2+1.664*sin(a)),0.39,SNOW,0.69,10,5)
	ball(Vector3(0,1.843,0.2),0.943,SNOW,0.93,20,13)
	for side in [-1,1]:
		var elbow := Vector3(side*1.07,2.38,0.2)
		bar(Vector3(side*0.61,2.05,0.2),elbow,0.085,0.078,0x71412b)
		bar(elbow,elbow+Vector3(0,0.28,0),0.074,0.079,0x71412b)
		bar(elbow,elbow+Vector3(side*0.172,0.18,0),0.061,0.067,0x71412b)
		for j in 3:
			ball(Vector3(0,1.51+0.32*j,0.2+side*(0.937-absf(j-1)*0.065)),0.095,COAL)
	drum(Vector3(0,2.414,0.2),0.768,0.699,0.237,RED)
	bar(Vector3(0.44,2.53,-0.36),Vector3(0.62,1.83,-0.661),0.273,0.069,RED)
	_commit_merged(trailer)
	trailer.add_child(head)
	head.position = Vector3(0,3.019,0.2)
	ball(Vector3.ZERO,0.642,SNOW,0.95,20,12)
	for side in [-1,1]:
		ball(Vector3(side*0.234,0.16,0.553),0.093,COAL)
		ball(Vector3(side*0.246,0.183,0.633),0.023,SNOW)
	for j in 7:
		var x := (j-3)*0.097
		ball(Vector3(x,-0.267+1.43*x*x,0.567-x*x*0.3),0.047,COAL)
	_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,0.013,0.584))
	drum(Vector3.ZERO,0.115,0.019,0.44,0xff8422)
	_xf = Transform3D(Basis(Vector3.BACK,-0.132),Vector3(0,0.451,0))
	drum(Vector3.ZERO,0.69,0.69,0.078,COAL,18)
	drum(Vector3.UP*0.071,0.462,0.509,0.489,COAL,18)
	drum(Vector3.UP*0.11,0.479,0.49,0.131,RED,18)
	_xf = Transform3D.IDENTITY
	_commit_merged(head)
	for side in [-1,1]:
		var ring := Node3D.new()
		trailer.add_child(ring)
		ring.position = Vector3(0,2.17,0.2)
		for i in 14:
			var a := i*TAU/14
			ball(Vector3(cos(a)*1.165,side*0.68+0.44*sin(3*a),sin(a)*1.165),0.051,LAMPS,1,7,5)
		_commit_merged(ring)
		rings.append(ring)
	for i in 6:
		var n = parade._actor(i+3,ICE if i%2 else 0x29648e,0.76+0.07*(i%3),"invierno")
		n.reparent(self,false)
		var snow := Node3D.new()
		n.inner.add_child(snow)
		ball(Vector3(0,0.84,0.592),0.213,SNOW)
		_commit_merged(snow)
		snowballs.append(snow)
		marchers.append(n)
	add_child(request)
	request.hide()
	request.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	song.install(trailer,preload("res://assets/navidad/desfile_nevada.ogg"),1.49)

func quiet() -> void:
	song.stop()
	request.hide()
	spoken = -1

func perform(route,s: float,seconds: float,night: float,dt: float,waiting: bool,gesture: float,gap: float,free: bool) -> void:
	place(route,s,night)
	head.rotation.y = PI+1.31*sin(seconds*0.83)
	head.rotation.x = 0.051+0.092*sin(seconds*2.7)+gesture*0.24
	for i in 2: rings[i].rotation.y = seconds*(0.72 if i else -0.65)
	for i in marchers.size():
		var n = marchers[i]
		var at := s+11.7-(i/2)*3.11
		var f: Vector2 = route.forward(at)
		var side := 1.0 if i%2 else -1.0
		var p: Vector2 = route.point(at)+f.orthogonal()*side
		n.position = Vector3(p.x,MapData.foot(p),p.y)
		n.rotation.y = atan2(f.x,f.y)+side*(0.36+gesture*0.54)
		n.anim(not waiting,dt,3.8)
		var h := 0.86+0.412*gesture+0.034*sin(i+seconds*4)
		n.box_hands(Vector3(-0.219,h,0.552),Vector3(0.219,h,0.552))
		snowballs[i].position.y = h-0.84
	request.hide()
	var age := fposmod(seconds,28.0)
	var camera := get_viewport().get_camera_3d()
	var pos: Vector3 = marchers[0].global_position+Vector3.UP*1.98
	if not free or gap>21 or age>=3 or camera==null or camera.is_position_behind(pos) or camera.global_position.distance_to(pos)>15:
		spoken = -1
		return
	request.text = Loc.t("na_noel_snow")
	var size := get_viewport().get_visible_rect().size
	request.follow(camera,pos,Rect2(size*Vector2(0.04,0.19),size*Vector2(0.92,0.69)),25.0)
	var beat := floori(age*6)
	if dt>0 and beat!=spoken and beat<15: Sfx.voice("aeioeoa"[beat%7],"kid",1.08)
	spoken = beat
