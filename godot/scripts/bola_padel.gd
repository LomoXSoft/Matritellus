extends RefCounted
## Court space in metres. +Z is the near half. The court builder uses
## the same seams, limits and net height as the continuous contact solver.
const X := 5.0
const Z := 10.0
const SERVICE := 6.95
const GLASS := 3.0
const CORNER := 4.0
const BACK := 4.0
const SIDE := 3.0
const NET := 0.91
const R := 0.108
const G := 14.0
const STEP := 1.0/120.0
var p := Vector3.ZERO
var v := Vector3.ZERO
var destination := Vector2.ZERO
var receiver := 1.0
var bounced := false
var walls := 0
var end := ""
var events: Array[String] = []
var rest := 0.0

static func glass_height(z: float) -> float:
	var d := Z-absf(z)
	return GLASS if d<2 else (2.0 if d<CORNER else 0.0)

static func fence_height(z: float) -> float:
	return BACK if absf(z)>Z-2 else SIDE

func launch(origin: Vector3, target: Vector2, duration: float) -> void:
	p = origin
	destination = target
	receiver = -signf(p.z)
	v = (Vector3(target.x,R,target.y)-p)/duration + Vector3.UP*(G*duration*0.5)
	bounced = false
	walls = 0
	end = ""
	rest = 0
	events.clear()

func tick(dt: float) -> void:
	events.clear()
	rest += dt
	while rest+1e-9>=STEP and end=="":
		_step(STEP)
		rest -= STEP

func _step(dt: float) -> void:
	# Solve the earliest impact, then consume the rest of the step. Two
	# walls at a corner may be hit in the very same simulation step.
	while dt>0.0000001 and end=="":
		var hit := ""
		var t := dt
		var floor_time := (v.y+sqrt(v.y*v.y+2*G*maxf(0,p.y-R)))/G
		if floor_time<=t:
			hit = "floor"
			t = floor_time
		if absf(v.x)>0.00001:
			var side := (X-R-signf(v.x)*p.x)/absf(v.x)
			if side<t:
				t = maxf(0,side)
				hit = "side"
		if absf(v.z)>0.00001:
			var back := (Z-R-signf(v.z)*p.z)/absf(v.z)
			if back<t:
				t = maxf(0,back)
				hit = "back"
			if p.z*v.z<0:
				var net := -p.z/v.z
				if net<=t and p.y+v.y*net-G*net*net*0.5<=NET+R:
					t = net
					hit = "net"
		p += v*t-Vector3.UP*(0.5*G*t*t)
		v.y -= G*t
		dt -= t
		match hit:
			"net":
				end = "net"
				events.append("net")
			"floor":
				p.y = R
				events.append("floor")
				if bounced:
					end = "double"
				elif receiver*p.z<=0:
					end = "out"
				else:
					bounced = true
					v *= Vector3(0.82,-0.76,0.82)
			"side","back":
				var lateral := hit=="side"
				var top := fence_height(p.z) if lateral else BACK
				if p.y-R>top:
					end = "escape" if bounced else "out"
					return
				var glass := p.y<=(glass_height(p.z) if lateral else GLASS)
				events.append("glass" if glass else "wire")
				if not bounced:
					end = "out"
					return
				walls += 1
				var axis := Vector3.RIGHT if lateral else Vector3.BACK
				v = v.bounce(axis)
				if glass:
					v *= 0.86
				else:
					# A mesh knot throws the ball off at an angle. Repeatable
					# from the contact position, including in the intercept preview.
					var knot := sin(p.y*41.7+(p.z if lateral else p.x)*23.9)
					var speed := v.length()
					v.y += knot*speed*0.25
					v += (Vector3.BACK if lateral else Vector3.RIGHT)*speed*knot*0.13
					v = v.normalized()*speed*0.61

## Follow the very same rebounds offline to position a receiver. Prefer
## the descending part of the flight after the last wall.
func intercept() -> Vector3:
	var probe = get_script().new()
	probe.p = p
	probe.v = v
	probe.receiver = receiver
	probe.bounced = bounced
	var best := p
	var cost := INF
	for i in 420:
		probe.tick(STEP)
		if probe.end!="": break
		if not probe.bounced: continue
		var q: Vector3 = probe.p
		var c: float = absf(q.y-0.88)+maxf(0,probe.v.y)*0.25-probe.walls*2.0
		if c<cost:
			cost = c
			best = q
	return best
