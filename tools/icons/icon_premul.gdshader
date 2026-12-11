shader_type canvas_item;
render_mode blend_premul_alpha;
// Draws a viewport texture whose colours are already multiplied by alpha.

uniform float strength = 1.0;
uniform float alpha_scale = 1.0;
uniform float radius = 0.0;

void fragment() {
	vec4 sum = vec4(0.0);
	if (radius <= 0.0) {
		sum = texture(TEXTURE, UV);
	} else {
		float total = 0.0;
		for (int i = 0; i < 64; i++) {
			float f = (float(i) + 0.5) / 64.0;
			float r = radius * sqrt(f);
			float a = float(i) * 2.39996;
			float w = 1.0 - f * 0.8;
			sum += texture(TEXTURE, UV + vec2(cos(a), sin(a)) * r * TEXTURE_PIXEL_SIZE) * w;
			total += w;
		}
		sum /= total;
	}
	COLOR = vec4(sum.rgb * strength, clamp(sum.a * alpha_scale, 0.0, 1.0));
}
