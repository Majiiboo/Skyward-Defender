shader_type canvas_item;
render_mode blend_disabled, unshaded;
// ONE PASS OF THE FROZEN BLUR (frost.gd, MOTION-STANDARD.md phase 4): four bilinear taps on the diagonals,
// `off` texels of the source away from the middle (Kawase). The first pass reads the whole screen and shrinks
// it (off 1 = each tap averages a 2 x 2 block: a 4 x 4 box for a quarter-size picture); the next ones read the
// pass before at the same size, a little further out each time. Runs once per open, never per frame.
uniform float off = 1.5;

void fragment() {
	vec2 t = TEXTURE_PIXEL_SIZE * off;
	vec3 c = texture(TEXTURE, UV + vec2(t.x, t.y)).rgb;
	c += texture(TEXTURE, UV + vec2(-t.x, t.y)).rgb;
	c += texture(TEXTURE, UV + vec2(t.x, -t.y)).rgb;
	c += texture(TEXTURE, UV + vec2(-t.x, -t.y)).rgb;
	COLOR = vec4(c * 0.25, 1.0);
}
