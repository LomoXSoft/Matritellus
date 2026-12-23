extends RefCounted
## Small, original vector drawings in the same 100-unit space as the bag atlas.
## Rasterise each only when a counter, pocket or storage list first needs it.
static var _cache := {}

static func texture(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var body := _picture(id)
	if body.is_empty():
		return null
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><g stroke="#452b1e" stroke-width="2.8" stroke-linejoin="round" stroke-linecap="round">' + body + '</g></svg>'
	var img := Image.new()
	if img.load_svg_from_string(svg,3.0) != OK:
		return null
	img.generate_mipmaps()
	_cache[id] = ImageTexture.create_from_image(img)
	return _cache[id]

static func _o(x: float,y: float,rx: float,ry: float,fill: String) -> String:
	return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#%s"/>' % [x,y,rx,ry,fill]

static func _p(path: String,fill: String) -> String:
	return '<path d="%s" fill="#%s"/>' % [path,fill]

static func _line(path: String,col := "fff0bc",w := 3) -> String:
	return '<path d="%s" fill="none" stroke="#%s" stroke-width="%d"/>' % [path,col,w]

static func _picture(id: String) -> String:
	var s := ""
	match id:
		"roster":
			s = _p("M31 12 H69 L73 23 V79 L68 89 Q50 94 32 89 L27 79 V23 Z","232731")
			s += _o(50,13,19,5,"b8c5c6")+_o(46,12,5,1.8,"727983")
			s += _line("M32 24 V76","505667",4)+_line("M32 84 Q50 89 68 84","cbd1d7")
			s += _p("M33 35 L65 24 L64 39 L54 49 L66 66 L55 62 L47 52 L36 71 L44 39 L52 35 L50 44 L57 34 Z","b2fa27")
			s += _line("M38 76 L62 70","b2fa27",2)
		"gaseosa":
			s = _p("M42 13 H58 L59 32 Q71 40 71 50 V86 Q50 94 29 86 V50 Q29 40 41 32 Z","96dbda")
			s += _line("M37 78 V47 L47 30 V20","e5ffff",5)
			s += _p("M29 51 L71 46 V69 L29 74 Z","ce333c")+_o(49,60,8,8,"fff7d4")
			s += _p("M40 17 V8 H60 V17 Z","fff3d4")+_line("M40 11 L36 23 H64 L60 11","73777c",3)
		"m_cebolla":
			s = _p("M49 10 Q51 25 68 31 C103 49 81 86 50 86 C14 86 2 47 29 32 Q45 24 49 10","e09a51")
			s += _line("M47 29 Q21 54 41 76 M55 34 Q72 57 57 78","ffdda2",5)
			s += _line("M47 85 L41 91 M51 85 V93 M55 85 L61 91","663c26")
		"m_ajo":
			s = _p("M49 39 L39 11 L50 7 L58 42","e6d994")
			for i in [0,4,1,3,2]:
				s += _o(22+i*14,57,15,19+7*(2-abs(i-2)),"fff4db" if i%2==0 else "e5cbdd")
			s += _line("M49 45 Q42 60 49 72","d9b9be")
		"m_patata":
			for pos in [[34,40],[66,51],[36,68]]:
				var x: int = pos[0]
				var y: int = pos[1]
				s += _o(x,y,25,18,"d7a456")+_o(x+9,y-3,1,1,"7d5329")+_o(x-7,y+6,1,1,"865e2b")
				s += _line("M%d %d l8 -3"%[x-15,y-6])
		"m_calabacin":
			s = _p("M73 23 L82 8 L92 17 L81 31 C60 91 19 103 10 76 C3 48 53 59 73 23","427b38")
			s += _line("M23 70 Q54 64 72 35","b3d56d",5)+_line("M69 23 L81 32","facf58",5)
		"m_huevos":
			s = _p("M7 48 L19 18 H83 L93 48 L80 80 H19 Z","89b9b8")
			for j in 2:
				for i in 3:
					s += _o(25+i*25,34+j*21,12,17,"f4c18b" if (i+j)%2==0 else "fff4d8")
			s += _p("M8 57 L27 66 L50 59 L73 66 L92 57 L84 83 H16 Z","6bacac")
		"m_almortas":
			s = _p("M24 10 H77 L73 25 L82 82 L74 90 H19 L24 25 Z","efd39a")
			s += _line("M26 21 H74 M24 81 H77","ac4436",6)+_o(50,52,21,21,"fffae5")
			s += _p("M35 57 L47 40 L54 46 L61 41 L66 57 Q52 70 35 57","cb9e52")
		"m_geranio","m_albahaca","m_claveles":
			var flowers := id != "m_albahaca"
			for i in 3:
				var x := 25+i*25
				var y := 30 if i!=1 else 18
				s += _line("M50 72 L%d %d"%[x,y],"42723c",5)
				s += _o(x+(-3 if i!=2 else 3),y+17,13,9,["619e40","84b943","589140"][i])
				if flowers:
					for k in 5:
						s += _o(x+cos(k*TAU/5)*8,y+sin(k*TAU/5)*8,7.2,7.2,"ea3950" if id=="m_geranio" else "ef7696")
					s += _o(x,y,5,5,"ffd55d")
				else:
					s += _p("M%d %d q-18 -9 -6 -24 q19 4 6 24"%[x,y+6],"95cc56")
			var clay := "c35c36" if id=="m_geranio" else "428396"
			s += _p("M24 59 H76 L69 90 Q50 96 31 90Z",clay)+_p("M20 53 H80 V64 H20Z",clay)+_line("M32 73 H68")
		"m_oso":
			for x in [24,76]:
				s += _o(x,22,12,12,"bc733f")+_o(x,22,6,6,"f3cf96")
				s += _o(x,63,12,15,"b97743")
			s += _o(50,65,21,24,"c6814b")+_o(50,69,13,14,"f9d99d")
			s += _o(50,36,29,25,"c6814b")+_o(50,44,14,10,"ffdfac")+_o(50,40,5,3,"3e241e")
			for x in [38,62]:
				s += _o(x,33,2,3,"271b15")+_o(50+(x-50)*1.62,82,12,11,"b97743")
			s += _p("M37 54 L63 63 V54 L37 63Z","d43a31")
		"m_pelota":
			s = _o(50,51,39,39,"e85245")+_p("M14 37 Q52 58 86 37 A39 39 0 0 1 87 64 Q50 89 13 64 A39 39 0 0 1 14 37","ffcb49")
			s += _line("M13 51 Q50 75 87 51","2b7499",10)+_line("M27 29 Q36 19 46 20","ffdfb4",6)
		"m_melocoton","m_naranja","m_tomate":
			var fruit := "f7a048" if id=="m_melocoton" else ("ec4b32" if id=="m_tomate" else "ff8b1c")
			for p in [Vector2(50,36),Vector2(30,65),Vector2(69,66)]:
				s += _o(p.x,p.y,22,20,fruit)
				s += _p("M%s %s q-17 -2 -15 -13 q13 -2 15 13 q5 -14 15 -10 q0 10 -15 10"%[p.x,p.y-15],"559c42")
				s += _line("M%s %s q-6 2 -7 8"%[p.x-8,p.y-9])
				if id=="m_melocoton":
					s += _line("M%s %s q11 11 4 27"%[p.x+2,p.y-11],"d96837",2)
		"m_churros","m_porra":
			var n := 6 if id=="m_churros" else 2
			for i in n:
				var x := 50+(i-(n-1)*0.5)*(12 if n==6 else 28)
				var path := "M%s %s L%s 76"%[x,12+6*(i%2),x*0.55+22]
				var w := 12 if n==6 else 22
				s += _line(path,"522b18",w+3)+_line(path,"de8631",w)+_line(path,"ffc55c",3)
			s += _p("M14 44 L86 51 L69 91 H31 Z","fff3d4")+_line("M25 57 L78 62 M29 66 L74 71","ba4b32",4)
		"m_helado":
			s = _p("M23 41 H77 L50 94 Z","e9ad53")+_line("M34 59 L64 46 M43 74 L66 60 M60 74 L33 52","9b5626",2)
			s += _o(37,34,22,22,"ffd9af")+_o(62,36,22,22,"f391ac")+_line("M49 32 Q54 19 66 23")
		"m_polo":
			s = _p("M45 61 H55 V91 Q50 96 45 91Z","e2a767")+_p("M27 67 V26 Q28 5 50 5 Q73 5 73 26 V67 Q50 71 27 67Z","ffe04c")+_line("M40 23 V55 M56 23 V55","fff4b1",6)
		"m_queso":
			s = _p("M8 57 L64 18 Q89 23 93 41 V72 L8 86Z","efb640")+_p("M8 57 L64 18 Q89 23 93 41 Z","fff2aa")+_p("M82 42 L93 41 V72 L82 74Z","835134")
			for p in [Vector2(30,69),Vector2(54,58),Vector2(69,66)]:
				s += _o(p.x,p.y,4,4,"ce832a")
		"m_chorizo":
			var arc := "M29 22 C-24 106 124 106 71 22"
			s = _line("M26 23 L50 6 L74 23","9a744e",4)+_line(arc,"49251d",25)+_line(arc,"ac3823",19)+_line("M22 30 Q12 60 35 68","e6783e",4)
			s += _o(71,21,10,7,"ec8661")+_o(28,21,10,7,"ec8661")
		"m_pipas","m_quicos":
			s = _p("M10 28 L90 28 L48 94Z","ecbc77")+_o(50,28,40,17,"8c582d")
			for j in 17:
				s += _o(19+j%6*12,18+floori(j/6.0)*9+(j%2)*4,5,8,"5b5148" if id=="m_pipas" else "ffc54e")
			s += _p("M11 33 L83 43 L48 94Z","fff4d8")+_line("M28 52 L69 59","cf542e",5)
		"m_melon":
			s = _o(50,52,43,32,"91a43b")
			for i in [-2,-1,0,1,2]:
				s += _line("M12 52 Q50 %d 88 52"%[52+27*i],"40672e",4)
			s += _line("M87 52 Q96 46 92 42","51391d",4)
		"m_sandia":
			s = _p("M6 39 Q50 8 94 39 Q87 78 50 83 Q13 79 6 39","6fa748")+_p("M6 39 Q50 8 94 39 C78 82 22 82 6 39","fa5c5c")
			for j in 5:
				s += _o(27+12*j,40+11*(j%2),1.6,3,"422022")
		"m_torta","m_rosquillas":
			s = _o(50,72,43,16,"e9dfbc")
			for j in 3:
				var x := 30+j*20 if id=="m_rosquillas" else 50
				var y := 62-j*14
				var r := 22 if id=="m_rosquillas" else 34
				s += _o(x,y,r,16,"cb732d")+_o(x,y-6,r,15,"efb34d")+_line("M%d %d q8 -9 19 -8"%[x-16,y-6])
				if id=="m_rosquillas":
					s += _o(x,y-5,8,5,"704123")
		"m_aceitunas","m_berenjena":
			s = _p("M27 21 H73 Q84 24 83 40 V79 Q83 89 73 89 H27 Q17 89 17 79 V40 Q16 24 27 21Z","dfdcaa")
			for j in 12:
				s += _o(30+j%3*20,36+floori(j/3.0)*14,9,10,["829237","a1aa38","647830"][j%3] if id=="m_aceitunas" else "92607b")
			s += _p("M22 12 H78 V24 H22Z","d34e32")+_line("M24 33 V67","fff7e2",4)
		"m_pijama","m_chandal":
			s = _p("M32 13 Q50 24 68 13 L94 39 L80 60 L71 51 L73 89 H27 L29 51 L20 60 L6 39Z","94c8ed" if id=="m_pijama" else "2076b7")
			if id == "m_pijama":
				s += _line("M34 22 V85 M42 26 V85 M58 26 V85 M66 22 V85","fff4d2",4)
			else:
				s += _line("M9 39 L33 17 M91 39 L67 17 M31 42 H69","ffe8aa",5)
			s += _line("M50 24 V88","382d28",3)+_p("M32 13 L50 18 L68 13 L59 32 L50 24 L41 32Z","f3ede4")
		"m_hilo","m_tela":
			s = _p("M27 17 H73 V83 H27Z","e2ae69")+_o(50,18,26,10,"f8df98")+_o(50,18,10,5,"5b3e31")
			s += _p("M22 29 Q50 37 78 29 V78 Q50 90 22 78Z","3898ae")
			if id == "m_hilo":
				for i in 6:
					s += _line("M26 %d l48 -6"%[41+7*i],"8bdecd",2)
				s += _line("M73 66 Q96 60 89 87","33788c",4)
			else:
				s += _p("M42 35 L87 25 L86 80 L42 91Z","5bc7b6")
				for j in 6:
					s += _o(54+j%2*20,43+floori(j/2.0)*16,4,4,"fff5cd")
		"m_cactus":
			s = _line("M50 72 V20 M50 48 H28 V34 M50 40 H72 V24","412d20",20)+_line("M50 72 V20 M50 48 H28 V34 M50 40 H72 V24","66a244",14)
			s += _o(50,12,7,6,"ffc742")+_o(28,26,6,6,"f66a85")+_o(72,16,6,6,"f66a85")
			s += _p("M25 66 H75 L67 91 H33Z","bf613d")+_p("M22 60 H78 V70 H22Z","ee9750")
		"m_muneca":
			s = _line("M37 69 V88 M63 69 V88 M30 56 L17 68 M70 56 L83 68","643b28",13)
			s += _p("M39 43 H61 L79 80 H21Z","cf4955")+_line("M30 72 H70")
			for x in [20,80]:
				s += _o(x,32,12,12,"744635")+_o(x,18,8,7,"d8475b")
			s += _o(50,32,25,24,"ffdaa8")+_p("M25 29 Q27 5 50 7 Q73 5 75 29 Q60 26 54 18 Q43 30 25 29","75452c")
			s += _o(40,36,2,3,"34221a")+_o(60,36,2,3,"34221a")+_line("M45 45 Q50 50 55 45","a9403c")
		"m_chocolate","m_horchata","m_te":
			s = _p("M70 34 Q106 32 91 56 Q84 69 67 68Z","e8d4af")+_p("M10 28 H78 L71 78 Q43 90 18 78Z","f3ede1")
			s += _o(44,28,34,10,{"m_chocolate":"723625","m_te":"ad671a","m_horchata":"f4dfb8"}[id])+_line("M17 53 Q43 61 74 53","428999",8)
			if id == "m_te":
				s += _o(50,25,12,5,"7ab04f")
			elif id == "m_horchata":
				s += _line("M55 29 L62 9 H78","d03948",5)
			else:
				s += _line("M24 28 Q39 21 55 25","d99a6d")
		"m_garrapinas","m_cacahuetes","m_gominolas":
			s = _p("M13 18 Q50 22 87 18 L80 85 Q50 95 20 85Z","f6dfb4")
			for i in 12:
				var col: String = ["e15d50","84b83b","ffbd25","b76394"][i%4] if id=="m_gominolas" else ("b25323" if id=="m_garrapinas" else "efb972")
				s += _o(32+i%3*18,32+floori(i/3.0)*14,8,10,col)
			s += _p("M10 10 H90 V22 H10Z","3c86aa")
		"m_mantecao","m_flor":
			s = _o(50,61,44,28,"f8ebd4")
			for i in 8:
				var t := TAU*i/8
				s += _o(50+cos(t)*22,50+sin(t)*19,13,12,"ebad59")
				if id=="m_flor":
					s += _o(50+cos(t)*22,50+sin(t)*19,6,6,"fff2de")
			s += _o(50,50,17,14,"f7cc80")
		"m_pimientos":
			for i in 3:
				s += _p("M%d 33 q4 24 -7 54 q26 -12 29 -48 q0 -24 -22 -6"%[16+i*26],["699a34","ed4939","fdb347"][i])
				s += _line("M%d 28 l-4 -14"%[26+i*26],"395b30",6)
		"m_agua":
			s = _p("M16 32 H86 V57 H43 L34 84 H15 L24 55 H16Z","42a7cc")+_p("M83 35 H95 V53 H83Z","ffd04d")
			s += _p("M23 18 H65 V32 H23Z","f78134")+_line("M32 44 H68")
		"m_tijeras":
			s = _p("M30 68 L78 10 Q78 31 44 66Z M69 68 L22 10 Q25 35 56 68Z","cbd7d3")
			for x in [28,72]:
				s += _o(x,73,14,15,"ee7059")+_o(x,73,7,8,"fff5cf")
			s += _o(50,48,4,4,"eabd58")
		"m_cinta":
			s = _p("M49 41 L94 65 L79 82 L45 66Z","eebd66")+_o(41,49,32,32,"f8d698")+_o(41,49,17,17,"966245")+_o(45,52,10,12,"fff3cc")
		"m_cubo","m_olla":
			s = _p("M16 36 H84 L76 82 Q50 93 24 82Z","45a6b0" if id=="m_cubo" else "b4bec5")+_o(50,36,35,10,"e8edef")
			if id=="m_cubo":
				s += _line("M17 45 Q50 -19 83 45","604838",4)
			else:
				s += _line("M8 47 H20 M81 47 H93 M44 22 H56","46312c",9)+_o(50,31,30,6,"96a7b3")
		"m_babuchas":
			for x in [30,70]:
				s += _o(x,52,17,37,"efbf71")+_p("M%d 51 q1 -28 18 -41 q18 16 17 41Z"%[x-17],"cb6340")+_o(x,31,5,5,"ffdd64")
		"m_monedero":
			s = _p("M25 29 H75 Q96 68 81 80 Q50 93 19 80 Q4 68 25 29Z","c05148")
			s += _line("M18 45 L26 27 H74 L82 45","eab850",6)+_o(44,23,6,6,"eac658")+_o(56,23,6,6,"eac658")
			s += _line("M22 63 Q50 82 78 63","ffa67a",3)
	return s
