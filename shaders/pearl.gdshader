shader_type spatial;
render_mode unshaded;

void fragment() {
	vec3 n = normalize(NORMAL);
	float angle = 1.0 - max(0.0, dot(n, normalize(VIEW)));
	vec3 nacre = 0.71 + 0.24 * cos(vec3(0.0, 2.5, 4.1) + n.y * 3.0 + angle * 6.0);
	float glint = smoothstep(0.92, 0.985, dot(n, normalize(vec3(-0.4, 0.5, 0.76))));
	ALBEDO = mix(nacre, vec3(1.0, 0.97, 0.91), 0.48 + 0.45 * glint) * (1.0 - 0.39 * angle);
	ALBEDO += glint * vec3(0.7);
}
