extends RefCounted
## Room-local grid in half metres. Use the actual house collision boxes for each renovation.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const State = preload("res://scripts/casa_estado.gd")
const CLEAR := 0.38
const CELL := 0.5
const DECORATE := Vector2(0,2.7)
var rooms := {}
var house

func build(home) -> void:
	house = home
	rooms.clear()
	var shell = home if home.state==0 else home.estados[home.state-1]
	for row in home.rooms():
		var key: String = row[0]
		if key=="escalera":
			continue
		var area := Rect2(row[1],row[3],float(row[2])-row[1],float(row[4])-row[3])
		var grid := Vector2i((area.size/CELL+Vector2.ONE*0.001).floor())
		var blocks := []
		for part in shell.body.get_children():
			if not part is CollisionShape3D or not part.shape is BoxShape3D:
				continue
			var tr: Transform3D = home.transform.affine_inverse()*part.transform
			var size: Vector3 = part.shape.size
			var box: AABB = tr*AABB(-size*0.5,size)
			if box.end.y<=row[5]+0.02 or box.position.y>=row[5]+2.0:
				continue
			var rect := Rect2(box.position.x,box.position.z,box.size.x,box.size.z).intersection(area)
			if rect.size.x>0.009 and rect.size.y>0.009:
				blocks.append(rect)
		var anchors := []
		match key:
			"sala":
				anchors = [home.in_spawn-home.INSIDE,Vector2(0,0.51),DECORATE]
				if home.state>=3:
					anchors.append(Vector2(area.position.x+0.46,State.LEFT_DOOR.x+0.45))
				if home.state>=4:
					anchors.append(Vector2(area.end.x-0.46,State.RIGHT_DOOR.x+0.5))
				if home.state>=5:
					anchors.append(home.back_door-home.INSIDE)
			"bano":
				anchors = [Vector2(area.end.x-0.46,State.LEFT_DOOR.x+0.45),Vector2(area.get_center().x,2.38)]
			"salon":
				anchors = [Vector2(area.position.x+0.46,State.RIGHT_DOOR.x+0.5),Vector2(area.position.x+1.16,2.5)]
			"arriba":
				anchors = [home.back_spawn-home.INSIDE,Vector2(home.back_spawn.x-home.INSIDE.x,area.position.y+0.41)]
		rooms[key] = {"area":area,"grid":grid,"blocks":blocks,"anchors":anchors,"y":row[5]}

func footprint(piece: Dictionary) -> Rect2:
	if piece.get("original",false):
		return Cat.Home.bounds(piece,house.state)
	var room: Dictionary = rooms[piece.room]
	return Rect2(room.area.position+Vector2(piece.x,piece.z)*CELL,Vector2(Cat.cells(piece.sku,piece.turn))*CELL)

func centre(piece: Dictionary) -> Vector3:
	var p := footprint(piece).get_center()
	var lift := 0.026
	if Cat.Home.INFO.has(piece.sku):
		lift = 0.004 if Cat.Home.rug(piece.sku) else 0.0
	return Vector3(p.x,rooms[piece.room].y+lift,p.y)

func limits(piece: Dictionary) -> Vector2i:
	return rooms[piece.room].grid-Cat.cells(piece.sku,piece.turn)

func validate(piece: Dictionary,all: Array) -> String:
	if not rooms.has(piece.room):
		return "mob_out"
	var max_cell := limits(piece)
	if not piece.get("original",false) and (piece.x<0 or piece.z<0 or piece.x>max_cell.x or piece.z>max_cell.y):
		return "mob_out"
	var room: Dictionary = rooms[piece.room]
	var rect := footprint(piece)
	var occupied: Array = room.blocks.duplicate()
	var rug := Cat.Home.rug(piece.sku)
	var access := []
	if piece.sku in ["armario","heredada"]:
		access.append(piece)
	for block in room.blocks:
		if rect.grow(-0.002).intersects(block):
			return "mob_busy"
	for p in all:
		if p.room==piece.room and p.uid!=piece.uid:
			var other := footprint(p)
			var mat := Cat.Home.rug(p.sku)
			# The original dining chairs tuck a few centimetres under the table.
			var inset := 0.03 if p.get("original",false) and piece.get("original",false) else 0.002
			if rug==mat and rect.grow(-inset).intersects(other):
				return "mob_busy"
			if not mat:
				occupied.append(other)
			if p.sku in ["armario","heredada"]:
				access.append(p)
	if rug:
		return ""
	occupied.append(rect)
	if not connected(room,occupied,access):
		return "mob_block"
	return ""

func front(piece: Dictionary) -> Vector2:
	return [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][int(piece.turn)%4]

## The default doorway to the wardrobe and the old bedside spot stay where
## they were until edited. A rotated bed may also be reached from its foot.
func approaches(piece: Dictionary) -> Array:
	var rect := footprint(piece)
	var f := front(piece)
	var mid := rect.get_center()
	if piece.sku=="armario":
		return [mid+f*(rect.size*0.5+Vector2.ONE*0.75)]
	if piece.get("original",false):
		return [Vector2(0.77,4.7)]
	var points := []
	for dir in [f.orthogonal(),-f.orthogonal(),f]:
		points.append(mid+dir*(rect.size*0.5+Vector2.ONE*0.55))
	return points

## The player's capsule must fit along the route, not just at the two ends.
func connected(room: Dictionary,occupied: Array,access: Array = [],chosen: Dictionary = {}) -> bool:
	var area: Rect2 = room.area
	var nav := AStarGrid2D.new()
	nav.region = Rect2i(Vector2i.ZERO,Vector2i((area.size*10).round())+Vector2i.ONE)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for x in nav.region.size.x:
		for y in nav.region.size.y:
			var p := Vector2(x,y)*0.1
			if p.x<CLEAR or p.y<CLEAR or p.x>area.size.x-CLEAR or p.y>area.size.y-CLEAR:
				nav.set_point_solid(Vector2i(x,y))
	for box in occupied:
		var b: Rect2 = box.grow(CLEAR-0.001)
		var lo := Vector2i(((b.position-area.position)*10).ceil())
		var hi := Vector2i(((b.end-area.position)*10).floor())
		nav.fill_solid_region(Rect2i(lo,hi-lo+Vector2i.ONE).intersection(nav.region))
	var start := Vector2i.ZERO
	for point in room.anchors:
		var cell := Vector2i(((point-area.position)*10).round())
		if not nav.is_in_boundsv(cell) or nav.is_point_solid(cell):
			return false
		if start==Vector2i.ZERO:
			start = cell
		elif nav.get_id_path(start,cell).is_empty():
			return false
	for piece in access:
		var found := false
		for at in approaches(piece):
			var cell := Vector2i(((at-area.position)*10).round())
			if nav.is_in_boundsv(cell) and not nav.is_point_solid(cell) and not nav.get_id_path(start,cell).is_empty():
				chosen[piece.sku] = at
				found = true
				break
		if not found:
			return false
	return true

func facilities(items: Array) -> Dictionary:
	var chosen := {}
	for key in rooms:
		var room: Dictionary = rooms[key]
		var occupied: Array = room.blocks.duplicate()
		var access := []
		for p in items:
			if p.room==key and not Cat.Home.rug(p.sku):
				occupied.append(footprint(p))
				if p.sku in ["armario","heredada"]:
					access.append(p)
		if not access.is_empty():
			connected(room,occupied,access,chosen)
	return chosen

## Keep the maximal valid prefix at each step. Conflicts go into storage, never discarded.
func reconcile(all: Array) -> int:
	var accepted := []
	var moved := 0
	# Honour player placements before furnishing a newly renovated room.
	var ordered := all.filter(func(p): return not p.get("original",false))
	ordered.append_array(all.filter(func(p): return p.get("original",false)))
	for p in ordered:
		if p.room=="":
			continue
		if not Cat.known(p.sku) or validate(p,accepted)!="":
			p.room = ""
			p.erase("original")
			moved += 1
		else:
			accepted.append(p)
	return moved
