shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
uniform bool spiral = false;

void fragment() {
	// UV follows the flow. UV2 holds the local mix of warm dust and blue gas, and
	// the amount of material collecting around a node.
	vec2 flow = UV * vec2(0.057, 0.13);
	float wind = texture(turbulence, flow).r - 0.5;
	flow.y += wind * 0.013;
	float folds = texture(turbulence, flow * vec2(1.92, 3.8) + TIME * vec2(0.001, 0.0)).r;
	flow.y += (folds - 0.5) * 0.005;
	float wisps = texture(turbulence, flow * vec2(6.9, 9.0)).r;
	float knots = texture(turbulence, flow * vec2(30.0, 23.0)).r;
	float axis = flow.y / 0.13 + wind * 0.34;
	float spine = exp(-axis * axis * 23.0);
	float veil = exp(-axis * axis * 3.5);
	float dust = smoothstep(0.26, 0.8, mix(folds, wisps, 0.5));
	float light = smoothstep(0.47, 0.87, mix(wisps, knots, 0.5));
	float warmth = smoothstep(0.13, 0.91, UV2.x + 1.44 * wind + (folds - 0.5));
	vec3 color = mix(vec3(0.16, 0.35, 0.62), vec3(0.85, 0.41, 0.17), warmth);
	vec3 gas = color * (0.016 + 0.17 * dust * dust) + vec3(0.010, 0.013, 0.019) * wisps;
	vec3 stars = vec3(1.0, 0.84, 0.61) * (0.045 * light + 0.33 * pow(light, 5.0));
	// At stellar scale these strands recede behind the star-forming clouds.
	float resolved = spiral ? 1.0 : smoothstep(0.0013, 0.009, fwidth(UV.x));
	vec3 radiance = (gas + stars) * (0.27 * veil + 1.24 * spine) * UV2.y * mix(0.39, 1.0, resolved);
	ALBEDO = OUTPUT_IS_SRGB ? sqrt(radiance) * 0.82 : radiance;
	ALPHA = 1.0 - smoothstep(0.55, 1.0, abs(UV.y));
}
