extends RefCounted
## Planar look-ahead. A cut resets the filter instead of warming the wrong end of town.
const HORIZON := 2.4
const MAX_LEAD := 96.0
const MAX_SPEED := 65.0
var _eye := Vector3.ZERO
var _velocity := Vector3.ZERO
var _time := -1
var cuts := 0

func reset() -> void:
	_time = -1
	_velocity = Vector3.ZERO

func sample(eye: Vector3, now_us: int) -> Vector3:
	var d := Vector3(eye.x - _eye.x, 0.0, eye.z - _eye.z)
	var dt := (now_us - _time) * 0.000001
	var first := _time < 0
	_time = now_us
	_eye = eye
	if first or dt <= 0.0 or dt > 0.4 or d.length() > maxf(3.0, dt * MAX_SPEED):
		if not first:
			cuts += 1
		_velocity = Vector3.ZERO
		return Vector3.ZERO
	var v := (d / dt).limit_length(MAX_SPEED)
	if v.dot(_velocity) < 0.0:
		_velocity = Vector3.ZERO
	_velocity = _velocity.lerp(v, 1.0 - exp(-dt * 6.0))
	return (_velocity * HORIZON).limit_length(MAX_LEAD) if _velocity.length_squared() > 4.0 else Vector3.ZERO
