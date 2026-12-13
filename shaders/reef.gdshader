shader_type spatial;
render_mode specular_disabled;

void fragment() {
	vec3 color = COLOR.rgb;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	color = pow(color, vec3(2.2));
#endif
	float r = length(UV);
	vec2 cell = UV * 13.0;
	cell.x += 0.5 * mod(floor(cell.y), 2.0);
	float pores = 1.0 - smoothstep(0.06, 0.19, length(fract(cell) - 0.5));
	float close = 1.0 - smoothstep(0.012, 0.05, fwidth(r));
	float growth = 0.95 + 0.05 * sin(54.0 * r + sin(UV.x * 9.0));
	ALBEDO = color * mix(1.0, growth + pores * 0.27, close);
	EMISSION = color * 0.13;
}

void light() {
	float band = smoothstep(-0.1, 0.18, dot(NORMAL, LIGHT)) * 0.42;
	band += smoothstep(0.56, 0.73, dot(NORMAL, LIGHT)) * 0.37;
	DIFFUSE_LIGHT += (0.21 + band) * LIGHT_COLOR * ATTENUATION / PI;
}
