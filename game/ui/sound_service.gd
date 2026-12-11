extends Node
## Ton (Autoload „Sfx“): kurze Klänge, im Code erzeugt (AudioStreamWAV),
## daher ohne fremde Audiodateien und ohne Lizenzfragen. Abschaltbar in den
## Einstellungen („ton“). Balance-Prüfung: Ton fehlte ganz.
##
##   Sfx.play("erfolg" | "welle_ok" | "welle_aus" | "abzeichen" | "hinweis" | "funk")

const RATE := 22050
const VOLUME_DB := -10.0

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	# Tonfolgen: [Frequenz in Hz, Dauer in s], Wellenform
	_streams["erfolg"] = _make([[523.25, 0.09], [659.25, 0.09], [783.99, 0.16]], "sinus")
	_streams["welle_ok"] = _make([[880.0, 0.06]], "sinus")
	_streams["welle_aus"] = _make([[220.0, 0.10], [164.81, 0.14]], "rechteck")
	_streams["abzeichen"] = _make([[783.99, 0.08], [1046.5, 0.08], [1318.5, 0.20]], "sinus")
	_streams["hinweis"] = _make([[659.25, 0.07], [587.33, 0.10]], "sinus")
	_streams["funk"] = _make([[1200.0, 0.05], [0.0, 0.04], [1200.0, 0.05], [0.0, 0.04], [900.0, 0.09]], "rechteck")
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = VOLUME_DB
		add_child(p)
		_players.append(p)


func enabled() -> bool:
	return bool(Game.settings.get("ton", true))


func play(name: String) -> void:
	if not enabled() or not _streams.has(name) or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[name]
	p.play()


## Erzeugt eine 16-Bit-Mono-WAV aus Tönen mit kurzer Hüllkurve (kein Knacken).
func _make(notes: Array, shape: String) -> AudioStreamWAV:
	var data := PackedByteArray()
	for note: Array in notes:
		var freq := float(note[0])
		var count := int(float(note[1]) * RATE)
		var attack := int(0.008 * RATE)
		var release := int(0.04 * RATE)
		for i in count:
			var t := float(i) / RATE
			var s := sin(TAU * freq * t)
			if shape == "rechteck":
				s = 0.45 * signf(s)
			var env := 1.0
			if i < attack:
				env = float(i) / attack
			elif i > count - release:
				env = maxf(0.0, float(count - i) / release)
			var v := int(clampf(s * env * 0.5, -1.0, 1.0) * 32767.0)
			data.append(v & 0xFF)
			data.append((v >> 8) & 0xFF)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav
