shader_type canvas_item;
// A nav tab icon (nav_icon.gd): grey = 1 turns it into the soft grey shape of a closed tab
// (no colours, lighter, half see-through); grey = 0 is Luna's full colours.
// soft = 1 (the floating crystal bar, nav_dock.gd NAV_STYLE): a closed tab keeps a little of its colour and
// stays solid, only dimmed and cooled, so the bar never reads as four greyed-out, unloaded buttons.

uniform float grey = 0.0;
uniform float soft = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 g = vec3(min(l * 2.1 + 0.08, 1.0));
	vec3 dim = mix(c.rgb, vec3(l) * vec3(0.86, 0.95, 1.08), 0.5) * 0.9 + vec3(0.02, 0.035, 0.07);
	c.rgb = mix(c.rgb, mix(g, dim, soft), grey);
	c.a *= 1.0 - mix(0.42, 0.1, soft) * grey;
	COLOR = c;
}
