shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D albedo : source_color, filter_linear_mipmap;
uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
uniform float radius;
uniform bool disk;
varying vec3 point;

void vertex() {
	point = VERTEX / radius;
}

// Project granulation onto three planes to avoid seams and pinching at the poles.
float plasma(vec3 p, vec3 weights) {
	return dot(weights, vec3(texture(turbulence, p.yz).r,
		texture(turbulence, p.zx).r, texture(turbulence, p.xy).r));
}

vec3 photosphere(vec3 surface, float facing) {
	float spin = TIME * 0.17 + radius * 5.0;
	vec3 p = normalize(point);
	p.xz = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * p.xz;
	vec3 weights = p * p;
	float heat = plasma(p * 0.27 + 0.006 * TIME, weights);
	float grain = plasma(p * 1.23 + heat * 0.08 - 0.018 * TIME, weights);
	float cells = smoothstep(0.16, 0.82, mix(heat, grain, 0.46));
	vec3 limb = pow(surface, vec3(4.5));
	vec3 color = mix(limb, surface, cells * facing * 0.85);
	return color * (0.35 + 0.8 * facing) * (0.5 + 0.9 * cells) + limb * 0.28 * pow(1.0 - facing, 5.0);
}

vec3 accretion(vec3 surface, float facing) {
	float r = length(point.xz);
	// The sphere ends at 0.40 radii. A sliver of light traces the event horizon inside the disk.
	if (r < 0.42) {
		return surface * 0.28 + vec3(1.0, 0.69, 0.32) * pow(1.0 - facing, 5.0);
	}
	float spin = TIME * 0.82 + 4.8 * r;
	vec2 orbit = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * point.xz;
	float inner = texture(turbulence, orbit * 0.19 + 0.05 * vec2(cos(TIME), sin(TIME))).r;
	float eddies = mix(inner, texture(turbulence, orbit * 0.15).r, smoothstep(0.47, 0.97, r));
	float rings = texture(turbulence, vec2(r * 0.93 + eddies * 0.09, orbit.y * 0.075)).r;
	float heat = 1.0 - smoothstep(0.45, 1.0, r);
	vec3 hot = mix(vec3(0.16, 0.048, 0.014), vec3(1.0, 0.62, 0.22), heat);
	return mix(hot, surface, 0.18) * (0.10 + rings * 1.34) * (1.0 + 0.67 * point.x / r)
		+ vec3(1.2, 1.0, 0.84) * exp(-48.0 * abs(r - 0.47));
}

void fragment() {
	float facing = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	vec3 surface = texture(albedo, UV).rgb;
	if (disk) {
		ALBEDO = accretion(surface, facing);
	} else {
		ALBEDO = photosphere(surface, facing);
	}
}
