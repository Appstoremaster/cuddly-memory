extends RefCounted
## Motorsound-Platzhalter für den Ford F150 (Agent 3).
## Kein externes Audio-Asset: Der Stream wird zur Laufzeit als 16-Bit-PCM synthetisiert
## (tiefes Motorbrummen mit Pitch-Anstieg, kurze Ein-/Ausblendung).

const ABTASTRATE: int = 22050


## Erzeugt einen Motor-Platzhalter (AudioStreamWAV, Mono, 16 Bit).
static func erzeuge_stream(
	dauer_sekunden: float = 2.0,
	basis_hz: float = 56.0,
	end_hz: float = 108.0,
	lautstaerke: float = 0.45
) -> AudioStreamWAV:
	var dauer: float = clampf(dauer_sekunden, 0.15, 10.0)
	var anzahl: int = int(round(dauer * float(ABTASTRATE)))
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(anzahl * 2)
	var phase: float = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 150
	var attack: float = 0.12
	var release: float = 0.25
	var schritt: float = TAU / float(ABTASTRATE)
	for i: int in anzahl:
		var t: float = float(i) / float(maxi(1, anzahl))
		var weich: float = t * t * (3.0 - 2.0 * t)
		var hz: float = lerpf(basis_hz, end_hz, weich)
		phase += hz * schritt
		# Motor: Grundton + kräftige Obertöne + etwas Rauschen.
		var wert: float = (
			0.55 * sin(phase)
			+ 0.28 * sin(phase * 2.0 + 0.4)
			+ 0.16 * sin(phase * 3.0 + 1.1)
			+ 0.08 * sin(phase * 0.5)
			+ rng.randf_range(-0.05, 0.05)
		)
		var zeit: float = float(i) / float(ABTASTRATE)
		var huelle: float = 1.0
		if zeit < attack:
			huelle = zeit / attack
		elif zeit > dauer - release:
			huelle = maxf(0.0, (dauer - zeit) / release)
		var probe: float = clampf(wert * lautstaerke * huelle, -0.98, 0.98)
		bytes.encode_s16(i * 2, int(round(probe * 32767.0)))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = ABTASTRATE
	stream.stereo = false
	stream.data = bytes
	return stream
