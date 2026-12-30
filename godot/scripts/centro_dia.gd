extends "res://scripts/parcela.gd"
## Noria, by the fair. Coordinates are map metres (east, south). The two cadastral
## wings keep their original map collisions. The missing link has its own solid.
const Sala = preload("res://scripts/centro_dia_sala.gd")
const NORTH := [Vector2(87.63,559.2),Vector2(102.75,564.2),Vector2(100.31,571.54),Vector2(119.22,577.79),Vector2(116.8,585.06),Vector2(96.54,585.18),Vector2(95.47,588.39),Vector2(91.2,586.98),Vector2(91.19,590.01),Vector2(76.58,590.04),Vector2(80.4,578.18),Vector2(82.65,578.17),Vector2(84.19,569.55)]
const SOUTH := [Vector2(71.83,604.71),Vector2(91.22,604.67),Vector2(91.22,607.09),Vector2(108.43,606.99),Vector2(103.73,620.03),Vector2(66.72,620.55)]
const LINK := [Vector2(76.58,590.04),Vector2(91.19,590.01),Vector2(91.22,604.67),Vector2(71.83,604.71)]
const FRAME := 0x484644
const TRIM := 0xcac7ba
const RUST := 0xb25b36
const TEAL := 0x28645e
const METAL := 0x303d40
const GATE := Vector2(90.8,533.9)
const FRONT := Vector2(80.4,578.18)
const ALONG := Vector2(-0.3066,0.9518)
const OUTSIDE := Vector2(-0.9518,-0.3066)
const DOOR := 3.2
# The town's road graph stops on Noria. The last leg runs parallel to the
# benches, between the seats and the other visitors' paths.
const WALK := [Vector2(65,519.5),Vector2(92,528.2),GATE,Vector2(85.7,545),Vector2(78.12,558.8),Vector2(72.04,577.3)]
var dentro: Sala
var glazing := Node3D.new()
var shade := Node3D.new()
var point: Vector2
var markers := []

## Drop only the two tiled roofs and the generic stone wall strips below
## them, before world batches them. No edit to the baked map or the streets.
static func reserve() -> void:
	if MapData.town != "" or MapData.walls.size() <= 5:
		return
	var walls: Array = MapData.walls[5]
	var levels: Array = MapData.wall_y[5]
	for i in range(levels.size()-1,-1,-1):
		var j := i*7
		if walls[j]<66.6 or walls[j]>119.3 or walls[j+1]<559.1 or walls[j+1]>620.6:
			continue
		var p := Vector2(walls[j],walls[j+1])
		if NORTH.has(p) or SOUTH.has(p):
			levels.remove_at(i)
			for k in 7:
				walls.remove_at(j)
	for i in range(MapData.roofs_flat.size()-1,-1,-1):
		var r: Array = MapData.roofs_flat[i]
		if Vector2(r[2],r[3]) in [NORTH[8],SOUTH[1]]:
			MapData.roofs_flat.remove_at(i)

static func replace_tree(t: Array) -> bool:
	if MapData.town != "" or t[0]<52 or t[0]>117 or t[1]<533 or t[1]>619:
		return false
	# Keep the courtyard shade and the two trees at the east parking bays.
	return t[0]<98 or (t[0]>114 and t[1]>570 and t[1]<580)

func build(world) -> void:
	W = world
	name = "CentroDeDia"
	W.add_child(self)
	level = MapData.height(FRONT)+0.49
	position.y = level
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Parts.col(0x24353e)
	glass.emission_enabled = true
	glass.emission = Parts.col(0xffda94)
	_mats["sala"] = glass
	_mats["ocre"] = Tex.mat("painted_plaster_wall",Parts.col(0xcf7644))
	_wing(NORTH.slice(0,3)+NORTH.slice(5),5.08,"white")
	_wing(NORTH.slice(2,6),3.7,"white")
	_wing(SOUTH,3.8,"ocre")
	_wing(LINK,3.24,"white")
	_prism(LINK,-2.0,3.22)
	MapData.outlines.append(PackedVector2Array(LINK))
	_fronts()
	_approach()
	_plot()
	_commit()
	add_child(glazing)
	add_child(shade)
	face(FRONT,FRONT+ALONG)
	for side in [-1,1]:
		var x: float = DOOR+side*1.07
		box(x-0.31,0.03,0.19,0.62,2.38,0.045,"sala")
		box(x-0.306,1.08,0.243,0.61,0.051,0.018,TRIM)
	_commit_merged(glazing)
	for i in 2:
		var x := DOOR-1.42+1.42*i
		box(x,0.03,0.19,1.4,2.38,0.043,"vidrio")
		box(x,1.08,0.242,1.4,0.051,0.017,TRIM)
		box(x+1.36,0.03,0.24,0.052,2.37,0.035,FRAME)
		box(x+(1.26 if i==0 else 0.11),0.84,0.28,0.04,0.55,0.06,TRIM)
	_commit_merged(shade)
	home()
	dentro = Sala.new()
	point = FRONT+ALONG*DOOR+OUTSIDE*0.26
	dentro.build(W,point,OUTSIDE)
	glazing.visible = false
	_power(false)
	_process(0.0)

# Join the walk from the nearest section, even when called away halfway.
func walk_from(p: Vector2, entering: bool) -> Array:
	var leg := -1
	var best := 4.0
	for i in range(1,WALK.size()):
		var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,WALK[i-1],WALK[i]))
		if d<best:
			best = d
			leg = i
	if leg<0:
		return []
	if entering:
		return WALK.slice(leg)
	var back := WALK.slice(0,leg)
	back.reverse()
	return back

func open_at(day: int,hour: float) -> bool:
	return golismeo() or regular_hours(day,hour)

static func regular_hours(day: int,hour: float) -> bool:
	return (day < 5 and hour>=10 and hour<13.5) or (hour>=16 and hour<20)

func _power(on: bool) -> void:
	dentro.open = on
	glazing.visible = on
	shade.visible = not on
	_mats["sala"].emission_energy_multiplier = 0.097 if on else 0.0

func _process(dt: float) -> void:
	var g = W.get_parent()
	if g == null or g.get("clock")==null:
		return
	var on := open_at(int(g.weekday),float(g.clock))
	if on != dentro.open:
		_power(on)
	_visits(g, dt)

# Keep the same regulars between visits. Let the usual NPC controller handle
# walking, collisions and stopping to answer, as for the visitor at the church.
var visitors: Array = []

func _regular(g, voice: String, inside: bool, path: Array, wait: float, heading: float) -> void:
	var look: Dictionary = g._neighbour_look(voice)
	look["voice_i"] = (g.NEIGHBOUR_VOICES as Array).find(voice)
	look.erase("carro")
	look["smoke"] = false
	var n = g.spawn_neighbour(path[0],true,look)
	n.set_meta("centro_dia",true)
	n.h = heading
	n.sync()
	if inside:
		for mesh in n.find_children("*","MeshInstance3D",true,false):
			mesh.layers = Sala.INDOORS
	visitors.append({"npc":n,"inside":inside,"path":path,"next":1,"wait":wait})

func _visits(g, dt: float) -> void:
	if not g.has_method("spawn_neighbour") or g.player==null:
		return
	var room: bool = g.inside_of==dentro
	var yard: bool = not g.indoors and (g.player.p as Vector2).distance_squared_to(Vector2(78,560))<10000
	var active: bool = g.phase in ["play","free"] and g.dlg==null
	if dentro.open and active and (room or yard) and not visitors.any(func(v): return v.inside==room):
		if room:
			# One behind the counter, another from the cups to the noticeboard
			# round the end of the bar, and a third along the front windows.
			var end: Vector2 = dentro.spot(0.18,8.48)
			_regular(g,"adult_f",true,[dentro.spot(-3.78,10.58),dentro.spot(-1.68,10.58)],2.5,PI)
			_regular(g,"old_m",true,[dentro.spot(-1.75,8.32),end,dentro.spot(0.5,10.48),end],7.0,0)
			_regular(g,"old_f",true,[dentro.spot(-5.17,3.54),dentro.spot(-5.17,1.22),dentro.spot(-3.1,1.22),dentro.spot(-5.17,1.22)],4.2,1.35)
		else:
			# The walk between the benches and the handrail.
			_regular(g,"old_f",false,[Vector2(76.25,566.8),Vector2(81.25,551.35)],10.0,2.1)
			_regular(g,"old_m",false,[Vector2(77.76,566.17),Vector2(74.35,576.61)],5.4,-1.1)
	for v in visitors:
		var n = v.npc
		if g.dlg!=null and g.dlg.get("from")==n:
			continue
		var here: bool = dentro.open and (room if v.inside else yard)
		if n.away==here:
			n.away = not here
			n.visible = here
			if not here and g.near_npc==n:
				g.near_npc = null
		if not here or not active or n.state in ["fly","down"] or n.p.distance_to(n.home)>0.6:
			continue
		v.wait -= dt
		if v.wait<=0:
			n.home = v.path[v.next]
			v.wait = randf_range(5.0,12.0) if v.next%2==0 or v.path.size()==2 else 0.0
			v.next = (v.next+1)%v.path.size()

func _wing(poly: Array,h: float,key) -> void:
	home()
	ring_walls(poly,-2.6,h,key,[],0.0)
	ring_walls(poly,h,h+0.12,TRIM,[],-0.045)
	flat(PackedVector2Array(poly),h+0.112,0xeeeae0)
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i+1)%poly.size()]
		var w := face(b,a)
		box(0,h+0.105,-0.16,w,0.058,0.23,0xe9e6db)
	home()

func _pane(x: float,y: float,w: float,h: float,panes := 1,lit := true) -> void:
	box(x,y,0.012,w,h,0.074,FRAME)
	box(x+0.063,y+0.064,0.089,w-0.126,h-0.127,0.029,"sala" if lit else "vidrio")
	box(x-0.065,y-0.065,0.0,w+0.13,0.072,0.19,TRIM)
	if h>1.3:
		box(x+0.06,y+h*0.77,0.121,w-0.12,0.052,0.032,FRAME)
		box(x+0.065,y+h*0.78,0.12,w-0.13,h*0.21-0.062,0.013,"vidrio")
	for j in range(1,panes):
		box(x+w*j/panes-0.023,y+0.04,0.125,0.046,h-0.083,0.023,FRAME)

func _fronts() -> void:
	# The white hall and ribbon windows face the parking and the street.
	face(NORTH[1],NORTH[0])
	for j in 5:
		_pane(2.04+2.64*j,1.36,1.18,1.62)
	box(4.16,3.64,0.02,7.53,1.04,0.075,0xfaf8f3)
	box(4.23,3.71,0.098,0.79,0.9,0.031,0x952b43)
	for j in 3:
		box(4.34+j*0.21,4.05,0.139,0.142,0.22,0.012,0xfdf1d5)
	box(4.33,3.96,0.14,0.58,0.045,0.018,0xfdf1d5)
	_sign("CENTRO DE DÍA",Vector3(8.35,4.34,0.118),86,0x7d233c,0.005,false,_negrita())
	_sign("Centro de Mayores",Vector3(8.35,3.93,0.122),62,0x274462,0.0043,false,_letra())
	face(NORTH[0],NORTH[12])
	for j in 4:
		_pane(0.62+2.58*j,1.24,1.86,2.04,2)
	face(NORTH[3],NORTH[2])
	for j in 4:
		_pane(0.81+4.77*j,1.82,3.95,0.71,3)
	face(NORTH[4],NORTH[3])
	for j in 3:
		_pane(0.54+j*2.35,0.08,1.86,2.53,2)
	face(NORTH[5],NORTH[4])
	for j in 7:
		_pane(0.69+j*2.79,0.03,2.08,2.61,2)
	# Behind the vestibule, the low link and its little rooftop plant room.
	face(LINK[0],LINK[3])
	for j in 6:
		_pane(0.68+j*2.48,1.54,1.79,0.91,2,false)
	face(LINK[2],LINK[1])
	for j in 5:
		_pane(0.65+j*2.84,0.07,2.13,2.58,2)
	home()
	box(76.6,3.35,595.3,6.6,1.34,3.57,0xeae6db)
	box(76.49,4.68,595.2,6.83,0.13,3.78,TRIM)
	for j in 4:
		box(86.4+j*1.27,5.19,568.5,1.1,0.66,0.9,TRIM)
		drum(Vector3(86.95+j*1.27,5.85,568.95),0.33,0.33,0.04,METAL)
	# The ochre elevation by the fair, then the tall glazed doors to the garden.
	for side in [[SOUTH[5],SOUTH[4],16],[SOUTH[0],SOUTH[5],7]]:
		var span := face(side[0],side[1])
		for j in side[2]:
			_pane(span*(j+0.5)/side[2]-0.45,1.57,0.91,0.83,1,false)
		for j in 3:
			box(0.17+j*(span-0.4)/2,-2.05,0.035,0.095,5.92,0.094,0x89857e)
	face(SOUTH[4],SOUTH[3])
	for j in 5:
		_pane(0.91+2.56*j,-0.05,1.85,2.77,2,false)
	face(SOUTH[3],SOUTH[2])
	for j in 6:
		_pane(0.73+j*2.74,0,1.87,2.61,2)
	home()
	box(81.25,3.94,610,4,0.26,4,TRIM)
	box(81.44,4.195,610.19,3.62,0.06,3.62,0x8caaad)

func ramp_at(s: float,w: float) -> Vector2:
	return FRONT+ALONG*s+OUTSIDE*w

func _rail(a: Vector2,b: Vector2,ya: float,yb: float) -> void:
	var span := a.distance_to(b)
	var n := ceili(span/1.6)
	var p := Vector3(a.x,ya,a.y)
	var q := Vector3(b.x,yb,b.y)
	for h in [0.48,0.95]:
		bar(p+Vector3.UP*h,q+Vector3.UP*h,0.056,0.054,METAL)
	for j in n+1:
		var at := p.lerp(q,float(j)/n)
		drum(at-Vector3.UP*0.06,0.031,0.031,1.02,METAL,8)
	solid((p+q)*0.5+Vector3.UP*0.25,Vector3(span,1.65,0.083),-a.direction_to(b).angle())

func _approach() -> void:
	# Facing the ramp from the west. The landing runs parallel to the hall.
	face(FRONT,FRONT+ALONG)
	box(0.98,-1,0,4.85,1.0,3.1,"granite")
	box(1.43,0,0.015,3.54,2.78,0.104,FRAME)
	box(1.76,0.045,0.12,2.87,2.4,0.045,0x243031)
	box(1.07,2.79,-0.05,4.26,0.18,2.91,0xedece2)
	box(1.07,2.88,2.76,4.26,0.63,0.11,TEAL)
	_sign("CENTRO DE DÍA",Vector3(3.2,3.19,2.887),91,0xffffff,0.0039,false,_negrita())
	for x in [1.73,4.67]:
		box(x-0.046,0,0.104,0.091,2.79,0.091,TRIM)
		box(x-0.46,2.762,1.18,0.92,0.02,0.34,"sala")
	box(5.2,1.18,0.012,1.52,0.84,0.078,TEAL)
	_sign("L–V   10 – 13:30",Vector3(5.96,1.76,0.101),54,0xffffff,0.0026,false,_letra())
	_sign("L–D   16 – 20",Vector3(5.96,1.44,0.101),54,0xffffff,0.0026,false,_letra())
	_pane(7.25,1.09,3.88,1.67,3)
	home()
	var bottom := MapData.height(ramp_at(-10,1.55))-level+0.052
	var a := ramp_at(-10,0)
	var b := ramp_at(-10,3.1)
	var c := ramp_at(1,3.1)
	var d := ramp_at(1,0)
	var low := Vector3(a.x,bottom,a.y)
	var high := Vector3(d.x,0,d.y)
	var left := Vector3(b.x,bottom,b.y)
	var right := Vector3(c.x,0,c.y)
	quad(low,high,right,left,"granite",Vector3.UP)
	quad(left-Vector3.UP*0.68,right-Vector3.UP*0.68,right,left,TRIM,Vector3(OUTSIDE.x,0,OUTSIDE.y))
	quad(low-Vector3.UP*0.68,low,high,high-Vector3.UP*0.68,TRIM,-Vector3(OUTSIDE.x,0,OUTSIDE.y))
	var slope := _poly_deck(PackedVector2Array([a,b,c,d]),level+bottom*0.5)
	slope["grad"] = ALONG*(-bottom/11.0)
	MapData.decks.append(slope)
	MapData.decks.append(_poly_deck(PackedVector2Array([d,c,ramp_at(5.83,3.1),ramp_at(5.83,0)]),level))
	_rail(b,c,bottom,0)
	_rail(a,d,bottom,0)
	_rail(c,ramp_at(5.83,3.1),0,0)
	_rail(ramp_at(5.83,3.1),ramp_at(5.83,0),0,0)

func _tree(q: Vector2,sz: float) -> void:
	var p := _on(q,0)
	drum(p,0.19,0.117,2.5*sz,0x77523c,9)
	for i in 4:
		var v := Vector3(cos(i*1.95),0,sin(i*1.95))
		var mid := p+(v*0.94+Vector3.UP*(2.94+0.4*i))*sz
		bar(p+Vector3.UP*(1.5*sz),mid,0.13,0.14,0x654730)
		ball(mid,1.62*sz,[0x41733f,0x588842,0x618f45,0x77994c][i],0.92,9,5)
	solid(p+Vector3.UP,Vector3(0.36,2.3,0.36))

func _plot() -> void:
	# The short lane branching off Noria is missing from the road graph.
	var lane := PackedVector2Array([Vector2(63.3,512.2),Vector2(126,532.6),Vector2(122.9,541),Vector2(60.7,520.2)])
	var court := PackedVector2Array([Vector2(67,521),Vector2(125.1,540.7),Vector2(113.8,575.9),Vector2(86,566.8),Vector2(69,615),Vector2(56,610),Vector2(51.5,561.3)])
	_no_furniture(court)
	_no_furniture(lane)
	_lay_map(lane,0.05,"asfalto")
	_lay_map(court,0.039,"hormigon")
	var sand := PackedVector2Array([Vector2(68.9,536.1),Vector2(83.2,540.7),Vector2(62.8,604),Vector2(55.8,601.7),Vector2(52.4,563)])
	_lay_map(sand,0.063,0xdac6a0)
	markers = preload("res://scripts/pista_petanca.gd").build(self)
	for i in 6:
		var p := Vector2(103.2,549.1)+Vector2(2.64,0.89)*i
		_lay_map(PackedVector2Array([p,p+Vector2(0.1,0.03),p+Vector2(-1.78,5.51),p+Vector2(-1.88,5.48)]),0.065,0xfcf9df)
	# Benches facing the walk, with the shade trees at their backs.
	for i in 3:
		var p := Vector2(75.65-i*3.13,557.98+i*9.38)
		var y := MapData.height(p)-level+0.061
		face(p,p-ALONG,y)
		for j in 4:
			box(-1.15,0.44,-0.28+j*0.14,2.3,0.055,0.126,0x965933)
		for j in 3:
			box(-1.15,0.61+j*0.13,-0.28,2.3,0.108,0.048,0x965933)
		for x in [-0.88,0.88]:
			box(x,0,-0.286,0.067,1.02,0.055,METAL)
			box(x,0,0.153,0.067,0.465,0.055,METAL)
		seat(0,0.495,0,1.03)
		solid(_xf*Vector3(0,0.42,0),Vector3(2.28,0.84,0.54),-(-ALONG).angle())
		home()
	for i in 5:
		_tree(Vector2(78.1-i*3.13,544.4+i*9.38),1.09 if i%2==0 else 0.9)
	for q in [Vector2(71,597),Vector2(110.2,593.8),Vector2(82.5,554.2),Vector2(109.8,564.5)]:
		_tree(q,0.85)
	# Low canopy at the head of the row of trees.
	face(Vector2(70.2,528.9),Vector2(85.1,533.9))
	for i in 4:
		for j in [0,5]:
			box(i*4.87,-1.36,j,0.106,3.25,0.106,METAL)
			solid(_xf*Vector3(i*4.87,0.4,j),Vector3(0.13,3.3,0.13))
	for i in 9:
		var ang := (i-4)*0.12
		var xf := Transform3D(Basis(Vector3.RIGHT,ang).scaled_local(Vector3(15,0.1,0.619)),Vector3(7.35,1.49+cos(ang)*5.0-4,2.5+sin(ang)*5.0))
		tbox(xf,0x346d5b if i%2 else 0x417c68)
	home()
	# The row at the garden edge.
	for p in [Vector2(80,626),Vector2(95,625.9),Vector2(111,602)]:
		_tree(p,1.16)
	var gate_left := GATE-Vector2(5.69,1.91)
	var gate_right := GATE+Vector2(5.69,1.91)
	_fence(Vector2(66.7,525.8),gate_left,0.19,1.79,0xbfb8a9,METAL)
	_fence(gate_right,Vector2(125.3,545.4),0.19,1.79,0xbfb8a9,METAL)
	_fence(Vector2(66.7,525.8),Vector2(53.3,565.8),0.21,1.62,TRIM,METAL)
	_fence(Vector2(53.3,565.8),Vector2(57,611),0.21,1.62,TRIM,METAL)
	_fence(Vector2(57,611),Vector2(67.4,615),0.21,1.62,TRIM,METAL)
	_fence(Vector2(125.3,545.4),Vector2(116.7,576.9),0.21,1.62,TRIM,METAL)
	for q in [gate_left,gate_right]:
		var p := _on(q,0)
		cbox(p+Vector3.UP,Vector3(0.22,2.16,0.22),METAL)
		solid(p+Vector3.UP,Vector3(0.22,2.16,0.22))
	# Sliding gate retracted beside the hedge.
	face(gate_left,gate_left-Vector2(5.68,1.9),MapData.height(gate_left)-level)
	for i in 38:
		box(i*0.155,0.1,0.19,0.032,1.75,0.035,METAL)
	for h in [0.11,1.55]:
		box(0,h,0.176,5.8,0.061,0.07,METAL)
	box(0.37,0.69,0.24,2.61,0.71,0.049,TEAL)
	_sign("CENTRO DE DÍA",Vector3(1.665,1.045,0.313),64,0xffffff,0.0038,false,_letra())
	home()
	for i in 13:
		var p := _on(Vector2(98+i*1.99,537.7+i*0.67),0)
		cbox(p+Vector3.UP*0.6,Vector3(2.17,1.29,1.07),0x466635)
