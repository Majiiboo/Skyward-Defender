shader_type canvas_item;
// THE DIM BEHIND A SHEET OR A POP-UP (frost.gd, MOTION-STANDARD.md phase 4): the page behind, frozen and blurred
// once when it opened (frost_tex), pushed back under a navy tint that is darker at the rim. How much of each comes
// from the dim's own opacity (COLOR.a: a sheet's dim follows how far the sheet has risen, a dialog's fades in), so
// the frost is always in step with the motion. A fine grain keeps the dark gradient from banding on an 8-bit
// screen. Until the frozen picture is ready (the first frame) it is the tint alone, as the battery-saver dim.
uniform sampler2D frost_tex : filter_linear, repeat_disable;
uniform float ready = 0.0;
uniform float grain = 0.006;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float a = COLOR.a;
	vec2 v = SCREEN_UV - vec2(0.5, 0.36);
	float rim = clamp(dot(v, v) * 1.7, 0.0, 1.0);
	vec3 tint = mix(vec3(0.03, 0.062, 0.135), vec3(0.006, 0.014, 0.036), rim);
	// triangular noise, about one 8-bit step either way
	float n = hash(FRAGCOORD.xy) + hash(FRAGCOORD.yx + 17.31) - 1.0;
	if (ready > 0.5) {
		vec3 b = texture(frost_tex, SCREEN_UV).rgb;
		b = mix(vec3(dot(b, vec3(0.3, 0.59, 0.11))), b, 0.8);
		vec3 c = mix(b, tint, clamp(a * (0.9 + 0.22 * rim), 0.0, 1.0));
		COLOR = vec4(c + n * grain, smoothstep(0.0, 0.25, a));
	} else {
		COLOR = vec4(tint + n * grain, clamp(a * (0.9 + 0.22 * rim), 0.0, 1.0));
	}
}
