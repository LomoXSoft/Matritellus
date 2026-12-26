extends RefCounted
## Squares of the map, kept in blocks of 32 by 32: a bit each (it is there or it is not) or a byte (a number up to 255,
## 0 where there is none). For lists of hundreds of thousands of them (map_data.gd `floors` and `ups`, from
## data/aceras_suelos.json), too many for a Dictionary with an entry each (Optimización, 25 Dec 2026).
## tools/suelos_bits.py reads and writes the same form.

const LADO := 32
const MEDIO := 1 << 20               # added before the shift, which does not take a number under nought

var bits := true
var _donde := {}                     # Vector2i(block) -> where its squares begin in _datos
var _datos := PackedByteArray()
var _n := 0

func _init(solo_bits := true) -> void:
	bits = solo_bits

func _por_bloque() -> int:
	return LADO * LADO / 8 if bits else LADO * LADO

static func _bloque(c: Vector2i) -> Vector2i:
	return Vector2i(((c.x + MEDIO) >> 5) - (MEDIO >> 5), ((c.y + MEDIO) >> 5) - (MEDIO >> 5))

func at(c: Vector2i) -> int:
	var a = _donde.get(Vector2i(((c.x + MEDIO) >> 5) - 32768, ((c.y + MEDIO) >> 5) - 32768))
	if a == null:
		return 0
	var k: int = (c.y & 31) * LADO + (c.x & 31)
	if bits:
		return (_datos[a + (k >> 3)] >> (k & 7)) & 1
	return _datos[a + k]

func has(c: Vector2i) -> bool:
	return at(c) != 0

func size() -> int:
	return _n

func is_empty() -> bool:
	return _n == 0

## every one of them (slow: the self-test)
func lista() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for b: Vector2i in _donde:
		for y in LADO:
			for x in LADO:
				var c := b * LADO + Vector2i(x, y)
				if at(c) != 0:
					out.append(c)
	return out

## out of a Dictionary: Vector2i -> whatever (bits) or -> 1 to 255
static func de(valores: Dictionary, solo_bits := true):
	var out = load("res://scripts/cuadros.gd").new(solo_bits)
	var bloques := {}
	for c: Vector2i in valores:
		bloques[_bloque(c)] = true
	var orden: Array = bloques.keys()
	orden.sort()
	var largo: int = out._por_bloque()
	var donde := {}
	for i in orden.size():
		donde[orden[i]] = i * largo
	var datos := PackedByteArray()       # (filled in here, and handed over whole)
	datos.resize(orden.size() * largo)
	for c: Vector2i in valores:
		var a: int = donde[_bloque(c)]
		var k: int = (c.y & 31) * LADO + (c.x & 31)
		if solo_bits:
			datos[a + (k >> 3)] = datos[a + (k >> 3)] | (1 << (k & 7))
		else:
			datos[a + k] = clampi(int(valores[c]), 1, 255)
	out._donde = donde
	out._datos = datos
	out._n = valores.size()
	return out

## to and from the file: {n, blocks: [x, y, ...], data: what their squares hold, deflated, in base64}
func escribe() -> Dictionary:
	var orden: Array = []
	for b: Vector2i in _donde:           # (in the order their squares are kept in)
		orden.append(b.x)
		orden.append(b.y)
	return {"n": _n, "blocks": orden, "data": Marshalls.raw_to_base64(_datos.compress(FileAccess.COMPRESSION_DEFLATE)) if _n > 0 else ""}

func lee(d: Dictionary) -> bool:
	var bloques: Array = d.get("blocks", [])
	var largo := _por_bloque()
	_donde = {}
	for i in bloques.size() / 2:
		_donde[Vector2i(int(bloques[i * 2]), int(bloques[i * 2 + 1]))] = i * largo
	_n = int(d.get("n", 0))
	_datos = PackedByteArray()
	if _n > 0:
		_datos = Marshalls.base64_to_raw(String(d.get("data", ""))).decompress(_donde.size() * largo, FileAccess.COMPRESSION_DEFLATE)
	if _datos.size() == _donde.size() * largo:
		return true
	_donde = {}
	_datos = PackedByteArray()
	_n = 0
	return false
