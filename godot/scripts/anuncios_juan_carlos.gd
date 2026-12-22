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
	<path fill="#26664b" d="M1-9Q-19-28 15-49Q22-22 1-9M4 23Q-32 31-39 2Q-8 0 4 23"/></g>""",true],
	["MERKOCARRY","SUPERMERCADO  ·  SANTA ANA",0xffffff,0xaff280,"#104385","#eff6dc",
	"""<g stroke="#143365" stroke-width="8">
	<rect x="-63" y="-89" width="38" height="112" rx="18" fill="#ffb534" transform="rotate(-16 -44 -33)"/>
	<path fill="#48ad67" d="M-25-37Q-50-82-10-79Q5-120 26-75Q74-90 40-30z"/>
	<circle cx="56" cy="-35" r="31" fill="#f25732"/>
	<path fill="#70c951" d="M-105-34H105L82 57H-82Z"/>
	<rect x="-115" y="-42" width="230" height="23" rx="9" fill="#369e4c"/>
	<path stroke-width="11" d="M-56 2l6 31M-19 2l2 31M19 2l-2 31M56 2l-6 31"/>
	<path d="M-86 79H86"/></g>""",false],
	["LOS SORPASSO","PIZZERÍA  ·  BURGUER",0xfffaeb,0xffdc99,"#ac222b","#ffd38e",
	"""<path fill="#692724" d="M-117 66V23a117 117 0 0 1 234 0V66z"/>
	<path fill="#e35331" d="M-108 58V23a108 108 0 0 1 216 0V58z"/>
	<path stroke="#843226" stroke-width="8" d="M-110 9H110M-91-37H91M0-85V-37M-64-37V9M64-37V9"/>
	<path fill="#291b25" stroke="#fff1ce" stroke-width="12" d="M-70 55V27a70 70 0 0 1 140 0V55z"/>
	<path fill="#ff8d2b" d="M-35 45Q-61 23-38 2L-30 20Q-11 0-19-24Q13-13 12 13L32-5Q57 21 29 45Z"/>
	<path fill="#fff49e" d="M-20 45L0 9L18 45Z"/>
	<path stroke="#5b2824" stroke-width="20" d="M-122 65H122"/>""",false],
	["GALAXY RECRESS","RECREATIVOS",0xffda56,0x9feef4,"#221547","#6140b0",
	"""<g stroke="#180f36" stroke-width="8">
	<path d="M0-43V28" stroke-width="24"/><path d="M0-43V28" stroke="#e1f3ff" stroke-width="8"/>
	<circle cy="-56" r="42" fill="#ff3862"/>
	<path d="M-105 43L-80 7H80L105 43V85H-105Z" fill="#3ba7d2"/>
	<path d="M-104 42H104V84H-104Z" fill="#225ba5"/>
	<ellipse cx="57" cy="21" rx="20" ry="12" fill="#ffda56"/></g>
	<path fill="none" stroke="#fff" stroke-width="10" d="M-22-60Q-21-76-5-78"/>
	<path fill="#ffda56" d="M-90-73h12v17h17v12h-17v17h-12v-17h-17v-12h17zM89-107l7 23 22 6-22 6-7 22-7-22-22-6 22-6z"/>""",false],
	["MERCAMONA","SUPERMERCADO",0x087445,0x164637,"#fffdf1","#1f9a55",
	"""<circle r="116" fill="#f6f1e2"/>
	<g fill="#8a5a36"><circle cx="-69" cy="-17" r="28"/><circle cx="69" cy="-17" r="28"/></g>
	<g fill="#e9c9a0"><circle cx="-69" cy="-17" r="15"/><circle cx="69" cy="-17" r="15"/></g>
	<ellipse rx="64" ry="70" fill="#8a5a36"/><ellipse cy="19" rx="46" ry="42" fill="#e9c9a0"/>
	<g fill="#2a1c12"><ellipse cx="-21" cy="-17" rx="8" ry="10"/><ellipse cx="21" cy="-17" rx="8" ry="10"/></g>
	<ellipse cy="31" rx="20" ry="6" fill="#6a3a26"/>""",false],
	["Miguel Ángel","BURGER  ·  PIZZERÍA",0xa9d7ff,0xfff6df,"#182444","#ad1641",
	"""<g stroke="#481e24" stroke-width="7">
	<rect x="-94" y="39" width="188" height="48" rx="23" fill="#ee993f"/>
	<rect x="-110" y="9" width="220" height="46" rx="23" fill="#87402d"/>
	<path fill="#ffde54" d="M-103 11H-15L29 41L65 11H103V-5H-103Z"/>
	<rect x="-96" y="-31" width="192" height="36" rx="13" fill="#fa4337"/>
	<path fill="#84bf41" d="M-102-36Q-132 2-84-5Q-58-30-31-9Q-6 7 19-9Q41-28 77-8Q122 4 104-36Z"/>
	<path fill="#ffbd58" d="M-106-32C-103-120 103-120 106-32Z"/></g>
	<path stroke="#fffbce" stroke-width="8" d="M-60-56l8-5M-25-79l8 5M6-53l8-5M38-73l9 5M67-54h7"/>""",true],
	["Kroketa","MODA  ·  CALLE DEL SANTO",0x812849,0x4c263a,"#ffe7de","#b64967",
	"""<path stroke="#ffdb9e" stroke-width="9" fill="none" d="M-10-83a13 13 0 1 1 14 12V-58L-99-9H99L4-58"/>
	<path fill="#451939" d="M-50-53L-27-63Q0-17 27-63L50-53Q26-20 33 0Q72 31 89 83Q0 110-89 83Q-72 31-33 0Q-26-20-50-53Z"/>
	<path fill="#ffcf88" d="M-33-8H33V5H-33Z"/>
	<path stroke="#863654" stroke-width="8" d="M-19 22L-43 76M19 22L43 76M0 22V81"/>
	<path fill="#ffedc8" d="M85-96l7 20 17 6-17 5-7 20-6-20-18-5 18-6z"/>""",true],
	["TODOPIZZA","PIZZERÍA",0xb61b1a,0x692429,"#fff6df","#c8281e",
	"""<circle r="120" fill="#fff6df"/><circle r="104" fill="#d78b3c"/><circle r="86" fill="#ffda56"/>
	<path stroke="#d78b3c" stroke-width="4" d="M-85 0H85M-43-74L43 74M-43 74L43-74"/>
	<g fill="#b8281e"><circle cx="-46" cy="-27" r="17"/><circle cx="46" cy="-27" r="17"/>
	<circle cy="-54" r="17"/><circle cy="54" r="17"/><circle cx="-46" cy="27" r="17"/><circle cx="46" cy="27" r="17"/></g>
	<circle r="12" fill="#368340"/>""",false],
	["MasAhorro","SUPERMERCADO  ·  LAS VIÑAS",0x263344,0x263344,"#ffcf38","#193847",
	"""<g transform="rotate(-14)">
	<path d="M-68-47L0-100L68-47V95H-68Z" fill="#f8f3df"/>
	<circle cy="-62" r="11" fill="#193847"/>
	<path stroke="#ed7331" stroke-width="8" fill="none" d="M0-62Q-28-102 5-119"/>
	<g stroke="#d73926" stroke-width="14" fill="none"><path d="M-35 65L35-23"/>
	<circle cx="-25" cy="-15" r="15"/><circle cx="25" cy="56" r="15"/></g></g>""",false],
	["TELE DÜRUM","KEBAB  ·  PIZZERÍA",0xfff5dc,0xffda6b,"#a51c28","#ffc652",
	"""<g transform="rotate(19)" stroke="#652f23" stroke-width="6">
	<path fill="#f1b85e" d="M-70-34Q-76-108 0-108Q76-108 70-34L42 92H-42Z"/>
	<path fill="#73a83d" d="M-67-36Q-108-68-68-80Q-57-115-29-93Q-7-130 21-97Q64-122 61-81Q98-86 66-29Z"/>
	<circle cx="-30" cy="-64" r="23" fill="#d73429"/><circle cx="22" cy="-69" r="21" fill="#d73429"/>
	<path fill="#a24e2d" d="M-51-38L-4-78L23-55L54-66L64-30L4-6Z"/>
	<path fill="#ffedb9" d="M-71-49L0-12L71-49L40 104H-40Z"/>
	<path fill="#eb4531" d="M-59 8L57 23L51 54L-52 40Z"/></g>""",false],
	["Cafetería Rize","AVENIDA JUAN CARLOS I",0xffedcd,0xffc270,"#402536","#d2834a",
	"""<path stroke="#fff1d4" fill="none" stroke-width="11" d="M-42-55C-65-78-24-87-44-110M-4-55C-29-76 13-90-4-113M34-55C9-77 49-88 30-113"/>
	<path stroke="#fff1d4" fill="none" stroke-width="18" d="M63-20Q129-36 107 12Q96 33 64 30"/>
	<path fill="#fff1d4" d="M-93-29H82Q81 65 21 67H-31Q-91 62-93-29"/>
	<ellipse cx="-5" cy="-28" rx="88" ry="19" fill="#f2d8af"/>
	<ellipse cx="-5" cy="-25" rx="73" ry="12" fill="#50271f"/>
	<path fill="#fff1d4" d="M-123 74H116L83 93H-90Z"/>""",true]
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
