extends RefCounted

func run(t,g) -> void:
	var signs = g.world.senales_urbanas
	var monument = g.world.glorieta_santa_ana
	var street = g.world.salida_santa_ana
	t._check(signs!=null and monument!=null and street!=null,"Santa Ana built")
	if signs==null or monument==null or street==null:
		return
	for hero in ["DonQuijote","SanchoPanza"]:
		var figure = monument.get_node_or_null(hero)
		t._check(figure!=null and not figure.find_children("*","MeshInstance3D",true,false).is_empty() and figure.find_children("*","CharacterBody3D",true,false).is_empty() and is_equal_approx(figure.position.y,monument.BASE),hero+" cast on the plinth without a live NPC")
	var local_names := []
	for b in signs.posts:
		if b.get_meta("panel")=="local":
			for child in b.get_children():
				if child is Label3D:
					local_names.append(child.text)
	t._check("Manchamiga" in local_names,"fictional destination on the sign facing Santa Ana")
	var types := {}
	var standing := true
	var closest := INF
	var margin := INF
	var spacing := INF
	var twins := []                      # the two discs side by side on each splitter of the south access (acceso_sur.gd)
	var correct := true
	for i in signs.posts.size():
		var b: RigidBody3D = signs.posts[i]
		var p := Vector2(b.position.x,b.position.z)
		var k: String = b.get_meta("panel")
		types[k] = types.get(k,0)+1
		standing = standing and b.freeze and b.get_meta("kind","")=="sign" and b.collision_layer==16
		for j in i:
			var apart: float = b.position.distance_to(signs.posts[j].position)
			if b.has_meta("pie") and signs.posts[j].has_meta("pie") and k=="keep" and signs.posts[j].get_meta("panel")=="no" and apart<1.55:
				twins.append(apart)
				continue
			spacing = minf(spacing,apart)
		if i<signs.fixed:
			for seg in MapData.segs:
				if seg.road.k==0:
					closest = minf(closest,p.distance_to(MapData.seg_point(seg,p)))
		else:
			margin = minf(margin,MapData.road_edge_dist(p))
			var src: Vector2i = b.get_meta("source")
			var u: Vector2 = MapData.nodes[src.x].direction_to(MapData.nodes[src.y])
			if k=="no":
				correct = correct and not g.traffic.one_way_ok(src.x,src.y)
				u = -u
			correct = correct and Vector2(sin(b.rotation.y),cos(b.rotation.y)).dot(u)>0.99
	t._check(types.get("walk",0)>8 and types.get("no",0)>0 and signs.fixed==54 and signs.has_node("Bracket_no_right") and types.get("real_crossing",0)==1 and signs.has_node("Bracket_real_crossing") and signs.has_node("Bracket_no") and types.get("alto_crossing",0)==1 and types.get("alto_parking",0)==2 and types.get("stop",0)==4 and types.get("alto_pair",0)==1 and types.get("alto_guide",0)==1 and types.get("thirty",0)==1 and types.get("yield",0)>=7 and types.get("hump",0)==2 and types.get("limit",0)==1,"street furniture %s"%str(types))
	t._check(correct and standing,"standing breakable signs matching the traffic directions")
	t._check(spacing>1.55 and closest>2.65 and margin>0.3,"posts %.2f m apart or more, %.2f m from centre lines at the fork, %.2f m outside asphalt elsewhere"%[spacing,closest,margin])
	t._check(twins.size()==3 and twins.min()>0.95,"south access | the pairs of discs on the splitters %s"%str(twins))
	t._check(street.islands==5 and street.bars==52 and street.trees.size()==17,"five painted refuges, six crossings and two rows of trees")
	t._check(monument.discs==4 and MapData.on_deck(monument.CENTRE+Vector2(4.5,0)) and MapData.on_deck(monument.CENTRE+Vector2(2,0)),"four roundels and walkable stone tiers")
	var safe: bool = street.has_meta("landscaped_outdoors")
	for tinfo in street.trees:
		var root := Vector2(tinfo[0],tinfo[1])
		for seg in MapData.segs:
			if seg.road.k==0 and MapData.seg_point(seg,root).distance_squared_to(root)<9.0:
				safe = false
	t._check(safe,"all new trunks at least three metres from traffic axes")
	t._check(signs.lamps==38 and signs.layout.is_empty(),"Santa Ana, Turleque, Reyes Católicos, Ortega, Vista Alegre, Consuegra, Don Pedro and south access lamp posts and temporary crossing data released")
	var post: RigidBody3D = signs.posts[0]
	var before := post.global_transform
	var hit: Array = g.props.punch(post.get_meta("p"),Vector2.RIGHT)
	t._check(hit[0]==1 and not post.freeze,"one blow brings down the sign")
	g.props.mend(true)
	t._check(post.freeze and post.global_transform.is_equal_approx(before),"sign repaired in place")
