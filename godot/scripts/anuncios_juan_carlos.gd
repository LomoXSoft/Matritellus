extends RefCounted
## Original artwork on an 820 x 296 sheet. Only today's print lives on the GPU.
const SCRIPT := preload("res://assets/fuentes/KaushanScript-Regular.ttf")
# Name, strapline, two inks, paper, circle, drawing centred on (0,0), brush lettering.
const LIST := [
	["LA PARTIDA","TAPERÍA  ·  BAR",0xfff6df,0xffbd63,"#202532","#ffbf60",
	"""<g transform="rotate(-7)">
	<rect x="-81" y="-105" width="162" height="218" rx="22" fill="#b92325"/>
	<rect x="-81" y="-95" width="156" height="188" rx="18" fill="#e1392e"/>
	<path fill="#202532" d="M-70-39v-25q0-22 20-22H-9v47zM0-86h43q20 0 20 22v25H0zM-70 31v-29H-8v29zM0 31v-29h63v29z"/>
	<path fill="#fff3ce" d="M-70-29H63v21H-70zM-34 74H25v12H-34z"/>
	<path stroke="#e1392e" stroke-width="7" d="M-44-19H38"/>
	<path stroke="#202532" stroke-width="9" d="M-27 53H20M-27 66H20M-88 99H83"/>
	<g fill="#fff3ce"><circle cx="-56" cy="61" r="13"/><circle cx="49" cy="61" r="13"/></g></g>""",false],
	["CASH MOVER","MUEBLES  ·  SOFÁS  ·  COCINAS",0xffdc44,0xffffff,"#164294","#2760bc",
	"""<g stroke="#122949" stroke-width="8"><path d="M-85 48v32M85 48v32"/>
	<rect x="-90" y="-73" width="180" height="120" rx="23" fill="#ffda38"/>
	<path d="M0-70V0M-52-38h12M40-38h12"/>
	<rect x="-83" y="-6" width="166" height="52" rx="18" fill="#fff2a1"/>
	<path fill="#ffb823" d="M-116-8a22 22 0 0 1 44 0V26H72V-8a22 22 0 0 1 44 0V42Q116 64 96 64H-96Q-116 64-116 42z"/></g>""",false],
	["Tetoqa","MODA  ·  COMPLEMENTOS",0x372433,0x923b5e,"#fff4e5","#f2bbba",
	"""<path stroke="#542f46" stroke-width="11" fill="none" d="M-43-15V-49a43 43 0 0 1 86 0v34"/>
	<path fill="#542f46" d="M-74-38H74L91 87H-91z"/>
	<path fill="#a83859" d="M-74-38H74L54 21H-54z"/>
	<rect x="-14" y="6" width="28" height="32" fill="#f3bf67" rx="5"/>
	<path fill="#fff4e5" d="M76-90l6 19 18 5-18 6-6 18-5-18-19-6 19-5zM-91 15l4 14 14 4-14 4-4 14-4-14-14-4 14-4z"/>""",true],
	["El Reencuentro","RESTAURANTE",0xfff5dd,0xffd393,"#542333","#2a6755",
	"""<g stroke="#fff5dd" stroke-width="8" fill="none"><circle r="71"/><circle r="52" stroke-width="3"/>
	<path d="M-108-52v39q12 18 24 0v-39M-96-52V62M95-52V62M95-52Q75-26 83 11H95"/></g>
	<path fill="#ffc365" d="M-34-4Q-4-36 27-9L43-23V17L27 5Q-4 31-34-4"/><circle cx="-16" cy="-6" r="4" fill="#542333"/>""",true],
	["ÓPTICA CORSA","GAFAS  ·  LENTILLAS",0x074936,0x195d51,"#eff8ee","#b6e4cc",
	"""<g transform="rotate(-11)" stroke="#075143" stroke-width="15" fill="#fafff7">
	<path d="M-125-30l26 7M-19-6Q0-25 19-6M125-30l-26 7" fill="none"/>
	<circle cx="-60" r="47"/><circle cx="60" r="47"/>
	<path stroke="#6ac69e" stroke-width="9" d="M-85 2l19-20M-68 13l26-27M36 2l19-20M53 13l26-27"/></g>""",false],
	["Pizzería Toti","PIZZA AL HORNO",0xfff4da,0xffdc81,"#ab3024","#f8b745",
	"""<g transform="rotate(17)"><path fill="#fff1b4" d="M-108-57Q0-120 108-57L0 123z"/>
	<path stroke="#b65c21" stroke-width="29" fill="none" d="M-102-59Q0-118 102-59"/>
	<path stroke="#ffe199" stroke-width="15" fill="none" d="M-102-62Q0-120 102-62"/>
	<g fill="#cd412d"><circle cx="-44" cy="-29" r="19"/><circle cx="41" cy="-17" r="20"/><circle cx="-6" cy="49" r="17"/></g>
	<path fill="#26664b" d="M1-9Q-19-28 15-49Q22-22 1-9M4 23Q-32 31-39 2Q-8 0 4 23"/></g>""",true]
]

static func poster(ad: Array) -> Texture2D:
	var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="820" height="296">
	<rect width="820" height="296" fill="%s"/>
	<circle cx="676" cy="148" r="171" fill="%s"/>
	<path stroke="#%06x" stroke-width="4" d="M43 166H472"/>
	<g transform="translate(676 148)" stroke-linejoin="round" stroke-linecap="round">%s</g></svg>""" % [ad[4],ad[5],ad[3],ad[6]]
	var img := Image.new()
	if img.load_svg_from_string(svg) != OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
