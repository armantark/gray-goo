shader_type spatial;
render_mode unshaded;

uniform vec3 deep : source_color = vec3(0.024, 0.049, 0.17);
uniform vec3 blue : source_color = vec3(0.035, 0.196, 0.36);
uniform vec3 aqua : source_color = vec3(0.16, 0.63, 0.74);
uniform float clock;
uniform vec4 bite = vec4(0.0, 0.0, 1.0, -1.0);

varying vec2 surface;
varying vec2 bottom;

void vertex() {
	// Lower the light field along each orthographic ray, keeping the playable edge covered.
	surface = VERTEX.xz;
	VERTEX -= INV_VIEW_MATRIX[2].xyz * (15.0 / INV_VIEW_MATRIX[2].y);
	bottom = VERTEX.xz;
}

// Each plane of suspended motes has a different depth of focus and drift.
float motes(vec2 p, float time, float focus) {
	vec3 hash = fract(floor(p).xyx * vec3(0.1031, 0.1030, 0.0973));
	hash += dot(hash, hash.yzx + 33.33);
	vec3 seed = fract((hash.xxy + hash.yxx) * hash.zyx);
	vec2 at = fract(p) - 0.5 - (seed.xy - 0.5) * 0.64;
	at += sin(time + seed.yx * 6.28) * 0.09;
	float radius = mix(0.012, 0.052, seed.z) * focus;
	float d = dot(at, at) / (radius * radius);
	return (1.0 - smoothstep(0.0, 1.0, d)) * (0.23 + 0.77 * seed.x);
}

void fragment() {
	float time = clock * 0.17;
	vec2 under = mix(surface, bottom, 0.24);
	float age = clamp((clock - bite.w) * 1.45, 0.0, 1.0);
	vec2 radial = (surface - bite.xy) / bite.z;
	float front = length(radial) - (0.6 + 4.6 * age);
	float wave = (1.0 - smoothstep(0.0, 0.47, abs(front))) * (1.0 - age);
	under += radial * wave * bite.z * 0.22;

	// Crossing wave fronts focus light in fine, broken strands beneath the drop.
	vec2 p = mat2(vec2(0.49, -0.29), vec2(0.29, 0.49)) * under + vec2(0.07, -0.04) * clock;
	p += 1.55 * sin(under.yx * vec2(0.17, 0.23) + bottom * 0.082 + time * 0.35);
	p += 0.62 * sin(p.yx * vec2(1.32, 0.88) + time);
	vec2 flow = sin(p + 0.42 * sin(p.yx * 1.69 - time));
	float seam = 1.0 - abs(flow.x + flow.y * 0.73);
	float lens = smoothstep(0.08, 1.0, seam);
	float caustic = lens * lens * 0.045 + smoothstep(0.88, 1.0, seam) * 0.042;

	vec2 deep_uv = bottom * 0.16;
	float pool = 0.5 + 0.25 * sin(deep_uv.x - deep_uv.y + time * 0.56) + 0.25 * cos(deep_uv.y * 1.7 + flow.x);
	float shaft = 0.5 + 0.5 * cos(under.x * 0.29 + under.y * 0.18 + time + flow.y * 0.45);
	vec3 color = mix(deep, blue, 0.12 + pool * 0.55 + shaft * 0.26);
	color += aqua * (shaft * 0.022 + caustic * (0.16 + shaft * pool) + 0.42 * wave);
	float haze = motes(bottom * 0.65 + time * 0.16, time, 1.65);
	float dust = motes(under * 1.56 - time * 0.3, time * 2.0, 0.62);
	float close = 1.0 - smoothstep(0.009, 0.032, fwidth(surface.x));
	ALBEDO = color + aqua * (haze * 0.11 + dust * 0.49 * close);
}
