extends RefCounted
## Small things on other furniture, and what hangs on the walls (the user, 25 Dec 2026):
##     python tools/run_tests.py muebles encima
const Cat = preload("res://scripts/catalogo_muebles.gd")
const Product = preload("res://scripts/mueble.gd")

var uid := 7000

func run(t,g,shots: bool) -> void:
	var s = g.muebles
	var before: Dictionary = g.stats.duplicate(true)
	g.stats.erase("muebles")
	g.chavisca = false
	g.set_time(11)
	g.casa.set_state(5)
	s.restore()
	if not g.indoors:
		g._use_door(true,g.casa)
	await t._frames(20)
	_tops(t,g)
	_old_homes(t,g)
	await _on_top(t,g)
	await _walls(t,g)
	_stages(t,g)
	_gifts(t,g)
	if shots:
		await _pictures(t,g)
		await _gift_pictures(t,g)
	if "--encima" in OS.get_cmdline_user_args():      # (it loads a game: only when this runs on its own)
		await _yard_saved(t,g)
	g.stats = before
	g.casa.set_state(0)
	s.restore()
	await t._frames(5)
	if g.indoors:
		g._use_door(false,g.casa)

func _new(s,sku: String) -> Dictionary:
	uid += 1
	var p := {"uid":uid,"sku":sku,"room":"","x":0,"z":0,"turn":0}
	s.state.items.append(p)
	return p

func _triangles(n: Node,xf: Transform3D,out: PackedVector3Array) -> void:
	if n is Node3D:
		xf = xf*n.transform
	if n is MeshInstance3D and n.mesh!=null:
		for v in n.mesh.get_faces():
			out.append(xf*v)
	for c in n.get_children():
		_triangles(c,xf,out)

func _height(faces: PackedVector3Array,at: Vector2) -> float:
	var best := -1.0
	for i in range(0,faces.size(),3):
		var hit = Geometry3D.ray_intersects_triangle(Vector3(at.x,4,at.y),Vector3.DOWN,faces[i],faces[i+1],faces[i+2])
		if hit!=null:
			best = maxf(best,hit.y)
	return best

## Every place of every top is really there: solid under it, at the height written, and nothing in the way
func _tops(t,g) -> void:
	var s = g.muebles
	s.state.items = []
	var bad := []
	for sku in Cat.TOPS:
		var p := _new(s,sku)
		if Cat.Home.INFO.has(sku):
			p.uid = -int(p.uid)                  # (built by mueble_casa.gd)
		p.room = "arriba"
		p.x = 5
		p.z = 5
		s.render(s.state.items)
		var top: Array = Cat.TOPS[sku]
		var model = s.models[int(p.uid)]
		if model.has_method("make_room"):
			model.make_room(true)
		var faces := PackedVector3Array()
		for c in model.get_children():
			_triangles(c,Transform3D.IDENTITY,faces)
		for i in int(top[1])*int(top[2]):
			var seat: Vector2 = s.plan.seat({"sku":"m_oso","slot":i},p)-s.plan.footprint(p).get_center()
			for d in [Vector2.ZERO,Vector2(0.08,0),Vector2(-0.08,0),Vector2(0,0.08),Vector2(0,-0.08)]:
				var y := _height(faces,seat+d)
				if absf(y-top[0])>0.012:
					bad.append("%s %d %.3f/%.3f"%[sku,i,y,top[0]])
					break
		s.state.items = []
	t._check(bad.is_empty(),"%d tops solid and clear at their height %s"%[Cat.TOPS.size(),bad])
	bad = []
	for sku in Cat.SMALL:
		var model := Product.new()
		g.add_child(model)
		model.build(sku)
		var faces := PackedVector3Array()
		for c in model.get_children():
			_triangles(c,Transform3D.IDENTITY,faces)
		var lo := Vector3.INF
		var hi := -Vector3.INF
		for v in faces:
			lo = lo.min(v)
			hi = hi.max(v)
		if absf(lo.y)>0.012 or hi.x-lo.x>(0.5 if Cat.cells(sku).x==1 else 1.07) or hi.z-lo.z>0.5:
			bad.append("%s %s %s"%[sku,lo,hi])
		model.free()
	t._check(bad.is_empty(),"%d small things stand on their foot and fit a place %s"%[Cat.SMALL.size(),bad])

## A home saved before this keeps every piece where it was
func _old_homes(t,g) -> void:
	var s = g.muebles
	s.state.items = []
	s.restore()
	var pot := _new(s,"m_geranio")
	pot.merge({"room":"arriba","x":8,"z":8,"turn":1},true)
	var was: Array = s.state.items.duplicate(true)
	var data = JSON.parse_string(JSON.stringify(s.state))
	g.stats.muebles = data
	s.restore()
	var same: bool = s.state.items.size()==was.size()
	for i in was.size():
		for key in ["room","x","z","turn"]:
			same = same and str(s.state.items[i][key]).to_float()==str(was[i][key]).to_float() if key!="room" else same and s.state.items[i].room==was[i].room
	t._check(same and not s.state.items.any(func(p): return p.has("on")),"a home saved earlier stays as it was")
	t._check(absf(s.models[int(pot.uid)].position.y-(s.plan.rooms.arriba.y+0.026))<0.001 and s.models[int(pot.uid)].body.collision_layer==1,"its pot still on the floor, solid")

func _index(ui,id: int) -> int:
	for i in ui.items.size():
		if int(ui.items[i].uid)==id:
			return i
	return -1

func _on_top(t,g) -> void:
	var s = g.muebles
	var ui = s.panel
	s.state.items = []
	var table := _new(s,"aparador")
	var pot := _new(s,"m_geranio")
	var cup := _new(s,"copa_petanca")
	var crib := _new(s,"na_portal")
	var chair := _new(s,"m_alfombra")
	table.merge({"room":"arriba","x":4,"z":5},true)
	s.restore()
	# (the originals of the house come back with restore: only these matter here)
	for p in s.state.items:
		if int(p.uid)<0:
			p.room = ""
			p.erase("original")
	s.restore()
	ui.decorate()
	ui.room = "arriba"
	ui.action("row"+str(_index(ui,table.uid)))
	ui.action("row"+str(_index(ui,pot.uid)))
	ui.action("ok")
	ui._move(Vector2i(4,5))
	t._check(ui.status=="" and ui.moving.get("on")==table.uid and ui.moving.slot in [0,3],"a pot over the sideboard stands on it %s"%ui.moving)
	var y: float = s.models[int(pot.uid)].position.y
	t._check(absf(y-(s.plan.rooms.arriba.y+0.026+0.88))<0.002,"at the height of its top (%.3f)"%y)
	ui._move(Vector2i(1,1))
	t._check(ui.status=="" and not ui.moving.has("on") and s.models[int(pot.uid)].position.y<s.plan.rooms.arriba.y+0.1,"and off it, on the floor again")
	ui._move(Vector2i(4,5))
	ui.action("ok")
	ui.action("row"+str(_index(ui,cup.uid)))
	ui.action("ok")
	ui._move(Vector2i(4,5))
	t._check(ui.status=="mob_busy","one thing to a place")
	ui._move(Vector2i(5,5))
	t._check(ui.status=="","the next place is free")
	ui.action("ok")
	ui.action("row"+str(_index(ui,crib.uid)))
	ui.action("ok")
	ui.moving.turn = 1
	ui._move(Vector2i(6,5))
	t._check(ui.status=="" and ui.moving.get("on")==table.uid and int(ui.moving.turn)%2==0,"the crib lies along the sideboard, two places wide %s %s"%[ui.status,ui.moving])
	var facing: int = ui.moving.turn
	ui.action("turn")
	t._check(ui.status=="" and int(ui.moving.turn)==(facing+2)%4,"and turns to face the other way")
	ui.action("ok")
	ui.action("row"+str(_index(ui,chair.uid)))
	ui.action("ok")
	ui._move(Vector2i(4,5))
	t._check(not ui.moving.has("on"),"a rug does not go on top")
	ui.action("back")
	# the sideboard moves, and all of it with it
	ui.action("row"+str(_index(ui,table.uid)))
	ui.action("ok")
	ui._move(Vector2i(8,3))
	ui.action("turn")
	var held: bool = [pot,cup,crib].all(func(p): return s.plan.footprint(ui.moving).grow(0.02).has_point(Vector2(s.models[int(p.uid)].position.x,s.models[int(p.uid)].position.z)))
	t._check(ui.status=="" and held,"what stands on it goes with it as it moves and turns %s"%ui.status)
	ui.action("ok")
	var pot_now: Dictionary = ui.items[_index(ui,pot.uid)]
	t._check(int(pot_now.turn)==1 and pot_now.room=="arriba","turned as it turned")
	ui.action("undo")
	t._check(int(ui.items[_index(ui,pot.uid)].turn)==0 and int(ui.items[_index(ui,table.uid)].x)==4,"one undo puts them all back")
	# picked by touch: the pot before the sideboard
	var area: Rect2 = s.plan.rooms.arriba.area
	var at: Vector2 = s.plan.shown(ui.items[_index(ui,pot.uid)],ui.items).get_center()-area.position
	var grid: Rect2 = ui._grid()
	ui._point(ui.get_global_transform()*(ui._board()*(grid.end-at*grid.size/area.size)),true)
	t._check(not ui.moving.is_empty() and int(ui.moving.uid)==pot.uid,"a touch takes what is on top first")
	t._check(ui.moving.get("on")==table.uid and ui.status=="","and it starts where it stood")
	ui.action("back")
	ui.drag = false
	# into storage and back
	ui.action("row"+str(_index(ui,table.uid)))
	ui.action("store")
	t._check([table,pot,cup,crib].all(func(p): return ui.items[_index(ui,p.uid)].room=="") and not s.models.has(int(pot.uid)),"stored with what it holds")
	ui.action("undo")
	t._check([table,pot,cup,crib].all(func(p): return ui.items[_index(ui,p.uid)].room=="arriba") and s.models.has(int(pot.uid)),"and back with one undo")
	ui.action("save")
	t._check(not ui.visible and s.models[int(pot.uid)].body.collision_layer==0 and s.models[int(table.uid)].body.collision_layer==1,"saved: the sideboard solid, what stands on it not in your way")
	var data = g._load_slot(g.slot)
	if data!=null and data.stats.has("muebles"):
		g.stats = data.stats
		s.restore()
		var node = s.models.get(int(pot.uid))
		t._check(node!=null and absf(node.position.y-(s.plan.rooms.arriba.y+0.906))<0.002,"on top again after loading the game")
	else:
		t._check(false,"the game was saved")
	# a renovation: the sideboard has to go, and all of it goes
	var items: Array = s.state.items
	items[_find(items,table.uid)].room = "no_existe"
	s.plan.reconcile(items)
	t._check([table,pot,cup,crib].all(func(p): return items[_find(items,p.uid)].room==""),"after works that take its room, all in storage")
	await t._frames(2)

func _find(items: Array,id: int) -> int:
	for i in items.size():
		if int(items[i].uid)==id:
			return i
	return -1

func _walls(t,g) -> void:
	var s = g.muebles
	var ui = s.panel
	s.state.items = []
	var mirror := _new(s,"espejo_eufrasia")
	var clock := _new(s,"reloj_eufrasia")
	var low := _new(s,"aparador")
	var tall := _new(s,"cubos")
	s.restore()
	for p in s.state.items:
		if int(p.uid)<0:
			p.room = ""
			p.erase("original")
	s.restore()
	ui.decorate()
	ui.room = "salon"
	ui.action("row"+str(_index(ui,mirror.uid)))
	ui.action("ok")
	t._check(ui.status=="","the mirror finds a wall by itself %s %s"%[ui.status,ui.moving])
	var r: Rect2 = s.plan.footprint(ui.moving)
	var area: Rect2 = s.plan.rooms.salon.area
	t._check(minf(r.size.x,r.size.y)<=0.081 and area.grow(0.001).encloses(r),"flat against it")
	# all the way round the room with the arrows: every wall is reached
	var seen := {}
	for cmd in ["right","up","left","down"]:
		for i in 14:
			ui.action(cmd)
			seen[int(ui.moving.turn)] = true
	t._check(seen.size()==4,"the arrows reach the four walls %s"%[seen.keys()])
	seen.clear()
	for k in 4:
		ui.action("turn")
		seen[int(ui.moving.turn)] = true
	t._check(seen.size()==4,"and so does Turn")
	# not over the window, the picture or the way through
	ui._hang([2,3])
	t._check(ui.status=="mob_wall","not over the window (%s)"%ui.status)
	ui._hang([0,3])
	t._check(ui.status=="mob_wall","not over the picture (%s)"%ui.status)
	ui._hang([1,4])
	t._check(ui.status=="mob_wall","not over the way through (%s)"%ui.status)
	ui._hang([3,4])
	t._check(ui.status=="","on the bare wall (%s)"%ui.status)
	ui.action("ok")
	# the floor before it stays free: a low piece fits, a tall one would cover it
	ui.action("row"+str(_index(ui,low.uid)))
	ui.action("ok")
	ui.moving.turn = 3
	ui._move(Vector2i(7,3))
	var low_ok: String = ui.status
	t._check(low_ok=="","a sideboard under the mirror (%s)"%low_ok)
	ui.action("back")
	ui.action("row"+str(_index(ui,tall.uid)))
	ui.action("ok")
	ui.moving.turn = 3
	ui._move(Vector2i(7,3))
	t._check(ui.status=="mob_tall","shelves in front of it would cover it (%s)"%ui.status)
	ui.action("back")
	ui.action("row"+str(_index(ui,clock.uid)))
	ui.action("ok")
	ui._hang([3,4])
	t._check(ui.status=="mob_busy","two things cannot hang in one place (%s)"%ui.status)
	ui._hang([3,7])
	t._check(ui.status=="","side by side (%s)"%ui.status)
	ui.action("ok")
	ui.action("save")
	t._check(not ui.visible,"saved")
	var node = s.models.get(int(mirror.uid))
	t._check(node!=null and node.body.collision_layer==0 and absf(node.position.x-area.end.x)<0.002,"its back on the wall, and nothing to bump into")
	# you can stand right before it
	var under := Vector2(node.position.x-0.35,node.position.z)
	g.player.p = g.casa.INSIDE+under
	g.player.sync()
	await t._frames(12)
	t._check(g.player.p.distance_to(g.casa.INSIDE+under)<0.12,"the floor before it is free to stand on (%.2f)"%g.player.p.distance_to(g.casa.INSIDE+under))
	# each wall of each room of each stage, as it can be used: for the eye
	for n in 6:
		g.casa.set_state(n)
		s.tick()
		for key in s.plan.rooms:
			var line := ""
			var free := 0
			for turn in 4:
				line += " |"
				var last: Vector2i = s.plan.limits({"sku":"reloj_eufrasia","room":key,"turn":turn,"x":0,"z":0})
				for along in (last.x if turn%2==0 else last.y)+1:
					var ok: bool = s.plan.validate({"uid":1,"sku":"reloj_eufrasia","room":key,"turn":turn,"x":along if turn%2==0 else 0,"z":along if turn%2 else 0},[])==""
					line += "." if ok else "#"
					free += int(ok)
			print("PARED %d %s%s"%[n,key,line])
			t._check(free>=4,"room for a clock on the walls of %s at stage %d (%d)"%[key,n,free])
	g.casa.set_state(5)
	s.tick()

## The original furniture of every stage still fits, and nothing small or hung takes any floor
func _stages(t,g) -> void:
	var s = g.muebles
	s.state.items = []
	s.restore()
	for n in 6:
		g.casa.set_state(n)
		s.tick()
		t._check(s.models.size()==[4,9,13,14,20,29][n],"original furniture at stage %d (%d)"%[n,s.models.size()])
	for sku in Cat.TOPS:
		if Cat.Home.INFO.has(sku) or Cat.known(sku):
			continue
		t._check(false,"a top of nothing: "+sku)

## What the ending gives back (chapter 21, the closing and the epilogue): into storage once, and out of the way for a scene
func _gifts(t,g) -> void:
	var s = g.muebles
	var was: Array = s.state.items
	var next: int = s.state.next
	s.state.items = []
	g.casa.set_state(5)
	s.restore()
	var n: int = s.state.items.size()
	var all := ["sillon_eufrasia","comoda_eufrasia","lampara_eufrasia","tele_eufrasia","espejo_eufrasia","reloj_eufrasia","billete_enmarcado"]
	for k in 2:
		for sku in all:
			t._check(s.gift(sku),"given: "+sku)
	t._check(s.state.items.size()==n+all.size() and s.state.items.slice(n).all(func(p): return p.room==""),"the seven pieces of the ending go into storage once each")
	t._check(not s.gift("nada") and s.state.items.size()==n+all.size(),"nothing is given that does not exist")
	var bed: int = -10
	var stand: int = _find(s.state.items,-12)
	var on: Dictionary = _new(s,"m_oso")
	on.merge({"room":s.state.items[stand].room,"on":-12,"slot":0},true)
	s.render(s.state.items)
	var area: Rect2 = s.plan.footprint(s.state.items[_find(s.state.items,bed)]).merge(s.plan.footprint(s.state.items[stand]))
	var before := var_to_str(s.state.items)
	s.clear_for("sala",area)
	t._check(not s.models[bed].visible and not s.models[-12].visible and not s.models[int(on.uid)].visible and s.models[bed].body.collision_layer==0,
		"a scene gets the bed, the nightstand and what is on it out of the way")
	t._check(s.models.values().any(func(m): return m.visible),"...and leaves the rest")
	s.clear_back()
	t._check(s.models.values().all(func(m): return m.visible) and s.models[bed].body.collision_layer==1 and s.models[int(on.uid)].body.collision_layer==0
		and var_to_str(s.state.items)==before,"and all of it is back afterwards as it was")
	s.state.items = was
	s.state.next = next
	s.restore()

## ...and how they look: her corner of the sitting room
func _gift_pictures(t,g) -> void:
	var s = g.muebles
	s.state.items = []
	g.casa.set_state(5)
	s.restore()
	for p in s.state.items:
		if p.room=="salon":
			p.room = ""
			p.erase("original")
	var put := {}
	for sku in ["sillon_eufrasia","comoda_eufrasia","lampara_eufrasia","tele_eufrasia","espejo_eufrasia","reloj_eufrasia","billete_enmarcado","aparador_eufrasia"]:
		put[sku] = _new(s,sku)
	put.comoda_eufrasia.merge({"room":"salon","x":0,"z":6,"turn":1},true)
	put.aparador_eufrasia.merge({"room":"salon","x":0,"z":8,"turn":1},true)
	put.sillon_eufrasia.merge({"room":"salon","x":3,"z":8,"turn":3},true)
	put.lampara_eufrasia.merge({"room":"salon","on":int(put.comoda_eufrasia.uid),"slot":0,"turn":1},true)
	put.tele_eufrasia.merge({"room":"salon","on":int(put.aparador_eufrasia.uid),"slot":0,"turn":1},true)
	put.reloj_eufrasia.merge({"room":"salon","turn":1,"x":0,"z":10},true)
	put.billete_enmarcado.merge({"room":"salon","turn":1,"x":0,"z":7},true)
	put.espejo_eufrasia.merge({"room":"salon","turn":3,"x":0,"z":9},true)
	var wrong := put.keys().filter(func(k): return put[k].room=="" or s.plan.validate(put[k],s.state.items)!="")
	t._check(wrong.is_empty(),"the ending's pieces fit in the sitting room %s"%[wrong.map(func(k): return k+" "+s.plan.validate(put[k],s.state.items))])
	s.render(s.state.items)
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	g.entradas.tick(0)
	var old: float = g.cam.fov
	for v in [["rincon",Vector3(10.9,2.0,1.9),Vector3(7.7,0.9,4.9),62.0],["sillon",Vector3(7.9,1.6,2.6),Vector3(9.4,0.7,4.7),56.0],["tele",Vector3(9.3,1.5,4.6),Vector3(7.5,1.1,4.75),52.0],["marco",Vector3(8.7,1.7,3.9),Vector3(7.4,1.5,3.85),42.0]]:
		g.cam.position = g.casa.transform*(v[1] as Vector3)
		g.cam.look_at(g.casa.transform*(v[2] as Vector3))
		g.cam.fov = v[3]
		await t._frames(6)
		await t._shot("final_%s"%v[0])
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true

## The epilogue's yard is a room too, and what is in it comes back from the disk
func _yard_saved(t,g) -> void:
	var s = g.muebles
	var si: int = g.si
	s.state.items = []
	g.stats["casa"] = {"st":"propia","debe":0,"estado":5,"obra":-1,"obra_dia":-1}
	g.stats["epilogo"] = 2
	g.fondo_casa._apply()
	s.tick()
	t._check(s.plan.rooms.has("patio") and not s.plan.rooms.has("gorrinera") and not s.plan.rooms.has("escalera"),"the yard takes furniture; the sty and the stairs do not")
	if not s.plan.rooms.has("patio"):
		return
	var chest: Dictionary = {}
	for z in 8:
		for x in 9:
			if chest.is_empty():
				chest = _new(s,"comoda_eufrasia")
			chest.merge({"room":"patio","x":x,"z":z},true)
			if s.plan.validate(chest,s.state.items)=="":
				break
		if s.plan.validate(chest,s.state.items)=="":
			break
	var lamp: Dictionary = _new(s,"lampara_eufrasia")
	lamp.merge({"room":"patio","on":int(chest.uid),"slot":1},true)
	var note: Dictionary = _new(s,"billete_enmarcado")
	for turn in 4:
		for along in 9:
			if note.room=="" or s.plan.validate(note,s.state.items)!="":
				note.merge({"room":"patio","turn":turn,"x":along if turn%2==0 else 0,"z":0 if turn%2==0 else along},true)
	var hangs: bool = s.plan.validate(note,s.state.items)==""
	if not hangs:
		note.room = ""
	t._check(s.plan.validate(chest,s.state.items)=="" and s.plan.validate(lamp,s.state.items)=="","a chest and a lamp on it in the yard (the frame %s)"%("hangs there too" if hangs else "finds no wall"))
	s.state.next = 9000
	var kept := [chest.duplicate(),lamp.duplicate(),note.duplicate()]
	t._check(g._save(g.save_si),"saved to the disk")
	g.stats = {}
	g.casa.set_epilogo(0)
	g.casa.set_state(0)
	g._continue(g.slot)
	await t._frames(20)
	s.tick()
	t._check(g.casa.state==5 and g.casa.epilogo==2 and s.plan.rooms.has("patio"),"the loaded game has its yard")
	for was in kept:
		var i := _find(s.state.items,int(was.uid))
		var same: bool = i>=0
		if same:
			for k in was:
				same = same and (str(was[k])==str(s.state.items[i][k]) if was[k] is String else int(was[k])==int(s.state.items[i].get(k,-99)))
		t._check(same and (was.room=="" or s.models.has(int(was.uid))),"back from the disk where it was: %s %s"%[was.sku,s.state.items[i] if i>=0 else "missing"])
	var sun := true
	for was in kept:
		if s.models.has(int(was.uid)):
			for m in s.models[int(was.uid)].find_children("*","VisualInstance3D",true,false):
				sun = sun and m.layers==1
	t._check(sun,"...and in the sun")
	await _yard_light(t,g,s)
	g.si = si
	g.casa.set_epilogo(0)

## Render between moves so Forward+ has time to pair each mesh with the lights.
func _yard_light(t,g,s) -> void:
	var c = g.casa
	var lamps: Array = c.estados[4].patio["lamps"]
	var before: float = g.clock
	g.set_time(23.0)
	if not g.indoors:
		g._use_door(true,c)
	await t._frames(36)
	t._check(not lamps.is_empty() and lamps.all(func(l): return l.is_visible_in_tree() and l.light_energy>0.01),"yard lanterns on at night")
	var chair := {"sku":"petroleo","uid":99980,"turn":0,"x":1,"z":1,"room":"sala"}
	var cover := {"sku":"manta","uid":99981,"turn":0,"x":1,"z":1,"room":"sala"}
	cover.merge(s.plan.perch(cover,[chair]),true)
	var items: Array = s.state.items + [chair,cover]
	var correct: bool = cover.get("on")==chair.uid
	for room in ["sala","patio","sala"]:
		chair.room = room
		cover.room = room
		s.render(items)
		await t._frames(4)
		for p in [chair,cover]:
			var model = s.models.get(p.uid)
			var parts: Array = model.find_children("*","MeshInstance3D",true,false) if model!=null else []
			correct = correct and not parts.is_empty()
			for m in parts:
				correct = correct and m.is_visible_in_tree() and m.layers==(1 if room=="patio" else 1<<10)
	t._check(correct,"chair and blanket take the light of each room on the way out and back")
	s.render(s.state.items)
	g._use_door(false,c)
	await t._frames(36)
	t._check(lamps.all(func(l): return not l.visible),"yard lanterns stay off when the yard is hidden at night")
	g.set_time(12.0)
	g._use_door(true,c)
	await t._frames(36)
	t._check(lamps.all(func(l): return not l.visible),"yard lanterns stay off after entering at noon")
	g.set_time(before)

func _pictures(t,g) -> void:
	var s = g.muebles
	var ui = s.panel
	s.state.items = []
	g.casa.set_state(5)
	s.restore()
	var put := {}
	for sku in ["m_cactus","m_geranio","m_albahaca","m_claveles","m_oso","m_pelota","copa_petanca","na_flor","na_velas","na_portal","aparador_eufrasia","espejo_eufrasia","reloj_eufrasia","cajones"]:
		put[sku] = _new(s,sku)
	put.aparador_eufrasia.merge({"room":"salon","x":0,"z":7,"turn":1},true)
	put.cajones.merge({"room":"salon","x":7,"z":9,"turn":3},true)
	var fixed := func(sku: String,rooms: Array) -> void:
		for key in rooms:
			var a: Vector2 = s.plan.rooms[key].area.size
			for z in range(int(a.y*2)-1,-1,-1):
				for x in int(a.x*2):
					var p: Dictionary = put[sku]
					p.merge({"room":key,"x":x,"z":z},true)
					if s.plan.validate(p,s.state.items)=="":
						return
			put[sku].room = ""
	t._check(s.plan.validate(put.aparador_eufrasia,s.state.items)=="" and s.plan.validate(put.cajones,s.state.items)=="","the furniture of the pictures fits")
	for sku in ["m_cactus","m_geranio","m_oso","copa_petanca","na_velas","na_flor"]:
		fixed.call(sku,["salon"])
	for sku in ["m_pelota","m_albahaca","m_claveles","na_portal"]:
		fixed.call(sku,["sala"])
	s.render(s.state.items)
	await _views(t,g,"antes")
	var host := func(room: String,sku: String) -> int:
		for p in s.state.items:
			if p.room==room and p.sku==sku:
				return int(p.uid)
		return 0
	for row in [["copa_petanca","salon","aparador_eufrasia",2],["m_geranio","salon","aparador_eufrasia",0],["na_velas","salon","aparador_eufrasia",1],["m_oso","salon","cajones",0],["m_cactus","salon","cajones",1],["na_flor","salon","mesa_salon",0],
		["m_pelota","sala","mesilla",0],["m_claveles","sala","comedor",4],["na_portal","sala","comedor",0],["m_albahaca","sala","comedor",2]]:
		var on: int = host.call(row[1],row[2])
		var p: Dictionary = put[row[0]]
		if on==0:
			print("SIN ",row)
			p.room = ""
			continue
		p.merge({"room":row[1],"on":on,"slot":row[3],"turn":s.state.items[_find(s.state.items,on)].turn},true)
	put.espejo_eufrasia.merge({"room":"salon","turn":3,"x":0,"z":9},true)
	put.reloj_eufrasia.merge({"room":"salon","turn":1,"x":0,"z":8},true)
	var wrong := put.keys().filter(func(k): return put[k].room=="" or s.plan.validate(put[k],s.state.items)!="")
	t._check(wrong.is_empty(),"all of the pictures' pieces in a place they may have %s"%[wrong])
	s.render(s.state.items)
	await _views(t,g,"despues")
	# the editor
	s.restore()
	ui.decorate()
	ui.room = "salon"
	ui.action("row"+str(_index(ui,put.m_geranio.uid)))
	ui.action("ok")
	await t._shot("encima_editor")
	ui.action("back")
	ui.action("row"+str(_index(ui,put.espejo_eufrasia.uid)))
	ui.action("ok")
	await t._shot("pared_editor")
	ui.action("back")
	ui.close()

func _views(t,g,name: String) -> void:
	g.phase = "selfshot"
	g.player.visible = false
	g.hud.play_ui.visible = false
	g.entradas.tick(0)
	var old: float = g.cam.fov
	for v in [["salon",Vector3(7.8,2.2,0.7),Vector3(9.9,0.8,5.4),76.0],["comoda",Vector3(9.2,1.75,2.9),Vector3(11.3,1.15,5.0),58.0],["aparador",Vector3(10.2,1.8,2.7),Vector3(7.5,1.05,4.3),58.0],["sala",Vector3(1.2,2.3,0.5),Vector3(4.6,0.5,3.6),76.0],["mesilla",Vector3(0.5,1.7,3.4),Vector3(-1.9,0.6,5.9),56.0]]:
		g.cam.position = g.casa.transform*(v[1] as Vector3)
		g.cam.look_at(g.casa.transform*(v[2] as Vector3))
		g.cam.fov = v[3]
		await t._frames(6)
		await t._shot("encima_%s_%s"%[v[0],name])
	g.cam.fov = old
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.player.visible = true
