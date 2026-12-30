shader_type canvas_item;
render_mode unshaded;
uniform sampler2D fields : source_color, filter_linear, repeat_disable;
uniform int style;
uniform float variation;

float grain(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031,0.11369,0.13787));
	v += dot(v,v.yzx + 19.19);
	return fract((v.x+v.y)*v.z);
}
float luma(vec3 c) { return dot(c,vec3(0.27,0.60,0.13)); }

vec3 print_inks(vec2 uv, vec4 sitter, float tone) {
	bool top = uv.y < 0.5;
	bool left = uv.x < 0.5;
	vec3 ink = top ? (left ? vec3(.19,.07,.29) : vec3(.02,.20,.32)) :
		(left ? vec3(.11,.10,.27) : vec3(.27,.055,.16));
	vec3 paper = top ? (left ? vec3(1.,.79,.05) : vec3(.97,.25,.49)) :
		(left ? vec3(.10,.78,.73) : vec3(.58,.42,.90));
	vec3 tint = top ? (left ? vec3(1.,.25,.33) : vec3(.15,.83,.88)) :
		(left ? vec3(1.,.65,.08) : vec3(.51,.89,.53));
	vec3 light = top == left ? vec3(1.,.95,.75) : vec3(.99,.88,.64);
	vec2 screen = mat2(vec2(.866,.5),vec2(-.5,.866)) * uv * vec2(130.,104.);
	float dot_size = length(fract(screen)-.5);
	float halftone = 1.-smoothstep(.26,.40,dot_size);
	vec3 color = mix(ink,tint,smoothstep(.33,.39,tone+halftone*.10));
	color = mix(color,light,smoothstep(.73,.79,tone-halftone*.10));
	return mix(paper*(1.-.085*halftone),color,smoothstep(.38,.60,sitter.a));
}

vec3 collage(vec2 uv, vec4 sitter, float tone) {
	vec2 p = (uv-.5)*vec2(1.25,1.);
	float diagonal = p.y + p.x*(variation*1.6-.8);
	float cut = step(.02,diagonal);
	float panel = step(.07,p.x+0.21*p.y);
	vec3 navy = vec3(.075,.16,.24);
	vec3 ivory = vec3(1.,.90,.69);
	vec3 ruby = vec3(.84,.18,.13);
	vec3 ochre = vec3(.98,.65,.07);
	vec3 teal = vec3(.07,.53,.52);
	float side = variation<.5 ? -1. : 1.;
	vec3 paper = mix(ochre,ivory,cut);
	if (length(p-vec2(side*.24,-.12))<.32) paper = ruby;
	if (p.x + .45*p.y < -.26) paper = mix(navy,teal,cut);
	if (p.y-.34*p.x>.28) paper = navy;
	vec3 shade = mix(mix(teal,ruby,panel),mix(ochre,ivory,panel),cut);
	if (tone<.29) shade = navy;
	else if (tone>.84) shade = ivory;
	else shade = mix(shade,sitter.rgb,.22);
	vec3 color = mix(paper,shade,smoothstep(.38,.58,sitter.a));
	if (abs(diagonal-.02)<.006 || abs(p.x+.21*p.y-.07)<.004) color = navy;
	if (length(p-vec2(-side*.48,-.29))<.07) color = ivory;
	if (abs(length(p-vec2(side*.37,.27))-.14)<.009) color = ruby;
	return color;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = uv*vec2(600.,480.);
	float tooth = grain(floor(px))-.5;
	float fleck = grain(floor(vec2(px.x*.29,px.y+px.x*.32)))-.5;
	vec2 q = uv;
	if (style==1) {
		q = fract(uv*2.);
	} else if (style==2) {
		q.x += .028*sin(uv.y*10.+uv.x*3.)+.011*sin(uv.x*23.+uv.y*9.);
		q.y += .023*sin(uv.x*9.-uv.y*4.);
		q += vec2(fleck,-fleck)*.011;
	} else if (style==3) {
		vec2 p = (uv-.5)*vec2(1.25,1.);
		float cut = step(.02,p.y+p.x*(variation*1.6-.8));
		float panel = step(.07,p.x+.21*p.y);
		q = (uv-.5)*vec2(.81,.98)+.5;
		q += vec2((cut-.5)*(.07+variation*.14),(panel-.5)*.11);
		q.x += .13*p.y*(panel-.5);
	} else {
		q += vec2(fleck,tooth)*.003;
	}
	vec4 subject = texture(TEXTURE,clamp(q,vec2(.001),vec2(.999)));
	float tone = luma(subject.rgb);
	vec3 result;
	if (style==1) {
		result = print_inks(uv,subject,tone);
	} else if (style==3) {
		result = collage(uv,subject,tone);
	} else {
		vec3 background = texture(fields,q).rgb;
		vec4 near_x = texture(TEXTURE,q+vec2(.003,0.));
		vec4 near_y = texture(TEXTURE,q+vec2(0.,-.004));
		float edge = max(length(subject-near_x),length(subject-near_y));
		if (style==2) {
			vec2 ray = (uv-vec2(.79,.24))*vec2(1.25,1.);
			float r = length(ray);
			float brush = sin(100.*r+5.*sin(uv.x*13.+uv.y*9.)+15.*fleck);
			vec3 blue = vec3(.055,.105,.32);
			vec3 gold = vec3(1.,.77,.12);
			vec3 sky = mix(blue,vec3(.11,.56,.68),.34+.24*brush+.18*sin(22.*r));
			sky = mix(sky,gold,1.-smoothstep(.092,.12,r+fleck*.01));
			background = mix(sky,background*vec3(1.,.54,.56),1.-smoothstep(.42,.67,luma(background)));
			vec3 stroke = mix(blue,vec3(.78,.14,.08),smoothstep(.22,.6,tone));
			stroke = mix(stroke,gold,smoothstep(.54,.82,tone+fleck*.13));
			stroke = mix(stroke,subject.rgb,.29);
			result = mix(background,stroke,subject.a);
			result = mix(result,blue,.77*smoothstep(.16,.65,edge));
		} else {
			vec3 pigment = floor(subject.rgb*12.+.5)/12.;
			pigment = mix(pigment,subject.rgb,.35);
			pigment = mix(vec3(.12,.075,.105),pigment,.9);
			pigment *= vec3(1.09,1.02,.92);
			result = mix(background,pigment,subject.a);
			result = mix(result,vec3(.17,.095,.075),.56*smoothstep(.26,.86,edge));
			result *= 1.04-.26*dot(uv-.5,uv-.5);
		}
	}
	float weave = sin(px.x*2.7)*sin(px.y*2.9);
	COLOR = vec4(result+tooth*.047+fleck*.046+weave*.014,1.);
}
