extends RefCounted

const VIEWS := [
	[10,191.08,73.25,186.98,71.82,4.4],
	[60,695.22,209.85,720.68,214.88,8.8],
	[70,801.11,0.82,801.12,-3.47,2.4]
]

const CORNERS := [
	[6,61.71,15.14,69.74,18.41,2.4],
	[38,-432.45,-430.46,-428.63,-440.62,8.2],
	[58,716.92,91.18,714.35,94.76,2.4],
	[61,748.62,-17.67,748.25,-22.71,4.3],
	[62,754.17,-16.43,748.62,-17.67,2.9]
]

func run(t,g) -> void:
	var world = g.world
	if OS.get_cmdline_user_args().has("--boyo"):
		await preload("res://scripts/prueba_boyo.gd").new().run(t,g)
		return
	if OS.get_cmdline_user_args().has("--don-pedro"):
		await preload("res://scripts/prueba_apoyos.gd").new().don_pedro(t,g)
		return
	if OS.get_cmdline_user_args().has("--apoyos"):
		var audit := preload("res://scripts/prueba_apoyos.gd").new()
		if t.shots:
			var sites := audit.SITES + audit.NORTH + audit.URBAN if OS.get_cmdline_user_args().has("--urbano") else audit.SITES
			await audit.probe(t,g,sites)
			return
		audit.scan(t,g)
		if not OS.get_cmdline_user_args().has("--pisadas"):
			return
	var faces: Dictionary = world.street_faces
	t._check(faces.size()==world.StreetFaces.FACES.size(),"all exact replacements")
	var protected_ids := ["salvador_24","real_22","real_24","real_26","real_30","real_8","cervantes_2"]
	var protected_count := 0
	for house in MapData.houses:
		if house.id not in protected_ids:
			continue
		var intact := true
		for piece in house.pieces:
			var ring: Array = piece.ring
			for i in range(0,ring.size(),2):
				var j := (i+2)%ring.size()
				var edge := Vector4(ring[i],ring[i+1],ring[j],ring[j+1])
				if world.StreetFaces.FACES.has(edge) or world.StreetFaces.FACES.has(Vector4(edge.z,edge.w,edge.x,edge.y)):
					intact = false
		t._check(intact,"special boundary untouched "+house.id)
		protected_count += 1
	t._check(protected_count==protected_ids.size(),"all protected outlines present")
	await t._frames(3)
	var school := 0
	var juan := 0
	var roma := 0
	var districts := {}
	var santo := 0
	var oasis
	var nueva
	var rui
	var turleque := 0
	var huertas := 0
	var cierres := {}
	var tvinas := 0
	var cipreses := 0
	var fincas := {}
	var survey := preload("res://scripts/prueba_manzanas.gd").new()
	survey.check_drawn_fronts(t,world)
	survey.check_low_walls(t,world)
	var patios := {}
	var rollo_aprons := 0
	var lot_sites := {}
	var lanes := {}
	var boundaries := {}
	var magdalena := 0
	var plots := {}
	var enclosed := {}
	var seen := {}
	var n := 0
	for child in world.get_children():
		if child.get_script() != preload("res://scripts/frentes_urbanos.gd"):
			continue
		if child.id=="calle_recuperada":
			t._check(child.boxes>0 and not lanes.has(child.def.street),"visible lane "+child.def.street)
			lanes[child.def.street] = true
			var area: PackedVector2Array = child.def.cleared
			var mid := (area[0]+area[1]+area[2]+area[3])*.25
			t._check(absf(MapData._up(mid)-child.Calles.ROAD)<.001 and MapData.drawn_depth(mid)==0.0,"wheel support "+child.def.street)
			for ring in child.def.rings:
				t._check(MapData.outlines.has(ring),"solid gate "+child.def.street)
			continue
		if child.id=="borde_solar":
			var k: String = child.def.site
			t._check(not lot_sites.has(k) and child.boxes>0,"visible plot "+k)
			lot_sites[k] = true
			for ring in child.def.rings:
				t._check(MapData.outlines.has(ring),"solid boundary "+k)
			continue
		if child.id=="rollo_apron":
			rollo_aprons += 1
			survey.check_rollo(t,child)
			continue
		if child.id=="tapia_repaso":
			boundaries[child.def.number] = true
			survey.check_boundary(t,child)
			continue
		if child.id=="patio_manzana":
			t._check(not patios.has(child.def.number),"unique yard "+str(child.def.number))
			patios[child.def.number] = true
			survey.check_wall(t,child)
			if child.def.has("plot"):
				var plot: PackedVector2Array = child.def.plot
				var area := 0.0
				for j in range(1,plot.size()-1):
					area += (plot[j]-plot[0]).cross(plot[j+1]-plot[0])*0.5
				t._check(MapData.outlines.has(plot),"solid house "+str(child.def.number))
				t._check(child.covered_area>=absf(area)-0.02 and child.covered_area<absf(area)+child.length,
					"complete tile roof "+str(child.def.number))
			continue
		if child.id=="colegio_cervantes":
			school += 1
			_check_school(t,child)
			_check_yard(t,child)
			continue
		if child.id in ["barrio_suenos","barrio_rafael","barrio_isidro","barrio_descanso"]:
			t._check(not districts.has(child.id),"unique "+child.id)
			districts[child.id] = true
			_check_four(t,child)
			continue
		if child.id=="paso_monjas":
			t._check(not cierres.has(child.id),"unique Monjas passage")
			cierres[child.id] = true
			_check_cc_lane(t,child.get_world_3d().direct_space_state,"monjas",child.def.cleared)
			continue
		if child.id=="cierre_urbano":
			t._check(not cierres.has(child.def.style),"unique closure "+child.def.style)
			cierres[child.def.style] = true
			_check_cierre(t,child)
			if child.def.style=="toledillo":
				var kept := false
				for flower in g.flowers:
					if flower.get("id","")=="callejon_toledillo":
						var p: Vector2 = flower.p
						kept = p.distance_to(Vector2(464.17,352.48))<0.1 and p.distance_to(child.o)>20.0
				t._check(kept,"Toledillo | saffron remains in the separate alley")
			continue
		if child.id=="tvinas":
			tvinas += 1
			_check_tvinas(t,child)
			continue
		if child.id=="cipreses_patios":
			cipreses += 1
			_check_cipreses(t,child)
			continue
		if child.id in ["arroyuelo_bajo_19","clavel_82"]:
			t._check(child.boxes>60 and MapData.outlines.has(child.def.outline),child.id+" | closed house")
			continue
		if child.id in ["monjas_porche","juan_cocheras","lindero_consuegra"]:
			t._check(child.boxes>18 and MapData.outlines.has(child.def.outline),child.id+" | second batch matches plot")
			continue
		if child.id in ["patio_florido","lepanto_paz","tapia_cristo"]:
			t._check(child.boxes>35 and MapData.outlines.has(child.def.outline),child.id+" | new corner matches plot")
			continue
		if child.id in ["arroyuelo_oliva","vista_alegre"]:
			continue
		if child.id=="ruisenor":
			rui = child.get_node("PlazoletaRuisenor")
			_check_ruisenor(t,child)
			continue
		if child.id=="don_pedro":
			var junction = child.get_node("DonPedro")
			t._check(child.def.lamps.size()==3 and child.def.signs.size()==3 and junction.BAYS.size()==3,
				"Don Pedro | street lights, signs and parking")
			t._check(child.find_children("*","CollisionShape3D",true,false).is_empty(),
				"Don Pedro | no extra barriers at the corner")
			continue
		if child.id=="reyes_nueva":
			nueva = child.get_node("MargenesReyes")
			_check_nueva(t,child)
			continue
		if child.id=="pistas_oasis":
			oasis = child.get_node("AparcamientoOasis")
			_check_oasis(t,child,g.props)
			continue
		if child.id=="turleque":
			turleque += 1
			_check_turleque(t,child,world)
			continue
		if child.id=="arroyuelo_medio":
			huertas += 1
			_check_arroyuelo(t,child,world)
			continue
		if child.id=="santo_huertos":
			santo += 1
			_check_santo(t,child)
			continue
		if child.id.begins_with("finca_"):
			t._check(not fincas.has(child.id),"unique "+child.id)
			fincas[child.id] = true
			_check_finca(t,child)
			continue
		if child.id=="plaza_magdalena":
			magdalena += 1
			_check_mag(t,g,child)
			continue
		if child.id=="valencia_roma":
			roma += 1
			_check_roma(t,child)
			continue
		if child.id=="juan_valencia":
			juan += 1
			_check_juan(t,child)
			continue
		if child.id=="street_plot":
			t._check(not plots.has(child.def.number),"unique street plot %d"%child.def.number)
			plots[child.def.number] = true
			_check_street_plot(t,child)
			continue
		if child.id=="covered_plot":
			var plot_id: String = child.def.front
			t._check(not enclosed.has(plot_id) and child.pieces.is_empty() and child.pavement==0
				and child.find_children("*","CollisionShape3D",true,false).is_empty(),plot_id+" visual only")
			enclosed[plot_id] = true
			t._check(child.footprint_area>20 and absf(child.covered_area-child.footprint_area)<0.02,
				plot_id+" fully covered %.2f of %.2f m2"%[child.covered_area,child.footprint_area])
			continue
		if child.id=="street_join":
			t._check(not seen.has(child.def.number),"unique join %d"%child.def.number)
			seen[child.def.number] = true
			_check_join(t,world,child)
			continue
		n += 1
		_survey_checks(t,g,child)
		if child.id in ["triunfo_end","extremadura_end","monjas_end","comisario_infill","salvador_low"]:
			t._check(child.footprint_area>16 and absf(child.covered_area-child.footprint_area)<0.02,
				"closed hips %s %.2f of %.2f m2"%[child.id,child.covered_area,child.footprint_area])
		t._check(child.boxes>35 and child.pavement==0 and child.pieces.is_empty(),"visual only "+child.id)
		t._check(child.find_children("*","CollisionShape3D",true,false).is_empty(),"no added collider "+child.id)
		var matches := 0
		for style in MapData.walls.size():
			var w: Array = MapData.walls[style]
			for i in range(0,w.size(),7):
				if child.o.distance_to(Vector2(w[i+2],w[i+3]))<0.005 and child.spot(child.length,0).distance_to(Vector2(w[i],w[i+1]))<0.005 and is_equal_approx(w[i+4],child.top) and is_equal_approx(child.base,MapData.wall_y[style][i/7]):
					matches += 1
		t._check(matches==1,"original wall, height and alignment "+child.id)
	t._check(lot_sites.size()==14 and lot_sites.has("ugena") and lot_sites.has("naves") and lot_sites.has("alto_patio"),"fourteen distinct sites")
	var space = world.get_world_3d().direct_space_state
	var cast = survey._player_shape()
	# Walk around the chamfer (including the old projecting end), along
	# both warehouses and up to the peña wall. Probe the three gates too.
	for path in [[[-402.56,-588.83],[-395.35,-589.94],[-391.15,-594.41],[-405,-605.08],[-414.04,-611.87]],
			[[-390,-592],[-389,-591.21]],
			[[300.78,-682.23],[290.66,-661.93],[286.17,-652.94]],
			[[-347.96,-55.04],[-348.86,-53.36],[-349.97,-51.33]]]:
		t._check(survey._walk(space,cast,path)<0,"open pavement "+str(path[0]))
		survey.pavements.append(["fachada "+str(path[0]),path])
	for path in [[[-392.71,-591.30],[-395.21,-593.59]],[[295,-674],[299,-672]],[[290,-667],[295,-664.5]]]:
		t._check(survey._walk(space,cast,path)>0,"closed garage "+str(path[0]))
	for site in world.StreetFaces.Solares.Cierres.SITES:
		var line: Array = world.StreetFaces.Solares.Cierres.SITES[site]
		var a: Vector2 = line[0]
		var b: Vector2 = line[1]
		t._check(lot_sites.has(site),"built courtyard "+site)
		survey._check_span(t,world,a,a.direction_to(b),a.distance_to(b),site,0.22)
		var land := PackedVector2Array(line)
		var clear := true
		for flower in g.flowers:
			if Geometry2D.is_point_in_polygon(flower.p,land):
				clear = false
		for shop in g.entradas.shops():
			if shop!=null and Geometry2D.is_point_in_polygon(shop.door_out,land):
				clear = false
		t._check(clear,"no flowers or shop doors enclosed at "+site)
	# Follow the frontage past both gates, including the seam with Los Sorpasso.
	var cine: Array = world.StreetFaces.Solares.Cierres.Cine.SITE
	var along: Vector2 = cine[0].direction_to(cine[1])
	var into_street := Vector2(-along.y,along.x)
	var walk := [survey._point(cine[0]-along+into_street),survey._point(cine[1]+along*7.7+into_street)]
	survey.pavements.append(["amarguillo paseo",walk])
	t._check(survey._walk_body(g.player,walk),"Amarguillo | walk from brick garage to the paseo")
	for x in [3.45,24.78]:
		var gate: Vector2 = cine[0]+along*x
		t._check(not survey._walk_body(g.player,[survey._point(gate+into_street),survey._point(gate-into_street)]),"Amarguillo | closed gate "+str(x))
	var turn := [[558.10,145.33],[563.48,129.77],[561.57,127.10],[556.65,125.42]]
	survey.pavements.append(["soledad chaflan",turn])
	t._check(survey._walk(space,cast,turn)<0,"Soledad around the wicket to Vazquez de Mella")
	t._check(survey._walk(space,cast,[[563.1,128.05],[561.03,129.83]])>0,"Soledad closed wicket")
	t._check(survey._walk(space,cast,[[-90.9,-582.2],[-84.4,-580.1]])>0,"Socorro side wall")
	t._check(lanes.size()==4,"four recovered lanes")
	for path in [[[-375.22, -477.22], [-338.16, -540.16]],
			[[-367.95, -480.09], [-336.65, -532.49]],
			[[-376.73, -484.89], [-345.42, -537.29]],
			[[412.19, -222.8], [432.68, -286.59]],
			[[417.16, -227.51], [434.0, -279.87]],
			[[410.88, -229.52], [427.71, -281.88]],
			[[722.69, 372.43], [760.91, 390.92]],
			[[726.85, 377.63], [754.25, 390.94]],
			[[729.35, 372.4], [756.75, 385.71]],
			[[638.95, 546.29], [675.17, 563.88]],
			[[643.4, 550.89], [668.82, 563.23]],
			[[645.31, 546.95], [670.73, 559.29]]]:
		t._check(survey._walk(space,cast,path)<0,"open lane "+str(path[0]))
		survey.pavements.append(["calle "+str(path[0]),path])
	for path in [[[762.4,-182.2],[774,-182.2]],[[299.34,-693.26],[290,-694]],[[490,-331],[489,-349]]]:
		t._check(survey._walk(space,cast,path)>0,"enclosed property "+str(path[0]))
	for path in [[[449,-319.9],[450,-337]],[[242,-856],[240,-878]],[[550,712],[537,708]]]:
		t._check(survey._walk(space,cast,path)<0,"open ground "+str(path[0]))
	t._check(rollo_aprons==1,"one open apron at Travesía del Rollo")
	t._check(boundaries.size()==world.StreetFaces.Tapias.FRONTS.size(),"all surveyed street boundaries")
	t._check(patios.size()==world.StreetFaces.PATIO_WALLS.size()+world.StreetFaces.DETAILED_PATIOS.size()+world.StreetFaces.INFILL_HOUSES.size(),"all yard frontages built")
	t._check(cierres.size()==18,"fourteen infills, three lanes and the San Rafael turn")
	_corner_checks(t,world)
	t._check(tvinas==1,"one Travesía de las Viñas block")
	t._check(cipreses==1,"one Cipreses block")
	t._check(nueva!=null,"Reyes Católicos | street margins")
	t._check(oasis!=null,"Oasis | one sports ground")
	t._check(turleque==1,"one Turleque road")
	t._check(huertas==1,"one Arroyuelo Medio block")
	t._check(santo==1,"one Santo and Huertos corner")
	t._check(fincas.size()==5,"five new street boundaries")
	t._check(magdalena==1,"one Plaza de la Magdalena")
	t._check(districts.size()==4,"four neighbourhoods")
	t._check(school==1,"Cervantes | one front")
	t._check(juan==1,"Juan XXIII | one corner")
	t._check(roma==1,"Valencia Roma | one block")
	t._check(plots.size()==world.StreetFaces.STREET_PLOTS.size(),"all seven lots present")
	t._check(enclosed.size()==world.StreetFaces.INFILLS.size(),"enclosed plots "+str(enclosed.keys()))
	t._check(seen.size()==world.StreetFaces.JOINS.size(),"all joins present "+str(seen.keys()))
	t._check(world.find_children("DonPedro","",true,false).size()==1,"Don Pedro | unique junction")
	preload("res://scripts/prueba_apoyos.gd").check_pavements(t)
	t._check(n==faces.size(),"all street faces present once")
	var sancho := OS.get_cmdline_user_args().has("--junta-sancho")
	if sancho:
		g.menu.close()
		g.phase = "free"
		await t._frames(6)
		await t._sancho_checks()
		_check_north_seam(t,world.sancho_lados["sancho_n"])
	if OS.get_cmdline_user_args().has("--oliva"):
		_check_oliva(t,g)
		preload("res://scripts/prueba_senales.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--esquina-palma"):
		_check_esquina_palma(t,g)
	if OS.get_cmdline_user_args().has("--vista-alegre"):
		_check_vista_alegre(t,g)
		preload("res://scripts/prueba_senales.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--ruisenor"):
		t._check(rui!=null,"Ruiseñor | forecourt opposite school")
		await t._cpsana_checks()
		preload("res://scripts/prueba_senales.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--aspas"):
		_check_aspas(t,g)
	if OS.get_cmdline_user_args().has("--tanda1"):
		_check_tanda1(t,g,survey)
		preload("res://scripts/prueba_senales.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--tanda2"):
		_check_tanda2(t,g,survey)
	if OS.get_cmdline_user_args().has("--tanda3"):
		_check_tanda3(t,g,survey)
	if OS.get_cmdline_user_args().has("--tanda2") or OS.get_cmdline_user_args().has("--tanda3"):
		preload("res://scripts/prueba_senales.gd").new().run(t,g)
	if OS.get_cmdline_user_args().has("--tres-cierres") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[0, -32, -620, 2.4, -32, -638, 1.8, 58],
			[1, -88, -569, 2, -79, -580, 1.5, 59],
			[2, 566, 135, 2, 554, 140, 1.6, 64],
			[3, -92, -569, 24, -79, -580, 1, 62],
			[4, -33.76, -619.25, 1.85, -25.7, -629.4, 1.7, 67],
			[5, -90.98, -570.59, 1.85, -83.8, -579.3, 1.7, 67],
			[6, 563.58, 148.26, 1.85, 549.3, 138.8, 1.7, 67],
			[7, -36, -601, 25, -25, -634, 1, 60],
			[8, 584, 166, 35, 546, 138, 1, 56],
			[9, -31.11, -612.86, 14.0, -25.7, -629.4, 1.3, 64],
			[10, -88.1, -564.3, 13, -83.8, -579.3, 1.3, 64],
			[11, 572.17, 146.36, 19.9, 549.3, 138.8, 1.3, 64],
			[12, -34, -620.12, 1.76, -30.43, -624.87, 1.95, 62],
			[13, -24.5, -616.17, 1.77, -35.01, -626.61, 1.82, 57],
			[14, -77.6, -566.9, 1.86, -76.78, -572.72, 1.64, 76],
			[15, -68, -565.48, 1.79, -82, -574.42, 1.72, 58],
			[16, 567.53, 125.36, 1.84, 561, 129.1, 1.68, 70],
			[17, 562.4, 147.2, 1.73, 560.84, 134.84, 1.84, 61],
			[18, 566.21, 122.58, 15, 554.2, 136.02, 1.7, 64],
			[19, -85.63, -569.6, 1.9, -77.57, -573.3, 1.5, 65]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_v2cier"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--dos-frentes") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[0, -317, -448, 2, -317, -434, 1.5, 60],
			[1, 251, -232, 2, 254, -249, 1.5, 65],
			[2, -304.35, -444.61, 1.85, -313.1, -436.9, 1.7, 67],
			[3, 258.3, -231.51, 1.85, 255.7, -249.1, 1.7, 67],
			[4, -323, -471, 32, -315, -432, 1, 57],
			[5, 282, -221, 26, 256, -242, 1, 61],
			[6, -306.1, -451.3, 13, -313.1, -436.9, 1.3, 64],
			[7, 265.56, -225.92, 20.9, 255.7, -249.1, 1.3, 64],
			[8, -319.1, -448.1, 1.77, -316.0, -442.9, 1.65, 66],
			[9, -313.46, -445.81, 1.75, -318, -444, 1.66, 68],
			[10, 248.9, -230.1, 1.85, 246.1, -232.82, 1.63, 70],
			[11, 252, -232, 1.84, 252, -235.9, 1.63, 68],
			[12, -312.8, -447.6, 2, -315.95, -442.92, 1.83, 73],
			[13, 254, -229, 2, 250, -234.65, 1.78, 72]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_v2dos"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--cine-amarguillo"):
		g.menu.close()
		g.phase = "free"
		g.player.visible = true
		await t._frames(6)
		await t._sorpasso_checks()
	if OS.get_cmdline_user_args().has("--cine-amarguillo") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[0, 354.74, 593.28, 1.85, 343.9, 582.5, 1.7, 67],
			[1, 366.9, 554, 32, 346, 580, 1.2, 54],
			[2, 362.45, 592.25, 17.4, 343.9, 582.5, 1.3, 64],
			[3, 392, 588, 46, 349, 574, 1.2, 58],
			[4, 344, 620, 42, 343, 573, 0.5, 62],
			[5, 360.269, 577.374, 1.83, 355.912, 574.919, 2.1, 62],
			[6, 350.398, 596.706, 1.9, 345.321, 594.532, 1.99, 60],
			[7, 360.931, 573.834, 1.85, 352.163, 581.862, 1.76, 64],
			[8, 352.814, 592.442, 2.4, 351.213, 583.622, 2.2, 66],
			[9, 357.219, 574.898, 2.32, 356.359, 574.092, 2.38, 44],
			[10, 367.456, 593.53, 21, 350.737, 584.502, 2, 68],
			[11, 347.605, 598.721, 1.8, 349.93, 585.997, 1.9, 62],
			[12, 364.434, 565.872, 2.1, 354.539, 577.462, 2, 55],
			[13, 361.059, 579.279, 1.68, 356.439, 573.943, 2.1, 59]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_v2cine"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--tres-fachadas") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[0, -369, -42, 2.1, -347.9, -52.8, 2.9, 45],
			[1, -396, -586, 1.8, -393, -596, 1.8, 60],
			[2, -384, -592, 1.8, -410, -599, 1.8, 62],
			[3, 287, -672, 2, 308, -672, 1.7, 60],
			[4, -355, -54, 2.3, -347.8, -52.8, 3.0, 66],
			[5, -409, -590, 27, -410, -600, 1, 63],
			[6, -352.98, -58.8, 1.85, -347.89, -52.84, 2.45, 67],
			[7, 293.01, -680.22, 1.85, 309.1, -667.0, 1.7, 67],
			[8, -397.02, -606.36, 1.85, -407.9, -599.6, 1.7, 67],
			[9, 276, -700, 39, 313, -666, 2, 58],
			[10, -377, -635, 28, -411, -599, 1, 55],
			[11, -360, -61, 18, -347, -53, 2, 55],
			[12, 282.09, -680.72, 25.1, 309.1, -667.0, 1.3, 64],
			[13, -397.39, -613.26, 13.8, -407.9, -599.6, 1.3, 64],
			[14, -357.1, -58, 2, -347.9, -52.8, 3.35, 55],
			[15, -388, -587.4, 1.98, -394, -592.5, 2.4, 62],
			[16, 291.25, -672.4, 2, 297.2, -670.1, 2.74, 86],
			[17, 286.1, -665.92, 1.8, 292.45, -671, 2.32, 73],
			[18, 312, -682, 38, 311, -669, 2, 57],
			[19, -386, -569, 24, -402, -597, 0.3, 58]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_v2fac"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--cuatro-calles") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[0, -379.1, -476.7, 40.7, -355.9, -508.6, 0.2, 68],
			[100, -373.1, -477.2, 2.05, -355.9, -508.6, 1.53, 64],
			[200, -338.7, -540.0, 2.05, -355.9, -508.6, 1.53, 64],
			[300, -362.92, -497.85, 1.8, -364.26, -509.99, 1.84, 72],
			[400, -349.64, -517.94, 1.8, -350.54, -505.89, 1.84, 72],
			[18, 407.5, -223.1, 35.1, 422.7, -254.4, 0.2, 68],
			[118, 413.2, -224.6, 2.05, 422.7, -254.4, 1.53, 64],
			[218, 432.2, -284.2, 2.05, 422.7, -254.4, 1.53, 64],
			[318, 422.69, -247.79, 1.8, 420.62, -261.05, 1.84, 72],
			[418, 423.44, -263.3, 1.8, 425.81, -250.99, 1.84, 72],
			[11, 724.8, 368.1, 19.7, 742.0, 381.9, 0.2, 68],
			[111, 725.0, 373.8, 2.05, 742.0, 381.9, 1.53, 64],
			[211, 759.0, 390.0, 2.05, 742.0, 381.9, 1.53, 64],
			[311, 731.75, 375.88, 1.8, 739.04, 383.81, 1.84, 72],
			[411, 745.31, 384.59, 1.8, 737.12, 376.23, 1.84, 72],
			[23, 641.8, 542.2, 17.7, 657.5, 555.4, 0.2, 68],
			[123, 641.9, 547.8, 2.05, 657.5, 555.4, 1.53, 64],
			[223, 673.1, 563.0, 2.05, 657.5, 555.4, 1.53, 64],
			[323, 649.57, 550.44, 1.8, 655.46, 556.63, 1.84, 72],
			[423, 660.39, 557.92, 1.8, 652.71, 550.85, 1.84, 72]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_v2now"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--pisadas"):
		if OS.get_cmdline_user_args().has("--manzanas"):
			await survey.run(t,g)
		await preload("res://scripts/prueba_pisadas.gd").new().run(t,g,survey)
		return
	if OS.get_cmdline_user_args().has("--cinco-solares") and t.shots:
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		g.set_rain(false,1e9)
		for v in [[2,455.69,-317.28,1.8,466,-339,1.4,61],
			[21,438,-313.0,1.8,468,-341,1.45,55],
			[22,461,-302,35,461,-335,0,55],
			[168,762.48,-182.2,1.76,774,-193,1.41,63],
			[169,761.7,-202.5,1.8,770,-179,1.49,62],
			[170,740,-183,39,771,-183,0,55],
			[126,241.43,-856.53,1.8,243,-882,1.15,61],
			[231,217.94,-887.2,1.8,244,-894,1.42,61],
			[127,218,-827,33,241,-873,0,53],
			[37,551.14,712.28,1.78,532,718,1.7,62],
			[38,547,724,1.7,538,704,1.5,56],
			[39,575,717,36,534,708,0,54],
			[203,299.34,-693.26,1.8,284,-690,1.41,61],
			[204,291,-675,1.75,294,-696,1.52,57],
			[205,333,-674,46,276,-696,0,54]]:
			await t._view_at(MapData.at(Vector2(v[1],v[2]),v[3]),MapData.at(Vector2(v[4],v[5]),v[6]),"vista_sol5a"+str(v[0]),v[7])
	if OS.get_cmdline_user_args().has("--manzanas"):
		await survey.run(t,g)
		return
	var neighbors := OS.get_cmdline_user_args().has("--vecinos")
	if neighbors:
		g.menu.close()
		g.phase = "free"
		await t._frames(6)
		t._salvcervantes_checks()
		t._farmacia_checks()
		t._real_largo_checks()
		await t._sopiss_checks()
	if not t.shots:
		return
	var cam := Camera3D.new()
	g.add_child(cam)
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = false
	g.set_time(12.5)
	g.set_rain(false,1e9)
	g.set_physics_process(false)
	cam.current = true
	if OS.get_cmdline_user_args().has("--tanda3"):
		await _route_photos(t,g,cam,[
			["t3_avenida",-279.0,129.44,2.50,-268.4,115.76,4.76,51],
			["t3_a",-276.5,126.55,2.52,-268.35,114.64,3.54,57],
			["t3_a2",-267.4,125.3,2.18,-269.3,117.18,3.68,65],
			["t3_a3",-278.31,113.22,2.25,-270,115.5,3.82,65],
			["t3_a4",-283.36,134.77,22,-267.5,114.32,2.1,43],
			["t3_a5",-267.44,114.46,33,-267.44,114.36,0,49],
			["t3_a6",-274.52,118.84,1.8,-271.88,112.0,2,68],
			["t3_a7",-260.11,124.47,2.13,-272,118.43,3.52,53],
			["t3_c",662.39,-77.76,2.52,651.62,-69.38,3.5,60],
			["t3_c2",652.02,-79.52,2.35,650.18,-72.4,3.35,73],
			["t3_c3",660,-62.12,2.31,652.27,-66.1,3.05,64],
			["t3_c4",669.7,-84.62,22,650.9,-68.2,2,46],
			["t3_c5",650.9,-69.41,33,650.9,-69.51,0,49],
			["t3_c6",659.86,-69.4,1.82,654.22,-67.30,2.14,64],
			["t3_c7",657.59,-55.03,2.17,653.42,-68.85,3.29,53]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--tanda2"):
		await _route_photos(t,g,cam,[
			["t2_m",-522.4,-525.75,2.52,-532.15,-515.32,3.33,61],
			["t2_m2",-532.3,-526.55,2.35,-533.58,-517.69,3.58,66],
			["t2_m3",-522.34,-510.62,2.1,-531.61,-512.58,3.35,66],
			["t2_m4",-512.1,-531.5,23,-535.12,-513.68,1.8,46],
			["t2_m5",-519.57,-499.2,2.3,-532.4,-510.9,3.1,52],
			["t2_t",-534.2,-590.25,2.52,-526.8,-606.22,2.6,60],
			["t2_t2",-507.04,-594.6,2.52,-526,-599.4,2.83,57],
			["t2_t3",-539.31,-609.83,2.5,-531.4,-618.2,3.27,66],
			["t2_t4",-552.3,-580.1,28,-525.5,-608.54,1.6,50],
			["t2_t5",-538.46,-601.74,2.15,-529.28,-612.7,3.46,64],
			["t2_j",478.38,-75.09,2.52,464.9,-68.93,2.02,58],
			["t2_j2",471.13,-55.58,2.52,463.02,-68.46,2.15,59],
			["t2_j3",473.2,-67.24,2.1,465.1,-68.83,1.84,62],
			["t2_j4",480,-90.1,21,461.25,-67.92,1.3,47],
			["t2_j5",458.71,-80.6,2.27,460.54,-72.19,1.92,65]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--tanda1"):
		await _route_photos(t,g,cam,[
			["t1_fl",-614.1,66.23,2.52,-624,65.35,2.94,68],
			["t1_fl2",-621.75,76.43,2.5,-627.1,66.4,3.54,64],
			["t1_fl3",-622.93,54.98,2.4,-626,65.4,2.62,65],
			["t1_fl4",-604.95,70.52,2.4,-621.9,63.85,3.25,43],
			["t1_fl5",-604,62.2,24,-626,64,0,50],
			["t1_fl6",-626,64.1,34,-626,64,0,55],
			["t1_le",615.41,336.62,2.52,626.8,328.94,3.86,66],
			["t1_le2",625.89,338.1,2.43,626,331,3.92,83],
			["t1_le3",616.95,323.8,2.52,626.7,327.5,3.89,76],
			["t1_le4",619.59,314.23,2.53,627.9,326.12,3.64,58],
			["t1_le5",611,344.6,20,627,326,1.3,46],
			["t1_le6",627,326.15,31,627,326,0,55],
			["t1_le7",616.56,335.1,1.8,621.53,331.87,2.7,61],
			["t1_le8",611.6,339,2.47,626.8,328.94,3.69,49],
			["t1_cr",308.98,410.27,2.52,298,402,3.33,72],
			["t1_cr2",309.73,400.58,2.5,301,399.34,2.78,81],
			["t1_cr3",311.76,391.78,2.5,302.65,391.32,3.43,79],
			["t1_cr4",314.36,382.61,2.45,302.18,388.95,3.61,64],
			["t1_cr5",298.56,409.61,2.5,299.5,402,2.89,77],
			["t1_cr6",302.69,378.2,2.52,304,386.45,3.26,75],
			["t1_cr7",311.27,420.61,2.4,305.8,404.7,3.39,50],
			["t1_cr8",321.25,413,26,298.2,396,1.6,49],
			["t1_cr9",298,396.1,40,298,396,0,55]])
		return
	if OS.get_cmdline_user_args().has("--aspas"):
		await _route_photos(t,g,cam,[
			["asp_cruce",-531.6,-527.5,2.52,-514,-519.3,3.8,53],
			["asp_entrada",-525.23,-507.02,2.1,-514.6,-504.42,4.27,57],
			["asp_placa",-519.87,-509.9,1.9,-515.54,-507.78,1.88,54],
			["asp_escaparates",-519.06,-503.72,1.72,-513.87,-502.4,1.74,53],
			["asp_turleque",-524.14,-524.7,2.5,-512.62,-515.72,3.8,56],
			["asp_finca",-523.26,-516.98,2.13,-514.76,-510.07,4.47,56],
			["asp_hierro",-522.2,-505.9,6.51,-514.5,-504.88,6.21,46],
			["asp_costado",-517.27,-495.5,2.16,-514.52,-506.94,3.78,57],
			["asp_real",-531.58,-527.5,2.53,-514.22,-521.69,2.98,60.4],
			["asp_angulo",-522.86,-512.75,2.1,-514.12,-506.93,3.88,57],
			["asp_chaflan",-522.4,-521.63,2.23,-511.38,-512.24,4.76,51],
			["asp_porton",-519.55,-519.27,1.73,-513.21,-513.95,2.02,52],
			["asp_frente",-506.4,-522.32,3.81,-504.6,-513.7,4.34,61],
			["asp_tejas",-524.6,-528.26,22.3,-507.14,-507.61,3.78,48],
			["asp_planta",-506,-507,33,-506,-508,0,57],
			["asp_luces",-523.2,-515.4,2.18,-512.39,-507.82,3.33,55]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--vista-alegre"):
		await _route_photos(t,g,cam,[
			["va_boca",806.93,691.18,2.52,792.42,689.32,2.52,60.4],
			["va_norte",806.93,691.18,2.52,811.14,669.43,2.52,60.4],
			["va_salida",780.35,689.9,1.96,803.17,691.67,1.28,56],
			["va_naves",792.3,692.6,2.03,805.6,685,1.7,62],
			["va_giro",813.15,700.8,2.26,798.12,684.45,1.75,52],
			["va_pretil",807.42,680.5,1.88,810.63,655.14,2.34,55],
			["va_regreso",815.03,648.73,2.48,803.38,686,1.63,47],
			["va_bosque",779.1,687.38,2.13,792.43,680.56,1.17,60],
			["va_lateral",823.5,677,12,796.58,678.3,1,55],
			["va_alta",821,702,39,798,670,1,61],
			["va_planta",795,671,72,795,670,0,58],
			["va_ceda",791.4,691.7,3.8,805,691.5,0.2,54],
			["va_noche",811.3,695.1,2.12,798,686,1.7,59]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--esquina-palma"):
		await _route_photos(t,g,cam,[
			["ep_cruce",-173.88,-143.19,2.52,-162.47,-146.9,2.52,60.4],
			["ep_oliva",-180.35,-146.22,2.27,-166.4,-144.08,3.05,45],
			["ep_chaflan",-170.8,-140.42,1.97,-165.27,-144.3,3.19,66],
			["ep_palma",-161.67,-133.94,1.92,-161.17,-141.28,3.41,62],
			["ep_porton",-153.05,-129.3,2.27,-163.2,-142.87,2.75,47],
			["ep_arroyuelo",-166.65,-157.23,1.95,-164.6,-146.4,2.89,57],
			["ep_acera",-165.6,-152.42,1.98,-165.07,-143.9,2.25,66],
			["ep_calle",-170.3,-150.2,1.75,-160,-144.61,2.35,57],
			["ep_balcon",-170.76,-138.8,5.25,-163.55,-144.8,4.52,44],
			["ep_tejas",-177.6,-135.7,17.4,-161.13,-143.3,1.8,53],
			["ep_planta",-161.1,-142,25,-161.1,-143,0,58]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--oliva"):
		await _route_photos(t,g,cam,[
			["oli_sur",-173.88,-143.19,2.52,-176.78,-131.55,2.52,60.4],
			["oli_palma",-173.88,-143.19,2.52,-162.47,-146.9,2.52,60.4],
			["oli_norte",-174.7,-143,2.22,-162.32,-164.2,2.12,57],
			["oli_rev",-195.4,-93.9,2.16,-181.6,-126.5,2.08,54],
			["oli_top",-179,-130,53,-179,-131,0,66],
			["oli_alta",-155,-178,20,-184.5,-120,0.3,53],
			["oli_baja",-180.8,-128.52,1.63,-193.91,-98.7,1.8,53],
			["oli_izq",-173.1,-134.9,1.98,-182.8,-111.5,2.1,57],
			["oli_dcha",-184.3,-135.4,1.98,-191.9,-117.7,2.2,59],
			["oli_e",-189.2,-138.8,6,-176.7,-124.7,1.5,63],
			["oli_o",-168.3,-121.4,6,-195,-122,1.5,63],
			["oli_toledo",-157.3,-173.7,2.14,-177.15,-138.9,2,54],
			["oli_cen",-184.7,-119.3,29,-184.7,-120.3,0.1,73],
			["oli_pie",-190.04,-106.5,1.71,-176,-142,2,53],
			["oli_lado",-186.27,-149.4,2.2,-170,-140,1.8,65]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--ruisenor"):
		for i in rui.BAYS.size():
			rui.park_next(g)
		await t._frames(42)
		for bay in rui.BAYS:
			var p: Vector2 = rui.bay_centre(bay[0])
			var parked := false
			for c in g.cars:
				if not is_instance_valid(c) or c.p.distance_to(p)>0.65:
					continue
				parked = not c.running
				for wheel: VehicleWheel3D in c.wheels:
					var centre := wheel.global_position
					var contact := Vector2(centre.x,centre.z)
					var gap: float = centre.y-wheel.wheel_radius-c.dip-MapData.height(contact)-rui.STONE
					t._check(absf(gap)<0.02 and MapData.drawn_depth(contact)==0.0,"Ruiseñor | tyre %.3f dip %.3f"%[gap,c.dip])
			t._check(parked,"Ruiseñor | parked car "+str(p))
		await _route_photos(t,g,cam,[
		["rui_sv",738.87,318.56,2.52,738.45,306.57,2.52,60.4],
		["rui_school",738.87,318.56,2.52,751.14,324.5,2.52,60.4],
		["rui_over",733.0,320.0,58.0,744.8,311.7,0.2,60],
		["rui_top",743.6,311.5,50,743.6,310.5,0.2,64],
		["rui_walk",751.5,325.3,1.77,740.1,310.7,1.5,58],
		["rui_bays",759.6,299.6,2.35,741.3,307.4,1.5,52],
		["rui_corner",747.15,327.5,1.8,747.2,309.5,1.4,52],
		["rui_bench",743.1,306.4,1.8,736.71,296.0,1.15,59],
		["rui_back",749.6,290.5,2.12,740.5,312.4,1.5,58],
		["rui_south",742.0,340.45,2.4,746.37,317.8,1.4,58],
		["rui_front",761.5,321,20.0,742.4,308.9,0.35,53],
		["rui_ground",750.6,310,1,744.0,303.7,0.82,44]])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--reyes-nueva"):
		for i in nueva.BAYS.size():
			nueva.park_next(g)
		for bay in nueva.BAYS:
			var p: Vector2 = nueva.at(bay[0],bay[1])
			t._check(g.cars.any(func(car): return is_instance_valid(car) and car.p.distance_to(p)<1.0 and not car.running),"Reyes Católicos | parked car "+str(p))
		await _reyes_nueva_views(t,g,cam)
		# Measure the visible wheels after suspension and terrain offsets settle.
		for bay in nueva.BAYS:
			var p: Vector2 = nueva.at(bay[0],bay[1])
			for car in g.cars:
				if not is_instance_valid(car) or car.p.distance_to(p)>1.0:
					continue
				for wheel in car.wheels:
					var centre: Vector3 = wheel.global_position
					var contact := Vector2(centre.x,centre.z)
					var gap: float = centre.y-wheel.wheel_radius-car.dip-MapData.height(contact)-nueva.SHOULDER_Y
					t._check(absf(gap)<0.02 and is_zero_approx(MapData.drawn_depth(contact)),
						"Reyes Católicos | tyre %s gap %.3f dip %.3f"%[str(contact),gap,car.dip])
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--oasis"):
		for i in oasis.BAYS.size():
			oasis.park_next(g)
		for bay in oasis.BAYS:
			var p: Vector2 = oasis.at(bay[0],bay[1])
			t._check(g.cars.any(func(car): return is_instance_valid(car) and car.p.distance_to(p)<1.0 and not car.running),"Oasis | parked car "+str(p))
		await _oasis_views(t,g,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--turleque"):
		await _turleque_views(t,g,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--patio-cervantes"):
		await _yard_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--colegio-cervantes"):
		await _school_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--lindes"):
		await _lindes_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--cierres"):
		await _cierres_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--tvinas"):
		await _tvinas_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--cipreses"):
		await _cipreses_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--arroyuelo-medio"):
		await _arroyuelo_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--santo-huertos"):
		await _santo_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--cinco-fincas"):
		await _finca_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--magdalena"):
		await _mag_views(t,g,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--cuatro-manzanas"):
		await _four_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--valencia-roma"):
		await _roma_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--juan-valencia"):
		await _juan_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--solares"):
		await _plot_views(t,cam)
		await _street_views(t,cam,world)
		cam.queue_free()
		return
	if sancho or OS.get_cmdline_user_args().has("--barrido"):
		await _gap_views(t,cam)
		cam.queue_free()
		return
	if neighbors or OS.get_cmdline_user_args().has("--patios"):
		await _district_views(t,cam,neighbors)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--seis"):
		await _six(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--salientes"):
		await _overhang_views(t,cam)
		cam.queue_free()
		return
	if OS.get_cmdline_user_args().has("--esquinas"):
		await _corners(t,cam)
		await _corner_views(t,cam)
		cam.queue_free()
		return
	for v in VIEWS:
		var a := Vector2(v[1],v[2])
		var b := Vector2(v[3],v[4])
		var u := a.direction_to(b)
		var out := Vector2(u.y,-u.x)
		var mid := (a+b)*0.5
		cam.fov = 77
		cam.position = MapData.at(mid+out*v[5]*1.57-u*1.35,1.91)
		cam.look_at(MapData.at(mid,3.3))
		await t._shot("vista_auto_obra%d"%v[0])
		var wide: bool = v[0]==60
		var focus := mid-(u*2.08 if v[0]==70 else Vector2.ZERO)
		var eye: Vector2 = focus+out*(v[5]*1.67 if wide else (5.83 if v[0]==70 else 5.2))
		cam.fov = 70 if wide else 75
		cam.position = MapData.at(eye,2.24)
		cam.look_at(MapData.at(focus,6.27 if wide else 3.27))
		await t._shot("vista_auto_frente%d"%v[0])
		cam.position = MapData.at(focus+u*(8.8 if wide else (-3.82 if v[0]==70 else 3.84))+out*(6.26 if wide else 3.93),1.58)
		cam.look_at(MapData.at(focus,3.8 if wide else 2.26))
		await t._shot("vista_auto_pie%d"%v[0])
	cam.queue_free()

func _corners(t,cam: Camera3D) -> void:
	for v in CORNERS:
		var a := Vector2(v[1],v[2])
		var b := Vector2(v[3],v[4])
		var u := a.direction_to(b)
		var out := Vector2(u.y,-u.x)
		var mid := (a+b)*0.5
		var distance := minf(10.2,v[5]*1.66)
		cam.fov = 77
		cam.position = MapData.at(mid+out*distance-u*0.61,1.88)
		cam.look_at(MapData.at(mid,2.95 if v[0] in [6,38] else 2.04))
		await t._shot("vista_esq_obra%d"%v[0])
		var d := distance
		if v[0]==6:
			d = 4.12
		elif v[0]==38:
			d = 8.53
		cam.fov = 82 if v[0]==6 else 65
		cam.position = MapData.at(mid+out*d,1.98)
		cam.look_at(MapData.at(mid,3.2 if v[0] in [6,38] else 1.96))
		await t._shot("vista_esq_frente%d"%v[0])
		cam.fov = 71
		if v[0] in [61,62]:
			cam.position = MapData.at(Vector2(743.42,-12.58),2.22 if v[0]==61 else 6.72)
			cam.look_at(MapData.at(Vector2(749.02,-17.95),1.85))
		else:
			cam.position = MapData.at(mid+out*d*0.86+u*4.68,1.67)
			cam.look_at(MapData.at(mid,2.52 if v[0]!=58 else 1.65))
		await t._shot("vista_esq_pie%d"%v[0])

const SIX := [
	[40,-435.34,-451.24,-438.71,-443.31,2.4],
	[51,99.38,-679.27,92.85,-677.98,7.3],
	[49,-327.91,-576.99,-328.95,-572.09,4.8],
	[54,676.78,181.85,667.52,179.89,8.2],
	[67,522.54,587.66,528.88,590.01,4.7],
	[39,-333.45,-525.65,-329.93,-521.85,7.2]
]

func _check_north_seam(t,north) -> void:
	var triangles := PackedVector3Array()
	for node in north.find_children("*","MeshInstance3D",true,false):
		var local: Transform3D = north.global_transform.affine_inverse()*node.global_transform
		triangles.append_array(local*node.mesh.get_faces())
	var hits := 0
	for y in [0.23,1.52,2.77,4.6,7.8]:
		for i in 8:
			var start := Vector3(-0.01-0.02*i,north.modules[0][2]+y,0.25)
			for k in range(0,triangles.size(),3):
				if Geometry3D.segment_intersects_triangle(start,start-Vector3.BACK,triangles[k],triangles[k+1],triangles[k+2])!=null:
					hits += 1
					break
	t._check(hits==40,"Sancho north to the pier %d/40"%hits)
	var overlap: Dictionary = t._zfight_scan_obra(north)
	t._check(float(overlap.exact_area)<1.0,"Sancho north overlap %.3f"%overlap.exact_area)

func _check_join(t,world,h) -> void:
	var number: int = h.def.number
	var note := "street join %d "%number
	t._check(h.length>0 and h.length<0.76 and h.pavement==0 and h.pieces.is_empty()
		and h.find_children("*","CollisionShape3D",true,false).is_empty(), note+"visual only")
	var pair: Vector4 = world.StreetFaces.JOINS[number][2]
	t._check(h.spot(0,maxf(0,-h.def.step)).distance_to(Vector2(pair.z,pair.w))<0.001
		and h.spot(h.length,maxf(0,h.def.step)).distance_to(Vector2(pair.x,pair.y))<0.001,note+"alignment")
	var sample := preload("res://scripts/frentes_urbanos.gd").new()
	var isolated = world.get_script().new()
	sample.build(isolated,h.def)
	var triangles := PackedVector3Array()
	t.g.add_child(sample)
	for node in sample.get_children():
		if node is MeshInstance3D:
			triangles.append_array(node.mesh.get_faces())
	if number==97:
		var side := 0
		for i in 8:
			var start := Vector3(-0.2,1.63,0.29+0.061*i)
			for k in range(0,triangles.size(),3):
				if Geometry3D.segment_intersects_triangle(start,start+Vector3.RIGHT,triangles[k],triangles[k+1],triangles[k+2])!=null:
					side += 1
					break
		t._check(side==8,"Valencia return behind the balcony %d/8"%side)
	var overlap: Dictionary = t._zfight_scan_obra(sample)
	t._check(float(overlap.exact_area)<1.0,note+"overlap %.3f"%overlap.exact_area)
	sample.free()
	isolated.free()
	var hits := 0
	for y in [0.19,h.top*0.52,h.top-0.09]:
		for i in 9:
			var start := Vector3((i+0.5)*h.length/9.0,y,0.5)
			for k in range(0,triangles.size(),3):
				if Geometry3D.segment_intersects_triangle(start,start-Vector3.BACK,triangles[k],triangles[k+1],triangles[k+2])!=null:
					hits += 1
					break
	t._check(hits==27,note+"closed %d/27"%hits)

func _garage_checks(t,h) -> void:
	var a := Vector2(-35.79,20.27)
	var b := Vector2(-49.48,19.58)
	var end: Vector2 = h.spot(h.garage_end,0)
	t._check(h.garage_end>h.length and end.distance_to(Geometry2D.get_closest_point_to_segment(end,a,b))<0.001,
		"Cervantes plaster reaches the party wall at "+str(end))
	t._check(h.covered_area>1.5,"Cervantes roof seam covered %.2f m2"%h.covered_area)
	# Test actual rendered triangles across the old opening, independently
	# of physics. A ray against the original collider would miss the defect.
	var heights := [0.36,1.58,3.54,5.51,6.91]
	var hit := 0
	var triangles := PackedVector3Array()
	# Lotes merges the normal instance into its neighbours. Build the
	# same face once without batching to sample it in its own frame.
	var sample := preload("res://scripts/frentes_urbanos.gd").new()
	var isolated = t.g.world.get_script().new()      # (casas.gd's build asks the world for its materials)
	sample.build(isolated,h.def)
	for node in sample.get_children():
		if node is MeshInstance3D:
			triangles.append_array(node.mesh.get_faces())
	sample.free()
	isolated.free()
	for row in heights:
		for i in 12:
			var x := lerpf(h.length,h.garage_end,(i+0.5)/12.0)
			var start := Vector3(x,row,0.5)
			for k in range(0,triangles.size(),3):
				if Geometry3D.segment_intersects_triangle(start,start-Vector3.BACK,triangles[k],triangles[k+1],triangles[k+2])!=null:
					hit += 1
					break
	t._check(hit==heights.size()*12,"Cervantes mesh closes the gap from plinth to eave (%d/60)"%hit)

func _survey_checks(t,g,h) -> void:
	if h.id=="cervantes_pair":
		_garage_checks(t,h)
	if h.id in ["cipreses_ochre","dulcinea_nave"]:
		t._check(h.footprint_area>30.0 and absf(h.covered_area-h.footprint_area)<0.02,
			"fitted roof %s %.2f of %.2f m2"%[h.id,h.covered_area,h.footprint_area])
	if h.PAINT_AREAS.has(h.id):
		var span: Vector2 = h.PAINT_AREAS[h.id]
		var found := 0
		for tag in g.props.tags:
			var at: Vector3 = tag.at
			var local: Vector2 = h._local(Vector2(at.x,at.z))
			if absf(local.y-0.035)>0.005 or local.x<0 or local.x>h.length:
				continue
			found += 1
			var extent: float = tag.room*0.5+0.045
			t._check(local.x-extent>span.x and local.x+extent<span.y,"full paintable width "+h.id)
			var stand: Vector2 = h._local(tag.p)
			t._check(absf(stand.y-1.1)<0.005 and absf(stand.x-local.x)<0.005,"unchanged paint position "+h.id)
		t._check(found==1,"original tag present "+h.id)

func _six(t,cam: Camera3D) -> void:
	for v in SIX:
		var a := Vector2(v[1],v[2])
		var b := Vector2(v[3],v[4])
		var u := a.direction_to(b)
		var out := Vector2(u.y,-u.x)
		var mid := (a+b)*0.5
		var distance := minf(10.2,v[5]*1.66)
		cam.fov = 77
		cam.position = MapData.at(mid+out*distance-u*0.61,1.88)
		cam.look_at(MapData.at(mid,2.95 if v[0]==39 else 2.04))
		await t._shot("vista_seis_obra%d"%v[0])
		cam.fov = 64
		cam.position = MapData.at(mid+out*8.6,17.1)
		cam.look_at(MapData.at(mid-out*2,1.6))
		await t._shot("vista_seis_alta%d"%v[0])
		cam.fov = 70
		var high: bool = v[0] in [39,51]
		var side := 5.3 if v[0] in [39,51,54] else -3.2
		cam.position = MapData.at(mid+out*minf(6.88,distance)+u*side,1.66)
		cam.look_at(MapData.at(mid,3.19 if high else 1.94))
		await t._shot("vista_seis_pie%d"%v[0])

const DISTRICTS := [
	[1,-35.92,20.86,-32.75,25.05,3.1],
	[7,-50.43,-50.16,-56.35,-53.85,2.4],
	[9,87.48,57.25,92.34,58.42,3.7],
	[31,201.29,-521.57,204.85,-526.37,2.4],
	[18,58.38,376.66,59.13,371.96,2.5],
	[21,-452.3,-21.23,-448.04,-21.26,3.3],
	[25,-327.02,-377.51,-331.35,-379.83,3.7],
	[42,-162.69,-603.9,-161.37,-608.56,5.8],
	[43,-161.37,-608.56,-160.15,-612.86,5.8],
	[46,-157.68,-621.57,-156.5,-625.74,5.8],
	[47,-169.05,-627.68,-170.35,-623.26,6.9],
	[32,-548.92,123.76,-546.58,127.59,2.8],
	[33,-554.2,120.77,-548.92,123.76,3.6],
	[36,-602.73,83.54,-598.3,88.22,8.5],
	[37,-607.4,78.62,-602.73,83.54,8.2],
]

func _district_views(t,cam: Camera3D,neighbors: bool) -> void:
	for v in DISTRICTS:
		if neighbors and v[0] not in [1,7,9]:
			continue
		var a := Vector2(v[1],v[2])
		var b := Vector2(v[3],v[4])
		var mid := (a+b)*0.5
		var u := a.direction_to(b)
		var out := Vector2(u.y,-u.x)
		var d := minf(11.9,v[5]*1.52)
		for mode in ["n","o","up"]:
			var pos := mid+out*d-u*0.9
			var target := mid
			var h := 1.87
			var face: Array = preload("res://scripts/frentes_urbanos.gd").FACES.get(Vector4(a.x,a.y,b.x,b.y),[])
			var aim := 3.2 if face.is_empty() else minf(3.2,face[1]*0.49)
			if neighbors:
				aim = 3.2
			cam.fov = 78
			if mode=="o":
				pos = mid+out*minf(7.5,d*0.79)+u*4.1
				h = 3.12
				aim = 2.4
				cam.fov = 74
			elif mode=="up":
				pos = mid+out*6.6+u*1.14
				h = 14.4
				target = mid-out*1.7
				cam.fov = 61
			cam.position = MapData.at(pos,h)
			cam.look_at(MapData.at(target,aim))
			await t._shot(("vista_vec%s%d" if neighbors else "vista_patio%s%d")%[mode,v[0]])
		if neighbors:
			var bend: bool = v[0]==1
			cam.fov = 86 if bend else 80
			var eye := mid+out*5.62+u*3.48 if bend else mid+out*d-u*4.6
			cam.position = MapData.at(eye,4.59 if bend else 1.77)
			cam.look_at(MapData.at(mid+u*2.35,4.72 if bend else 2.34))
			await t._shot("vista_vecc%d"%v[0])

# Match the distance and the higher cornice of the original survey.
const JOIN_CAMERAS := {
	34: [3.01,12.6],
	30: [5.2,6.4],
	69: [3.56,9.6],
	75: [2.64,6.4],
	77: [2.31,6.4],
	97: [2.51,6.4],
	110: [2.62,9.3],
	114: [2.55,9.3],
	115: [5.15,9.4],
	126: [2.73,12.0],
	137: [2.9,6.4],
	140: [2.89,6.4],
	144: [2.35,2.0],
	164: [4.52,4.08],
	168: [4.88,9.4],
	191: [2.87,6.4],
	211: [6.8,6.6],
	220: [2.16,6.4],
	228: [3.99,6.6],
	236: [2.93,9.0],
	247: [4.72,9.0],
	252: [3.31,6.4],
	259: [3.29,9.0],
	261: [4.6,6.4],
	265: [5.24,6.4],
	278: [4.05,6.2],
	281: [3.55,4.0],
	284: [2.46,3.6],
	287: [3.99,6.4],
	289: [4.33,4.0],
	317: [5.16,4.4],
	325: [4.92,4.6],
}

func _gap_views(t,cam: Camera3D) -> void:
	var joins: Dictionary = t.g.world.StreetFaces.JOINS
	if OS.get_cmdline_user_args().has("--junta-sancho"):
		joins = {34: [null,null,Vector4(-135.57,46.23,-135.70,46.22),Vector2(-0.112697,0.993629)]}
	for number in joins:
		var pair: Vector4 = joins[number][2]
		var out: Vector2 = joins[number][3]
		var m := Vector2(pair.x+pair.z,pair.y+pair.w)*0.5
		var offset := Vector2(pair.z-pair.x,pair.w-pair.y).dot(out)
		var along := Vector2(-out.y,out.x)
		var d := clampf(JOIN_CAMERAS[number][0]*1.1,2.95,6.1)
		for mode in ["ahora","alta","oblicua"]:
			if mode=="ahora":
				cam.fov = 70
				cam.position = MapData.at(m+out*d,2.26)
				cam.look_at(MapData.at(m,2.68))
			elif mode=="alta":
				cam.fov = 49
				cam.position = MapData.at(m+out*3.65,JOIN_CAMERAS[number][1]+9.5)
				cam.look_at(MapData.at(m-out*1.24,2.9))
			else:
				cam.fov = 72
				cam.position = MapData.at(m+out*d+along*(2.5 if offset<0 else -2.5),1.69)
				cam.look_at(MapData.at(m,2.47))
			await t._frames(3)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/junta_%s%d.jpg"%[mode,number],0.93)

func _plot_views(t,cam: Camera3D) -> void:
	# Same overhead cameras used to survey the unbuilt plots.
	for row in [[249,376.78,327.57,386.72706,333.74372],[325,-530.02,-314.29,-536.34841,-315.41275]]:
		var mid := Vector2(row[1],row[2])
		var out := mid.direction_to(Vector2(row[3],row[4]))
		cam.fov = 49
		cam.position = MapData.at(mid+out*12,32)
		cam.look_at(MapData.at(mid,1))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/solar_cubierto%d.jpg"%row[0],0.94)

func _check_school(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	var poly: PackedVector2Array = h.def.outline
	t._check(MapData.outlines.has(poly) and MapData.sin_paso.has(poly),"Cervantes | yard excluded from walking routes")
	var hit := 0
	var clear := INF
	var free := 0
	var normal := poly[0].direction_to(poly[1]).orthogonal()*-1
	for i in 80:
		var w := poly[0].lerp(poly[1],(i+0.5)/80.0)
		clear = minf(clear,MapData.road_edge_dist(w))
		# Follow the turn before the projecting wing at the west end.
		var path := w+normal*0.68
		if i>=75:
			path += normal*0.15*(i-74) - poly[0].direction_to(poly[1])*0.13*(i-74)
		if MapData.room_at(path)>0.42 and MapData.road_edge_dist(path)>0.02:
			free += 1
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(w+normal*0.42,1.2),MapData.at(w-normal*0.42,1.2),1)
		if not space.intersect_ray(ray).is_empty() and MapData.room_at(w)<0.035:
			hit += 1
	t._check(clear>1.0 and free==80,"Cervantes | sidewalk %.2f m, %d/80"%[clear,free])
	t._check(hit==80,"Cervantes | fence and gate %d/80"%hit)
	t._check(h.covered_area>520 and h.boxes>420,"Cervantes | school roof and details")
	# Follow the original boundary under the arcade and on to the party wall.
	var wing: Transform2D = h._wing_frame()
	var rail_hits := 0
	var free_walk := 0
	for i in 80:
		var w := wing*Vector2(0.125+0.25*i,0)
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(w+wing.y*0.25,1.25),MapData.at(w-wing.y*0.25,1.25),1)
		if not space.intersect_ray(ray).is_empty() and MapData.room_at(w)<0.12:
			rail_hits += 1
		var point := w+wing.y*0.42
		if MapData.room_at(point)>0.34 and MapData.road_edge_dist(point)>0:
			free_walk += 1
	t._check(rail_hits==80,"Cervantes | side fence to party wall %d/80"%rail_hits)
	t._check(free_walk==80,"Cervantes | walkway along wing %d/80"%free_walk)
	t._check(MapData.outlines.has(h.def.stair) and MapData.sin_paso.has(h.def.stair),"Cervantes | stairs inside fence")
	var garage := wing*Vector2(21.86,0.64)
	t._check(MapData.room_at(garage)>0.59 and not Geometry2D.is_point_in_polygon(garage,h.def.stair),"Cervantes | next garage clear")

func _check_yard(t,h) -> void:
	var yard: PackedVector2Array = h.def.yard
	t._check(yard.size()==8 and MapData.outlines.has(yard) and MapData.sin_paso.has(yard),"Cervantes | rear yard and pedestrian exclusion")
	if yard.is_empty():
		return
	var space = h.get_world_3d().direct_space_state
	var hits := 0
	var free := 0
	var clearance := INF
	for side in 3:
		var dir := yard[side].direction_to(yard[side+1])
		var normal := -dir.orthogonal()
		for i in 40:
			var p := yard[side].lerp(yard[side+1],(i+0.5)/40.0)
			clearance = minf(clearance,MapData.road_edge_dist(p))
			var path := p+normal*0.73
			# The last 0.55 m meets the existing projecting corner. Retain
			# the previous clearance where that wall already narrows the walk.
			var prior := Geometry2D.get_closest_point_to_segment(path,Vector2(-41.96,396.22),Vector2(-37.95,388.99))
			if MapData.room_at(path)>=minf(0.42,path.distance_to(prior)-0.01) and MapData.road_edge_dist(path)>0.02:
				free += 1
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+normal*0.34,1.2),MapData.at(p-normal*0.34,1.2),1)
			if not space.intersect_ray(ray).is_empty() and MapData.room_at(p)<0.035:
				hits += 1
	t._check(clearance>1.1 and free==120,"Cervantes | Las Vinas sidewalk %.2f m, %d/120"%[clearance,free])
	t._check(hits==120,"Cervantes | rear gate and mesh %d/120"%hits)
	t._check(h.covered_area>1000 and h.boxes>1100,"Cervantes | two rows of classrooms and sports equipment")
	var court := Transform2D(h.PITCH_AXIS,-h.PITCH_AXIS.orthogonal(),h.PITCH)
	var pitch := Rect2(-h.HALF_PITCH,2*h.HALF_PITCH)
	var trees := 0
	var clear := true
	for tree in MapData.trees:
		var p := Vector2(tree[0],tree[1])
		if p.distance_squared_to(h.PITCH)<2000 and Geometry2D.is_point_in_polygon(p,yard):
			trees += 1
			if pitch.grow(0.5).has_point(court.affine_inverse()*p):
				clear = false
	t._check(clear and trees==10,"Cervantes | %d trees, all off court"%trees)
	var inside := true
	for s in [-1,1]:
		for j in [-1,1]:
			if not Geometry2D.is_point_in_polygon(court*(h.HALF_PITCH*Vector2(s,j)),yard):
				inside = false
	t._check(inside,"Cervantes | playing lines inside yard")

func _yard_views(t,cam: Camera3D) -> void:
	for v in [
		["izq",-86.05,389.01,2.52,-83.56,377.27,3.36,60.4],
		["medio",-66.61,394.07,2.52,-64.12,382.33,3.36,60.4],
		["puerta",-56.77,396.56,2.52,-53.26,385.08,3.36,60.4],
		["calle",-43.06,400.6,2.52,-53.45,394.6,3.78,60.4],
		["oeste",-95.95,386.69,2.52,-85.35,381.06,3.36,60.4],
		["alto",-39,433,54,-61,368,1,51],
		["pista",-83,376,2.1,-43,382,2,68],
		["aulas",-68,380,3.8,-52,350,2.5,68]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/cole_patio_%s.jpg"%v[0],0.96)

func _school_views(t,cam: Camera3D) -> void:
	for v in [
		["escalera",-58.63,308.56,2.52,-65.51,318.39,3.57,60.4],
		["union",-67.73,304.45,2.52,-63.63,315.73,3.99,60.4],
		["porche",-49.77,313.33,2.52,-61.12,317.24,4.85,60.4],
		["vuelo",-41.25,318.59,2.52,-52.79,321.9,4.21,60.4],
		["calle",-23.96,330.03,2.52,-31.99,338.95,2.52,60.4],
		["giro",-23.96,330.03,2.52,-34.14,323.67,2.52,60.4],
		["puerta",-32.68,324.15,2.52,-39.39,334.10,2.52,60.4],
		["alto",-14,295,46,-41,335,1,51],
		["ala",-53,308,2.3,-55.53,319.73,3.8,62],
		["patio",-19.01,335.83,2.52,-26.72,345.02,2.52,60.4]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/cole_%s.jpg"%v[0],0.96)

func _check_cierre(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	var tag: String = h.def.style
	for ring in h.def.solids:
		var a: Vector2 = ring[0]
		var b: Vector2 = ring[1]
		var n := a.direction_to(b).orthogonal()
		var msg := tag+" "+str(a)
		t._check(MapData.outlines.has(ring) and MapData.sin_paso.has(ring),msg+" private")
		var blocked := 0
		var open := 0
		for j in 64:
			var p := a.lerp(b,(j+0.5)/64.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p-n*0.21,1.1),MapData.at(p+n*0.21,1.1),1)
			if not space.intersect_ray(ray).is_empty():
				blocked += 1
			p = a.move_toward(b,0.65).lerp(b.move_toward(a,0.65),(j+0.5)/64.0)
			ray.from = MapData.at(p-n*0.53,0.62)
			ray.to = MapData.at(p-n*0.53,1.54)
			if space.intersect_ray(ray).is_empty():
				open += 1
		t._check(blocked==64,msg+" solid "+str(blocked))
		t._check(open==64,msg+" outside "+str(open))
	var lane: PackedVector2Array = h.def.lane
	if lane.is_empty():
		# Reproduce the first leg of each walk from the 22-route review.
		var old_walks := {
			"madera":[345.87,-106.04,349.94,-114.55],
			"revoco":[339.01,-105.13,332.35,-85.52],
			"santo":[-238.13,-450.11,-231.84,-467.13],
			"huertos":[-190.82,-461.91,-211.17,-464.87],
			"reja":[-232.13,-406.03,-219.92,-416.76],
			"doble":[-196.13,-370.18,-180.96,-383.13],
			"vina_verja":[-98.13,385.11,-95.91,365.87],
			"cruces_verde":[-94.13,328.87,-81.55,332.2],
			"vinas_sur":[-213.13,351.96,-197.96,330.87],
			"toledillo":[445.87,382.98,462.15,381.87],
			"salud":[555.98,396.87,554.13,411.67],
			"domingo":[-338.13,28.87,-329.99,52.18],
			"isidro":[-481.13,-237.13,-468.18,-234.17],
			"crema":[-192.13,-356.84,-183.99,-360.17]}
		var r: Array = old_walks[tag]
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(Vector2(r[0],r[1]),1.1),
			MapData.at(Vector2(r[2],r[3]),1.1),1)
		var hit: Dictionary = space.intersect_ray(ray)
		var front: PackedVector2Array = h.def.solids[0]
		var pos: Vector3 = hit.get("position",Vector3.ZERO)
		var point := Vector2(pos.x,pos.z)
		t._check(point.distance_to(Geometry2D.get_closest_point_to_segment(point,front[0],front[1]))<0.08,
			tag+" old walk stops at facade "+str(point))
		return
	_check_cc_lane(t,space,tag,lane)

func _check_cc_lane(t,space,tag: String,lane: PackedVector2Array) -> void:
	t._check(not MapData.outlines.has(lane) and not MapData.sin_paso.has(lane)
		and Geometry2D.triangulate_polygon(lane).size()==3*(lane.size()-2),tag+" public lane")
	var paths := []
	if tag=="monjas":
		paths.append([Vector2(-502.94,-423.91),Vector2(-534.76,-425.76),Vector2(-535.13,-426.13)])
		paths.append([Vector2(-502.94,-422.78),Vector2(-524.2,-422.78),Vector2(-535,-422.78)])
	elif tag=="quiebro":
		paths.append([Vector2(173.87,-191.96),Vector2(184.91,-190.56)])
		var old := PhysicsRayQueryParameters3D.create(MapData.at(Vector2(173.87,-191.96),1.1),
			MapData.at(Vector2(187.19,-192.7),1.1),1)
		t._check(not space.intersect_ray(old).is_empty(),"turn stops before weeds")
	elif tag=="clavel":
		for dx in [-1.2,0,1.2]:
			paths.append([Vector2(252+dx,-198),Vector2(234.5+dx,-135)])
	else:
		paths.append([Vector2(-621.5,-534),Vector2(-622.5,-506.4),Vector2(-646,-510),Vector2(-664,-513)])
	var walker := CapsuleShape3D.new()
	walker.radius = 0.38
	walker.height = 1.6
	var cast := PhysicsShapeQueryParameters3D.new()
	cast.shape = walker
	cast.collision_mask = 1
	for path in paths:
		for i in path.size()-1:
			var a: Vector2 = path[i]
			var b: Vector2 = path[i+1]
			var steps := ceili(a.distance_to(b)/0.42)
			var passed := 0
			for j in steps:
				var p := MapData.at(a.lerp(b,float(j)/steps),0.84)
				var q := MapData.at(a.lerp(b,float(j+1)/steps),0.84)
				cast.transform = Transform3D(Basis(),p)
				cast.motion = Vector3.ZERO
				if not space.intersect_shape(cast,1).is_empty():
					break
				cast.motion = q-p
				if space.cast_motion(cast)[0]<0.999:
					break
				passed += 1
			t._check(passed==steps,tag+" walk "+str(a)+" to "+str(b)+" reached "+str(cast.transform.origin))

func _corner_checks(t,world) -> void:
	var faces = world.StreetFaces
	var checked := 0
	for i in MapData.houses.size():
		var h: Dictionary = MapData.houses[i]
		if not faces.REVIEWED_CORNERS.has(h.id):
			continue
		var record: Vector2 = faces.REVIEWED_CORNERS[h.id]
		var axis := Vector2(h.u[0],h.u[1]).normalized()
		var o := Vector2(h.o[0],h.o[1])
		var end := o+axis*float(h.len)
		var corner := o if record.y<0 else end
		var prev := corner+axis*record.y
		var meets := false
		for piece in h.pieces:
			for e in piece.edges:
				var a := Vector2(e[0],e[1])
				var b := Vector2(e[2],e[3])
				if e[4] or not e[5] or minf(a.distance_to(corner),b.distance_to(corner))>0.05:
					continue
				var far := end if record.y<0 else o
				if Geometry2D.get_closest_point_to_segment(far,a,b).distance_to(far)<0.05:
					meets = true
		t._check(meets and h.len<record.x,"front fits edge and meets original corner "+h.id)
		if h.id=="pla_fp16":
			t._check(end.distance_to(Vector2(572.502,36.93))<0.015,"plain wall beyond La Plata stays plain")
		t._check(MapData.road_edge_dist(corner)>MapData.road_edge_dist(prev)+absf(record.y)*0.33,"clearer cross street "+h.id)
		var model = world.casas[i]
		t._check(model.id==h.id and model.o.distance_to(o)<0.01 and model.spot(model.length,0).distance_to(end)<0.05,"built frontage "+h.id)
		if h.id=="rosa_12":
			t._check(MapData.nearest_node(o.lerp(end,0.5))==MapData.nearest_node(prev.lerp(end,0.5)),"Miguel keeps the same pizza delivery stop")
		checked += 1
	t._check(checked==faces.REVIEWED_CORNERS.size(),"all reviewed corners")

func _overhang_views(t,cam: Camera3D) -> void:
	for v in [
		["p39",550.8,36.64,2.38,556.5,33.2,2.62,62],
		["a39",552.32,36.58,16.4,556.8,32.62,2,62],
		["p0",-264.491,-462.32,2.38,-257.955,-464.018,1.804,62],
		["a0",-262.961,-462.068,14.4,-257.481,-464.436,2.0,62],
		["p1",638.194,686.862,2.38,634.999,680.913,3.6,62],
		["a1",638.077,685.315,19.6,634.48,680.551,2.0,62],
		["p2",-380.566,-478.425,2.38,-386.537,-475.271,1.804,62],
		["a2",-382.113,-478.319,14.4,-386.902,-474.755,2.0,62],
		["p3",-687.214,-471.041,2.38,-681.781,-475.051,1.476,62],
		["a3",-685.7,-471.377,13.6,-681.497,-475.616,2.0,62],
		["p4",-538.231,-596.713,2.38,-543.39,-592.355,3.526,62],
		["a4",-539.72,-596.279,18.6,-543.636,-591.773,2.0,62],
		["p5",466.927,275.963,2.38,473.676,276.185,2.542,62],
		["a5",468.323,276.638,16.2,474.249,275.918,2.0,62],
		["p6",-572.587,290.043,2.38,-566.816,286.536,2.624,62],
		["a6",-571.702,288.77,16.4,-566.185,286.487,2.0,62],
		["p7",399.868,315.118,2.38,397.818,308.684,2.296,62],
		["a7",400.037,313.577,15.6,397.374,308.234,2.0,62],
		["p8",-455.986,-337.595,2.38,-461.268,-333.388,2.624,62],
		["a8",-457.486,-337.204,16.4,-461.531,-332.813,2.0,62],
		["p9",-317.632,-602.364,2.38,-323.154,-606.253,1.394,62],
		["a9",-319.154,-602.666,13.4,-323.45,-606.811,2.0,62],
		["p10",96.14,-164.344,2.38,99.97,-169.906,2.624,62],
		["a10",96.426,-165.869,16.4,100.526,-170.209,2.0,62],
		["p11",112.985,162.575,2.38,118.165,166.907,2.214,62],
		["a11",113.669,163.967,15.4,118.781,167.05,2.0,62],
		["p12",-369.199,39.01,2.38,-374.309,34.596,2.624,62],
		["a12",-369.86,37.608,16.4,-374.923,34.443,2.0,62],
		["p13",774.664,-64.113,2.38,779.873,-68.41,2.87,62],
		["a13",776.157,-64.53,17.0,780.126,-68.99,2.0,62],
		["p14",580.124,668.019,2.38,577.798,661.679,2.542,62],
		["a14",580.226,666.471,16.2,577.335,661.248,2.0,62],
		["p15",-405.097,-134.367,2.38,-399.106,-137.483,2.624,62],
		["a15",-403.549,-134.463,16.4,-398.737,-137.997,2.0,62],
		["p16",-538.06,-313.055,2.38,-541.437,-318.904,2.542,62],
		["a16",-538.224,-314.598,16.2,-541.966,-319.25,2.0,62],
		["p17",-718.266,-95.55,2.38,-711.566,-96.394,1.476,62],
		["a17",-716.781,-95.103,13.6,-711.042,-96.748,2.0,62],
		["p18",548.79,36.429,2.38,552.486,42.081,1.394,62],
		["a18",550.092,37.271,13.4,552.556,42.71,2.0,62],
		["p19",-156.381,150.201,2.38,-161.385,154.736,2.624,62],
		["a19",-157.009,151.619,16.4,-161.995,154.903,2.0,62],
		["p20",-623.836,162.164,2.38,-625.446,155.606,1.476,62],
		["a20",-623.563,160.637,13.6,-625.858,155.126,2.0,62],
		["p21",-486.247,26.627,2.38,-480.597,30.326,2.624,62],
		["a21",-485.405,27.93,16.4,-479.968,30.396,2.0,62],
		["p22",119.693,378.008,2.38,125.288,374.227,2.542,62],
		["a22",121.22,377.735,16.2,125.595,373.674,2.0,62],
		["p23",491.993,462.355,2.38,488.636,456.495,3.6,62],
		["a23",491.834,460.812,19.3,488.108,456.148,2.0,62],
		["p24",400.463,311.986,2.38,406.066,308.216,2.624,62],
		["a24",401.99,311.716,16.4,406.374,307.663,2.0,62],
		["p25",-429.901,-68.574,2.38,-423.782,-71.431,3.6,62],
		["a25",-428.883,-69.744,19.3,-423.15,-71.411,2.0,62],
		["p26",-30.548,-209.141,2.38,-29.136,-202.537,2.624,62],
		["a26",-29.636,-207.886,16.4,-29.297,-201.926,2.0,62],
		["p27",309.73,-259.609,2.38,312.57,-253.483,1.476,62],
		["a27",310.897,-258.588,13.6,312.548,-252.851,2.0,62],
		["p28",157.141,-300.167,2.38,163.344,-302.836,1.23,62],
		["a28",158.692,-300.149,13.0,163.749,-303.322,2.0,62],
		["p29",700.972,-189.848,2.38,704.091,-195.838,2.624,62],
		["a29",702.185,-190.815,16.4,704.098,-196.47,2.0,62],
		["p30",504.877,-262.305,2.38,510.302,-266.327,2.624,62],
		["a30",505.641,-263.655,16.4,510.925,-266.433,2.0,62],
		["p31",621.33,303.612,2.38,625.468,308.949,2.706,62],
		["a31",622.696,304.347,16.6,625.588,309.57,2.0,62],
		["p32",-520.256,37.082,2.38,-525.885,33.351,3.6,62],
		["a32",-521.785,36.823,19.3,-526.198,32.802,2.0,62],
		["p33",-338.905,-304.218,2.38,-345.454,-302.571,3.6,62],
		["a33",-340.433,-304.482,19.3,-345.931,-302.156,2.0,62],
		["p34",-3.794,-277.184,2.38,-6.22,-283.486,2.624,62],
		["a34",-3.717,-278.733,16.4,-6.69,-283.91,2.0,62],
		["p35",-781.378,-545.499,2.38,-775.849,-541.623,1.886,62],
		["a35",-779.856,-545.201,14.6,-775.551,-541.065,2.0,62],
		["p36",174.111,19.105,2.38,170.69,24.927,1.394,62],
		["a36",173.936,20.646,13.4,170.158,25.269,2.0,62],
		["p37",212.493,-209.771,2.38,218.469,-212.916,1.558,62],
		["a37",214.041,-209.875,13.8,218.836,-213.431,2.0,62],
		["p38",354.406,24.556,2.38,360.149,21.004,2.624,62],
		["a38",355.942,24.345,16.4,360.479,20.464,2.0,62]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/saliente_%s.jpg"%v[0],0.96)

func _corner_views(t,cam: Camera3D) -> void:
	for v in [
		["isidro",-474.66,-220.95,35,-474.66,-235.65,0,59],
		["esq",-484,-220.8,2.1,-477.6,-226.68,2.52,64],
		["rosa",-474,-216.9,2.08,-479.38,-226.1,2.8,60],
		["via",-98.13,385.11,1.96,-95.91,365.87,1.72,62],
		["solar",-98.3,388.6,2.28,-98.6,381.74,1.89,59],
		["giro",-110.2,386.45,2.1,-102,378.57,1.6,60],
		["lateral",-106.3,369.8,2.3,-102.7,375.6,1.9,64],
		["alto",-97.02,390.19,35,-97.02,375.49,0,59],
		["pista",-65.4,378.2,32,-85,373,0,60],
		["vuelta",-89,390,2.1,-105.4,380.4,1.7,61],
		["trc",-98.4,328.89,2.08,-93.75,328.38,1.48,62],
		["puerta",-98,325.7,1.92,-93.3,326.8,1.62,67],
		["calle",-98,332.2,2.1,-93,325.8,1.9,64],
		["patio",-85.62,346.72,35,-85.62,332.02,0,59],
		["e12",-369.982,36.834,21.3,-373.996,40.424,1.8,59],
		["f12",-370.144,35.51,3.8,-373.381,42.115,2.8,59],
		["e13",-550.726,41.776,18.4,-548.406,46.636,1.8,59],
		["f13",-552.042,41.561,3.8,-546.61,46.519,2.8,59],
		["e14",563.227,6.032,18.4,564.677,11.218,1.8,59],
		["f14",561.966,5.594,3.8,566.467,11.412,2.8,59],
		["e0",-484.789,-222.748,18.4,-479.306,-224.732,1.8,59],
		["f0",-485.334,-221.53,3.8,-479.152,-225.517,2.8,59],
		["e1",-442.27,-424.02,18.2,-443.554,-429.708,1.8,59],
		["f1",-441.129,-423.328,3.8,-444.313,-429.958,2.8,59],
		["e2",175.878,-22.536,18.4,170.417,-20.493,1.8,59],
		["f2",176.409,-23.76,3.8,170.272,-19.707,2.8,59],
		["e3",-326.534,195.796,18.4,-322.042,192.078,1.8,59],
		["f3",-326.635,197.126,3.8,-322.162,191.287,2.8,59],
		["e4",-31.378,-208.809,21.3,-37.146,-207.951,1.8,59],
		["f4",-30.603,-209.895,3.8,-37.452,-207.212,2.8,59],
		["e5",-431.404,-317.27,18.4,-437.164,-318.176,1.8,59],
		["f5",-430.34,-318.075,3.8,-437.677,-317.562,2.8,59],
		["e6",-403.913,-134.036,18.4,-402.367,-128.414,1.8,59],
		["f6",-405.084,-134.674,3.8,-401.597,-128.199,2.8,59],
		["e7",112.455,162.763,18.4,117.41,159.689,1.8,59],
		["f7",112.174,164.067,3.8,117.398,158.889,2.8,59],
		["e8",-100.865,199.516,18.4,-95.462,197.324,1.8,59],
		["f8",-101.362,200.754,3.8,-95.338,196.534,2.8,59],
		["e9",192.442,-144.771,15.6,187.062,-142.521,1.8,59],
		["f9",192.926,-146.014,3.8,186.947,-141.729,2.8,59],
		["e10",224.433,394.941,18.2,226.303,400.464,1.8,59],
		["f10",223.227,394.372,3.8,227.085,400.634,2.8,59],
		["e11",473.379,241.376,18.2,477.469,245.532,1.8,59],
		["f11",472.045,241.389,3.8,478.247,245.344,2.8,59]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/esquina_%s.jpg"%v[0],0.96)

func _lindes_views(t,cam: Camera3D) -> void:
	for v in [
		["tra",174.4,-192.45,1.96,186.25,-190.32,1.72,54],
		["tg",181,-191.7,1.86,186,-190.4,1.65,60],
		["tc",190.7,-214.2,1.9,190.4,-206,1.6,63],
		["ta",181,-176,31,184,-195,0,60],
		["mon",-502.94,-423.91,1.96,-525,-422.93,1.5,62],
		["mt",-534.7,-423.48,2,-516.1,-423.05,1.36,62],
		["ma",-519.03,-410.32,35,-519.03,-425.02,0,59],
		["vi",-213.13,351.96,1.96,-210,346.7,1.72,62],
		["vg",-222.1,347.1,2.1,-220,346.1,1.6,65],
		["vs",-209.1,355.4,2.15,-221,346,1.7,60],
		["va",-212,368,34,-214,346,0,60],
		["si",445.87,382.98,1.96,453.3,380.4,1.47,62],
		["sg",446.3,385.5,1.9,450.2,382.8,1.42,61],
		["ss",450.1,375,2,450,385,1.36,65],
		["sa",454.01,397.12,35,454.01,382.42,0,59],
		["sal",555.4,393.6,1.96,553,398.3,1.56,62],
		["sp",550,392,2,555.7,398.9,1.66,65],
		["sl",551,383,26,554,402,0,59],
		["do",-339,25,2.1,-338,30,1.64,63],
		["dp",-344.7,28,2.2,-336,29.3,1.73,63],
		["da",-334,10,31,-335,37,0,60],
		["is",-481.7,-237.95,1.99,-476.8,-236.8,1.64,62],
		["ip",-483.8,-231.9,2.2,-476.32,-237.5,1.74,63],
		["ia",-474.66,-220.95,35,-474.66,-235.65,0,59]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/linde_%s.jpg"%v[0],0.96)

func _cierres_views(t,cam: Camera3D) -> void:
	for v in [
		["sr27",345,-105,1.9,346.2,-110,1.68,57],
		["sr26",339,-108,1.9,337.8,-103.7,1.68,56],
		["san",341,-106,29,341,-105,0,60],
		["turn",-237.3,-447.2,1.92,-237,-452,1.58,53],
		["santoa",-234.99,-443.92,35,-234.99,-458.62,0,59],
		["santof",-241.3,-448.1,1.93,-238.8,-452.4,1.68,60],
		["sur",235.5,-135.4,1.92,242,-159,1.85,62],
		["fondo",-665.1,-513.64,1.96,-665.5,-510.4,1.72,68],
		["huer",-187.9,-462.6,1.94,-195,-463,1.68,52],
		["ar1",-234.3,-404.5,2,-229.45,-409,1.6,54],
		["ar2",-199.5,-366,1.95,-193,-369.4,1.6,55],
		["ar3",-192,-357,1.95,-187.8,-359,1.6,58],
		["ar4",-196.8,-360,2,-193,-370,1.75,60],
		["cl0",253,-199,2.1,237,-146,1.85,62],
		["cl1",248.96,-184.76,2.25,238,-149,2,58],
		["cl2",237,-137,2.1,244,-162,1.88,60],
		["cl3",234.21,-138.36,2.3,219,-147,1.85,61],
		["cl4",238.28,-150.91,2.35,249,-188,2,57],
		["cl5",276.64,-190.06,2.15,281,-184,1.9,62],
		["cl6",210,-144,2.22,213,-151,1.6,61],
		["cl7",247,-137,62,244,-168,0,61],
		["cl8",260,-199,42,242,-165,0,55],
		["cl9",243.71,-167.32,1.98,237,-157,1.7,59],
		["ci0",-621,-535,2.1,-623,-507,1.75,58],
		["ci1",-622,-521,1.98,-623,-506,1.8,58],
		["ci2",-623,-506,1.86,-649,-510,1.82,60],
		["ci3",-647,-510,1.95,-670,-513,1.7,60],
		["ci4",-664,-513,1.88,-637,-508,1.68,62],
		["ci5",-645,-494,48,-645,-518,0,54],
		["ci6",-698,-527,2,-696,-514,1.65,60],
		["ci7",-708,-540,17,-697,-517,0,57],
		["ci8",-671,-568,80,-668,-519,0,60]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/cierres_%s.jpg"%v[0],0.96)

func _check_tvinas(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	var lane: PackedVector2Array = h.def.lane
	t._check(not MapData.outlines.has(lane) and not MapData.sin_paso.has(lane)
		and Geometry2D.triangulate_polygon(lane).size()==3*(lane.size()-2),"Viñas | public alley")
	t._check(h.def.courts.size()==2,"Viñas | two separate yards")
	for poly in h.def.courts:
		t._check(MapData.outlines.has(poly) and MapData.sin_paso.has(poly)
			and Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2),"Viñas | private yard")
	for i in 4:
		var a: Vector2 = h.TV_EDGE[i]
		var b: Vector2 = h.TV_EDGE[i+1]
		var n := a.direction_to(b).orthogonal()
		var blocked := 0
		var open := 0
		for j in 96:
			var p := a.lerp(b,(j+0.5)/96.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.22,1.1),MapData.at(p-n*0.22,1.1),1)
			if not space.intersect_ray(ray).is_empty():
				blocked += 1
			var foot := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.42,0.7),MapData.at(p+n*1.1,0.7),1)
			if space.intersect_ray(foot).is_empty() and (i<2 or MapData.road_edge_dist(p)>1.16):
				open += 1
		t._check(blocked==96,"Viñas | solid front %d, %d/96"%[i,blocked])
		t._check(open==96,"Viñas | pavement %d, %d/96"%[i,open])
	# Sweep across every join too, including the two seams at the garage.
	for ring in h.def.links:
		t._check(MapData.outlines.has(ring) and MapData.sin_paso.has(ring)
			and Geometry2D.triangulate_polygon(ring).size()==6,"Viñas | closed side building "+str(ring[0]))
	for i in 4:
		var a: Vector2 = h.TV_LANE[i]
		var b: Vector2 = h.TV_LANE[i+1]
		var n := a.direction_to(b).orthogonal()
		var hits := 0
		for j in 100:
			var p := a.lerp(b,(j+0.5)/100.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.49,0.8),MapData.at(p-n*0.49,0.8),1)
			if not space.intersect_ray(ray).is_empty():
				hits += 1
		t._check(hits==100,"Viñas | alley side %d, %d/100"%[i,hits])
	for pair in [[Vector2(-166.9,312),Vector2(-187.7,303.8)],[Vector2(-166.9,313),Vector2(-187.6,304)],
			[Vector2(-168.8,310),Vector2(-186.8,301.1)],[Vector2(-168.94,316.9),Vector2(-175.73,338.1)]]:
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(pair[0],0.79),MapData.at(pair[1],0.79),1)
		t._check(space.intersect_ray(ray).is_empty(),"Viñas | lane and entrances "+str(pair[0]))

func _tvinas_views(t,cam: Camera3D) -> void:
	for v in [
		["tvn0",-156.06,288.89,2.52,-167.47,285.18,2.1,60.4],
		["tvn1",-156.06,288.89,2.52,-164.4,297.52,2.1,60.4],
		["tvn3",-159.02,298.97,2.52,-170.43,295.26,2.1,60.4],
		["tvn4",-159.02,298.97,2.52,-166.89,308.03,2.1,60.4],
		["tvn6",-181.05,304.19,2.52,-185.35,315.39,2.1,60.4],
		["tvn9",-173.41,308.32,2.52,-178.48,319.2,2.1,60.4],
		["tvn10",-173.41,308.32,2.52,-183.36,301.61,2.1,60.4],
		["tvn11",-173.41,308.32,2.52,-162.53,313.39,2.1,60.4],
		["tvn12",-162.2,309.24,2.52,-173.61,305.53,2.1,60.4],
		["tvn13",-162.2,309.24,2.52,-170.83,317.58,2.1,60.4],
		["tvn14",-162.2,309.24,2.52,-165.51,297.7,2.1,60.4],
		["tvn15",-165.97,318.93,2.52,-177.38,315.22,2.1,60.4],
		["tvn16",-165.97,318.93,2.52,-177.25,323.03,2.1,60.4],
		["tvn17",-165.97,318.93,2.52,-171.42,308.24,2.1,60.4],
		["tvn18",-169.12,328.45,2.52,-180.53,324.74,2.1,60.4],
		["tvn19",-169.12,328.45,2.52,-173.03,317.1,2.1,60.4],
		["tvn20",-169.12,328.45,2.52,-179.3,334.81,2.1,60.4],
		["tvn21",-172.05,338.53,2.52,-183.46,334.82,2.1,60.4],
		["tvn22",-172.05,338.53,2.52,-176.93,327.57,2.1,60.4],
		["tvn24",-174.92,347.41,2.52,-186.33,343.7,2.1,60.4],
		["tvn25",-174.92,347.41,2.52,-178.43,335.93,2.1,60.4],
		["tvna",-181,331,54,-181,319,0,49],
		["tvnb",-149,334,22,-177,318,0,50],
		["tvnc",-159,293,25,-177,320,0,53],
		["tvnd",-171,312,2,-187,305,2,55],
		["tvne",-182,306,2,-166,314,2,53],
		["tvnf",-164.7,315,2,-173,329,1.9,55],
		["tvng",-171.4,336,2,-173,325,1.9,55],
		["tvni",-170,326,2.1,-178,330,1.85,56],
		["tvnj",-165,314,2.2,-173,313,2,58],
		["tvnk",-180,321,42,-180,320,0,56],
		["tvnl",-158,303,12,-176,312,0,52],
		["tvnm",-170,329,2.2,-170,312,2,52],
		["tvnn",-193,344,32,-179,319,0,52],
		["tvno",-176.6,314,22,-177.5,304,0,52],
		["tvnp",-175.3,310.3,1.8,-177.5,304.5,2.4,64]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/travesia_%s.jpg"%v[0],0.96)

func _check_cipreses(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	t._check(h.def.courts.size()==4 and h.def.parts.size()==7,"Cipreses | courts and depot")
	t._check(not MapData.sin_paso.has(h.def.cleared),"Cipreses | loading area open")
	for i in 4:
		var poly: PackedVector2Array = h.def.courts[i]
		t._check(MapData.outlines.has(poly) and MapData.sin_paso.has(poly)
			and Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2),"Cipreses | private court "+str(i))
		var a: Vector2 = h.CIP_EDGE[i]
		var b: Vector2 = h.CIP_EDGE[i+1]
		var n := a.direction_to(b).orthogonal()
		var blocked := 0
		var open := 0
		for j in 96:
			var p := a.lerp(b,(j+0.5)/96.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.2,1.14),MapData.at(p-n*0.2,1.14),1)
			if not space.intersect_ray(ray).is_empty():
				blocked += 1
			var foot := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.43,0.65),MapData.at(p+n*1.13,0.65),1)
			if space.intersect_ray(foot).is_empty() and MapData.road_edge_dist(p)>1.38:
				open += 1
		t._check(blocked==96,"Cipreses | solid front %d, %d/96"%[i,blocked])
		t._check(open==96,"Cipreses | pavement %d, %d/96"%[i,open])
	for ring in h.def.parts:
		var p: Vector2 = ring[0].lerp(ring[2],0.5)
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(p,2.4),MapData.at(p,0.12),1)
		t._check(not space.intersect_ray(ray).is_empty() and MapData.sin_paso.has(ring)
			and MapData.road_edge_dist(p)>1.25,"Cipreses | stock kept off street "+str(p))
	for pair in [[Vector2(84.8,2),Vector2(85.6,23.3)],[Vector2(-18.2,3),Vector2(-18.2,19)],
			[Vector2(7,3),Vector2(7,25)],[Vector2(-40,4.52),Vector2(70,4.52)],
			[Vector2(74.1,3.55),Vector2(81.8,3.55)]]:
		var a: Vector2 = h._cip_point(pair[0].x,pair[0].y)
		var b: Vector2 = h._cip_point(pair[1].x,pair[1].y)
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(a,0.79),MapData.at(b,0.79),1)
		t._check(space.intersect_ray(ray).is_empty(),"Cipreses | lane, loading and garage "+str(pair[0]))

func _cipreses_views(t,cam: Camera3D) -> void:
	for v in [
		["cip0",-728.12,-548.25,2.52,-729.37,-536.32,2.1,60.4],
		["cip2",-717.96,-547.09,2.52,-719.21,-535.16,2.1,60.4],
		["cip6",-697.64,-544.89,2.52,-698.89,-532.96,2.1,60.4],
		["cip1",-728.12,-548.25,2.52,-719.34,-540.07,2.1,60.4],
		["cip4",-707.76,-546,2.52,-709.01,-534.07,2.1,60.4],
		["cip5",-707.76,-546,2.52,-698.98,-537.82,2.1,60.4],
		["cip8",-687.66,-543.88,2.52,-688.91,-531.95,2.1,60.4],
		["cip9",-687.66,-543.88,2.52,-678.88,-535.7,2.1,60.4],
		["cip10",-677.7,-543,2.52,-678.95,-531.07,2.1,60.4],
		["cip11",-677.7,-543,2.52,-668.92,-534.82,2.1,60.4],
		["cip12",-667.69,-542.38,2.52,-668.94,-530.45,2.1,60.4],
		["cip13",-667.69,-542.38,2.52,-658.91,-534.2,2.1,60.4],
		["cip14",-657.67,-540.93,2.52,-658.92,-529,2.1,60.4],
		["cip15",-657.67,-540.93,2.52,-667.73,-534.39,2.1,60.4],
		["cip16",-647.52,-539.57,2.52,-648.77,-527.64,2.1,60.4],
		["cip17",-647.52,-539.57,2.52,-657.58,-533.03,2.1,60.4],
		["cip18",-637.36,-538.59,2.52,-638.61,-526.66,2.1,60.4],
		["cip19",-637.36,-538.59,2.52,-647.42,-532.05,2.1,60.4],
		["cip20",-627.3,-537.75,2.52,-628.55,-525.82,2.1,60.4],
		["cip21",-627.3,-537.75,2.52,-637.36,-531.21,2.1,60.4],
		["cip22",-623.15,-537.04,2.52,-624.4,-525.11,2.1,60.4],
		["cip25",-613.18,-535.74,2.52,-623.24,-529.2,2.1,60.4],
		["cipa",-665,-549,65,-665,-526,0,49],
		["cipb",-687,-558,22,-669,-530,0,49],
		["cipc",-619,-558,26,-659,-531,0,51],
		["cipd",-698,-544,4,-661,-533,2,43],
		["cipe",-625,-536,3,-652,-534,2,52],
		["cipg",-663,-544,2,-674,-536,1.9,57],
		["cipi",-678,-543,2.1,-669,-535,2,55],
		["cipj",-694,-549,34,-702,-528,0,60],
		["cipk",-668,-535,62,-668,-531,0,55],
		["cipl",-642,-540,2.2,-634,-532,2.2,51],
		["cipm",-644,-546,17,-640,-526,1,54]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/tapias_%s.jpg"%v[0],0.96)

func _check_vista_alegre(t,g) -> void:
	var v = g.world.StreetFaces.VistaAlegre
	var out_ok := true
	for i in range(v.MOUTH,v.FIRST):
		out_ok = out_ok and MapData.drivable(MapData.seg_between(i+1,i)) and g.traffic.one_way_ok(i+1,i) and not g.traffic.one_way_ok(i,i+1)
	t._check(out_ok and MapData.one_way_says(301,300)==0,"Vista Alegre | last block exit only")
	var way := [296,590,591,2258,2257,1298,1297,1296,3203,1310,3200,3201,3202,300]
	var unavailable := []
	for i in way.size()-1:
		var s = MapData.seg_between(way[i],way[i+1])
		if s==null or not MapData.drivable(s) or not g.traffic.one_way_ok(way[i],way[i+1]):
			unavailable.append(way[i])
	t._check(unavailable.is_empty(),"Vista Alegre | inbound access via Rafael Alberti, blocked links "+str(unavailable))
	# The survey starts at the title, before the first normal traffic tick.
	g.semaforos.tick(0.0)
	var lights = g.traffic.lights
	t._check(lights!=null,"Vista Alegre | traffic controller registered")
	if lights==null:
		return
	var driver := {"a":298,"b":297}
	var nose := 2.0
	var near: Vector2 = v.street(v.LINE+nose+0.22,-1.05)
	for lap in 2:
		driver.a = 298
		driver.b = 297
		var approach: float = lights.gap(driver,v.street(26.0,-1.05),nose,9.0)
		driver.a = 297
		driver.b = 296
		var gap: float = lights.gap(driver,near,nose,2.1)
		lights.held(driver,0.5)
		var waited: bool = lights.gap(driver,near,nose,0.0)>=0
		lights.held(driver,0.72)
		t._check(approach>15 and absf(gap-0.22)<0.01 and waited and lights.gap(driver,near,nose,0.0)<0,
			"Vista Alegre | approach, full stop and release, lap "+str(lap+1))
	t._check(lights.gap({"a":296,"b":590},v.road(1.0,1.0),nose,8.0)<0,"Vista Alegre | no stop on highway")
	var layout: Dictionary = v.plan()
	for row in layout.signs:
		var found := 0
		for mast in g.world.senales_urbanas.posts:
			if Vector2(mast.position.x,mast.position.z).distance_to(row[0])<0.08 and mast.get_meta("panel")==row[2] and Vector2(sin(mast.rotation.y),cos(mast.rotation.y)).dot(row[1])>0.99:
				found += 1
		t._check(found==1,"Vista Alegre | facing "+row[2])
	var planted := 0
	for tree in g.world.tree_info:
		var p: Vector2 = tree.p
		if p.distance_squared_to(v.O)>80*80:
			continue
		for row in layout.grove:
			if p.distance_to(Vector2(row[0],row[1]))<0.04:
				planted += 1
	t._check(planted==layout.grove.size(),"Vista Alegre | trees on site "+str(planted))
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = survey._player_shape()
	var space = g.world.get_world_3d().direct_space_state
	cast.collision_mask = 1|8|16
	for sign_side: int in [-1,1]:
		var blocked := []
		for i in 121:
			var p: Vector2 = v.street(7.5+i*0.2,sign_side*4.34)
			cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
			if not space.intersect_shape(cast,1).is_empty():
				blocked.append(p)
		t._check(blocked.is_empty(),"Vista Alegre | pavement %d obstacles %s" % [sign_side,blocked])
	for area in [[15,8.32,true],[19,-7.41,true],[28,-7.41,false]]:
		var p: Vector2 = v.road(area[0],area[1])
		cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
		t._check(space.intersect_shape(cast,1).is_empty()!=area[2],"Vista Alegre | rail or gap "+str(area))

func _check_tanda3(t,g,survey) -> void:
	var space = g.world.get_world_3d().direct_space_state
	var cast = survey._player_shape()
	for plot in g.world.StreetFaces.Cerradas.corner_plans():
		var ring: PackedVector2Array = plot.outline
		t._check(MapData.outlines.count(ring)==1 and MapData.sin_paso.has(ring),plot.id+" | closed plot")
		for i in ring.size():
			var a := ring[i]
			var b := ring[(i+1)%ring.size()]
			var gaps := []
			for j in 41:
				cast.transform = Transform3D(Basis(),MapData.at(a.lerp(b,j/40.0),0.84))
				if space.intersect_shape(cast,1).is_empty():
					gaps.append(j)
			t._check(gaps.is_empty(),"%s | wall %s gaps %s" % [plot.id,a,gaps])
	# These two old survey lines entered private lots. Check the first
	# contact at the street, independently of props or the walls behind.
	for run in [
			[[-274.989,119.122],[-270.772,118.185],[-264.572,108.885]],
			[[658.538,-66.297],[654.312,-67.193],[643.152,-58.513]]]:
		var hit: float = survey._walk(space,cast,run)
		t._check(hit>2.0 and hit<4.3,"Tanda 3 | closed facade from "+str(run[0])+" at "+str(hit))
	cast.collision_mask = 1|8|16
	for run in [
			[[-272.4,116.3],[-271.7,120.99],[-264.1,120.41]],
			[[649.1,-75.5],[656.63,-73.25],[653.74,-58.8]]]:
		survey.pavements.append(["tanda3",run])
		var blocked: float = survey._walk(space,cast,run)
		t._check(blocked<0,"Tanda 3 | walk from "+str(run[0])+" blocked at "+str(blocked))

func _check_tanda2(t,g,survey) -> void:
	var space = g.world.get_world_3d().direct_space_state
	var cast = survey._player_shape()
	var join: Vector2 = g.world.StreetFaces.Esquinas.Survey.MONJAS_JOIN
	t._check(MapData.houses.any(func(h): return h.id=="cip_m119" and Vector2(h.o[0],h.o[1]).distance_to(join)<0.02),"Monjas | old roof ends against upper floor")
	for plot in g.world.StreetFaces.Esquinas.second_plans():
		var p: PackedVector2Array = plot.outline
		t._check(MapData.outlines.count(p)==1 and MapData.sin_paso.has(p),plot.id+" | closed plot")
		var n: int = {"monjas_porche":3,"juan_cocheras":2,"lindero_consuegra":1}[plot.id]
		for i in n:
			var out := -p[i].direction_to(p[i+1]).orthogonal()
			cast.collision_mask = 1
			var holes := []
			for j in 51:
				var pos := p[i].lerp(p[i+1],j/50.0)+out*0.085
				cast.transform = Transform3D(Basis(),MapData.at(pos,0.84))
				if space.intersect_shape(cast,1).is_empty():
					holes.append(j)
			t._check(holes.is_empty(),"%s | wall %d gaps %s" % [plot.id,i,holes])
		for row in plot.grove:
			var pos := Vector2(row[0],row[1])
			t._check(g.world.tree_info.any(func(tree): return tree.p.distance_to(pos)<0.05),"Consuegra | tree on sidewalk "+str(pos))
	cast.collision_mask = 1|8|16
	for run in [
			[Vector2(-526.21,-504.47),Vector2(-528.53,-516.03),Vector2(-532.77,-519.3),Vector2(-534.9,-519.85)],
			[Vector2(467.18,-62.41),Vector2(468.98,-71.55),Vector2(459.16,-76.38)],
			[Vector2(-531.0,-600.49),Vector2(-505,-596.88)],
			[Vector2(-530,-603),Vector2(-519,-608),Vector2(-509,-604)]]:
		var path := []
		for pt in run:
			path.append(survey._point(pt))
		survey.pavements.append(["tanda2",path])
		var blocked: float = survey._walk(space,cast,path)
		t._check(blocked<0,"Tanda 2 | walk from "+str(run[0])+" blocked at "+str(blocked))

func _check_tanda1(t,g,survey) -> void:
	var space = g.world.get_world_3d().direct_space_state
	var cast = survey._player_shape()
	for plot in g.world.StreetFaces.Esquinas.plans():
		var p: PackedVector2Array = plot.outline
		var n: int = {"patio_florido":2,"lepanto_paz":3,"tapia_cristo":4}[plot.id]
		t._check(MapData.outlines.count(p)==1 and MapData.sin_paso.has(p),plot.id+" | closed private plot")
		for row in plot.signs:
			var found := 0
			for mast in g.world.senales_urbanas.posts:
				if Vector2(mast.position.x,mast.position.z).distance_to(row[0])<0.08 and mast.get_meta("panel")==row[2] and Vector2(sin(mast.rotation.y),cos(mast.rotation.y)).dot(row[1].normalized())>0.99:
					found += 1
			t._check(found==1 and MapData.road_edge_dist(row[0])>0.23,plot.id+" | one post on pavement "+row[2])
		var corner = g.world.StreetFaces.Esquinas.Survey
		if plot.id=="lepanto_paz":
			var wall: Vector2 = corner.LE_FRONT.direction_to(p[0])
			t._check(absf(wall.cross(p[0].direction_to(p[1])))<0.01,"Lepanto | neighbour flush with terrace")
			for model in g.world.casas:
				if model.id=="dja_l13":
					t._check(model.spot(model.length,0).distance_to(corner.LE_FRONT)<0.05,"Lepanto | Don Juan front ends on new corner")
					break
			p = p.slice(0,n+1)
			p.insert(0,corner.LE_FRONT+wall*2.35)
			n += 1
		if plot.id=="tapia_cristo":
			t._check(absf(p[3].direction_to(p[4]).cross(p[4].direction_to(corner.CR_SIDE)))<0.03,"Cristo | house in line with boundary")
			p = p.slice(0,n+1)
			p.append(corner.CR_SIDE)
			p.append(corner.CR_FRONT)
			p.append(corner.CR_FRONT.move_toward(corner.CR_NEIGHBOR,2.0))
			n += 3
		var path := []
		for i in n:
			var axis := p[i].direction_to(p[i+1])
			var out := -axis.orthogonal()
			var gaps := []
			cast.collision_mask = 1
			for j in 51:
				var pos := p[i].lerp(p[i+1],j/50.0)+out*0.095
				cast.transform = Transform3D(Basis(),MapData.at(pos,0.84))
				if space.intersect_shape(cast,1).is_empty():
					gaps.append(j)
			t._check(gaps.is_empty(),"%s | wall %d gaps %s" % [plot.id,i,gaps])
			# Round the corner and continue on the next stretch without
			# clipping the wall or having to go round a post via the road.
			if i==0:
				path.append(survey._point(p[i]+axis*0.67+out*0.69))
			else:
				var prev := -p[i-1].direction_to(p[i]).orthogonal()
				path.append(survey._point(p[i]+(prev+out)*0.69/(1+prev.dot(out))))
			if i==n-1:
				path.append(survey._point(p[i+1]-axis*0.67+out*0.69))
		cast.collision_mask = 1|8|16
		survey.pavements.append(["tanda1",path])
		var blocked: float = survey._walk(space,cast,path)
		t._check(blocked<0,plot.id+" | pavement, blocked at "+str(blocked))
		for pos in path:
			t._check(MapData.road_edge_dist(Vector2(pos[0],pos[1]))>0.37,plot.id+" | pavement width "+str(pos))

func _check_aspas(t,g) -> void:
	var model = null
	for h in g.world.casas:
		if h.id=="cip_x2":
			model = h
			break
	t._check(model!=null,"Aspas | corner house present")
	if model==null:
		return
	var signs := []
	for label in model.find_children("*","Label3D",true,false):
		signs.append(label.text.replace(" ",""))
	t._check(signs.has("ASESORÍALASASPAS") and signs.has("9"),"Aspas | office and portal")
	var ring := PackedVector2Array()
	for v in model.pieces[0].ring:
		ring.append(model.spot(v.x,v.y))
	var space = g.world.get_world_3d().direct_space_state
	var cast = preload("res://scripts/prueba_manzanas.gd").new()._player_shape()
	# Walk along both streets and across the mouth of the recess. The
	# closed office door itself is one metre further back than the rail.
	for edge in [[3,2],[2,1],[1,0],[0,14],[14,13],[16,15]]:
		var a := ring[edge[0]]
		var b := ring[edge[1]]
		var out := -a.direction_to(b).orthogonal()
		for wall in [false,true]:
			if (wall and edge[0]==0) or (not wall and edge[0]==16):
				continue
			var failed := []
			cast.collision_mask = 1 if wall else (1|8|16)
			for i in 41:
				var p := a.lerp(b,i/40.0)+out*(0.09 if wall else 0.69)
				cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
				if space.intersect_shape(cast,1).is_empty()==wall:
					failed.append(i)
			t._check(failed.is_empty(),"Aspas | %s %d gaps or obstructions %s" % ["facade" if wall else "walk",edge[0],failed])

func _check_esquina_palma(t,g) -> void:
	var layout = g.world.StreetFaces.Oliva
	var ring := PackedVector2Array(layout.HOUSE)
	t._check(MapData.outlines.count(ring)==1,"Palma | a single footprint at the corner")
	var space = g.world.get_world_3d().direct_space_state
	var survey = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = survey._player_shape()
	# Include the ends of the walls in the collision check.
	for i in 2:
		var a := ring[i]
		var b := ring[i+1]
		var out := -a.direction_to(b).orthogonal()
		var gaps := []
		for j in 41:
			var p := a.lerp(b,j/40.0)+out*0.09
			cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
			if space.intersect_shape(cast,1).is_empty():
				gaps.append(p)
		t._check(gaps.is_empty(),"Palma | wall %d gaps %s" % [i,gaps])
	# Come down off the high walk. Round the tree on the house side, then
	# follow the turn around the projecting corner of Palma 18 to its door.
	var path := PackedVector2Array([layout.at(-15.55,5.86),layout.at(-11.50,5.86),
		Vector2(-166.85,-143.29),Vector2(-166.55,-142.68),Vector2(-166.10,-142.35),
		Vector2(-159.23,-137.93),Vector2(-158.38,-136.50),Vector2(-157.93,-135.97),
		Vector2(-155.54,-134.72)])
	cast.collision_mask = 1|8|16
	for i in path.size()-1:
		var a := path[i]
		var b := path[i+1]
		var n := ceili(a.distance_to(b)/0.14)
		var hits := []
		for j in n+1:
			var p := a.lerp(b,float(j)/n)
			cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
			if space.intersect_shape(cast,1).is_empty():
				continue
			hits.append(p)
		t._check(hits.is_empty(),"Palma | walk %d blocked %s" % [i,hits])

func _check_oliva(t,g) -> void:
	var world = g.world
	var layout = world.StreetFaces.Oliva
	var count := 0
	var high := 0
	var cells := {}
	var first := -1
	for i in world.tree_info.size():
		var tree: Dictionary = world.tree_info[i]
		var p: Vector2 = tree.p
		if tree.kind!=4 or p.distance_to(layout.O)>50:
			continue
		if first<0:
			first = i
		count += 1
		cells[tree.lm] = true
		var floor_y := MapData.foot(p)
		if layout.High.on(p):
			high += 1
		t._check(absf(tree.shape.position.y-2.0-floor_y)<0.02 and MapData.road_edge_dist(p)>0.42,
			"Oliva | trunk on pavement "+str(p))
	t._check(count==19 and high==18 and cells.size()==2,"Oliva | %d trees, %d on high pavements, %d canopy batches"%[count,high,cells.size()])
	if first>=0 and DisplayServer.get_name()!="headless":
		var tree: Dictionary = world.fell_tree(first)
		var gone: Transform3D = tree.lm.get_instance_transform(tree.leaf_i)
		world.unfell_tree(first)
		t._check(gone.origin.y<-40 and tree.lm.get_instance_transform(tree.leaf_i).is_equal_approx(tree.xf_l),
			"Oliva | clipped crown restored after collision")
	var space = world.get_world_3d().direct_space_state
	var cast = preload("res://scripts/prueba_manzanas.gd").new()._player_shape()
	cast.collision_mask = 1|8|16
	# The shared ground-level survey runs below the deck on this street.
	# Follow the actual floor along both pavements and across the two garage openings.
	for route in [[6.5,5.45,47.0,5.45],[6.9,-5.43,35.8,-5.43],[35.8,-5.43,47.0,-5.25],
			[-13.65,5.5,-29.1,5.5],[19.44,4.0,19.44,6.1],[29.37,-4.0,29.37,-5.98],
			[3.0,-4.9,3.0,4.9]]:
		var a: Vector2 = layout.at(route[0],route[1])
		var b: Vector2 = layout.at(route[2],route[3])
		var steps := ceili(a.distance_to(b)/0.22)
		var blocked := Vector2.ZERO
		for i in steps+1:
			var p := a.lerp(b,float(i)/steps)
			cast.transform = Transform3D(Basis(),Vector3(p.x,MapData.foot(p)+0.87,p.y))
			if not space.intersect_shape(cast,1).is_empty():
				blocked = p
				break
		t._check(blocked==Vector2.ZERO,"Oliva | pass "+str(route)+" obstacle "+str(blocked))

func _check_ruisenor(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	var access = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = access._player_shape()
	cast.collision_mask = 1|8|16
	var r = h.Ruisenor
	t._check(MapData.outlines.has(PackedVector2Array(r.GARDEN)),"Ruiseñor | planted bed enclosed")
	for row in h.def.grove:
		var p := Vector2(row[0],row[1])
		t._check(MapData.road_edge_dist(p)>0.42,"Ruiseñor | clear tree "+str(p))
	for route in [[[722,316.9],[731,318],[740,320],[749,321.5]],
			[r.at(-32,0),r.at(36,0)],[r.at(1,12.41),r.at(26.5,12.41)],
			[[731.85,317.97],[736.049,317.851],[740.393,301.469]],
			[[744.66,319.55],[751.3,322.34],[755.86,324.62]]]:
		var hit: float = access._walk(space,cast,route)
		t._check(hit<0,"Ruiseñor | route %s hit %.2f"%[str(route),hit])
	for i in 8:
		var p: Vector2 = r.bay_centre(i)
		t._check(MapData.drawn_depth(p)==0.0 and MapData.sunk(p)==0.0,"Ruiseñor | paved parking "+str(i))

func _check_nueva(t,h) -> void:
	var plan: Dictionary = h.def
	var space = h.get_world_3d().direct_space_state
	var access = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = access._player_shape()
	cast.collision_mask = 1|8|16
	for route in [[h.ReyesNueva.at(-20,0),h.ReyesNueva.at(64,0)],
			[h.ReyesNueva.at(5,-7.12),h.ReyesNueva.at(46,-7.12)],
			[h.ReyesNueva.at(10,3.8),h.ReyesNueva.at(49,3.8)],
			[[192.9,-443.7],[226.6,-433],[258.8,-430.2],[295.2,-421.9],[319.6,-412.3]],
			[[234,-431],[245,-426],[273,-409],[314,-393]],
			[[309,-416],[321,-425],[346,-437],[380,-449],[417,-460],[436,-468]],
			[[245,-431.55],[256,-441],[260,-462],[259,-469],[249,-478]],
			[[251.6,-435.72],[286,-446],[334,-463],[363,-468],[433,-469]]]:
		var hit: float = access._walk(space,cast,route)
		t._check(hit<0,"Reyes Católicos | walk %s hit %.2f"%[str(route),hit])
	for row in plan.lamps:
		t._check(MapData.road_edge_dist(row[0])>0.42,"Reyes Católicos | lamp off road "+str(row[0]))
	for tree in plan.grove:
		var p := Vector2(tree[0],tree[1])
		t._check(MapData.road_edge_dist(p)>0.54,"Reyes Católicos | trunk off road "+str(p))
	for section in plan.walls:
		var m: Vector2 = section[0].lerp(section[1],0.5)
		var n: Vector2 = section[0].direction_to(section[1]).orthogonal()
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(m-n,0.7),MapData.at(m+n,0.7),1)
		t._check(not space.intersect_ray(ray).is_empty(),"Nueva | solid perimeter "+str(m))

func _check_oasis(t,h,props) -> void:
	var space = h.get_world_3d().direct_space_state
	var plan = h.def
	var parking = h.get_node("AparcamientoOasis")
	var bins := 0
	for p in parking.containers:
		for b in props._grid.get(props._key(p),[]):
			if b.get_meta("kind","")=="container" and b.get_meta("p").distance_to(p)<0.05 and b.freeze:
				bins += 1
	t._check(bins==4,"Oasis | four recycling bins")
	t._check(plan.boundary[0].distance_to(Vector2(416.75,761.24))<0.25
		and plan.boundary[-1].distance_to(Vector2(386.28,841.87))<0.25,"Oasis | real corner and adjoining shed")
	t._check(MapData.outlines.has(plan.boundary) and MapData.sin_paso.has(plan.boundary),"Oasis | enclosed sports grounds")
	var access = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = access._player_shape()
	cast.collision_mask = 1|8|16
	for pair in [[11.19,-5,11.19,79],[12,-7.12,137,-10.84],[0,-19,0,85],[0,-11,138,-15]]:
		var route := [h.Oasis.at(pair[0],pair[1]),h.Oasis.at(pair[2],pair[3])]
		var hit: float = access._walk(space,cast,route)
		t._check(hit<0,"Oasis | walk %s hit %.2f"%[str(pair),hit])
	for p in plan.boundary:
		t._check(MapData.road_edge_dist(p)>0.7,"Oasis | corner clear of asphalt "+str(p))
	for bay in h.Oasis.BAYS:
		var p: Vector2 = h.Oasis.at(bay[0],bay[1])
		var free := MapData.road_edge_dist(p)>2.0
		for tree in plan.grove:
			free = free and p.distance_to(Vector2(tree[0],tree[1]))>2.65
		t._check(free,"Oasis | clear parking bay "+str(p))
	for pair in [[10.5,39.4,14,39.4],[65.6,-10,65.6,-5],[39,-10,39,-6],[65,75,65,81]]:
		var a: Vector2 = h.Oasis.at(pair[0],pair[1])
		var b: Vector2 = h.Oasis.at(pair[2],pair[3])
		t._check(not space.intersect_ray(PhysicsRayQueryParameters3D.create(MapData.at(a,0.7),MapData.at(b,0.7),1)).is_empty(),"Oasis | closed gate or wall "+str(pair))

func _check_turleque(t,h,world) -> void:
	var space = h.get_world_3d().direct_space_state
	var line: Curve2D = h.def.line
	for item in h.def.signs+h.def.lamps:
		t._check(MapData.road_edge_dist(item[0])>0.42,"Turleque | post outside cross streets %s"%item[0])
	var pine_count := 0
	var trees := {}
	for tree in world.tree_info:
		trees[tree.p] = tree
	for row in h.def.grove:
		var p := Vector2(row[0],row[1])
		t._check(trees.has(p) and MapData.road_edge_dist(p)>0.42,"Turleque | tree clear of road %s"%p)
		if row[2]==3 and trees.has(p):
			var stem: Transform3D = trees[p].xf_t
			if Vector2(stem.basis.y.x,stem.basis.y.z).length()>0.001:
				pine_count += 1
	t._check(pine_count==35 and h.def.grove.size()==38,"Turleque | both lines of leaning pines")
	for row in h.def.walls:
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var n := a.direction_to(b).orthogonal()
		var points := [a.lerp(b,0.35)]
		if row.size()>4:
			for gate in row[4]:
				points.append(a+a.direction_to(b)*(gate[0]+gate[1]*0.5))
		for p in points:
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n,0.84),MapData.at(p-n,0.84),1)
			t._check(not space.intersect_ray(ray).is_empty(),"Turleque | closed frontage %s"%p)
	var paths = preload("res://scripts/prueba_manzanas.gd").new()
	var cast = paths._player_shape()
	cast.collision_mask = 1|8|16
	for run in [[188.5,-4,188.5,-29],[102,6.82,171,6.82],[81,0,344,0]]:
		var course := []
		for i in 69:
			var f := float(i)/68
			course.append(h.Turleque.at(line,lerpf(run[0],run[2],f),lerpf(run[1],run[3],f)))
		var hit: float = paths._walk(space,cast,course)
		t._check(hit<0,"Turleque | free passage %s, obstacle at %.2f"%[str(run),hit])

func _check_arroyuelo(t,h,world) -> void:
	var space = h.get_world_3d().direct_space_state
	t._check(h.def.courts.size()==4 and h.def.grove.size()==11,"Arroyuelo | four orchards and street trees")
	for poly in h.def.courts:
		t._check(MapData.outlines.has(poly) and MapData.sin_paso.has(poly)
			and Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2),"Arroyuelo | private lot")
	for i in 8:
		var a: Vector2 = h.AR_EDGE[i] if i<7 else h.AR_SIDE[2]
		var b: Vector2 = h.AR_EDGE[i+1] if i<7 else h.AR_SIDE[3]
		var n := a.direction_to(b).orthogonal()
		var blocked := 0
		var open := 0
		for j in 64:
			var p := a.lerp(b,(j+0.5)/64.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.21,1.14),MapData.at(p-n*0.2,1.14),1)
			if not space.intersect_ray(ray).is_empty():
				blocked += 1
			var foot := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.42,0.65),MapData.at(p+n*1.12,0.65),1)
			if space.intersect_ray(foot).is_empty() and MapData.road_edge_dist(p)>(1.44 if i<7 else 0.96):
				open += 1
		t._check(blocked==64,"Arroyuelo | solid frontage %d, %d/64"%[i,blocked])
		t._check(open==64,"Arroyuelo | clear pavement %d, %d/64"%[i,open])
	var bins := 0
	for prop in world.extra_props:
		if prop[0]=="container" and (prop[1] as Vector2).distance_to(Vector2(-201,-363))<8:
			bins += 1
			t._check(MapData.road_edge_dist(prop[1])>0.85,"Arroyuelo | container off roadway")
	t._check(bins==6,"Arroyuelo | recycling bay %d"%bins)
	var trees := PackedVector2Array()
	for row in h.def.grove:
		var p := Vector2(row[0],row[1])
		var spacing := INF
		for tree in trees:
			spacing = minf(spacing,p.distance_to(tree))
		trees.append(p)
		t._check(spacing>5.0 and row[3]>0.0,"Arroyuelo | tree spacing "+str(p))
		t._check(MapData.road_edge_dist(p)>0.84 and Geometry2D.is_point_in_polygon(p,h.def.cleared),
			"Arroyuelo | verge tree "+str(p))
	for pair in [[Vector2(-207.4,-376.9),Vector2(-209,-373.2)],
			[Vector2(-185.54,-335.8),Vector2(-182.2,-328.88)]]:
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(pair[0],0.7),MapData.at(pair[1],0.7),1)
		t._check(space.intersect_ray(ray).is_empty(),"Arroyuelo | crossing and garage "+str(pair[0]))

func _reyes_nueva_views(t,g,cam: Camera3D) -> void:
	await _route_photos(t,g,cam,[
		["rnxa_27",230.05,-431.35,2.52,235.5,-442.04,2.52,60.4],
		["rnxa_58",230.05,-431.35,2.52,240.23,-437.71,2.52,60.4],
		["rnxa_87",230.05,-431.35,2.52,242.03,-431.98,2.52,60.4],
		["rnxa_135",230.05,-431.35,2.52,238.54,-422.86,2.52,60.4],
		["rnxa_214",230.05,-431.35,2.52,223.34,-421.4,2.52,60.4],
		["rnxa_323",230.05,-431.35,2.52,222.83,-440.93,2.52,60.4],
		["rnxb_8",241.39,-433.87,2.52,243.06,-445.75,2.52,60.4],
		["rnxb_64",241.39,-433.87,2.52,252.18,-439.13,2.52,60.4],
		["rnxb_321",241.39,-433.87,2.52,233.84,-443.2,2.52,60.4],
		["rnxc_10",251.56,-432.06,2.52,253.64,-443.88,2.52,60.4],
		["rnxc_55",251.56,-432.06,2.52,261.39,-438.94,2.52,60.4],
		["rnxc_271",251.56,-432.06,2.52,239.56,-432.27,2.52,60.4],
		["rnxd_310",273.11,-425.71,2.52,263.92,-433.42,2.52,60.4],
		["rnxe_23",233.99,-447.21,2.52,238.68,-458.26,2.52,60.4],
		["rnxe_112",233.99,-447.21,2.52,245.12,-442.71,2.52,60.4],
		["rnxe_224",233.99,-447.21,2.52,225.65,-438.58,2.52,60.4],
		["rnxe_297",233.99,-447.21,2.52,223.3,-452.66,2.52,60.4],
		["rnxf_28",239.08,-456.81,2.52,244.71,-467.41,2.52,60.4],
		["rnxf_118",239.08,-456.81,2.52,249.68,-451.18,2.52,60.4],
		["rnxf_204",239.08,-456.81,2.52,234.2,-445.85,2.52,60.4],
		["rnxg_31",243.88,-465.92,2.52,250.06,-476.21,2.52,60.4],
		["rnxg_191",243.88,-465.92,2.52,241.59,-454.14,2.52,60.4],
		["rnxh_106",249.71,-481.67,2.52,261.25,-478.36,2.52,60.4],
		["rnxh_210",249.71,-481.67,2.52,243.71,-471.28,2.52,60.4],
		["rnxj_112",219.68,-435.89,2.52,230.81,-431.39,2.52,60.4],
		["rnxl_24",218.42,-424.49,2.52,223.3,-435.45,2.52,60.4],
		["rnx_planta",286.0,-433.0,110.0,279.0,-459.0,1.0,60.4],
		["rnx_curva",277.0,-403.0,40.0,246.0,-454.0,1.0,60.4],
		["rnx_pinos",214.0,-401.0,21.0,241.0,-460.0,1.0,60.4],
		["rnx_entrada",274.0,-461.0,12.0,225.0,-435.0,1.0,60.4],
		["rnx_ruedas",225.35,-440.39,0.87,222.5,-445.24,0.76,33.0]])

func _oasis_views(t,g,cam: Camera3D) -> void:
	await _route_photos(t,g,cam,[
		["oasa_110",408.27,752.91,2.52,419.55,757.01,2.52,60.4],
		["oasa_172",408.27,752.91,2.52,409.94,764.79,2.52,60.4],
		["oasb_111",404.85,762.26,2.52,416.05,766.56,2.52,60.4],
		["oasb_165",404.37,763.01,2.52,407.47,774.6,2.52,60.4],
		["oasc_111",397.01,782.37,2.52,408.21,786.67,2.52,60.4],
		["oasc_153",397.01,782.37,2.52,402.46,793.06,2.52,60.4],
		["oasd_111",389.52,802.01,2.52,400.72,806.31,2.52,60.4],
		["oasd_158",389.52,802.01,2.52,394.01,813.14,2.52,60.4],
		["oase_111",382.12,821.38,2.52,393.32,825.68,2.52,60.4],
		["oasf_35",374.65,840.74,2.52,381.53,830.91,2.52,60.4],
		["oasq_178",393.27,792.18,2.52,393.69,804.17,2.52,60.4],
		["oasr_110",385.79,811.71,2.52,397.07,815.81,2.52,60.4],
		["oasw_150",422.27,756.44,2.52,428.27,766.83,2.52,60.4],
		["oasw_207",422.27,756.44,2.52,416.82,767.13,2.52,60.4],
		["oask_156",432.13,760.35,2.52,437.01,771.31,2.52,60.4],
		["oasv_153",456.37,770.08,2.52,461.81,780.77,2.52,60.4],
		["oasu_140",465.9,773.21,2.52,473.62,782.4,2.52,60.4],
		["oasu_190",465.9,773.21,2.52,463.82,785.03,2.52,60.4],
		["oasm_249",475.73,776.27,2.52,464.53,780.57,2.52,60.4],
		["oaso_195",513.84,791.07,2.52,510.73,802.66,2.52,60.4],
		["oaso_268",513.84,791.07,2.52,501.85,791.49,2.52,60.4],
		["oasy_191",527.72,796.26,2.52,525.43,808.04,2.52,60.4],
		["oas_paseo",393.4,708.55,40.0,416.56,791.79,1.0,60.4],
		["oas_entrada",476.86,753.16,12.0,463.7,786.67,1.0,60.4],
		["oas_aerea",416.49,901.35,111.0,457.38,816.42,1.0,60.4]])

func _turleque_views(t,g,cam: Camera3D) -> void:
	await _route_photos(t,g,cam,[
		["tur32_345",-529.45,-554.4,2.52,-532.56,-565.99,2.52,60.3],
		["tur68_340",-534.2,-590.25,2.52,-538.3,-601.53,2.52,60.3],
		["tur88_336",-539.31,-609.83,2.52,-544.19,-620.79,2.52,60.3],
		["tur109_335",-546.02,-629.39,2.52,-551.09,-640.27,2.52,60.3],
		["tur109_252",-546.02,-629.39,2.52,-557.43,-625.68,2.52,60.3],
		["tur130_155",-553.46,-648.76,2.52,-548.39,-637.88,2.52,60.3],
		["tur130_340",-553.46,-648.76,2.52,-557.56,-660.04,2.52,60.3],
		["tur150_260",-561.51,-667.52,2.52,-573.33,-665.44,2.52,60.3],
		["tur160_160",-565.47,-676.94,2.52,-561.37,-665.66,2.52,60.3],
		["tur180_150",-573.17,-695.83,2.52,-567.17,-685.44,2.52,60.4],
		["tur180_260",-573.17,-695.83,2.52,-584.99,-693.75,2.52,60.4],
		["tur191_340",-576.89,-705.13,2.52,-580.99,-716.41,2.52,60.3],
		["tur211_68",-584.29,-723.85,2.52,-573.16,-728.35,2.52,60.3],
		["tur231_340",-591.67,-742.59,2.52,-595.77,-753.87,2.52,60.3],
		["tur272_157",-607.03,-780.47,2.52,-602.34,-769.42,2.52,60.3],
		["tur292_335",-613.99,-799.63,2.52,-619.06,-810.51,2.52,60.3],
		["tur323_164",-623.19,-828.66,2.52,-619.88,-817.12,2.52,60.3],
		["tur338_164",-629.88,-842.41,2.52,-626.57,-830.87,2.52,60.3],
		["tur_sur",-536.7,-573.34,57,-549.7,-633.56,0,59],
		["tur_centro",-547.29,-655.08,58,-573.62,-692.92,0,64],
		["tur_norte",-584.5,-725.19,65,-613.68,-794.28,0,62],
		["tur_noche",-573.17,-695.83,2.2,-567.17,-685.44,2.22,57]])

func _route_photos(t,g,cam: Camera3D,views: Array) -> void:
	for v in views:
		if v[0] in ["tur_noche","va_noche","asp_luces"]:
			g.set_time(22.5)
			g.lights._snap = true
			g.lights.tick(0.55,Vector2(v[1],v[2]))
			await t._frames(18)
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(5)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/%s.jpg"%v[0],0.96)

func _arroyuelo_views(t,cam: Camera3D) -> void:
	for v in [
		["arr0",-262.22,-436.94,2.52,-270.71,-428.45,2.1,60.4],
		["arr1",-262.22,-436.94,2.52,-259.93,-425.16,2.1,60.4],
		["arr2",-256.13,-429.3,2.52,-264.62,-420.81,2.1,60.4],
		["arr3",-256.13,-429.3,2.52,-253.84,-417.52,2.1,60.4],
		["arr4",-249.18,-422.3,2.52,-257.67,-413.81,2.1,60.4],
		["arr5",-249.18,-422.3,2.52,-246.89,-410.52,2.1,60.4],
		["arr6",-241.96,-415.46,2.52,-250.45,-406.97,2.1,60.4],
		["arr7",-241.96,-415.46,2.52,-239.67,-403.68,2.1,60.4],
		["arr8",-234.93,-408.46,2.52,-243.42,-399.97,2.1,60.4],
		["arr9",-234.93,-408.46,2.52,-232.64,-396.68,2.1,60.4],
		["arr10",-227.79,-401.26,2.52,-236.28,-392.77,2.1,60.4],
		["arr11",-227.79,-401.26,2.52,-225.5,-389.48,2.1,60.4],
		["arr12",-220.62,-394.01,2.52,-229.11,-385.52,2.1,60.4],
		["arr13",-220.62,-394.01,2.52,-218.33,-382.23,2.1,60.4],
		["arr16",-209.53,-383.46,2.52,-218.02,-374.97,2.1,60.4],
		["arr17",-209.53,-383.46,2.52,-207.24,-371.68,2.1,60.4],
		["arr18",-199.11,-372.26,2.52,-209.61,-366.44,2.1,60.4],
		["arr19",-199.11,-372.26,2.52,-209.99,-377.33,2.1,60.4],
		["arr20",-193.34,-363.78,2.52,-203.84,-357.96,2.1,60.4],
		["arr21",-193.34,-363.78,2.52,-204.22,-368.85,2.1,60.4],
		["arr22",-188.55,-354.8,2.52,-199.05,-348.98,2.1,60.4],
		["arr23",-188.55,-354.8,2.52,-199.43,-359.87,2.1,60.4],
		["arr26",-180.03,-336.17,2.52,-190.53,-330.35,2.1,60.4],
		["arr27",-180.03,-336.17,2.52,-190.91,-341.24,2.1,60.4],
		["arra",-238,-340,108,-238,-380,1,55],
		["arrb",-197,-430,54,-236,-384,1,56],
		["arrc",-164,-357,22,-216,-379,1,54],
		["arrd",-245,-444,21,-259,-406,1,55],
		["arre",-202,-386,6,-229,-405,2,57],
		["arrf",-180,-327,10,-196,-350,2,50],
		["arrg",-277,-417,5,-261,-393,2,59],
		["arrh",-225,-358,21,-227,-389,1,60],
		["arri",-214,-391,33,-252,-386,0,60],
		["arrj",-193,-413,66,-235,-386,0,57],
		["arr30",-278.07,-430.49,2.52,-266.25,-428.41,2.31,60.4]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/huertas_%s.jpg"%v[0],0.96)

func _check_santo(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	t._check(h.def.courts.size()==2,"Santo | separate courts")
	for poly in h.def.courts:
		t._check(MapData.outlines.has(poly) and MapData.sin_paso.has(poly)
			and Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2),"Santo | private lot")
	for i in 5:
		var a: Vector2 = h.SANTO_EDGE[i]
		var b: Vector2 = h.SANTO_EDGE[i+1]
		var n := -a.direction_to(b).orthogonal()
		var blocked := 0
		var open := 0
		for j in 48:
			var p := a.lerp(b,(j+0.5)/48.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.19,1.14),MapData.at(p-n*0.2,1.14),1)
			if not space.intersect_ray(ray).is_empty() and MapData.road_edge_dist(p)>1.24:
				blocked += 1
			var foot := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.42,0.65),MapData.at(p+n*1.1,0.65),1)
			if space.intersect_ray(foot).is_empty():
				open += 1
		t._check(blocked==48,"Santo | solid frontage %d, %d/48"%[i,blocked])
		if i<4:
			t._check(open==48,"Santo | clear pavement %d, %d/48"%[i,open])
	for pair in [[Vector2(-201.3,-433.62),Vector2(-198.35,-431.77)],
			[Vector2(-198.35,-431.77),Vector2(-196.62,-441.04)],
			[Vector2(-196.62,-441.04),Vector2(-194.59,-451.49)],
			[Vector2(-194.59,-451.49),Vector2(-195.42,-453.3)]]:
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(pair[0],0.7),MapData.at(pair[1],0.7),1)
		t._check(space.intersect_ray(ray).is_empty(),"Santo | walk around corner "+str(pair[0]))

func _santo_views(t,cam: Camera3D) -> void:
	for v in [
		["sth0",-232.99,-447.39,2.52,-228.89,-458.67,2.52,60.4],
		["sth1",-232.99,-447.39,2.52,-222.11,-452.46,2.52,60.4],
		["sth3",-224.06,-442.3,2.52,-219.96,-453.58,2.52,60.4],
		["sth4",-224.06,-442.3,2.52,-213.18,-447.37,2.52,60.4],
		["sth5",-224.06,-442.3,2.52,-228.56,-453.43,2.52,60.4],
		["sth6",-215.21,-437.36,2.52,-211.11,-448.64,2.52,60.4],
		["sth7",-215.21,-437.36,2.52,-204.33,-442.43,2.52,60.4],
		["sth8",-215.21,-437.36,2.52,-219.71,-448.49,2.52,60.4],
		["sth9",-206.47,-432.37,2.52,-202.37,-443.65,2.52,60.4],
		["sth10",-206.47,-432.37,2.52,-195.59,-437.44,2.52,60.4],
		["sth11",-206.47,-432.37,2.52,-210.97,-443.5,2.52,60.4],
		["sth12",-195.1,-426.37,2.52,-206.92,-428.45,2.52,60.4],
		["sth14",-195.1,-426.37,2.52,-204.16,-434.24,2.52,60.4],
		["sth15",-193.09,-435.11,2.52,-204.91,-437.19,2.52,60.4],
		["sth16",-193.09,-435.11,2.52,-203.48,-429.11,2.52,60.4],
		["sth17",-193.09,-435.11,2.52,-202.15,-442.98,2.52,60.4],
		["sth18",-191.27,-444.05,2.52,-203.09,-446.13,2.52,60.4],
		["sth19",-191.27,-444.05,2.52,-201.66,-438.05,2.52,60.4],
		["sth20",-191.27,-444.05,2.52,-200.33,-451.92,2.52,60.4],
		["sth22",-189.31,-453.61,2.52,-199.7,-447.61,2.52,60.4],
		["mz026",-215.21,-437.36,2.52,-217.09,-449.21,2.31,60.4],
		["mz048",-191.27,-444.05,2.52,-201.96,-438.6,2.31,60.4],
		["mzh026",-210.51,-429.32,73,-210.51,-447.32,1,55],
		["stha",-210,-432,41,-210,-445,1,51],
		["sthb",-186,-412,20,-212,-445,1,46],
		["sthc",-198,-426,4,-202,-433,1,54],
		["sthd",-211,-426,16,-216,-446,1,51],
		["sthe",-184,-451,13,-211,-442,1,47]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/santo_%s.jpg"%v[0],0.96)

func _check_finca(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	for ring in h.def.solids:
		t._check(MapData.outlines.has(ring) and MapData.sin_paso.has(ring),h.id+" | private boundary")
	for line in h.def.fronts:
		for i in line.size()-1:
			var a: Vector2 = line[i]
			var b: Vector2 = line[i+1]
			var n := -a.direction_to(b).orthogonal()
			var count := 0
			for j in 64:
				var p := a.lerp(b,(j+0.5)/64.0)
				var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.19,1.1),MapData.at(p-n*0.19,1.1),1)
				if not space.intersect_ray(ray).is_empty() and MapData.road_edge_dist(p)>1.15:
					count += 1
			t._check(count==64,h.id+" | wall and pavement "+str(a)+" "+str(count))
	if h.id!="finca_ugena":
		return
	var f: Transform2D = h.UGENA_FRAME
	t._check(not MapData.sin_paso.has(h.def.cleared),"Ugena | public garden")
	for poly in [h.def.cleared,h.def.yards,h.def.corner]:
		t._check(Geometry2D.triangulate_polygon(poly).size()==3*(poly.size()-2),"Ugena | complete ground "+str(poly.size()))
	var n_covered := 0
	for j in 160:
		var s := lerpf(-30.6,61.34,j/159.0)
		var a: Vector2 = h._ursula(s,-0.41)
		var b: Vector2 = h._ursula(s,0.41)
		var probe := PhysicsRayQueryParameters3D.create(MapData.at(a,1.2),MapData.at(b,1.2),1)
		if not space.intersect_ray(probe).is_empty() and MapData.road_edge_dist(a)>1.35:
			n_covered += 1
	t._check(n_covered==160,"Ugena | continuous rear wall "+str(n_covered))
	for span in h.UG_BAYS:
		var mid: float = (span[0]+span[1])/2
		var p: Vector2 = h._ursula(mid,-2.14)
		t._check(Geometry2D.is_point_in_polygon(p,h.def.cleared) and not Geometry2D.is_point_in_polygon(p,h.def.corner),
			"Ugena | shelters in public garden "+str(mid))
	for leg in [[Vector2(-471.66,-658.8),Vector2(-481.94,-628.53),1.68],
			[f*Vector2(33.5,1.2),f*Vector2(33.5,-10.9),0.99],
			[f*Vector2(1,-3.39),f*Vector2(13,-3.39),0.42],
			[f*Vector2(17,-4.5),f*Vector2(25,-4.5),0.42],
			[f*Vector2(35,-5.7),f*Vector2(54,-5.7),0.52],
			[f*Vector2(56.13,0.82),f*Vector2(56.13,-4.35),0.44],
			[f*Vector2(57,-1.03),f*Vector2(72,-1.03),0.44]]:
		var clear := true
		for s in [-1,0,1]:
			var shift: Vector2 = leg[0].direction_to(leg[1]).orthogonal()*s*leg[2]
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(leg[0]+shift,0.65),MapData.at(leg[1]+shift,0.65),1)
			var hit: Dictionary = space.intersect_ray(ray)
			if not hit.is_empty():
				print("UGENA hit ",hit.position," object ",hit.collider)
				clear = false
		t._check(clear,"Ugena | open route "+str(leg[0]))

func _finca_views(t,cam: Camera3D) -> void:
	for v in [
		["jdu0",-562.86,-696.33,2.52,-558.76,-707.61,2.52,60.4],
		["jdu1",-562.86,-696.33,2.52,-552.26,-701.96,2.52,60.4],
		["jdu3",-552.6,-693.3,2.52,-548.5,-704.58,2.52,60.4],
		["jdu4",-552.6,-693.3,2.52,-542,-698.93,2.52,60.4],
		["jdu6",-542.57,-689.8,2.52,-538.47,-701.08,2.52,60.4],
		["jdu9",-532.74,-685.86,2.52,-528.64,-697.14,2.52,60.4],
		["jdu12",-523.09,-681.86,2.52,-518.99,-693.14,2.52,60.4],
		["jdu15",-513.66,-677.96,2.52,-509.56,-689.24,2.52,60.4],
		["jdu18",-504.32,-674.1,2.52,-500.22,-685.38,2.52,60.4],
		["jdu21",-495.15,-670.28,2.52,-491.05,-681.56,2.52,60.4],
		["jdu24",-486.02,-666.43,2.52,-481.92,-677.71,2.52,60.4],
		["jdu27",-477.14,-662.14,2.52,-473.04,-673.42,2.52,60.4],
		["jdu30",-468.6,-656.83,2.52,-464.5,-668.11,2.52,60.4],
		["jdu31",-468.6,-656.83,2.52,-458,-662.46,2.52,60.4],
		["jdu32",-468.6,-656.83,2.52,-472.9,-668.03,2.52,60.4],
		["jduwide",-525,-634,52,-511,-689,2,47],
		["jduplant",-507,-676,73,-507,-692,0,50],
		["jdupatio",-505,-688,16,-510,-705,1,53],
		["jdushade",-539,-696,2,-516,-691,1.9,62],
		["jdupath",-484,-671,2,-490,-689,1.7,62],
		["jdufuente",-506,-684,2,-510,-691,1.35,57],
		["jduwest",-476,-653,29,-513,-693,1.8,46],
		["jduclose",-498,-679,2.4,-510,-689,1.12,59],
		["jdudiag",-529,-690,2.32,-478,-687,2,57],
		["jdugate",-481,-667,2.37,-478,-679,2.43,57],
		["mz008",-486.02,-666.43,2.52,-482.71,-654.89,2.31,60.4],
		["mz009",-523.09,-681.86,2.52,-526.4,-693.4,2.31,60.4],
		["mz011",-630.85,-98.06,2.52,-625.78,-87.18,2.31,60.4],
		["mz012",-370.16,6.16,2.52,-359.98,-0.2,2.31,60.4],
		["mz013",538.51,396.75,2.52,530.48,405.67,2.31,60.4],
		["mz020",318.66,732.19,2.52,314.95,720.78,2.31,60.4],
		["mz046",306.09,708.14,2.52,312.63,718.2,2.31,60.4],
		["mr20a",308.47,727.98,2.52,317.53,720.11,2.52,60.4],
		["mr20b",328.57,735.46,2.52,322.39,725.17,2.52,60.4],
		["mr11a",-615,-94.98,2.52,-626.28,-90.88,2.52,60.4],
		["mr11b",-640.64,-100.18,2.52,-632.3,-91.55,2.52,60.4],
		["mfi0",535.57,385.3,2.52,528.86,395.25,2.52,60.4],
		["mfi1",539.25,407.6,2.52,528.96,401.42,2.52,60.4],
		["mfi2",540.02,418.05,2.52,534.02,407.66,2.52,60.4],
		["mfi3",-368.76,-3.79,2.52,-359.05,3.26,2.52,60.4],
		["mfi4",-370.97,16.43,2.52,-359.38,13.32,2.52,60.4],
		["mfi6",-625.74,-96.98,2.52,-623.66,-85.16,2.52,60.4],
		["mfi7",-523.09,-681.86,2.52,-517.09,-671.47,2.52,60.4],
		["mfi9",-495.15,-670.28,2.52,-491.84,-658.74,2.52,60.4],
		["mfi10",-477.14,-662.14,2.52,-482.96,-651.64,2.52,60.4],
		["mfi11",-468.6,-656.83,2.52,-477.66,-648.96,2.52,60.4],
		["mfi12",-460.34,-651.02,2.52,-464.44,-639.74,2.52,60.4],
		["mfi14",-495.15,-670.28,2.52,-498.26,-681.87,2.52,60.4],
		["mfi15",-513.66,-677.96,2.52,-515.74,-689.78,2.52,60.4],
		["mfi16",-532.74,-685.86,2.52,-533.79,-697.81,2.52,60.4],
		["mfi18",300.44,719.27,2.52,311.72,715.17,2.52,60.4],
		["mfi19",306.09,708.14,2.52,318,706.68,2.52,60.4],
		["mfi20",292.26,721.73,2.52,303.74,718.22,2.52,60.4],
		["mfi22",-513.66,-677.96,2.52,-507.66,-667.57,2.52,60.4],
		["mfi25",-443.87,-639.12,2.52,-450.58,-629.17,2.52,60.4],
		["mfi26",-435.66,-633.19,2.52,-444.58,-625.16,2.52,60.4],
		["mfi28",-477.14,-662.14,2.52,-475.26,-673.99,2.52,60.4],
		["mfi30",-495.15,-670.28,2.52,-486.37,-678.46,2.52,60.4],
		["mfi39",-477.14,-662.14,2.52,-468.36,-653.96,2.52,60.4],
		["mzh013",528.57,421.83,73,528.57,403.83,1,55],
		["mzh012",-360.19,23.68,73,-360.19,5.68,1,55],
		["mzh011",-630.19,-75.14,58.4,-630.19,-89.54,1,55],
		["mzh008",-484.24,-634.39,73,-484.24,-652.39,1,55],
		["mzh020",318.75,736.96,73,318.75,718.96,1,55],
		["garden",-518,-647,22,-510,-684,1,48],
		["lane",-472,-663,3.8,-480,-641,1,53],
		["oasis",300,749,16,320,719,1,46],
		["west",-516,-708,32,-512,-670,1,52]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/fincas_%s.jpg"%v[0],0.96)

func _check_mag(t,g,h) -> void:
	var space = h.get_world_3d().direct_space_state
	t._check(not MapData.outlines.has(h.def.cleared) and not MapData.sin_paso.has(h.def.cleared),"Magdalena | public square")
	t._check(MapData.outlines.has(h.def.outline) and MapData.sin_paso.has(h.def.outline),"Magdalena | private yard")
	for i in 2:
		var a: Vector2 = h.def.outline[i]
		var b: Vector2 = h.def.outline[i+1]
		var n := -a.direction_to(b).orthogonal()
		var count := 0
		for j in 40:
			var p := a.lerp(b,(j+0.5)/40.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.21,1.4),MapData.at(p-n*0.2,1.4),1)
			if not space.intersect_ray(ray).is_empty() and MapData.road_edge_dist(p)>1.24:
				count += 1
		t._check(count==40,"Magdalena | wall "+str(i)+" "+str(count))
	for v in [[h.MAG_SHRINE,3.39],[h.MAG_TREE,0.68],[h.MAG_WELL,0.91]]:
		var p: Vector2 = v[0]+Vector2(0.52,0)
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(p,5),MapData.at(p,0.28),1)
		var hit: Dictionary = space.intersect_ray(ray)
		t._check(not hit.is_empty() and absf(hit.position.y-MapData.height(v[0])-v[1])<0.08,"Magdalena | collider "+str(p))
	var lights := 0
	for lamp in g.world.lamp_bodies:
		if h.MAG_LIGHTS.has(Vector2(lamp.at.x,lamp.at.z)) and lamp.glass.size()==2:
			lights += 1
	t._check(lights==2,"Magdalena | two double lamps")
	var pili: Vector2 = g.pili._house()
	print("MAGDALENA doorstep ",pili," room ",MapData.room_at(pili))
	t._check(MapData.room_at(pili)>0.53 and pili.distance_to(g.pili.MAGDALENA)<6.0,"Magdalena | Pili waiting by the house")
	for leg in [[Vector2(-536,-390.61),Vector2(-536,-398.12)],
			[Vector2(-536,-398.12),pili+Vector2(0,1.23)],[pili+Vector2(0,1.23),pili],
			[Vector2(-502.9,-399.06),Vector2(-509.34,-399.06)],
			[Vector2(-509.34,-399.06),Vector2(-519.79,-400.31)],
			[Vector2(-519.79,-400.31),Vector2(-532,-400.31)],[Vector2(-532,-400.31),Vector2(-536,-398.12)],
			[Vector2(-519.79,-389.36),Vector2(-519.79,-402.13)],
			[Vector2(-506.4,-422.78),Vector2(-524.2,-422.78)]]:
		var clear := true
		for s in [-0.32,0.0,0.32]:
			var shift: Vector2 = leg[0].direction_to(leg[1]).orthogonal()*s
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(leg[0]+shift,0.53),MapData.at(leg[1]+shift,0.53),1)
			var hit: Dictionary = space.intersect_ray(ray)
			if not hit.is_empty():
				print("MAGDALENA at ",hit.position," object ",hit.collider)
				clear = false
		t._check(clear,"Magdalena | walk "+str(leg[0])+" to "+str(leg[1]))

func _mag_views(t,g,cam: Camera3D) -> void:
	for v in [
		["magref0",-539.91,-388.94,2.52,-529.03,-394.01,2.52,60.44],
		["magref1",-539.83,-400.32,2.52,-527.84,-399.9,2.1,60.44],
		["magref2",-517.38,-389.34,2.52,-518.22,-401.31,2.52,60.44],
		["magref3",-507.95,-387.71,2.52,-517.78,-394.59,2.52,60.44],
		["magref4",-498.75,-394.36,2.52,-510.68,-393.11,2.52,60.44],
		["magref5",-529.42,-384.21,2.33,-528.3,-391.57,2.1,40.5],
		["magref6",-517.38,-389.34,2.52,-527.88,-395.16,2.52,60.44],
		["magref7",-499.39,-404.3,2.52,-511.36,-405.14,2.52,60.44],
		["mz005",-529.84,-385.65,2.45,-521.49,-396.39,2.21,54.4],
		["mz007",-499.39,-404.3,2.52,-509.78,-410.3,2.31,60.4],
		["mzh005",-522.21,-378.7,73,-522.21,-396.7,1,55],
		["mga",-510,-364,26,-520,-397,1,50],
		["nicho",-521.9,-389.58,2.1,-528.3,-391.57,1.93,43],
		["pozo",-514.36,-392.76,1.9,-512.22,-397.68,1.17,44],
		["noche",-520.73,-388.16,2.88,-520.12,-401.15,1.75,52]]:
		if v[0]=="noche":
			g.set_time(23.0)
			g.lights.tick(0.61,Vector2(-520,-398))
			await t._frames(8)
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(4)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/magd_%s.jpg"%v[0],0.96)

func _check_four(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	if h.id=="barrio_suenos":
		t._check(not MapData.outlines.has(h.def.cleared) and not MapData.sin_paso.has(h.def.cleared),"Sueños | public square")
		for ring in h.def.parts:
			t._check(not MapData.outlines.has(ring) and MapData.sin_paso.has(ring),"Sueños | individual obstacle")
			var c: Vector2 = (ring[0]+ring[2])*0.5
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(c,4.0),MapData.at(c,0.25),1)
			var hit: Dictionary = space.intersect_ray(ray)
			t._check(not hit.is_empty() and hit.position.y<MapData.height(c)+1.55,"Sueños | low collision "+str(c))
		for entry in [[Vector2(26,3.8),Vector2(26,7)],[Vector2(33,10.3),Vector2(37,10.3)]]:
			var a: Vector2 = h.spot(entry[0].x,entry[0].y)
			var b: Vector2 = h.spot(entry[1].x,entry[1].y)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(a,0.52),MapData.at(b,0.52),1)
			t._check(space.intersect_ray(ray).is_empty(),"Sueños | open gate "+str(a))
		for pt in [Vector2(26,5),Vector2(35,10.3),Vector2(26,7),Vector2(32,10.3),Vector2(15,9),Vector2(45,18)]:
			t._check(MapData.room_at(h.spot(pt.x,pt.y))>0.8,"Sueños | open "+str(pt))
		for tree in h.def.grove:
			var p := Vector2(tree[0],tree[1])
			t._check(Geometry2D.is_point_in_polygon(p,h.def.cleared) and MapData.road_edge_dist(p)>2,"Sueños | tree inside park "+str(p))
		return
	var outline: PackedVector2Array = h.def.outline
	t._check(MapData.outlines.has(outline) and MapData.sin_paso.has(outline),h.id+" | route around building")
	var edges := [[outline[0],outline[1]],[outline[1],outline[2]],[outline[2],outline[3]]]
	if h.def.has("fence"):
		edges.append([h.def.fence[0],h.def.fence[1]])
	for edge in edges:
		var a: Vector2 = edge[0]
		var b: Vector2 = edge[1]
		var normal := -a.direction_to(b).orthogonal()
		var hits := 0
		var walk := 0
		for i in 40:
			var p := a.lerp(b,(i+0.5)/40.0)
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+normal*0.25,1.12),MapData.at(p-normal*0.25,1.12),1)
			if not space.intersect_ray(ray).is_empty() and MapData.room_at(p)<0.035:
				hits += 1
			# A neighbouring house can project past the join. Keep the centre
			# of the walker a radius back from each return, not inside it.
			var along := a.direction_to(b)
			var step := (a+along*0.6).lerp(b-along*0.6,(i+0.5)/40.0)+normal*0.84
			if MapData.road_edge_dist(p)>1.0 and MapData.road_edge_dist(step)>0.04 and MapData.room_at(step)>0.42:
				walk += 1
		t._check(hits==40,h.id+" | wall "+str(a)+" "+str(hits))
		t._check(walk==40,h.id+" | pavement "+str(a)+" "+str(walk))

func _four_views(t,cam: Camera3D) -> void:
	for v in [
		["mz014",168.93,-170.59,2.52,176.8,-161.53,2.31,60.4],
		["mz016",199.15,-164.89,2.52,188.46,-159.44,2.31,60.4],
		["mz059",183.37,-147.81,2.52,178.3,-158.69,2.31,60.4],
		["mz018",-32.11,-401.39,2.52,-32.74,-389.41,2.31,60.4],
		["mr18a",-39.79,-407.92,2.52,-39.16,-395.94,2.52,60.4],
		["mr18b",-21.57,-392.63,2.52,-33.5,-391.38,2.52,60.4],
		["mz019",-475.47,-267.97,2.52,-463.56,-269.43,2.31,60.4],
		["mr19a",-465.75,-280.19,2.52,-463.26,-268.45,2.52,60.4],
		["mr19b",-483.94,-253.53,2.52,-472.89,-258.22,2.52,60.4],
		["mz001",-83.32,-679.73,2.52,-92.9,-672.51,2.31,60.4],
		["mz049",-62.01,-657.93,2.52,-72.89,-652.86,2.31,60.4],
		["mz063",-123.69,-678.16,2.52,-116.81,-668.33,2.31,60.4],
		["mzh014",180.11,-149.15,73,180.11,-167.15,1,55],
		["mzh018",-38.93,-376.4,58.400000000000006,-38.93,-390.8,1,55],
		["mzh019",-461.96,-248.5,58.400000000000006,-461.96,-262.9,1,55],
		["mzh001",-91.34,-651.35,73,-91.34,-669.35,1,55],
		["juego",-83.6,-660.7,3.8,-96,-668,1,56],
		["esquina",-16,-393,4,-31,-389,3,54],
		["curva",-488,-270,6,-467,-265,2.6,49],
		["recinto",202,-143,6,183,-165,1.8,53]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/cuatro_%s.jpg"%v[0],0.96)

func _check_roma(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	for key in ["fence","shell","shed"]:
		var shape: PackedVector2Array = h.def[key]
		t._check(MapData.outlines.has(shape) and MapData.sin_paso.has(shape),"Valencia Roma | plot "+key)
	var shell: PackedVector2Array = h.def.shell
	var fence: PackedVector2Array = h.def.fence
	for run in [[fence[0],fence[1],"Valencia"],[shell[0],shell[1],"Roma"],[shell[1],shell[2],"Juan XXIII"]]:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var n := -a.direction_to(b).orthogonal()
		var hits := 0
		var clearance := INF
		var walk := 0
		for i in 80:
			var p := a.lerp(b,(i+0.5)/80.0)
			clearance = minf(clearance,MapData.road_edge_dist(p))
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(p+n*0.3,1.1),MapData.at(p-n*0.25,1.1),1)
			if not space.intersect_ray(ray).is_empty() and MapData.room_at(p)<0.035:
				hits += 1
			var path := p+n*0.63
			# At both ends the existing house projects beyond the new wall.
			var limit := 0.42
			for edge in [[Vector2(369.3,32.82),Vector2(367.42,40.29)],[Vector2(420.08,86.8),Vector2(420.99,82.88)]]:
				var old := Geometry2D.get_closest_point_to_segment(path,edge[0],edge[1])
				limit = minf(limit,path.distance_to(old)-0.01)
			if MapData.room_at(path)>=limit and MapData.road_edge_dist(path)>0.04:
				walk += 1
		t._check(hits==80,"Valencia Roma | %s %d/80 solid"%[run[2],hits])
		t._check(clearance>1.0 and walk==80,"Valencia Roma | %s %.2f m, %d/80 walk"%[run[2],clearance,walk])
	t._check(h.covered_area>80 and h.covered_area<87,"Valencia Roma | roof only over shed")
	t._check(MapData.room_at(Vector2(416.3,85.76)+Vector2(-0.2,0.82))>0.58,"Valencia Roma | next garage")

func _roma_views(t,cam: Camera3D) -> void:
	for v in [
		["vlook",369.2,27.96,2.52,376.42,37.54,2.52,60.4],
		["vlong",409.41,36.27,2.52,399.46,42.98,2.52,60.4],
		["vturn",419.38,38.18,2.52,429.56,44.54,2.52,60.4],
		["vx5",409.41,36.27,2.52,406.92,48.01,2.52,60.4],
		["rjoin",419.4,89.29,2.52,428.86,81.9,2.52,60.4],
		["rdoor",429.79,91.31,2.52,438.28,82.82,2.52,60.4],
		["rx3",440.9,92.8,2.52,433.68,83.22,2.52,60.4],
		["rlook",443.78,80.2,2.52,436.23,89.53,2.52,60.4],
		["rwall",443.78,80.2,2.52,435.6,71.42,2.52,60.4],
		["alto",460,15,43,431,59,1.6,49],
		["manzana",421,-7,65,404,58,1,55],
		["roma",450,118,30,426,76,1,49]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/roma_val_%s.jpg"%v[0],0.96)

func _check_juan(t,h) -> void:
	var space = h.get_world_3d().direct_space_state
	t._check(absf(h.footprint_area-h.covered_area)<0.02 and h.covered_area>130,"Juan XXIII | two roof wings")
	t._check(MapData.outlines.has(h.def.outline) and MapData.sin_paso.has(h.def.outline),"Juan XXIII | outline and walk routing")
	for side in [0,1]:
		var span: float = h.JX_LONG if side==0 else h.JX_END
		var axis := Vector2.LEFT if side==0 else Vector2.UP
		var clearance := INF
		var hits := 0
		var walk := true
		for i in 60:
			var p := axis*span*(i+0.5)/60.0
			var w: Vector2 = h.spot(p.x,p.y)
			clearance = minf(clearance,MapData.road_edge_dist(w))
			var n: Vector2 = h.out if side==0 else h.u
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(w+n*0.49,1.1),MapData.at(w-n*0.26,1.1),1)
			if not space.intersect_ray(ray).is_empty() and MapData.room_at(w)<0.03:
				hits += 1
			if MapData.room_at(w+n*0.68)<0.48:
				walk = false
		t._check(clearance>0.95 and walk,"Juan XXIII | pavement %d clear %.2f m"%[side,clearance])
		t._check(hits==60,"Juan XXIII | wall and gate %d solid %d/60"%[side,hits])
	var patio: Vector2 = h.spot(-10,-10)
	t._check(MapData.room_at(patio)>3.0 and not Geometry2D.is_point_in_polygon(patio,h.def.outline),"Juan XXIII | clear yard")

func _juan_views(t,cam: Camera3D) -> void:
	for v in [
		["placa",446.48,45.89,1.65,443.20,49.19,2.17,58],
		["calle",449.03,47.38,2.52,445.32,58.79,2.52,60.4],
		["esquina",451.66,38.86,2.52,441.27,44.86,2.52,60.4],
		["medio",449.2,58,1.9,437.25,56.95,1.9,60.4],
		["alto",460,15,43,431,59,1.6,49],
		["sur",443.78,80.2,2.52,436.07,71.01,2.52,60.4],
		["puerta",428.96,39.65,1.8,427.92,51.61,1.8,55]]:
		cam.fov = v[7]
		cam.position = MapData.at(Vector2(v[1],v[2]),v[3])
		cam.look_at(MapData.at(Vector2(v[4],v[5]),v[6]))
		await t._frames(3)
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/juan_%s.jpg"%v[0],0.96)

func _check_street_plot(t,h) -> void:
	var number: int = h.def.number
	var gate: Vector2 = h.def.gate
	var msg := "plot %d "%number
	var space = h.get_world_3d().direct_space_state
	t._check(absf(h.footprint_area-h.covered_area)<0.025 and h.covered_area>22,msg+"roof %.2f m2"%h.covered_area)
	var setback := INF
	for i in 41:
		var p: Vector2 = h.spot(h.length*i/40.0,0)
		setback = minf(setback,MapData.road_edge_dist(p))
	t._check(setback>0.20,msg+"clear of road by %.2f m"%setback)
	var solid_x := [h.length*0.5] if gate==Vector2.ZERO else [gate.x*0.5,(gate.y+h.length)*0.5]
	for x in solid_x:
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(
			MapData.at(h.spot(x,0.6),1.2),MapData.at(h.spot(x,-0.6),1.2),1))
		t._check(not hit.is_empty(),msg+"solid wall %.2f"%x)
	if gate==Vector2.ZERO:
		var side: float = {156:-2.42,121:22.3,336:18.9}[number]
		var depth: float = minf(h.def.rear.front().y,h.def.rear.back().y)-1
		var valid_side := true
		for off in [-0.65,0,0.65]:
			var test := PhysicsRayQueryParameters3D.create(MapData.at(h.spot(side+off,1),1.2),
				MapData.at(h.spot(side+off,depth),1.2),1)
			if space.intersect_ray(test).is_empty()==(number==156):
				valid_side = false
		t._check(valid_side,msg+("closed San Rafael gate" if number==156 else "side path to rear"))
		return
	# Check the actual street line. A wall at the far end of the plot is
	# not enough to stop someone walking through a closed gate.
	var closed := true
	var mapped := true
	for j in 9:
		var x := lerpf(gate.x+0.06,gate.y-0.06,j/8.0)
		mapped = mapped and MapData.room_at(h.spot(x,0))<0.03
		for y in [0.35,1.5,2.95]:
			var ray := PhysicsRayQueryParameters3D.create(MapData.at(h.spot(x,0.48),y),MapData.at(h.spot(x,-0.42),y),1)
			if space.intersect_ray(ray).is_empty():
				closed = false
	t._check(closed,msg+"closed gate, 27 rays at facade")
	t._check(mapped,msg+"continuous front in wall grid")

func _street_views(t,cam: Camera3D,world) -> void:
	for plot in world.street_plots:
		if plot.id!="street_plot":
			continue
		var n: int = plot.number
		var m: Vector2 = plot.o+plot.u*plot.len*0.5
		var along: Vector2 = plot.u
		var out := Vector2(-along.y,along.x)
		var rear: Vector2 = (plot.rear.front()+plot.rear.back())*0.5
		for v in ["alto","calle","paso"]:
			if v=="alto":
				var mid: Vector2 = m+out*rear.y*0.5+along*(rear.x-plot.len*0.5)*0.5
				cam.fov = 49
				cam.position = MapData.at(mid+out*12,32)
				cam.look_at(MapData.at(mid,1))
			elif v=="calle":
				var dist: float = {407:8.1,156:6.48,121:7.8,336:10.4,117:5.95,131:6.93,308:6.0}[n]
				cam.fov = 81 if n==121 else 77
				cam.position = MapData.at(m+out*dist-along*plot.len*(0.05 if n in [121,156,336] else 0.21),1.81)
				cam.look_at(MapData.at(m,2.14))
			elif plot.gate!=Vector2.ZERO:
				var p: Vector2 = plot.o+along*(plot.gate.x+plot.gate.y)*0.5
				cam.fov = 76
				cam.position = MapData.at(p+out*3.22+along*1.19,1.64)
				cam.look_at(MapData.at(p,1.73))
			else:
				cam.fov = 66
				var offset: float = -(plot.len*0.5+4.0) if n==156 else (plot.len*0.5+6)
				cam.position = MapData.at(m+along*offset+out*6.2,2.21)
				cam.look_at(MapData.at(m+out*rear.y*0.28,1.85))
			await t._frames(3)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/solar_%s%d.jpg"%[v,n],0.94)
