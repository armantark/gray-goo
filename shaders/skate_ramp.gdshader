shader_type spatial;
render_mode specular_disabled;

uniform sampler2D albedo : filter_linear_mipmap;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
uniform bool vert;
varying vec3 panel;

void vertex() {
	panel = VERTEX;
}

void fragment() {
	// Follow the quarter pipe up to vertical so the grain and plies wrap over the turn.
	float run = panel.x + 0.58 * panel.y;
	float across = abs(panel.z);
	float aa = clamp(length(fwidth(panel)) * 0.55, 0.01, 0.08);
	vec3 blue = texture(albedo, UV).rgb;
	float grain = texture(wear, vec2(run * 0.065, panel.z * 0.93)).r - 0.5;
	vec3 plywood = vert ? vec3(0.90, 0.55, 0.27) : blue;
	plywood *= 1.0 + 0.24 * grain;
	float seam = abs(fract((run + 2.4) / 1.56) - 0.5);
	plywood *= 1.0 - 0.27 * smoothstep(0.48 - aa, 0.50, seam);
	vec3 cream = vec3(1.0, 0.95, 0.81);
	vec3 rail = vert ? vec3(0.83, 0.24, 0.18) : vec3(0.12, 0.31, 0.48);
	plywood = mix(plywood, cream, smoothstep(1.32 - aa, 1.32 + aa, across));
	plywood = mix(plywood, rail, smoothstep(1.43 - aa, 1.43 + aa, across));
	// Keep the original baked enamel on the side walls and steel tube.
	vec3 pigment = mix(plywood, blue * 0.74, smoothstep(1.68 - aa, 1.68 + aa, across));
	if (panel.x > 2.27 && panel.y > 2.38) {
		pigment = blue;
	}
	ALBEDO = OUTPUT_IS_SRGB ? pigment : pigment * pigment;
	ROUGHNESS = 0.76;
}

void light() {
	float facing = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += (0.12 + 0.99 * facing) * ATTENUATION * LIGHT_COLOR / PI;
}
