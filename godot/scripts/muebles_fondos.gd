extends "res://scripts/muebles_papel.gd"
## Shop signs and the slice of showroom behind the rotating model.

func _sign(store: String,font: Font) -> void:
	match store:
		"cash_mover":
			_box(Rect2(119,11,502,64),Color("21478e"),3)
			var yellow := Color("ffcd38")
			draw_string(font,Vector2(130,59),"CASH MOVER",HORIZONTAL_ALIGNMENT_CENTER,357,46,yellow)
			draw_string(font,Vector2(492,54),"Muebles",HORIZONTAL_ALIGNMENT_CENTER,115,24,yellow)
		"alameda_decoracion":
			draw_string(font,Vector2(40,48),"ALAMEDA",HORIZONTAL_ALIGNMENT_CENTER,660,49,Color("49332b"))
			draw_string(ThemeDB.fallback_font,Vector2(40,73),"D E C O R A C I Ó N",HORIZONTAL_ALIGNMENT_CENTER,660,17,Color("503329"))
			for x in [220,456]:
				draw_rect(Rect2(x,66,64,2),Color("b38a50"))
		"tulio":
			_box(Rect2(164,11,412,64),Color("284c7b"),3)
			draw_rect(Rect2(169,70,402,2),Color("ffe6ad"))
			draw_string(font,Vector2(164,57),"MUEBLES TULIO",HORIZONTAL_ALIGNMENT_CENTER,412,40,Color("ffefd7"))

func _wash(top: float,bottom: float,a: Color,b: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(40,top),Vector2(700,top),Vector2(700,bottom),Vector2(40,bottom)]),PackedColorArray([a,a,b,b]))

func _backdrop(store: String,floor_y: int) -> void:
	match store:
		"cash_mover": _warehouse(floor_y)
		"alameda_decoracion": _parquet(floor_y)
		"tulio": _window_display(floor_y)

func _warehouse(y: int) -> void:
	_wash(87,y,Color("f3f5ef"),Color("c7d1d1"))
	var cobalt := Color("315991")
	draw_rect(Rect2(40,87,660,14),cobalt)
	draw_rect(Rect2(40,101,660,4),Color("263b5840"))
	for x in [82,644]:
		draw_rect(Rect2(x,100,14,y-100),cobalt)
		draw_rect(Rect2(x+12,100,6,y-100),Color("263b5866"))
	for x in [134,512]:
		draw_rect(Rect2(x-3,104,144,11),Color("79909b"))
		draw_rect(Rect2(x,106,138,7),Color("fffef1"))
	draw_rect(Rect2(40,y-39,660,30),cobalt)
	draw_rect(Rect2(40,y-45,660,3),cobalt)
	draw_rect(Rect2(40,y-9,660,9),Color("545f6a"))
	_wash(y,526,Color("b6bfc3"),Color("e1e3df"))
	var grout := Color("86939a99")
	for i in range(-3,4):
		var dx := i*92
		var t := minf(1.0,(330.0/maxi(1,absi(dx))-1.0)/0.67)
		draw_line(Vector2(370+dx,y),Vector2(370+dx*(1+0.67*t),lerpf(y,526,t)),grout,1.3)
	for fraction in [0.0,0.13,0.29,0.49,0.73]:
		draw_rect(Rect2(40,lerpf(y,526,fraction),660,1.3),grout)

func _parquet(y: int) -> void:
	_wash(87,y,Color("fcf4df"),Color("e1caa7"))
	draw_rect(Rect2(40,87,144,y-87),Color("35594e"))
	draw_rect(Rect2(184,87,3,y-87),Color("c49a57"))
	for x in range(610,700,10):
		draw_rect(Rect2(x,87,10,y-87),Color("73513a"))
		draw_rect(Rect2(x,87,7,y-87),Color("b6885b"))
		draw_rect(Rect2(x,87,1,y-87),Color("dbac76"))
	for centre in [Vector2(80,141),Vector2(116,166),Vector2(147,129)]:
		draw_line(Vector2(centre.x,87),centre,Color("d4b673"),2)
		draw_rect(Rect2(centre.x-5,centre.y-21,10,10),Color("d4ad62"))
		draw_circle(centre,21,Color("ffdf8922"),true,-1,true)
		draw_circle(centre,15,Color("fff9e1"),true,-1,true)
	draw_rect(Rect2(40,y-11,660,11),Color("785238"))
	_wash(y,526,Color("ba8655"),Color("ebc799"))
	for j in 10:
		var top := lerpf(y,526,j/10.0)
		var h := (526-y)/10.0
		draw_rect(Rect2(40,top,660,h),Color("fff4dc22") if j%2 else Color("8c51270a"))
		draw_rect(Rect2(40,top,660,1),Color("935f3980"))
		for i in 3:
			var x := 56+214*i+(89*j)%201
			draw_line(Vector2(x,top),Vector2(x+(x-370)*0.024,top+h),Color("935f3980"),1)

func _window_display(y: int) -> void:
	_wash(87,y,Color("ffdf9f"),Color("d8975f"))
	var frame := Color("463637")
	draw_rect(Rect2(40,87,660,12),frame)
	draw_rect(Rect2(60,99,620,4),Color("fff0bc"))
	for x in [40,690]:
		draw_rect(Rect2(x,98,10,y-98),frame)
	# The two peaks and sun in the print over the sofa on Calle del Santo.
	draw_rect(Rect2(77,119,128,64),Color("9c6a37"))
	draw_rect(Rect2(81,123,120,56),Color("f6e5c4"))
	draw_circle(Vector2(165,141),10,Color("d18c52"),true,-1,true)
	for x in [81,127]:
		draw_colored_polygon(PackedVector2Array([Vector2(x,179),Vector2(x+37,146),Vector2(x+74,179)]),Color("46635c"))
	draw_rect(Rect2(40,y-13,660,13),frame)
	_wash(y,526,Color("a4563c"),Color("d6895f"))
	for inset in [9,15]:
		draw_rect(Rect2(40,y,660,526-y).grow(-inset),Color("efb882"),false,2)
	draw_rect(Rect2(618,144,5,y-140),Color("a57037"))
	_box(Rect2(594,y,53,6),Color("d4ac64"),3)
	draw_circle(Vector2(620,149),44,Color("ffe5a355"),true,-1,true)
	draw_colored_polygon(PackedVector2Array([Vector2(600,122),Vector2(640,122),Vector2(656,168),Vector2(584,168)]),Color("fff0bd"))
	draw_rect(Rect2(584,168,72,3),Color("c58b4f"))
