shader_type canvas_item;

// Jardin lumineux de la forêt (même décor que le niveau 1), qui se révèle au bas de l'écran
// et se fond dans le ciel étoilé.
uniform sampler2D garden_tex : filter_linear;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float time_s = 0.0;

void fragment() {
	vec2 uv = UV;
	vec2 tuv = vec2(uv.x * 0.9 + 0.05 + 0.006 * sin(time_s * 0.4), uv.y * 0.5 + 0.42);
	vec3 c = texture(garden_tex, tuv).rgb;
	c = c * 1.3 + vec3(0.07, 0.06, 0.0);                 // plus lumineux, un peu doré
	c += vec3(0.05, 0.08, 0.02) * (0.5 + 0.5 * sin(time_s * 0.8 + uv.x * 6.0));
	float a = smoothstep(0.28, 0.62, uv.y) * reveal;
	COLOR = vec4(c, a);
}
