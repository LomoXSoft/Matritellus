extends RefCounted
## Court coordinates: the net is z=0. The near side plays towards -Z.
## A flight ends at hand height. An unplayed ball continues down to the sand.
const CENTER := Vector2(53.85,34.7)
const START := [Vector2(-1.85,5),Vector2(2.15,4),Vector2(-2,-4.7),Vector2(2,-4.7)]
const TARGET := 5
const REACH := 1.65
const HEIGHT := 1.55
const GRAVITY := 10.8
var score := [0,0]
var pos := START.duplicate()
var swing := [0.0,0.0,0.0,0.0]
var speed := [0.0,0.0,0.0,0.0]
var ball := Vector3.ZERO
var landing := Vector2.ZERO
var receiver := -1
var flight := 0.0
var remaining := 0.0
var pause := 0.0
var last_point := -1
var rally := 0
var serves := 0
var _source := Vector3.ZERO
var _aim := 0.0

func _init() -> void:
	_reset()

func _reset() -> void:
	pos = START.duplicate()
	receiver = -1
	rally = 0
	remaining = 0
	flight = 0
	_aim = 0
	ball = Vector3(pos[0].x-0.42,1.05,pos[0].y-0.46)

func won() -> bool:
	return score.max()>=TARGET

func can_hit() -> bool:
	if pause>0:
		return false
	return receiver==-1 or (receiver==0 and remaining<=0.3 and remaining>=-0.11 and pos[0].distance_to(landing)<=REACH)

func _send(who: int,to: int,where: Vector2,seconds: float) -> void:
	swing[who] = 0.36
	_source = ball
	_source.y = HEIGHT
	ball = _source
	receiver = to
	landing = where
	flight = seconds
	remaining = seconds
	rally += 1

func action() -> bool:
	if not can_hit():
		return false
	if receiver==-1:
		serves += 1
		var side := 2 if serves%2 else 3
		_send(0,side,START[side],1.68)
	else:
		# A well-timed shot travels faster. Steering chooses the corner.
		var sharp := absf(remaining)<0.135
		var right: bool = _aim>0 if absf(_aim)>0.1 else pos[0].x<0
		var x := (3.61 if sharp else 2.8)*(1 if right else -1)
		_send(0,3 if right else 2,Vector2(x,-7.45 if sharp else -5.7),1.18 if sharp else 1.58)
	return true

func _receive() -> void:
	if receiver==1:
		_send(1,0,Vector2(-1.85,2.52),1.37)
	else:
		# Alternate direct returns with rallies that need a set from your partner.
		var together := (serves+rally)%2==0
		var target := Vector2(2.8,5.55) if together else Vector2(randf_range(-3.25,0.25),randf_range(3.0,7.35))
		_send(receiver,1 if together else 0,target,1.68)

func _point(team: int) -> void:
	last_point = team
	score[team] += 1
	pause = 1.35
	ball.y = 0.22

func step(dt: float,move: Vector2) -> void:
	for i in 4:
		swing[i] = maxf(0,swing[i]-dt)
		speed[i] = 0.0
	if pause>0:
		pause = maxf(0,pause-dt)
		if pause==0 and not won():
			_reset()
		return
	if receiver==-1 or won():
		return
	var before: Vector2 = pos[0]
	pos[0] = (before+move*dt*5.65).clamp(Vector2(-3.8,0.84),Vector2(3.8,8.0))
	speed[0] = pos[0].distance_to(before)/maxf(0.001,dt)
	if absf(move.x)>0.1:
		_aim = move.x
	elif receiver!=0:
		_aim = 0
	for i in range(1,4):
		var goal: Vector2 = START[i]
		var pace := 3.8 if i==1 else 2.58
		if receiver==i:
			goal = landing if flight-remaining>0.38 else pos[i]
		elif i==1 and pos[0].distance_to(goal)<1.4:
			goal.y += 1.55
		before = pos[i]
		pos[i] = before.move_toward(goal,pace*dt)
		speed[i] = pos[i].distance_to(before)/maxf(0.001,dt)
	remaining -= dt
	var t := flight-remaining
	var flat := Vector2(_source.x,_source.z).lerp(landing,t/flight)
	ball = Vector3(flat.x,HEIGHT+0.5*GRAVITY*t*remaining,flat.y)
	if receiver!=0 and remaining<=0 and remaining+dt>0.0 and pos[receiver].distance_to(landing)<=0.86:
		_receive()
	elif ball.y<=0.22:
		_point(0 if receiver>=2 else 1)
