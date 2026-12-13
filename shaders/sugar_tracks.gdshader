shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform bool rim;
uniform vec3 ice : source_color = vec3(0.28, 0.85, 0.97);
uniform vec3 violet : source_color = vec3(0.38, 0.47, 0.98);

void fragment() {
	float along = UV.x;
	float side = UV.y;
	float feather = 1.0 - smoothstep(0.0, 1.0, abs(side));
	if (rim) {
		float sheen = 0.5 + 0.5 * cos(along * 0.16 + TIME * 0.17);
		float glint = 1.0 - smoothstep(0.0, 0.046, abs(side));
		float lip = 1.0 - smoothstep(0.0, 0.12, abs(side + 0.19));
		ALBEDO = mix(violet, ice, 0.5 + 0.5 * sheen);
		ALPHA = (0.12 * feather + 0.24 * lip + 0.75 * glint) * (0.45 + 0.55 * sheen);
	} else {
		float drift = along * 2.3 - TIME * 1.36;
		float path = side + sin(along * 4.6 - TIME * 0.52) * 0.055;
		float core = 1.0 - smoothstep(0.0, 0.067, abs(path));
		float bead = 1.0 - smoothstep(0.0, 0.055, length(vec2(path, fract(drift) - 0.5)));
		float pulse = 0.5 + 0.5 * sin(drift + cos(along * 1.53));
		ALBEDO = mix(violet, ice, 0.22 + 0.72 * pulse);
		ALPHA = (0.037 * feather * feather + 0.09 * core + 0.43 * bead) * (0.27 + 0.73 * pulse);
	}
}
