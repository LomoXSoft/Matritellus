extends RefCounted
## One atlas around the torso, with the opening at x=0 and the spine at 600.
## The patch on the back is her own "Mi gordita", signed just like the original.
const Art = preload("res://scripts/lienzos.gd")
const Parts = preload("res://scripts/parts.gd")

static func fabric() -> StandardMaterial3D:
	var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="360">
<rect width="1200" height="360" fill="#396692"/>
<path fill="#4778a6" d="M0 0H1200V92H893L600 50 307 92H0Z"/>
<path fill="#2b5076" d="M0 322H1200V360H0ZM289 0h19v322h-19zM892 0h19v322h-19z"/>
<g stroke="#cdb489" stroke-width="2.6" fill="none">
<path d="M0 86H307L600 44 893 86H1200M0 94H307L600 52 893 94H1200M0 328h1200M0 350h1200M295 0v322M905 0v322M22 0v322M1178 0v322"/>
<path stroke="#92afc9" d="M199 94l22 228M1001 94l-22 228M409 77l-18 245M791 77l18 245"/></g>
<rect x="462" y="46" width="276" height="204" rx="8" fill="#1e3755"/>
<rect x="467" y="49" width="266" height="194" rx="5" fill="#ffe4ad"/>
<g transform="translate(475 55) scale(.5 .45)">"""
	svg += '<rect width="500" height="400" fill="#205557"/>'+Art.WORKS.ch_croqueta[1]+Art.SIGN % "fff4d6"+"</g>"
	svg += """
<path fill="#274971" stroke="#f4d395" stroke-width="3" d="M54 102h134v82l-67 24-67-24z"/>
<path fill="#79a2c2" stroke="#eed5a6" stroke-width="3" d="M50 95h141v35l-70 15-71-15z"/>
<circle cx="121" cy="127" r="8" fill="#f3bd56"/>
<path fill="#f95368" stroke="#fff1d2" stroke-width="4" d="M167 83C135 57 118 105 170 128C218 93 187 62 167 83Z"/>
<circle cx="1089" cy="140" r="76" fill="#202c4c" stroke="#f4d395" stroke-width="6"/>
<path d="M29 289l92-39-55 35 73-25-57 37zM787 163l49-61-32 58 38-20-45 54z" fill="#ffc047"/>
<path d="M350 205l39-54-24 47 28-17-44 66zM1054 264l92-46-50 37 38-7-58 34z" fill="#f87273"/>"""
	var spots := [[71,224,10],[89,214,4],[174,270,6],[203,67,7],[360,268,10],[381,260,5],[401,247,4],
		[443,105,6],[756,207,9],[767,225,4],[853,86,9],[942,213,5],[1005,68,7],[1039,231,10],[1149,293,12],[1132,303,5]]
	for i in spots.size():
		var p: Array = spots[i]
		svg += '<circle cx="%d" cy="%d" r="%d" fill="#%s"/>' % [p[0],p[1],p[2],["fff3cb","ffd052","54e3bf","fd6870"][i%4]]
	var image := Image.new()
	image.load_svg_from_string(svg+"</svg>")
	var badge: Image = Parts.texture("res://assets/penas/nietos.png").get_image()
	if badge.is_compressed(): badge.decompress()
	badge.convert(image.get_format())
	badge.resize(126,122,Image.INTERPOLATE_LANCZOS)
	image.blend_rect(badge,Rect2i(0,0,126,122),Vector2i(1026,79))
	image.generate_mipmaps()
	var denim := StandardMaterial3D.new()
	denim.albedo_texture = ImageTexture.create_from_image(image)
	denim.roughness = 0.96
	return denim
