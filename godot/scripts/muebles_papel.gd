extends Control
## Painted lettering and paper shared by the furniture catalogue and the plan.
const Menu = preload("res://scripts/menu.gd")
const WALL := Menu.LIME
const INK := Menu.INK
const BLUE := Menu.ANIL
const RED := Menu.ALMAGRE
const MUTED := Menu.MUTED
const PAPER := Color("fffcef")
const SAND := Color("efe6cf")
const RULE := Color("d7cdb6")
const SHADE := Color("d4bd9b")
const OLIVE := Color("355e3f")
const GOLD := Color("f6c451")
const WOOD := Color("985737")

func _box(r: Rect2,c: Color,radius := 6,edge := Color.TRANSPARENT,stroke := 0) -> void:
	var shape := StyleBoxFlat.new()
	shape.bg_color = c
	shape.set_corner_radius_all(radius)
	shape.border_color = edge
	shape.set_border_width_all(stroke)
	draw_style_box(shape,r)

func _sheet(r: Rect2) -> void:
	_box(Rect2(r.position+Vector2(2,4),r.size),SHADE,8)
	_box(r,PAPER,8,RULE,1)

func _ribbon(p: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([p,p+Vector2(20,0),p+Vector2(20,39),p+Vector2(10,31),p+Vector2(0,39)]),RED)

func _rule(x: float,y: float,w: float) -> void:
	draw_line(Vector2(x,y),Vector2(x+w,y),RULE,1)

func _label(words: String,r: Rect2,px: int,ink: Color,left := false,scripted := false,marked := false) -> void:
	if words.is_empty():
		return
	var f: Font = Menu.paint_font() if scripted else ThemeDB.fallback_font
	if Loc.lang=="ja" and Loc.cjk!=null:
		f = Loc.cjk
	var w := f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w>r.size.x:
		px = maxi(11,floori(px*r.size.x/w))
		w = f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var centre := r.get_center()
	if left:
		centre.x = r.position.x+w*0.5
	if marked:
		var mid := centre+Vector2(0,px*0.69)
		draw_colored_polygon(Transform2D(Menu.LEAN*0.36,mid)*Menu.brush_stroke(minf(w+9,r.size.x),0,minf(0.55,px/60.0)),RED)
	var baseline := centre+Vector2(-w*0.5,(f.get_ascent(px)-f.get_descent(px))*0.5)
	draw_string(f,baseline,words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func _pen(words: String,r: Rect2,px: int,ink: Color,mark := false,left := false) -> void:
	_label(words,r,px,ink,left,true,mark)

func _footer(wall: Rect2,hints: Array,touch_note: String) -> void:
	var y := wall.end.y-58
	draw_rect(Rect2(wall.position.x,y,wall.size.x,58),BLUE)
	if Touch.on:
		_pen(touch_note,Rect2(40,y,1200,56),24,PAPER)
		return
	var slot := 1240.0/hints.size()
	for i in hints.size():
		var pair: Array = hints[i]
		var width := clampf(16+String(pair[0]).length()*10,31,slot*0.42)
		var key := Rect2(31+i*slot,y+15,width,28)
		_box(key,Color.TRANSPARENT,4,Color("fffcefaa"),1)
		_label(pair[0],key.grow(-2),15,PAPER)
		_label(pair[1],Rect2(key.end.x+6,y,slot-width-17,57),16,PAPER,true)

func _chevron(at: Vector2,direction: Vector2,ink: Color,radius: float) -> void:
	var d := direction*radius
	var a := d.orthogonal()
	draw_polyline(PackedVector2Array([at-d*0.52+a,at+d*0.52,at-d*0.52-a]),ink,3.8,true)

## A scale rule and a carpenter's pencil on the margins, away from the draggable surface.
func _tools(board: Transform2D,frame: Rect2) -> void:
	var edge := frame.position.x-33
	if edge<89:
		return
	var p := Vector2(30+edge*0.46,frame.get_center().y-10)
	draw_set_transform_matrix(board*Transform2D(0.085,p))
	_box(Rect2(-13,-143,32,292),Color("67433032"),3)
	_box(Rect2(-16,-146,32,292),Color("e7b970"),3,Color("9e6038"),1)
	draw_rect(Rect2(-13,-145,4,290),Color("f4d296"))
	for i in 57:
		var y := 140-i*5
		draw_line(Vector2(15,y),Vector2(3 if i%5==0 else 9,y),Color("724025"),1)
	draw_circle(Vector2(-5,-132),3.7,WOOD,true,-1,true)
	draw_circle(Vector2(-5,-132),2.6,WALL,true,-1,true)
	p = Vector2(frame.end.x+edge*0.53,frame.get_center().y+38)
	draw_set_transform_matrix(board*Transform2D(0.19,p))
	_box(Rect2(-6,-109,18,228),Color("67433038"),4)
	_box(Rect2(-9,-113,18,226),BLUE,3)
	draw_rect(Rect2(-7,-95,5,205),Color("7e9be0"))
	draw_rect(Rect2(5,-95,4,205),Color("294782"))
	draw_rect(Rect2(-9,-113,18,13),Color("ca6745"))
	draw_rect(Rect2(-10,-101,20,10),Color("a7a5a0"))
	draw_rect(Rect2(-10,-99,20,3),Color("e3e1d6"))
	draw_colored_polygon(PackedVector2Array([Vector2(-9,111),Vector2(9,111),Vector2(0,141)]),Color("deb075"))
	draw_colored_polygon(PackedVector2Array([Vector2(-3,131),Vector2(3,131),Vector2(0,141)]),INK)
	draw_set_transform_matrix(board)

## Front elevations on the inventory sheet. Use the actual finish for purchased pieces.
const ORIGINAL := {
	"heredada":"bed","armario":"wardrobe","mesilla":"nightstand","pie_cama":"rug",
	"silla_casa":"chair","mesa_casa":"table","maceta":"plant","nevera":"fridge",
	"comedor":"table","platos":"shelves","alfombrilla":"rug","sofa_casa":"sofa",
	"butaca_casa":"armchair","alfombra_roja":"rug","mesa_salon":"table","tele_casa":"tv",
	"libreria":"shelves","escritorio":"nightstand","alfombra_azul":"rug","mesa_estudio":"table","baul_casa":"chest"
}
func _icon(board: Transform2D,id: String,model: Array,p: Vector2,k: float) -> void:
	var kind: String = ORIGINAL.get(id,"") if model.is_empty() else model[2]
	var c := Color("b37c4a") if model.is_empty() else Color.hex((int(model[6])<<8)|255)
	var line := Color("53382a")
	var light := Color("ffe6af")
	draw_set_transform_matrix(board*Transform2D(0,Vector2.ONE*k,0,p))
	match kind:
		"festive":
			match id:
				"na_abeto":
					_box(Rect2(-6,9,12,11),WOOD,2,line,1)
					for y in [-8,0,9]:
						var w: float = 13.0+y*0.49
						draw_colored_polygon(PackedVector2Array([Vector2(0,y-13),Vector2(w,y+4),Vector2(-w,y+4)]),c)
						draw_circle(Vector2(5,y+1),2.3,GOLD)
						draw_circle(Vector2(-4,y+2),2.2,RED)
					draw_circle(Vector2(0,-20),3.7,GOLD)
				"na_flor":
					_box(Rect2(-10,3,20,15),WOOD,4,line,1)
					for i in 6:
						var v := Vector2.RIGHT.rotated(i*TAU/6)
						draw_circle(v*13-Vector2.UP*4,5,c)
						draw_circle(v*8+Vector2.UP*5,6,RED)
					draw_circle(Vector2.UP*5,4,GOLD)
				"na_velas":
					for i in 3:
						var x := i*12-12
						_box(Rect2(x-4,-3-i*5,8,15+i*5),RED,2,line,1)
						draw_circle(Vector2(x,-7-i*5),3,GOLD)
					_box(Rect2(-22,8,44,10),c,5,line,1)
				"na_portal":
					draw_polyline(PackedVector2Array([Vector2(-23,-5),Vector2(0,-19),Vector2(23,-5)]),c,4)
					for side in [-1,1]:
						draw_line(Vector2(18*side,-9),Vector2(18*side,14),line,3)
						draw_circle(Vector2(side*9,3),5,BLUE if side>0 else OLIVE)
						draw_circle(Vector2(side*9,-3),4,GOLD)
					_box(Rect2(-23,11,46,5),WOOD,2,line,1)
					draw_circle(Vector2(0,7),5,light)
		"mirror":
			_box(Rect2(-20,-17,40,34),c,3,line,2)
			_box(Rect2(-15,-12,30,24),Color("b7d4da"),1,line,1)
			draw_line(Vector2(-9,6),Vector2(1,-8),PAPER,2.5)
		"frame":
			_box(Rect2(-18,-15,36,30),c,2,line,2)
			_box(Rect2(-13,-10,26,20),PAPER,1)
			draw_colored_polygon(PackedVector2Array([Vector2(-9,-6),Vector2(7,-6),Vector2(3,-2),Vector2(6,1),Vector2(1,6),Vector2(-9,6)]),Color("8f6fae"))
		"telly":
			for s in [-1,1]:
				draw_line(Vector2(0,-12),Vector2(9*s,-21),line,1.6)
			_box(Rect2(-20,-12,40,27),c,3,line,2)
			_box(Rect2(-10,-8,26,19),Color("83948f"),5,line,1)
			for y in [-4,3]:
				draw_circle(Vector2(-15,y),2.2,GOLD)
		"clock":
			_box(Rect2(-11,-20,22,40),c,3,line,2)
			draw_circle(Vector2(0,-7),8,light)
			draw_line(Vector2(0,-7),Vector2(0,-13),line,1.6)
			draw_line(Vector2(0,-7),Vector2(4,-5),line,1.6)
			draw_line(Vector2(0,4),Vector2(2,12),GOLD,1.6)
			draw_circle(Vector2(2,13),2.6,GOLD)
		"pot","bear","ball","doll","cactus":
			var icon = preload("res://scripts/dibujo_mercao.gd").texture(id)
			if icon != null:
				draw_texture_rect(icon,Rect2(-27,-27,54,54),false)
		"bed":
			_box(Rect2(-20,-17,40,30),WOOD,4,line,2)
			_box(Rect2(-17,-13,34,11),PAPER,4,line,1)
			_box(Rect2(-23,-5,46,16),Color("91afc3") if id=="heredada" else c,4,line,2)
			_box(Rect2(-23,6,46,7),WOOD,1,line,1)
		"coaster":
			for j in 6:
				draw_circle(Vector2.ZERO,17-2.6*j,line if j%2==0 else light,true,-1,true)
		"basket","pouf" when id in ["espuerta","serijo"]:
			_box(Rect2(-19,-11,38,26),c,7,line,2)
			for j in 3:
				draw_line(Vector2(-17,j*6-3),Vector2(17,j*6-3),light,2)
			if id=="espuerta":
				_box(Rect2(-18,-10,36,7),line,3)
				for s in [-1,1]:
					draw_arc(Vector2(12*s,-9),5,PI,TAU,12,line,3,true)
		"rug":
			for s in [-1,1]:
				for y in range(-10,11,4):
					draw_line(Vector2(19*s,y),Vector2(24*s,y),WOOD,1.7)
			_box(Rect2(-20,-13,40,26),BLUE if id=="alfombra_azul" else c if id=="esterilla" else RED,3,line,1)
			_box(Rect2(-16,-9,32,18),Color("e9be90"),2,light,2)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-6),Vector2(9,0),Vector2(0,6),Vector2(-9,0)]),WOOD)
		"chair","bench","table","round","console":
			var w := 13 if kind in ["chair","round"] else 21
			for s in [-1,1]:
				draw_line(Vector2((w-4)*s,0),Vector2((w-3)*s,16),line,3)
			if kind=="chair":
				_box(Rect2(-11,-17,22,18),c,3,line,2)
			_box(Rect2(-w,-4,w*2,9),c,2,line,2)
		"sofa","armchair","wing","pouf":
			var w := 18 if kind!="sofa" else 24
			if kind!="pouf":
				_box(Rect2(-w+4,-14,2*w-8,20),c,5,line,2)
			_box(Rect2(-w,-3,2*w,16),c.lightened(0.17),5,line,2)
			if kind=="sofa":
				draw_line(Vector2(0,-12),Vector2(0,5),line,1)
			draw_line(Vector2(-w+5,6),Vector2(w-5,6),line,1.5)
		"nightstand","lamp","tablelamp","globes","coatstand","plant":
			draw_line(Vector2(0,-10),Vector2(0,14),line,3)
			draw_line(Vector2(-10,14),Vector2(10,14),line,3)
			if kind=="plant" or kind=="coatstand":
				for s in [-1,1]:
					draw_line(Vector2.ZERO,Vector2(10*s,-10),line,2)
					draw_circle(Vector2(10*s,-10),6 if kind=="plant" else 3,OLIVE if kind=="plant" else WOOD)
				if kind=="plant":
					_box(Rect2(-9,1,18,13),RED,3,line,1)
			else:
				_box(Rect2(-12,-17,24,14),GOLD if kind=="nightstand" else c,5,line,2)
				if kind=="nightstand":
					_box(Rect2(-14,2,28,14),WOOD,2,line,2)
					draw_circle(Vector2(0,8),2,light)
		"trophy":
			for x in [-12,12]:
				draw_arc(Vector2(x,-7),6,0,TAU,16,GOLD,3)
			_box(Rect2(-11,-15,22,18),GOLD,6,line,1)
			draw_line(Vector2.ZERO,Vector2(0,12),GOLD,6)
			_box(Rect2(-12,10,24,7),WOOD,2)
		_:
			var tall := kind in ["wardrobe","fridge","shelves"]
			var w := 14 if tall else 21
			var h := 18 if tall else 10
			for s in [-1,1]:
				draw_line(Vector2(s*(w-3),11),Vector2(s*(w-3),16),line,3)
			_box(Rect2(-w,-h,2*w,h+13),Color("dfded5") if kind=="fridge" else c,2,line,2)
			if kind=="tv" or kind=="vanity":
				_box(Rect2(-14,-19,28,14),INK if kind=="tv" else Color("c9e2e4"),2,line,1)
			if kind in ["shelves","records","fridge"]:
				draw_line(Vector2(-w,-4),Vector2(w,-4),line,1.5)
				draw_line(Vector2(-w,5),Vector2(w,5),line,1.5)
			else:
				draw_line(Vector2(0,-h),Vector2(0,12),line,1.5)
				draw_line(Vector2(-14,0),Vector2(-7,0),GOLD,3)
				draw_line(Vector2(6,0),Vector2(14,0),light,2)
				draw_circle(Vector2(6,0),2.6,PAPER if id=="aparador_eufrasia" else GOLD)
	draw_set_transform_matrix(board)
