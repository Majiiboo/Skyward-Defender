shader_type canvas_item;
// THE MATTE bottom bar (nav_dock.gd, NavDock.MATTE; 9 Dec, DESIGN-DECISIONS.md H7: "the bottom bar refined once
// for the whole game"). One quad, drawn by the dock; it never reads the screen and never uses TIME, so a still
// bar costs nothing. Every colour is a kit token handed in by nav_dock.gd (ui_kit.gd T_*): nothing is mixed here.
//   the body   a calm matte panel (T_PANEL) with the kit's ONE 1 px border (T_BORDER) and a quiet shadow under it
//   selected   a soft selected fill (T_SEL_FILL) behind the open tab and a short selection-blue mark (T_SELECT)
//              on the bar's top edge above it. Both glide to a tapped tab (nav_dock.gd moves `socket`).
// The old look (the floating crystal: glass, cyan glow, a raised socket) is nav_crystal.gdshader, untouched.

uniform vec4 pill = vec4(0.0);          // the bar: x, y, w, h in the dock's own pixels
uniform vec3 socket = vec3(0.0);        // the open tab: centre x, (y unused), z > 0 = there is one
uniform vec2 sock_k = vec2(1.0);        // the mark's stretch (x) while it glides
uniform float radius = 16.0;            // the bar's corners
uniform vec2 tile = vec2(68.0, 6.0);    // the selected fill: its width, and how far it sits inside the bar's top and bottom (width 0 = none)
uniform vec2 mark = vec2(28.0, 3.0);    // the selection mark: width, height
uniform vec4 c_panel : source_color = vec4(0.08, 0.14, 0.2, 1.0);
uniform vec4 c_border : source_color = vec4(0.19, 0.26, 0.33, 1.0);
uniform vec4 c_select : source_color = vec4(0.47, 0.73, 0.85, 1.0);
uniform vec4 c_sel_fill : source_color = vec4(0.17, 0.27, 0.34, 1.0);
uniform float sel_k = 1.0;   // how much of the selected fill shows over the panel (nav_dock.gd M_SEAT_K)

varying vec2 local;

void vertex() {
	local = VERTEX;
}

float sd_round_box(vec2 p, vec4 r, float rad) {
	vec2 c = r.xy + r.zw * 0.5;
	vec2 q = abs(p - c) - r.zw * 0.5 + rad;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - rad;
}

void fragment() {
	vec2 p = local;
	float rad = min(radius, pill.w * 0.5);
	float d = sd_round_box(p, pill, rad);
	// (no `return` in fragment(): Godot does not allow it, see nav_crystal.gdshader)
	if (d > 16.0 || pill.w < 4.0) {
		COLOR = vec4(0.0);
	} else {
		float in_b = 1.0 - smoothstep(-0.5, 0.5, d);
		// a quiet shadow under the panel (it sits over the moving Home world)
		float sh = exp(-max(sd_round_box(p - vec2(0.0, 3.0), pill, rad), 0.0) / 4.5) * 0.32 * (1.0 - in_b);
		vec3 col = c_panel.rgb;
		if (socket.z > 0.0 && tile.x > 0.0) {
			// the selected fill behind the open tab
			vec4 tr = vec4(socket.x - tile.x * 0.5, pill.y + tile.y, tile.x, pill.w - tile.y * 2.0);
			float t_in = 1.0 - smoothstep(-0.5, 0.5, sd_round_box(p, tr, 12.0));
			col = mix(col, c_sel_fill.rgb, t_in * sel_k);
		}
		// the one 1 px border, just inside the edge
		float rim = 1.0 - smoothstep(0.0, 1.0, abs(d + 0.5));
		col = mix(col, c_border.rgb, rim);
		if (socket.z > 0.0) {
			// the selection mark: a short bar on the top edge, over the border
			float mw = mark.x * sock_k.x;
			vec4 mr = vec4(socket.x - mw * 0.5, pill.y - mark.y, mw, mark.y * 2.0);
			float m_in = 1.0 - smoothstep(-0.5, 0.5, sd_round_box(p, mr, mark.y));
			col = mix(col, c_select.rgb, m_in);
		}
		float a = in_b + sh;
		COLOR = vec4(col * in_b / max(a, 0.0001), a);
	}
}
