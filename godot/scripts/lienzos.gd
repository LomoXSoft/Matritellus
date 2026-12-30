extends RefCounted
## Original 5:4 canvases. Rasterise only on first exhibition or when hanging a
## purchased work. The street, the sales sheet and the house share the print.
# Only the easel, wall meshes and currently displayed thumbnails keep a texture
# alive. Seeing all fourteen over two weeks needn't reserve 20 MiB forever.
static var _prints := {}
const SIGN := '<path d="M443 367q2-12-10-2t-1 16l12-5 8-20-6 22q16-19 9 0l8-5-1 5 10-19-7 21 5-9 5 7 6-7-2 7m-13-12 1-2m16 2 1-2m-61 24 61-7" fill="none" stroke="#%s" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'

static func signature() -> Texture2D:
	var im := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="102" height="69" viewBox="415 342.5 85 57.5">'
	svg += '<g transform="translate(1 1)">'+SIGN % "39261d"+"</g>"+SIGN % "fff4d6"+"</svg>"
	im.load_svg_from_string(svg)
	return ImageTexture.create_from_image(im)

static func picture(id: String) -> Texture2D:
	var texture: Texture2D = _prints[id].get_ref() if _prints.has(id) else null
	if texture==null:
		var work: Array = WORKS[id]
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="600" height="480" viewBox="0 0 500 400"><rect width="500" height="400" fill="#%s"/>' % work[0]
		svg += work[1]
		# Her little brush signature, even on the empty canvas.
		if id!="boda": svg += SIGN % work[2]
		svg += '</svg>'
		var im := Image.new()
		if im.load_svg_from_string(svg) != OK:
			return null
		im.generate_mipmaps()
		texture = ImageTexture.create_from_image(im)
		_prints[id] = weakref(texture)
	return texture

static func canvas(model,id: String,custom: Texture2D = null) -> void:
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = custom if custom!=null else picture(id)
	paint.roughness = 1.0
	model._mats["canvas"] = paint
	# Looking at the picture from -Z, its left edge is +X.
	model.quad(Vector3(0.43,0.735,-0.032),Vector3(-0.43,0.735,-0.032),
		Vector3(-0.43,0.047,-0.032),Vector3(0.43,0.047,-0.032),"canvas",Vector3.FORWARD,
		[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])

const MILL := """<path d="M-19 26L-15 -34H15L20 26Q3 32 -19 26" fill="#fff3cd"/>
<path d="M8 -34H15L20 26 9 28" fill="#c08b68"/>
<path d="M-19 -34L0 -52 19 -34Z" fill="#57414a"/>
<path d="M-4 28V12H4V28M-4 -9H3V-1H-4" fill="#513838"/>
<g transform="translate(0 -35) rotate(26)" stroke="#4d3431" fill="none">
<path d="M-56 0H56M0 -56V56" stroke-width="3"/>
<path d="M-56 0V10H-14V0M14 0V-10H56V0M0 14H10V56H0M0 -14H-10V-56H0" stroke-width="2"/>
<path d="M-54 5H-14M14 -5H54M5 14V56M-5 -14V-56" stroke-width="9" stroke-dasharray="2 4"/>
</g>"""
const WORKS := {
	"boda":["fae0aa","""<path fill="#9c5744" d="M18 380V18H482V380Z"/>
<path fill="#c47d56" d="M30 380V26H470V380Z"/>
<path fill="#275552" d="M55 375V215a195 190 0 0 1 390 0v160Z"/>
<path fill="none" stroke="#f8d68d" stroke-width="4" d="M47 380V214a203 198 0 0 1 406 0v166M64 380V214a186 180 0 0 1 372 0v166"/>
<path fill="none" stroke="#e5b467" stroke-width="4" d="M241 47a17 17 0 1 0 1 0M260 47a17 17 0 1 0 1 0"/>
<path fill="#f3dbb9" d="M25 206H73V380H25ZM427 206H475V380H427Z"/>
<path fill="#efb870" d="M17 188H85V207H17ZM415 188H483V207H415Z"/>
<path fill="#2a3545" d="M39 382Q45 265 153 240Q261 236 279 382Z"/>
<path fill="#ffefdf" d="M123 245L172 365L202 248Z"/>
<path fill="#162435" d="M98 252L129 300L109 309L172 372L118 242ZM201 241L169 375L229 306L212 301L236 255Z"/>
<path fill="#842e38" d="M135 265Q123 284 135 298L166 288L193 301Q205 287 198 267L168 280Z"/>
<ellipse cx="153" cy="181" rx="100" ry="91" fill="#d99266"/>
<ellipse cx="158" cy="180" rx="96" ry="85" fill="#f7c59a"/>
<path fill="#4a322d" d="M59 199Q32 162 65 124Q77 94 118 95Q176 66 215 92L209 100Q256 94 253 155L246 190L220 134Q177 148 126 134Q102 153 78 151L71 193Z"/>
<path fill="#795246" d="M77 130Q114 84 194 99Q123 102 113 128Q142 106 192 109Q142 114 130 127Z"/>
<path fill="#fffdf3" d="M264 192Q241 55 350 70Q426 51 438 166L478 380H192Z"/>
<path fill="#e1ceb5" d="M414 113Q468 175 467 359L418 255L449 283Z"/>
<path fill="#fffbec" d="M214 378Q258 180 360 236Q442 257 461 380Z"/>
<path fill="#f2ae83" d="M284 239Q309 291 340 297Q367 292 385 242Z"/>
<ellipse cx="342" cy="176" rx="99" ry="93" fill="#a45730"/>
<ellipse cx="336" cy="182" rx="93" ry="85" fill="#f0b184"/>
<path fill="#d88e37" d="M244 175Q216 106 286 90Q366 50 417 113L429 184Q370 168 354 121Q323 160 244 175Z"/>
<path fill="#f1bc64" d="M248 150Q241 88 364 94Q301 103 285 138Q319 111 345 112Q293 147 248 150Z"/>
<path stroke="#472c27" fill="none" stroke-linecap="round" stroke-width="8" d="M102 164l37 8M183 170l32-9M279 162q14-8 31-2M360 160q19-7 32 2"/>
<ellipse cx="125" cy="199" rx="19" ry="24" fill="#fffdf5"/><ellipse cx="129" cy="199" rx="12" ry="18" fill="#334541"/><circle cx="127" cy="192" r="5" fill="#fff"/><ellipse cx="199" cy="199" rx="19" ry="24" fill="#fffdf5"/><ellipse cx="203" cy="199" rx="12" ry="18" fill="#334541"/><circle cx="201" cy="192" r="5" fill="#fff"/><ellipse cx="298" cy="199" rx="19" ry="24" fill="#fffdf5"/><ellipse cx="294" cy="199" rx="12" ry="18" fill="#334541"/><circle cx="300" cy="192" r="5" fill="#fff"/><ellipse cx="373" cy="199" rx="19" ry="24" fill="#fffdf5"/><ellipse cx="369" cy="199" rx="12" ry="18" fill="#334541"/><circle cx="375" cy="192" r="5" fill="#fff"/>
<path d="M147 233Q134 219 153 220L183 220Q197 223 181 233Z" fill="#754738"/>
<ellipse cx="334" cy="219" rx="8" ry="6" fill="#db855e"/><circle cx="308" cy="228" r="3" fill="#71382b"/>
<g fill="#e98a73"><ellipse cx="276" cy="227" rx="13" ry="6"/><ellipse cx="395" cy="227" rx="13" ry="6"/></g>
<path stroke="#422b26" stroke-width="4" fill="none" d="M276 178l10 9M280 172l12 12M391 174l-11 11M399 178l-11 11"/>
<g fill="#fcda82"><circle cx="248" cy="223" r="10"/><circle cx="427" cy="221" r="10"/></g>
<g fill="#fff5df"><circle cx="268" cy="101" r="9"/><circle cx="282" cy="91" r="9"/><circle cx="300" cy="90" r="9"/><circle cx="303" cy="269" r="6"/><circle cx="316" cy="274" r="6"/><circle cx="330" cy="277" r="6"/><circle cx="344" cy="277" r="6"/><circle cx="358" cy="274" r="6"/><circle cx="371" cy="269" r="6"/></g><path fill="#467057" d="M236 382Q131 360 163 298Q201 306 213 330Q175 281 227 277L251 328Q300 253 329 287L294 339L355 308Q348 374 273 382Z"/><circle cx="232" cy="320" r="22" fill="#b53f42"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M219 325q-6-21 12-18t8 19q-13 9-12-5l6-3"/><circle cx="277" cy="311" r="22" fill="#e57558"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M264 316q-6-21 12-18t8 19q-13 9-12-5l6-3"/><circle cx="197" cy="346" r="22" fill="#ef9868"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M184 351q-6-21 12-18t8 19q-13 9-12-5l6-3"/><circle cx="305" cy="348" r="22" fill="#b53f42"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M292 353q-6-21 12-18t8 19q-13 9-12-5l6-3"/><circle cx="265" cy="363" r="22" fill="#cf4d51"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M252 368q-6-21 12-18t8 19q-13 9-12-5l6-3"/><circle cx="236" cy="351" r="22" fill="#fdd595"/><path fill="none" stroke="#fff1d2" stroke-width="3" d="M223 356q-6-21 12-18t8 19q-13 9-12-5l6-3"/><rect x="14" y="14" width="472" height="372" stroke="#814636" fill="none" stroke-width="6"/><path fill="#ffd789" d="M42 43l9-15 9 15-9 16ZM440 43l9-15 9 15-9 16Z"/>""",""],
	"estudio_familia":["f9d5a1","""
<path d="M0 0H500V43L260 60 167 49 0 90Z" fill="#638eaa"/>
<path d="M0 39L202 26 98 48 0 52M290 36L500 14V27L362 42Z" fill="#c6c9c5"/>
<circle cx="453" cy="53" r="28" fill="#ffe986"/>
<path d="M0 112L30 96 65 85 105 77 176 119 320 147 500 105V400H0Z" fill="#a85d5d"/>
<g transform="translate(25 91) scale(.34)">""" + MILL + """</g>
<g transform="translate(64 77) scale(.40)">""" + MILL + """</g>
<g transform="translate(104 70) scale(.34)">""" + MILL + """</g>
<path d="M0 165L85 130 315 171 500 127V380H0" fill="#745976"/>
<path d="M0 233L77 211 289 223 457 195 500 220V400H0" fill="#de9841"/>
<path d="M0 290L214 230 0 325M208 398L500 242V284L288 400M313 400L500 315V400Z" fill="#974535"/>
<path d="M0 366L230 252 137 400H0M500 356L404 400H500" fill="#465649"/>
<path d="M12 374Q46 281 96 277Q55 318 12 374M32 374Q89 343 109 349L41 387M483 365Q443 294 383 301Q451 322 483 365" fill="#8f9449"/>
""","402921"],
	"estudio_campos":["f6d79a","""
<path d="M0 0H500V70L300 96 286 89 0 124Z" fill="#709eac"/>
<path d="M0 53L165 46 106 64 0 73M318 50L500 14V41L366 55 347 52" fill="#a5bbba"/>
<circle cx="378" cy="111" r="52" fill="#ffe89c"/>
<path d="M0 135L45 126 197 130 315 115 442 122 500 118V187H0Z" fill="#efa871"/>
<path d="M0 175L54 164 83 152 140 151 194 173 263 170 348 162 391 148 433 146 500 168V305H0Z" fill="#ac6657"/>
<path d="M0 201L38 181 122 174 290 191 358 187 444 169 500 182V269H0Z" fill="#685164"/>
<path d="M0 231L66 221 127 228 219 248 334 218 500 201V400H0" fill="#d79943"/>
<path d="M0 238L109 223 44 257 0 267M0 276L270 230 0 328M275 301L500 223V254M235 328L500 265V302M297 400L500 321V400" fill="#89492d"/>
<path d="M0 335L227 272 155 400H0M500 364L385 400H500" fill="#425544"/>
<g transform="translate(417 142)">""" + MILL + """</g>
<path d="M0 369L218 305 198 331 0 391M320 341L500 311 500 325 325 357" fill="#ca843b"/>
<path d="M12 374Q46 281 96 277Q55 318 12 374M32 374Q89 343 109 349L41 387M483 365Q443 294 383 301Q451 322 483 365" fill="#808038"/>
<path d="M22 379L52 343M48 381L93 358M457 332L415 310" fill="none" stroke="#efba50" stroke-width="3"/>
""","402921"],
	# A still-life study at the fire, outside the fourteen-piece sale rotation.
	"estudio_pimiento":["f1cf82","""
<path d="M0 0H500V129L0 246Z" fill="#326765"/>
<path d="M0 266L500 143V400H0Z" fill="#cf7556"/>
<path d="M0 326L500 230M0 370L500 274M62 248L110 400M130 233L183 400M212 213L263 400M305 191L357 400" stroke="#f0aa70" stroke-width="14" fill="none"/>
<ellipse cx="271" cy="298" rx="180" ry="48" fill="#813d48"/>
<path d="M285 111Q359 99 364 162C415 201 360 307 316 304Q289 338 243 312Q157 309 169 228Q127 140 194 122Q216 76 285 111Z" fill="#9c2431"/>
<path d="M260 146Q205 75 165 152Q148 185 183 261Q201 295 222 280Q191 212 260 146M270 151Q349 109 367 175Q341 249 312 275Q345 199 270 151" fill="#de3c28"/>
<path d="M246 305Q199 207 265 154Q327 170 296 275Q276 317 246 305" fill="#fc562c"/>
<path d="M185 177Q181 137 210 139M239 210Q237 177 266 173" stroke="#ffbc76" stroke-width="12" fill="none"/>
<path d="M259 135Q255 80 192 61L199 37Q272 47 282 122L329 131L284 147L251 164L216 128Z" fill="#24443a"/>
<path d="M200 45Q255 57 268 108L255 98Q243 72 196 59Z" fill="#9ba043"/>
""","fff5ce"],
	"ch_croqueta":["205557", """
<circle cx="238" cy="177" r="152" fill="#f3bd56"/>
<path fill="#39847b" d="M0 308Q14 203 112 186L47 253Q84 238 124 257L0 373M500 94Q406 157 433 235L468 158 454 254 500 205M31 0Q41 65 124 75L60 23 125 46 95 0"/>
<path d="M12 169l50-57m-33 10 5 21 31-4m-21-26 4 15 25-2M397 79l71-69m-39 11 2 26 38-4m-57-2 5 20 37 4" fill="none" stroke="#a9c090" stroke-width="6"/>
<path fill="#984328" d="M81 400Q78 287 148 246L337 216Q438 265 461 400"/>
<path fill="#d77d37" d="M110 400Q101 300 183 211L326 240Q425 294 423 400L366 354 379 400"/>
<path fill="#783022" d="M303 74Q406 59 410 173L427 241 405 225Q428 286 359 299L355 268 317 293 294 215M162 86Q89 75 82 182L62 242 86 228Q59 297 122 312L130 283 159 307 177 185"/>
<path fill="#bf622c" d="M339 86Q408 104 386 201L396 242 376 225 366 278 323 206M138 102Q94 128 111 195L88 259 118 239 122 287 159 236"/>
<path fill="#f4b450" d="M122 171Q111 54 220 49L196 36 246 47Q376 33 352 176L355 223Q346 301 263 352L212 381 217 356 159 383 177 339 132 358 160 296 118 321 145 254Z"/>
<path fill="#ffe5aa" d="M126 184Q124 111 176 114L202 136 233 94 228 136Q266 105 297 111L332 93 316 120Q368 132 330 225L339 243 303 283 322 278 255 325 255 313 201 351 209 327 178 338 189 301Q138 280 126 184"/>
<path fill="#bd632e" d="M141 160Q164 116 198 158L174 186M256 155Q282 111 319 152L287 180"/>
<g fill="#38252b"><ellipse cx="172" cy="164" rx="21" ry="18"/><ellipse cx="286" cy="156" rx="22" ry="19"/><path d="M166 223Q201 264 291 211Q273 319 207 289Q170 272 166 223"/></g>
<path fill="#ed8670" d="M209 269Q229 257 258 260Q262 312 233 307Q206 305 209 269"/>
<path fill="#fff2cf" d="M157 220Q155 189 192 187L224 139 252 185Q298 180 295 218Q273 269 226 235Q182 268 157 220"/>
<path fill="#462428" d="M186 205Q186 182 225 182T262 199Q248 227 224 229Q199 226 186 205"/>
<path fill="#a16b59" d="M197 199Q213 178 249 194L217 199Z"/>
<g fill="#fff"><circle cx="166" cy="158" r="6"/><circle cx="280" cy="150" r="6"/></g>
<path fill="none" stroke="#b53f38" stroke-width="13" d="M141 303Q220 382 346 289"/>
<circle cx="249" cy="355" r="18" fill="#ffda76"/><path fill="#8f4c27" d="M249 364Q227 344 249 350Q270 341 249 364"/>
""","ffe7ab"],
	"ch_gachas":["f9d99a","""
<path fill="#cf4b38" d="M0 0h500v32H0zM0 41h500v10H0zM0 61h500v4H0z"/>
<path fill="#328682" d="M0 233l500-64v231H0z"/>
<path fill="#21606b" d="M0 291l496-39 4 148H0z"/>
<path fill="#4a2828" d="M101 266L38 85l48-13 47 176"/>
<path fill="#d28643" d="M107 247L71 157Q3 101 46 68Q97 48 94 140L124 244"/>
<path fill="#f9f2d8" d="M75 328Q68 168 209 187Q350 154 388 302L342 371 106 352"/>
<path fill="#cd4f42" d="M152 199l32-7 8 52h78l6-52 29 3-10 48 29 92-180-5 26-86z"/>
<path stroke="#ffb99b" stroke-width="11" fill="none" d="M163 255h132m-137 21h145m-151 22h154m-128-53-5 66m27-67-2 67m26-67v69m25-69 4 68m20-68 5 68"/>
<g fill="#eea26c"><circle cx="111" cy="248" r="31"/><circle cx="338" cy="280" r="32"/><ellipse cx="230" cy="139" rx="104" ry="91"/></g>
<path fill="#50282a" d="M125 97L141 166Q167 222 208 209L212 198H237L240 210Q291 215 322 140L331 95Q355 202 268 228Q140 266 125 151M191 194Q195 172 224 174Q249 167 264 189L225 182Z"/>
<path fill="#e69f41" d="M102 97L155 76 170 16Q233-2 301 15L325 67 386 88Q409 114 241 113Q73 129 102 97"/>
<path fill="#804032" d="M155 65L318 53 326 73 148 85Z"/>
<path fill="#ffcb64" d="M110 94L329 71 383 88 100 110Z"/>
<g fill="none" stroke="#28222f" stroke-width="8"><circle cx="177" cy="144" r="35"/><circle cx="269" cy="139" r="35"/><path d="M211 139q9-14 23 0M142 136l-24-9m187 4 30-10"/></g>
<g fill="#28222f"><ellipse cx="185" cy="149" rx="8" ry="14"/><ellipse cx="262" cy="144" rx="8" ry="14"/><path d="M60 301H396Q371 396 224 388Q72 383 60 301"/></g>
<ellipse cx="228" cy="303" rx="160" ry="27" fill="#f59a25"/>
<path stroke="#833425" stroke-width="11" d="M123 304l26 5m38-16 31 6m60 14 29-8m18-6 12 4"/>
<path stroke="#28222f" stroke-width="10" fill="none" d="M68 319H34L29 296H73M390 296H430V319H390"/>
<path fill="#ee5740" d="M387 158C311 78 393 81 387 120C430 60 462 136 387 158"/>
<path stroke="#fff1d2" stroke-width="6" fill="none" d="M386 284q38-27 4-49t4-54m36 93q24-18 5-39t10-49"/>
""","ffde85"],
	"ch_silla":["f4a235","""
<circle cx="371" cy="96" r="67" fill="#ffe698"/>
<path fill="#eb6540" d="M0 17l87 17 2 122 67-10v91H0M500 134l-122 6v114h122"/>
<path fill="#bd4644" d="M0 193l72-5v31L500 181v219H0"/>
<path fill="#743754" d="M0 296l500-81v185H0"/>
<path fill="#422d52" d="M0 301L157 270l194 18-21 45L0 395Z"/>
<path fill="#bc96a1" d="M145 201l142-39 79 58-19 118-24-3 5-91-139 27-9 53-19 2z"/>
<path fill="#ffeecb" d="M120 210l25 139 22 3-5-112 132 19 18 105 23-5 5-131-30-10-4-136Q197 51 142 73L154 195Z"/>
<path fill="#964356" d="M168 96l18 94 13-1-12-93zm34-3 13 93 16-2-9-90zm40 4 5 87 17-2-2-84zm36 5 1 77 13-1 1-72"/>
<path fill="#dbc2b8" d="M120 210l167-28 53 46-182-11z"/>
<path stroke="#fff9dc" stroke-width="14" fill="none" d="M129 215l-4-50 37-3m157 72 3-51 49-8-4 49"/>
<path fill="#f3a570" d="M0 261l99-23-29 12-70 17m394 30 106-33v7m-465 111 82-13-19 9"/>
""","ffde85"],
	"ch_carro":["ffce3c","""
<path fill="#ef5e40" d="M0 0h80l110 165L143 0h53l42 165 17-165h44l-22 174L400 0h86L300 185 500 89v40L317 219l183 34v68L285 252l136 148h-69l-96-131-20 131h-73l49-134L33 400H0v-39l178-137L0 291v-51l181-41L0 151v-43l173 63Z"/>
<path fill="#22364c" d="M39 319l389-41 54 29-381 49z"/>
<g transform="rotate(-8 250 200)">
<path fill="#276e82" d="M130 105l270 19-42 102H144Z"/>
<path stroke="#fff4d7" stroke-width="7" fill="none" d="M143 152h240m-232 33h220m-193-73 7 110m33-109 4 107m35-102v102m37-105-5 108m47-103-12 103m46-100-19 89"/>
<path d="M49 73h71l41 154h193l51-106-274-14m38 120-30 47h225" stroke="#1b2e44" stroke-width="17" stroke-linejoin="round" fill="none"/>
<g fill="#202c42" stroke="#fff3cd" stroke-width="8"><circle cx="160" cy="309" r="24"/><circle cx="346" cy="309" r="24"/></g>
<path fill="#b62235" d="M38 61h76v23H38zm146 91h139v54H184z"/>
<path fill="#fff3c0" d="M211 191l7-29h11l8 13 14-13h11l-5 29h-10l2-15-14 12-8-13-5 16zm58 0 7-29h23q12 19-15 20l-4 9z"/>
</g>
""","182d46"],
	"ch_berlin":["b8b59f","""
<path fill="#e2d9bf" d="M10 0h368l84 29-146 4-43 358-265-2L23 80Z"/>
<path fill="#59636c" d="M57 63l381-7 11 293-379-7Z"/>
<path fill="#7f8587" d="M64 60l379 5-6 270-367 4Z"/>
<path fill="#909795" d="M84 67l80 2-59 8 321 14-268 2 6 236-37-22-20-190-20 63Z"/>
<path fill="#6a737c" d="M377 105l48-15 5 241-295-2 251-23-27-6 43-8Z"/>
<path fill="#cc3f36" d="M54 270h7v77h-7z"/>
""","4b4850"],
	"ch_patatas":["823c5b","""
<path fill="#432956" d="M0 302L500 83v317H0z"/>
<path fill="#f0a331" d="M0 0h500v26L0 224z"/>
<path fill="#ef6646" d="M65 309L360 192l140 206-423-50z"/>
<ellipse cx="273" cy="316" rx="162" ry="38" fill="#713747"/>
<g transform="rotate(8 250 200)">
<path fill="#f6c342" d="M143 46l28 6 21-9 27 9 25-8 22 8 38-6 27 7 27-9-8 62q50 122-5 188l11 42-213 3 11-43q-55-93 2-192Z"/>
<path fill="#c13b34" d="M135 156l213-65 25 86-251 67zm12 161 201-7 3 12-206 8zM150 68h202v8H150z"/>
<path fill="#ffeeb0" d="M177 92L136 201l8 63 13-81zm125 147 40-28-15 63-31 31z"/>
<path fill="#fff5c3" d="M156 180l5-25 34-10 9 21-26 16-3 21-18 6zm54 13-2-51 23-7 22 45-18 5-11-25 2 28zm40-61 47-14 5 17-13 4 4 30-19 6-7-31-13 5zm57-16 17-5 10 46-18 5z"/>
<g fill="#ffe8a0" stroke="#c27c2d" stroke-width="4"><ellipse cx="203" cy="258" rx="39" ry="27"/><ellipse cx="259" cy="239" rx="42" ry="30"/></g>
</g>
<path d="M66 321q16-49 72 12-38 27-72-12m250 32q6-38 81-18-49 39-81 18" fill="#ffda66"/>
""","ffeba9"],
	"ch_vacio":["fffbef","""
<path fill="#f6efdb" d="M0 0h500v3L8 9 4 400H0Z"/>
""","a18875"],
	"ch_molino":["4a9fb0","""
<circle cx="385" cy="111" r="84" fill="#ffda74"/>
<path fill="#fff1d2" d="M0 81l25-5q15-24 47-9 12-32 58 2l68 8-198 8M281 122l45-6q39-28 68-7l95 7z"/>
<path fill="#38727b" d="M0 214l96-25 122 39 85-18 83 11 114-36v170H0"/>
<path fill="#d9783d" d="M0 252l116-17 215 26 169-35v174H0"/>
<path fill="#f3b33b" d="M0 313l421-33L0 371m106 29 394-114v30l-268 84m128 0 140-55v55"/>
<path fill="#f7eaca" d="M0 249l110-8v39l272-29v-38l118-6v74L0 309"/>
<path fill="#a1372a" d="M0 294l353-23v-49l95-32 52 5v21l-105-2v55l105-5v12L0 311"/>
<path fill="#653b39" d="M414 269v-39h32v36m12-39h23v18h-23z"/>
<ellipse cx="198" cy="292" rx="162" ry="14" fill="#903d33"/>
<path fill="#fff2d6" d="M137 283l12-157 141-1 14 153Q215 307 137 283"/>
<path fill="#cfad88" d="M247 131l43-6 14 153-24 8-55 2q50-65 22-157"/>
<path fill="#343042" d="M133 132L218 61l84 67-22 8-144 2m18 13 9 2v13l-9-1m27-10 14 1v15l-14-1m34-15h14v16h-14m35-17 13-1v15l-13 2m26-18 9-2v13l-9 3M187 292v-43q18-17 35 0v43"/>
<path fill="#92382f" d="M145 277l42 3v14l-49-6m84-7 81-9v9l-81 13"/>
<g fill="none" stroke="#432932" transform="translate(214 119) rotate(32)">
<g transform="rotate(0)"><path d="M0 4V-137" stroke-width="8"/><path d="M0-46h37v-90H0m0 14h37m-37 16h37M0-92h37M0-77h37M0-62h37M18-46v-90" stroke-width="3"/></g>
<g transform="rotate(90)"><path d="M0 4V-137" stroke-width="8"/><path d="M0-46h37v-90H0m0 14h37m-37 16h37M0-92h37M0-77h37M0-62h37M18-46v-90" stroke-width="3"/></g>
<g transform="rotate(180)"><path d="M0 4V-137" stroke-width="8"/><path d="M0-46h37v-90H0m0 14h37m-37 16h37M0-92h37M0-77h37M0-62h37M18-46v-90" stroke-width="3"/></g>
<g transform="rotate(270)"><path d="M0 4V-137" stroke-width="8"/><path d="M0-46h37v-90H0m0 14h37m-37 16h37M0-92h37M0-77h37M0-62h37M18-46v-90" stroke-width="3"/></g>
</g>
<circle fill="#6e3428" cx="214" cy="119" r="12"/><circle fill="#efa24e" cx="214" cy="119" r="5"/>
<path fill="#544132" d="M0 337l57 11-27-43 58 56 13-46 6 46 63-28-70 57-21 10H0M500 399H326l99-44-31-9 58-7 14-50 9 40 25-18"/>
""","fff5bf"],
	"ch_farola":["232848","""
<circle cx="393" cy="69" r="38" fill="#fff0bf"/><circle cx="409" cy="57" r="36" fill="#232848"/>
<path fill="#ffe996" d="M52 31l4 15 14 4-14 3-4 14-4-14-15-3 15-4zm270 1 4 9 8 3-8 2-4 10-2-10-10-2 10-3zM106 173l3 9 9 2-9 3-3 8-2-8-8-3 8-2z"/>
<path fill="#515284" d="M0 247l57-44 152 33 91-25 132 7 68-38v146H0"/>
<path fill="#c47459" d="M0 208l152 31 16 54H0m282-68 100-78 93 9 25 36-49 10z"/>
<path fill="#ffcc87" d="M0 221l157 24v42l131-12 8-53 93-47 79-2v121L0 315"/>
<path fill="#cd7b5c" d="M300 226l95-18 70 7-5 72-167-4z"/>
<path fill="#753c50" d="M310 288v-46l56-10v52m38 0v-52l47 2v49M30 261l32 3v31H30m67-27 21 3v22H97"/>
<path fill="none" stroke="#513142" stroke-width="4" d="M314 219l84-15 58 5m-136 7v-12m14 10v-14m14 11v-14m14 11v-14m14 12v-13m14 11v-13m14 12v-13m14 14v-14m14 15v-14m14 15v-14"/>
<path fill="#373861" d="M0 315l500-35v120H0"/>
<path fill="#875063" d="M0 390l147-74 295-19-91 46 149 10v47z"/>
<ellipse cx="234" cy="352" rx="83" ry="9" fill="#eaa23e"/>
<g transform="translate(136 110)"><circle r="62" fill="#ffb632" opacity=".17"/><circle r="42" fill="#ffb132" opacity=".32"/><path fill="#171c32" d="M-25-24L0-44 26-24 16 23 0 36-15 22Z"/><path fill="#ffec96" d="M-18-19h36l-9 39H-9z"/><path fill="#fff6d0" d="M-12-17H1L0 18H-6Z"/></g>
<g transform="translate(244 87)"><circle r="77" fill="#ffb632" opacity=".17"/><circle r="42" fill="#ffb132" opacity=".32"/><path fill="#171c32" d="M-25-24L0-44 26-24 16 23 0 36-15 22Z"/><path fill="#ffec96" d="M-18-19h36l-9 39H-9z"/><path fill="#fff6d0" d="M-12-17H1L0 18H-6Z"/></g>
<g transform="translate(325 119)"><circle r="62" fill="#ffb632" opacity=".17"/><circle r="42" fill="#ffb132" opacity=".32"/><path fill="#171c32" d="M-25-24L0-44 26-24 16 23 0 36-15 22Z"/><path fill="#ffec96" d="M-18-19h36l-9 39H-9z"/><path fill="#fff6d0" d="M-12-17H1L0 18H-6Z"/></g>
<path d="M232 180q-26-50-56-16t-40-26m98 37q21-48 53-11t38-17m-90 32 9-56" fill="none" stroke="#151b32" stroke-width="9"/>
<path d="M229 309l1-193 6-84 5 88v191l12 15v24h-36v-26z" fill="#151b32"/>
<circle cx="233" cy="296" r="25" fill="#1e67ad" stroke="white" stroke-width="3"/>
<path d="M217 296a16 16 0 0121-15l-7 3m16 4a16 16 0 01-1 17l-2-8m-6 14a16 16 0 01-18-6l8 3" fill="none" stroke="white" stroke-width="4"/>
""","ffdf8a"],
	"ch_patos":["266667","""
<circle cx="357" cy="107" r="72" fill="#fddc86"/>
<path fill="#398686" d="M0 106l500-13v307H0"/>
<path fill="#f6c972" d="M285 108h143l-62 7 43 4-84 7 66 8-44 5 26 11-20 1-72-9 51-6-38-11 38-9z"/>
<path fill="#15474b" d="M0 0h228l-98 17 42 13-87 4 46 37-77-31 34 71-52-43-13 64h-23M500 0h-70l18 57 16-23 36 83z"/>
<path fill="#90be76" d="M0 96l125 4-57 8 32 7-100 7m426-4 74-8v17h-74m30 7 44 2v5z"/>
<path d="M6 191l82-5m144-51 64-4m-31 137 74-3m-319 66 151-7m155-110 112-5M98 284l44-3m13 1h41m134 37 96-3" stroke="#8ac5ac" stroke-width="5"/>
<g transform="translate(154 167) scale(0.73 0.73)">
<ellipse cy="9" rx="107" ry="12" fill="#144c51"/>
<path fill="#fff2c6" d="M-104-5l44 10-51 1m164 7 70-12-15 10m-125 9 74-1-56 7"/>
<path fill="#f4dcab" d="M-74-37Q-30-76 51-42L85-61 66-26Q64 14-32 3L-67-11Z"/>
<path fill="#744237" d="M-54-43q32 19 29 46-68-10-42-53z"/>
<path fill="#51454b" d="M-29-33Q3-61 63-33Q14 2-29-33"/>
<path fill="#2b5a85" d="M-14-26l69-8-19 13z"/>
<path fill="#173f39" d="M-69-41Q-97-101-56-98Q-31-98-44-49Z"/>
<circle cx="-66" cy="-79" r="4" fill="#fff1b1"/>
<path fill="#f9aa35" d="M-77-77l-35 11 39 6z"/></g>
<g transform="translate(355 197) scale(-0.52 0.52)">
<ellipse cy="9" rx="107" ry="12" fill="#144c51"/>
<path fill="#fff2c6" d="M-104-5l44 10-51 1m164 7 70-12-15 10m-125 9 74-1-56 7"/>
<path fill="#f4dcab" d="M-74-37Q-30-76 51-42L85-61 66-26Q64 14-32 3L-67-11Z"/>
<path fill="#744237" d="M-54-43q32 19 29 46-68-10-42-53z"/>
<path fill="#51454b" d="M-29-33Q3-61 63-33Q14 2-29-33"/>
<path fill="#2b5a85" d="M-14-26l69-8-19 13z"/>
<path fill="#173f39" d="M-69-41Q-97-101-56-98Q-31-98-44-49Z"/>
<circle cx="-66" cy="-79" r="4" fill="#fff1b1"/>
<path fill="#f9aa35" d="M-77-77l-35 11 39 6z"/></g>
<g transform="translate(287 266) scale(1.14 1.14)">
<ellipse cy="9" rx="107" ry="12" fill="#144c51"/>
<path fill="#fff2c6" d="M-104-5l44 10-51 1m164 7 70-12-15 10m-125 9 74-1-56 7"/>
<path fill="#f4dcab" d="M-74-37Q-30-76 51-42L85-61 66-26Q64 14-32 3L-67-11Z"/>
<path fill="#744237" d="M-54-43q32 19 29 46-68-10-42-53z"/>
<path fill="#51454b" d="M-29-33Q3-61 63-33Q14 2-29-33"/>
<path fill="#2b5a85" d="M-14-26l69-8-19 13z"/>
<path fill="#173f39" d="M-69-41Q-97-101-56-98Q-31-98-44-49Z"/>
<circle cx="-66" cy="-79" r="4" fill="#fff1b1"/>
<path fill="#f9aa35" d="M-77-77l-35 11 39 6z"/></g>
<path fill="#183f3b" d="M0 400V213l35 129-5-86 41 96 65-42-39 52 92 14-43 24M500 400H375l-56-16 84-10-24-58 52 38-4-90 28 72 45-126z"/>
<path fill="none" stroke="#e49d48" stroke-width="11" stroke-linecap="round" d="M31 248l-7-46m415 93-6-46m31 60 16-55"/>
""","ffe9a8"],
	"ch_monda":["24385b","""
<path fill="#405783" d="M0 94L500 9v35L0 117m0 187 500-95v191H0Z"/>
<circle cx="142" cy="241" r="127" fill="#ffdd99"/>
<circle cx="142" cy="241" r="108" fill="#ad613f"/>
<path d="M27 241a115 115 0 01230 0 115 115 0 01-230 0" fill="none" stroke="#ad613f" stroke-width="8" stroke-dasharray="12 7"/>
<g transform="translate(84 187) rotate(45)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(116 294) rotate(-45)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(55 244) rotate(-57)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(180 224) rotate(43)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(150 178) rotate(28)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(201 274) rotate(55)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(115 241) rotate(-8)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(291 243) rotate(78)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(210 120) rotate(-44)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(248 339) rotate(124)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<g transform="translate(98 90) rotate(-18)"><path fill="#9475ca" d="M0 33Q-55 16-39-34Q-18-32 0-5Q20-37 47-31Q46 20 0 33"/><path fill="#d3a6e2" d="M0 33Q-39-23 0-53Q38-25 0 33"/><path fill="#7449a2" d="M0 29L-29-18-1 5 31-20Z"/><path d="M-12-19L0 13 14-21M0 13l1-40" fill="none" stroke="#ff5631" stroke-width="5"/></g>
<ellipse cx="371" cy="298" rx="76" ry="64" fill="#fff3cd"/>
<ellipse cx="371" cy="298" rx="65" ry="54" fill="none" stroke="#24608d" stroke-width="6"/>
<path fill="#c63022" d="M320 299l38-10-19-19 41 13 15-24 1 36 31-10-26 21 9 23-39-9-24 13 5-27z"/>
<path stroke="#eb5222" fill="none" stroke-width="5" d="M324 279l78 42-51-57 52 21-62 26 49 17m-56-29 86-17m-35-16-26 54"/>
<path fill="#b64d34" d="M500 20L352 38 257 137 309 122 281 173 359 197 435 145 500 149Z"/>
<path fill="#ef9861" d="M500 1L349 26 258 104Q244 123 264 126L355 75 318 140 283 146Q263 164 287 168L356 163 406 123 500 122Z"/>
<path fill="#ffce88" d="M255 109l19-13 12 11-22 13m13 34 25-6-4 12-19 3"/>
<path d="M272 126q44 63 65 78m-58-54q21 41 25 77m-15-71 36 64" fill="none" stroke="#ff572e" stroke-width="5"/>
<path d="M438 8l-9 111m17-116-7 114" stroke="#fbce62" stroke-width="6"/>
""","ffe1b6"],
	"ch_vareo":["e5be81","""
<circle cx="387" cy="115" r="68" fill="#ffe5ab"/>
<path fill="#a58459" d="M0 202l167-61 126 80 114-64 93 39v204H0"/>
<path fill="#c97342" d="M0 215l208 62 292-61v184H0"/>
<path fill="#91402f" d="M0 236l165 81-165 37m500-104-216 81 216 29"/>
<path fill="#799978" d="M9 306l286-47 171 72-208 54-228-41z"/>
<path fill="#325958" d="M39 312l254-37-107 32 102 25-233 8 185 23 207-29-209 55-228-46Z"/>
<path fill="#523434" d="M102 304l44-39 14-75-69-81 17-11 60 41-9-75 23 24 20 53 73-43-65 76-20 68 10 34 41 24-52-5-45 19 14-22z"/>
<path fill="#915235" d="M151 283l29-106 54-36-42 45-11 60 7 28-14-12z"/>
<path fill="#214d47" d="M23 146Q-5 73 59 65Q71 20 122 45Q180-8 221 43Q315 4 315 89Q368 126 318 156Q267 175 240 129L208 148 196 117 165 152 114 137Q58 192 23 146"/>
<path fill="#66824e" d="M25 92Q46 50 99 68Q106 28 150 54Q229 26 236 77Q282 43 314 102L247 92 263 116 188 85 146 117 103 85 36 132 64 93Z"/>
<path fill="#b9bb6a" d="M53 109l32-32-14 26m34-37 31-5-25 14m36-7 18 24-30-14m42-20 34-1-24 11m83 9 26 13-27-4"/>
<path d="M217 42l199 218" stroke="#482c34" stroke-width="7"/>
<path fill="#2c3444" d="M349 248l46-8 16 70 21 8-2 8-40-3-15-45-28 41 10 13-42-5Z"/>
<path fill="#b32e25" d="M347 245l14-42-37-31 13-12 38 30 19 3 12 44-48 21Z"/>
<path fill="#e39356" d="M354 177l22-21 17 20-20 22Z"/>
<path fill="#34313b" d="M342 171l21-18 29 3 4 20-21-9z"/>
<circle cx="366" cy="177" r="2.4" fill="#252338"/>
<path stroke="#dd882d" stroke-width="12" d="M386 205l-38-25"/>
<g fill="#292738"><ellipse cx="105" cy="132" rx="5" ry="4"/><ellipse cx="80" cy="166" rx="5" ry="4"/><ellipse cx="99" cy="213" rx="5" ry="4"/><ellipse cx="59" cy="194" rx="5" ry="4"/><ellipse cx="226" cy="178" rx="5" ry="4"/><ellipse cx="260" cy="150" rx="5" ry="4"/><ellipse cx="275" cy="189" rx="5" ry="4"/><ellipse cx="291" cy="213" rx="5" ry="4"/><ellipse cx="243" cy="221" rx="5" ry="4"/><ellipse cx="116" cy="269" rx="5" ry="4"/><ellipse cx="131" cy="321" rx="5" ry="4"/><ellipse cx="207" cy="312" rx="5" ry="4"/><ellipse cx="239" cy="326" rx="5" ry="4"/><ellipse cx="89" cy="330" rx="5" ry="4"/><ellipse cx="199" cy="340" rx="5" ry="4"/><ellipse cx="292" cy="318" rx="5" ry="4"/><ellipse cx="171" cy="326" rx="5" ry="4"/><ellipse cx="162" cy="336" rx="5" ry="4"/><ellipse cx="306" cy="133" rx="5" ry="4"/><ellipse cx="196" cy="109" rx="5" ry="4"/><ellipse cx="151" cy="119" rx="5" ry="4"/><ellipse cx="116" cy="113" rx="5" ry="4"/><ellipse cx="131" cy="198" rx="5" ry="4"/><ellipse cx="260" cy="297" rx="5" ry="4"/><ellipse cx="220" cy="282" rx="5" ry="4"/><ellipse cx="86" cy="288" rx="5" ry="4"/></g>
""","ffde85"],
	"ch_fresca":["f9ddaf","""
<path fill="#c57f69" d="M0 0h500v32L0 211Z"/>
<path fill="#277486" d="M0 233l500-31v198H0"/>
<path fill="#edb172" d="M0 327l500-36v109H0Z"/>
<path fill="#53303a" d="M89 301V60l118-7v243Z"/>
<path fill="#954537" d="M102 291V73l91-6v219Z"/>
<path fill="#405169" d="M271 67l160-10v91l-160 10z"/>
<path stroke="#202a3c" stroke-width="7" d="M261 90l185-13m-185 65 185-13m-154-62v91m28-94v93m30-96v93m30-93v92m29-94v94"/>
<path fill="#1d614b" d="M332 135l-27-46 34 22 17-28 10 29 43-25-24 52"/>
<path fill="#ca5038" d="M316 128h78l-8 35-61 2z"/>
<g fill="#f54242"><circle cx="320" cy="101" r="10"/><circle cx="355" cy="91" r="13"/><circle cx="394" cy="98" r="10"/></g>
<path fill="#99503d" d="M0 373l185-45 281-17-114 54z"/>
<g transform="translate(146 0) scale(1 1)">
<path d="M-59 201l18 152m-8-64h93v62m-87-51 88 34" stroke="#71382e" stroke-width="12" fill="none"/>
<path fill="#252338" d="M-44 285l34-47 77 30 19 71-52-1-9-47Z"/>
<path fill="#9660a3" d="M-39 284q-9-76 21-87h32l36 82Z"/>
<path fill="#d97d51" d="M-19 174q14-34 46-17l17 32-13 2q-4 27-35 15z"/>
<path fill="#ebe1cb" d="M-19 200Q-49 182-33 157Q-3 116 29 159L7 174-3 197Z"/>
<circle fill="#fff2d6" cx="-29" cy="151" r="19"/><circle fill="#282036" cx="25" cy="177" r="4"/>
<path d="M-24 237l41 19 48-37" fill="none" stroke="#e59564" stroke-width="13"/>
<path fill="#df4735" d="M49 238l-26-44q39-27 79 15Z"/>
<path d="M49 238l-2-45m2 45 21-43m-21 43 37-34" stroke="#ffce76" stroke-width="3"/>
<path d="M35 345h61" stroke="#1b2537" stroke-width="13"/>
</g>
<g transform="translate(338 -13) scale(-1 1)">
<path d="M-59 201l18 152m-8-64h93v62m-87-51 88 34" stroke="#71382e" stroke-width="12" fill="none"/>
<path fill="#252338" d="M-44 285l34-47 77 30 19 71-52-1-9-47Z"/>
<path fill="#246582" d="M-39 284q-9-76 21-87h32l36 82Z"/>
<path fill="#d97d51" d="M-19 174q14-34 46-17l17 32-13 2q-4 27-35 15z"/>
<path fill="#ebe1cb" d="M-19 200Q-49 182-33 157Q-3 116 29 159L7 174-3 197Z"/>
<circle fill="#fff2d6" cx="-29" cy="151" r="19"/><circle fill="#282036" cx="25" cy="177" r="4"/>
<path d="M-24 237l41 19 48-37" fill="none" stroke="#e59564" stroke-width="13"/>
<path fill="#df4735" d="M49 238l-26-44q39-27 79 15Z"/>
<path d="M49 238l-2-45m2 45 21-43m-21 43 37-34" stroke="#ffce76" stroke-width="3"/>
<path d="M35 345h61" stroke="#1b2537" stroke-width="13"/>
</g>
<path d="M212 135q11-24 25-26m-16 36 25-9m-45-2-2-28" stroke="#a63c32" fill="none" stroke-width="5"/>
""","552838"],
	"ch_tute":["135850","""
<path fill="#317365" d="M0 0h387L0 301Z"/>
<path d="M0 313l500-173M0 326l500-172" stroke="#368271" stroke-width="3"/>
<ellipse cx="405" cy="78" rx="64" ry="61" fill="#dae5bd"/>
<ellipse cx="397" cy="72" rx="61" ry="57" fill="#ffedc8"/>
<path fill="#e5a749" d="M353 68l51-36 37 36-26 48z"/>
<path fill="#fff2a1" d="M353 68l54-42 34 29-29 47z"/>
<path stroke="#843926" stroke-width="7" d="M354 71l59 38"/>
<g fill="#66733a"><circle cx="386" cy="96" r="11"/><circle cx="360" cy="92" r="9"/><circle cx="437" cy="84" r="10"/></g>
<path fill="#222734" d="M0 30l126 35 65-42L80 0H0Z"/>
<circle cx="119" cy="62" r="51" fill="#98b9a2" stroke="#e2deb3" stroke-width="6"/>
<circle cx="119" cy="62" r="40" fill="#671e35"/><path fill="none" stroke="#cd795e" stroke-width="5" d="M93 50q11-18 34-14"/>
<g transform="translate(173 231) rotate(-24)">
<rect x="-53" y="-81" width="123" height="186" rx="8" fill="#153d3b"/>
<rect x="-61" y="-91" width="121" height="183" rx="7" fill="#fff0ca"/>
<rect x="-51" y="-81" width="100" height="162" fill="none" stroke="#67332e" stroke-width="3"/>
<circle cy="0" r="22" fill="#ffca48" stroke="#d0612f" stroke-width="5"/><path fill="#ce472f" d="M0 -16l5 11 11 5-11 5-5 11-5-11-11-5 11-5Z"/></g>
<g transform="translate(256 226) rotate(5)">
<rect x="-53" y="-81" width="123" height="186" rx="8" fill="#153d3b"/>
<rect x="-61" y="-91" width="121" height="183" rx="7" fill="#fff0ca"/>
<rect x="-51" y="-81" width="100" height="162" fill="none" stroke="#67332e" stroke-width="3"/>
<path fill="#356086" d="M-25 -17h50q-1 18-21 22v8l12 5h-32l12-5v-8q-19-4-21-22z"/>
<path fill="#356086" d="M-25 -62h50q-1 18-21 22v8l12 5h-32l12-5v-8q-19-4-21-22z"/>
<path fill="#356086" d="M-25 28h50q-1 18-21 22v8l12 5h-32l12-5v-8q-19-4-21-22z"/></g>
<g transform="translate(342 244) rotate(28)">
<rect x="-53" y="-81" width="123" height="186" rx="8" fill="#153d3b"/>
<rect x="-61" y="-91" width="121" height="183" rx="7" fill="#fff0ca"/>
<rect x="-51" y="-81" width="100" height="162" fill="none" stroke="#67332e" stroke-width="3"/>
<circle cy="0" r="22" fill="#ffca48" stroke="#d0612f" stroke-width="5"/><path fill="#ce472f" d="M0 -16l5 11 11 5-11 5-5 11-5-11-11-5 11-5Z"/>
<circle cy="-45" r="22" fill="#ffca48" stroke="#d0612f" stroke-width="5"/><path fill="#ce472f" d="M0 -61l5 11 11 5-11 5-5 11-5-11-11-5 11-5Z"/>
<circle cy="45" r="22" fill="#ffca48" stroke="#d0612f" stroke-width="5"/><path fill="#ce472f" d="M0 29l5 11 11 5-11 5-5 11-5-11-11-5 11-5Z"/></g>
<path fill="#d38259" d="M0 400V273l46-8 43-32 17 18-34 41 55-11 49 29-20 29-63 7-35 54z"/>
<path fill="#ffcb8b" d="M84 244l11-6 7 13-10 9z"/>
""","ffeab6"],
}

