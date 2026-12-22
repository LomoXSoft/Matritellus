extends Node2D
## Static layers redraw on resize and when changing stands. The moving birds and sights are on the parent.
const INK := Color("473d36")
var dice := RandomNumberGenerator.new()
var stand := 0

func set_stand(index: int) -> void:
	if stand!=index:
		stand = index
		queue_redraw()

func poly(coords: Array,c: Color) -> void:
	draw_colored_polygon(PackedVector2Array(coords),c)

func hill(y: float,height: float,phase: float,c: Color) -> void:
	var p := PackedVector2Array()
	for i in 81:
		var x := i*16.0
		p.append(Vector2(x,y+height*(sin(x/114+phase)+0.4*cos(x/46+phase)+0.21*sin(x/19))))
	p.append(Vector2(1280,720))
	p.append(Vector2(0,720))
	draw_colored_polygon(p,c)

func mill(x: float,y: float,k: float,angle: float) -> void:
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*k)
	poly([Vector2(-32,0),Vector2(-24,-83),Vector2(24,-83),Vector2(32,0)],Color("fff1d2"))
	poly([Vector2(12,0),Vector2(9,-83),Vector2(24,-83),Vector2(32,0)],Color("d9b295"))
	poly([Vector2(-30,-82),Vector2(0,-109),Vector2(30,-82)],Color("394457"))
	draw_rect(Rect2(-7,-22,14,22),Color("604536"))
	draw_rect(Rect2(-3,-54,7,9),INK)
	for j in 4:
		var u := Vector2.from_angle(angle+PI*0.5*j)
		var v := u.orthogonal()
		var base := Vector2(0,-78)
		# At this distance each lattice is only two pixels wide.
		draw_line(base,base+u*71,Color("524851"),3.2,true)
		draw_line(base+u*16+v*5,base+u*70+v*5,Color("685b5a"),8.0,true)
	draw_circle(Vector2(0,-78),4,INK,true,-1,true)
	draw_set_transform(Vector2.ZERO)

func olive(x: float,y: float,k: float) -> void:
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*k)
	for arm in [-1,1]:
		var points := PackedVector2Array([Vector2.ZERO,Vector2(-3,-17),Vector2(arm*15,-31),Vector2(arm*20,-52)])
		draw_polyline(points,Color("67412e"),6,true)
	for j in 3:
		var p := Vector2((j-1)*25,-46-12*(j%2))
		draw_circle(p,21,Color("394b37"),true,-1,true)
		draw_circle(p+Vector2(-3,-6),19,Color("65713b"),true,-1,true)
		draw_circle(p+Vector2(-8,-11),12,Color("909644"),true,-1,true)
	draw_set_transform(Vector2.ZERO)

# The two silhouettes share the same distance scale. Keep their feet on
# the ridge and their bearings fixed as the size changes.
const LANDMARK_SCALE := 0.48
const CASTLE_BASE := Vector2(760,306)

# The angular order from the park comes from the thirteen hitos in
# data/sierras.json. Separate the last two pairs so their sails read on mobile.
const MILLS := [
	Vector3(93,0.40,0.81),Vector3(184,0.43,0.55),Vector3(277,0.46,0.98),
	Vector3(359,0.44,0.70),Vector3(435,0.43,0.94),Vector3(502,0.40,0.51),
	Vector3(568,0.39,0.78),Vector3(933,0.40,0.63),Vector3(1019,0.38,1.02),
	Vector3(1081,0.355,0.72),Vector3(1144,0.34,0.93),Vector3(1198,0.32,0.59)]
const RIDGE := [Vector2(0,395),Vector2(93,346),Vector2(184,309),Vector2(277,292),
	Vector2(359,297),Vector2(435,308),Vector2(502,315),Vector2(568,320),Vector2(622,325),
	Vector2(692,313),Vector2(764,302),Vector2(839,310),Vector2(886,323),Vector2(933,317),
	Vector2(1019,338),Vector2(1081,347),Vector2(1144,357),Vector2(1198,368),Vector2(1280,405)]

func _crest(x: float) -> float:
	for i in range(1,RIDGE.size()):
		var end: Vector2 = RIDGE[i]
		if x<=end.x:
			var start: Vector2 = RIDGE[i-1]
			return remap(x,start.x,end.x,start.y,end.y)
	return 405

func _masonry(x: float,y: float,w: float,h: float,round_tower: bool) -> void:
	var stone := Color("b89574").lerp(Color("b47758"),stand*0.26)
	var shade := Color("876757").lerp(Color("78535b"),stand*0.26)
	var light := Color("e1b580")
	draw_rect(Rect2(x-1,y-1,w+2,h+1),Color("674739"))
	draw_rect(Rect2(x,y,w,h),stone)
	draw_rect(Rect2(x,y,w*0.28,h),shade)
	if round_tower:
		draw_rect(Rect2(x+w*0.28,y,w*0.18,h),Color("a77450"))
		draw_rect(Rect2(x+w*0.7,y,w*0.23,h),light)
	for i in floori(w*h/65.0):
		draw_rect(Rect2(x+dice.randf_range(1,w-5),y+dice.randf_range(4,h-1),3,1.5),Color("57392845"))
	draw_rect(Rect2(x-1,y,w+2,2),light)
	draw_rect(Rect2(x,y+3,w,2),shade)
	for j in range(0,int(w)-2,7):
		draw_rect(Rect2(x+j,y-4,4,5),shade if j<w*0.3 else stone)
		draw_line(Vector2(x+j,y-4),Vector2(x+j+4,y-4),light,1.2)
	for j in range(6,int(w)-3,12):
		draw_rect(Rect2(x+j,y+10,2,6),Color("563b35"))

func _calderico() -> void:
	var cliff := PackedVector2Array()
	for i in 321:
		var x := i*4.0
		cliff.append(Vector2(x,_crest(x)+dice.randf_range(-1.3,1.3)))
	cliff.append(Vector2(1280,430))
	cliff.append(Vector2(0,430))
	draw_colored_polygon(cliff,Color("b89d79").lerp(Color("a57564"),stand*0.30))
	for i in 50:
		var x := dice.randf_range(0,1280)
		var y := _crest(x)+dice.randf_range(4,18)
		if y<408:
			poly([Vector2(x,y),Vector2(minf(x+108,1280),418),Vector2(maxf(x-37,0),418)],Color("764f4619"))
	for i in 270:
		var x := dice.randf_range(0,1280)
		var y := _crest(x)+dice.randf_range(6,89)
		draw_line(Vector2(x,y),Vector2(x+dice.randf_range(2,10),y-1),Color("635d3b50") if i%3 else Color("fde6af4a"),1.4,true)
	var road := PackedVector2Array([Vector2(1125,407),Vector2(914,375),Vector2(896,369),Vector2(973,361),Vector2(947,351),Vector2(824,320),Vector2(779,313)])
	draw_polyline(road,Color("edd098"),1.7,true)
	for m in MILLS:
		mill(m.x,_crest(m.x)+1,m.y*LANDMARK_SCALE,m.z)
	# Castillo de la Muela, with the keep above the rounded towers and lower curtain.
	draw_set_transform(CASTLE_BASE*(1.0-LANDMARK_SCALE),0,Vector2.ONE*LANDMARK_SCALE)
	_masonry(685,276,150,34,false)
	_masonry(722,260,86,42,false)
	_masonry(742,236,39,59,false)
	_masonry(783,252,22,44,true)
	_masonry(698,258,23,48,true)
	_masonry(807,264,25,42,true)
	_masonry(713,281,93,29,false)
	_masonry(732,268,24,44,true)
	_masonry(674,273,21,41,true)
	_masonry(824,277,19,34,true)
	draw_circle(Vector2(774,298),5,INK)
	draw_rect(Rect2(769,298,10,12),INK)
	poly([Vector2(646,325),Vector2(689,310),Vector2(746,307),Vector2(798,305),Vector2(842,309),Vector2(864,325),Vector2(766,339)],Color("a67851"))
	for i in 34:
		var x := dice.randf_range(661,859)
		draw_line(Vector2(x,319),Vector2(x-6,328),Color("75513d55"),2,true)
	draw_set_transform(Vector2.ZERO)
	hill(394,13,2.1,Color("88764d"))
	# Whitewashed houses and terracotta roofs along the foot of the hill.
	var village_base := Vector2(808,412)
	draw_set_transform(village_base*0.27,0,Vector2.ONE*0.73)
	for row in 2:
		for i in 51:
			var x := 366+i*17+row*6
			var y := 403+row*14+sin(i*0.35)*5
			var h := dice.randf_range(10,22)
			draw_rect(Rect2(x,y-h,20,h),Color("fcdfb5") if i%3 else Color("dba781"))
			draw_rect(Rect2(x-1,y-h-2,21,4),Color("b85a38"))
			draw_rect(Rect2(x+5,y-h+5,4,5),Color("77574b"))
	draw_rect(Rect2(513,370,19,44),Color("e5c08b"))
	draw_rect(Rect2(513,370,6,44),Color("ba8159"))
	poly([Vector2(510,371),Vector2(523,353),Vector2(535,371)],Color("67525a"))
	draw_rect(Rect2(521,377,6,10),INK)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	dice.seed = 870
	var outer: Rect2 = transform.affine_inverse()*Rect2(Vector2.ZERO,get_parent().size)
	draw_rect(outer,Color("1a292a"))
	var sky: Color = [Color("358dc1"),Color("4886ae"),Color("5b608d")][stand]
	var light: Color = [Color("ffedbc"),Color("ffdc92"),Color("ffa15e")][stand]
	var sun := Vector2(1030-stand*70,184+stand*57)
	for j in 128:
		draw_rect(Rect2(0,j*4,1280,4.1),sky.lerp(light,pow(j/126.0,1.4-stand*0.34)))
	for radius in [119,94,69]:
		draw_circle(sun,radius,Color("fff5bf21"),true,-1,true)
	draw_circle(sun,52,Color("fff5bc"),true,-1,true)
	for cloud in [Vector3(90,158,1.0),Vector3(395,181,0.64),Vector3(734,149,0.69),Vector3(1165,214,0.80)]:
		draw_set_transform(Vector2(cloud.x,cloud.y),0,Vector2.ONE*cloud.z)
		for i in range(-4,5):
			draw_circle(Vector2(i*22,-9),dice.randf_range(12,20)+23*(1-absf(i)/4),Color("fff8df").lerp(Color("ffbf84"),stand*0.42))
		draw_line(Vector2(-101,8),Vector2(98,8),Color("f7e5cd").lerp(Color("f79f70"),stand*0.42),10,true)
		draw_rect(Rect2(-123,18,145,3),Color("fff1d095"))
	draw_set_transform(Vector2.ZERO)
	hill(349,26,1.5,Color("9fa2a4"))
	hill(382,21,0.8,Color("847e88"))
	_calderico()
	hill(417,10,3.8,Color("83873d"))
	hill(439,11,0.4,Color("e7a848"))
	poly([Vector2(0,466),Vector2(445,445),Vector2(885,524),Vector2(0,610)],Color("d78336"))
	poly([Vector2(1280,416),Vector2(577,514),Vector2(1280,545)],Color("adb24d"))
	for i in 16:
		draw_line(Vector2(0,520+8*i),Vector2(510,450+1.6*i),Color("bd672c"),3,true)
		draw_line(Vector2(790+32*i,520),Vector2(1100+13*i,442),Color("818736"),3,true)
	for i in 12:
		olive(755+i*46,473-i*3,0.32)
	hill(516,13,0.6,Color("f1bd56"))
	for i in 650:
		var start := Vector2(dice.randf_range(0,1280),dice.randf_range(535,696))
		draw_line(start,start+Vector2(dice.randf_range(2,10),-dice.randf_range(4,22)),Color("d88b38"),2,true)
	olive(55,571,1.55)
	olive(1198,548,1.57)
	olive(1100,536,0.78)
	hill(622,16,3.3,Color("996231"))
	for i in 620:
		var p := Vector2(dice.randf_range(0,1280),dice.randf_range(622,730))
		var tip := p+Vector2(dice.randf_range(-19,25),-dice.randf_range(29,72))
		var col: Color = [Color("885227"),Color("c9812e"),Color("f7c454"),Color("e89c37")][i%4]
		draw_line(p,tip,col,2,true)
		draw_line(tip,tip+(tip-p)*0.22,col,6,true)
	for i in 5:
		draw_set_transform(Vector2(32+320*i,605+sin(i*3.1)*12))
		for j in 9:
			var p := Vector2(-60+j*15,dice.randf_range(-22,8))
			draw_circle(p,27,Color("43532e"),true,-1,true)
			draw_circle(p-Vector2(3,8),22,Color("6b772b"),true,-1,true)
			draw_circle(p-Vector2(6,16),12,Color("92933c"),true,-1,true)
			if j%3==0:
				draw_circle(p,5,Color("ea5629"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
