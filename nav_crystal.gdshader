shader_type canvas_item;
// THE FLOATING CRYSTAL bottom bar (nav_dock.gd; Rudy chose it 2026-12-02: "I like B"). One quad, drawn by the
// dock; it never reads the screen (no blur), so it costs the same on a phone as on the PC.
//   the body    a floating rounded bar of deep blue glass: a top-to-bottom gradient, faint diagonal facets,
//               a bright line just inside its top edge, a lit rim (bright on top, dim below), a soft cyan
//               glow round it and a dark shadow under it so it floats over the page
//   the socket  a raised round socket under the OPEN tab: the bar's top edge swells up round it (one smooth
//               outline, so it never pops while it moves), a glass lens in its bowl with a lit ring. It glides
//               to a tapped tab (nav_dock.gd moves its centre), stretching a little on the way and leaving a
//               short streak of light along the bar behind it. On Battle a slow ring of light breathes out of it.

uniform vec4 pill = vec4(0.0);          // the bar: x, y, w, h in the dock's own pixels
uniform vec3 socket = vec3(0.0);        // the socket: centre x, y, radius (radius 0 = none)
uniform vec2 sock_k = vec2(1.0);        // its stretch (x, y) while it glides
uniform float trail_x = 0.0;            // where the streak ends (lags behind the socket, meets it at rest)
uniform float gold = 0.0;               // 1 = Battle is open (a warm touch on the ring)
uniform float pulse = 0.0;              // 1 = the breathing ring (Battle open, not Battery saver)
uniform int bowl_style = 0;             // 0 = the glass lens in a dark groove and a lit ring; 1 = the ring only; 2 = no circle (NavDock.BOWL)

varying vec2 local;

void vertex() {
	local = VERTEX;
}

float sd_round_box(vec2 p, vec4 r, float rad) {
	vec2 c = r.xy + r.zw * 0.5;
	vec2 q = abs(p - c) - r.zw * 0.5 + rad;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - rad;
}

float smin(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

// distance to the socket's circle, stretched while it glides (an ellipse, near enough)
float sock_d(vec2 p, float r) {
	vec2 q = (p - socket.xy) / sock_k;
	return length(q) * min(sock_k.x, sock_k.y) - r;
}

// the body's outline: the rounded bar, swollen up round the socket
float body_d(vec2 p) {
	float d = sd_round_box(p, pill, min(pill.w * 0.5, 30.0));
	if (socket.z > 0.0) {
		d = smin(d, sock_d(p, socket.z), 14.0);
	}
	return d;
}

// straight-alpha "colour c at alpha a, laid over dst"
vec4 over(vec4 dst, vec3 c, float a) {
	float oa = a + dst.a * (1.0 - a);
	return vec4((c * a + dst.rgb * dst.a * (1.0 - a)) / max(oa, 0.0001), oa);
}

void fragment() {
	vec2 p = local;
	vec3 cyan = vec3(0.31, 0.88, 1.0);
	vec3 warm = vec3(1.0, 0.80, 0.42);
	float d = body_d(p);
	// far from the bar and the socket nothing shows (shadow and glow under 1%): skip the rest, the four extra body_d
	// of the normal included (2026-12-02 perf audit: the quad covers much empty screen)
	// (no `return` here: Godot does not allow it in fragment(); it broke the whole bar into a white strip in dev445)
	bool far_off = d > 40.0 && (socket.z <= 0.0 || length((p - socket.xy) / sock_k) > 60.0);
	if (far_off) {
		COLOR = vec4(0.0);
	} else {
	// the outline's normal (which way the edge faces): lights the rim from above
	vec2 n = normalize(vec2(body_d(p + vec2(1.0, 0.0)) - body_d(p - vec2(1.0, 0.0)),
		body_d(p + vec2(0.0, 1.0)) - body_d(p - vec2(0.0, 1.0))) + 0.00001);
	float up = clamp(-n.y, 0.0, 1.0);
	// light from the socket's lens (falls on the body, its rim and the glow round it)
	float sdist = length((p - socket.xy) / sock_k);
	float s_light = step(0.001, socket.z) * exp(-sdist / 46.0);
	float outside = step(0.0, d);

	// ---- outside the body: a shadow under it and a soft cyan glow round it
	float sh = exp(-max(sd_round_box(p - vec2(0.0, 6.0), pill, min(pill.w * 0.5, 30.0)), 0.0) / 8.0) * 0.6;
	float glow = exp(-max(d, 0.0) / 9.0) * (0.10 + 0.5 * s_light + 0.3 * up);
	vec4 outc = vec4(0.0, 0.0, 0.0, sh * outside);
	outc = over(outc, cyan, min(glow, 1.0) * outside);

	// ---- the body
	float in_b = 1.0 - smoothstep(-0.6, 0.6, d);
	if (in_b > 0.0) {
		float v = (p.y - pill.y) / max(pill.w, 1.0);   // 0 at the bar's top, 1 at its bottom
		vec3 col = mix(vec3(0.13, 0.20, 0.37), vec3(0.03, 0.048, 0.10), smoothstep(-0.3, 1.0, v));
		// faint diagonal facets: the glass of a cut crystal
		float f = fract((p.x + p.y * 1.7) / 150.0);
		col += vec3(0.5, 0.8, 1.0) * (smoothstep(0.0, 0.04, f) - smoothstep(0.30, 0.34, f)) * 0.022;
		col += vec3(0.5, 0.8, 1.0) * (smoothstep(0.52, 0.55, f) - smoothstep(0.60, 0.63, f)) * 0.035;
		// the socket's pool of light on the glass
		col += cyan * s_light * 0.18;
		// the inner top highlight: a bright line just inside the top edge, brightest round the socket
		float edge_mid = 1.0 - smoothstep(0.0, pill.z * 0.5, abs(p.x - (pill.x + pill.z * 0.5)));
		float top_line = (1.0 - smoothstep(0.0, 1.1, abs(d + 2.2))) * up * up;
		col = mix(col, vec3(0.85, 0.97, 1.0), top_line * (0.22 + 0.25 * edge_mid + 0.6 * s_light));
		// a soft sheen under the top edge
		col += vec3(0.4, 0.7, 1.0) * up * exp(d / 7.0) * 0.07;
		// the rim: 1 px, light on top, dim at the bottom, warmed by the socket
		float rim = 1.0 - smoothstep(0.0, 1.0, abs(d + 0.6));
		col = mix(col, mix(vec3(0.3, 0.5, 0.8), vec3(0.75, 0.95, 1.0), up), rim * (0.25 + 0.5 * up + 0.6 * s_light));
		outc = over(outc, col, in_b * 0.97);
	}

	// ---- the streak: light along the bar from the socket back to where it came from
	if (socket.z > 0.0 && abs(trail_x - socket.x) > 1.0) {
		float x0 = min(trail_x, socket.x);
		float x1 = max(trail_x, socket.x);
		float t = clamp((p.x - trail_x) / (socket.x - trail_x), 0.0, 1.0);   // 0 at the streak's end, 1 at the socket
		float cx = clamp(p.x, x0, x1);
		float w = mix(2.0, socket.z * 0.6, t);
		float dd = length(vec2(p.x - cx, p.y - socket.y));
		float tr = exp(-max(dd - w * 0.3, 0.0) / max(w * 0.6, 1.0)) * sqrt(t) * 0.55;
		float core = (1.0 - smoothstep(0.0, 1.5, abs(p.y - socket.y))) * step(x0, p.x) * step(p.x, x1) * t * 0.7;
		outc = over(outc, mix(cyan, vec3(0.9, 1.0, 1.0), core), min(max(tr, core), 1.0) * in_b);
	}

	// ---- the socket without its bowl (bowl_style 1 = a lit ring, no dark lens; 2 = no circle at all, only a soft
	// light under the icon). Rudy 2026-12-07: "try removing the black circle round the active icon".
	if (socket.z > 0.0 && bowl_style > 0) {
		float r = socket.z - 5.0;
		float ld = sock_d(p, r);
		vec3 ring_c = mix(cyan, mix(cyan, warm, 0.55), gold);
		// a soft pool of light behind the icon, brightest in the middle, gone before the bump's edge
		float pool = exp(-max(sdist, 0.0) / (r * 0.55)) * 0.42;
		outc = over(outc, mix(ring_c, vec3(0.85, 0.97, 1.0), 0.35), pool * in_b);
		if (bowl_style == 1) {
			float ring = 1.0 - smoothstep(0.0, 1.3, abs(ld - 4.6));
			vec2 sn = normalize(p - socket.xy + 0.0001);
			float ring_lit = 0.35 + 0.65 * clamp(-sn.y * 0.8 + 0.4, 0.0, 1.0);
			outc = over(outc, mix(vec3(0.75, 0.95, 1.0), ring_c, 0.6), ring * ring_lit * 0.85 * in_b);
		}
	}

	// ---- the socket's bowl: a glass lens set in a lit ring
	if (socket.z > 0.0 && bowl_style == 0) {
		float r = socket.z - 5.0;                 // the lens fills the bowl inside the ring
		float ld = sock_d(p, r);                  // < 0 inside the lens
		vec2 u = (p - socket.xy) / sock_k / r;    // -1..1 across the lens
		// a dark groove round the lens, then the ring itself (lit from the top, warm on Battle)
		float groove = 1.0 - smoothstep(-0.5, 0.8, abs(ld - 2.3) - 1.6);
		outc = over(outc, vec3(0.01, 0.02, 0.05), groove * 0.85 * in_b);
		float ring = 1.0 - smoothstep(0.0, 1.3, abs(ld - 4.6));
		vec2 sn = normalize(p - socket.xy + 0.0001);
		float ring_lit = 0.35 + 0.65 * clamp(-sn.y * 0.8 + 0.4, 0.0, 1.0);
		vec3 ring_c = mix(cyan, mix(cyan, warm, 0.55), gold);
		outc = over(outc, mix(vec3(0.75, 0.95, 1.0), ring_c, 0.6), ring * ring_lit * 0.85 * in_b);
		// a soft halo just outside the ring
		float halo = exp(-max(ld - 5.0, 0.0) / 7.0) * step(5.0, ld) * 0.35;
		outc = over(outc, ring_c, halo * in_b);
		// the lens: deep blue, lit from the top, a bright cyan edge, a shine at the top left
		float in_o = 1.0 - smoothstep(-0.8, 0.6, ld);
		if (in_o > 0.0) {
			float q = clamp(length(u), 0.0, 1.0);
			vec3 sc = mix(vec3(0.16, 0.42, 0.78), vec3(0.03, 0.10, 0.26), clamp(u.y * 0.5 + 0.55, 0.0, 1.0));
			sc = mix(sc, vec3(0.04, 0.14, 0.34), smoothstep(0.0, 0.6, length(u - vec2(0.0, 0.15))) * 0.4);
			sc += cyan * 0.13 * (1.0 - smoothstep(0.0, 0.85, length(u - vec2(0.0, 0.1))));   // a soft light behind the icon (dark icons read on it)
			float fres = pow(q, 6.0);
			sc = mix(sc, mix(vec3(0.45, 0.93, 1.0), vec3(1.0, 0.86, 0.55), gold * 0.35), fres * 0.95);
			float shine = exp(-length((u - vec2(-0.38, -0.55)) * vec2(1.0, 1.9)) / 0.16);
			sc += vec3(0.8, 0.95, 1.0) * shine * 0.45;
			float lring = (1.0 - smoothstep(0.0, 1.0, abs(ld + 2.5))) * (0.3 + 0.5 * clamp(-u.y, 0.0, 1.0));
			sc = mix(sc, vec3(0.9, 1.0, 1.0), lring * 0.5);
			outc = over(outc, sc, in_o);
		}
	}

	// ---- Battle open: a slow ring of light breathes out of the socket every few seconds
	if (socket.z > 0.0 && pulse > 0.0) {
		float ph = fract(TIME / 2.8);
		float rr = socket.z + 1.0 + ph * 13.0;
		float br = (1.0 - smoothstep(0.0, 1.6, abs(sdist - rr))) * (1.0 - ph) * (1.0 - ph) * 0.5;
		br *= smoothstep(0.0, 0.1, ph) * outside * pulse;
		outc = over(outc, mix(vec3(0.6, 0.92, 1.0), warm, gold * 0.4), br);
	}
	COLOR = outc;
	}
}
