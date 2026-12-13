shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, world_vertex_coords;

uniform float clock;
uniform vec4 bite = vec4(0.0, 0.0, 1.0, -1.0);
uniform vec3 tint : source_color = vec3(0.19, 0.65, 0.82);
varying float radiance;

void vertex() {
	// The oxygen and both hydrogens share their current and phase.
	float phase = INSTANCE_CUSTOM.x;
	vec3 eddy = vec3(cos(0.12 * clock + phase), sin(0.16 * clock + phase), sin(0.09 * clock + phase));
	VERTEX += eddy * INSTANCE_CUSTOM.y;
	float age = clamp((clock - bite.w) * 1.45, 0.0, 1.0);
	vec2 radial = (VERTEX.xz - bite.xy) / bite.z;
	float front = length(radial) - (0.6 + 4.6 * age);
	float swell = (1.0 - smoothstep(0.0, 1.8, abs(front))) * (1.0 - age);
	VERTEX.xz += radial * bite.z * swell * 0.15;
	radiance = INSTANCE_CUSTOM.z + 0.15 * swell;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = max(0.0, n.z);
	float limb = (1.0 - smoothstep(0.31, 0.82, facing)) * smoothstep(0.04, 0.47, facing);
	float key = max(dot(n, vec3(-0.45, 0.55, 0.70)), 0.0);
	ALBEDO = tint;
	ALPHA = radiance * (0.085 * facing + limb * (0.29 + key * 0.41) + 0.77 * pow(key, 19.0));
}
