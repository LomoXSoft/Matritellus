extends RefCounted
## Court space in metres. +Z points down the lane, +X to the thrower's right.
const STEP := 1.0/180.0
const R := 0.065
const JACK := 0.042
const DRAG := 2.45
const START := Vector3(0,0.78,0)
const TIMES := [0.42,0.84,1.32,0.64]
const GRIP := [0.90,0.70,0.31,0.92]
var balls := []
var score := [0,0]
var left := [3,3]
var seats := [0,0]
var lead := 0
var team := 0
var pairs := false
var target := 5
var number := 0
var points := 0
var first := -1
var ended := false
var complete := false
var timer := 0.0
var car := false
var strike := false
var hit := false
var _spot := Vector3.ZERO

func _init(to := 5,doubles := false) -> void:
	target = to
	pairs = doubles
	deal()

func _piece(p: Vector3,v: Vector3,side: int) -> Dictionary:
	return {"p":p,"v":v,"team":side,"r":JACK if side<0 else R,"live":true,"air":false,"style":0}

func deal() -> void:
	number += 1
	left = [6,6] if pairs else [3,3]
	seats = [0,0]
	team = lead
	ended = false
	points = 0
	first = -1
	balls = [_piece(Vector3(randf_range(-0.58,0.58),JACK,randf_range(6.2,9.9)),Vector3.ZERO,-1)]

func actor() -> int:
	return team+2*(seats[team]%2) if pairs else team

func distance_to_jack(b: Dictionary) -> float:
	var delta: Vector3 = b.p-balls[0].p
	return Vector2(delta.x,delta.z).length()

func closest(side: int) -> Dictionary:
	var best := {}
	for b in balls:
		if b.live and b.team==side and (best.is_empty() or distance_to_jack(b)<distance_to_jack(best)):
			best = b
	return best

func holds() -> int:
	var a := closest(0)
	var b := closest(1)
	if a.is_empty():
		return -1 if b.is_empty() else 1
	if b.is_empty():
		return 0
	var diff := distance_to_jack(a)-distance_to_jack(b)
	return -1 if absf(diff)<0.0005 else (0 if diff<0 else 1)

## Solve d = speed * flight + (speed * grip)^2 / (2 * drag).
## The direct shot instead aims to land on the obstacle itself.
static func speed(style: int,dist: float) -> float:
	var t: float = TIMES[style]
	if style==3:
		return dist/t
	var k: float = pow(GRIP[style],2)/(2*DRAG)
	return (sqrt(t*t+4*k*dist)-t)/(2*k)

static func velocity(style: int,angle: float,dist: float) -> Vector3:
	var t: float = TIMES[style]
	var v := speed(style,dist)
	return Vector3(sin(angle)*v,4.905*t+(R-START.y)/t,cos(angle)*v)

func launch(style: int,angle: float,dist: float) -> void:
	var b := _piece(START,velocity(style,angle,dist),team)
	b.air = true
	b.style = style
	balls.append(b)
	left[team] -= 1
	seats[team] += 1
	timer = 0
	hit = false
	car = false
	strike = false

func bot(skill: float) -> Array:
	var aim: Vector3 = balls[0].p
	var style := randi_range(0,2)
	var rival := closest(1-team)
	if not rival.is_empty() and holds()!=team and distance_to_jack(rival)<0.41 and randf()<skill:
		style = 3
		aim = rival.p
	var spread := lerpf(0.52,0.09,skill)
	if style==3:
		spread *= 0.45
	return [style,atan2(aim.x,aim.z)+randfn(0,spread*0.52)/maxf(aim.z,1.0),maxf(0.6,Vector2(aim.x,aim.z).length()+randfn(0,spread))]

func step(dt: float) -> bool:
	timer += dt
	for b in balls:
		if not b.live or b.v==Vector3.ZERO:
			continue
		if b.air:
			b.p += b.v*dt-Vector3.UP*(4.905*dt*dt)
			b.v.y -= 9.81*dt
			if b.p.y<=b.r:
				b.air = false
				b.p.y = b.r
				b.v.y = 0
				b.v *= GRIP[b.style]
		else:
			var next: Vector3 = b.v.move_toward(Vector3.ZERO,dt*DRAG)
			b.p += (next+b.v)*(dt*0.5)
			b.v = next
		if absf(b.p.x)>2.0 or b.p.z>13.5 or b.p.z< -1.5:
			b.live = false
			b.v = Vector3.ZERO
	for i in balls.size():
		var a: Dictionary = balls[i]
		if not a.live:
			continue
		for j in range(i+1,balls.size()):
			var b: Dictionary = balls[j]
			if b.live and a.p.distance_squared_to(b.p)<pow(a.r+b.r,2):
				_collide(a,b)
	for b in balls:
		if b.live and b.v!=Vector3.ZERO and timer<10.0:
			return false
	_settle()
	return true

func _collide(a: Dictionary,b: Dictionary) -> void:
	var delta: Vector3 = b.p-a.p
	delta.y = 0
	var normal := delta.normalized() if delta.length()>0.0001 else Vector3.FORWARD
	var overlap: float = (a.r+b.r-delta.length())*0.5
	a.p -= normal*overlap
	b.p += normal*overlap
	var incoming: float = (a.v-b.v).dot(normal)
	if incoming<=0:
		return
	hit = true
	if b==balls.back() and a.team==1-team and not strike:
		_spot = a.p
		strike = true
	var ma := 0.28 if a.team<0 else 1.0
	var mb := 0.28 if b.team<0 else 1.0
	var impulse := normal*incoming*1.83/(ma+mb)
	a.v -= impulse*mb
	b.v += impulse*ma

func _settle() -> void:
	var shot: Dictionary = balls.back()
	car = strike and shot.live and shot.p.distance_to(_spot)<0.22
	if not balls[0].live:
		# Dead jack. An unopposed team scores its remaining boules.
		if (left[0]==0)!=(left[1]==0):
			first = 0 if left[0]>0 else 1
			points = left[first]
		_finish()
		return
	var holder := holds()
	if left[0]+left[1]>0:
		team = 1-holder if holder!=-1 else 1-team
		if left[team]==0:
			team = 1-team
		return
	first = holder
	if first>=0:
		var rival := closest(1-first)
		for b in balls:
			if b.live and b.team==first and (rival.is_empty() or distance_to_jack(b)<distance_to_jack(rival)):
				points += 1
	_finish()

func _finish() -> void:
	ended = true
	if first>=0:
		score[first] += points
		lead = first
		complete = score[first]>=target
