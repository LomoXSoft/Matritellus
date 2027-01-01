extends RefCounted
## Paper and annotations for the full map only. All positions, routes, portraits
## and tracking decisions come from the same sources as the corner map.
const MenuScript = preload("res://scripts/menu.gd")
const INK := MenuScript.INK
const BLUE := MenuScript.ANIL
const RED := MenuScript.ALMAGRE
const IVORY := Color("fffcef")
const RULE := Color("d7cdb6")
const SIDEBAR := 326.0
const EDGE := 44.0
const LEGENDS := ["plan_mill","plan_silo","plan_church","plan_square"]
const FACE_OFFSETS := [Vector2.ZERO,Vector2.UP,Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,
	Vector2(1,-1),Vector2(-1,-1),Vector2(1,1),Vector2(-1,1),
	Vector2(2,0),Vector2(-2,0),Vector2(0,-2),Vector2(0,2),
	Vector2(2,1),Vector2(-2,1),Vector2(2,-1),Vector2(-2,-1),
	Vector2(1,2),Vector2(-1,2),Vector2(1,-2),Vector2(-1,-2),
	Vector2(2,2),Vector2(-2,2),Vector2(2,-2),Vector2(-2,-2)]
const OFFSETS := [Vector2(0,-44),Vector2(-56,0),Vector2(56,0),Vector2(0,51),Vector2(-65,-50),Vector2(65,-50),Vector2(-65,50),Vector2(65,50),Vector2(-94,0),Vector2(94,0)]

var art: Texture2D = load("res://assets/plano/dibujos.png")
var pen := MenuScript.paint_font()
var plain := ThemeDB.fallback_font
var landmarks: Dictionary
var ctrl := {}
var compass := Rect2()
var key := Rect2()

func _init() -> void:
	landmarks = landmark_points()

static func landmark_points() -> Dictionary:
	if MapData.town == "":
		return {0:MapData.poi("Molino"),1:Vector2(517.5,313.3),2:MapData.poi("Divino Salvador"),3:MapData.poi("Plaza del Ayuntamiento")}
	if MapData.town == "camunas":
		return {0:MapData.poi("Molino de la Unión"),2:MapData.poi("Nuestra Señora de la Asunción")}
	return {}

static func field(size: Vector2) -> Rect2:
	return Rect2(EDGE + SIDEBAR,50,size.x - SIDEBAR - 2*EDGE,size.y - 94)

func control_at(p: Vector2) -> String:
	for name in ctrl:
		if ctrl[name].has_point(p):
			return name
	if compass.has_point(p) or key.has_point(p):
		return "paper"
	return ""

func _text(m: Control, font: Font, value: String, rect: Rect2, px: int, ink: Color, align := HORIZONTAL_ALIGNMENT_CENTER, floor_px := 13) -> void:
	if Loc.lang == "ja" and Loc.cjk != null:
		font = Loc.cjk
	var w := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	while w > rect.size.x and px > floor_px:
		px -= 1
		w = font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if w > rect.size.x:
		var low := 0
		var high := value.length()
		while low + 1 < high:
			var mid := (low + high) / 2
			if font.get_string_size(value.left(mid)+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > rect.size.x:
				high = mid
			else:
				low = mid
		value = value.left(low) + "…"
	var baseline := rect.position.y + (rect.size.y-font.get_height(px))*0.5 + font.get_ascent(px)
	m.draw_string(font, Vector2(rect.position.x,baseline).round(),value,align,rect.size.x,px,ink)

func _note(m: Control, value: String, box: Rect2) -> void:
	var font := Loc.cjk as Font if Loc.lang == "ja" and Loc.cjk != null else pen
	for px in range(22,13,-1):
		var dim := font.get_multiline_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,box.size.x,px)
		if dim.y <= box.size.y or px == 14:
			m.draw_multiline_string(font,box.position + Vector2(0,font.get_ascent(px)),value,HORIZONTAL_ALIGNMENT_LEFT,box.size.x,px,3,INK)
			return

func _panel(m: Control, rect: Rect2, fill: Color, radius: int, edge := Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	if edge.a > 0:
		style.border_color = edge
		style.set_border_width_all(1)
	m.draw_style_box(style,rect)

func _button(m: Control, id: String, label: String, rect: Rect2, primary := false) -> void:
	ctrl[id] = rect
	_panel(m,Rect2(rect.position+Vector2(0,2),rect.size),Color("c9b797"),6)
	_panel(m,rect,IVORY,6,RULE)
	_text(m,pen if id in ["center","remove"] else plain,label,rect.grow(-4),24 if rect.size.x<60 else 20,RED if primary else BLUE)

func _tabs(m, r: Rect2) -> void:
	var hint := 0.0 if Touch.on else 36.0
	var left := r.position.x + 12.0
	# Reserve the widest toolbar even when there is no pin, so the tabs never move.
	var tab_width := minf(160,(r.size.x - 2*hint - (410.0 if Touch.on else 24.0))/3.0)
	if hint > 0:
		_text(m,plain,Controls.pad_label("lt") if Controls.pad else "Z",Rect2(left,12,hint,36),16,BLUE)
		_text(m,plain,Controls.pad_label("rt") if Controls.pad else "X",Rect2(left+hint+3*tab_width,12,hint,36),16,BLUE)
	for i in range(3):
		var active: bool = i == m.view
		var height := 42.0 if active else 39.0
		var tab := Rect2(left+hint+i*tab_width,r.position.y-height,tab_width-6,height)
		m._tab_rects.append(tab)
		var style := StyleBoxFlat.new()
		style.bg_color = BLUE if active else Color("efe6cf")
		style.corner_radius_top_left = 7
		style.corner_radius_top_right = 7
		m.draw_style_box(style,tab)
		_text(m,pen,Loc.t("map_view_%d" % i),tab.grow(-3),22,IVORY if active else INK)

func _tools_rect(m, r: Rect2) -> Rect2:
	var width := 386.0 if m.tracked_id == "pin" and not m.marking else 207.0
	if Touch.on:
		return Rect2(r.end.x-width,2,width,46)
	return Rect2(r.end-Vector2(width+18,63),Vector2(width,46))

func face_at(m, r: Rect2, site: Vector2, player: Vector2, radius: float, chosen := false) -> Vector2:
	if not r.has_point(site):
		return Vector2.INF
	var safe := r.grow(-radius-6)
	var anchor := site.clamp(safe.position,safe.end)
	var tools := _tools_rect(m,r).grow(radius+6)
	if tools.has_point(anchor):
		anchor.y = tools.position.y-1
	var at := Vector2.INF
	var step := radius*2.0+12.0
	# Keep the point on the street even if a portrait has to move aside.
	for delta in FACE_OFFSETS:
		var candidate: Vector2 = anchor + delta*step
		if not safe.has_point(candidate) or tools.has_point(candidate):
			continue
		if _space(m,Rect2(candidate-Vector2.ONE*(radius+5),Vector2.ONE*(radius+5)*2),player):
			at = candidate
			break
	if at == Vector2.INF:
		return Vector2.INF
	if at.distance_to(site) > radius:
		m.draw_line(site,at,BLUE if chosen else Color("735c40"),1.6,true)
		m.draw_circle(site,3.0,BLUE if chosen else Color("735c40"))
	return at

func _space(m, box: Rect2, player: Vector2) -> bool:
	if Touch.on and Touch.overlaps_button(Rect2(m.global_position+box.position,box.size)):
		return false
	if box.grow(14).has_point(player):
		return false
	for hit in m._giver_hits:
		if box.grow(hit[1]-1).has_point(hit[0]) or (hit.size() > 3 and box.intersects(hit[3])):
			return false
	return true

func face_label(m, field_rect: Rect2, at: Vector2, player: Vector2, radius: float, person: Array, picked: bool) -> Rect2:
	if not picked and m.zoom < 2.0:
		return Rect2()
	var name_text := String(person[4])
	var font := pen if picked else plain
	var px := 18 if picked else 13
	var w := minf(170.0,font.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+14)
	var h := 26.0 if picked else 21.0
	var x := clampf(at.x-w/2,field_rect.position.x+3,field_rect.end.x-w-3)
	for y in [at.y+radius+6,at.y-radius-h-(17 if person[3] else 6)]:
		var label := Rect2(x,y,w,h)
		if not field_rect.grow(-2).encloses(label) or _tools_rect(m,field_rect).intersects(label):
			continue
		if not _space(m,label,player):
			continue
		_panel(m,label,IVORY,5)
		_text(m,font,name_text,label.grow(-2),px,BLUE if picked else INK)
		return label
	return Rect2()

func frame(m: Control, at: Vector2, radius: float, chosen: bool) -> void:
	m.draw_circle(at,radius+4,IVORY if chosen else Color("b69f7a"),true,-1,true)
	m.draw_circle(at,radius+3,BLUE if chosen else IVORY,true,-1,true)

func portrait(m: Control, image: Texture2D, at: Vector2, radius: float) -> void:
	# Clip the top-centred portrait even when the source has opaque square corners.
	var size := image.get_size()
	var side := minf(size.x,size.y)
	# Square photos from Marcas already have a black rim for the corner map.
	var crop := side-10.0 if size == Vector2(64,64) else side
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 32:
		var ray := Vector2.from_angle(i*TAU/32)
		points.append(at + ray*radius)
		uv.append((Vector2(size.x,side)+ray*crop)*0.5/size)
	m.draw_colored_polygon(points,Color.WHITE,uv,image)

func _row_icon(m, row: Dictionary, at: Vector2, radius: float, chosen: bool) -> void:
	var id := String(row.id)
	var image: Texture2D = row.get("photo")
	if id.begins_with("giver:"):
		for g in m.givers:
			if g.size() > 2 and "giver:"+String(g[2]) == id:
				image = g[1]
				break
	elif id.begins_with("npc:") or id.begins_with("mg:"):
		for p in m.people:
			if String(p[2]) == id.trim_prefix("npc:") and (p.size() <= 5 or not p[5]):
				image = p[1]
				break
	m.draw_circle(at,radius+(2.6 if chosen else 1.6),BLUE if chosen else RULE,true,-1,true)
	m.draw_circle(at,radius,IVORY,true,-1,true)
	if image != null:
		portrait(m,image,at,radius-1.5)
	else:
		var glyph: String = {"pin_here":"＋","pin":"●","none":"–","auto":"★"}.get(id,"?" if id.begins_with("npc:") else "◆")
		_text(m,plain,glyph,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2.0),int(radius*1.35),RED if chosen else BLUE)

func _list(m, side: Rect2, distance: float) -> void:
	m.draw_rect(side,IVORY)
	var x := side.position.x + 25.0
	var y := side.position.y + 21.0
	var width := side.size.x - 50.0
	var town := "Madridejos" if MapData.town == "" else MapData.town.capitalize()
	if MapData.town == "camunas":
		town = "Camuñas"
	var top := y + 216
	if Touch.on:
		# Keep the entire paper, but end the text above the D-pad's touch area.
		m.draw_rect(Rect2(side.position.x,6,side.size.x,side.position.y-6),IVORY)
		x -= 10
		width += 20
		m.draw_texture_rect_region(art,Rect2(x,21,111,33),Rect2(0,0,640,190))
		_text(m,pen,town,Rect2(x+114,6,width-114,43),36,BLUE)
		_text(m,plain,Loc.t("plan_title").to_upper(),Rect2(x+114,46,width-114,23),15,RED)
		top = 112
		side.end.y = minf(side.end.y,Touch._dpad_centre().y-Touch.DPAD_HIT_R-m.global_position.y)
	else:
		m.draw_texture_rect_region(art,Rect2(x,y,width,80),Rect2(0,0,640,190))
		_text(m,pen,town,Rect2(x,y+71,width,61),47,BLUE)
		_text(m,plain,Loc.t("plan_title").to_upper(),Rect2(x,y+135,width,30),16,RED)
	m.draw_line(Vector2(x,top-44),Vector2(x+width,top-44),RULE,1)
	_text(m,plain,Loc.t("map_missions" if m.view == 0 else "map_view_title_%d" % m.view),Rect2(x+2,top-39,width-53,33),16,Color("76543f"),HORIZONTAL_ALIGNMENT_LEFT)
	var count: int = m.missions.size()
	var bottom := side.end.y - (102 if Touch.on else 123)
	var fits := maxi(1,int((bottom-top)/39))
	var shown := mini(count,fits)
	var row_h := minf(61.0,(bottom-top)/maxi(1,shown))
	if Touch.on:
		row_h = floorf(row_h)
	m._row_first = clampi(maxi(0,m.map_sel) - shown/2,0,count-shown)
	if m._row_first > 0:
		_button(m,"up","▲",Rect2(x+width-43,top-40,41,33))
	if m._row_first + shown < count:
		_button(m,"down","▼",Rect2(x+width-43,bottom+5,41,33))
	for i in range(shown):
		var idx: int = m._row_first+i
		var item: Dictionary = m.missions[idx]
		var rr := Rect2(x,top+i*row_h,width,row_h)
		m._row_rects.append(rr)
		var selected: bool = idx == m.map_sel
		var tracked: bool = item.id == m.tracked_id and item.id != "none"
		var radius := minf(21,row_h*.37)
		_row_icon(m,item,Vector2(x+26,rr.get_center().y),radius,selected)
		var box := Rect2(x+58,rr.position.y,width-69,row_h)
		var who := String(item.get("sub",""))
		if who != "" and row_h >= 48:
			box.size.y = row_h*.52
			_text(m,plain,who,Rect2(box.position.x,box.end.y+2,box.size.x,row_h*.39),15,Color("655b50"),HORIZONTAL_ALIGNMENT_LEFT)
		var label := String(item.get("title",item.label))
		_text(m,pen,label,box,21,BLUE if selected else INK,HORIZONTAL_ALIGNMENT_LEFT,14)
		if selected:
			var w := minf(box.size.x,pen.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+8)
			var under := Vector2(box.position.x+w*0.5,box.get_center().y+14)
			m.draw_colored_polygon(Transform2D(MenuScript.LEAN,under)*MenuScript.brush_stroke(w,0,0.43),RED)
		elif tracked:
			m.draw_circle(Vector2(rr.end.x-4,rr.get_center().y),4,BLUE)
	var item_note := String(Loc.t("plan_none"))
	if m.marking:
		item_note = Loc.t("plan_mark")
	elif m.map_sel >= 0 and m.map_sel < count and m.missions[m.map_sel].id != "none":
		var chosen: Dictionary = m.missions[m.map_sel]
		item_note = String(chosen.get("note",chosen.label))
	var detail := bottom + (4 if Touch.on else 15)
	m.draw_line(Vector2(x,detail),Vector2(x+width-50,detail),RULE,2)
	_note(m,item_note,Rect2(x,detail+5,width-(48 if ctrl.has("down") else 0),61))
	if distance > 0.0 and not m.marking:
		var km := "%.1f" % (distance/1000.0)
		var length := (km.replace(".",",") if Loc.comma() else km)+" km" if distance>=1000 else "%d m" % roundi(distance)
		_text(m,plain,Loc.t("plan_distance") % ("≈ "+length),Rect2(x,detail+67,width,24),15,RED,HORIZONTAL_ALIGNMENT_LEFT)

func _folds(m: Control, rect: Rect2) -> void:
	for p in [1.0/3.0,2.0/3.0]:
		var x: float = rect.position.x + rect.size.x*p
		for i in range(6):
			var alpha := (6-i)*0.008
			m.draw_rect(Rect2(x-i*2-2,rect.position.y,2,rect.size.y),Color(0.32,0.19,0.08,alpha))
			m.draw_rect(Rect2(x+i*2,rect.position.y,2,rect.size.y),Color(1,1,1,alpha*2))

func _legend(m, r: Rect2, scale: float, origin: Vector2) -> void:
	compass = Rect2(r.end.x-120,r.position.y+13,103,112)
	key = Rect2(r.position.x+17,r.end.y-77,151,60)
	# Never cover a player, destination or clickable face with the key.
	var spots: Array[Vector2] = [origin + m.center * scale]
	if m.target != null:
		spots.append(origin + m.target * scale)
	for hit in m._giver_hits:
		var frame_rect := Rect2(hit[0]-Vector2.ONE*hit[1],Vector2.ONE*hit[1]*2)
		if hit.size() > 3 and hit[3].has_area():
			frame_rect = frame_rect.merge(hit[3])
		if frame_rect.intersects(compass):
			compass = Rect2()
		if frame_rect.intersects(key):
			key = Rect2()
	for pos in spots:
		if compass.grow(18).has_point(pos):
			compass = Rect2()
		if key.grow(22).has_point(pos):
			key = Rect2()
	if compass.has_area():
		m.draw_texture_rect_region(art,compass,Rect2(650,0,220,240))
	if key.has_area():
		_scale_key(m,scale)
	var tools := _tools_rect(m,r)
	var x := tools.end.x
	var y := tools.position.y
	_button(m,"plus","+",Rect2(x-46,y,46,46))
	_button(m,"minus","−",Rect2(x-99,y,46,46))
	_button(m,"center",Loc.t("plan_center"),Rect2(x-207,y,101,46))
	if m.tracked_id == "pin" and not m.marking:
		_button(m,"remove",Loc.t("plan_unpin"),Rect2(x-386,y,172,46),true)

func _scale_key(m: Control, scale: float) -> void:
	_panel(m,key,IVORY,5,RULE)
	_text(m,plain,"● "+Loc.t("raya_you"),Rect2(key.position.x+4,key.position.y+2,62,27),16,BLUE)
	_text(m,plain,"━ "+Loc.t("plan_route"),Rect2(key.position.x+68,key.position.y+2,78,27),16,RED)
	var unit := 50
	for length in [500,200,100,50,25]:
		if length*scale <= 83:
			unit = length
			break
	var base := key.position+Vector2(11,45)
	var end := base + Vector2(unit*scale,0)
	m.draw_polyline([base+Vector2.UP*6,base,end,end+Vector2.UP*6],INK,2)
	_text(m,plain,"%d m" % unit,Rect2(end.x+4,base.y-13,49,21),14,INK)

func _landmarks(m, r: Rect2, origin: Vector2, scale: float, path: PackedVector2Array,parade_boxes: Array) -> void:
	var blocked: Array[Rect2] = [compass,key,Rect2(r.get_center()-Vector2(14,14),Vector2(28,28))]
	blocked.append_array(parade_boxes)
	for box in ctrl.values():
		blocked.append(box)
	for hit in m._giver_hits:
		blocked.append(Rect2(hit[0]-Vector2.ONE*hit[1],Vector2.ONE*hit[1]*2))
		if hit.size() > 3:
			blocked.append(hit[3])
	for p in [m.center,m.target]:
		if p != null:
			blocked.append(Rect2(origin+p*scale-Vector2(19,34),Vector2(38,55)))
	var small := scale < .30
	var dim := Vector2(58,59) if small else Vector2(88,85)
	for id in landmarks:
		var site: Vector2 = origin + landmarks[id]*scale
		if not r.has_point(site):
			continue
		for shift in OFFSETS:
			var pos: Vector2 = site + shift*(.75 if small else 1.0)
			var box := Rect2(pos-dim*0.5,dim)
			if not r.grow(-4).encloses(box) or not _free(box,blocked,path):
				continue
			if Touch.on and Touch.overlaps_button(Rect2(m.global_position+box.position,box.size)):
				continue
			if shift.length()>50:
				m.draw_dashed_line(site,pos,RULE,1.3,3)
				m.draw_circle(site,2.8,RULE)
			var h := dim.y-19
			m.draw_texture_rect_region(art,Rect2(box.position.x+(dim.x-h*1.11)*.5,box.position.y,h*1.11,h),Rect2(200*id,254,200,180))
			var label := Rect2(box.position.x,box.end.y-20,dim.x,20)
			_panel(m,label,IVORY,4)
			_text(m,pen,Loc.t(LEGENDS[id]),label,17,INK,HORIZONTAL_ALIGNMENT_CENTER,11)
			blocked.append(box)
			break

func _free(box: Rect2, blocked: Array[Rect2], line: PackedVector2Array) -> bool:
	for other in blocked:
		if box.intersects(other):
			return false
	var centre := box.get_center()
	var min_sq := pow(box.size.x*.62,2)
	for i in range(1,line.size()):
		if Geometry2D.get_closest_point_to_segment(centre,line[i-1],line[i]).distance_squared_to(centre)<min_sq:
			return false
	return true

func pin(m: Control, point: Vector2) -> void:
	var head := point + Vector2(8,-22)
	m.draw_line(point,head,INK,3,true)
	m.draw_circle(head,11,INK,true,-1,true)
	m.draw_circle(head,9.5,RED,true,-1,true)
	m.draw_circle(head-Vector2(2,2),6,Color("d6492b"),true,-1,true)
	m.draw_circle(head-Vector2(4,4),2.6,Color("ffd3ae"),true,-1,true)

func draw(m, scale: float, origin: Vector2, path: PackedVector2Array) -> void:
	var r := field(m.size)
	var side := Rect2(EDGE,r.position.y,SIDEBAR,r.size.y)
	ctrl.clear()
	var distance := 0.0
	for i in range(1,path.size()):
		distance += path[i].distance_to(path[i-1])/scale
	# Mask the parts beyond the paper without another viewport or screen capture.
	var bottom: float = m.size.y - r.end.y
	for strip in [Rect2(0,0,m.size.x,r.position.y),Rect2(0,r.end.y,m.size.x,bottom),
			Rect2(0,r.position.y,EDGE,r.size.y),Rect2(r.end.x,r.position.y,EDGE,r.size.y)]:
		m.draw_rect(strip,MenuScript.LIME)
	m.draw_rect(Rect2(EDGE,r.end.y,m.size.x-2*EDGE,3),Color("d4bd9b"))
	m.draw_rect(Rect2(0,r.end.y+6,m.size.x,bottom-6),BLUE)
	m.draw_rect(Rect2(EDGE,r.position.y,m.size.x-2*EDGE,r.size.y).grow(1),RULE,false,1)
	_folds(m,r)
	_list(m,side,distance)
	_tabs(m,r)
	_legend(m,r,scale,origin)
	var boxes := _parade_key(m,r,scale,origin) if is_instance_valid(m.parade) else []
	_landmarks(m,r,origin,scale,path,boxes)
	var suffix := "_touch" if Touch.on else ("_pad" if Controls.pad else "")
	var foot: String = Loc.t(("map_foot_mark" if m.marking else "map_foot") + suffix)
	if not Touch.on:
		foot = Controls.pad_text(foot) if Controls.pad else foot.format({"move_keys": Controls.movement_keys(), "map_key": Controls.key_name("map")})
	_text(m,plain,foot,Rect2(EDGE,r.end.y+6,m.size.x-EDGE*2,bottom-7),16,IVORY)

# El trazo va bajo las rutas de navegación. La Estrella y la corona son tinta
# del plano, no destinos seleccionables ni marcas en el minimapa.
const AMBER := Color("ffcb51")
func parade_route(m,scale: float,origin: Vector2) -> void:
	var c = m.parade
	c.prepare_route()
	# Medir los trazos sobre la curva real incluye también el giro final por Zaragoza.
	var start: float = c.royal_route.marks[352]
	var end: float = c.royal_route.length-9.0
	var dashes := PackedVector2Array()
	while start<end:
		dashes.append(origin+c.royal_route.point(start)*scale)
		dashes.append(origin+c.royal_route.point(minf(end,start+9.0/scale))*scale)
		start += 14.0/scale
	m.draw_multiline(dashes,Color("89502a"),5.5,true)
	m.draw_multiline(dashes,AMBER,3.2,true)

func _badge(m,at: Vector2,crown: bool) -> void:
	m.draw_circle(at,14,IVORY,true,-1,true)
	m.draw_circle(at,12,RED if crown else BLUE,true,-1,true)
	var pts := PackedVector2Array()
	if not crown and m.parade.noel:
		for j in 6:
			var ray := Vector2.UP.rotated(j*PI/3)
			m.draw_line(at,at+ray*10,IVORY,2.0,true)
			for side in [-1,1]:
				m.draw_line(at+ray*5,at+ray*7.5+ray.orthogonal()*side*2.7,IVORY,1.4,true)
		return
	if crown and m.parade.noel:
		m.draw_rect(Rect2(at-Vector2(7,4),Vector2(14,11)),IVORY)
		m.draw_rect(Rect2(at-Vector2(8,6),Vector2(16,3)),AMBER)
		m.draw_line(at-Vector2(0,6),at+Vector2(0,7),AMBER,2.4)
		for s in [-1,1]: m.draw_circle(at+Vector2(s*2.7,-7),2.65,AMBER,false,1.5,true)
		return
	if crown:
		for p in [Vector2(-9,-5),Vector2(-4,0),Vector2(0,-7),Vector2(4,0),Vector2(9,-5),Vector2(6,5),Vector2(-6,5)]:
			pts.append(at+p)
		m.draw_line(at+Vector2(-6,7),at+Vector2(6,7),AMBER,1.3,true)
	else:
		for j in 10: pts.append(at+Vector2.UP.rotated(j*PI/5)*(4.6 if j%2 else 10))
	m.draw_colored_polygon(pts,AMBER)

func _parade_key(m,r: Rect2,scale: float,origin: Vector2) -> Array:
	var c = m.parade
	var pins := []
	var player: Vector2 = origin+m.center*scale
	if c.active:
		if c.G.clock<c.OPENING_END: pins.append([c.route.point(c.lead_s),false])
		pins.append([c.royal_route.point(c.royal_s),true])
	var taken := []
	for pin in pins:
		var site: Vector2 = origin+pin[0]*scale
		if not r.grow(-3).has_point(site): continue
		for delta in FACE_OFFSETS:
			var pos: Vector2 = site+delta*30
			var box := Rect2(pos-Vector2.ONE*15,Vector2.ONE*30)
			if not r.encloses(box) or _tools_rect(m,r).intersects(box) or not _space(m,box,player): continue
			if box.intersects(compass) or box.intersects(key) or box.grow(12).has_point(r.get_center()): continue
			if m.target!=null and box.grow(16).has_point(origin+m.target*scale): continue
			if not taken.is_empty() and taken[0].intersects(box): continue
			if pos!=site:
				m.draw_line(site,pos,INK,1.5,true)
				m.draw_circle(site,3,INK)
			_badge(m,pos,pin[1])
			taken.append(box)
			break
	var card := Rect2(r.position+Vector2(17,0),Vector2(250,69))
	for dy in [0,82,164,246]:
		card.position.y = r.end.y-156-dy
		if card.position.y<r.position.y+88: break
		if not _space(m,card,player) or taken.any(func(b):return card.intersects(b)): continue
		if m.target!=null and card.grow(18).has_point(origin+m.target*scale): continue
		_panel(m,card,IVORY,9,RED)
		_badge(m,card.position+Vector2(23,19),false)
		_badge(m,card.position+Vector2(23,50),true)
		_text(m,pen,Loc.t("na_noel_title" if c.noel else "na_route_title"),Rect2(card.position+Vector2(41,5),Vector2(200,29)),22,RED)
		_text(m,plain,c.next_view(),Rect2(card.position+Vector2(41,34),Vector2(200,27)),16,BLUE)
		taken.append(card)
		break
	return taken
