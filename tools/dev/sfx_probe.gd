extends SceneTree
# SOUND PROBE: nobody building this game can hear, so this measures instead. It builds every
# sound in Sfx.DEFS and reads the music files, and prints a table (markdown) of what a meter
# would show:
#   len     length in ms
#   peak    the loudest single sample, in dB under full scale (0 = the ceiling; above -1 is risky)
#   loud    the loudest 50 ms of it (RMS, dB): the closest thing here to "how loud it sounds"
#   phone   the same after the lows under about 300 Hz are taken away: what a phone speaker gives (Sfx sets levels by this)
#   rms     the whole sound s RMS (dB)
#   centre  rough pitch centre in Hz from zero crossings (low = thump, high = tick / hiss)
#   clip    samples stuck at the ceiling (must be 0)
#   first / last  the first and last sample as a share of full scale (not ~0 = a click)
#   dc      the average sample (not ~0 = an offset: a thump at the start and end)
# Music also gets: the seam (the jump from the last sample back to the first, against the
# biggest ordinary step in the file) and the loudness of every second (lowest / highest).
# Run: godot --headless --path . --script res://tools/dev/sfx_probe.gd
#   PROBE_ONLY=name,name   only these sounds        PROBE_MUSIC=0   skip the music

const WIN := 0.05

func _db(v: float) -> float:
	return -99.0 if v <= 0.00001 else 20.0 * log(v) / log(10.0)

func _samples(st: AudioStreamWAV) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if st == null or st.format != AudioStreamWAV.FORMAT_16_BITS:
		return out
	var d: PackedByteArray = st.data
	var step: int = 4 if st.stereo else 2
	var n: int = d.size() / step
	out.resize(n)
	for i in n:
		out[i] = float(d.decode_s16(i * step)) / 32768.0
	return out

func _measure(s: PackedFloat32Array, rate: int) -> Dictionary:
	var n: int = s.size()
	var r := {"len": 0.0, "peak": -99.0, "loud": -99.0, "rms": -99.0, "centre": 0.0, "clip": 0, "first": 0.0, "last": 0.0, "dc": 0.0}
	if n < 2:
		return r
	var peak := 0.0
	var sum := 0.0
	var sq := 0.0
	var zc := 0
	var clip := 0
	for i in n:
		var v: float = s[i]
		peak = maxf(peak, absf(v))
		sum += v
		sq += v * v
		if absf(v) >= 0.9998:
			clip += 1
		if i > 0 and ((v >= 0.0) != (s[i - 1] >= 0.0)):
			zc += 1
	var w: int = mini(int(WIN * rate), n)
	var acc := 0.0
	var best := 0.0
	for i in n:
		acc += s[i] * s[i]
		if i >= w:
			acc -= s[i - w] * s[i - w]
		if i >= w - 1:
			best = maxf(best, acc / float(w))
	r.len = 1000.0 * float(n) / float(rate)
	r.peak = _db(peak)
	r.loud = _db(sqrt(maxf(best, 0.0)))
	r["phone"] = _db(Sfx.phone_loudness(s, rate))
	r.rms = _db(sqrt(sq / float(n)))
	r.centre = float(zc) * float(rate) / (2.0 * float(n))
	r.clip = clip
	r.first = s[0]
	r.last = s[n - 1]
	r.dc = sum / float(n)
	return r

func _row(name: String, role: String, m: Dictionary) -> String:
	var flags: Array = []
	if int(m.clip) > 0:
		flags.append("CLIPS")
	if role != "music" and (absf(float(m.first)) > 0.02 or absf(float(m.last)) > 0.02):
		flags.append("CLICK")
	if absf(float(m.dc)) > 0.005:
		flags.append("DC")
	if float(m.peak) > -1.0:
		flags.append("HOT")
	return "| %s | %s | %d | %.1f | %.1f | %.1f | %.1f | %d | %d | %.3f / %.3f | %.4f | %s |" % [name, role, int(m.len), float(m.peak), float(m.loud), float(m.phone),
		float(m.rms), int(m.centre), int(m.clip), float(m.first), float(m.last), float(m.dc), " ".join(flags) if not flags.is_empty() else "ok"]

func _music(path: String) -> void:
	var st: AudioStreamWAV = AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(path))
	if st == null:
		print("| %s | missing |" % path)
		return
	var s := _samples(st)
	var rate: int = st.mix_rate
	var m := _measure(s, rate)
	print(_row(path.get_file(), "music", m))
	var n: int = s.size()
	var step_max := 0.0
	var step_sum := 0.0
	for i in range(1, n):
		var dlt: float = absf(s[i] - s[i - 1])
		step_max = maxf(step_max, dlt)
		step_sum += dlt
	var seam: float = absf(s[0] - s[n - 1])
	var lo := 0.0
	var hi := -99.0
	var secs: int = n / rate
	var line := ""
	for k in secs:
		var sq := 0.0
		for i in rate:
			var v: float = s[k * rate + i]
			sq += v * v
		var d: float = _db(sqrt(sq / float(rate)))
		lo = minf(lo, d)
		hi = maxf(hi, d)
		line += "%d " % roundi(d)
	print("  seam jump %.4f (average step %.4f, biggest step %.4f)   every second: quietest %.1f dB, loudest %.1f dB" % [seam, step_sum / float(n), step_max, lo, hi])
	print("  per second (dB): " + line)

func _initialize() -> void:
	var only: PackedStringArray = OS.get_environment("PROBE_ONLY").split(",", false)
	print("| sound | role | len ms | peak dB | loud dB | phone dB | rms dB | centre Hz | clip | first / last | dc | notes |")
	print("|---|---|---|---|---|---|---|---|---|---|---|---|")
	var names: Array = Sfx.DEFS.keys()
	for nm in names:
		if not only.is_empty() and not only.has(String(nm)):
			continue
		var st: AudioStreamWAV = Sfx.build(String(nm))
		var m := _measure(_samples(st), st.mix_rate)
		print(_row(String(nm), String(Sfx.DEFS[nm].get("role", "-")), m))
	if OS.get_environment("PROBE_MUSIC") != "0":
		print("")
		print("| music | role | len ms | peak dB | loud dB | phone dB | rms dB | centre Hz | clip | first / last | dc | notes |")
		print("|---|---|---|---|---|---|---|---|---|---|---|---|")
		for p in ["res://music/menu.wav", "res://music/battle.wav", "res://music/win.wav", "res://music/lose.wav"]:
			if FileAccess.file_exists(p):
				_music(p)
	quit(0)
