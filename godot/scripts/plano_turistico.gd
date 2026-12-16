extends RefCounted
## Paper and annotations for the full map only. All positions, routes, portraits
## and tracking decisions come from the same sources as the corner map.
const MenuScript = preload("res://scripts/menu.gd")
const INK := Color("402d20")
const BLUE := Color("254774")
const RED := Color("ac3924")
const GREEN := Color("486950")
const IVORY := Color("fff5d9")
const RULE := Color("95744e")
const SIDEBAR := 326.0
const EDGE := 44.0
const LEGENDS := ["plan_mill","plan_silo","plan_church","plan_square"]
const TABS := [RED,BLUE,GREEN]
const OFFSETS := [Vector2(0,-44),Vector2(-56,0),Vector2(56,0),Vector2(0,51),Vector2(-65,-50),Vector2(65,-50),Vector2(-65,50),Vector2(65,50),Vector2(-94,0),Vector2(94,0)]

var paper: Texture2D = load("res://assets/testamento/mesa.png")
var art: Texture2D = load("res://assets/plano/dibujos.png")
var serif := SystemFont.new()
var heavy := FontVariation.new()
var pen := MenuScript.paint_font()
var plain := ThemeDB.fallback_font
var landmarks: Dictionary
var ctrl := {}
var compass := Rect2()
var key := Rect2()

func _init() -> void:
	serif.font_names = PackedStringArray(["Georgia","Noto Serif","Liberation Serif","DejaVu Serif","serif"])
	serif.fallbacks = [plain]
	heavy.base_font = serif
	heavy.variation_embolden = 0.72
	if MapData.town == "":
		landmarks = {0:MapData.poi("Molino"),1:Vector2(517.5,313.3),2:MapData.poi("Divino Salvador"),3:MapData.poi("Plaza del Ayuntamiento")}
	elif MapData.town == "camunas":
		landmarks = {0:MapData.poi("Molino de la Unión"),2:MapData.poi("Nuestra Señora de la Asunción")}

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
	for px in range(22,13,-1):
		var dim := pen.get_multiline_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,box.size.x,px)
		if dim.y <= box.size.y or px == 14:
			m.draw_multiline_string(pen,box.position + Vector2(0,pen.get_ascent(px)),value,HORIZONTAL_ALIGNMENT_LEFT,box.size.x,px,3,BLUE)
			return

func _button(m: Control, id: String, label: String, rect: Rect2, primary := false) -> void:
	ctrl[id] = rect
	m.draw_rect(Rect2(rect.position+Vector2(1,3),rect.size),Color("51331e53"))
	m.draw_rect(rect,RED if primary else IVORY)
	m.draw_rect(rect,RULE,false,1)
	_text(m,pen if id=="center" else heavy,label,rect.grow(-4),24 if rect.size.x<60 else 18,IVORY if primary else BLUE)

func _tabs(m, r: Rect2) -> void:
	var hint := 0.0 if Touch.on else 36.0
	var left := r.position.x + 12.0
	var tab_width := minf(160,(r.size.x - 2*hint - (198.0 if Touch.on else 24.0))/3.0)
	if hint > 0:
		_text(m,plain,"LT" if Controls.pad else "Z",Rect2(left,12,hint,36),16,IVORY)
		_text(m,plain,"RT" if Controls.pad else "X",Rect2(left+hint+3*tab_width,12,hint,36),16,IVORY)
	for i in range(3):
		var active: bool = i == m.view
		var height := 42.0 if active else 35.0
		var tab := Rect2(left+hint+i*tab_width,r.position.y-height,tab_width-5,height)
		m._tab_rects.append(tab)
		var style := StyleBoxFlat.new()
		style.bg_color = TABS[i]
		style.corner_radius_top_left = 9
		style.corner_radius_top_right = 9
		m.draw_style_box(style,tab)
		var label: String = Loc.t("map_view_%d" % i)
		_text(m,heavy,("◆  " if active else "")+label,tab.grow(-4),18,IVORY)
		if active:
			m.draw_rect(Rect2(tab.position.x,tab.end.y-3,tab.size.x,3),Color("edc677"))

func _tools_rect(m, r: Rect2) -> Rect2:
	var width := 386.0 if m.tracked_id == "pin" and not m.marking else 207.0
	return Rect2(r.end-Vector2(width+18,63),Vector2(width,46))

func face_at(m, r: Rect2, site: Vector2, player: Vector2, radius: float) -> Vector2:
	if not r.has_point(site):
		return Vector2.INF
	# Keep the entire disc on the paper. A short leader points back to the
	# real location if the player or the bottom controls occupy it.
	var safe := r.grow(-radius-5)
	var tools := _tools_rect(m,r).grow(radius+6)
	var at := site.clamp(safe.position,safe.end)
	if tools.has_point(at):
		at.y = tools.position.y-1
	var labelled: bool = m.view > 0 and m.zoom >= 2.0
	if not _space(m,at,player,labelled):
		var anchor := at
		for offset in [Vector2(39,0),Vector2(-39,0),Vector2(0,-54),Vector2(0,54),
				Vector2(45,-51),Vector2(-45,-51),Vector2(45,51),Vector2(-45,51),
				Vector2(76,0),Vector2(-76,0)]:
			var shifted: Vector2 = anchor + offset
			if safe.has_point(shifted) and not tools.has_point(shifted) and _space(m,shifted,player,labelled):
				at = shifted
				break
	if at.distance_to(site) > radius:
		m.draw_line(site,at,INK,1.6,true)
		m.draw_circle(site,2.4,INK)
	return at

func _space(m, at: Vector2, player: Vector2, labelled: bool) -> bool:
	var box := Rect2(at-Vector2(17,17),Vector2(34,34))
	if labelled:
		box = box.grow_individual(9,0,9,17)
	if box.grow(14).has_point(player):
		return false
	for hit in m._giver_hits:
		if box.grow(17).has_point(hit[0]) or (hit.size() > 3 and box.intersects(hit[3])):
			return false
	return true

func portrait(m: Control, image: Texture2D, at: Vector2, radius: float) -> void:
	# Marcas supplies square discs with transparent corners. A full portrait
	# (e.g. from the menu) needs the same top-centred crop, never a stretch.
	var size := image.get_size()
	if size.x == size.y:
		m.draw_texture_rect(image,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false)
		return
	var side := minf(size.x,size.y)
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 32:
		var ray := Vector2.from_angle(i*TAU/32)
		points.append(at + ray*radius)
		uv.append((Vector2(size.x,side)+ray*side)*0.5/size)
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
	m.draw_circle(at,radius+1.6,RED if chosen else RULE,true,-1,true)
	m.draw_circle(at,radius,IVORY,true,-1,true)
	if image != null:
		portrait(m,image,at,radius-1.5)
	else:
		var glyph: String = {"pin_here":"＋","pin":"●","none":"–","auto":"★"}.get(id,"?" if id.begins_with("npc:") else "◆")
		_text(m,plain,glyph,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2.0),int(radius*1.35),RED if chosen else BLUE)

func _list(m, side: Rect2, distance: float) -> void:
	m.draw_rect(side,Color("f6ebcc"))
	m.draw_rect(side.grow(-10),RULE,false,1)
	m.draw_rect(side.grow(-14),Color("b29a6e"),false,1)
	var x := side.position.x + 25.0
	var y := side.position.y + 21.0
	var width := side.size.x - 50.0
	m.draw_texture_rect_region(art,Rect2(x,y,width,80),Rect2(0,0,640,190))
	var town := "Madridejos" if MapData.town == "" else MapData.town.capitalize()
	if MapData.town == "camunas":
		town = "Camuñas"
	_text(m,pen,town,Rect2(x,y+71,width,61),47,BLUE)
	for h in [135,138,169,172]:
		m.draw_line(Vector2(x,y+h),Vector2(x+width,y+h),RED,1)
	_text(m,heavy,Loc.t("plan_title").to_upper(),Rect2(x,y+138,width,30),16,RED)
	_text(m,heavy,Loc.t("map_missions" if m.view == 0 else "map_view_title_%d" % m.view),Rect2(x+2,y+177,width-53,33),16,BLUE,HORIZONTAL_ALIGNMENT_LEFT)
	var count: int = m.missions.size()
	var top := y + 216
	var bottom := side.end.y - 123
	var fits := maxi(1,int((bottom-top)/39))
	var shown := mini(count,fits)
	var row_h := minf(61.0,(bottom-top)/maxi(1,shown))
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
		if selected or tracked:
			m.draw_rect(rr,Color("efd7a3") if selected else Color("deebc8"))
		m.draw_line(rr.position+Vector2(0,row_h),rr.end,RED if selected else Color("c2ae86"),2 if selected else 1)
		var radius := minf(21,row_h*.38)
		_row_icon(m,item,Vector2(x+26,rr.get_center().y),radius,selected)
		var box := Rect2(x+55,rr.position.y,width-69,row_h)
		var who := String(item.get("sub",""))
		if who != "" and row_h >= 48:
			box.size.y = row_h*.55
			_text(m,serif,who,Rect2(box.position.x,box.end.y,box.size.x,row_h*.39),15,INK,HORIZONTAL_ALIGNMENT_LEFT)
		_text(m,heavy,String(item.get("title",item.label)),box,18,RED if selected else INK,HORIZONTAL_ALIGNMENT_LEFT,15)
		if selected:
			_text(m,plain,"›",Rect2(rr.end.x-17,rr.position.y,16,row_h),27,RED)
	var item_note := String(Loc.t("plan_none"))
	if m.marking:
		item_note = Loc.t("plan_mark")
	elif m.map_sel >= 0 and m.map_sel < count and m.missions[m.map_sel].id != "none":
		var chosen: Dictionary = m.missions[m.map_sel]
		item_note = String(chosen.get("note",chosen.label))
	var detail := side.end.y-108
	m.draw_line(Vector2(x,detail),Vector2(x+width-50,detail),RULE,2)
	_note(m,item_note,Rect2(x,detail+5,width-(48 if ctrl.has("down") else 0),61))
	if distance > 0.0 and not m.marking:
		var km := "%.1f" % (distance/1000.0)
		var length := (km.replace(".",",") if Loc.comma() else km)+" km" if distance>=1000 else "%d m" % roundi(distance)
		_text(m,heavy,Loc.t("plan_distance") % ("≈ "+length),Rect2(x,detail+67,width,24),15,RED,HORIZONTAL_ALIGNMENT_LEFT)

func _folds(m: Control, rect: Rect2) -> void:
	for p in [1.0/3.0,2.0/3.0]:
		var x: float = rect.position.x + rect.size.x*p
		for i in range(12):
			var alpha := (12-i)*0.004
			m.draw_rect(Rect2(x-i*2-2,rect.position.y,2,rect.size.y),Color(0.32,0.19,0.08,alpha))
			m.draw_rect(Rect2(x+i*2,rect.position.y,2,rect.size.y),Color(1,1,1,alpha*2))
		m.draw_line(Vector2(x,rect.position.y),Vector2(x,rect.end.y),Color("80552c30"),1)
	m.draw_rect(Rect2(rect.position.x,rect.get_center().y,rect.size.x,2),Color("724b2420"))
	m.draw_rect(Rect2(rect.position.x,rect.get_center().y+2,rect.size.x,2),Color("fffbe459"))

func _legend(m, r: Rect2, scale: float, origin: Vector2) -> void:
	compass = Rect2(r.end.x-120,r.position.y+(44 if Touch.on else 13),103,112)
	key = Rect2(r.position.x+17,r.end.y-77,151,60)
	# Never cover a player, destination or clickable face with the key.
	var spots: Array[Vector2] = [origin + m.center * scale]
	if m.target != null:
		spots.append(origin + m.target * scale)
	for hit in m._giver_hits:
		spots.append(hit[0])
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
	m.draw_rect(key,Color("fff4dcec"))
	m.draw_rect(key,RULE,false,1)
	_text(m,heavy,"● "+Loc.t("raya_you"),Rect2(key.position.x+4,key.position.y+2,62,27),16,BLUE)
	_text(m,heavy,"━ "+Loc.t("plan_route"),Rect2(key.position.x+68,key.position.y+2,78,27),16,RED)
	var unit := 50
	for length in [500,200,100,50,25]:
		if length*scale <= 83:
			unit = length
			break
	var base := key.position+Vector2(11,45)
	var end := base + Vector2(unit*scale,0)
	m.draw_polyline([base+Vector2.UP*6,base,end,end+Vector2.UP*6],INK,2)
	_text(m,serif,"%d m" % unit,Rect2(end.x+4,base.y-13,49,21),14,INK)

func _landmarks(m, r: Rect2, origin: Vector2, scale: float, path: PackedVector2Array) -> void:
	var blocked: Array[Rect2] = [compass,key,Rect2(r.get_center()-Vector2(14,14),Vector2(28,28))]
	for box in ctrl.values():
		blocked.append(box)
	for hit in m._giver_hits:
		blocked.append(Rect2(hit[0]-Vector2(19,19),Vector2(38,38)))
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
			if shift.length()>50:
				m.draw_dashed_line(site,pos,RULE,1.3,3)
				m.draw_circle(site,2.8,RULE)
			var h := dim.y-19
			m.draw_texture_rect_region(art,Rect2(box.position.x+(dim.x-h*1.11)*.5,box.position.y,h*1.11,h),Rect2(200*id,254,200,180))
			var label := Rect2(box.position.x,box.end.y-20,dim.x,20)
			m.draw_rect(label,Color("fff4d6ef"))
			_text(m,heavy,Loc.t(LEGENDS[id]),label,15,INK,HORIZONTAL_ALIGNMENT_CENTER,11)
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
	var zoom := maxf(m.size.x/paper.get_width(),m.size.y/paper.get_height())
	var offset: Vector2 = (paper.get_size()-m.size/zoom)*0.5
	for strip in [Rect2(0,0,m.size.x,r.position.y),Rect2(0,r.end.y,m.size.x,bottom),
			Rect2(0,r.position.y,EDGE,r.size.y),Rect2(r.end.x,r.position.y,EDGE,r.size.y)]:
		var uv := Rect2(offset+strip.position/zoom,strip.size/zoom)
		m.draw_texture_rect_region(paper,strip,uv)
		m.draw_rect(strip,Color("1808004a"))
	m.draw_rect(Rect2(EDGE,r.end.y,m.size.x-2*EDGE,4),Color("c4aa79"))
	_folds(m,r)
	_list(m,side,distance)
	_tabs(m,r)
	_legend(m,r,scale,origin)
	_landmarks(m,r,origin,scale,path)
	var foot: String = Loc.t(("map_foot_mark" if m.marking else "map_foot")+("_touch" if Touch.on else ""))
	_text(m,plain,foot,Rect2(EDGE,r.end.y+6,m.size.x-EDGE*2,bottom-7),16,IVORY)
