extends RefCounted

# Test-only. Sample the geometry actually drawn under the avatar, independently
# of the pavement lookup table, collision terrain and the portal's decks.
var points := {}
var cells := {}
const CELL := MapData.WALK_CELL
var vertices := PackedVector3Array()
var grid := {}
var bake := false

# Regression sites from the half-metre sweep. Only sample a floor that
# can actually be reached. The closed courtyard behind Parto is excluded.
const EDGES := {
	"caminos": [
		[2115.75,1667.25], [-1094.75,-240.25], [1785.25,-761.25], [494.25,-1399.75], [488.75,-1397.75],
		[-1167.75,-1481.75], [-804.25,-210.75], [1265.75,834.25], [1942.25,825.25], [664.75,1864.75],
		[799.25,-1571.25], [806.75,1563.25], [766.75,1597.75], [-185.25,-1489.75], [-185.25,-1489.25],
		[-185.25,-1488.75], [-185.25,-1488.25], [-185.25,-1487.75], [-185.25,-1487.25], [-182.75,-1487.75],
		[-182.75,-1487.25], [-182.75,-1486.75]],
	"adosados": [
		[-866.25,-438.25], [-869.75,-439.25], [-859.25,-432.75], [-852.75,-427.75], [-845.25,-422.25],
		[-840.25,-417.75], [-815.75,-398.25], [-783.25,-421.25], [-783.25,-420.75], [-782.75,-421.25],
		[-782.75,-420.75], [-782.25,-420.75], [-782.25,-420.25], [-869.75,-438.75], [-856.75,-428.75]],
	"san_francisco": [
		[-100.25,185.75], [-102.25,194.75], [-102.25,195.25], [-100.25,185.25], [-100.75,186.75]],
	"losas": [[-453.25,364.75], [-416.75,306.25], [-415.25,307.25]],
	"valdehierro": [
		[-427.75,508.75], [-427.75,506.25]],
	"palo": [
		[42.25,-62.75]],
	"porvenir": [
		[755.25,165.75], [755.75,165.75]],
	"monjas": [
		[-514.25,-506.25]],
	"bordillos": [
		[-553.75,-352.75], [-337.75,190.75], [-311.75,-166.25], [-307.75,-164.75], [-277.25,58.75],
		[3.75,-985.75], [121.75,406.75], [176.75,-452.75], [294.25,-113.75], [308.75,118.75],
		[312.75,219.75], [236.25,198.25], [224.25,255.25], [179.75,241.75], [163.75,306.75],
		[259.25,361.75], [240.25,355.75], [241.75,356.25], [474.25,-1789.75], [338.25,228.75]],
	"ferial": [
		[211.75,544.25], [217.25,528.75], [222.75,513.25], [228.75,496.25]],
	"cementerio": [
		[302.25,-1827.75]],
	"santa_ana": [
		[897.25,269.75], [866.25,223.75], [866.75,223.75], [865.75,223.75]],
}
var detail := {}

func _edge(p: Vector2) -> void:
	var cell := Vector2i((p/CELL).floor())
	detail[cell] = true
	if not cells.has(cell):
		cells[cell] = []

func _edges() -> void:
	for label in EDGES:
		for xy in EDGES[label]:
			var p := Vector2(xy[0],xy[1])
			_sample(label,p)
			for offset in [Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
				_edge(p+offset*0.55)
	# Keep the entire front yards and both lips, slopes and bridges of
	# the ditch, including surfaces narrower than the survey spacing.
	const Street = preload("res://scripts/casas_calles.gd")
	for h in MapData.houses:
		var yard := Street.ADOSADOS.has(h.id)
		var ditch: bool = h.id in ["sie_c1","sie_c2","sie_c3","sie_c4","sie_c5"]
		if not (yard or ditch):
			continue
		var o := Vector2(h.o[0],h.o[1])
		var u := Vector2(h.u[0],h.u[1])
		var normal := Vector2(-u.y,u.x)
		if ditch:
			for span in Street.CIERRES[h.id]:
				if span[2]!="losa":
					continue
				for x in range(floori(span[0]*2),ceili(span[1]*2)+1):
					for z in range(floori(span[3].za*2),ceili(span[3].zb*2)+1):
						_edge(o+u*(0.5*x)+normal*(0.5*z))
		for i in range(ceili(h.len*2)+1):
			var front := o+u*minf(i*0.5,h.len)
			for j in range(-9 if yard else -1,2 if yard else 5):
				_edge(front+normal*(j*0.5))
			if ditch:
				_sample("cuneta",front+normal*0.21)

func _index(cell: Vector2i,a: Vector3,b: Vector3,c: Vector3,start: int) -> int:
	if start<0:
		start = vertices.size()
		vertices.append(a)
		vertices.append(b)
		vertices.append(c)
	if not grid.has(cell):
		grid[cell] = [cell.x,cell.y]
	grid[cell].append(start)
	return start

func _save() -> void:
	var f := FileAccess.open("res://data/aceras_repaso.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"cell":CELL,"xyz":Marshalls.raw_to_base64(vertices.to_byte_array()),"cells":grid.values(),"edges":detail.keys().map(func(k): return [k.x,k.y])}))
	f.close()
	MapData.load_walk_surfaces()
	print("PISADAS index ",vertices.size()/3," triangles ",grid.size()," cells")

func _sample(label: String,p: Vector2) -> void:
	if points.has(p):
		return
	var cell := Vector2i((p/CELL).floor())
	if not cells.has(cell):
		cells[cell] = []
	cells[cell].append(p)
	points[p] = [label,MapData.foot(p),-INF,""]

func _line(label: String,path: Array) -> void:
	for i in path.size()-1:
		var a := Vector2(path[i][0],path[i][1])
		var b := Vector2(path[i+1][0],path[i+1][1])
		var n := maxi(1,ceili(a.distance_to(b)/0.15))
		for j in n+1:
			_sample(label,a.lerp(b,float(j)/n))

func _floors(t,g) -> void:
	var meshes := []
	t._aceras_meshes(g.world,meshes)
	for mi: MeshInstance3D in meshes:
		if not mi.is_visible_in_tree() or not mi.mesh is ArrayMesh:
			continue
		var bounds := mi.global_transform*mi.get_aabb()
		var rect := Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z).grow(0.001)
		if rect.get_area()<0.005:
			continue
		var nearby := false
		for cell: Vector2i in cells:
			if rect.intersects(Rect2(Vector2(cell)*CELL,Vector2.ONE*CELL)):
				nearby = true
				break
		if not nearby:
			continue
		var vs: PackedVector3Array = mi.global_transform*mi.mesh.get_faces()
		for i in range(0,vs.size(),3):
			var a := vs[i]
			var b := vs[i+1]
			var c := vs[i+2]
			var normal := (b-a).cross(c-a)
			var steep := normal.y*normal.y<0.82*normal.length_squared()
			if absf(normal.y)<0.0001 or (steep and (detail.is_empty() or normal.y*normal.y<0.50*normal.length_squared())):
				continue
			var x := Vector2(a.x,a.z)
			var y := Vector2(b.x,b.z)
			var z := Vector2(c.x,c.z)
			var lo := Vector2i((x.min(y).min(z)/CELL).floor())
			var hi := Vector2i((x.max(y).max(z)/CELL).floor())
			var start := -1
			var mid := (a+b+c)/3.0
			var rel := mid.y-MapData.height(Vector2(mid.x,mid.z)) if bake else 0.0
			var pavement := bake and not steep and absf(rel)<0.105
			# Large triangles (e.g. the ground beyond the map) can't be paving.
			if (hi.x-lo.x+1)*(hi.y-lo.y+1)>10000:
				continue
			for u in range(lo.x,hi.x+1):
				for v in range(lo.y,hi.y+1):
					var near = cells.get(Vector2i(u,v))
					if near==null:
						continue
					var edge := detail.has(Vector2i(u,v))
					if steep and not edge:
						continue
					if pavement or (bake and edge and rel>=-0.19 and rel<=0.24):
						start = _index(Vector2i(u,v),a,b,c,start)
					for p: Vector2 in near:
						# Include points exactly on a shared edge (e.g. the terrain diagonal).
						var ab := (y-x).cross(p-x)
						var bc := (z-y).cross(p-y)
						var ca := (x-z).cross(p-z)
						if minf(ab,minf(bc,ca))<0.0 and maxf(ab,maxf(bc,ca))>0.0:
							continue
						var level := a.y-((p.x-a.x)*normal.x+(p.y-a.z)*normal.z)/normal.y
						var row: Array = points[p]
						if level>row[2] and level<row[1]+0.24:
							row[2] = level
							row[3] = mi.name

func _stand(player,p: Vector2) -> void:
	MapData.sunk_eye = p
	MapData.sunk_eye_at = Engine.get_process_frames()
	player.p = p
	player.y = 0.0
	player._sunk_p = Vector2.INF
	player.sync()

func run(t,g,survey) -> void:
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	var player = g.player
	player.set_physics_process(false)
	MapData.built_refresh()
	while MapData.built_holding:
		MapData.built_step(INF)
	var portal = g.world.casas.filter(func(h): return h.id=="parto_b301")[0]
	for row in survey.pavements:
		_line(row[0],row[1])
	for path in [[[13,0.72],[22,0.72]],[[18.44,0.8],[18.44,0],[21.9,-18.8],[18.58,-19]],[[16.25,0.8],[16.65,-3.11],[17.71,-7.95]]]:
		var route := []
		for pt in path:
			route.append(survey._point(portal.spot(pt[0],pt[1])))
		_line("parto",route)
	var sites := []
	for row in [["escalon",18.46,0.15],["pasarela",19.1,3.8],["rampa",17.52,6.6],["patio",20.75,16.3],["fondo",19.5,18.3]]:
		sites.append([row[0],portal.spot(row[1],-row[2]),portal.spot(row[1]-1.12,-row[2]+2.5)])
	sites.append(["juanxxiii",Vector2(463.68,-74.16),Vector2(465,-77.6)])
	sites.append(["arroyuelo",Vector2(-271.98,119.21),Vector2(-275.0,119.74)])
	for row in survey.pavements:
		if row[0] in ["rosa","ruisenor"]:
			var path: Array = row[1]
			var a := Vector2(path[0][0],path[0][1])
			var b := Vector2(path[1][0],path[1][1])
			var p := a.lerp(b,0.55)
			sites.append([row[0],p,p-a.direction_to(b).orthogonal()*3.75])
	for site in sites:
		_sample(site[0],site[1])
	bake = OS.get_cmdline_user_args().has("--escribe") and ["--tanda1","--tanda2","--tanda3"].all(func(flag): return OS.get_cmdline_user_args().has(flag))
	_edges()
	_floors(t,g)
	if bake:
		_save()
	var out := FileAccess.open("res://shots/pisadas.tsv",FileAccess.WRITE)
	var missing := 0
	var worst := 0.0
	var local_max := 0.0
	var high := 0
	for p: Vector2 in points:
		_stand(player,p)
		var row: Array = points[p]
		var feet: float = player.vis.global_position.y
		var diff: float = feet-row[2]
		out.store_line("%s\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f\t%s"%[row[0],p.x,p.y,feet,row[2],diff,row[3]])
		if not is_finite(diff):
			missing += 1
			continue
		worst = maxf(worst,absf(diff))
		if row[0]=="parto":
			local_max = maxf(local_max,absf(diff))
		if absf(diff)>0.015:
			high += 1
	out.close()
	print("PISADAS samples ",points.size()," routes ",survey.pavements.size()," missing ",missing," high ",high," max ",worst," local ",local_max)
	t._check(missing==0 and high==0 and points.size()>500,"visible support on the surveyed paths")
	var flowers: Array = g.flowers.filter(func(f): return f.get("id","")=="portal_parto" and f.get("hidden",false))
	t._check(flowers.size()==1,"Parto | one hidden flower")
	if flowers.size()!=1:
		return
	var flower: Dictionary = flowers[0]
	var fp: Vector2 = flower.p
	var approach := [survey._point(portal.spot(21.86,-18.6)),survey._point(fp)]
	t._check(survey._walk_body(player,approach) and absf(flower.node.global_position.y-MapData.foot(fp)-0.12)<0.01,"Parto | flower reachable on landing")
	if t.shots:
		var cam := Camera3D.new()
		g.add_child(cam)
		cam.current = true
		cam.fov = 59
		for site in sites:
			var p: Vector2 = site[1]
			var eye: Vector2 = site[2]
			player.h = PI*0.5-p.angle_to_point(eye)
			_stand(player,p)
			player.anim(false,0.0,0.0)
			if site[0] in ["rampa","pasarela"]:
				for foot in [player._fl,player._fr]:
					var sole: Vector3 = foot.to_global(Vector3(0,-0.13,0))
					var dy := sole.y-MapData.foot(Vector2(sole.x,sole.z))
					t._check(absf(dy)<0.012,site[0]+" sole "+str(dy))
			cam.position = Vector3(eye.x,MapData.foot(p)+0.87,eye.y)
			cam.look_at(player.global_position+Vector3.UP*0.78)
			await t._frames(5)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/pisada_"+site[0]+".jpg",0.95)
		cam.queue_free()
	var before: int = g.saffron
	var count: Array = g.hidden_saffron()
	_stand(player,fp)
	g.set_physics_process(true)
	await t._frames(12)
	t._check(flower.get("gone",false) and not flower.node.visible and g.saffron==before+1 and g.hidden_saffron()[0]==count[0]+1 and "portal_parto" in g.stats.get("saffron_hidden",[]),"Parto | picked once and recorded")
