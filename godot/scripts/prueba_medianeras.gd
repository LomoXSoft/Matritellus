extends RefCounted

# Eye, target and lens. Same world coordinates in both passes.
const VIEWS := [
	[113,-104,32,113,-104.1,0,49],
	[102,-119,2.4,112,-103,3.8,68],
	[129,-111,2.6,109,-112,3.5,72],
	[-484,-467,30,-484,-467.1,0,51],
	[-495,-478,2.2,-479,-471,1.8,65],
	[238,97.8,2.38,263,104.7,2.57,63],
	[248,96,32,248,95.9,0,51],
	[710,351,49,710,350.9,0,61],
	[687,346,2.6,715,352,3.2,68],
	[721,611,25,721,610.9,0,61],
	[-782,-481,30,-782,-481.1,0,57]
]

func run(t,g) -> void:
	_check(t)
	t._check(g.world.has_node("PatioSancho"),"yard floor built")
	if not t.shots:
		return
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var cam := Camera3D.new()
	g.add_child(cam)
	cam.current = true
	for i in VIEWS.size():
		var v: Array = VIEWS[i]
		cam.fov = v[6]
		cam.position = MapData.at(Vector2(v[0],v[1]),v[2])
		cam.look_at(MapData.at(Vector2(v[3],v[4]),v[5]))
		await t._shot("vista_medahora%d"%i)
	cam.queue_free()

func _check(t) -> void:
	var fixes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/medianeras.json"))
	var returns := 0
	var private_sides := 0
	var roofs := 0
	var aligned := 0
	for h: Dictionary in MapData.houses:
		if not fixes.has(h.id):
			continue
		var fix: Dictionary = fixes[h.id]
		var o := Vector2(h.o[0],h.o[1])
		var u := Vector2(h.u[0],h.u[1])
		var n := Vector2(-u.y,u.x)
		for p: Dictionary in h.pieces:
			if fix.has("split"):
				var polygon := _polygon(p.ring)
				t._check(Geometry2D.triangulate_polygon(polygon).size()==3*(polygon.size()-2),"roof triangulates at "+h.id)
				roofs += 1
			for e: Array in p.edges:
				var seg := e.slice(0,4)
				if e[4] == 0 and e[5] == 0:
					if seg in fix.get("sides",[]):
						returns += 1
					if seg == fix.get("private"):
						private_sides += 1
				if seg == fix.get("front"):
					var a := Vector2(e[2],e[3])
					var b := Vector2(e[0],e[1])
					var inside := Geometry2D.is_point_in_polygon((a+b)*0.5-n*0.25,_polygon(p.ring))
					var fits := a.distance_to(o)<0.02 and b.distance_to(o+u*h.len)<0.02
					t._check(inside and fits,"front and roof meet at "+h.id)
					aligned += 1
	t._check(roofs == 5,"split plots retain all roof sections")
	t._check(aligned == 7,"all reviewed fronts found")
	t._check(returns == 68,"exposed sides built to the ground")
	t._check(private_sides == 80,"no street on an internal edge")
	var patches: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/aceras_enlaces.json"))
	var in_yard := false
	for row: Array in patches:
		for i in range(0,row.size(),6):
			if Geometry2D.point_is_inside_triangle(Vector2(-484.5,-466.4),Vector2(row[i],row[i+1]),Vector2(row[i+2],row[i+3]),Vector2(row[i+4],row[i+5])):
				in_yard = true
	t._check(not in_yard,"no pavement infill behind the ochre gate")

func _polygon(flat: Array) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for i in range(0,flat.size(),2):
		polygon.append(Vector2(flat[i],flat[i+1]))
	return polygon
