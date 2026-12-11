shader_type canvas_item;
// Turns concept art painted on black into a transparent image: the brightest channel
// becomes alpha and the colour is un-premultiplied, so glows fade out instead of
// leaving a black box. Over black it looks exactly like the source.

uniform float gain = 3.0;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float alpha = clamp(max(source.r, max(source.g, source.b)) * gain, 0.0, 1.0);
	COLOR = vec4(min(source.rgb / max(alpha, 0.001), vec3(1.0)), alpha * source.a) * COLOR;
}
