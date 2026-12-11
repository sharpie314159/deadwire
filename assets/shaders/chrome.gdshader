shader_type spatial;
// Swaps the bare-metal swatches of the shared palette for a chosen chrome finish.

uniform sampler2D palette_texture : source_color, filter_nearest;
uniform vec3 finish : source_color;

bool near(vec3 colour, vec3 swatch) {
	return distance(colour, swatch) < 0.02;
}

void fragment() {
	vec3 base = texture(palette_texture, UV).rgb;
	// chrome, worn steel, steel, dark steel, gunmetal (linear)
	bool metal = near(base, vec3(0.578, 0.644, 0.716)) || near(base, vec3(0.254, 0.287, 0.333))
			|| near(base, vec3(0.069, 0.085, 0.122)) || near(base, vec3(0.027, 0.034, 0.051))
			|| near(base, vec3(0.042, 0.051, 0.065));
	float shade = clamp(dot(base, vec3(0.333)) * 1.4 + 0.55, 0.0, 1.2);
	ALBEDO = metal ? finish * shade : base;
	METALLIC = metal ? 0.85 : 0.0;
	ROUGHNESS = metal ? 0.3 : 0.9;
}
