extends RefCounted
## Four seats. The tens give a card’s suit and the units its strength in tute and pocha.
var hands := [[],[],[],[]]
var trick := []
var lead := 0
var trump := 0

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
