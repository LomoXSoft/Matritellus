extends RefCounted
## Room-local grid in half metres. Use the actual house collision boxes for each renovation.
const Cat = preload("res://scripts/catalogo_muebles.gd")
const State = preload("res://scripts/casa_estado.gd")
const CLEAR := 0.38
const CELL := 0.5
const THICK := 0.08                  # how far what hangs stands out from its wall
const DECORATE := Vector2(0,2.7)
const NO_ROOM := ["escalera","gorrinera"]      # (rooms of the house where no furniture goes: the stairs and the pigs' third of the yard)
var rooms := {}
var _faces := {}                    # (each room's four walls, looked at only when something is to hang)
var house

func build(home) -> void:
	house = home
	rooms.clear()
	_faces.clear()
	var shell = home if home.state==0 else home.estados[home.state-1]
	for row in home.rooms():
		var key: String = row[0]
		if key in NO_ROOM:
			continue
		var area := Rect2(row[1],row[3],float(row[2])-row[1],float(row[4])-row[3])
		var grid := Vector2i((area.size/CELL+Vector2.ONE*0.001).floor())
		var blocks := []
		for part in shell.body.get_children():
			if not part is CollisionShape3D or part.disabled or not part.shape is BoxShape3D:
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
				if yard(home):                       # (the epilogue's way out to the yard)
					anchors.append(home.patio_door-home.INSIDE)
			"bano":
				anchors = [Vector2(area.end.x-0.46,State.LEFT_DOOR.x+0.45),Vector2(area.get_center().x,2.38)]
			"salon":
				anchors = [Vector2(area.position.x+0.46,State.RIGHT_DOOR.x+0.5),Vector2(area.position.x+1.16,2.5)]
			"patio":
				anchors = [home.patio_spawn-home.INSIDE,home.cancela_spot-home.INSIDE]
			"arriba":
				anchors = [home.back_spawn-home.INSIDE,Vector2(home.back_spawn.x-home.INSIDE.x,area.position.y+0.41)]
		rooms[key] = {"area":area,"grid":grid,"blocks":blocks,"anchors":anchors,"y":row[5]}

## The yard behind the house is there from the morning after the epilogue (casa_dentro.gd, set_epilogo(2))
static func yard(home) -> bool:
	return home.state>=5 and home.get("epilogo")!=null and int(home.get("epilogo"))==2

func footprint(piece: Dictionary) -> Rect2:
	if piece.get("original",false):
		return Cat.Home.bounds(piece,house.state)
	var room: Dictionary = rooms[piece.room]
	if Cat.wall(piece.sku):
		var a: Rect2 = room.area
		var long: float = Cat.model(piece.sku)[4]*CELL
		match int(piece.turn)%4:
			0: return Rect2(a.position.x+piece.x*CELL,a.end.y-THICK,long,THICK)
			1: return Rect2(a.position.x,a.position.y+piece.z*CELL,THICK,long)
			2: return Rect2(a.position.x+piece.x*CELL,a.position.y,long,THICK)
			_: return Rect2(a.end.x-THICK,a.position.y+piece.z*CELL,THICK,long)
	return Rect2(room.area.position+Vector2(piece.x,piece.z)*CELL,Vector2(Cat.cells(piece.sku,piece.turn))*CELL)

func centre(piece: Dictionary,all: Array = []) -> Vector3:
	var p := footprint(piece).get_center()
	if Cat.wall(piece.sku):
		p -= front(piece)*THICK*0.5              # (its back, against the wall)
		return Vector3(p.x,rooms[piece.room].y+Cat.HUNG[piece.sku][0],p.y)
	if piece.has("on"):
		var under := host(piece,all)
		if not under.is_empty() and Cat.supports(piece.sku,under.sku):
			if piece.sku=="manta": return centre(under)
			p = seat(piece,under)
			return Vector3(p.x,rooms[piece.room].y+_lift(under.sku)+Cat.TOPS[under.sku][0],p.y)
	return Vector3(p.x,rooms[piece.room].y+_lift(piece.sku),p.y)

func _lift(sku: String) -> float:
	if Cat.Home.INFO.has(sku):
		return 0.004 if Cat.Home.rug(sku) else 0.0
	return 0.026

# ---------------- small things on other furniture ----------------
## A small thing on a table keeps "on" (the uid of what it stands on) and "slot" (which of its places): it goes wherever
## the table goes, into storage too. Whatever has no "on" stands on the floor, as every piece did until 0.6.5.
func on_floor(piece: Dictionary) -> bool:
	return not piece.has("on") and not Cat.wall(piece.sku)

func host(piece: Dictionary,all: Array) -> Dictionary:
	if piece.has("on"):
		for p in all:
			if int(p.uid)==int(piece.on):
				return p
	return {}

## the places it takes on what is under it: one, or two side by side for a wide one
func _taken(piece: Dictionary) -> Array:
	return range(int(piece.slot),int(piece.slot)+Cat.cells(piece.sku).x)

func seat(piece: Dictionary,under: Dictionary) -> Vector2:
	var top: Array = Cat.TOPS[under.sku]
	var at := Vector2.ZERO
	var places := _taken(piece)
	for i in places:
		at += Vector2(top[5]+(i%int(top[1])-(top[1]-1)*0.5)*top[3],top[6]+(floori(float(i)/top[1])-(top[2]-1)*0.5)*top[4])
	return footprint(under).get_center()+(at/places.size()).rotated(PI*0.5*int(under.turn))

## where a piece is seen from above, on the floor or on another
func shown(piece: Dictionary,all: Array) -> Rect2:
	var under := host(piece,all)
	if under.is_empty() or under.room=="" or not Cat.supports(piece.sku,under.sku):
		return footprint(piece)
	if piece.sku=="manta":
		var mid := footprint(under).get_center()-front(under)*0.25
		return Rect2(mid-Vector2.ONE*0.21,Vector2.ONE*0.42)
	var size := Vector2(Cat.cells(piece.sku,piece.turn))*0.42
	return Rect2(seat(piece,under)-size*0.5,size)

## The furniture under a small thing's cell: {"on", "slot"} of the nearest place on it, or nothing (the floor)
func perch(piece: Dictionary,all: Array) -> Dictionary:
	if not piece.sku in Cat.SMALL:
		return {}
	var at := footprint(piece).get_center()
	var best := {}
	var near := INF
	for p in all:
		if p.room!=piece.room or p.uid==piece.uid or not on_floor(p) or not Cat.supports(piece.sku,p.sku) or not footprint(p).grow(0.01).has_point(at):
			continue
		if piece.sku=="manta": return {"on":int(p.uid),"slot":0,"turn":int(p.turn)}
		var top: Array = Cat.TOPS[p.sku]
		var wide: int = Cat.cells(piece.sku).x
		for i in int(top[1])*int(top[2]):
			if i%int(top[1])+wide>top[1]:
				continue
			var there := {"sku":piece.sku,"slot":i}
			var d := seat(there,p).distance_to(at)
			var mine := _taken(there)
			if all.any(func(q): return q.uid!=piece.uid and q.has("on") and int(q.on)==int(p.uid) and _taken(q).any(func(k): return k in mine)):
				d += CELL*0.52                       # (between two just as near, the free one)
			if d<near-0.001:
				near = d
				best = {"on":int(p.uid),"slot":i}
				if wide>1 and (int(piece.turn)-int(p.turn))%2!=0:
					best.turn = (int(piece.turn)+1)%4      # (a wide one lies along what it stands on)
	return best

## The list with one piece as given, and what stands on it gone with it: turned as it turns, and in its room or in storage
func carry(all: Array,idx: int,piece: Dictionary) -> Array:
	var out := all.duplicate()
	var old: Dictionary = all[idx]
	out[idx] = piece
	for i in all.size():
		if all[i].has("on") and int(all[i].on)==int(piece.uid):
			var c: Dictionary = all[i].duplicate()
			c.room = piece.room
			c.turn = posmod(int(c.turn)+int(piece.turn)-int(old.turn),4)
			out[i] = c
	return out

func _validate_on(piece: Dictionary,all: Array) -> String:
	var under := host(piece,all)
	if under.is_empty() or under.room!=piece.room or not on_floor(under) or not Cat.supports(piece.sku,under.sku):
		return "mob_out"
	if piece.sku=="manta":
		if int(piece.slot)!=0 or piece.turn!=under.turn: return "mob_busy"
		return "mob_busy" if all.any(func(p): return p.uid!=piece.uid and int(p.get("on",-1))==int(under.uid)) else ""
	var top: Array = Cat.TOPS[under.sku]
	var mine := _taken(piece)
	if mine[0]<0 or mine[-1]>=int(top[1])*int(top[2]) or mine[0]%int(top[1])+mine.size()>top[1]:
		return "mob_busy"
	if mine.size()>1 and (int(piece.turn)-int(under.turn))%2!=0:
		return "mob_busy"                         # (a wide one lies along what it stands on)
	for p in all:
		if p.uid!=piece.uid and p.has("on") and int(p.on)==int(piece.on) and _taken(p).any(func(i): return i in mine):
			return "mob_busy"
	return ""

# ---------------- what hangs on the walls ----------------
## Its "turn" says which wall: 0 the back one (+z), 1 the left (-x), 2 the front (-z), 3 the right (+x); x or z, where along it.
func _on_wall(piece: Dictionary) -> Rect2:
	var r := footprint(piece)
	var tall: Array = Cat.HUNG[piece.sku]
	return Rect2(r.position.x if int(piece.turn)%2==0 else r.position.y,tall[0],maxf(r.size.x,r.size.y),tall[1])

## What there is of each wall of a room, from the house's own meshes: where it is solid, and what already hangs or stands
## against it (windows, doors, cupboards, pictures, your peña's graffiti)
func faces(key: String) -> Array:
	if _faces.has(key):
		return _faces[key]
	var area: Rect2 = rooms[key].area
	var y: float = rooms[key].y
	var out := []
	for i in 4:
		out.append({"solid":[],"busy":[]})
	var meshes: Array = house._base_meshes.duplicate() if house.state==0 else house.estados[house.state-1].get_children()
	for m in meshes:
		if not m is MeshInstance3D or m.mesh==null or not m.visible:
			continue
		for s in m.mesh.get_surface_count():
			var arrays: Array = m.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx==null or idx.is_empty():
				idx = range(v.size())
			var n: int = idx.size()
			for i in range(0,n-2,3):
				var a: Vector3 = m.transform*v[idx[i]]
				var b: Vector3 = m.transform*v[idx[i+1]]
				var c: Vector3 = m.transform*v[idx[i+2]]
				var lo := a.min(b).min(c)
				var hi := a.max(b).max(c)
				if hi.y<y+0.5 or lo.y>y+2.5:
					continue
				for t in 4:
					var from := lo.x if t%2==0 else lo.z
					var to := hi.x if t%2==0 else hi.z
					if to<(area.position.x if t%2==0 else area.position.y)-0.001 or from>(area.end.x if t%2==0 else area.end.y)+0.001:
						continue
					var d0: float = [area.end.y-hi.z,lo.x-area.position.x,lo.z-area.position.y,area.end.x-hi.x][t]
					var d1: float = [area.end.y-lo.z,hi.x-area.position.x,hi.z-area.position.y,area.end.x-lo.x][t]
					var r := Rect2(from,lo.y-y,to-from,hi.y-lo.y)
					if absf(d0)<0.003 and absf(d1)<0.003:
						out[t].solid.append(r)
					elif d0>-0.003 and d0<0.16 and d1>0.015:
						out[t].busy.append(r)
	if key=="sala" and house._tag!=null:
		var size := Vector2(0,house.TAG_H)               # (room for any peña's: you may change yours)
		for tex in house._tag_tex:
			size.x = maxf(size.x,house.TAG_H*tex.get_width()/tex.get_height())
		out[0].busy.append(Rect2(house.TAG_MID.x-size.x*0.5,house.TAG_MID.y-size.y*0.5,size.x,size.y))
	_faces[key] = out
	return out

func _covers(tall: Dictionary,hung: Dictionary) -> bool:
	if not Cat.TALL.has(tall.sku) or Cat.TALL[tall.sku]<=Cat.HUNG[hung.sku][0]:
		return false
	return footprint(tall).grow(0.05).intersects(footprint(hung).grow_individual(-0.04 if int(hung.turn)%2==0 else 0.0,-0.04 if int(hung.turn)%2 else 0.0,-0.04 if int(hung.turn)%2==0 else 0.0,-0.04 if int(hung.turn)%2 else 0.0))

func _validate_wall(piece: Dictionary,all: Array) -> String:
	var last := limits(piece)
	var along := int(piece.x) if int(piece.turn)%2==0 else int(piece.z)
	if along<0 or along>(last.x if int(piece.turn)%2==0 else last.y):
		return "mob_out"
	var mine := _on_wall(piece).grow(-0.03)
	var face: Dictionary = faces(piece.room)[int(piece.turn)%4]
	for i in 5:
		for j in 4:
			var at := mine.position+mine.size*Vector2(i/4.0,j/3.0)
			if not face.solid.any(func(r): return r.grow(0.002).has_point(at)):
				return "mob_wall"
	for r in face.busy:
		if mine.intersects(r,true):
			return "mob_wall"
	for p in all:
		if p.room!=piece.room or p.uid==piece.uid:
			continue
		if Cat.wall(p.sku):
			if int(p.turn)%4==int(piece.turn)%4 and mine.intersects(_on_wall(p)):
				return "mob_busy"
		elif on_floor(p) and _covers(p,piece):
			return "mob_tall"
	return ""

## the wall nearest to a point of the room, and where along it the piece would hang: [turn, along]
func nearest_wall(key: String,sku: String,at: Vector2) -> Array:
	var size: Vector2 = rooms[key].area.size
	var far := [size.y-at.y,at.x,at.y,size.x-at.x]
	var turn := far.find(far.min())
	return [turn,roundi((at.x if turn%2==0 else at.y)/CELL-Cat.model(sku)[4]*0.5)]

## One step with the arrows: along its wall, round the corner to the next, or across to the one opposite
func step_wall(piece: Dictionary,dir: Vector2i) -> Array:
	var turn := int(piece.turn)%4
	var last := limits(piece)
	var long: bool = turn%2==0
	var along := int(piece.x) if long else int(piece.z)
	var go := dir.x if long else dir.y
	if go==0:
		var away: int = [-1,1,1,-1][turn]
		return [(turn+2)%4,along] if (dir.y if long else dir.x)==away else [turn,along]
	along += go
	if along>=0 and along<=(last.x if long else last.y):
		return [turn,along]
	var next: int = (3 if go>0 else 1) if long else (0 if go>0 else 2)
	return [next,9999 if turn in [0,3] else 0]

func limits(piece: Dictionary) -> Vector2i:
	return rooms[piece.room].grid-Cat.cells(piece.sku,piece.turn)

func validate(piece: Dictionary,all: Array) -> String:
	if not rooms.has(piece.room):
		return "mob_out"
	if Cat.wall(piece.sku):
		return _validate_wall(piece,all)
	if piece.has("on"):
		return _validate_on(piece,all)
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
			if Cat.wall(p.sku):
				if _covers(piece,p):
					return "mob_tall"
				continue
			if p.has("on"):
				continue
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
			if p.room==key and on_floor(p) and not Cat.Home.rug(p.sku):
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
	# (what stands on something after what it stands on, wherever that ends up)
	var above := ordered.filter(func(p): return p.has("on"))
	ordered = ordered.filter(func(p): return not p.has("on"))
	ordered.append_array(above)
	for p in ordered:
		if p.has("on"):
			var under := host(p,all)
			if under.is_empty() or not Cat.supports(p.sku,under.sku):
				p.erase("on")
				p.erase("slot")
				if p.room!="":
					p.room = ""
					moved += 1
				continue
			if under.room=="" and p.room!="":
				moved += 1
			p.room = under.room
		if p.room=="":
			continue
		if not Cat.known(p.sku) or validate(p,accepted)!="":
			p.room = ""
			p.erase("original")
			p.erase("on")
			p.erase("slot")
			moved += 1
		else:
			accepted.append(p)
	return moved
