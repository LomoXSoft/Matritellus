extends RefCounted
## Three at the table, double-six set. A tile is encoded as 10*a+b.
var hands := [[],[],[]]
var pool := []
var chain := []
var moves := []
var first := 0
var turn := 0
var passes := 0
var closed := false
var winner := -1
var totals := []

func _init() -> void:
	for a in 7:
		for b in range(a,7):
			pool.append(10*a+b)
	pool.shuffle()
	var value := -1
	for i in 3:
		for j in 7:
			var tile: int = pool.pop_back()
			hands[i].append(tile)
			var v := weight(tile)
			if v>value:
				first = tile
				value = v
				turn = i
		hands[i].sort()
	bots()

func weight(tile: int) -> int:
	return (100 if tile/10==tile%10 else 0)+tile/10+tile%10

func ends(tile: int) -> Array:
	if chain.is_empty():
		return [1] if tile==first else []
	var l: int = chain.front()/10
	var r: int = chain.back()%10
	var sides := []
	if tile/10==l or tile%10==l:
		sides.append(0)
	if (l!=r or sides.is_empty()) and (tile/10==r or tile%10==r):
		sides.append(1)
	return sides

func legal() -> Array:
	return hands[turn].filter(func(t):return not ends(t).is_empty())

func _place(tile: int,side: int) -> void:
	passes = 0
	hands[turn].erase(tile)
	var rev := (tile%10)*10+tile/10
	if side==0:
		chain.push_front(tile if tile%10==chain.front()/10 else rev)
	else:
		chain.append(tile if chain.is_empty() or tile/10==chain.back()%10 else rev)
	moves.append([turn,tile])
	if hands[turn].is_empty():
		winner = turn
		_finish()
	turn = (turn+1)%3

func _draw_or_pass() -> void:
	if not pool.is_empty():
		hands[turn].append(pool.pop_back())
		return
	moves.append([turn,-1])
	passes += 1
	turn = (turn+1)%3
	if passes==3:
		_finish()

func _finish() -> void:
	closed = true
	for hand in hands:
		var points := 0
		for tile in hand:
			points += tile/10+tile%10
		totals.append(points)
	if winner<0:
		var best = totals.min()
		winner = totals.find(best) if totals.count(best)==1 else -1

func play(tile: int,side: int=1) -> bool:
	if closed or turn!=0:
		return false
	if tile==-1 and legal().is_empty():
		_draw_or_pass()
	elif tile in hands[0] and side in ends(tile):
		_place(tile,side)
	else:
		return false
	bots()
	return true

func bots() -> void:
	while not closed and turn!=0:
		var valid := legal()
		if valid.is_empty():
			_draw_or_pass()
			continue
		var highest := -1
		var tile := -1
		for d in valid:
			if weight(d)>highest:
				tile = d
				highest = weight(d)
		_place(tile,ends(tile).pick_random())
