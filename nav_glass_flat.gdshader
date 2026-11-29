shader_type canvas_item;
// The bottom bar in BATTERY SAVER (nav_dock.gd): the same pill and blue capsule as nav_glass.gdshader, but
// it does NOT read the screen (no blur). Reading the screen makes the phone copy the picture it is drawing
// in the middle of every frame, which is one of the dearer things a menu can do. Here the pill is plain
// dark navy, nearly solid, with the same rim, capsule and glow.

uniform vec2 vp_size = vec2(480.0, 960.0);   // (unused; kept so nav_dock.gd sets the same values on both)
uniform vec4 pill = vec4(0.0);               // x, y, w, h in the dock's own pixels
uniform vec4 cap = vec4(0.0);
uniform float cap_a = 1.0;                   // 0 hides the capsule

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
	float dp = sd_round_box(local, pill, min(pill.w * 0.5, 40.0));
	float dc = sd_round_box(local, cap, min(24.0, min(cap.z, cap.w) * 0.5));
	float in_p = 1.0 - smoothstep(-0.5, 0.5, dp);
	float in_c = (1.0 - smoothstep(-0.5, 0.5, dc)) * cap_a;
	vec3 glow_col = vec3(0.31, 0.88, 1.0);
	float glow = cap_a * step(0.0, dc) * exp(-dc / 7.0) * 0.55;
	vec4 outc = vec4(glow_col, glow);
	if (in_p > 0.0 || in_c > 0.0) {
		// the pill: dark navy, a 1 px light rim just inside its edge
		vec3 pc = vec3(0.045, 0.075, 0.14);
		pc = mix(pc, vec3(1.0), (1.0 - smoothstep(0.0, 1.0, abs(dp + 0.7))) * 0.16);
		pc = mix(pc, glow_col, glow);
		// the capsule: blue, a cyan rim, a faint white line along its top inside
		vec3 cc = vec3(0.10, 0.27, 0.56);
		cc = mix(cc, vec3(1.0), (1.0 - smoothstep(0.0, 1.2, abs(local.y - (cap.y + 2.6)))) * step(dc, -2.0) * 0.3);
		cc = mix(cc, vec3(0.47, 0.894, 1.0), (1.0 - smoothstep(0.0, 1.4, abs(dc + 0.9))) * 0.92);
		vec3 col = mix(pc, cc, in_c);
		float a = max(in_p * 0.94, in_c);
		outc = vec4(mix(glow_col, col, a / max(max(a, glow), 0.0001)), max(a, glow));
	}
	COLOR = outc;
}
