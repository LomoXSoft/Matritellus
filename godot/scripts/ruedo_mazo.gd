extends Node3D
## The actual arena, with a cast local to this game. All poses use the same clock as the judge.
const Fair = preload("res://scripts/feria_mazo.gd")
const Rules = preload("res://scripts/al_quite.gd")
const Move = Rules.Move
var game: Rules
var cam: Camera3D
var runner: Fair.Guest
var bull: Node3D
var shoe: Node3D
var bare_foot: Node3D
var contact: Vector3
var at_impact: Transform3D
var facing: float
var crowd := []
var cloths := []
const DUST_SIZE := Vector3(0.18,0.12,0.15)
var dust: Node3D
var diving := false
var feet: Vector2
var previous_time := 0.0
var reacted := false
var pusher: Fair.Guest

func setup(g,rules: Rules) -> void:
	game = rules
	cam = g.cam
	runner = Fair.guest(self,"Jugador",Vector3.ZERO,-PI/2,g.player.look)
	feet = Vector2(runner._fl.position.x,runner._fr.position.x)
	game.barefoot = runner.look.get("shoe_type",runner.FIRST_CALZADO)==runner.BAREFOOT
	bare_foot = runner._foot(feet.y,0,runner.BAREFOOT,runner.look.get("skin",0xf6c9a0))
	runner.inner.add_child(bare_foot)
	shoe = runner._fr.duplicate()
	add_child(shoe)
	dust = Fair.group(self)
	for i in 12:
		Fair.part(dust,"ball",0xe8c380 if i%2 else 0xf6da95,Vector3.ZERO,DUST_SIZE).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not game.training:
		_stands()
	reset()

func _stands() -> void:
	var dad := Fair.guest(self,"m",Vector3(0,1.63,-21.04),0,Fair.LOOKS.m)
	crowd.append(dad)
	for i in 12:
		var a := (i-5.5)*0.069
		var pos := Vector3(sin(a)*22.25,2.24,-cos(a)*22.25)
		var style: Dictionary = Fair.LOOKS["r" if i%2 else "n"].duplicate()
		style.shirt = [0xe47a45,0xecbf6f,0x378994,0xa54349][i%4]
		style.hair_style = [1,3,11,0,9][i%5]
		style.hair = [0x553326,0x342824,0xc8beac][i%3]
		crowd.append(Fair.guest(self,"Peña"+str(i),pos,-a,style))
	for viewer in crowd:
		viewer.set_meta("base_y",viewer.position.y)
		var cloth := Fair.group(viewer.inner)
		cloths.append(cloth)
		Fair.part(cloth,"box",0xfffdf5,Vector3(0.18,0.25,0),Vector3(0.44,0.48,0.04),Vector3(0,0,-0.23))
		for mesh in viewer.vis.find_children("*","GeometryInstance3D",true,false):
			mesh.visibility_range_end = 0.0

func reset() -> void:
	if bull!=null:
		bull.hide()
		bull.queue_free()
	bull = Fair.charge(self,game.training,Rules.COATS[game.kind])
	bull.rotation.y = PI/2
	bull.scale = Vector3.ONE*game.size
	if game.training:
		pusher = Fair.guest(bull,"Peña",Vector3(0,0,-1.89),0,Fair.LOOKS.n)
	else:
		var head := bull.get_node("Testuz")
		if game.kind in [Rules.Bull.MALASOMBRA,Rules.Bull.HEREDERO]:
			Fair.part(head,"ball",0xf4ddba,Vector3(0,0.235,0.383),Vector3(0.113,0.154,0.05))
		if game.kind==Rules.Bull.NOTARIO:
			for side in [-1,1]:
				Fair.part(bull,"ball",0xf5ebda,Vector3(side*0.49,1.04,-0.26),Vector3(0.128,0.262,0.411))
	shoe.hide()
	bare_foot.hide()
	runner._fr.show()
	runner.stand_up()
	runner.neck.rotation.y = 0
	diving = false
	dust.hide()
	for i in crowd.size():
		var fan = crowd[i]
		fan.stand_up()
		fan.position.y = fan.get_meta("base_y")
		cloths[i].hide()
	previous_time = 0
	reacted = false
	pose()

func _charge() -> void:
	var travel := Rules.RUN-game.gap
	var cycle := travel*1.72/game.size
	var delta := game.time-previous_time
	var v := clampf((game.distance_at(previous_time)-game.gap)/maxf(0.001,delta),0,game.speed)
	var gait := minf(1.0,v/3.0)
	var over := game.time-game.arrival
	# Ease to a stop on the far side instead of running through the barrier.
	if over>0.42:
		travel = Rules.RUN+game.speed*(0.42+0.38*(1.0-exp(-(over-0.42)/0.38)))
		gait *= exp(-(over-0.42)/0.25)
	bull.position = Vector3(3.0+travel-Rules.RUN-(1.4 if game.training else 1.74)*game.size,0.05,0)
	if game.saved:
		var leap := clampf((over+0.07)/0.82,0,1)
		bull.position.y += 1.30*4*leap*(1-leap)
	if game.training:
		pusher.anim(gait>0.1,delta,game.speed*gait)
		pusher.box_hands(Vector3(-0.35,0.86,0.28),Vector3(0.35,0.86,0.28))
		return
	for i in 4:
		var leg := bull.get_node("Leg"+str(i))
		var angle := cycle+float([0.0,1.1,3.8,4.9][i])
		leg.rotation.x = sin(angle)*0.60*gait
		leg.position.y = 0.86+gait*(-0.09*absf(sin(angle))+0.084*maxf(0,cos(angle)))
	var nod := 0.16*sin(game.time*6.0)*(1.0-gait)
	if game.judged and not game.successful:
		nod -= 0.58*sin(PI*clampf(over/0.32,0,1))
	bull.get_node("Testuz").rotation.x = 0.13+0.12*sin(cycle)*gait+nod

func _hands(width: float,height: float,reach: float) -> void:
	runner.box_hands(Vector3(-width,height,reach),Vector3(width,height,reach))

func _feet(lift: float,kick: float) -> void:
	runner._fl.position = Vector3(feet.x,0.13+lift,0.05+kick)
	runner._fr.position = Vector3(feet.y,0.13+lift,0.05-kick)

func _trick() -> void:
	runner.position = Vector3(3,0.05,0)
	runner.rotation.y = -PI/2
	runner.inner.transform = Transform3D.IDENTITY
	_feet(0,0)
	_hands(runner._hx,0.68,0)
	if game.move<0:
		return
	var since := game.time-game.takeoff
	var error := game.arrival-game.takeoff-Rules.IDEAL
	var misses := absf(error)>game.tolerance(game.move)
	if game.move in [Move.LEFT,Move.RIGHT,Move.BACK]:
		var side := -1 if game.move==Move.LEFT else 1
		var k := smoothstep(0,0.3,since)
		if misses:
			k *= 1.0-smoothstep(0.18,0.56,since)
		var spring := sin(k*PI)
		runner.position += Vector3(0,0.27*spring,k*side*2.08)
		if game.move==Move.BACK and game.successful:
			var pivot_step := clampf((game.time-game.arrival)/0.49,0,1)
			runner.position.y += 0.24*sin(PI*pivot_step)
		var turn := PI if game.move==Move.BACK else 0.81
		runner.rotation.y -= side*k*turn
		runner.inner.rotation.z = side*spring*0.34
		runner.neck.rotation.y = 0.56*side*k if game.move==Move.BACK else 0.0
		_feet(0.09*spring,0.19*spring)
		_hands(runner._hx+spring*0.25,0.68+0.29*spring,0.0)
		return
	# Parabolic jump. The follow-through carries the feet past the hindquarters.
	var flight := clampf(since/Rules.FLIGHT,0,1)
	var arc := 4*flight*(1-flight)
	var lift := 2.92*arc
	if misses:
		lift *= 1.0-0.72*smoothstep(0.13,0.32,since)
	runner.position += Vector3(-1.65*flight,lift,0)
	runner.rotation.y += 0.48*arc
	if game.move==Move.FLIP:
		runner.rotation.y -= smoothstep(0.24,0.48,since)*arc
	var tuck := sin(PI*smoothstep(0.16,0.91,flight))
	var pitch := 0.18*arc
	_feet(0.06*arc,0.27*arc)
	_hands(runner._hx+arc*0.09,0.68+arc*0.42,0.29*arc)
	if game.move==Move.FLIP:
		pitch = TAU*smoothstep(0.17,0.95,flight)
		_feet(0.10*tuck,0.31*tuck)
		_hands(runner._hx,0.68-0.17*tuck,0.38*tuck)
	elif game.move==Move.ANGEL:
		pitch = 1.45*tuck
		_hands(runner._hx+0.36*tuck,0.68+0.24*tuck,0.08)
		_feet(0,0)
	var pivot := Vector3.UP*0.86
	var basis_x := Basis(Vector3.RIGHT,pitch)
	if game.move==Move.ANGEL:
		basis_x = basis_x*Basis(Vector3.BACK,0.49*tuck)
	runner.inner.transform = Transform3D(basis_x,pivot-basis_x*pivot)
	runner.inner.scale.y *= 1.0-0.11*sin(PI*clampf((since-1.10)/0.18,0,1))

func _fall(elapsed: float) -> void:
	var kind := game.mishap
	var duration: float = [0.46,0.86,0.76,1.04,1.16][kind]
	var k := clampf(elapsed/duration,0,1)
	var arc := 4*k*(1-k)
	var target: Vector3 = [Vector3(4.65,0,1.56),Vector3(7,0,1.65),Vector3(5,0,-2.16),
		Vector3(5.4,0,-17.35),Vector3(3.9,1.63,-20.71)][kind]
	var height: float = [0.61,2.25,1.85,3.6,4.9][kind]
	runner.position = contact.lerp(target+Vector3.UP*0.05,k)+Vector3.UP*arc*height
	runner.rotation.y = lerp_angle(facing,-0.2,k)
	runner.neck.rotation.y = 0
	var spin := -PI/2 if kind in [0,2] else -TAU-PI/2
	runner.tumble_pose(spin*k)
	_hands(0.55,0.76+arc*0.32,0.1)
	_feet(0,0.21*arc)
	if kind==0 or kind==3:
		# Sit in the dust or end up leaning against the boards.
		runner.inner.transform = Transform3D(Basis(Vector3.RIGHT,-0.39*k),Vector3(0,-0.17*k,0))
		_feet(0.23*k,0)
		runner._fl.position.z += 0.35*k
		runner._fr.position.z += 0.35*k
	if elapsed<0.15:
		runner.inner.transform = at_impact.interpolate_with(runner.inner.transform,smoothstep(0,0.15,elapsed))
	if kind==2:
		var u := clampf(elapsed/1.12,0,1)
		runner._fr.hide()
		bare_foot.show()
		bare_foot.position = runner._fr.position
		shoe.show()
		shoe.position = contact.lerp(Vector3(0,0.04,1.62),u)+Vector3.UP*(0.13+12*u*(1-u))
		shoe.rotation.x = TAU*2*u
	runner.dazed(k>=1)

func _dive() -> void:
	var age := game.time-game.dive_time
	var over := game.time-game.arrival
	var down := smoothstep(0,0.19,age)
	var curl := smoothstep(0.23,0.84,over)
	runner.position = contact.lerp(Vector3(3.0,0.05,0),down)
	runner.position.z += 1.8*curl
	runner.rotation.y = lerp_angle(facing,-PI/2,down)
	runner.tumble_pose(PI/2)
	var pivot := Vector3.UP*0.49
	var roll := Basis(Vector3.FORWARD,TAU*curl)
	runner.inner.transform = at_impact.interpolate_with(Transform3D(roll,pivot-roll*pivot)*runner.inner.transform,down)
	_hands(0.52,0.74,0.16)
	_feet(0,0)
	if over>0.85:
		runner.fall_pose(0.57+over-0.85,false,PI/2,0.45)

func _balance_pose() -> void:
	var elapsed := game.time-game.touchdown
	var progress := clampf(game.clock/Rules.SECONDS[game.move],0,1)
	var angle := -game.lean*0.58*smoothstep(0,0.23,progress)
	var settle := smoothstep(0.0,0.32,elapsed)
	# Tilt in screen space, independent of which way the player is turning.
	var axis := runner.transform.basis.inverse()*Vector3.BACK
	var pivot := Vector3.UP*maxf(0,0.86*(1.0-progress))
	var damp := 1.0-settle
	if game.landing==Rules.Landing.CLOSE:
		var step := clampf(elapsed/0.61,0,1)
		var walk := sin(TAU*step)
		runner.position.x += game.lean*1.53*step
		runner.position.y += absf(walk)*0.08
		_feet(absf(walk)*0.07,0.22*walk)
		angle = angle*(1-step)+0.13*walk
	elif game.landing==Rules.Landing.WOBBLE:
		var wobble := clampf(elapsed/0.94,0,1)
		angle *= cos(PI*3.0*wobble)*(1-wobble)
		var wave := sin(PI*5*wobble)
		var reach := 1.0-smoothstep(0.58,1.0,wobble)
		var spread := runner._hx+reach*0.25
		runner.box_hands(Vector3(-spread,0.68+reach*(0.39+0.29*wave),0.17),Vector3(spread,0.68+reach*(0.39-0.29*wave),0.17))
	elif game.landing==Rules.Landing.FALL:
		var sit := smoothstep(0,0.38,elapsed)
		angle *= 1.0-sit
		runner.inner.transform = runner.inner.transform.interpolate_with(Transform3D(Basis(Vector3.RIGHT,-0.43),Vector3(0,-0.23,0)),sit)
		runner.position.y += 0.1*sin(PI*clampf((elapsed-0.38)/0.28,0,1))
		_feet(0.26*sit,0)
		runner._fl.position.z += 0.38*sit
		runner._fr.position.z += 0.38*sit
		_hands(runner._hx+0.16*sit,0.68-0.34*sit,0.03)
		runner.dazed(elapsed>0.5)
	else:
		angle *= damp
		if game.landing==Rules.Landing.STUCK:
			var cheer := smoothstep(0.04,0.37,elapsed)
			_hands(runner._hx+0.25*cheer,0.68+0.88*cheer,0.1)
		elif game.balancing:
			var arms := smoothstep(0.4,0.93,progress)
			runner._hl.position = runner._hl.position.lerp(Vector3(-0.65,0.96-game.lean*0.33,0.03),arms)
			runner._hr.position = runner._hr.position.lerp(Vector3(0.65,0.96+game.lean*0.33,0.03),arms)
	var tilt := Basis(axis.normalized(),angle)
	runner.inner.transform = Transform3D(tilt,pivot-tilt*pivot)*runner.inner.transform

func _celebrate() -> void:
	var elapsed := game.time-game.touchdown
	if game.master:
		var puff := clampf(elapsed/0.68,0,1)
		dust.position = runner.position
		dust.visible = puff<1.0
		for i in dust.get_child_count():
			var clod := dust.get_child(i) as MeshInstance3D
			var a := i*2.4
			clod.position = Vector3(sin(a)*(0.23+puff*1.17),0.05+sin(PI*puff)*(0.12+0.13*(i%3)),cos(a)*(0.24+puff*0.53))
			clod.scale = DUST_SIZE*maxf(0.01,(1.0-puff)*(0.7+0.36*(i%3)))
			clod.transparency = 0.27+puff*0.68
	for i in crowd.size():
		var fan = crowd[i]
		var beat := elapsed*13+i*0.71
		if game.master:
			var rise := smoothstep(0,0.22,elapsed-0.018*i)
			fan.position.y = float(fan.get_meta("base_y"))+rise*(0.18+0.09*absf(sin(beat)))
			fan.box_hands(Vector3(-0.58,1.62,0.28),Vector3(0.53+0.24*sin(beat),1.96,0.19))
			var cloth := cloths[i] as Node3D
			cloth.visible = true
			cloth.position = fan._hr.position
			cloth.rotation.z = 0.84*sin(beat)
			cloth.rotation.x = 0.35*cos(beat)
		elif game.landing<=Rules.Landing.CLEAN:
			var clap := absf(sin(beat))*0.31
			var h := 1.8 if game.perfect else 1.03
			fan.box_hands(Vector3(-0.09-clap,h,0.46),Vector3(0.09+clap,h,0.46))

func _camera() -> void:
	# Keep both ends of the run-up visible, then close in on the pass.
	var zoom := smoothstep(0.0,0.8,1.22-(game.arrival-game.time))
	var focus := Vector3(-1.96,0.33,0).lerp(Vector3(2.42,1.2,0),zoom)
	var eye := Vector3(-1,6.1,14.9).lerp(Vector3(3.8,3.99,9.45),zoom)
	if game.move in [Move.JUMP,Move.ANGEL,Move.FLIP]:
		focus.y += runner.position.y*0.31
	if game.judged and not game.successful:
		var follow := smoothstep(0,0.36,game.time-game.arrival)
		focus = focus.lerp(runner.position+Vector3.UP*0.83,follow)
		eye = eye.lerp(runner.position+Vector3(1.73,3.8,8.2),follow)
	if game.touchdown>0:
		var close := smoothstep(game.balance_start-0.09,game.touchdown+0.12,game.time)
		var x := 3.0 if game.move==Move.BACK else 1.35
		var z := 2.08 if game.move==Move.BACK else 0.0
		focus = focus.lerp(Vector3(x,0.88,z),close)
		eye = eye.lerp(Vector3(x-0.69,2.14,z+6.6),close)
	elif game.successful:
		var settle := smoothstep(0.41,0.98,game.time-game.arrival)
		focus = focus.lerp(Vector3(4.4,0.75,0),settle)
		eye = eye.lerp(Vector3(4.5,4.52,12.32),settle)
	cam.fov = 46
	cam.global_position = to_global(eye)
	cam.look_at(to_global(focus))

func pose() -> void:
	_charge()
	if game.saved:
		if not diving:
			diving = true
			_capture()
		_dive()
	elif game.judged and not game.successful:
		if not reacted:
			_capture()
		_fall(game.time-game.arrival)
	else:
		_trick()
		if game.successful:
			var salute := smoothstep(0.68,0.97,game.time-game.arrival)
			if game.touchdown>0:
				salute = smoothstep(-0.15,0.31,game.time-game.touchdown)
			runner.rotation.y = lerp_angle(runner.rotation.y,0.13,salute)
			runner.neck.rotation.y *= 1.0-salute
			if game.balancing or game.landing>=0:
				_balance_pose()
			elif game.perfect and salute>0:
				runner._hr.position = runner._hr.position.lerp(Vector3(0.59,1.42,0.06),salute)
	var settled := game.judged and (game.touchdown==0 or game.landing>=0)
	if settled and not reacted:
		reacted = true
		if (game.master or game.perfect and game.touchdown==0) and not game.training:
			Sfx._play(preload("res://assets/diario/aplausos.wav"),-8)
		elif not game.successful or game.landing==Rules.Landing.FALL or game.saved:
			Sfx.noise(0.14,-15)
	if settled and game.successful and not game.saved:
		_celebrate()
	_camera()
	previous_time = game.time

func _capture() -> void:
	contact = runner.position
	at_impact = runner.inner.transform
	facing = runner.rotation.y
