extends Control
## The town copy and the two slips the farmers have kept. Leave the lower
## third to the usual dialogue, including touch controls and the name tab.
const P := preload("res://scripts/palmos.gd")
const GREEN := Color("255248")
const BLUE := Color("2a4664")
const RED := Color("a13c2c")
const SEPIA := Color("765634")
const PAGE := Rect2(-230,-178,460,356)
var receipts := false

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.095,0.06,0.035,0.56))
	var k := minf(size.x/1060.0,size.y/654.0)
	for i in 2:
		var s := -1 if i==0 else 1
		var centre := size*Vector2(0.5,0.335)+Vector2(235*s,7*s)*k
		draw_set_transform(centre,s*0.054,Vector2.ONE*k)
		draw_rect(Rect2(PAGE.position+Vector2(6,8),PAGE.size),Color(0.05,0.025,0,0.37))
		draw_rect(PAGE,Color("fff0cb") if i==0 else Color("fff7de"))
		draw_rect(PAGE,SEPIA,false,2.0)
		if not receipts and i==0:
			_plan()
		else:
			_bill(i)

func _write(text: String,y: float,px: int,ink: Color,x := 0.0,w := 398.0) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var fit := mini(px,floori(px*w/maxf(width,1.0)))
	draw_string(font,Vector2(x-w/2,y),text,HORIZONTAL_ALIGNMENT_CENTER,w,fit,ink)

func _plan() -> void:
	draw_rect(PAGE.grow(-11),GREEN,false,2.0)
	_write(Loc.t("palmos_archivo").to_upper(),-123,27,GREEN)
	_write("M A D R I D E J O S",-94,17,SEPIA)
	var field := Rect2(-193,-75,386,181)
	draw_rect(field,Color("e4e6c6"))
	for i in 19:
		draw_line(Vector2(-180+i*20,-75),Vector2(-180+i*20,106),Color(GREEN,0.12))
	for j in 9:
		draw_line(Vector2(-193,-65+j*20),Vector2(193,-65+j*20),Color(GREEN,0.12))
	draw_rect(field,GREEN,false,2)
	for j in 3:
		for i in 4:
			var tree := Vector2(-161+42*i,-48+39*j)
			draw_circle(tree,10,Color("8da465"))
			draw_circle(tree,10,GREEN,false,1.5,true)
			draw_circle(tree,2.2,GREEN)
	for i in 8:
		draw_line(Vector2(30+i*20,-58),Vector2(53+i*18,41),Color("b78a54"),5,true)
	draw_dashed_line(Vector2(0,-75),Vector2(0,106),RED,3.0,7.0)
	for y in [-75,106]:
		draw_rect(Rect2(-6,y-6,12,12),RED)
	draw_circle(Vector2(0,62),16,BLUE)
	draw_circle(Vector2(0,62),10,Color("e3efd7"),false,3,true)
	draw_circle(Vector2(0,9),12,Color("8da465"))
	draw_circle(Vector2(0,9),12,GREEN,false,2,true)
	_write("R. Yuste",83,22,GREEN,-99,150)
	_write("G. Privado",83,22,GREEN,99,150)
	_write(Loc.t("palmos_camino"),145,23,SEPIA)

func _bill(i: int) -> void:
	var ink := GREEN if i==0 else BLUE
	var words: Array = Loc.t("palmos_impreso")
	draw_rect(PAGE.grow(-12),ink,false,2)
	draw_rect(Rect2(-218,-166,436,65),ink)
	_write(words[1] if receipts else words[0],-123,29,Color("fff4d9"))
	for j in 3:
		draw_line(Vector2(-192,-34+56*j),Vector2(192,-34+56*j),Color(ink,0.38),1.5)
	var farmer := "Rufino Yuste" if i==0 else "Gumersindo Privado"
	_write(farmer if receipts else words[2],-48,28,ink)
	_write(words[3]+"   ·   "+P.SERIAL,7,25,ink)
	_write("60.000 ptas.",63,35,RED)
	_write(words[4] if receipts else words[5],112,18,SEPIA,59,261)
	_write("D.ª Eufrasia",143,26,BLUE,59,261)
	var stamp := Vector2(-139,113)
	for radius in [41,35]:
		draw_circle(stamp,radius,Color(RED,0.76),false,2,true)
	_write(words[6],119,16,RED,-139,79)
	# Staple, fold and the corner turned under in the toolbox.
	draw_line(Vector2(-208,-142),Vector2(-185,-158),Color("cfccad"),5,true)
	draw_line(Vector2(-229,32),Vector2(229,40),Color(SEPIA,0.11),3)
	draw_colored_polygon(PackedVector2Array([Vector2(196,178),Vector2(230,144),Vector2(196,144)]),Color("dac69d"))
