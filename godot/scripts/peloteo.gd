extends RefCounted
## Quick singles game on the painted court in camponuevo.gd. Metres, +x to
## screen right, +z towards the opponent. Keep time independent of rendering.
const WIDTH := 4.115
const LENGTH := 11.885
const R := 0.105
const GRAVITY := 14.0
const STEP := 1.0/120.0
enum { NORMAL, DRIVE, LOB }
enum { READY, TOSS, LIVE, POINT, GAME, FINISHED }
var state := READY
var age := 0.0
var remaining := 0.0
var score := [0,0]
var games := [0,0]
var winner := -1
var fault := ""
var server := 0
var rival := 0
var feet := [Vector2.ZERO,Vector2.ZERO]
var speed := [0.0,0.0]
var swing := [0.0,0.0]
var side := [1.0,1.0]
var ball := Vector3.ZERO
var velocity := Vector3.ZERO
var target := Vector2.ZERO
var receiver := 1
var bounces := 0
var hits := 0
var sound := ""
var kind := NORMAL
var buffered := 0.0
var aim := Vector2.ZERO
var manual := 0.0
var reaction := 0.0
var fatigue := 0.0
var cpu_kind := NORMAL
var hot := false
var feed := 0.0

func _init(opponent := 0, serving := 0) -> void:
	rival = opponent
	server = serving
	_ready_point()

func _ready_point() -> void:
	state = READY
	age = 0.0
	hits = 0
	fatigue = 0.0
	winner = -1
	fault = ""
	bounces = 0
	hot = false
	buffered = 0.0
	manual = 0.0
	feed = 1.0 if (score[0]+score[1])%2==0 else -1.0
	for i in 2:
		var dir := 1.0 if i==0 else -1.0
		feet[i] = Vector2(dir*feed*1.65,-dir*(12.15 if i==server else 10.1))
		swing[i] = 0.0
		speed[i] = 0.0
		side[i] = 1.0
	var p: Vector2 = feet[server]
	ball = Vector3(p.x+(-0.65 if server==0 else 0.65),1.0,p.y)
	velocity = Vector3.ZERO

func points(i: int) -> String:
	if state in [GAME,FINISHED]: return "–"
	if score[i]<3:
		return str(score[i]*15)
	return "AD" if score[1-i]>=3 and score[i]>score[1-i] else "40"

func press(shot: int, stick: Vector2) -> void:
	if state==READY:
		state = TOSS
		kind = shot
		aim = stick
		age = 0.0
	elif state==LIVE and receiver==0 and swing[0]<=0.0:
		kind = shot
		aim = stick
		buffered = 0.36 if kind!=DRIVE else 0.27
		swing[0] = 0.54

func tick(dt: float, stick: Vector2) -> void:
	remaining += dt
	while remaining>=STEP:
		remaining -= STEP
		_step(stick)

func _step(stick: Vector2) -> void:
	age += STEP
	for i in 2:
		swing[i] = maxf(0,swing[i]-STEP)
	if state in [POINT,GAME]:
		if age>(2.65 if state==GAME else 1.65):
			if state==GAME:
				server = 1-server
				score = [0,0]
			_ready_point()
		return
	if state==TOSS:
		var t := minf(1,age/0.58)
		ball.y = 1.0+1.38*t+2.6*t*(1.0-t)
		if t>=1:
			_strike(server,kind if server==0 else NORMAL)
		return
	if state!=LIVE:
		return
	_move(stick)
	var prev := ball
	ball += velocity*STEP
	ball.y -= GRAVITY*STEP*STEP*0.5
	velocity.y -= GRAVITY*STEP
	# Judge the tape and the lines at contact, not up to 20 cm past them.
	if (prev.z<0)!=(ball.z<0):
		var crossing := prev.lerp(ball,prev.z/(prev.z-ball.z))
		if absf(crossing.x)<6.4 and crossing.y-R<=1.0:
			ball = crossing
			_point(receiver,"net")
			return
	if ball.y<=R and velocity.y<0.0:
		var fraction := clampf((prev.y-R)/(prev.y-ball.y),0.0,1.0)
		ball = prev.lerp(ball,fraction)
		if bounces>0:
			_point(1-receiver,"double")
			return
		if absf(ball.x)>WIDTH+R or absf(ball.z)>LENGTH+R or ball.z*(1 if receiver==1 else -1)<0.0:
			_point(receiver,"out")
			return
		bounces = 1
		ball.y = R
		var rest := (1.0-fraction)*STEP
		velocity.y += GRAVITY*rest
		velocity *= Vector3(0.73,-0.72,0.73)
		ball += velocity*rest
		ball.y -= GRAVITY*rest*rest*0.5
		velocity.y -= GRAVITY*rest
		sound = "bounce"
	if absf(ball.z)>15.8 or absf(ball.x)>8.0:
		_point(1-receiver if bounces>0 else receiver,"double" if bounces>0 else "out")
		return
	reaction -= STEP
	buffered = maxf(0.0,buffered-STEP)
	if receiver==0:
		if buffered>0 and reachable():
			_strike(0,kind)
	elif reaction<=0 and reachable() and _ahead(1)<0.8:
		_strike(1,cpu_kind)

func _ahead(i: int) -> float:
	return (ball.z-feet[i].y)*(1.0 if i==0 else -1.0)

func reachable(extra := 0.0) -> bool:
	if state!=LIVE or (hits==1 and bounces==0) or (ball.z<0.0)!=(receiver==0):
		return false
	var dz := _ahead(receiver)
	var reach := 1.66 if receiver==0 else (1.32 if rival==0 else 1.57)
	return dz>=-0.72 and dz<=1.86+extra and absf(ball.x-feet[receiver].x)<=reach+extra and ball.y<2.1 and ball.y>0.22

func _move(stick: Vector2) -> void:
	manual = maxf(0.0,manual-STEP)
	if stick.length_squared()>0.02:
		manual = 0.24
	for i in 2:
		var p: Vector2 = feet[i]
		var dest := p
		var dir := 1.0 if i==0 else -1.0
		var run := 6.7 if i==0 else (4.65 if rival==0 else 5.4)
		if i==0 and manual>0.0:
			dest = p+stick*run*STEP
		elif receiver==i and reaction<=0:
			# Chase the first bounce. A lob over a player at the net needs a
			# longer recovery than a flat return to the baseline.
			var depth := clampf(absf(target.y)+3.6,7.6,13.2)
			var dx := velocity.x/velocity.z*(-dir*depth-target.y)
			dest = Vector2(target.x+dx+dir*0.55,-dir*depth)
		elif receiver!=i:
			dest = Vector2(0,-dir*(10.3 if i==0 or rival==1 else 8.6))
			run *= 0.63
		if i==1:
			run *= maxf(0.54,1.0-fatigue)
		var next := p.move_toward(dest,run*STEP).clamp(Vector2(-6.3,-13.6 if i==0 else 1.3),Vector2(6.3,-1.3 if i==0 else 13.6))
		speed[i] = next.distance_to(p)/STEP
		if i==1:
			fatigue += next.distance_to(p)*(0.010 if rival==0 else 0.007)
		feet[i] = next

func _strike(i: int, style: int) -> void:
	var serve := state==TOSS
	var dir := 1.0 if i==0 else -1.0
	var zone := _ahead(i)
	var timing := clampf((zone-0.69)/1.2,-1.0,1.0)
	hot = not serve and i==0 and absf(timing)<0.39
	side[i] = 1.0 if (feet[i].x-ball.x)*dir>=0 else -1.0
	swing[i] = 0.29
	buffered = 0.0
	var x := 0.0
	var depth := 0.0
	if serve:
		x = -feed*dir*(2.15-clampf(aim.x*feed,-1,1)*1.32 if i==0 else 2.15)
		depth = 5.75
	elif i==0:
		# Early and late swings pull the ball to opposite sides.
		x = aim.x*3.48 + timing*side[i]*(1.55 if style==DRIVE else 0.93)
		depth = (10.4 if style==LOB else 8.3)+aim.y*1.5
		if style==DRIVE:
			depth += 0.85+absf(timing)*1.55
	else:
		var corner := -1.0 if feet[0].x>0 else 1.0
		x = corner*randf_range(1.7,3.55) if randf()<0.62 else randf_range(-2.6,2.6)
		depth = randf_range(6.3,9.7)
		var stretch := absf(ball.x-feet[i].x)
		var error := maxf(stretch-0.8,0.0)+fatigue
		x += randf_range(-1,1)*error*2.35
		depth += randf_range(-1,1)*error*2.0
		if absf(feet[0].y)<5.0:
			style = LOB
			depth = 10.7
	target = Vector2(x,depth*dir)
	var delta := target-Vector2(ball.x,ball.z)
	var pace := 16.3 if style==NORMAL else (22.0 if style==DRIVE else 11.0)
	if hot:
		pace *= 1.09
	var duration := clampf(delta.length()/pace,0.58,1.78)
	if style==LOB:
		duration = maxf(duration,1.54)
	velocity = Vector3(delta.x/duration,(R-ball.y)/duration+GRAVITY*duration*0.5,delta.y/duration)
	receiver = 1-i
	bounces = 0
	hits += 1
	state = LIVE
	age = 0.0
	reaction = 0.08 if receiver==0 else (0.25 if rival==0 else 0.14)
	if receiver==1:
		reaction += minf(fatigue,0.48)
	cpu_kind = DRIVE if rival==0 and randf()<0.46 else NORMAL
	sound = "smash" if hot or style==DRIVE else "hit"

func _point(who: int, why: String) -> void:
	winner = who
	fault = why
	score[who] += 1
	state = POINT
	if score[who]>=4 and score[who]-score[1-who]>=2:
		games[who] += 1
		state = FINISHED if games[who]==2 else GAME
	sound = "win" if who==0 else "lose"
	age = 0.0
	speed = [0.0,0.0]
