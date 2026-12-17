shader_type spatial;
render_mode unshaded;
uniform vec2 span;
uniform bool lanes;

void fragment() {
	vec2 p = UV * span;
	float t = TIME * 1.12;
	vec2 waves = vec2(sin(p.x * 3.2 + sin(p.y*4.2 + t) + t), cos(p.y * 5.1 + sin(p.x*3.4 - t) - t));
	vec2 tile = p + waves * 0.028;
	float edge = min(min(tile.x,span.x-tile.x),min(tile.y,span.y-tile.y));
	vec3 col = mix(vec3(0.003,0.115,0.316),vec3(0.01,0.38,0.56),exp(-max(edge,0.0)*0.56));
	float lane = abs(fract(tile.y/2.5)-0.5)*2.5;
	float end = min(tile.x,span.x-tile.x);
	if (lanes && ((lane < 0.12 && end>1.7) || (lane < 0.59 && abs(end-1.8)<0.12))) {
		col = vec3(0.004,0.038,0.107);
	}
	if (!lanes && tile.x<2.0 && abs(tile.y-3.75)<0.76) {
		col *= 1.2 + 0.34*step(0.78,fract(tile.x*3.0));
	}
	vec2 cells = abs(fract(tile*11.0)-0.5);
	col += vec3(0.055)*smoothstep(0.422,0.49,max(cells.x,cells.y))*(1.0-smoothstep(0.013,0.076,length(fwidth(p))));
	vec3 v = mat3(INV_VIEW_MATRIX)*VIEW;
	vec2 ceiling = p - 5.7*v.xz/max(v.y,0.14) + waves*0.19;
	vec3 reflection = mix(vec3(0.27,0.37,0.43),vec3(0.145,0.077,0.032),step(0.89,fract(ceiling.y))+step(0.91,fract(ceiling.x/6.05)));
	if (ceiling.y>span.y || ceiling.x>span.x+2.5) {
		reflection = mix(vec3(0.5,0.72,0.84),vec3(0.12,0.16,0.17),step(0.93,fract((ceiling.x+ceiling.y)*0.35)));
	}
	ALBEDO = mix(col,reflection,0.08+0.27*pow(1.0-clamp(v.y,0.0,1.0),3.0));
}
