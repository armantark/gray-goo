shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;

uniform sampler2D albedo : source_color, hint_default_white, filter_linear_mipmap;
uniform vec4 base_color : source_color = vec4(1.0);
uniform float density = 0.28;
uniform bool recolor = false;
uniform float core_radius = 0.0;
uniform vec2 ellipse = vec2(0.0);
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec3 texel = texture(albedo, UV).rgb;
	float light = max(texel.r, max(texel.g, texel.b));
	float edge = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8);
	vec3 color = recolor ? vec3(sqrt(light)) * base_color.rgb : texel * base_color.rgb;
	float starlight = smoothstep(0.34, 0.69, light);
	// Preserve the baked knots of starlight, but let the fainter dust connect them.
	ALBEDO = mix(sqrt(color) * 1.45, color * 1.23, starlight);
	ALPHA = sqrt(COLOR.a) * edge * mix(density, 0.78, starlight);
	if (core_radius > 0.0) {
		float r = length(local_position.xz) / core_radius;
		ALBEDO = mix(vec3(1.0, 0.76, 0.48), color, r);
		ALPHA *= exp(-4.6 * r * r) * (1.0 - smoothstep(0.75, 1.0, r));
	} else if (ellipse.x > 0.0) {
		float r = length(local_position.xz / ellipse);
		ALBEDO = mix(vec3(1.0, 0.78, 0.51), color, smoothstep(0.0, 0.48, r));
		ALPHA *= exp(-r * r * 3.1) * (1.0 - smoothstep(0.72, 1.0, r));
	}
}
