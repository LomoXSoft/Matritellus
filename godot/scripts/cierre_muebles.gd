extends RefCounted
## «¿Y mis muebles?» (guion/fable/cierre.md §8, part B of the close): the things of the Eufrasia's house come back.
## From the day after the close, one piece each morning stands by your door with a paper on it, in the order they were
## owned up to in the square. You go up to it, read the note -- a line of whoever had it, in their own voice -- and
## take it in: it goes to the trastero (muebles.gd gift) and from there it is placed with «Decorar la casa». The next
## one does not come until this one is in, and never while you are looking at the door.
##
## Owned by cierre.gd, which is what game.gd talks to. In the save: stats.fin_muebles (how many are in),
## stats.fin_mueble_fuera (the one at the door, "" if none), stats.fin_mueble_dia (the day the last one came, or the
## close's), stats.fin_mueble_leida (its note has been read).

const Product = preload("res://scripts/mueble.gd")
const Parts = preload("res://scripts/parts.gd")
## [piece, who had it]: lampara_eufrasia ... (catalogo_muebles.gd); the notes are fin_nota_<piece>
const PIECES := [["lampara","anselmo"],["sillon","felipe"],["reloj","alcalde"],["comoda","maruja"],["tele","eusebio"],["espejo","josefa"]]
const REACH := 1.9                 # metres from it to read or to take it in
const AWAY := 45.0                 # a new one is not put out with you nearer the door than this, unless you are indoors

var G
var piece: Node3D                  # the one standing at the door
var shown := ""                    # which it is
var was_in := false                # you were indoors, in your house, the frame before

func _init(game) -> void:
	G = game

## a new game, a game loaded, the title
func reset() -> void:
	_away()
	was_in = false

func available() -> bool:
	return G.cierre!=null and G.cierre.done() and not G.chavisca and not G.coop

func count() -> int:
	return int(G.stats.get("fin_muebles",0))

func done() -> bool:
	return count()>=PIECES.size()

## the piece at the door, "" if none
func out() -> String:
	return String(G.stats.get("fin_mueble_fuera","")) if available() else ""

func _sku(id: String) -> String:
	return id+"_eufrasia"

func _who(id: String) -> String:
	for p in PIECES:
		if p[0]==id: return p[1]
	return ""

## by your door, against your own front, on the side the Paca does not stand on
func _place() -> Vector2:
	var c = G.cierre
	var at: Vector2 = c._door()-c._along()*1.25
	var room: float = MapData.room_at(at)
	return at-c._out()*maxf(0.0,room-0.42)

func _away() -> void:
	if piece!=null and is_instance_valid(piece):
		piece.queue_free()
	piece = null
	shown = ""

func _stand(id: String) -> void:
	_away()
	if G.world==null: return
	piece = Product.new()
	G.world.add_child(piece)
	piece.build(_sku(id),false)
	var at := _place()
	var o: Vector2 = G.cierre._out()
	piece.position = MapData.at(at,0.0)
	piece.rotation.y = atan2(o.x,o.y)+PI            # (its front, which is -Z in mueble.gd, to the street; its back to your wall)
	var paper := MeshInstance3D.new()             # the note: a sheet of paper left on it
	var sheet := BoxMesh.new()
	sheet.size = Vector3(0.16,0.004,0.22)
	paper.mesh = sheet
	paper.material_override = Parts.mat(0xf4efdd)
	paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var top := 0.0
	var front := 0.0
	for ch in piece.get_children():
		if ch is MeshInstance3D and ch.mesh!=null:
			var box: AABB = ch.transform*ch.mesh.get_aabb()
			top = maxf(top,box.end.y)
			front = minf(front,box.position.z)
	if top>1.05:                                   # (a tall or a hung thing: the paper stuck to its front, at hand's height)
		paper.position = Vector3(0.0,0.72,front-0.004)
		paper.rotation.x = PI*0.5
	else:
		paper.position = Vector3(0.0,top+0.003,maxf(-0.05,front+0.14))
		paper.rotation.y = 0.3
	piece.add_child(paper)
	shown = id

# ---------------- each frame ----------------
func tick(_dt: float) -> void:
	if not available() or MapData.town!="":
		if piece!=null: _away()
		return
	if not G.stats.has("fin_mueble_dia"):          # (a close older than this: the first one comes tomorrow)
		G.stats["fin_mueble_dia"] = int(G.day_n)
	var home: bool = G.indoors and G.casa!=null and G.inside_of==G.casa
	var door: Vector2 = G.cierre._door()
	if G.phase in ["play","free"] and (home or G.player.p.distance_to(door)>AWAY):
		_due()
	var id := out()
	if id!=shown:
		if id=="": _away()
		else: _stand(id)
	if was_in and not G.indoors and id!="" and G.phase in ["play","free"] and not G.cine_lock:
		G.hud.toast(Loc.t("fin_mueble_aviso"),4.0)   # («Te han dejao algo en la puerta»)
	was_in = home

## a new day with nothing at the door and pieces still to come: the next one is out
func _due() -> void:
	if out()!="" or done() or int(G.day_n)<=int(G.stats.get("fin_mueble_dia",G.day_n)):
		return
	G.stats["fin_mueble_fuera"] = PIECES[count()][0]
	G.stats["fin_mueble_dia"] = int(G.day_n)
	G.stats["fin_mueble_leida"] = false

## game.gd _wake_up, before it saves (through cierre.gd woke): a night slept in your own house
func woke() -> void:
	if available() and MapData.town=="" and G.indoors and G.casa!=null and G.inside_of==G.casa:
		_due()

# ---------------- reading the note and taking it in (game.gd: the prompt and the action) ----------------
func here() -> String:
	if shown=="" or piece==null or not is_instance_valid(piece) or G.indoors or G.in_car!=null or G.dlg!=null or G.cine_lock \
			or G.phase not in ["play","free"] or G.side!=null:
		return ""
	if G.player.p.distance_to(Vector2(piece.position.x,piece.position.z))>REACH:
		return ""
	return "meter" if G.stats.get("fin_mueble_leida",false) else "nota"

func prompt() -> String:
	return Loc.t("fin_mueble_meter" if here()=="meter" else "fin_mueble_leer")

func interact() -> void:
	match here():
		"nota":
			var n = G.named.get(_who(shown))
			var text = Loc.t("fin_nota_"+shown)
			if n!=null and is_instance_valid(n):
				G.say(n.shown_name(),text,n.voice,_read)      # (their line, in their voice, under their name)
				if G.dlg!=null: G.dlg["from"] = null          # (written: nobody is standing there to point the bubble at)
			else:
				G.say("",text,"adult_m",_read)
		"meter":
			_take()

func _read() -> void:
	G.stats["fin_mueble_leida"] = true

func _take() -> void:
	var id := shown
	if not G.muebles.gift(_sku(id)):
		return                                   # (the house's things are not loaded: it stays at the door)
	G.stats["fin_muebles"] = count()+1
	G.stats["fin_mueble_fuera"] = ""
	G.stats["fin_mueble_leida"] = false
	_away()
	G._save(G.save_si)
	Sfx.jingle([523,659,784],0.1)
	G.hud.toast(Loc.t("mob_home_edit"),5.0)       # (the game's own: where the things of the trastero are placed)
