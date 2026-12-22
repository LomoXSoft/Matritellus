extends RefCounted

# A continuous panel over the same fitted cloth as all other aprons.
static func pockets() -> Texture2D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="360" height="160" viewBox="0 0 360 160">'
	for i in 3:
		svg += '<g transform="translate(%d 0)" stroke="#542f21" stroke-width="4" stroke-linejoin="round">' % (60+i*120)
		var fur: String = ["#fff0c9","#ecab57","#ffdaaa"][i]
		var ear: String = ["#482820","#bc692c","#643128"][i]
		svg += '<g transform="rotate(%d 0 43)">' % ((i-1)*12)
		svg += '<ellipse cy="44" rx="35" ry="33" fill="%s"/>' % fur
		for side in [-1,1]:
			svg += '<g transform="scale(%d 1)">' % side
			svg += '<path d="M22 18 Q58 6 46 56 Q26 69 22 18Z" fill="%s"/>' % ear
			svg += '<circle cx="13" cy="38" r="4" fill="#231812"/></g>'
		svg += '<ellipse cy="55" rx="20" ry="16" fill="#fff5da"/><ellipse cy="49" rx="8" ry="5" fill="#342122"/>'
		svg += '<path d="M-7 58 Q0 78 7 58Z" fill="#fa8186"/></g>'
		svg += '<path d="M-53 72 H53 V118 Q53 153 0 153 Q-53 153 -53 118Z" fill="#d92c48" stroke="#ad2039"/>'
		svg += '<path d="M-48 83 H48 M-40 129 Q0 158 40 129" fill="none" stroke="#ffbaad" stroke-width="3"/>'
		svg += '<path d="M0 128 Q-29 108 -13 100 Q-4 96 0 106 Q5 96 13 100 Q29 108 0 128" fill="#fff3dc" stroke="none"/>'
		for side in [-1,1]:
			svg += '<ellipse cx="%d" cy="74" rx="10" ry="9" fill="%s"/>' % [side*25,fur]
		svg += '</g>'
	var image := Image.new()
	image.load_svg_from_string(svg+"</svg>",2.0)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
