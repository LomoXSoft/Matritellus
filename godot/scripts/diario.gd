extends RefCounted
## Only facts go into the save. The queue belongs to the current play session.
const Copy = preload("res://scripts/diario_textos.gd")
const BRIEFS := ["jamon","recao","javi","trabajos","box","riña","tablero","taxi","carrera","apuestas","maquina","perchos"]
var G
var pending: Array[Dictionary] = []
var front
var _front_id := ""
var clipping
var reading := false
var previous_mouse: int
var held := false

func _init(game) -> void:
	G = game

func issues() -> Array:
	var entries = G.stats.get("hemeroteca", [])
	return entries if entries is Array else []

func has_issue(id: String) -> bool:
	return issues().any(func(old): return old is Dictionary and old.get("id") == id)

func publish(id: String, n := 0) -> void:
	if not Copy.NEWS.has(id) or (id == "aceite" and (n < 1 or n > 6)):
		return
	var history := issues()
	var brief: bool = id in BRIEFS or G.coop
	if not brief and not Copy.failed(id):
		brief = has_issue(id)
	var entry := {"id":id, "day":int(G.day_n)}
	if id == "aceite":
		entry["n"] = n
	if id=="mazo" and G.stats.get("mazo_previa",false):
		entry["previa"] = true
	if id=="nadie": entry["final"]=G.stats.get("nadie_fin","a")
	history.append(entry)
	G.stats["hemeroteca"] = history
	if Copy.failed(id):
		_open(entry, false)
	else:
		pending.append({"issue":entry, "small":brief})

func tick() -> bool:
	if front != null:
		return not reading
	if pending.is_empty() or G.paused or G.menu.visible or G.map_open:
		return false
	# Wait for the brothers' final exchange. Dismissing the paper returns to the table.
	if G.phase not in ["play","free"] and not (G.phase=="sobremesa" and G.sobremesa.screen=="menu" and pending.front().issue.id=="hermanos_noria"):
		return false
	if G.dlg != null or G.phone_call != null or G._ask != null or G.cine_lock or G.hud.fade.modulate.a > 0.1 \
			or (G.inventario != null and G.inventario.open) or (G.cartas != null and G.cartas.writing) \
			or (G.padron != null and G.padron.active) or G._input_lock > 0.0:
		return false
	if is_instance_valid(clipping) and pending.front().small:
		return false
	var job: Dictionary = pending.pop_front()
	if job.small:
		clipping = _view(job.issue, true, false)
		return false
	_open(job.issue, false)
	return true

func _view(issue: Dictionary, small: bool, archive: bool):
	var v = load("res://scripts/portada.gd").new()
	G.add_child(v)
	v.display(Copy.article(issue), small, archive)
	return v

func _open(issue: Dictionary, archive: bool) -> void:
	if front != null:
		return
	_front_id = issue.id
	reading = archive
	previous_mouse = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Touch._cancel_contacts()
	if not archive and not G.coop:
		G._hold_world(true)
		held = true
	front = _view(issue, false, archive)
	front.dismissed.connect(close)

func close() -> void:
	if front == null:
		return
	var retry: bool = not reading and G.phase == "failed"
	# Only the first edition opens full screen. Reprints are clippings.
	var show_archive: bool = not reading and _front_id == "velatorio"
	var show_recortes: bool = not reading and _front_id == "mazo"
	var show_nadie: bool = not reading and _front_id == "nadie"
	var show_asuntos: bool = not reading and _front_id == "asuntos"
	var show_palmos: bool = not reading and _front_id == "palmos"
	drop()
	if retry:
		G._retry()
	elif show_archive:
		G.comunidad.note("%s → %s" % [Loc.t("m_comunidad"), Loc.t("com_diario").capitalize()])
	elif show_nadie:
		G.hud.toast(Loc.t("ns_reward"),6.0)
	elif show_asuntos:
		G.hud.toast(Loc.t("as_premio"),6.0)
	elif show_palmos:
		# The points are already in the save. Show the notice once the page no longer covers it.
		G.hud.toast(Loc.t("palmos_premio"),4.0)
	elif show_recortes:
		G.comunidad.note("%s\n%s" % [Loc.t("mazo_repeat"), Loc.t("mazo_volver")])

func drop() -> void:
	if front == null:
		return
	front.set_process_input(false)
	front.hide()
	front.queue_free()
	front = null
	_front_id = ""
	reading = false
	Input.mouse_mode = previous_mouse
	if held:
		held = false
		G._hold_world(false)

func clear() -> void:
	drop()
	pending.clear()
	if is_instance_valid(clipping):
		clipping.queue_free()
		clipping = null

func in_archive(entry) -> bool:
	return entry is Dictionary and Copy.NEWS.has(entry.get("id","")) \
		and (entry.id != "aceite" or Copy.OIL.has(int(entry.get("n", 0))))

func agenda(items: Array, left: Callable, right: Callable) -> void:
	var history := issues()
	var before := items.size()
	for i in range(history.size() - 1, -1, -1):
		var entry = history[i]
		if not in_archive(entry):
			continue
		var text := "%03d   ·   %s   ·   %s" % [i + 1, Loc.t("day_tag") % int(entry.get("day",0)), Copy.headline(entry)]
		items.append({"issue":entry,"number":i+1,"text":text, "size":18, "left":left, "right":right, "do":_open.bind(entry, true)})
	if items.size() == before:
		items.append(G._plain(Loc.t("di_empty"), 17))
