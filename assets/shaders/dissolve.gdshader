shader_type spatial;
// The palette material that burns away in blocky cells, with a glowing edge.

uniform sampler2D palette : source_color, filter_nearest;
uniform sampler2D glow : source_color, filter_nearest;
instance uniform float amount : hint_range(0.0, 1.0) = 0.0;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

float cell_noise(vec3 cell) {
	return fract(sin(dot(cell, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void fragment() {
	float noise = cell_noise(floor(local * 18.0));
	if (noise < amount) {
		discard;
	}
	ALBEDO = texture(palette, UV).rgb;
	ROUGHNESS = 0.9;
	float edge = step(noise, amount + 0.12) * step(0.001, amount);
	EMISSION = texture(glow, UV).rgb * 4.0 + vec3(0.1, 0.9, 1.0) * edge * 2.0;
}
