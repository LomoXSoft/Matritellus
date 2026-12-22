shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float night : hint_range(0, 1);

void fragment() {
	// El núcleo y su halo se dibujan juntos. En las tiendas se repite
	// una bombilla cada 17 cm a lo largo de la tira.
	float d = abs(UV.x);
	if (UV.y > 0.5) {
		d = length(vec2(UV.x, (fract(UV.y) - 0.5) * 1.8));
	}
	float core = 1.0 - smoothstep(0.20, 0.32, d);
	float halo = max(0.0, 1.0 - d);
	float shine = night * halo * halo;
	ALBEDO = COLOR.rgb * (0.32 + night * 1.13) + vec3(0.05 * shine);
	ALPHA = max(core, shine * (UV.y > 0.5 ? 0.88 : 0.53));
	if (UV.y < -0.5) {
		ALBEDO = COLOR.rgb * 0.56;
		ALPHA = 1.0;
	}
}
