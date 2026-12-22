extends Node3D
## La cámara sigue al grupo que pasa ante el jugador. Ni la ruta ni el reloj
## dependen del plano elegido. Chema sigue siendo el vecino de la biblioteca.
var Q
var G
var c
var watching := false
var previous := []
var origin := Vector2.ZERO
var group := -1
var age := 0.0
var close_up := false
var since_crowd := 0.0
var speaker
var remark := 0
var uttered := -1
var murmur := preload("res://scripts/murmullo.gd").new()
var reporter := []
var spot := Vector2.INF

func setup(q) -> void:
	Q = q
	G = q.G
	c = q.parade
	add_child(murmur)
	murmur.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	murmur.width = 530
	murmur.render_priority = 126
	murmur.outline_render_priority = 125
	murmur.hide()

func can_watch() -> bool:
	if not c.active or not c.visible or G.indoors or G.coop or G.in_car!=null or not G.sitting.is_empty(): return false
	if not G.phase in ["play","free"] or G.dlg!=null or G.cam_fixed!=null or G.in_cutscene() or (G.dron!=null and G.dron.on): return false
	if watching: return true
	return c.near_player and G.near_npc==null and not Q.at_post() and G.entradas.enter_here()==null and G.entradas.shut_here()==null

func toggle() -> void:
	if watching:
		G.cam_pos = previous[0]
		G.cam_look = previous[1]
		G.cam.fov = previous[2]
		previous.clear()
		watching = false
		speaker = null
		murmur.hide()
	elif can_watch():
		origin = G.player.p
		previous = [G.cam_pos,G.cam_look,G.cam.fov]
		watching = true
		group = -1
		since_crowd = 0
		_cut()

func quiet() -> void:
	if watching: toggle()
	_restore()

func _restore() -> void:
	if reporter.is_empty(): return
	var n = Q.chema
	Q.camera_mount.position = Vector3.ZERO
	n.p = reporter[0]
	n.h = reporter[1]
	n.box_hands(reporter[2],reporter[3])
	n.visible = reporter[4]
	n.reset_physics_interpolation()
	n.sync()
	reporter.clear()

func _photographer() -> void:
	var n = Q.chema
	var s: float = c.route.marks[957]-5
	if c.lead_s<s-45 or c.royal_s>s+42 or n.away or n.state in ["down","fly"]:
		_restore()
		return
	if G.dlg!=null or G.phase=="talking": return
	if spot==Vector2.INF:
		# Buscar un hueco libre sin quitar a nadie de la acera.
		var space := get_world_3d().direct_space_state
		for delta in [0,2,-2,4,-4,6,-6]:
			var p: Vector2 = c.route.point(s+delta)+c.route.forward(s+delta).orthogonal()*3.43
			c.mask.transform = Transform3D(Basis.IDENTITY,Vector3(p.x,MapData.foot(p)+1,p.y))
			if not space.intersect_shape(c.mask,1).is_empty(): continue
			var occupied := false
			for key in c.public_rows:
				for person in c.public_rows[key]:
					if Vector2(person.position.x,person.position.z).distance_squared_to(p)<1.15: occupied = true
			if not occupied:
				spot = p
				break
		if spot==Vector2.INF: return
	if reporter.is_empty():
		reporter = [n.p,n.h,n._hl.position,n._hr.position,n.visible]
		n.p = spot
		n.reset_physics_interpolation()
	if spot.distance_squared_to(G.player.p)<36*36:
		n.show()
		n.far_skip = false
	var f: Vector2 = c.route.forward(s)
	var u := f.orthogonal()
	n.h = atan2(-u.x,-u.y)+0.48*sin(c.lead_s*0.095)
	var moment := fposmod((float(G.clock)-c.START)*c.SECONDS,8.4)
	var lift := smoothstep(0.1,0.82,moment)*(1.0-smoothstep(3.08,3.8,moment))
	var reach := Vector3(0,0.72*lift,0.18*lift)
	Q.camera_mount.position = reach
	n.box_hands(Vector3(-0.2,0.59,0.46)+reach,Vector3(0.2,0.59,0.46)+reach)
	n.sync()

func tick(dt: float) -> void:
	if not c.active or not c.visible or c.wagon==null or G.indoors:
		quiet()
		return
	_photographer()
	if not watching: return
	if not can_watch() or G.player.p.distance_squared_to(origin)>0.04 or not c.near_player:
		toggle()
		return
	age += dt
	since_crowd += dt
	if age>=4.4 or (group!=4 and not c.opening.visible) or (speaker!=null and not speaker.visible):
		_cut()

func _at(i: int) -> float:
	match i:
		0: return c.lead_s-4.0
		1: return c.distance-3.0
		2: return c.bakery_s-3.0
		3: return c.camel_s-c.Camels.SPACING
		_: return c.royal_s-5.0

func _cut() -> void:
	age = 0
	uttered = -1
	murmur.hide()
	speaker = null
	var best := INF
	var next := 4
	for i in range(0 if c.opening.visible else 4,5):
		var diff: Vector2 = c.royal_route.point(_at(i))-origin
		# Cuando se cruzan dos grupos se prefiere el que se acerca.
		var score := diff.length()+clampf(diff.dot(c.royal_route.forward(_at(i))),-5,5)
		if score<best:
			best = score
			next = i
	close_up = group==next and not close_up
	group = next
	if since_crowd<12 or c.rest>=0 or group==4: return
	var nearest := 13.0
	for key in c.public_rows:
		for n in c.public_rows[key]:
			var gap := origin.distance_to(Vector2(n.position.x,n.position.z))
			if gap<nearest and n.vis.scale.x>0.9:
				speaker = n
				nearest = gap
	if speaker!=null:
		since_crowd = 0
		var lines: Array = Loc.t("na_curb")
		var index := remark%lines.size()
		murmur.text = Loc.t("na_noel_curb") if c.noel and index==2 else lines[index]
		remark += 1

func camera() -> void:
	var u := clampf(age/4.4,0,1)
	var eye: Vector3
	var look: Vector3
	G.cam.fov = 49
	if speaker!=null:
		var b: Basis = speaker.global_basis
		look = speaker.global_position+Vector3.UP*1.74
		eye = look+b.z*(2.12+0.16*u)+b.x*(0.42-0.64*u)+Vector3.UP*0.54
	else:
		var s := _at(group)
		var track = c.royal_route if group==4 else c.route
		var p: Vector2 = track.point(s)
		var f: Vector2 = track.forward(s)
		var basis := Transform3D(Basis(Vector3.UP,atan2(f.x,f.y)),Vector3(p.x,MapData.foot(p),p.y))
		var pos: Vector3
		var focus: Vector3
		match group:
			0:
				pos = Vector3(1.59-u*1.86,1.52+1.6*u,10.6)
				focus = Vector3(0,1.91,2.4) if not close_up else Vector3(0,1.58,-1)
				if close_up: pos = Vector3(2.42,2.75,4.87-u)
			1,2:
				pos = Vector3(-2.39+u*0.8,3.8+u,8.75)
				focus = Vector3(0,1.72,0)
				if close_up:
					pos = Vector3(2.53,1.08+u*1.47,-6.18)
					focus = Vector3(0,1.42+u*0.72,-2.14)
			3:
				pos = Vector3(2.2-u,2.6+u*1.1,12.42)
				focus = Vector3(0,1.89,2)
				if close_up:
					pos = Vector3(-2.48,1.6+u,3.7)
					focus = Vector3(0,1.64,0)
			_:
				basis = c.royalty.trailer.global_transform
				pos = Vector3(2.28-u*1.8,3.65+u*1.69,-8.12)
				focus = Vector3(0,2.48,0)
				if close_up:
					pos = Vector3(-2.48+u*0.62,3.77,-4.89)
					focus = Vector3(0,2.79,0)
		eye = basis*pos
		look = basis*focus
		if group==4 and not close_up and c.royal_s>c.royal_route.length-25:
			eye = G.world.plaza.to_global(Vector3(-20+u*1.6,10.5+u,2.12))
			look = basis*Vector3(0,1.35,0)
	G.cam_pos = eye
	G.cam_look = look
	G.cam.global_position = eye
	G.cam.look_at(look)
	if speaker!=null:
		c.bakery.request.hide()
		c.camels.request.hide()
		c.royalty.callout.hide()
		var frame := get_viewport().get_visible_rect().size
		murmur.follow(G.cam,speaker.global_position+Vector3.UP*2.45,Rect2(frame*Vector2(0.04,0.24),frame*Vector2(0.92,0.56)),26.0)
		var syllable := floori(age*6)
		if not G.clock_frozen() and syllable!=uttered and syllable<mini(18,ceili(murmur.text.length()*0.43)):
			Sfx.voice("aeioeoa"[syllable%7],"adult_m",0.97)
			uttered = syllable
