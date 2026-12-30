extends "res://scripts/obra.gd"
## Brackets on the old streets, short runs of service cable and a row of
## freestanding lamps on the old Madrid road. No process callback or lights
## of our own. game.gd hands the positions to the existing night pool.
const Post = preload("res://scripts/farola_calle.gd")
# Per block: house, fraction along the front. Keep away from balconies,
# corner signs and the front of Tetoqa (already wired by its own builder).
const BLOCKS := [
	[["stana_5",0.73],["stana_6",0.35],["stana_11",0.73],["stana_16",0.66]],
	[["stana_21",0.62],["stana_24",0.63],["stana_31",0.75],["stana_28",0.8]],
	[["stana_45",0.31],["stana_32",0.69],["stana_55",0.82],["stana_61",0.84]],
	[["stana_46",0.53],["stana_71",0.54],["stana_52",0.35],["stana_77",0.65]],
	[["stana_56",0.37],["stana_79",0.63],["stana_62",0.62]],
	[["constitucion_31",0.41],["constitucion_34",0.12],["constitucion_30",0.73],
		["madrid_28",0.48],["regidor_1",0.44]]
]
# Crossings are anchored to the upper storeys, never the knockable posts.
const SPANS := [
	[["stana_11",0.72,"stana_12",0.5]],
	[["stana_24",0.62,"stana_29",0.52]],
	[["stana_47",0.43,"stana_32",0.91]],
	[["stana_48",0.36,"stana_69",0.49],["stana_52",0.37,"stana_73",0.16]],
	[],
	[["constitucion_29",0.2,"constitucion_34",0.48],["constitucion_31",0.54,"constitucion_38",0.56]]
]
var arms: Array[Vector3] = []
var posts: Array[RigidBody3D] = []
var spans := 0
var lowest := INF
var _houses := {}

func build(g) -> void:
	var start := Time.get_ticks_usec()
	name = "Alumbrado"
	W = g.world
	W.add_child(self)
	_mats["pane"] = g.lights._glass
	for hd in MapData.houses:
		# Santa Ana 28 spans a gap. Use just the eastern frontage up to
		# its actual corner. The phone corner now uses the house frame.
		if hd.id=="stana_11":
			_houses[hd.id] = _edge(hd,Vector2(176.24,69.26),Vector2(186.94,71.8))
		elif hd.id=="stana_28":
			_houses[hd.id] = _edge(hd,Vector2(290.9,115.45),Vector2(280.13,112.83))
		else:
			_houses[hd.id] = hd
	for i in BLOCKS.size():
		for loc in BLOCKS[i]:
			var h: Dictionary = _houses.get(loc[0],{})
			if not h.is_empty():
				_bracket(h,loc[1])
		_flush(145.0)
		for loc in BLOCKS[i]:
			var h: Dictionary = _houses.get(loc[0],{})
			if not h.is_empty():
				_feed(h,loc[1])
		for span in SPANS[i]:
			if _houses.has(span[0]) and _houses.has(span[2]):
				_overhead(span)
		_flush(85.0)
	_road(g.props)
	_barrios()
	_segunda_ronda()
	_houses.clear()
	print("ALUMBRADO ",arms.size()," brackets, ",spans," spans, ",posts.size()," poles, ",get_child_count()," static meshes, ",Time.get_ticks_usec()-start," us")

func _edge(h: Dictionary,a: Vector2,b: Vector2) -> Dictionary:
	var u := a.direction_to(b)
	return {"o":[a.x,a.y],"u":[u.x,u.y],"len":a.distance_to(b),"base":h.base,"h":h.h}

func _flush(far: float) -> void:
	home()
	var first := get_child_count()
	_commit()
	for i in range(first,get_child_count()):
		var mi := get_child(i) as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = far
		mi.visibility_range_end_margin = 5.0

func _front(h: Dictionary, t: float, y: float) -> Transform3D:
	var u := Vector2(h.u[0],h.u[1]).normalized()
	var p := Vector2(h.o[0],h.o[1])+u*(t*float(h.len))
	return Transform3D(Basis(Vector3(u.x,0,u.y),Vector3.UP,Vector3(-u.y,0,u.x)),Vector3(p.x,float(h.base)+y,p.y))

func _bracket(h: Dictionary,t: float) -> void:
	var f := _front(h,t,3.8)
	var p := Vector2(f.origin.x,f.origin.z)
	f.origin.y = minf(float(h.base)+float(h.h)-0.58,maxf(f.origin.y,MapData.height(p)+3.62))
	_lantern(f)

func _lantern(f: Transform3D) -> void:
	_xf = f
	# Black iron backplate and curved brace, with a pendant lantern.
	cbox(Vector3(0,0.12,0.04),Vector3(0.135,0.64,0.153),IRON)
	cbox(Vector3(0,0.38,0.588),Vector3(0.065,0.068,1.175),IRON)
	var prev := Vector3(0,-0.139,0.093)
	for i in range(1,7):
		var angle := PI*0.5*i/6.0
		var point := Vector3(0,-0.139+0.52*sin(angle),0.093+0.81*(1.0-cos(angle)))
		bar(prev,point,0.045,0.045,IRON)
		prev = point
	drum(Vector3(0,0.178,1.02),0.041,0.032,0.212,IRON,6)
	drum(Vector3(0,0.069,1.02),0.332,0.065,0.151,IRON,4)
	drum(Vector3(0,0.043,1.02),0.33,0.33,0.033,IRON,4)
	drum(Vector3(0,-0.35,1.02),0.195,0.285,0.405,"pane",4)
	for k in 4:
		var v := Vector3(cos(k*PI/2),0,sin(k*PI/2))
		bar(Vector3(0,-0.36,1.02)+v*0.195,Vector3(0,0.06,1.02)+v*0.285,0.032,0.032,IRON)
	drum(Vector3(0,-0.423,1.02),0.071,0.227,0.087,IRON,4)
	drum(Vector3(0,-0.478,1.02),0.034,0.055,0.062,IRON,6)
	var at := f*Vector3(0,-0.16,1.02)
	arms.append(at)
	W.lamp_spots.append(at)

# Wall clips keep a pair of insulated lines against the band between floors.
func _feed(h: Dictionary,t: float) -> void:
	_xf = _front(h,0,3.075)
	var length := float(h.len)
	var count := ceili(length/3.2)
	for j in count+1:
		var x: float = lerpf(0.14,length-0.14,float(j)/count)
		cbox(Vector3(x,0,0.057),Vector3(0.047,0.145,0.153),IRON)
		if j==count:
			break
		var dx := (length-0.28)/count
		for k in 2:
			var a := Vector3(x,-0.058*k,0.112)
			var b := a+Vector3.RIGHT*dx
			var mid := a.lerp(b,0.5)+Vector3.DOWN*(0.039+k*0.009)
			bar(a,mid,0.031,0.032,IRON)
			bar(mid,b,0.031,0.032,IRON)
	cbox(Vector3(length*t,0,0.08),Vector3(0.207,0.178,0.179),IRON)
	cbox(Vector3(length*t,0.335,0.071),Vector3(0.037,0.67,0.04),IRON)

func _overhead(span: Array) -> void:
	var ends := []
	for i in [0,2]:
		var h: Dictionary = _houses[span[i]]
		_xf = _front(h,span[i+1],minf(float(h.h)-0.33,6.18))
		cbox(Vector3(0,0,0.054),Vector3(0.133,0.317,0.194),IRON)
		drum(Vector3(0,-0.115,0.152),0.052,0.052,0.233,IRON,6)
		ends.append(_xf*Vector3(0,0.064,0.152))
	home()
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	for k in 2:
		var last := a-Vector3.UP*0.115*k
		for j in range(1,9):
			var t := j/8.0
			var q := a.lerp(b,t)-Vector3.UP*(k*0.115+(0.34+0.09*k)*4*t*(1-t))
			lowest = minf(lowest,q.y-MapData.height(Vector2(q.x,q.z)))
			bar(last,q,0.029,0.029,IRON)
			last = q
	spans += 1

# Try both pavements of the N-IVa near the marked crossings. Leave room
# for trunks, signposts, parked cars, pedestrians and the turns at junctions.
func _road(props) -> void:
	var start := Vector2(737.7,-354.2)
	var end := Vector2(821.1,-164.8)
	var u := start.direction_to(end)
	for i in 9:
		var side := 1 if i%2==0 else -1
		for delta: int in [0,-3,3,-6,6]:
			var p: Vector2 = start+u*(8.0+i*24.0+delta)+u.orthogonal()*side*6.32
			if MapData.road_edge_dist(p)<0.48 or props.bare(p) or props._against_wall(p) or props._near_tree(p,3.8):
				continue
			var key: Vector2i = props._key(p)
			var clear := true
			for dx in [-1,0,1]:
				for dz in [-1,0,1]:
					for item in props._grid.get(key+Vector2i(dx,dz),[]):
						if props._reach(item,p)<2.25:
							clear = false
			if not clear:
				continue
			_post(p,-u.orthogonal()*side)
			break

func _post(p: Vector2, out: Vector2) -> void:
	var pole := Post.make(W,p,Post.KIND_DISC,out)
	var glass: Array = W.lamp_bodies[-1].glass
	Parts.merge_under(pole,glass,true)
	for child in pole.get_children():
		if child is MeshInstance3D:
			child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			child.visibility_range_end = 160.0
	posts.append(pole)

# End of the original set, for the matched before/after render test.
var first_arm := 0
var first_post := 0
var first_mesh := 0

func _barrios() -> void:
	first_arm = arms.size()
	first_post = posts.size()
	first_mesh = get_child_count()
	# Ugena / Tembleque. The three cable poles belong to the plot and
	# already have collision. Their lanterns sit below the overhead wires.
	const U := preload("res://scripts/solar_ugena.gd")
	for s in U.WOOD_STATIONS:
		_on_pole(U.ug(s, 5.2), -U.N_UG)
	_on_pole(U.te(U.CONCRETE_STATION, 4.35), -U.N_TE)
	# The beige store's drawn front starts in from the cadastral corner.
	_bracket(_edge(_houses.trsanto_28, Vector2(-259.15,-464.25), Vector2(-245.2,-456.15)), 0.41)
	_bracket(_edge(_houses.arroyuelo_64, Vector2(-262.99,-448.45), Vector2(-261.15,-444.3)), 0.18)
	# Chamfer of the low store beside the first crossing on the way in.
	_bracket(_edge(_houses.cip_te87, Vector2(-283.59,-435.81), Vector2(-280.88,-437.25)), 0.18)
	_flush(135.0)

	# Las Monjas. Mount on the returns facing the junction, leaving the
	# warehouse gate, crossings and the little island between roads free.
	# Clear the balcony at 2.52 m and the three office bays (cipreses_aspas.gd).
	var corner: Dictionary = _houses.cip_x2
	_bracket(_edge(corner, Vector2(-515.77,-512.16), Vector2(-514.8,-507.28)), 0.26)
	_bracket(_edge(corner, Vector2(-514.32,-505.03), Vector2(-512.74,-497.57)), 0.66)
	_bracket(_houses.sil_25, 0.71)
	_bracket(_houses.cip_m100, 0.38)
	_flush(135.0)

	# Santa María. One arm between balconies and two knockable discs on
	# opposite kerbs along the vacant plots, away from their signs.
	_bracket(_houses.sjd_27, 0.36)
	var start := Vector2(729.7,-201.1)
	var u := start.direction_to(Vector2(740.5,-68.7))
	for side in [1.0,-1.0]:
		var out: Vector2 = u.orthogonal()*side
		_post(start + u*(22.0 if side>0.0 else 41.0) + out*4.38, -out)
	_flush(135.0)

	# Dulcinea. Only the two widened stretches have room for a foot.
	# In between, extend the iron shoe above the low brick frontage.
	const D := preload("res://scripts/dulcinea.gd")
	for s in [3.0,65.0]:
		_post(D.du(s,-4.32), D.du(s,-4.32).direction_to(D.du(s)))
	var low: Dictionary = _houses.dul_1b
	var f := _front(low, 0.75, 3.8)
	_xf = f
	cbox(Vector3(0,-0.98,0.055),Vector3(0.10,1.93,0.11),IRON)
	_lantern(f)
	_bracket(_houses.dul_1a, 0.74)
	_flush(135.0)

func _on_pole(p: Vector2, out: Vector2) -> void:
	_lantern(Transform3D(Basis(Vector3.UP,atan2(out.x,out.y)),MapData.at(p + out*0.08,4.28)))

# The second night walk needs no new posts or collision shapes. Keep a
# separate batch per street so neither the metal nor the panes span town.
var second_arm := 0
var second_mesh := 0

func _segunda_ronda() -> void:
	second_arm = arms.size()
	second_mesh = get_child_count()
	# Travesía de Santa Ana and Batalla del Salado. The slab overhangs
	# the pavement, so use the piers opposite, clear of balconies and awnings.
	for site in [["tsa_3",0.065],["tsa_5",0.073],["bds_25",0.10],["bds_x16",0.38],["bds_16",0.37]]:
		_bracket(_houses[site[0]],site[1])
	_flush(135.0)

	# Segadores. The paired garages of casas._adosado meet at these
	# left jambs. The rail is set back 30 cm; the house itself is 4.15 m
	# behind the street line. Carry the iron up from the solid jamb.
	for id in ["labradores_48","labradores_46","labradores_44","labradores_42","labradores_40","labradores_38"]:
		var h: Dictionary = _houses[id]
		var f := _front(h,0.15/float(h.len),4.12)
		_xf = f
		cbox(Vector3(0,-0.79,0.042),Vector3(0.095,1.58,0.105),IRON)
		for y in [-1.46,-0.98]:
			cbox(Vector3(0,y,0.05),Vector3(0.20,0.08,0.135),IRON)
		_lantern(f)
	_flush(135.0)

	# Camino Viejo de Tembleque. From the last houses to the shed gate
	# reuse the existing timber supports below the service lines.
	const T := preload("res://scripts/tembleque_norte.gd")
	for s in T.NORTH_POLES:
		_on_pole(T.pt(s,T.fr(s)+0.42),T.N_TB)
	# entradas_norte.gd faces the shed from the south end of this wall.
	var a: Vector2 = T.NAVE_TB[1]
	var b: Vector2 = T.NAVE_TB[2]
	var along := a.direction_to(b)
	var out := Vector2(-along.y,along.x)
	for x in [0.47,a.distance_to(b)-5.8+0.38]:
		_on_pole(a+along*x-out*0.04,out)
	_flush(135.0)
