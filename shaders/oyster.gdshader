shader_type spatial;
render_mode specular_disabled;

// Both valves share the same ribs. Each rib radiates from the hinge behind the cup.
varying float rib;
varying float edge;
varying float interior;
varying vec2 shell;
void vertex() {
	shell = VERTEX.xz;
	float angle = atan(VERTEX.x, VERTEX.z + 1.02);
	rib = 0.5 + 0.5 * cos(angle * 32.0);
	edge = length(VERTEX.xz);
	interior = step(0.98, -NORMAL.y);
	VERTEX.xz *= 1.0 + 0.055 * rib * edge;
	VERTEX.y *= 0.89 + rib * 0.17;
}

void fragment() {
	vec3 outer = mix(vec3(0.14, 0.064, 0.38), vec3(0.59, 0.37, 0.88), rib);
	float r = length(shell);
	float luster = 0.5 + 0.5 * sin(19.0 * r + shell.x * 4.0);
	vec3 inside = mix(vec3(0.23, 0.07, 0.29), vec3(0.94, 0.42, 0.47), r);
	inside += vec3(0.06, 0.18, 0.22) * luster;
	vec3 glaze = mix(outer, inside, interior);
	glaze = mix(glaze, vec3(1.0, 0.79, 0.56), smoothstep(0.93, 0.975, edge));
	ALBEDO = glaze;
	EMISSION = glaze * 0.075;
}

void light() {
	float band = smoothstep(-0.1, 0.45, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += (0.42 + 0.58 * band) * ATTENUATION * LIGHT_COLOR / PI;
}
