shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back;

uniform vec3 pigment : source_color;

void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.0 - max(0.0, n.z);
	float glint = pow(max(0.0, dot(n, vec3(-0.48, 0.56, 0.674))), 44.0);
	ALBEDO = mix(pigment, vec3(0.95, 0.99, 1.0), edge * 0.44 + glint * 0.54);
	ALPHA = 0.06 + 0.85 * edge * edge + glint * 0.71;
}
