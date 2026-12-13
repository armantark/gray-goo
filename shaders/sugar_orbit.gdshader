shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 base_color : source_color = vec3(0.29, 0.83, 1.0);
uniform float electrons;
uniform float speed;
uniform float first = -1.0;
uniform float second = -1.0;

// Loose electrons leave a trail only while present. In a settled atom the entire shell
// is one drawing, including a point of light for each electron.
float trail(float angle, float spacing, float radial, bool draw_head) {
	float arc = mod(angle + 0.13, spacing) - 0.13;
	float wake = exp(-max(arc, 0.0) * 3.2) * smoothstep(-0.04, 0.02, arc);
	float glow = wake * (1.0 - smoothstep(0.0, 1.0, radial));
	if (draw_head) {
		glow += 1.8 * (1.0 - smoothstep(0.31, 0.81, length(vec2(arc * 11.0, radial))));
	}
	return glow;
}

void fragment() {
	float side = abs(UV.y);
	float core = 1.0 - smoothstep(0.025, 0.065 + fwidth(UV.y), side);
	float plume = 0.0;
	if (electrons > 0.0) {
		plume = trail(TIME * speed - UV.x, TAU / electrons, side, true);
	} else {
		if (first >= 0.0) { plume += trail(first - UV.x, TAU, side, false); }
		if (second >= 0.0) { plume += trail(second - UV.x, TAU, side, false); }
	}
	vec3 tint = mix(base_color, vec3(0.48, 0.91, 1.0), min(plume, 1.0));
	ALBEDO = tint * (1.0 + plume);
	ALPHA = min(1.0, core * 0.43 + (1.0 - side) * 0.084 + plume * 0.66);
}
