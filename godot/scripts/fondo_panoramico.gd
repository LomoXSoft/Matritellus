extends RefCounted
## The desk is painted outside the illustration in the same local coordinates.
## Reuse the bare planks between the book and cup, never the printed controls.
const SIZE := Vector2(1440,810)
const WOOD := Rect2(415,0,810,810)
var _desk: Texture2D

func clear() -> void:
	_desk = null

func paint(canvas: Control, margin: Vector2, sheet := SIZE, bottom := -1.0) -> void:
	if bottom < 0.0:
		bottom = margin.y
	if margin.x < 0.01 and margin.y < 0.01 and bottom < 0.01:
		return
	if _desk == null:
		_desk = load("res://assets/testamento/mesa.png")
	# Only shade exposed pixels. Overlap the sheet by one unit to avoid
	# exposing the scene at fractional scales. Draw the illustration last.
	var h := sheet.y+margin.y+bottom
	if margin.x > 0.0:
		_plank(canvas,Rect2(-margin.x,-margin.y,margin.x+1,h),false)
		_plank(canvas,Rect2(sheet.x-1,-margin.y,margin.x+1,h),true)
	if margin.y > 0.0:
		_plank(canvas,Rect2(0,-margin.y,sheet.x,margin.y+1),false)
	if bottom > 0.0:
		_plank(canvas,Rect2(0,sheet.y-1,sheet.x,bottom+1),true)
	var frame := Rect2(Vector2.ZERO,sheet)
	canvas.draw_rect(frame.grow(6),Color("260d06a8"),false,12)
	canvas.draw_rect(frame.grow(5),Color("c48644"),false,2)

func _plank(canvas: Control, dest: Rect2, far_edge: bool) -> void:
	var crop := dest.size/maxf(dest.size.x/WOOD.size.x,dest.size.y/WOOD.size.y)
	var origin := WOOD.end-crop if far_edge else WOOD.position
	canvas.draw_texture_rect_region(_desk,dest,Rect2(origin,crop),Color("b6a090"))
