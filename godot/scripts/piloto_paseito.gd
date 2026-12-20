extends RefCounted
## Physical pose first, timing coordinates second. AI and human have
## identical controls and vehicle response.
const Bike = preload("res://scripts/paseito.gd")
const Track = preload("res://scripts/pista_paseito.gd")
const FENCE := 2.22
const CLEARANCE := 0.57
var bike: Bike
var track: Track
var p: Vector2
var h: float
var s := 0.0
var z: float
var speed := 0.0
var slope := 0.0
var steer := 0.0
var slip := 0.0
var next := 0
var lap := 1
var bump := 0.0
var contact_lock := 0.0
var driven := 0.0

func _init(machine: Bike,course: Track,side: float) -> void:
	bike = machine
	track = course
	z = side
	p = track.point(0,z)
	h = track.heading(0)

func forward() -> Vector2:
	return Vector2(sin(h),cos(h))

func drive(dt: float,gas: float,turn: float,hand: bool) -> void:
	bump = maxf(0,bump-dt)
	contact_lock = maxf(0,contact_lock-dt)
	var old := p
	var brake := gas< -0.05 or hand
	var yaw := bike.drive_step(self,dt,p,h,gas,turn,gas>0.05 and not brake,brake)
	# Locking the rear tyres carries momentum along the old heading.
	var skid := hand and speed>2.3 and absf(turn)>0.26
	slip = move_toward(slip,turn*0.52 if skid else 0.0,dt*(3.8 if skid else 2.0))
	h = wrapf(h+dt*(yaw+slip*2.35),-PI,PI)
	p += Vector2(sin(h-slip),cos(h-slip))*speed*dt
	resolve(dt)
	driven = p.distance_to(old)

func resolve(dt: float) -> void:
	var reading := track.locate(p,s)
	s = reading.x
	z = reading.y
	var angle := track.heading(s)
	var yaw := angle_difference(angle,h)
	var limit := FENCE-CLEARANCE-0.44*absf(sin(yaw))
	if absf(z)>limit:
		var side := signf(z)
		var into := -side*sin(yaw)
		if into>0 and speed>0:
			if bump<=0 and into*speed>0.6:
				speed *= 0.66
				bump = 0.42
			speed *= exp(-4.0*into*dt)
			# Deflect a moving wheel off the barrier. A stopped rider can
			# still turn the handlebars all the way round.
			h = rotate_toward(h,angle,dt*minf(2.6,speed))
		z = clampf(z,-limit,limit)
		p = track.point(s,z)
	if s< -1.5:
		s = -1.5
		p = track.point(s,z)
		speed = 0

func contact(other,dt: float) -> bool:
	if p.distance_squared_to(other.p)>4.41:
		return false
	var separation := Vector2.ZERO
	for a in [-0.46,0.46]:
		for b in [-0.46,0.46]:
			var delta: Vector2 = (p+forward()*a)-(other.p+other.forward()*b)
			var depth := 1.04-delta.length()
			if depth>separation.length():
				separation = delta.normalized()*depth
	if separation.is_zero_approx():
		return false
	var impact: bool = contact_lock<=0 and other.contact_lock<=0
	if impact:
		speed *= 0.52 if s<other.s else 0.88
		other.speed *= 0.52 if other.s<s else 0.88
		contact_lock = 0.48
		other.contact_lock = 0.48
	p += separation*0.5
	other.p -= separation*0.5
	resolve(dt)
	other.resolve(dt)
	return impact

## Aim ahead along a smooth line through the gaps. Slow down before
## corners, and pull out to pass a slower rider when there is room.
func pilot(gates: Array[float],offsets: Array[float],opponent,pace: float) -> Vector2:
	var look := clampf(1.4+speed*0.36,1.9,3.35)
	var aim := s+look
	var k := clampi(next,0,gates.size()-1)
	if k<gates.size()-1 and gates[k]<aim:
		k += 1
	var target := _gap(offsets[k])
	var start := gates[k-1] if k>0 else 0.0
	var last := _gap(offsets[k-1]) if k>0 else (0.94 if opponent!=null else -0.94)
	if opponent==null:
		if offsets[k]==0:
			target = -0.94
		if k>0 and offsets[k-1]==0:
			last = -0.94
	target = lerpf(last,target,smoothstep(start,gates[k],aim))
	if opponent!=null and opponent.s>s and opponent.s-s<4.2 and absf(opponent.z-z)<1.15:
		target = -1.21 if opponent.z>0 else 1.21
		if opponent.s-s<2.35:
			pace = minf(2.7,pace)
	var to := track.point(aim,target)-p
	var error := angle_difference(h,atan2(to.x,to.y))
	var max_angle := lerpf(0.65,0.31,speed/bike.top_speed)
	var turn := clampf(atan2(2*bike.wheelbase*sin(error),maxf(0.5,to.length()))/max_angle,-1,1)
	if absf(error)>1.3:
		turn = signf(error)
		pace = 0.55
	elif absf(angle_difference(track.heading(s),track.heading(s+4)))>0.45:
		pace *= 0.84
	var gas := clampf((pace-speed)*1.8+0.46,-1,1)
	return Vector2(gas,turn)

func _gap(offset: float) -> float:
	return -0.89 if offset>0 else 0.89
