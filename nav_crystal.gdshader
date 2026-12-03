shader_type canvas_item;
// THE FLOATING CRYSTAL bottom bar (nav_dock.gd, NAV_STYLE "floating"; Rudy 2026-12-02: "something really nice,
// that looks cool and stands out"). One quad, drawn by the dock; it never reads the screen (no blur), so it
// costs the same on a phone as on the PC.
//   the body    a floating rounded bar of deep blue glass: a top-to-bottom gradient, faint diagonal facets,
//               a bright line just inside its top edge, a lit rim (bright on top, dim below), a soft cyan glow
//               round it and a dark shadow under it so it floats over the page
//   the socket  the Battle tab sits in a raised round socket in the middle (the bar swells up round it), with a
//               lit ring and a slow ring of light that breathes out of it
//   the orb     a glowing lens behind the open tab's icon: a deep blue sphere with a bright cyan edge and a
//               shine, a halo round it, and a pool of its light on the bar under it. It slides to the tapped tab
//               (nav_dock.gd), stretching as it goes and leaving a short trail of light behind

uniform vec4 pill = vec4(0.0);          // the bar: x, y, w, h in the dock's own pixels
uniform vec3 socket = vec3(0.0);        // the Battle socket: centre x, y, radius (radius 0 = none)
uniform vec4 orb = vec4(0.0);           // the orb: centre x, y, radius, alpha
uniform vec2 orb_k = vec2(1.0);         // its stretch (x, y) while sliding
uniform float trail_x = 0.0;            // where the trail ends (lags behind the orb, meets it at rest)
uniform float socket_on = 0.0;          // 1 = Battle is the open tab (the socket's ring glows fully)
uniform float pulse = 1.0;              // 0 = no breathing ring (Battery saver)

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

// the body's outline: the rounded bar, swollen up round the Battle socket
float body_d(vec2 p) {
	float d = sd_round_box(p, pill, min(pill.w * 0.5, 30.0));
	if (socket.z > 0.0) {
		d = smin(d, length(p - socket.xy) - socket.z, 12.0);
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
	float d = body_d(p);
	// the outline's normal (which way the edge faces): lights the rim from above
	vec2 n = normalize(vec2(body_d(p + vec2(1.0, 0.0)) - body_d(p - vec2(1.0, 0.0)),
		body_d(p + vec2(0.0, 1.0)) - body_d(p - vec2(0.0, 1.0))) + 0.00001);
	float up = clamp(-n.y, 0.0, 1.0);
	// light from the orb (falls on the body, its rim and the glow round it)
	vec2 od = (p - orb.xy) / vec2(orb_k.x, orb_k.y);
	float orb_dist = length(od);
	float orb_light = orb.w * exp(-orb_dist / 46.0);
	float outside = step(0.0, d);

	// ---- outside the body: a shadow under it and a soft cyan glow round it
	float sh = exp(-max(sd_round_box(p - vec2(0.0, 6.0), pill, min(pill.w * 0.5, 30.0)), 0.0) / 8.0) * 0.6;
	float glow = exp(-max(d, 0.0) / 9.0) * (0.10 + 0.45 * orb_light + 0.32 * up);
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
		// the socket: a darker bowl round Battle, with a lit ring
		if (socket.z > 0.0) {
			float sd = length(p - socket.xy) - (socket.z - 5.0);
			float bowl = 1.0 - smoothstep(-1.0, 1.0, sd);
			float low = clamp((p.y - socket.y) / socket.z * 0.5 + 0.5, 0.0, 1.0);
			col = mix(col, mix(vec3(0.015, 0.03, 0.075), vec3(0.06, 0.12, 0.24), low * low), bowl * 0.9);
			float ring = 1.0 - smoothstep(0.0, 1.3, abs(sd + 0.5));
			vec2 sn = normalize(p - socket.xy + 0.0001);
			float ring_lit = 0.35 + 0.65 * clamp(-sn.y * 0.8 + 0.4, 0.0, 1.0);
			col = mix(col, mix(vec3(0.55, 0.85, 1.0), cyan, socket_on), ring * ring_lit * (0.5 + 0.4 * socket_on));
		}
		// the orb's pool of light on the glass
		col += cyan * orb_light * 0.2;
		// the inner top highlight: a bright line just inside the top edge, brightest in the middle
		float edge_mid = 1.0 - smoothstep(0.0, pill.z * 0.5, abs(p.x - (pill.x + pill.z * 0.5)));
		float top_line = (1.0 - smoothstep(0.0, 1.1, abs(d + 2.2))) * up * up;
		col = mix(col, vec3(0.85, 0.97, 1.0), top_line * (0.25 + 0.4 * edge_mid + 0.5 * orb_light));
		// a soft sheen under the top edge
		col += vec3(0.4, 0.7, 1.0) * up * exp(d / 7.0) * 0.07;
		// the rim: 1 px, light on top, dim at the bottom, warmed by the orb
		float rim = 1.0 - smoothstep(0.0, 1.0, abs(d + 0.6));
		col = mix(col, mix(vec3(0.3, 0.5, 0.8), vec3(0.75, 0.95, 1.0), up), rim * (0.25 + 0.5 * up + 0.6 * orb_light));
		outc = over(outc, col, in_b * 0.97);
	}

	// ---- the Battle socket's breathing ring (it goes out slowly and fades, every few seconds)
	if (socket.z > 0.0 && pulse > 0.0) {
		float ph = fract(TIME / 2.8);
		float rr = socket.z + 1.0 + ph * 13.0;
		float ring = (1.0 - smoothstep(0.0, 1.6, abs(length(p - socket.xy) - rr))) * (1.0 - ph) * (1.0 - ph) * 0.5;
		ring *= smoothstep(0.0, 0.1, ph) * outside;
		outc = over(outc, vec3(0.6, 0.92, 1.0), ring);
	}

	// ---- the trail: a streak of light from the orb back to where it came from
	if (orb.w > 0.0 && abs(trail_x - orb.x) > 1.0) {
		float x0 = min(trail_x, orb.x);
		float x1 = max(trail_x, orb.x);
		float t = clamp((p.x - trail_x) / (orb.x - trail_x), 0.0, 1.0);   // 0 at the trail's end, 1 at the orb
		float cx = clamp(p.x, x0, x1);
		float w = mix(3.0, orb.z * 0.75, t);
		float dd = length(vec2(p.x - cx, p.y - orb.y));
		float tr = exp(-max(dd - w * 0.3, 0.0) / max(w * 0.6, 1.0)) * sqrt(t) * 0.8 * orb.w;
		float core = (1.0 - smoothstep(0.0, 1.5, abs(p.y - orb.y))) * step(x0, p.x) * step(p.x, x1) * t * 0.9 * orb.w;
		outc = over(outc, mix(cyan, vec3(0.9, 1.0, 1.0), core), min(max(tr, core), 1.0));
	}

	// ---- the orb behind the open icon
	if (orb.w > 0.0) {
		float r = orb.z;
		float q = orb_dist / r;   // 1 at the orb's edge
		// the halo round it
		float halo = exp(-max(orb_dist - r, 0.0) / 8.0) * 0.7 * step(1.0, q);
		outc = over(outc, cyan, halo * orb.w);
		// the sphere: deep blue, lit from the top, a bright cyan edge, a shine at the top left
		float in_o = (1.0 - smoothstep(r - 0.8, r + 0.6, orb_dist)) * orb.w;
		if (in_o > 0.0) {
			vec2 u = od / r;
			vec3 sc = mix(vec3(0.16, 0.42, 0.78), vec3(0.03, 0.10, 0.26), clamp(u.y * 0.5 + 0.55, 0.0, 1.0));
			sc = mix(sc, vec3(0.04, 0.14, 0.34), smoothstep(0.0, 0.6, length(u - vec2(0.0, 0.15))) * 0.4);
			float fres = pow(clamp(q, 0.0, 1.0), 6.0);
			sc = mix(sc, vec3(0.45, 0.93, 1.0), fres * 0.95);
			float shine = exp(-length((u - vec2(-0.38, -0.55)) * vec2(1.0, 1.9)) / 0.16);
			sc += vec3(0.8, 0.95, 1.0) * shine * 0.45;
			// a thin light ring just inside the edge, brighter on top
			float ring = (1.0 - smoothstep(0.0, 1.0, abs(orb_dist - (r - 2.5)))) * (0.3 + 0.5 * clamp(-u.y, 0.0, 1.0));
			sc = mix(sc, vec3(0.9, 1.0, 1.0), ring * 0.5);
			outc = over(outc, sc, in_o);
		}
	}
	COLOR = outc;
}
