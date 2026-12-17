extends "res://scripts/baza.gd"
## Individual bidding game. Seat zero is the player. A completed trick stays
## on the table until it is collected; the same goes for each hand's tally.
const QUICK := [1,2,3,4,4,3,2,1]
const FULL := [1,2,3,4,5,6,7,8,9,10,10,10,10,9,8,7,6,5,4,3,2,1]
var schedule := []
var stage := "length"
var dealer := 0
var hand_no := 0
var count := 0
var face := -1
var bids := []
var won := []
var score := [0,0,0,0]
var change := []
var taker := -1
var winner := -1
var closed := false

func start(full: bool) -> void:
	if stage!="length":
		return
	schedule = FULL if full else QUICK
	dealer = randi_range(0,3)
	_deal()

func _deal() -> void:
	count = schedule[hand_no]
	lead = (dealer+1)%4
	trick.clear()
	taker = -1
	bids = [-1,-1,-1,-1]
	won = [0,0,0,0]
	change.clear()
	var deck := range(40)
	deck.shuffle()
	hands = [[],[],[],[]]
	for i in count*4:
		hands[(lead+i)%4].append(deck[i])
	# When the deck runs out, the last card dealt to the dealer is public.
	face = deck[mini(39,count*4)]
	trump = face/10
	for h in hands:
		h.sort()
	stage = "bid"
	for i in 4:
		var seat := (lead+i)%4
		if seat==0:
			break
		bids[seat] = _predict(seat)

func forbidden() -> int:
	var missing := count
	for seat in 4:
		if seat!=dealer:
			if bids[seat]<0:
				return -1
			missing -= bids[seat]
	return maxi(-1,missing)

func choices() -> Array:
	if stage!="bid":
		return []
	var options := range(count+1)
	if dealer==0:
		options.erase(forbidden())
	return options

func bid(amount: int) -> bool:
	if amount not in choices():
		return false
	bids[0] = amount
	for seat in range(1,dealer+1):
		bids[seat] = _predict(seat)
	stage = "play"
	_bots()
	return true

func _predict(seat: int) -> int:
	var estimate := 0.0
	for c in hands[seat]:
		var strength: int = c%10
		if c/10==trump:
			estimate += 0.28+0.078*strength
		else:
			estimate += [0.01,0.02,0.03,0.04,0.06,0.09,0.16,0.3,0.53,0.8][strength]
	var value := clampi(roundi(estimate),0,count)
	if seat==dealer and value==forbidden():
		value += 1 if value==0 or (estimate>value and value<count) else -1
	return value

func play(card: int) -> bool:
	if stage!="play" or (lead+trick.size())%4!=0 or card not in legal(hands[0]):
		return false
	hands[0].erase(card)
	trick.append(card)
	_bots()
	return true

func _bots() -> void:
	while trick.size()<4:
		var seat := (lead+trick.size())%4
		if seat==0:
			return
		var card := _pick(seat)
		hands[seat].erase(card)
		trick.append(card)
	taker = (lead+high())%4
	won[taker] += 1
	stage = "review"

func _pick(seat: int) -> int:
	var need: int = bids[seat]-won[seat]
	var best := -100
	var move := -1
	for c in legal(hands[seat]):
		var power: int = c%10+(10 if c/10==trump else 0)
		var value: int
		if trick.is_empty():
			value = power if need>0 else -power
		elif beats(c,trick[high()]):
			# Take cheaply when last, protect a needed trick otherwise.
			value = 40+(-power if trick.size()==3 else power) if need>0 else -40-power
		else:
			# Shed dangerous cards once the bid has been met.
			value = -power if need>0 else power
		if value>best:
			best = value
			move = c
	return move

static func points(predicted: int,actual: int) -> int:
	return 10+actual*5 if predicted==actual else -5*absi(predicted-actual)

func collect() -> void:
	if stage!="review":
		return
	lead = taker
	trick.clear()
	taker = -1
	if not hands[0].is_empty():
		stage = "play"
		_bots()
		return
	for i in 4:
		change.append(points(bids[i],won[i]))
		score[i] += change[i]
	stage = "tally"

func advance() -> void:
	if stage!="tally":
		return
	if hand_no+1==schedule.size():
		var top: int = score.max()
		winner = score.find(top) if score.count(top)==1 else -1
		stage = "done"
		closed = true
		return
	hand_no += 1
	dealer = (dealer+1)%4
	_deal()
