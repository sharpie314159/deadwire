shader_type canvas_item;
// Screen-wide overlay for menus: faint scanlines, a slow bright sweep, edge vignette.
// Drawn on top of everything with no input, so it only tints.

uniform float scanline_alpha = 0.07;
uniform float vignette = 0.4;
uniform float sweep_speed = 0.08;
uniform vec4 tint : source_color = vec4(0.12, 0.91, 0.95, 1.0);

void fragment() {
	vec2 uv = SCREEN_UV;
	float lines = step(0.5, fract(FRAGCOORD.y / 3.0)) * scanline_alpha;
	float band = fract(TIME * sweep_speed);
	float sweep = smoothstep(0.06, 0.0, abs(uv.y - band)) * 0.05;
	vec2 centred = uv - 0.5;
	float edge = smoothstep(0.5, 0.95, length(centred * vec2(1.0, 1.25))) * vignette;
	vec3 colour = mix(vec3(0.0), tint.rgb, sweep / max(sweep + lines + edge, 0.0001));
	COLOR = vec4(colour, clamp(lines + edge + sweep, 0.0, 0.85));
}
