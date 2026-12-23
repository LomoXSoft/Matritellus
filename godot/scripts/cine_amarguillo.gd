extends RefCounted
## Calle del Amarguillo. The street runs from the brick garage at no. 2
## towards the paseo. Follow the back of the pizzeria, not its terrace.
const PIZZA := preload("res://scripts/sorpasso.gd")
const SITE := [Vector2(343.61,597.70),PIZZA.RING[7],PIZZA.RING[6],PIZZA.RING[5],
	PIZZA.RING[4],PIZZA.RING[3],PIZZA.RING[2],Vector2(337.26,575.27),
	Vector2(332.06,584.96),Vector2(339.06,588.70),Vector2(336.32,593.83)]
const OCHRE := 0xb9a98e
const GREEN := 0x364b31
const LEFT := 23.51
const RIGHT := 26.06

static func build(s) -> void:
	var h = s.h
	var w: float = s._frame(SITE[0],SITE[1])
	var render := "r"+str(OCHRE)
	var y: float = s._y(13.0,4.14)
	h._court_walk(w)
	# Ribbed brown gate in the lower wall of the adjacent garage.
	var garage: float = s._y(3.2,3.54)
	var cement := "r"+str(0xafa596)
	h.wall(0,5.79,h.FOOT,garage,0,0.31,[Rect2(1.63,h.FOOT,3.64,garage-0.31-h.FOOT)],cement)
	h._finca_door(1.63,3.64,garage-0.39,0x865534,true,false,true)
	h._cab(0.82,s._y(0.82,1.31),0.38,0.22)
	h.box(5.41,garage-0.72,0,0.19,0.13,0.026,0xd3cbbc)
	h._arroyo_wear(0,1.63,0.24,0.018,0x908571,2)
	# Raised panels with scooped ends. There is real sky above the dips.
	var low := y-0.79
	h.box(5.79,h.FOOT,-0.36,LEFT-5.79,low-h.FOOT,0.36,render)
	var limits := [5.79,11.61,17.43,LEFT]
	for i in 3:
		_panel(h,limits[i],limits[i+1],low,y,render)
	h._arroyo_wear(5.79,LEFT-5.79,0.33,0.016,"r"+str(0xa08d71),15)
	h._arroyo_wear(5.79,LEFT-5.79,0.13,0.023,0x897761,23)
	h._cab(10.11,s._y(10.11,0.32),0.29,0.31)
	for x in [7.6,9.5,13.2,15.2,19.1,21.0]:
		h.box(x,low-0.24,0,0.059,0.043,0.094,0x635244)
	# Tall green sheet gate, pedestrian leaf and a fixed upper panel.
	var top: float = s._y(25,4.18)
	h._finca_door(LEFT,RIGHT-LEFT,top,GREEN,true,false,true)
	h.box(LEFT,top-1.42,-0.077,RIGHT-LEFT,0.054,0.043,0x283827)
	h.box(RIGHT-1.13,top-2.85,-0.066,0.32,0.058,0.045,0x8e8d70)
	h.box(RIGHT-1.14,s._y(RIGHT,0.09),-0.073,0.88,0.16,0.02,0x44503a)
	h.box(LEFT-0.04,top,-0.32,RIGHT-LEFT+0.08,0.086,0.36,0x47543c)
	h.wall(RIGHT,w,h.FOOT,top+0.083,0,0.36,[Rect2(28.08,s._y(28.4,1.03),0.55,0.48)],render)
	h._arroyo_wear(RIGHT,w-RIGHT,0.46,0.019,"r"+str(0x96846e),11)
	var sill: float = s._y(28.4,1.03)
	h.box(28.08,sill,-0.32,0.55,0.48,0.05,0x222820)
	h.box(28.04,sill-0.052,-0.17,0.63,0.052,0.233,0xddd0b6)
	h._cab(30.17,s._y(30.17,1.26),0.51,0.53)
	h.box(30.26,sill+0.49,0,0.034,top-sill-0.86,0.044,0x554b40)
	h.box(30.12,top-0.91,0,0.31,0.53,0.17,0xbbb7a6)
	h._bar(Vector2(30.25,top-0.92),Vector2(w,top-1.02),0.042,0.022,0x473d37)
	_plaque(h,26.83,s._y(26.83,2.38))
	_store(h,s._y(13.0,3.24))
	# Short returns between existing party walls. No floor over the pizzeria.
	var d: float = s._frame(SITE[6],SITE[7])
	s._panels(0,d,2.86,cement,0x968974,4.1,false)
	d = s._frame(SITE[7],SITE[8])
	s._panels(0,d,2.89,cement,0x968974,4.1,false)

static func _panel(h,a: float,b: float,low: float,top: float,key) -> void:
	var bottom := low
	var left := a
	var right := b
	for i in range(1,9):
		var angle := PI*0.56*i/8.0
		var inset := sin(angle)*0.46
		var y := bottom+(top-bottom)*(1.0-cos(angle))/(1.0-cos(PI*0.56))
		var l := a+inset
		var r := b-inset
		for z in [0.0,-0.36]:
			h.quad(Vector3(left,low,z),Vector3(right,low,z),Vector3(r,y,z),Vector3(l,y,z),
				key,Vector3.BACK if z==0 else Vector3.FORWARD)
		for edge in [[left,l,Vector3.LEFT],[right,r,Vector3.RIGHT]]:
			h.quad(Vector3(edge[0],low,0),Vector3(edge[0],low,-0.36),
				Vector3(edge[1],y,-0.36),Vector3(edge[1],y,0),key,edge[2])
		left = l
		right = r
		low = y
	h.quad(Vector3(left,top,0),Vector3(right,top,0),Vector3(right,top,-0.36),
		Vector3(left,top,-0.36),key,Vector3.UP)

# The shed is the second part of 4685002, not the whole plot. Its last
# bay widens towards the rear, leaving a separate yard by the green gate.
static func _store(h,y: float) -> void:
	var wall := "r"+str(0xb9ad98)
	var front := -0.36
	var back := -16.18
	var ridge := y+0.62
	h.box(5.79,h.FOOT,back,0.27,y-h.FOOT,front-back,wall)
	h.box(5.79,h.FOOT,back,15.31,y-h.FOOT,0.25,wall)
	for z in [front,back]:
		var end := 20.03 if z==front else 21.1
		h._tile_plane(PackedVector3Array([Vector3(5.77,y,z),Vector3(end,y,z),
			Vector3(20.565,ridge,-8.27),Vector3(5.77,ridge,-8.27)]),false,"uralita")
		h.quad(Vector3(end,h.FOOT,z),Vector3(20.565,h.FOOT,-8.27),
			Vector3(20.565,ridge,-8.27),Vector3(end,y,z),wall,Vector3.RIGHT)
	h.tri(Vector3(5.79,y,front),Vector3(5.79,y,back),Vector3(5.79,ridge,-8.27),wall,Vector3.LEFT)
	h.box(5.74,ridge-0.045,-8.37,14.85,0.098,0.2,0xa7a29b)
	# The smaller garage yard has its own awning at the back.
	h._tile_plane(PackedVector3Array([Vector3(0,2.91,-4.97),Vector3(5.79,2.91,-4.97),
		Vector3(5.79,3.15,-8.26),Vector3(0,3.15,-8.26)]),false,"uralita")
	for x in [0.13,5.55]:
		h.box(x,h.FOOT,-5.1,0.096,2.91-h.FOOT,0.096,0x64594e)
	h.box(0,2.79,-5.1,5.79,0.12,0.11,0x665a50)

static func _plaque(h,x: float,y: float) -> void:
	h.box(x-0.4,y-0.267,0,0.8,0.534,0.037,0xb7b5a7)
	h.box(x-0.389,y-0.254,0.037,0.778,0.507,0.011,0xf4efd9)
	for dx in [-0.36,0.35]:
		for dy in [-0.222,0.21]:
			h.box(x+dx,y+dy,0.048,0.016,0.016,0.008,0x645950)
	# A miniature outdoor screen and three rows of seats on the old plan.
	h.box(x-0.31,y-0.19,0.048,0.62,0.26,0.006,0xd5c8ae)
	h.box(x-0.25,y+0.011,0.054,0.5,0.028,0.006,0x576a75)
	for i in 3:
		for j in 8:
			h.box(x-0.248+j*0.064,y-0.155+0.054*i,0.054,0.04,0.023,0.006,0x886651)
	var label := Label3D.new()
	label.text = "CINE DE VERANO"
	label.font_size = 64
	label.pixel_size = 0.00116
	label.outline_size = 0
	label.modulate = Color("39332c")
	label.transform = h._xf*Transform3D(Basis(),Vector3(x,y+0.157,0.057))
	label.visibility_range_end = 22
	h.add_child(label)
