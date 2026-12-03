shader_type canvas_item;
// A nav tab icon (nav_icon.gd): grey = 1 turns it into the look of a closed tab; grey = 0 is Luna's full colours.
// soft = 0 (old): a soft grey shape, half see-through.
// soft = 1 (the floating crystal bar, nav_dock.gd): a closed tab keeps its FULL colours, only a touch calmer
// (a little less saturated, a little darker, a hint of the bar's blue), solid, so the bar never reads as
// four greyed-out, unloaded buttons (Rudy 2026-12-02).

uniform float grey = 0.0;
uniform float soft = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 g = vec3(min(l * 2.1 + 0.08, 1.0));
	vec3 calm = mix(c.rgb, vec3(l), 0.2) * vec3(0.80, 0.84, 0.90) + vec3(0.01, 0.02, 0.04);
	c.rgb = mix(c.rgb, mix(g, calm, soft), grey);
	c.a *= 1.0 - mix(0.42, 0.0, soft) * grey;
	COLOR = c;
}
