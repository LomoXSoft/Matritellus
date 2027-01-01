extends RefCounted
## Each letter has an independent draw pile. The front card and its three
## indices stay put until the whole broadcast is over, including on «Paso».
## Slots store keys and indices only, so changing language never changes a deal.
const LETTERS := ["a","b","c","d","e","f","g","h","i","j","l","m","n","nn","o","p","q","r","s","t","u","v","y","z"]
# Strings survive JSON round trips without turning integer indices into floats.
const ORDERS := ["123","132","213","231","312","321"]
const EDITIONS := ["","_2","_3"]

static func keys(letter: String) -> Array:
	var result := []
	for suffix in EDITIONS: result.append("ro_q_"+letter+suffix)
	return result

static func _valid(pile,available: Array) -> bool:
	if not pile is Dictionary or not pile.get("stack") is Array or pile.get("order") not in ORDERS: return false
	if pile.stack.is_empty(): return false
	for key in pile.stack:
		if key not in available or pile.stack.count(key)!=1: return false
	return true

static func prepare(stats: Dictionary,story: bool) -> void:
	var piles = stats.get("ro_fichas")
	if not piles is Dictionary: piles = {}
	for letter in LETTERS:
		var available := keys(letter)
		var pile = piles.get(letter)
		if _valid(pile,available) and (not story or pile.stack[0]==available[0]): continue
		# Old saves after the story have already played the original 24.
		var stack := available.slice(1)
		stack.shuffle()
		if story: stack.push_front(available[0])
		piles[letter] = {"stack":stack,"order":ORDERS.pick_random()}
	stats.ro_fichas = piles

static func advance(stats: Dictionary) -> void:
	for letter in LETTERS:
		var pile: Dictionary = stats.ro_fichas[letter]
		var last: String = pile.stack.pop_front()
		if pile.stack.is_empty():
			var stack := keys(letter)
			stack.shuffle()
			# Avoid repeating yesterday's card at the boundary between two piles.
			if stack[0]==last:
				var pos := randi_range(1,stack.size()-1)
				stack[0] = stack[pos]
				stack[pos] = last
			pile.stack = stack
		pile.order = ORDERS.pick_random()

static func starts(word: String,letter: String) -> bool:
	return word.lstrip("¡¿« ").to_upper().begins_with("Ñ" if letter=="nn" else letter.to_upper())
