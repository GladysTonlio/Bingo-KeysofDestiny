shader_type canvas_item;
// Fond du menu : les trois mondes du jeu (forêt, volcan, glace) côte à côte,
// séparés par des diagonales dorées, avec un léger mouvement lent.

uniform sampler2D forest_tex : filter_linear;
uniform sampler2D volcano_tex : filter_linear;
uniform sampler2D ice_tex : filter_linear;
uniform vec2 screen_size = vec2(1152.0, 648.0);
uniform float slant = 0.16;
uniform vec4 seam_color : source_color = vec4(1.0, 0.82, 0.32, 1.0);

const float PANEL_W = 0.46;   // largeur visible (en fraction de l'écran) d'un panneau, avec marge pour l'inclinaison

vec3 panel(sampler2D tex, vec2 uv, float cx, float phase) {
	vec2 ts = vec2(textureSize(tex, 0));
	float panel_aspect = (screen_size.x / screen_size.y) * PANEL_W;
	float wfrac = panel_aspect / (ts.x / ts.y);
	float drift = sin(TIME * 0.12 + phase) * 0.03;
	float zoom = 0.92 + 0.02 * sin(TIME * 0.08 + phase);
	vec2 p = uv - vec2(cx, 0.5);
	vec2 t = vec2(0.5 + p.x / PANEL_W * wfrac + drift * wfrac, 0.5 + p.y * zoom);
	return texture(tex, clamp(t, vec2(0.001), vec2(0.999))).rgb;
}

void fragment() {
	vec2 uv = UV;
	float s = uv.x + (uv.y - 0.5) * slant;
	vec3 col;
	if (s < 0.3333) {
		col = panel(forest_tex, uv, 0.1667, 0.0);
		col *= vec3(1.02, 1.06, 0.98);
	} else if (s < 0.6667) {
		col = panel(volcano_tex, uv, 0.5, 2.0);
		col *= vec3(1.08, 1.0, 0.94);
	} else {
		col = panel(ice_tex, uv, 0.8333, 4.0);
		col *= vec3(0.96, 1.02, 1.1);
	}

	// séparations dorées en diagonale
	float d = min(abs(s - 0.3333), abs(s - 0.6667));
	float seam = smoothstep(0.004, 0.0, d);
	float glow = smoothstep(0.035, 0.0, d);
	col = mix(col, seam_color.rgb, seam * 0.9);
	col += seam_color.rgb * glow * 0.12;

	// vignette + léger assombrissement derrière le menu central + fondu vers le bas
	float v = smoothstep(0.35, 0.95, length((uv - 0.5) * vec2(1.05, 1.0)));
	col *= mix(1.0, 0.55, v);
	col *= 1.0 - 0.14 * smoothstep(0.28, 0.0, abs(uv.x - 0.5));
	col = mix(col, vec3(0.02, 0.04, 0.07), smoothstep(0.72, 1.0, uv.y) * 0.55);

	COLOR = vec4(col, 1.0);
}
