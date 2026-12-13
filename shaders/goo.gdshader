shader_type spatial;
render_mode specular_disabled;

uniform float celebration : hint_range(0.0, 1.0) = 0.0;

void vertex() {
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), COLOR.rgb));
#endif
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 pigment = mix(COLOR.rgb, vec3(1.0, 0.95, 0.78), celebration * 0.6);
	// A broad window and its small companion travel over the actual folds of the shell.
	vec2 reflection = vec2(n.x + n.y * 0.32, n.y);
	float pane = length((reflection - vec2(-0.34, 0.56)) * vec2(3.5, 7.2));
	float bead = length(reflection - vec2(0.075, 0.64));
	float shine = (1.0 - smoothstep(0.72, 1.05, pane)) * 0.62 + 0.13 * exp(-pane * pane * 0.4);
	shine += (1.0 - smoothstep(0.055, 0.1, bead)) * 0.72;
	float rim = pow(1.0 - facing, 2.4);
	float pool = smoothstep(0.1, 0.8, -n.y) * (1.0 - rim);
	ALBEDO = pigment * mix(0.42, 1.0, smoothstep(0.08, 0.46, facing));
	EMISSION = pigment * (celebration * 0.42 + pool * 0.38);
	EMISSION += vec3(0.64, 0.9, 1.0) * (0.22 * rim + 0.075 * pool);
	EMISSION += vec3(0.92, 1.0, 1.0) * shine;
}

void light() {
	float diffuse = dot(normalize(NORMAL), normalize(LIGHT));
	float band = 0.25 + 0.4 * smoothstep(-0.03, 0.08, diffuse);
	band += 0.38 * smoothstep(0.52, 0.62, diffuse);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * band / PI;
}
