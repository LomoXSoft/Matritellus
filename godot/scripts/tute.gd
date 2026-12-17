extends RefCounted
## One deal, four seats in order of play. 0 and 2 versus 1 and 3.
## A card's tens give its suit and its units its strength.
const RANK := [2,4,5,6,7,10,11,12,3,1]
const POINTS := [0,0,0,0,0,2,3,4,10,11]
var hands := [[],[],[],[]]
var trick := []
var lead := 0
var trump := 0
var score := [0,0]
var songs := []
var called := []
var round_n := 0
var taker := -1
var taken := 0
var tute := -1
var winner := -1
var closed := false

func _init() -> void:
	var deck := range(40)
	deck.shuffle()
	lead = randi_range(0,3)
	trump = int(deck.back())/10
	for i in 40:
		hands[(lead+i)%4].append(deck[i])
	for h in hands:
		h.sort()
	bots()

func beats(a: int,b: int) -> bool:
	return a>b if a/10==b/10 else a/10==trump

func high() -> int:
	var best := 0
	for i in range(1,trick.size()):
		if beats(trick[i],trick[best]):
			best = i
	return best

func legal(h: Array) -> Array:
	if trick.is_empty():
		return h.duplicate()
	var same := h.filter(func(c):return c/10==trick[0]/10)
	var over: Array = []
	var best: int = trick[high()]
	for c in (h if same.is_empty() else same):
		if beats(c,best):
			over.append(c)
	if not over.is_empty():
		return over
	return h.duplicate() if same.is_empty() else same

func play(c: int) -> bool:
	if closed or trick.size()==4 or (lead+trick.size())%4!=0 or c not in legal(hands[0]):
		return false
	hands[0].erase(c)
	trick.append(c)
	bots()
	return true

func bots() -> void:
	while trick.size()<4:
		var seat := (lead+trick.size())%4
		if seat==0:
			return
		var h: Array = hands[seat]
		var options := legal(h)
		# Save trumps when leading, feed points to a partner who is ahead.
		var ally := not trick.is_empty() and (lead+high())%2==seat%2
		var best := -999
		var chosen := -1
		for c in options:
			var cost: int = POINTS[c%10]*2+c%10+(12 if c/10==trump else 0)
			var value := -cost
			if not trick.is_empty():
				var takes := beats(c,trick[high()])
				if ally and not takes:
					value = 40+POINTS[c%10]
				elif not ally and takes:
					value = 60-cost
			if value>best:
				best = value
				chosen = c
		h.erase(chosen)
		trick.append(chosen)
	_score_trick()

func _score_trick() -> void:
	round_n += 1
	taker = (lead+high())%4
	taken = 10 if round_n==10 else 0
	for c in trick:
		taken += POINTS[c%10]
	score[taker%2] += taken
	songs.clear()
	for i in [taker,(taker+2)%4]:
		var h: Array = hands[i]
		for rank in [6,7]:
			if h.has(rank) and h.has(rank+10) and h.has(rank+20) and h.has(rank+30):
				tute = rank
				winner = taker%2
				closed = true
				return
		# The strongest available marriage is called automatically.
		for offset in 4:
			var suit := (trump+offset)%4
			if suit not in called and h.has(suit*10+6) and h.has(suit*10+7):
				var bonus := 40 if suit==trump else 20
				score[taker%2] += bonus
				called.append(suit)
				songs.append([i,suit,bonus])
				break
	if round_n==10:
		closed = true
		winner = taker%2 if score[0]==score[1] else (0 if score[0]>score[1] else 1)

func collect() -> void:
	if closed or trick.size()!=4:
		return
	lead = taker
	trick.clear()
	taker = -1
	bots()
