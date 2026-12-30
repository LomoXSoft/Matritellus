extends RefCounted
## Doubles, in the same local metres as the wall drill. 0 and 1 play
## at the near end. Each shot has a single receiver and a covering partner.
const B = preload("res://scripts/bola_padel.gd")
const ORDER := [0,2,1,3]
enum { READY, SERVING, LIVE, POINT, GAME, FINISHED }
enum { NORMAL, DRIVE, LOB }
enum { PLAYER, VIUDA, NET, DEFENCE }
var ball := B.new()
var state := READY
var games := [0,0]
var score := [0,0]
var winner := -1
var fault := ""
var server := 0
var first := 0
var hitter := 0
var receiver := 0
var hits := 0
var roles := [PLAYER,VIUDA,NET,DEFENCE]
var feet: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]
var goals := feet.duplicate()
var swing := [0.0,0.0,0.0,0.0]
var side := [1.0,1.0,1.0,1.0]
var speed := [0.0,0.0,0.0,0.0]
var age := 0.0
var interval := 0.0
var clock := 0.0
var contact := 0.0
var planned_walls := 0
var reaction := 0.0
var manual := 0.0
var buffered := 0.0
var kind := NORMAL
var aim := Vector2.ZERO
var sound := ""
var contacts: Array[String] = []
var rng := RandomNumberGenerator.new()
var serve_x := 1.0

func _init(with_viuda := true, first_game := 0) -> void:
	if not with_viuda: roles = [PLAYER,DEFENCE,VIUDA,NET]
	first = first_game
	_prepare()

static func half(i: int) -> float:
	return 1.0 if i<2 else -1.0

func points(team: int) -> String:
	return "–" if state in [GAME,FINISHED] else ["0","15","30","40"][score[team]]

func golden() -> bool:
	return score[0]==3 and score[1]==3

func _prepare() -> void:
	server = ORDER[(first+games[0]+games[1])%4]
	serve_x = half(server)*(1 if (score[0]+score[1])%2==0 else -1)
	state = READY
	age = 0
	manual = 0
	buffered = 0
	swing.fill(0.0)
	speed.fill(0.0)
	winner = -1
	fault = ""
	hits = 0
	feet[server] = Vector2(serve_x*2.35,half(server)*8.21)
	feet[server^1] = Vector2(-serve_x*2.45,half(server)*3.35)
	var other := 2 if server<2 else 0
	feet[other] = Vector2(half(other)*2.5,half(other)*7.65)
	feet[other+1] = Vector2(-half(other)*2.5,half(other)*7.65)
	ball.p = Vector3(feet[server].x-half(server)*0.63,1.03,feet[server].y-half(server)*0.53)
	ball.v = Vector3.ZERO

func press(style: int,stick: Vector2) -> void:
	if state==READY:
		if server==0:
			aim = stick
			_begin_serve()
		return
	if state!=LIVE or hitter<2 or swing[0]>0: return
	if hits==1 and receiver!=0: return
	kind = style
	aim = stick
	buffered = 0.22 if style==DRIVE else 0.32
	swing[0] = 0.55
	side[0] = -1.0 if ball.p.x>feet[0].x else 1.0

func _begin_serve() -> void:
	age = 0
	state = SERVING

func tick(dt: float, stick: Vector2) -> void:
	contacts.clear()
	sound = ""
	clock += dt
	while clock+1e-9>=B.STEP:
		_step(stick)
		clock -= B.STEP

func _step(stick: Vector2) -> void:
	age += B.STEP
	for i in 4: swing[i] = maxf(0,swing[i]-B.STEP)
	if state==FINISHED: return
	if state in [POINT,GAME]:
		if age>interval:
			if state==GAME: score = [0,0]
			_prepare()
		return
	if state==READY:
		if server!=0 and age>1.1: _begin_serve()
		return
	if state==SERVING:
		# Drop, one bounce, underarm contact below the waist.
		if age<0.36:
			ball.p.y = 1.03-0.922*pow(age/0.36,2)
		else:
			if age-B.STEP<0.36: contacts.append("floor")
			var u := minf(1,(age-0.36)/0.28)
			ball.p.y = B.R+0.69*u*(2-u)
		if age>=0.64:
			var offset := aim.x if server==0 else rng.randf_range(-1,1)
			_launch(server,Vector2(-serve_x*2.57+offset*1.52,-half(server)*5.35),0.94)
		return
	ball.tick(B.STEP)
	contacts.append_array(ball.events)
	if ball.end!="":
		var team := hitter>>1
		_point(team if ball.end in ["double","escape"] else 1-team,ball.end)
		return
	if stick.length_squared()>0.02: manual = 0.24
	manual = maxf(0,manual-B.STEP)
	_move(stick)
	if buffered>0 and reachable(0):
		_strike(0)
	elif receiver!=0 and age>=contact and ball.walls>=planned_walls and reachable(receiver):
		_strike(receiver)
	buffered = maxf(0,buffered-B.STEP)

func reachable(i: int) -> bool:
	if state!=LIVE or (i>>1)==(hitter>>1) or ball.p.z*half(i)<=0.08: return false
	if hits==1 and (not ball.bounced or i!=receiver): return false
	var dz: float = (feet[i].y-ball.p.z)*half(i)
	var reach := 1.48 if i==0 else 1.27
	return ball.p.y>0.19 and ball.p.y<2.22 and dz>=-0.46 and dz<1.46 and absf(ball.p.x-feet[i].x)<reach

func _move(stick: Vector2) -> void:
	# Yield a ball left behind by a manual run across the court. Never
	# change receiver on a serve, or after the player has called for it.
	if receiver==0 and hits>1 and manual>0 and buffered<=0 and contact-age>0.18:
		var remaining := contact-age
		var gap := feet[0].distance_to(goals[0])
		var cover := feet[1].distance_to(goals[0])
		if gap>remaining*6.95+0.68 and cover<remaining*5.85+0.4:
			receiver = 1
			goals[1] = goals[0]
			goals[0] = Vector2(-signf(goals[1].x)*2.1,clampf(goals[1].y,2.4,7.3))
	for i in 4:
		var old := feet[i]
		var pace := 6.95 if i==0 else (6.24 if roles[i]==DEFENCE else 5.85)
		var dest: Vector2 = goals[i]
		if i==0 and manual>0:
			dest = old+stick*pace*B.STEP
		elif age<(reaction if i==receiver else 0.14) and i!=0:
			dest = old
		elif i==1 and receiver!=1 and absf(feet[0].x)>0.88:
			# The player may cross the centre line under manual control.
			dest.x = -signf(feet[0].x)*absf(dest.x)
		feet[i] = _inside(old.move_toward(dest,pace*B.STEP),i)
		speed[i] = old.distance_to(feet[i])/B.STEP
	for a in [0,2]:
		var d := feet[a+1]-feet[a]
		if d.length_squared()>=1.13*1.13: continue
		var push := (d.normalized() if d.length_squared()>0.00001 else Vector2.RIGHT)*(1.13-d.length())
		var share := 0.0 if a==0 and manual>0 else (0.85 if receiver==a+1 else 0.15)
		feet[a] = _inside(feet[a]-push*share,a)
		feet[a+1] = _inside(feet[a+1]+push*(1-share),a+1)

static func _inside(pos: Vector2,i: int) -> Vector2:
	return Vector2(clampf(pos.x,-4.36,4.36),half(i)*clampf(absf(pos.y),0.87,9.34))

func _strike(i: int) -> void:
	var dir := half(i)
	var shot := kind
	var depth := 7.7
	var x := 0.0
	var stretch := absf(ball.p.x-feet[i].x)
	if i==0:
		var timing := (feet[0].y-ball.p.z-0.63)
		x = aim.x*4.32 if absf(aim.x)>0.12 else -ball.p.x*0.68
		x += timing*side[0]*(0.93 if shot==DRIVE else 0.48)
		depth = (8.35 if shot==DRIVE else 7.15)-aim.y*1.48
	else:
		var a := 2 if i<2 else 0
		var left := minf(absf(feet[a].x+3.9),absf(feet[a+1].x+3.9))
		var right := minf(absf(feet[a].x-3.9),absf(feet[a+1].x-3.9))
		var at_net := maxf(absf(feet[a].y),absf(feet[a+1].y))<4.8
		var high := ball.p.y>1.35
		var attack: bool = roles[i]==VIUDA or (roles[i]==NET and not ball.bounced)
		shot = NORMAL
		if at_net or (roles[i]==DEFENCE and rng.randf()<0.42):
			shot = LOB
		elif high or (attack and ball.p.y>0.78 and rng.randf()<0.6):
			shot = DRIVE
		var lane := -1.0 if left>right else 1.0
		if absf(left-right)<0.55 or rng.randf()<0.3:
			lane = -1.0 if rng.randf()<0.5 else 1.0
		x = lane*rng.randf_range(2.1,4.39)
		if absf(feet[a].x-feet[a+1].x)>5.8: x = rng.randf_range(-0.7,0.7)
		depth = rng.randf_range(5.2,9.18)
		# Late or stretched returns become less accurate over long rallies.
		var error := maxf(0,stretch-0.65)+maxf(0,hits-3)*0.29+0.18*ball.walls
		x += rng.randf_range(-error,error)
		depth += rng.randf_range(-error,error)
	if shot==LOB: depth = 8.67
	var to := Vector2(x,-dir*depth)
	var distance := Vector2(ball.p.x,ball.p.z).distance_to(to)
	var duration := clampf(distance/(20.6 if shot==DRIVE else 14.6),0.58,1.27)
	if shot==LOB: duration = 1.57
	# Lift low balls over the tape. A flat power shot is riskier close in.
	var fraction := absf(ball.p.z)/(absf(ball.p.z)+depth)
	var deficit := B.NET+B.R+0.10-lerpf(ball.p.y,B.R,fraction)
	if deficit>0:
		var clear := sqrt(2*deficit/(B.G*fraction*(1-fraction)))
		duration = maxf(duration,minf(clear,1.36 if shot!=DRIVE else 0.94))
	_launch(i,to,duration)

func _launch(i: int,target: Vector2,dt: float) -> void:
	hitter = i
	state = LIVE
	age = 0
	hits += 1
	sound = "hit"
	buffered = 0
	swing[i] = 0.26
	side[i] = 1.0 if (feet[i].x-ball.p.x)*half(i)>0 else -1.0
	ball.launch(ball.p,target,dt)
	_assign()

func _assign() -> void:
	# Sample the true trajectory once per strike. Compare both partners'
	# travel times to volleys, a first bounce and returning wall shots.
	var a := 2 if hitter<2 else 0
	var probe := B.new()
	probe.p = ball.p
	probe.v = ball.v
	probe.receiver = ball.receiver
	var best := INF
	var service_receiver := a+(0 if serve_x*half(a)<0 else 1)
	receiver = service_receiver if hits==1 else a
	planned_walls = 0
	contact = INF
	goals[receiver] = feet[receiver]
	for k in range(1,111):
		probe.tick(1.0/30)
		if probe.end!="": break
		var q := probe.p
		if q.z*half(a)<0.32 or q.y<0.43 or q.y>2.05 or (hits==1 and not probe.bounced): continue
		var time := k/30.0
		for i in range(a,a+2):
			if hits==1 and i!=service_receiver: continue
			var pos := _inside(Vector2(q.x-signf(q.x)*0.72,q.z+half(i)*0.65),i)
			var run := feet[i].distance_to(pos)
			var delay := run/(6.95 if i==0 else 5.85)+(0.04 if i==0 else 0.16)
			var cost := 5.0*maxf(0,delay-time)+run*0.104+absf(q.y-1.08)*0.22+time*0.09
			if not probe.bounced:
				cost += -0.32 if roles[i]==NET or absf(feet[i].y)<4 else 0.28
			if probe.walls>0: cost -= 0.27
			if i==0: cost -= 0.065
			if cost<best:
				best = cost
				receiver = i
				goals[i] = pos
				contact = time
				planned_walls = probe.walls
	# A stretched defence costs time. A hard shot, fence or late
	# change of direction is harder to read than a clean rebound.
	reaction = rng.randf_range(0.13,0.27)+minf(hits*0.018,0.30)
	if receiver!=0:
		var rush := maxf(0,ball.v.length()-15.0)*0.025
		var chase := feet[receiver].distance_to(goals[receiver])
		var pressure := maxf(0,chase-2.4)*0.04+rush*0.75+planned_walls*0.025
		var fatigue := maxf(0,hits-4)*0.036
		contact += rng.randf_range(-0.035,pressure+fatigue)
		reaction += rush
	var partner := receiver^1
	var lane := signf(goals[receiver].x)
	if lane==0: lane = signf(feet[receiver].x)
	var cover := clampf(absf(goals[receiver].y)-0.65,2.4,7.3)
	goals[partner] = Vector2(-lane*2.03,half(partner)*cover)
	# Advance behind a deep shot. Keep one defender slightly deeper.
	var left := hitter if feet[hitter].x<feet[hitter^1].x else (hitter^1)
	for j in [hitter,hitter^1]:
		var depth := 3.55 if absf(ball.destination.y)>6.7 else 5.2
		if roles[j]==NET: depth -= 1.28
		if roles[j]==DEFENCE: depth += 1.54
		goals[j] = Vector2((-2.35 if j==left else 2.35)+ball.destination.x*0.17,depth*half(j))

func _point(team: int,reason: String) -> void:
	winner = team
	fault = reason
	score[team] += 1
	state = POINT
	if score[team]>=4:
		games[team] += 1
		state = FINISHED if games[team]>=2 else GAME
	interval = 2.0 if state==GAME else 1.32
	sound = "win" if team==0 else "lose"
	age = 0
	speed.fill(0.0)
