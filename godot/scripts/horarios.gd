extends RefCounted
## A clock window is a chance to visit, not an instruction to abandon a walk
## every time the ambient destination is drawn. Times here are seconds of
## unpaused play, derived from the town clock (including midnight).
enum { WAIT, HERE, PLACE }
const VISIT := 30.0
const MAX_UNSEEN := 30.0
const ARRIVAL := 2.5
var G
var trips := {}      # id -> destination, mode, ETA. No node references in saves.
var _rests := {}
var _returns := {}
var _jump_until := -1.0

func reset() -> void:
	trips.clear()
	_rests.clear()
	_returns.clear()
	_jump_until = G.time + 3.5 # loading, sleeping or skipping time, settle out of sight

func seconds() -> float:
	return (G.day_n + G.clock / 24.0) * G.day_seconds

func left(end_hour: float) -> float:
	var delta: float = end_hour - G.clock
	if delta < 0:
		delta += 24.0
	return maxf(0.0, delta * G.day_seconds / 24.0)

func clear(id: String) -> void:
	trips.erase(id)
	_rests.erase(id)
	_returns.erase(id)

func destination(n, key: String, find: Callable) -> Vector2:
	var t: Dictionary = trips.get(n.id, {})
	return t.to if t.get("key") == key else find.call(key)

func walking(n) -> bool:
	return trips.get(n.id, {}).get("mode") == "walk"

func _watched(n) -> bool:
	if G.time <= _jump_until and G.fumar != null and G.fumar.active:
		return G.sees(n.p)
	return n.p.distance_squared_to(G.player.p) < G.rondas.WALK_NEAR ** 2 or G.sees(n.p)

func _duration(start: Vector2, points: Array, speed: float) -> float:
	var length := 0.0
	for p: Vector2 in points:
		length += start.distance_to(p)
		start = p
	return length / maxf(0.1, speed)

## Reserve time for the return as well as the outward leg. Recompute only
## after moving a block. The post takes precedence over lunch and coffee.
func fits(start: Vector2, to: Vector2, speed: float, end: float) -> bool:
	return _duration(start, G.paseos.route(start, to), speed) * 1.1 + VISIT <= left(end)

func closest(points: Array, anchor: Vector2) -> Vector2:
	var chosen: Vector2 = points.front()
	for p: Vector2 in points:
		if p.distance_squared_to(anchor) < chosen.distance_squared_to(anchor):
			chosen = p
	return chosen

func return_due(n, post: Vector2, closes: float, travel_speed := -1.0) -> bool:
	# A local stroll can be slower than the walk back to a shift.
	if travel_speed <= 0.0:
		travel_speed = n.wspeed
	var available := left(closes)
	var deadline := seconds() + available
	var last: Dictionary = _returns.get(n.id, {})
	# Having made it back early is not a reason to head out again.
	if last.get("post") == post and absf(last.get("reserved", -1.0) - deadline) < 0.1:
		return true
	if n.p.distance_to(post) <= ARRIVAL and n.beat.is_empty():
		return available < VISIT
	if not _watched(n):
		return available <= MAX_UNSEEN + 3.0
	# Before committing to another block on a stroll, include the walk
	# to the next junction and the route home from that end of the block.
	var strolling: bool = not n.beat.is_empty() and not n.wpts.is_empty()
	var corner: Vector2 = n.wpts.back() if strolling else Vector2.INF
	# Even a few metres can put the stop on another street. Never reuse
	# an en-route estimate once the neighbour has reached a destination.
	var stop: Vector2 = n.home if n.still else Vector2.INF
	if last.is_empty() or post != last.post or last.get("corner") != corner or last.get("stop") != stop or n.p.distance_to(last.origin) > 25.0:
		var duration := _duration(n.p, G.paseos.route(n.p, post), travel_speed)
		if strolling:
			var ahead := _duration(n.p, n.wpts.slice(n.wi), n.wspeed)
			duration = maxf(duration, ahead + _duration(corner, G.paseos.route(corner, post), travel_speed))
		if n.still and n.p.distance_to(stop) > 0.6:
			# Short moves between trees do not use street waypoints.
			var ahead: float = n.p.distance_to(stop) / 1.6
			duration = maxf(duration, ahead + _duration(stop, G.paseos.route(stop, post), travel_speed))
		last = {"origin": n.p, "post": post, "corner":corner, "stop":stop, "duration":duration}
		_returns[n.id] = last
	if available > last.duration * 1.1 + (36.0 if strolling else 6.0):
		return false
	last.reserved = deadline
	return true

func _stop(n) -> void:
	if walking(n) and n.walker and n.beat.is_empty():
		G.paseos.settle(n)
		n.still = true
		n.home = n.p
	trips.erase(n.id)

func cancel(n) -> void:
	_stop(n)
	_rests.erase(n.id)

func _finish(n, key: String, result: int) -> int:
	trips.erase(n.id)
	_rests[n.id] = {"key":key, "until":seconds() + VISIT}
	return result

## WAIT also covers an optional outing too long for its window. Keep doing
## the current activity and reconsider only when the player leaves or the
## window changes. Never use a street path to a separate indoor set.
func trip(n, key: String, to: Vector2, end_hour: float, priority := false, back := Vector2.INF, via: Array = [], interior := false, back_hour := -1.0) -> int:
	var now := seconds()
	var t: Dictionary = trips.get(n.id, {})
	if not t.is_empty() and (t.key != key or t.to != to or t.priority != priority):
		_stop(n)
		t = {}
	var rest: Dictionary = _rests.get(n.id, {})
	if not priority and not rest.is_empty() and rest.key != key and now < rest.until:
		return WAIT
	var distance: float = n.p.distance_to(to)
	if distance <= ARRIVAL:
		return _finish(n, key, HERE)
	var seen: bool = G.sees(n.p) if interior else _watched(n)
	var visible_to: bool = G.sees(to) if interior else G.watching_spawn(to)
	var remaining := left(end_hour)
	var return_budget := left(back_hour) if back_hour >= 0.0 else remaining
	if not seen and not visible_to:
		if priority or G.time <= _jump_until:
			return _finish(n, key, PLACE)
		var delay := minf(MAX_UNSEEN, distance / maxf(n.wspeed, 0.1))
		if t.is_empty() or t.mode == "skip":
			if delay + VISIT > remaining:
				return WAIT
			t = {"key":key, "to":to, "priority":priority, "mode":"travel", "start":now}
			trips[n.id] = t
		if now - t.start >= delay and remaining >= VISIT:
			return _finish(n, key, PLACE)
		return WAIT
	if interior:
		return WAIT
	# The source is outside the simulated area, but the destination is
	# visible. Enter along the last unseen stretch instead of walking in
	# place beyond the render distance.
	if not seen and visible_to and distance > G.rondas.WALK_NEAR:
		if t.is_empty() or t.mode == "skip":
			trips[n.id] = {"key":key, "to":to, "priority":priority, "mode":"travel", "start":now}
			return WAIT
		if now - t.start < MAX_UNSEEN and not priority:
			return WAIT
		if now < t.get("retry", 0.0):
			return WAIT
		t.retry = now + 3.0
		var approach: Array = G.paseos.route(n.p, to, via)
		for i in range(approach.size()-1, -1, -1):
			var q: Vector2 = approach[i]
			if q.distance_to(G.player.p) < 12.0 or G.sees(q):
				continue
			if q.distance_to(G.player.p) > G.rondas.WALK_NEAR:
				return WAIT
			if not priority and not _fits_trip(q, approach.slice(i+1), to, back, n.wspeed, remaining, return_budget):
				return WAIT
			G.paseos.untether(n)
			G.paseos._put(n, q)
			n.still = false
			G.paseos.follow_route(n, to, approach.slice(i+1))
			t.mode = "walk"
			return WAIT
		return WAIT
	if t.get("mode") == "walk" and n.walker and not n.wpts.is_empty() and n.wpts.back() == to:
		return WAIT
	if not priority and (remaining < VISIT or (t.get("mode") == "skip" and now < t.until)):
		return WAIT
	var pts: Array = G.paseos.route(n.p, to, via)
	if not priority and not _fits_trip(n.p, pts, to, back, n.wspeed, remaining, return_budget):
		trips[n.id] = {"key":key, "to":to, "priority":false, "mode":"skip", "start":now, "until":now + remaining}
		return WAIT
	G.paseos.untether(n)
	n.still = false
	G.paseos.follow_route(n, to, pts)
	trips[n.id] = {"key":key, "to":to, "priority":priority, "mode":"walk", "start":now}
	return WAIT

func _fits_trip(start: Vector2, pts: Array, to: Vector2, back: Vector2, speed: float, remaining: float, return_budget: float) -> bool:
	var outward := _duration(start, pts, speed) * 1.1 + VISIT
	if outward > remaining:
		return false
	return not back.is_finite() or outward + _duration(to, G.paseos.route(to, back), speed) * 1.1 + 6.0 <= return_budget
