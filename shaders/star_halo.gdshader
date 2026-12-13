shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 color : source_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform bool corona = true;
uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;

void vertex() {
	vec4 center = MODELVIEW_MATRIX[3];
	// The corona surrounds a sphere. Only its glow needs to face the camera.
	vec4 billboard = center + vec4(VERTEX.xz * length(MODEL_MATRIX[0].xyz), 0.0, 0.0);
	POSITION = PROJECTION_MATRIX * (corona ? billboard : MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	ALBEDO = color.rgb * COLOR.rgb;
	float intensity = exp(-radius * radius * 6.0) * 0.5;
	if (corona) {
		float angle = atan(p.y, p.x);
		float rays = sin(angle * 9.0 + TIME) + sin(angle * 17.0 - TIME * 0.8)
			+ sin(angle * 31.0 + 3.0 * sin(angle * 6.0 + TIME));
		float altitude = max(radius - 0.4, 0.0);
		intensity += (0.45 + rays * 0.07) * exp(-altitude * (15.0 - 2.3 * rays));
		ALBEDO *= color.rgb;
	} else {
		float swirl = texture(turbulence, p * 0.19).r;
		float dust = texture(turbulence, p * 0.54 + 0.13 * swirl).r;
		intensity *= (swirl * swirl + dust * dust) * 1.4;
	}
	ALPHA = intensity * (1.0 - smoothstep(0.65, 1.0, radius)) * COLOR.a;
}
