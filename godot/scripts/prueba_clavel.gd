extends RefCounted

# Local X, distance from the frontage, eye height, target X, Y, Z and vertical FOV.
const VIEWS := {
	"clavel_74": [
		[8.85,7.23,2.1,8.85,3.54,0,82],
		[0.1,6.65,1.63,8.2,2.97,0,71],
		[10.05,5.9,1.9,10.05,3.6,0,76],
		[14.9,4.2,1.56,9.3,1.95,0,66],
		[10,12,22,10,2,-4,52]],
	"clavel_54": [
		[4.9,6.48,1.94,4.75,3.23,0,67],
		[0.15,7.65,1.6,4.5,3.02,0,60],
		[4.9,5.1,1.65,4.9,1.66,0,56],
		[11.7,5.6,1.59,4.8,3.24,0,65],
		[4.9,12,21,4.9,2,-6,53]]
}

func run(t,g) -> void:
	var found := 0
	var cam := Camera3D.new()
	g.add_child(cam)
	if t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(12.5)
		g.set_rain(false,1e9)
		g.set_physics_process(false)
		cam.current = true
	for house in g.world.casas:
		var key: String = house.id
		if not VIEWS.has(key):
			continue
		found += 1
		t._check(house.has_method("_"+key),"dedicated model "+key)
		if house.has_method("_"+key):
			_check(t,house)
		if not t.shots:
			continue
		for i in VIEWS[key].size():
			var v: Array = VIEWS[key][i]
			cam.fov = v[6]
			cam.position = MapData.at(house.spot(v[0],v[1]),v[2])
			cam.look_at(house.transform * Vector3(v[3],v[4],v[5]))
			await t._shot("vista_%sobra%d"%[key,i])
	t._check(found==2,"both Clavel houses, once each")
	cam.queue_free()

func _check(t,h) -> void:
	t._check(h.boxes>200,"handmade "+h.id)
	t._check(h.threshold_error<0.05,"threshold follows the slope "+h.id)
	var ring: PackedVector2Array = h.pieces[0].ring
	var area := 0.0
	for i in ring.size():
		area += ring[i].cross(ring[(i+1)%ring.size()])*0.5
	t._check(absf(absf(area)-h.roof_area)<0.02,"roof covers %.2f of %.2f square metres"%[h.roof_area,absf(area)])
	if h.id=="clavel_74":
		t._check(h.roof_planes==4 and h.lights_in_arch==4,"lower wings, twin arches and gable")
	else:
		t._check(h.balconies==2 and h.roof_planes==2,"two balconies and a pitched roof")
