extends RefCounted
## Same card IDs as the tute table. The face-up trump is the last draw.
const Deck = preload("res://scripts/tute.gd")
var seats: int
var hands := []
var stock := []
var trick := []
var score := [0,0]
var lead: int
var trump: int
var taker := -1
var taken := 0
var round_n := 0
var winner := -1
var closed := false
var exchanged := false

func _init(pairs := false) -> void:
	seats = 4 if pairs else 2
	stock = range(40)
	stock.shuffle()
	lead = randi_range(0,seats-1)
	for i in seats:
		hands.append([])
	for j in 3:
		for i in seats:
			hands[i].append(stock.pop_back())
	trump = int(stock.front())/10
	_bots()

func high() -> int:
	var best := 0
	for i in range(1,trick.size()):
		var suit := int(trick[i])/10
		if (suit==int(trick[best])/10 and trick[i]>trick[best]) or (suit==trump and int(trick[best])/10!=trump):
			best = i
	return best

func offer() -> int:
	if closed or stock.is_empty() or taker<0 or exchanged:
		return -1
	var face := int(stock.front())%10
	var card := trump*10+(4 if face>4 else 0)
	return card if face>0 and hands[taker].has(card) else -1

func exchange() -> bool:
	var card := offer()
	if card<0:
		return false
	hands[taker].erase(card)
	hands[taker].append(stock[0])
	stock[0] = card
	exchanged = true
	return true

func play(card: int) -> bool:
	if closed or taker!=-1 or (lead+trick.size())%seats!=0 or card not in hands[0]:
		return false
	hands[0].erase(card)
	trick.append(card)
	_bots()
	return true

func _bots() -> void:
	while trick.size()<seats:
		var seat := (lead+trick.size())%seats
		if seat==0:
			return
		var choice := -1
		var best := -10000
		var partner := not trick.is_empty() and (lead+high())%2==seat%2
		var pot := 0
		for c in trick:
			pot += Deck.POINTS[c%10]
		for c in hands[seat]:
			var worth: int = Deck.POINTS[c%10]
			var cost: int = worth*2+c%10+(18 if c/10==trump else 0)
			var value := -cost
			if not trick.is_empty():
				trick.append(c)
				var beats := high()==trick.size()-1
				trick.pop_back()
				if partner:
					value = 3*worth-(10 if c/10==trump else 0)
				elif beats and (pot>0 or c/10!=trump or stock.is_empty()):
					value = 65-cost+pot
			elif c%10==9 and c/10!=trump and stock.size()>8:
				value = 10
			if value>best:
				best = value
				choice = c
		hands[seat].erase(choice)
		trick.append(choice)
	taker = (lead+high())%seats
	taken = 0
	for c in trick:
		taken += Deck.POINTS[c%10]
	score[taker%2] += taken
	round_n += 1
	if hands[0].is_empty():
		closed = true
		winner = -1 if score[0]==score[1] else (0 if score[0]>score[1] else 1)
	elif taker!=0:
		exchange()

func collect() -> void:
	if closed or taker<0:
		return
	lead = taker
	if not stock.is_empty():
		for i in seats:
			hands[(lead+i)%seats].append(stock.pop_back())
	trick.clear()
	taker = -1
	exchanged = false
	_bots()
