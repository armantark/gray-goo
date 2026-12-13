shader_type spatial;
render_mode unshaded;

uniform vec3 gaze = vec3(0.0, 0.0, 1.0);
uniform vec4 white : source_color = vec4(0.94, 0.96, 0.91, 1.0);
uniform vec4 ink : source_color = vec4(0.025, 0.045, 0.055, 1.0);
varying vec3 eye_position;

void vertex() {
	eye_position = VERTEX;
}

void fragment() {
	float alignment = dot(normalize(eye_position), gaze);
	float edge = max(fwidth(alignment), 0.001);
	float pupil = smoothstep(0.86 - edge, 0.86 + edge, alignment);
	vec3 sclera = white.rgb * mix(vec3(0.59, 0.77, 0.85), vec3(1.0), smoothstep(-0.9, 0.24, NORMAL.y));
	vec3 catchlight = normalize(gaze + vec3(-0.18, 0.2, 0.0));
	float gleam = smoothstep(0.97 - edge, 0.997, dot(normalize(eye_position), catchlight));
	ALBEDO = mix(sclera, mix(ink.rgb, vec3(1.0), gleam), pupil);
}
