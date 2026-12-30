extends RefCounted
## One afternoon activity, using the same two neighbours and the one Croqueta.
## Rondas brings La Chiki here. Gachitas owns the kitchen and updates the dog.
const Parts = preload("res://scripts/parts.gd")
const Art = preload("res://scripts/lienzos.gd")
const VISIT := "con_gachitas"
const STUDY := "estudio_pimiento"
var day := -1
var base := Vector2.INF
var spot := Vector2.INF
var activity := ""
var route: Array[Vector2] = []
var leg := -1
var wait := 0.0
var sniff := 0.0
var book: Node3D
var pencil: Node3D
var painting := false
var sketching := false
var walking := false
var together := false

func destination(c) -> Vector2:
	var g = c.G
	var turn := posmod(g.day_n,5)
	if turn>2 or g.chavisca or g.clock<16.5 or g.clock>=19 or c.venue!="cook" or c.n.away \
			or c._camp_day!=g.day_n or c.destination!=c.site or c._market()!=null:
		return Vector2.INF
	if day==g.day_n and base==c.site:
		return spot
	day = g.day_n
	base = c.site
	spot = Vector2.INF
	leg = -1
	wait = 0.0
	sniff = 0.0
	route.clear()
	# Rotate the three activities between the park, the square and the paseo.
	activity = ["retrato","pintura","paseo"][posmod(turn+floori(day/5.0),3)]
	if activity=="paseo":
		# Keep the entire walk on clear ground, on the dog's side of the fire.
		for sign_z in [-1,1]:
			var centre := base+Vector2(4.05,sign_z*1.45)
			if not c.clear_ground(centre,2.95):
				continue
			spot = base+Vector2(1.95,-1.23)
			if not c.clear_ground(spot,0.68):
				spot = Vector2.INF
				continue
			route.assign([centre+Vector2(0,-1.85),centre+Vector2(1.96,0),
					centre+Vector2(0,1.85),centre+Vector2(-1.84,0),spot])
			return spot
		activity = "retrato"
	if activity=="pintura":
		var stand := base+Vector2(-1.46,0)
		if c.clear_ground(stand+Vector2(-0.74,0.41),1.18):
			spot = stand
			return spot
		activity = "retrato"
	var seat := base+Vector2(-1.42,0.54)
	if c.clear_ground(seat,0.66) and c.clear_ground(base+Vector2(0.35,-1.55),0.66):
		spot = seat
	return spot

func _present(c,ch) -> bool:
	var g = c.G
	return ch!=null and day==g.day_n and g.clock>=16.5 and g.clock<19 and c.venue=="cook" \
		and c.site==base and c.n.p.distance_to(base)<0.7 and ch.still and not ch.walker \
		and not g.chavisca and g.rondas._at.get("chiki",{}).get("kind")==VISIT \
		and ch.state in ["idle","walk","busy"] and not ch.away and not ch.has_meta("pool_guest") and not ch.has_meta("trasgo_guest")

func tick(c,dt: float,close: bool,busy: bool) -> void:
	var g = c.G
	var ch = g.named.get("chiki")
	var present := _present(c,ch)
	together = close and present and ch.p.distance_to(spot)<0.68
	painting = together and activity=="pintura"
	var free: bool = present and not busy and ch.state!="busy" and not ch.phone and ch.hand_at==null \
			and g.talk_npc!=ch and g.target_npc!=ch and ch.visible
	sketching = together and free and activity=="retrato" and ch.p.distance_to(g.player.p)<26
	if sketching:
		_draw(ch,c.dog,c.clock,dt)
	elif book!=null and book.visible:
		book.hide()
		pencil.hide()
	walking = present and activity=="paseo" and _walk(c,ch,dt,free)

func _walk(c,ch,dt: float,free: bool) -> bool:
	var g = c.G
	if leg<0 and together and free and c.dog.d.heart_t<=0 and g.clock<18.65 and ch.p.distance_to(g.player.p)<16:
		wait += dt
		if wait>=4.0:
			leg = 0
			c.dog.last = ch.p
			c.dog.trail.clear()
	if leg<0 or leg>=route.size() or ch.p.distance_to(base)>=7.0:
		return false
	if g.clock>=18.85:
		leg = route.size()-1
	if free and c.dog.d.heart_t<=0:
		if ch.p.distance_to(route[leg])<=0.64:
			# A breather at the far end for the old girl.
			if leg==1 and sniff<3.0:
				sniff += dt
				return true
			leg += 1
		if leg<route.size():
			ch.home = route[leg]
	return leg<route.size()

func conversation() -> String:
	var choices: Array = {
		"pintura":["pimiento","sombrero"],
		"retrato":["modelo","berlin"],
		"paseo":["panceta","vuelta"]
	}[activity]
	return "chiki_dos_"+choices[posmod(floori(day/5.0),2)]

func straighten(ch,cook,t: float) -> void:
	# Reach the near edge of his brim, then lower her hand.
	var k := smoothstep(0.0,0.62,t-2.0)*(1.0-smoothstep(0.0,0.58,t-3.1))
	if k<=0 or ch.p.distance_to(cook.p)>1.72:
		return
	var brim: Vector3 = cook.inner.to_global(Vector3(-0.14,1.68+0.05*sin(k*PI),0.65))
	ch._hr.position = ch._hr.position.lerp(ch.inner.to_local(brim),k)

func _sketchbook(ch) -> void:
	book = Node3D.new()
	ch.inner.add_child(book)
	book.add_child(Parts.part("box",0x146569,Vector3.ZERO,Vector3(0.58,0.038,0.465)))
	book.add_child(Parts.part("box",0xffedcd,Vector3(0,0.026,0),Vector3(0.55,0.028,0.437)))
	for i in 6:
		var loop := Parts.part("ring_thin",0x57372c,Vector3(-0.21+0.084*i,0.018,0.22),Vector3.ONE*0.036)
		loop.rotation.z = PI/2
		book.add_child(loop)
	Parts.merge_under(book)
	var page := MeshInstance3D.new()
	page.mesh = QuadMesh.new()
	page.mesh.size = Vector2(0.46,0.368)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = Art.picture("ch_croqueta")
	page.material_override = mat
	page.rotation = Vector3(-PI/2,PI,0)
	page.position.y = 0.042
	book.add_child(page)
	pencil = Node3D.new()
	ch.inner.add_child(pencil)
	pencil.add_child(Parts.part("cyl",0xe8901e,Vector3.UP*0.2,Vector3(0.019,0.31,0.019)))
	pencil.add_child(Parts.part("cone",0x413331,Vector3.UP*0.025,Vector3(0.019,0.05,0.019)))
	pencil.get_child(1).rotation.x = PI
	Parts.merge_under(pencil)

func _draw(ch,dog,time: float,dt: float) -> void:
	if book==null:
		_sketchbook(ch)
	book.show()
	pencil.show()
	var d: Vector2 = dog.p-ch.p
	ch.h = lerp_angle(ch.h,atan2(d.x,d.y),1.0-exp(-5*dt))
	ch.sync()
	ch.inner.position.y = -0.15
	for shoe in [ch._fl,ch._fr]:
		shoe.position.y = 0.29
		shoe.position.z = 0.49
		shoe.rotation.x = -0.35
	ch._shoes_tilted = true # Chara.anim restores the walking pose when she gets up.
	book.position = Vector3(-0.035,0.64,0.52)
	book.rotation.x = -0.53
	ch._hl.position = book.transform*Vector3(-0.29,0,0.02)
	var lift := smoothstep(0.3,0.8,cos(time*1.45))
	var tip := Vector3(0.094*sin(time*2.7),0.046+lift*0.12,0.067*cos(time*5.7))
	pencil.position = book.transform*tip
	pencil.rotation.z = -0.92+0.09*sin(time*3.0)
	ch._hr.position = pencil.transform*(Vector3.UP*0.21)

