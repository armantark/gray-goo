shader_type spatial;
render_mode cull_disabled, specular_disabled;

// Anchor the blade at its foot. Neighboring blades follow the same passing wave.
void vertex() {
	vec3 point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = TIME * 1.8 - point.x * 0.94 - point.z * 0.6 - UV.y * 1.9;
	VERTEX.xz += vec2(sin(phase), 0.53 * cos(phase + 0.75)) * UV.y * UV.y * 0.12;
}

void fragment() {
	vec3 tip = COLOR.rgb;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	tip = pow(tip, vec3(2.2));
#endif
	float midrib = 1.0 - smoothstep(0.0, 0.095 + fwidth(UV.x), abs(UV.x));
	float edge = smoothstep(0.80, 1.0, abs(UV.x));
	vec3 blade = mix(vec3(0.004, 0.085, 0.085), tip, smoothstep(0.0, 1.25, UV.y));
	ALBEDO = blade * (0.84 + 0.28 * UV.x + 0.32 * midrib + 0.29 * edge);
	EMISSION = blade * 0.16;
}

void light() {
	float band = smoothstep(0.16, 0.64, abs(dot(NORMAL, LIGHT)));
	DIFFUSE_LIGHT += (0.56 + band * 0.44) * LIGHT_COLOR * ATTENUATION / PI;
}
