extends RefCounted
## Optional fixed-camera benchmark: piscinaverano shots sombrasvecinos
const Chara := preload("res://scripts/chara.gd")

func run(t,g,p,j) -> void:
	var cam: Camera3D = g.cam
	var vp: RID = g.get_viewport().get_viewport_rid()
	var pos: Vector2 = g.player.p
	var angle: float = g.player.h
	var fov := cam.fov
	var before := cam.transform
	var vsync := DisplayServer.window_get_vsync_mode()
	var fps := Engine.max_fps
	var shadow: bool = g.sun.shadow_enabled
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(vp,true)
	g.phase = "selfshot"
	g.hud.play_ui.visible = false
	g.player.p = p.spot(23.6,8.48)
	g.player.h = p.out_h
	g.player.sync()
	cam.fov = 39
	cam.position = p.transform*Vector3(18.9,1.66,9.3)
	cam.look_at(p.transform*Vector3(23.6,1.12,9.3))
	var group := Node3D.new()
	p.add_child(group)
	var peer = _person(group,g.player.look,Vector3(23.6,0,11.44))
	await t._shot("sombras_pareja")
	var hands: StandardMaterial3D = g.player._hl.material_override
	var paint: StandardMaterial3D = g.player.Parts.mat(g.player.look.get("skin",0xf6c9a0))
	t._check(hands!=paint and is_equal_approx(paint.rim,0.35),"Sun leaves non-character paint unchanged")
	t._check(is_equal_approx(hands.rim,j._flush.rim) and is_equal_approx(j._flush.rim,j.n._hr.material_override.rim) and is_equal_approx(hands.rim,peer._hl.material_override.rim),"Player, batched neighbour and lifeguard share the same fill")
	t._check(not shadow or hands.rim<0.2,"Summer pool keeps character shadows after entering")
	g.sun.shadow_enabled = false
	await t._shot("sombras_sin")
	t._check(is_equal_approx(hands.rim,0.35) and is_equal_approx(j._flush.rim,hands.rim),"Shadows off restores the original fill")
	g.sun.shadow_enabled = shadow
	await _sample(t,vp,"pool")
	peer.free()
	for i in 48:
		var look: Dictionary = j.family.people[i%6].look
		_person(group,look,Vector3(18.5+1.5*floori(i/8.0),0,3.8+(i%8)*1.42))
	cam.position = p.transform*Vector3(11.25,5.6,8.85)
	cam.look_at(p.transform*Vector3(21.3,1.1,8.85))
	cam.fov = 53
	await t._shot("sombras_grupo")
	await _sample(t,vp,"crowd")
	group.free()
	# Keep the set active while exercising the indoor lighting path.
	p.al_aire = false
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t._check(is_equal_approx(hands.rim,0.35),"Indoors keeps the original character finish")
	p.al_aire = true
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t._check(not shadow or is_equal_approx(hands.rim,g.player.FigureLight.DAY_RIM),"Returning outdoors restores soft shadows")
	RenderingServer.viewport_set_measure_render_time(vp,false)
	Engine.max_fps = fps
	DisplayServer.window_set_vsync_mode(vsync)
	cam.transform = before
	cam.fov = fov
	g.player.p = pos
	g.player.h = angle
	g.player.sync()
	g.hud.play_ui.visible = true
	g.phase = "free"

func _person(group: Node3D, look: Dictionary, pos: Vector3):
	var c := Chara.new()
	c.merge_ok = true
	c.setup(look.duplicate())
	c.collision_layer = 0
	c.collision_mask = 0
	group.add_child(c)
	c.position = pos
	c.h = -PI/2
	c.sync()
	return c

func _sample(t,vp: RID,label: String) -> void:
	await t._frames(50)
	for block in 3:
		var gpu := []
		var cpu := []
		var draws := []
		var times := []
		var then := Time.get_ticks_usec()
		for i in 120:
			await t.get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now-then)*0.001)
			then = now
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp)+RenderingServer.get_frame_setup_time_cpu())
			draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		for a in [gpu,cpu,draws,times]:
			a.sort()
		print("SUN_PERF %s %d median_ms %.3f p95_ms %.3f gpu_ms %.3f cpu_ms %.3f calls %d" % [label,block,times[60],times[114],gpu[60],cpu[60],draws[60]])
