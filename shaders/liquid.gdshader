shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec4 pigment : source_color;
uniform sampler2D depletion_mask : filter_linear, repeat_disable;
uniform vec2 extent;
uniform float mask_threshold;
uniform vec4 wake[6];
varying vec2 point;

void vertex() {
	point = VERTEX.xz;
}

void fragment() {
	vec2 texels = vec2(textureSize(depletion_mask, 0));
	vec2 uv = (point / (extent * 2.0) + 0.5) * (texels - 1.0) + 0.5;
	float fill = texture(depletion_mask, uv / texels).r;
	if (fill <= mask_threshold) { discard; }
	float t = TIME * 0.8;
	vec2 chop = point + 0.24 * sin(point.yx * 1.7 + vec2(t, -t));
	float foam = 1.0 - smoothstep(0.035, 0.11 + 0.05 * sin(chop.x * 3.1 + t), fill);
	float wave = sin(chop.x * 1.4 + t) + sin(chop.y * 6.3 - t) + sin(dot(chop, vec2(2.2, 3.6)) + 1.8*t);
	float glint = smoothstep(2.75, 2.94, wave);
	float crest = 0.0;
	for (int i = 0; i < 6; i++) {
		// Each sample stores the radius at contact, so old waves never jump with the goo.
		vec4 ripple = wake[i];
		float age = ripple.w;
		float d = length(point - ripple.xy) / max(ripple.z, 0.01);
		float width = 0.08 + 0.09 * age;
		float ring = 1.0 - smoothstep(0.0, width, abs(d - 0.83 - 1.7 * age));
		crest = max(crest, ring * (1.0 - age));
	}
	float light = max(max(foam, glint * 0.8), crest * 0.9);
	ALBEDO = mix(pigment.rgb, vec3(0.84, 1.0, 0.98), light);
	ALPHA = (0.11 + light * 0.74) * smoothstep(mask_threshold, 0.035, fill);
}
