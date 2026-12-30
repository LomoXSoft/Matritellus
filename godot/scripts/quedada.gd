extends RefCounted
## One conversation at a time. Hand props are the ones the walker
## already carries, so a phone never appears in an empty hand.
const P = preload("res://scripts/parts.gd")
const GAP := 3.8
const ROUND := 24.0
var G
var kind: String
var members: Array
var mid: Vector2
var front: Vector2
var seat_y := 0.0
var meal: Node3D
var elapsed := 0.0
var cycle := 0
var turn := -1
var lines: Array
var rivals := []
var kata
const ARCADE_TALK := ["perfect","record_kata"]
var phone
var action := ""

func _init(game,place: String,people: Array,center: Vector2,f: Vector2) -> void:
	G = game
	kind = place
	members = people
	mid = center
	front = f
	_next_lines()

func _next_lines() -> void:
	var all: Array = Loc.t("pandilla_"+kind)
	lines = all[posmod(G.day_n+cycle,all.size())]
	# Keep their street dialogue in the right mouths even in a group of five.
	rivals.clear()
	# Katakumba calls across from the tournament cabinet. He never leaves it
	# or takes over either teenager's pose at the two side machines.
	kata = null
	if kind=="arcade" and cycle%2==1:
		var champ = G.named.get("katakumba")
		if is_instance_valid(champ) and not champ.away and not champ.is_barking():
			kata = champ
			var topic: String = ARCADE_TALK[posmod(G.day_n+floori(cycle/2.0),ARCADE_TALK.size())]
			lines = Loc.t("cruce_vec_"+topic)
	if kind in ["paseo","plaza"] and cycle % 3 == 0:
		var j = G.named.get("jonathan")
		var m = G.named.get("moha")
		if j in members and m in members:
			rivals = [j,m]
			var topics: Array = preload("res://scripts/corrillos.gd").PAIRS["jonathan|moha"]
			var index: int = G.day_n + floori(cycle / 3.0) + (1 if kind=="plaza" else 0)
			lines = Loc.t("cruce_" + topics[1 + posmod(index,topics.size()-1)])
	turn = -1
	phone = null
	for n in members:
		if n._handheld and n.look_data.item=="phone":
			phone = n
			break

func _talking(n) -> bool:
	return G.talk_npc==n or (G.dlg!=null and G.dlg.get("from")==n) or (G._ask!=null and G._ask.get("from")==n)

func _pulse(start: float,end: float) -> float:
	return smoothstep(start,start+0.59,elapsed)*(1-smoothstep(end-0.59,end,elapsed))

func tick(dt: float) -> void:
	if members.size()<2 or not members.all(is_instance_valid):
		return
	if not rivals.is_empty() and (rivals[0] not in members or rivals[1] not in members):
		# Don't hand the missing rival's next line to another member.
		elapsed = 0.0
		cycle += 1
		_next_lines()
	elif phone and not members.has(phone):
		_next_lines()
	if kind=="arcade" and (not G.indoors or G.inside_of!=G.recress.sala or G.recress.cine or not G.recress.sala.open):
		return
	if kata!=null and (not is_instance_valid(kata) or kata.away or kata!=G.named.get("katakumba")):
		cycle += 1
		elapsed = 0.0
		_next_lines()
	var interrupted := G.dlg!=null or G._ask!=null or G.talk_npc!=null
	if not interrupted:
		elapsed += dt
		if elapsed>=ROUND:
			elapsed = fmod(elapsed,ROUND)
			cycle += 1
			_next_lines()
	var step := floori(elapsed/GAP)
	var speaker = members[(step+cycle)%members.size()] if rivals.is_empty() else rivals[step%2]
	if is_instance_valid(kata) and step<lines.size():
		speaker = kata if step%2==0 else members[1]
	if not interrupted and step!=turn and dt>0 and mid.distance_squared_to(G.player.p)<13*13:
		turn = step
		if step<lines.size() and not speaker.is_barking():
			speaker.bark(lines[step],3.24)
			var label: Label3D = speaker._label
			if not label.has_meta("before_meet"):
				label.set_meta("before_meet",[label.position,label.width,label.pixel_size,label.vertical_alignment])
			label.pixel_size = 0.0076
			label.width = 530
			label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			label.position.y = 2.22*speaker.size + (0.25 if kind=="cena" else 0.0)
	var selfie := 0.0
	var video := 0.0
	if not interrupted and phone and kind not in ["arcade","cena"]:
		if kind=="plaza":
			selfie = _pulse(0.1,10.4)
			video = _pulse(15.3,22.0)
		else:
			video = _pulse(0.2,9.5)
			selfie = _pulse(14.5,21.5)
	action = "selfie" if selfie>0 else ("video" if video>0 else kind)
	var lens := mid+front*2.7
	if selfie>0:
		lens = phone.p+front*0.92-Vector2(front.y,-front.x)*0.66
	elif video>0:
		lens = phone.p+(mid-phone.p).normalized()*0.8
	for i in members.size():
		var n = members[i]
		if n.state!="busy" or n.away or n.phone:
			continue
		var seated := kind=="cena" or (kind=="paseo" and i==0)
		var dest: Vector2 = mid if speaker==n or step>=lines.size() else speaker.p
		var face: Vector2 = dest-n.p
		var look := dest
		if _talking(n):
			look = G.player.p
			face = look-n.p
		elif kind=="arcade":
			face = front
		elif seated:
			face = front if i==0 else -front
		elif selfie>0:
			face = face.normalized().lerp(front if n==phone else (lens-n.p).normalized(),selfie)
		elif video>0 and n!=phone:
			face = face.normalized().lerp((lens-n.p).normalized(),video)
		if selfie>0 or (video>0 and n!=phone):
			look = lens
		var target := atan2(face.x,face.y)
		n.h = rotate_toward(n.h,target,dt*4.3) if dt>0 else target
		n.y = 0.0
		n.anim(false,dt,0)
		if seated:
			n.y = seat_y-n.global_position.y-0.257*n.size
			for foot in [n._fl,n._fr]:
				foot.position = Vector3(signf(foot.position.x)*0.164,0.19,0.343 if kind=="cena" else 0.425)
				foot.rotation.x = -0.31
		var laugh := 0.0 if interrupted else _pulse(lines.size()*GAP-1.6+i*0.12,lines.size()*GAP+0.74+i*0.12)
		var wave := sin(17*elapsed+i)
		n.y += laugh*0.038*absf(wave)
		n.sync()
		n.look_at_spot(look,dt)
		n.neck.rotation.x = laugh*(-0.085+0.046*wave)
		if laugh>0.63:
			n.set_blink(1)
		elif n._blink_t<0.0:
			n.set_blink(0)
		if n._handheld:
			n._handheld.visible = kind not in ["cena","arcade"]
		if _talking(n):
			continue
		if kind=="arcade":
			# One hand on the stick, the other tapping the buttons.
			n.box_hands(Vector3(-0.18+0.052*sin(elapsed*5+i),0.98,0.54),Vector3(0.225,0.94+0.045*wave,0.526))
			n.neck.rotation.x = -0.1
		elif kind=="cena":
			var bite := _pulse(1.0+i*6,4.7+i*6) + _pulse(13.0+i*5,16.0+i*5)
			n.box_hands(Vector3(-0.35,0.67,0.35),Vector3(0.22,0.65,0.46).lerp(Vector3(0.17,0.90,0.59),bite))
			if meal:
				var food := meal.get_child(i) as Node3D
				var side := 1 if i else -1
				var tip: Vector3 = meal.to_local(n.neck.to_global(Vector3(0.057,1.19,0.48)))
				var hand: Vector3 = meal.to_local(n._hr.global_position)
				var axis := (tip-hand).normalized()
				food.position = Vector3(0,0.113,side*0.096).lerp(tip-axis*0.25,bite)
				food.quaternion = Quaternion.IDENTITY.slerp(Quaternion(Vector3.RIGHT,axis),bite)
		elif n==phone:
			n._hr.position = n._hr.position.lerp(Vector3(-0.63,1.60,0.82),selfie).lerp(Vector3(0.21,1.01,0.76),video)
			n._handheld.rotation = Vector3(0.31,0.44,-0.12).lerp(Vector3(-0.19,0.21,0.03),selfie).lerp(Vector3(-0.12,PI,PI/2),video)
			n.neck.rotation.x += 0.15*video
		elif n._handheld and n.look_data.item=="roster":
			var sip := _pulse(12.6+i*0.68,15.2+i*0.68)
			n._handheld.rotation.x = -0.78*sip
			n.neck.rotation.x -= 0.09*sip
			if sip>0:
				# Solve the hand position from the actual can rim, including
				# the sitter's scale and the head turning towards a friend.
				var mouth: Vector3 = n.neck.transform*Vector3(0.07,1.21,0.49)
				var rim: Vector3 = n._hr.basis*(n._handheld.transform*(Vector3.UP*0.18))
				n._hr.position = n._hr.position.lerp(mouth-rim,sip)
		elif seated:
			n._hl.position = Vector3(-0.34,0.55,0.38)
		if kind not in ["arcade","cena"]:
			if n==speaker and step<lines.size() and not interrupted:
				n._hl.position = Vector3(-0.51,0.8+sin(elapsed*6)*0.068,0.31)
			if selfie>0 and n!=phone and i%2==0:
				n._hl.position = n._hl.position.lerp(Vector3(-0.71,1.09+0.067*wave,0.39),selfie)

static func dinner(shop) -> Node3D:
	# Two wraps in foil, lettuce, tomato, a tray and two drinks.
	var root := Node3D.new()
	shop.add_child(root)
	root.position = Vector3(4.44,shop.FLOOR+0.764,-1.30)
	var tray := Node3D.new()
	root.add_child(tray)
	tray.add_child(P.part("box",0x911d26,Vector3(0,0.012,0),Vector3(0.65,0.022,0.41)))
	for side in [-1,1]:
		var x: float = side*0.41
		tray.add_child(P.part("cyl",0xe34831,Vector3(x,0.108,0),Vector3(0.073,0.216,0.073)))
		tray.add_child(P.part("cyl",0xfff6de,Vector3(x,0.22,0),Vector3(0.08,0.018,0.08)))
		tray.add_child(P.part("cyl",0xefa438,Vector3(x,0.268,0),Vector3(0.01,0.093,0.01)))
		var wrap := Node3D.new()
		wrap.name = "Durum"
		root.add_child(wrap,true)
		root.move_child(wrap,root.get_child_count()-2)
		var at := Vector3.ZERO
		for bit in [[0xd1d4db,-0.115,0.266],[0xf0c583,0.127,0.197],[0x70aa38,0.235,0.036]]:
			var food := P.part("cyl",bit[0],at+Vector3.RIGHT*bit[1],Vector3(0.085,bit[2],0.085))
			food.rotation.z = PI/2
			wrap.add_child(food)
		wrap.add_child(P.part("ball",0xd73321,at+Vector3(0.24,0.041,0),Vector3.ONE*0.043))
		P.merge_under(wrap)
	P.merge_under(tray)
	return root
