extends RefCounted
## The missions' register (godot/data/misiones.json; the user, 2 Dec 2026: «Antes de seguir creando misiones y
## enmarañándolas más... Empieza por eso», a single register): every mission, errand, job and game, who gives it, what
## it needs before it, when it is open, under way and done. The Agenda's mission pages read it (game.gd _agenda_page);
## tools/misiones.py checks it against the scripts and draws guion/misiones_registro.html. How each one is played
## stays in its own script: this only says where it stands, through the stats and the scripts' own done()/active()...
##
## Conditions (as the file's _campos says): "stat:key" (kept, and not false), "step:id", "negocio:x", "juego:id", "lado:id", "fase:x",
## "fn:member.method"; "!" in front denies, a space is and, " | " is or. An empty condition is true.

const Missions = preload("res://scripts/missions.gd")
const PATH := "res://data/misiones.json"
static var _all: Array = []
static var _by: Dictionary = {}

var G

func _init(game) -> void:
	G = game

## every entry, in the file's order
static func todas() -> Array:
	if _all.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_all = d.get("misiones", [])
			for m in _all:
				_by[String(m["id"])] = m
	return _all

static func una(id: String) -> Dictionary:
	todas()
	return _by.get(id, {})

static func de_tipo(tipo: String) -> Array:
	return todas().filter(func(m): return String(m["tipo"]) == tipo)

## the game members marcas.gd asks who has something for you (their givers()), in the register's "marca" order
static func marcadores() -> Array:
	var ms: Array = todas().filter(func(m): return m.has("script") and m.has("marca"))
	ms.sort_custom(func(a, b): return int(a["marca"]) < int(b["marca"]))
	return ms.map(func(m): return String(m["script"]))

## a value as a yes or no: "", false, 0, null and empty arrays are no
static func _truthy(v) -> bool:
	if v == null:
		return false
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	if v is String or v is StringName:
		return String(v) != ""
	if v is Array or v is Dictionary:
		return not v.is_empty()
	return true

## one term of a condition
func _term(t: String) -> bool:
	if t.begins_with("!"):
		return not _term(t.substr(1))
	var kind := t.get_slice(":", 0)
	var arg := t.substr(kind.length() + 1)
	match kind:
		"stat":                                  # (there, and not a plain false: many keep the day it happened, day 0 too)
			return G.stats.has(arg) and not (G.stats[arg] is bool and not G.stats[arg]) and G.stats[arg] != null
		"step":
			var i: int = Missions.index_of(arg)
			return i >= 0 and (G.phase == "free" or G.si > i)
		"negocio":
			return G.negocio(arg)
		"juego":
			return int(G.unlocked.get(arg, 0)) > 0
		"lado":
			return G.side != null and String(G.side.get("id", "")) == arg
		"fase":
			return String(G.phase) == arg
		"fn":
			var o = G.get(arg.get_slice(".", 0))
			var f := arg.get_slice(".", 1)
			return o != null and o.has_method(f) and _truthy(o.call(f))
	push_error("registro: condición desconocida '%s'" % t)
	return false

## a whole condition: terms joined by spaces (and), alternatives by " | " (or)
func ok(cond: String) -> bool:
	if cond.strip_edges() == "":
		return true
	for alt in cond.split(" | "):
		var all := true
		for t in alt.strip_edges().split(" ", false):
			if not _term(t):
				all = false
				break
		if all:
			return true
	return false

func hecha(m: Dictionary) -> bool:
	if m.has("cadena"):
		var mm = _chain(String(m["cadena"]))
		return mm != null and G.si > int(mm["last"])
	return m.has("hecha") and ok(String(m["hecha"]))

func _requirements(m: Dictionary) -> Array:
	# A player who had already received Maruja's call keeps that chapter.
	if m.get("id")=="trapos" and G.stats.has("trapos") and not G.stats.get("uc_done",false):
		return ["careta"]
	return m.get("necesita", [])

## the needs all done
func a_punto(m: Dictionary) -> bool:
	for id in _requirements(m):
		var n := una(String(id))
		if n.is_empty() or not hecha(n):
			return false
	return true

## (the story) done, and everything before it too: the story goes one after the other, so a stat left over -- the
## self-test's, an old save's -- does not make Koke's run done while the bridge is still to come
func _hecha_en_orden(m: Dictionary, checked: Dictionary = {}) -> bool:
	if checked.has(m.id):
		return checked[m.id]
	if not hecha(m):
		return false
	for id in _requirements(m):
		var n := una(String(id))
		if n.is_empty() or not _hecha_en_orden(n, checked):
			return false
	return true

## The whole story, including chapters after the bridge and those still
## shown as ???. Check only completion, without opening any mission.
func progreso_historia() -> float:
	var story := de_tipo("historia")
	# Older saves past the workshop keep their previous story percentage.
	if G.stats.has("trapos") and not G.stats.get("uc_done",false):
		story = story.filter(func(m): return m.id!="universidad")
	# Reuse prerequisites within this count only, never across saves or talks.
	var checked := {}
	var done := 0
	for m in story:
		checked[m.id] = _hecha_en_orden(m, checked)
		if checked[m.id]:
			done += 1
	return float(done) / maxi(1, story.size())

## "hecha", "ahora" (under way), "abierta" (yours to start), or "" (not come to you yet)
func estado(m: Dictionary) -> String:
	if G.chavisca and not bool(m.get("golismeo", true)):      # (not in the Modo Golismeo: the story, Koke's taxi, the races, the dog muck)
		return ""
	var done: bool = _hecha_en_orden(m) if String(m.get("tipo", "")) == "historia" else hecha(m)
	if done:
		return "hecha"
	if m.has("cadena"):
		var mm = _chain(String(m["cadena"]))
		return "ahora" if mm != null and G.phase == "play" and G.si >= int(mm["first"]) else ""
	if not a_punto(m) or not ok(String(m.get("abierta", ""))):
		return ""
	if m.has("ahora") and ok(String(m["ahora"])):
		return "ahora"
	return "abierta"

static func _chain(card: String):
	for mm in Missions.main_missions():
		if String(mm["title"]) == card:
			return mm
	return null

## the Agenda's line for an entry not in the chain: [title, what it says], or [] if it does not show
func linea(m: Dictionary) -> Array:
	var title: String = Loc.t(String(m["titulo"]))
	if m.has("ve") and not ok(String(m["ve"])):
		return []
	if m.has("detalle"):                      # (shown when the script has something to say, and it is open if that is said)
		if not m.has("ve") and m.has("abierta") and not ok(String(m["abierta"])):
			return []
		return _detalle(m)
	if not m.has("ve") and estado(m) == "":
		return []
	var st := estado(m)
	if st == "hecha":
		return [title, Loc.t("log_done")]
	if st == "ahora" or not m.has("txt"):
		return [title, Loc.t("log_now")]
	return [title, Loc.t(String(m["txt"]))]

## the lines the scripts word for themselves: [title, text], [] for none
func _detalle(m: Dictionary) -> Array:
	var title: String = Loc.t(String(m["titulo"]))
	match String(m["detalle"]):
		"pili_diaria":
			return [title, G.pili.daily.note()] if not G.chavisca else []
		"recress":
			var r = G.recress
			var txt: String = Loc.t("log_done") if r.done() else (Loc.t("log_now") if r.active() else (Loc.t("log_rec_money") if r.stage() == "dinero" else Loc.t("log_rec_open")))
			return [title, txt]
		"jamon":
			return [title, Loc.t("log_now") if ok("lado:ham") else Loc.t("log_ham") % int(G.stats.get("ham_done", 0))]
		"trabajos":
			var t = G.trabajos
			if t == null:
				return []
			return [title, Loc.t("log_now") if t.active() else Loc.t("log_trabajos_cash") % t._eur(t.earned())]
		"casa":
			var line: Array = G.fondo_casa.agenda() if G.fondo_casa != null else []
			return [] if line.is_empty() else [String(line[0]), String(line[1])]
		"pintadas":
			if not G.pintadas.unlocked():
				return []
			var mine: int = G.props.tags.filter(func(t): return int(t["owner"]) == int(G.look_sel[11])).size()
			return [title, Loc.t("log_done") if G.pintadas.done() else Loc.t("log_chiki_walls") % [mine, G.props.tags.size()]]
		"azafran":
			var hid: Array = G.hidden_saffron()
			if G.saffron <= 0 and hid[1] <= 0:
				return []
			var txt: String = Loc.t("log_saffron") % int(G.stats.get("azafran_cogido", G.saffron))
			if hid[1] > 0:
				txt += "  ·  " + Loc.t("log_saffron_hidden") % [hid[0], hid[1]]
			return [title, txt]
		"estacion":
			var P = G.plataforma
			if P == null:
				return []
			match P.stage():
				"", "wait":
					return []
				"done":
					return [title, Loc.t("log_done")]
				"meet":
					return [title, Loc.t("log_est_meet")]
				"pc":
					return [title, Loc.t("log_est_pc") % [mini(int(G.pc), int(P.cost())), int(P.cost())]]
			return [title, Loc.t("log_now")]
		"juani":
			var J = G.get("juani")
			if J == null:
				return []
			match J.stage():
				"":
					return []
				"done":
					return [title, Loc.t("log_done")]
				"meet":
					return [title, Loc.t("log_ju_meet")]
				"noche":
					if J.hunting():
						return [title, Loc.t("log_now")]
					return [title, Loc.t("log_ju_noche")]
			return [title, Loc.t("log_now")]
		"ultima":
			return [title,G.ultima.objective()]
		"sencillo": return [title,G.sencillo.objective()]
		"nadie": return [title,G.nadie.objective()]
		"asuntos":
			return [title,G.asuntos.objective()]
		"palmos":
			return [title,G.palmos.objective()]
		"hipoteca":
			return [title,G.hipoteca.objective()]
		"expo":
			return [title,G.pintadas.expo.objective()]
		"pisto":
			return [title,G.gachitas.objective()] if G.gachitas!=null else []
		"rey_bomba","toalla_heredia":
			if G.verano==null or not G.verano.available():
				return []
			return [title,G.verano.objective(String(m.id))]
		"petanca":
			return [title,G.petanca.objective()]
		"hermanos_noria":
			return [title,G.sobremesa.objective()]
		"bego":
			return [title,G.sintrom.photo_objective()] if G.sintrom!=null and G.sintrom.done() else []
		"cierre":
			return [title,G.cierre.objective()] if G.cierre!=null and G.cierre.active() else []
		"descansemos":
			return [title,G.descansemos.objective()] if G.descansemos!=null and G.descansemos.available() else []
		"rosco":
			return [title,G.rosco.objective()] if G.rosco!=null and G.rosco.available() else []
		"coartadas":
			return [title,G.coartadas.objective()] if G.coartadas!=null and G.coartadas.available() else []
		"autos":
			return [title,G.autos.objective()] if G.autos!=null and G.autos.available() else []
		"olivas":
			return [title,G.olivas.objective()] if G.olivas!=null and G.olivas.available() else []
		"archivo":
			return [title,G.archivo.objective()] if G.archivo!=null and G.archivo.available() else []
		"sintrom":
			return [title,G.sintrom.objective()] if G.sintrom!=null and G.sintrom.available() else []
		"mazo":
			if G.mazo==null or not G.mazo.available():
				return []
			return [title,G.mazo.objective()]
		"universidad":
			return [title,G.universidad.objective()] if G.universidad!=null and G.universidad.offered() else []
		"trapos":
			var st: String = G.trapos.stage()
			if st in ["","wait"]:
				return []
			return [title, Loc.t("log_done" if st=="done" else "obj_trapos_"+st)]
		"careta":
			var C = G.get("careta")
			if C == null:
				return []
			match C.stage():
				"", "wait":
					return []
				"done":
					return [title, Loc.t("log_done")]
				"pick":
					return [title, Loc.t("obj_careta_pick")]
			var key := String(C.obj())
			return [title, Loc.t(key) if key != "" else Loc.t("log_now")]
	push_error("registro: detalle desconocido '%s'" % m["detalle"])
	return []

## every "fn:" a condition names, as [entry id, member, method] (the self-test checks each exists)
static func funciones() -> Array:
	var out: Array = []
	for m in todas():
		for k in ["abierta", "hecha", "ahora", "ve"]:
			for alt in String(m.get(k, "")).split(" | "):
				for t in alt.strip_edges().split(" ", false):
					t = t.trim_prefix("!")
					if t.begins_with("fn:"):
						var a := t.substr(3)
						out.append([String(m["id"]), a.get_slice(".", 0), a.get_slice(".", 1)])
	return out
