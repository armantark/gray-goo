shader_type spatial;
render_mode specular_disabled;

uniform sampler2D aggregate : repeat_enable, filter_linear;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
uniform vec2 center;
uniform float stretch;
uniform vec2 radii;
varying vec2 ground;

// Paint swatches in sRGB. Mix before converting so worn edges keep their ink color.
const vec3 INK = vec3(0.12, 0.23, 0.34);
const vec3 FOAM = vec3(1.0, 0.96, 0.80);
const vec3 TIDE = vec3(0.12, 0.62, 0.71);
const vec3 MINT = vec3(0.48, 0.86, 0.81);
const vec3 GOLD = vec3(1.0, 0.71, 0.16);
const vec3 CORAL = vec3(0.94, 0.31, 0.25);

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float paint(float d, float aa) {
	return 1.0 - smoothstep(-aa, aa, d);
}

// A crest curling over a striped sunset, tipped slightly uphill toward the east deck.
vec3 mural(vec2 p, float aa) {
	p = mat2(vec2(0.98, 0.20), vec2(-0.20, 0.98)) * p;
	float r = length(p);
	vec3 sun = mix(GOLD, CORAL, smoothstep(-3.9, 1.2, p.y));
	float gap = abs(fract((p.y + 0.1) / 0.79) - 0.5) * 0.79;
	sun = mix(sun, FOAM, paint(max(gap - 0.10, -p.y - 2.25), aa));
	float back = length(p - vec2(-1.42, 1.80)) - 3.90;
	float curl = 1.75 - length(p - vec2(0.54, 0.46));
	float swell = 1.65 - p.y - 0.53 * sin(0.92 * p.x);
	float wave = min(max(back, curl), swell);
	vec3 sea = mix(MINT, TIDE, paint(wave + 0.42, aa));
	sea = mix(sea, INK, paint(wave + 1.10, aa));
	sea = mix(sea, TIDE, paint(abs(swell + 1.68) - 0.15, aa));
	vec3 art = mix(sun, FOAM, paint(wave - 0.20, aa));
	art = mix(art, sea, paint(wave, aa));
	art = mix(art, FOAM, paint(abs(r - 4.83) - 0.14, aa));
	return mix(art, INK, paint(4.97 - r, aa));
}

// Fading pairs of wheel marks follow the carve, cutting across the old paint.
float skid(vec2 p, float radius, float aa) {
	float line = abs(abs(length(p) - radius) - 0.33);
	return paint(line - 0.047, aa) * smoothstep(0.52, 0.95, p.x / radius);
}

vec3 bowl(vec2 p, float r, float aa, float chips) {
	vec3 floor_color = vec3(0.59, 0.79, 0.83);
	vec3 color = floor_color;
	if (r < 6.0) {
		color = mix(color, mural(p, aa), paint(length(p) - 5.17, aa) * (0.87 - chips));
	}
	float gutter = r - radii.x + 0.36;
	color = mix(color, INK, 0.54 * paint(abs(gutter) - 0.085, aa));
	color = mix(color, FOAM, 0.70 * paint(abs(gutter + 0.16) - 0.038, aa));
	if (r > radii.x) {
		float rise = smoothstep(radii.x, radii.y, r);
		color = mix(color, TIDE, rise);
		float a = atan(p.y, p.x / stretch);
		// A sweeping tricolor ribbon climbs and drops with the riders.
		float stripe = r - 14.0 - 1.62 * sin(a * 3.0 + 0.6) - 0.53 * cos(a * 5.0);
		vec3 ribbon = mix(CORAL, GOLD, paint(stripe - 0.20, aa));
		ribbon = mix(ribbon, FOAM, paint(stripe + 0.41, aa));
		color = mix(color, ribbon, (0.93 - chips) * paint(abs(stripe) - 0.71, aa));
		color = mix(color, FOAM, (0.80 - chips) * paint(abs(stripe - 1.01) - 0.06, aa));
		float lip = radii.y - r;
		if (lip < 1.55) {
			vec2 tile = vec2(a * 200.0 / TAU, lip / 0.63);
			float check = mod(floor(tile.x) + floor(tile.y), 2.0);
			vec2 edges = abs(fract(tile) - 0.5);
			vec3 glaze = mix(INK, FOAM, check);
			glaze = mix(MINT, glaze, paint(max(edges.x, edges.y) - 0.475, aa / 0.63));
			color = mix(color, INK, paint(lip - 1.40, aa));
			color = mix(color, glaze, paint(lip - 1.26, aa));
		}
	}
	float rubber = skid(vec2(3.4 - p.x, p.y + 1.3), 16.1, aa)
			+ skid(vec2(p.y + 6.5, p.x - 2.6), 12.8, aa)
			+ skid(vec2(-p.y - 1.5, p.x), 11.9, aa);
	color *= 1.0 - rubber * (0.14 - chips * 0.29);
	return color * (1.0 - 0.14 * exp(-abs(gutter)));
}

vec3 plaza(vec2 p, float aa, float chips) {
	vec2 slab = (p + vec2(2.3, 4.7)) / 8.5;
	vec2 cut = abs(fract(slab) - 0.5);
	float joint = (0.5 - max(cut.x, cut.y)) * 8.5;
	vec3 color = vec3(0.77, 0.73, 0.66);
	color *= 0.96 + 0.08 * fract(dot(floor(slab), vec2(0.37, 0.81)));
	color *= 1.0 - 0.21 * paint(joint - 0.034, aa);
	// The tree lawns wrap around the west terraces and the two ends of the plaza.
	float lawn = max(p.x + 28.5 + 1.5 * sin(p.y * 0.18), abs(p.y + 5.0) - 28.0);
	lawn = min(lawn, length(p - vec2(46.0, -43.0)) - 11.0);
	lawn = min(lawn, length(vec2(abs(p.x - 4.0) - 31.0, p.y - 50.0)) - 11.5);
	color = mix(color, FOAM, 0.68 * paint(lawn - 0.25, aa));
	color = mix(color, vec3(0.45, 0.66, 0.39), paint(lawn, aa));
	// The carts cut across the deck from the east gate. Mark the four bays on the way in.
	float lane = length(vec2(min(p.x - 2.0, 0.0), p.y - 19.0)) - 3.25;
	float parking = max(abs(p.x - 40.5) - 7.0, abs(p.y - 8.25) - 7.75);
	vec3 asphalt = vec3(0.40, 0.46, 0.52);
	float dash = max(abs(p.y - 19.0) - 0.09, abs(fract(p.x / 4.5) - 0.5) - 0.24);
	asphalt = mix(asphalt, GOLD, paint(max(dash, 2.0 - p.x), aa) * (0.96 - chips));
	vec2 bay = abs(vec2(fract((p.x - 33.5) / 7.0) - 0.5, fract((p.y - 0.5) / 7.0) - 0.5));
	float lines = (0.5 - max(bay.x, bay.y)) * 7.0;
	asphalt = mix(asphalt, FOAM, paint(max(lines - 0.085, p.y - 14.6), aa) * (0.84 - chips));
	return mix(color, asphalt, paint(min(lane, parking), aa));
}

void fragment() {
	vec2 p = ground - center;
	float r = length(p / vec2(stretch, 1.0));
	float aa = max(0.01, 0.56 * length(fwidth(ground)));
	float cloud = texture(wear, ground * 0.032).r - 0.5;
	float flecks = texture(wear, ground * 0.38).r - 0.5;
	float stone = texture(aggregate, ground * 0.11).r - 0.64;
	float chips = smoothstep(0.19, 0.44, flecks + cloud * 0.5) * 0.37;
	vec3 pigment;
	if (r <= radii.y) {
		pigment = bowl(p, r, aa, chips);
	} else {
		pigment = plaza(ground, aa, chips);
	}
	pigment *= 1.0 - 0.39 * exp(-abs(r - radii.y) * 4.8);
	pigment *= 1.0 + 0.14 * cloud + 0.12 * flecks + 1.6 * stone;
	ALBEDO = OUTPUT_IS_SRGB ? pigment : pigment * pigment;
	ROUGHNESS = 0.93;
}

void light() {
	float facing = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += (0.12 + 0.99 * facing) * ATTENUATION * LIGHT_COLOR / PI;
}
