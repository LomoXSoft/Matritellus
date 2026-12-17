extends RefCounted
## Indices in a row of the Spanish deck, from ace through king.
const ORDER := [9,0,8,1,2,3,4,5,6,7]
var hands := [[],[],[],[]]
var rows := [[],[],[],[]]
var moves := []
var turn := 0
var winner := -1
var closed := false
var played := 0

func _init() -> void:
	var deck := range(40)
	deck.shuffle()
	for i in 40:
		hands[i%4].append(deck[i])
		if deck[i]==2:
			turn = i%4
	hands[0].sort_custom(func(a,b):return a/10<b/10 if a/10!=b/10 else ORDER.find(a%10)<ORDER.find(b%10))
	_bots()

func legal() -> Array:
	var valid := []
	if closed:
		return valid
	for c in hands[turn]:
		var row: Array = rows[c/10]
		var pos := ORDER.find(c%10)
		if played==0:
			if c==2:
				valid.append(c)
		elif pos==4 or row.has(pos-1) or row.has(pos+1):
			valid.append(c)
	return valid

func play(card: int) -> bool:
	if closed or turn!=0:
		return false
	var valid := legal()
	if (card==-1 and not valid.is_empty()) or (card!=-1 and card not in valid):
		return false
	moves.clear()
	_put(card)
	_bots()
	return true

func _put(card: int) -> void:
	moves.append([turn,card])
	if card!=-1:
		hands[turn].erase(card)
		rows[card/10].append(ORDER.find(card%10))
		played += 1
		if hands[turn].is_empty():
			winner = turn
			closed = true
			return
	turn = (turn+1)%4

func _bots() -> void:
	while not closed and turn!=0:
		var choice := -1
		var best := -100
		for c in legal():
			# Prefer a play that unblocks our own end cards.
			var pos := ORDER.find(c%10)
			var value := absi(pos-4)
			for other in hands[turn]:
				if other/10==c/10:
					var gap := ORDER.find(other%10)-pos
					if gap!=0 and (pos-4)*gap>=0:
						value += 8-absi(gap)
			if value>best:
				choice = c
				best = value
		_put(choice)
