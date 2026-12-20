extends "res://scripts/rodillos.gd"
## Double-decker display. Highlight the selected pair of windows when
## moving the hand in the regular game dialogue, including on gamepad.
const RED := Color("bd2931")
const GLASS := Color("142636")
const CREAM := Color("fff3dc")
const GOLD := Color("ffd16c")
var last := -1

func _process(_dt: float) -> void:
	if not is_instance_valid(machine) or not machine.transfer:
		return
	var prompt = machine.G._ask
	if prompt!=null and last!=prompt.sel:
		last = prompt.sel
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(machine):
		return
	_tile(Rect2(10,9,396,270),Color(0,0,0,0.42),29)
	_tile(Rect2(9,0,398,271),GOLD,28)
	_tile(Rect2(13,4,390,263),RED,25)
	for s in [0,1]:
		var x: int = 2+392*s
		_tile(Rect2(x,55,20,47),GLASS,6)
		_tile(Rect2(x+4,60,12,34),Color("8ca8b5"),4)
		_tile(Rect2(49+270*s,252,48,30),GLASS,7)
	_tile(Rect2(37,12,342,36),GLASS,9)
	_tile(Rect2(41,16,46,28),GOLD,6)
	_center("7",Vector2(64,29),23,GLASS)
	_center(machine.NAMES[machine.model].to_upper(),Vector2(230,29),23,CREAM)
	for i in 3:
		var x := 37+116*i
		var selected: bool = machine.transfer and machine.G._ask!=null and machine.G._ask.sel==i
		for row in 2:
			var y := 55+82*row
			var winner: bool = machine.won_lines.has(row)
			_tile(Rect2(x,y,110,76),GOLD if winner or selected else GLASS,10)
			_tile(Rect2(x+4,y+4,102,68),Color("ffea92") if winner else (Color("ffdc86") if selected else CREAM),7)
			draw_texture_rect(machine.icons[machine.values[i+3*row]],Rect2(x+24,y+7,62,62),false)
		if machine.transfer:
			_tile(Rect2(x+26,115,58,38),GLASS,14)
			_center(str(i+1),Vector2(x+46,134),22,GOLD if selected else CREAM)
			var col := GOLD if selected else CREAM
			draw_line(Vector2(x+67,123),Vector2(x+67,145),col,2.7,true)
			for s in [-1,1]:
				var p := Vector2(x+67,134+11*s)
				draw_polyline(PackedVector2Array([p+Vector2(-5,-6*s),p,p+Vector2(5,-6*s)]),col,2.6,true)
		elif machine.fixed<3:
			_tile(Rect2(x+14,131,82,6),Color("70ffb3") if i<machine.fixed else (GOLD if i==machine.fixed else GLASS),3)
	_tile(Rect2(75,220,266,34),GLASS,10)
	for side in [0,1]:
		var p := Vector2(49+318*side,237)
		draw_circle(p,17,GLASS)
		draw_circle(p,13,GOLD)
		draw_circle(p,9,CREAM)
	var text: String = Loc.t("bus_next")%mini(machine.fixed+1,3)
	if machine.transfer:
		text = Loc.t("bus_transfer")
	elif machine.fixed==3:
		text = "+%d €"%machine.prize
	_center(text,Vector2(208,236),20,GOLD if machine.prize or machine.transfer else CREAM)
