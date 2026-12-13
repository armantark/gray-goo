shader_type spatial;
render_mode specular_disabled;

uniform sampler2D sand : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D depletion_mask : filter_linear, repeat_disable;
uniform vec2 extent;
uniform float waterline;
varying vec3 point;

void vertex() {
	point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// A curved lattice of light follows the sand, including the slopes of the reef.
float caustic(vec2 p, float t) {
	p += 0.43 * sin(p.yx * 1.6 + vec2(t, -t)) + 0.19 * cos(p * 2.4 - t);
	vec3 wave = vec3(p.x, p.y * 0.866 - p.x * 0.5, p.y * 0.866 + p.x * 0.5);
	vec3 crests = cos(wave * 3.2 + 0.55 * sin(wave.zxy * 2.5 + t));
	float ridge = min(crests.x, min(crests.y, crests.z)) + 1.0;
	return 1.0 - smoothstep(0.0, 0.038 + fwidth(ridge) * 0.7, ridge);
}

void fragment() {
	vec2 p = point.xz;
	vec2 size = vec2(textureSize(depletion_mask, 0));
	vec2 uv = (p / (extent * 2.0) + 0.5) * (size - 1.0) + 0.5;
	float fill = texture(depletion_mask, uv / size).r;
	float depth = max(0.0, waterline - point.y);
	float wet = smoothstep(0.015, 0.07, fill) * smoothstep(0.0, 0.09, depth);
	float t = TIME * 0.46;
	float ripple = p.y + 0.37 * p.x + 0.48 * sin(p.x * 0.91 + p.y * 0.55);
	float ridges = sin(ripple * 6.0 + 1.3 * sin(p.y * 2.4)) * 0.5 + 0.5;
	float patch = sin(0.52*p.x + sin(p.y*0.82)) * cos(0.47*p.y - sin(p.x*0.93));
	float basin = smoothstep(0.18, 1.40, depth + 0.11 * patch);
	vec3 water = mix(vec3(0.19, 0.76, 0.64), vec3(0.009, 0.195, 0.40), basin);
	vec3 beach = mix(vec3(0.83, 0.57, 0.32), vec3(1.0, 0.85, 0.57), smoothstep(-0.2, 0.75, point.y));
	vec3 bed = mix(beach, water, wet);
	vec3 grains = texture(sand, p * 0.34).rgb;
	bed *= 0.90 + ridges * 0.055 + patch * 0.063 + (grains.r - 0.4) * 0.7;
	vec2 swell = p * 0.62 + 0.26 * sin(p.yx * 0.36 + t);
	float lines = caustic(swell, t) * (0.58 + 0.38 * sin(t + patch * 3.0));
	float sun = smoothstep(0.17, 0.89, sin(p.x * 0.7 + p.y * 0.33 + 0.5 * sin(t)));
	float rays = lines * 0.115 + sun * 0.045;
	ALBEDO = bed + wet * rays * vec3(0.49, 1.0, 0.98);
	ROUGHNESS = 1.0;
}

void light() {
	float diffuse = smoothstep(-0.2, 0.72, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += (0.37 + 0.63 * diffuse) * ATTENUATION * LIGHT_COLOR / PI;
}
