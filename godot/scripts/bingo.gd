extends RefCounted
## A 90-ball game with 3 tickets. Pause the caller for each number on
## the player's ticket and before a rival can claim a line or full house.
var tickets := []
var bag := []
var drawn := []
var marked := []
var line := -1
var winner := -1
var closed := false
var last := []

func _init() -> void:
	for i in 3:
		tickets.append(ticket())
	bag = range(1,91)
	bag.shuffle()
	advance()

static func ticket() -> Array:
	var columns := range(9)
	columns.shuffle()
	var card := []
	for i in 3:
		var row := columns.slice(i*3,i*3+3)
		var other := columns.filter(func(c):return c not in row)
		other.shuffle()
		row.append_array(other.slice(0,2))
		row.sort()
		card.append(row)
	# Replace column numbers with distinct values, increasing downwards.
	for col in 9:
		var options := range(maxi(1,col*10),91 if col==8 else (col+1)*10)
		options.shuffle()
		var rows := card.filter(func(r):return col in r)
		var values := options.slice(0,rows.size())
		values.sort()
		for j in rows.size():
			rows[j][rows[j].find(col)] = values[j]+100
	for row in card:
		for k in 5:
			row[k] -= 100
	return card

func count_on(i: int) -> int:
	var total := 0
	for row in tickets[i]:
		for n in row:
			if n in (marked if i==0 else drawn):
				total += 1
	return total

func has_row(i: int) -> bool:
	for row in tickets[i]:
		if row.all(func(n):return n in (marked if i==0 else drawn)):
			return true
	return false

func mark(n: int) -> bool:
	if closed or n not in drawn or n in marked or not tickets[0].any(func(r):return n in r):
		return false
	marked.append(n)
	if line<0 and has_row(0):
		line = 0
	if marked.size()==15:
		winner = 0
		closed = true
	return true

func advance() -> void:
	if closed:
		return
	for i in [1,2]:
		if line<0 and has_row(i):
			line = i
		if count_on(i)==15:
			closed = true
			winner = i
			return
	while not bag.is_empty():
		var n: int = bag.pop_back()
		drawn.append(n)
		last.push_front(n)
		if last.size()>5:
			last.pop_back()
		if tickets[0].any(func(r):return n in r):
			return
		for i in [1,2]:
			if (line<0 and has_row(i)) or count_on(i)==15:
				return
