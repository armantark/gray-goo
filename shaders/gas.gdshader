shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;

uniform sampler2D albedo : source_color, hint_default_white, filter_linear_mipmap;
uniform vec4 base_color : source_color = vec4(1.0);
uniform float density = 0.28;
uniform bool recolor = false;
uniform float core_radius = 0.0;
uniform vec2 ellipse = vec2(0.0);
uniform bool knot = false;
uniform float spiral_radius = 0.0;
uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
varying vec3 local_position;
varying vec3 local_normal;

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
}

void fragment() {
	vec3 texel = texture(albedo, UV).rgb;
	float light = max(texel.r, max(texel.g, texel.b));
	float edge = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8);
	vec3 color = recolor ? vec3(sqrt(light)) * base_color.rgb : texel * base_color.rgb;
	float starlight = smoothstep(0.34, 0.69, light);
	// Preserve the baked knots of starlight, but let the fainter dust connect them.
	ALBEDO = mix(sqrt(color), color * 1.23, starlight);
	ALPHA = COLOR.a * edge * mix(density, 0.78, starlight);
	if (core_radius > 0.0) {
		float r = length(local_position.xz) / core_radius;
		ALBEDO = mix(vec3(1.0, 0.76, 0.48), color, r);
		ALPHA *= exp(-4.6 * r * r) * (1.0 - smoothstep(0.75, 1.0, r));
	} else if (ellipse.x > 0.0) {
		float r = length(local_position.xz / ellipse);
		ALBEDO = mix(vec3(1.0, 0.78, 0.51), color, smoothstep(0.0, 0.48, r));
		ALPHA *= exp(-r * r * 3.1) * (1.0 - smoothstep(0.72, 1.0, r));
	} else if (knot) {
		// Several galaxies overlap at the node. Only their centers shine at full strength.
		float dust = texture(turbulence, local_position.xz * 0.18).r;
		float heat = texture(turbulence, local_position.xz * 0.57 + TIME * 0.003).r;
		float core = pow(abs(normalize(local_normal).y), 28.0);
		ALBEDO = mix(vec3(0.19, 0.39, 0.65), vec3(1.0, 0.65, 0.30), smoothstep(0.31, 0.71, dust));
		ALPHA *= (0.08 + core * 0.91) * heat;
	} else if (spiral_radius > 0.0) {
		float r = length(local_position.xz) / spiral_radius;
		float center = exp(-42.0 * r * r);
		ALBEDO = mix(vec3(0.33, 0.56, 0.81), vec3(1.0, 0.72, 0.38), center);
		ALPHA = edge * mix(center, sqrt(COLOR.a) * 0.74, smoothstep(0.33, 0.44, r));
	}
}
