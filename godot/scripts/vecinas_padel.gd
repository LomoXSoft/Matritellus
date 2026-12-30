extends RefCounted
## Same faces at the Oasis, out in town and in the Agenda. Order follows NET, DEFENCE.
const Outfit = preload("res://scripts/pintas_viuda.gd")
const Oasis = preload("res://scripts/oasis_deportes.gd")
const IDS := ["nuria","maite"]
const KITS := [
	{"skin":0xba724b,"hair":0x301c16,"hair_style":23,"eyes":1,"lashes":2,"brows":1,
	"shirt":0xffb429,"tennis_trim":0x562b47,"hat":"diadema","hat_color":0xfff0cc,"scale":1.055},
	{"skin":0xf3b282,"hair":0x963c26,"hair_style":22,"eyes":0,"lashes":2,"brows":2,
	"shirt":0x7032a4,"tennis_trim":0x74ffe0,"hat":"cinta","hat_color":0x46dfbf,"scale":0.95}]
const STREET := [
	{"top":1,"shirt":0xffb429,"shirt2":0xfff0cc,"bottom":3,"shoe_type":15,"shoes":0x562b47},
	{"top":2,"shirt":0x7032a4,"shirt2":0x74ffe0,"bottom":1,"shoe_type":15,"shoes":0x332045}]
var neighbours := []
var activity := {}
var scan := 0.0

static func look(i: int, sport: bool) -> Dictionary:
	var face: Dictionary = KITS[i].merged({"gender":1})
	if sport: return Outfit.SPORT.merged(face,true)
	face.erase("tennis_trim")
	return face.merged(STREET[i],true)

func setup(g) -> void:
	for i in 2:
		var n = g._make_npc(IDS[i],look(i,false),"adult_f",g.world.plaza.spot(-6.1,46.6+i*1.8))
		n.still = true
		n.walker = false
		n.away = true
		n.visible = false
		n.line_i = 0
		neighbours.append(n)

func _dress(n,i: int,sport: bool) -> void:
	if sport==n.look.has("tennis_trim"): return
	n.set_look(look(i,true) if sport else n.look_data)
	if sport:
		var paddle := Outfit.racket()
		paddle.rotation.z = -0.65
		n._hr.add_child(paddle)

func tick(t,dt: float) -> void:
	scan -= dt
	if scan>0: return
	var g = t.G
	var p = g.paseos
	scan = p.EVERY
	if g.phase not in ["play","free"] or g.cine_lock: return
	for i in neighbours.size():
		var n = neighbours[i]
		if not p.out(n) or g.eventos.keeper_at(n.id):
			activity.erase(n.id)
			n.lines_key = n.id
			p.horarios.clear(n.id)
			_dress(n,i,false)
		if not p.on or not p.hours() or t._reserved(n): continue
		var cafe: Vector2 = g.world.plaza.spot(-6.1,46.6+i*1.8)
		if not p.out(n) and (not n.away or not p.take(n,cafe,false) or not p.out(n)): continue
		var gate := Oasis.at(63.9+(-2.1 if i==0 else 2.1),-9.85)
		var h = p.horarios
		var kind := "barrio"
		if g.clock>=16.5 and g.clock<20.5:
			kind = "padel"
		elif g.clock>=10 and g.clock<12.5:
			kind = "paseo" if i==0 else "cafe"
		elif g.clock<16.5 and h.return_due(n,gate,16.5):
			kind = "camino"
		if activity.get(n.id)==kind: continue
		activity.erase(n.id)
		n.lines_key = n.id
		_dress(n,i,false)
		if kind=="barrio":
			h.cancel(n)
			if not p.stroll(n,n.p,p.SHOP_R): n.still = false
		else:
			var dest := gate
			if kind=="cafe": dest = cafe
			if kind=="paseo": dest = t._goal(0,"paseo")
			var until := 20.5 if kind=="padel" else (16.5 if kind=="camino" else 12.5)
			var move: int = h.trip(n,"padel_"+kind,dest,until,true)
			if move==h.WAIT: continue
			p.settle(n)
			if move==h.PLACE: p._put(n,dest)
			n.still = true
			n.home = dest
			if kind=="paseo":
				p.stroll(n,dest,70.0)
			else:
				var face: Vector2 = g.world.plaza.spot(-10,51.4)-dest if kind=="cafe" else Oasis.at(63.9,-8.6)-dest
				n.h = atan2(face.x,face.y)
				n.sync()
			_dress(n,i,kind=="padel")
		activity[n.id] = kind
		n.lines_key = n.id+"_"+kind if kind in ["padel","cafe","paseo"] else n.id
