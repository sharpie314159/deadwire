shader_type spatial;
// Procedural camo patterns in object space, flat shaded like the rest of the kit.
render_mode cull_back;

uniform vec3 base_colour : source_color;
uniform vec3 accent_colour : source_color;
uniform vec3 detail_colour : source_color;
uniform int pattern = 0;
uniform float metallic_amount = 0.0;
// The model's own lights stay as they are.
uniform sampler2D light_albedo : source_color, filter_nearest;
uniform sampler2D light_emission : source_color, filter_nearest;
uniform bool keep_lights = false;

varying vec3 local;

float noise3(vec3 p) {
	return fract(sin(dot(floor(p), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 colour = base_colour;
	float glow = 0.0;
	if (pattern == 1) {
		float band = fract((local.z * 1.0 + local.y * 0.6) * 22.0);
		colour = band < 0.45 ? accent_colour : base_colour;
		colour = band > 0.9 ? detail_colour : colour;
	} else if (pattern == 2) {
		float band = fract(local.z * 20.0 + sin(local.y * 130.0) * 0.35 + sin(local.x * 90.0) * 0.2);
		colour = band < 0.28 ? detail_colour : (band < 0.5 ? accent_colour : base_colour);
	} else if (pattern == 3) {
		float n = noise3(local * 70.0);
		colour = n < 0.33 ? base_colour : (n < 0.66 ? accent_colour : detail_colour);
	} else if (pattern == 4) {
		vec2 uv = vec2(local.z, local.y) * 60.0;
		vec2 a = mod(uv, vec2(1.0, 1.732)) - vec2(0.5, 0.866);
		vec2 b = mod(uv - vec2(0.5, 0.866), vec2(1.0, 1.732)) - vec2(0.5, 0.866);
		vec2 cell = dot(a, a) < dot(b, b) ? a : b;
		colour = length(cell) > 0.43 ? accent_colour : base_colour;
	} else if (pattern == 5 || pattern == 6) {
		vec3 grid = fract(local * 45.0);
		float row = noise3(local * vec3(45.0, 15.0, 45.0));
		bool trace = (grid.z < 0.14 && row > 0.4) || (grid.y < 0.14 && row < 0.35);
		colour = trace ? accent_colour : base_colour;
		if (trace && pattern == 6) {
			glow = 0.5 + 0.5 * sin(TIME * 5.0 - local.z * 40.0);
		}
	}
	ALBEDO = colour;
	EMISSION = colour * glow * 1.6;
	METALLIC = metallic_amount;
	ROUGHNESS = mix(0.85, 0.35, metallic_amount);
	if (keep_lights) {
		vec3 lamp = texture(light_emission, UV).rgb;
		if (max(lamp.r, max(lamp.g, lamp.b)) > 0.05) {
			ALBEDO = texture(light_albedo, UV).rgb;
			EMISSION = lamp * 4.0;
			METALLIC = 0.0;
		}
	}
}
