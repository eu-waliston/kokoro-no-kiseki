extends Node
class_name KokoroAudioSystem
## Trilha procedural original e efeitos sonoros leves, sem dependência de arquivos externos.

const SAMPLE_RATE := 22050
const THEMES := ["title", "village", "forest", "shrine", "mizuhama", "aomi", "undersea", "midori", "shiro", "kuro", "battle", "boss", "ending"]
const PATTERNS := {
    "title": [0, 3, 7, 10, 7, 3, 0, 5, 12, 10, 7, 5, 3, 5, 7, 10],
    "village": [0, 4, 7, 9, 7, 4, 2, 4, 0, 4, 7, 11, 9, 7, 4, 2],
    "forest": [0, 3, 7, 10, 12, 10, 7, 3, 5, 7, 10, 14, 12, 10, 7, 5],
    "shrine": [0, 5, 7, 12, 10, 7, 5, 3, 0, 5, 10, 12, 14, 12, 10, 7],
    "mizuhama": [0, 2, 5, 9, 7, 5, 2, 0, 3, 5, 9, 12, 9, 7, 5, 2],
    "aomi": [0, 3, 5, 8, 10, 8, 5, 3, 0, 3, 7, 10, 12, 10, 7, 5],
    "undersea": [0, 3, 7, 8, 10, 8, 7, 3, 0, 5, 8, 12, 10, 8, 5, 3],
    "midori": [0, 4, 7, 11, 9, 7, 4, 2, 0, 4, 9, 11, 12, 11, 9, 7],
    "shiro": [0, 5, 9, 12, 14, 12, 9, 5, 2, 5, 9, 14, 12, 9, 7, 5],
    "kuro": [0, 1, 5, 7, 8, 7, 5, 1, 0, 3, 5, 8, 7, 5, 3, 1],
    "battle": [0, 7, 10, 12, 7, 10, 14, 12, 5, 12, 15, 17, 12, 10, 7, 5],
    "boss": [0, 3, 6, 10, 12, 10, 6, 3, 1, 6, 10, 13, 12, 10, 6, 1],
    "ending": [0, 4, 7, 12, 11, 7, 4, 2, 0, 5, 9, 12, 14, 12, 9, 7]
}

var theme_id := "title"
var music_enabled := true
var music_volume := 0.72
var _music_time := 0.0
var _playback: AudioStreamGeneratorPlayback
var _player: AudioStreamPlayer
var _sfx_phase := 0.0
var _sfx_remaining := 0.0
var _sfx_frequency := 440.0
var _sfx_volume := 0.0

func _ready() -> void:
    var generator := AudioStreamGenerator.new()
    generator.mix_rate = SAMPLE_RATE
    generator.buffer_length = 0.5
    _player = AudioStreamPlayer.new()
    _player.stream = generator
    _player.volume_db = -1.5
    add_child(_player)
    _player.play()
    _playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(_delta: float) -> void:
    if _playback == null:
        return
    var frames := _playback.get_frames_available()
    for _i in range(frames):
        _playback.push_frame(Vector2(_render_sample(), _last_sample))

var _last_sample := 0.0

func _render_sample() -> float:
    var pattern: Array = PATTERNS.get(theme_id, PATTERNS.title)
    var beat_duration := 60.0 / 82.0
    var step := int(floor(_music_time / beat_duration)) % pattern.size()
    var note := int(pattern[step])
    var frequency := 164.81 * pow(2.0, float(note) / 12.0)
    var local_beat := fposmod(_music_time, beat_duration) / beat_duration
    var fade := minf(1.0, local_beat * 8.0) * minf(1.0, (1.0 - local_beat) * 8.0)
    var melody := sin(TAU * frequency * _music_time) * 0.48
    var overtone := sin(TAU * frequency * 2.0 * _music_time) * 0.12
    var bass := sin(TAU * frequency * 0.5 * _music_time) * 0.22
    var sample := (melody + overtone + bass) * fade * 0.11 * music_volume if music_enabled else 0.0
    if _sfx_remaining > 0.0:
        var envelope := _sfx_remaining / 0.16
        sample += sin(_sfx_phase) * envelope * _sfx_volume
        _sfx_phase += TAU * _sfx_frequency / float(SAMPLE_RATE)
        _sfx_remaining = maxf(0.0, _sfx_remaining - 1.0 / float(SAMPLE_RATE))
    _music_time += 1.0 / float(SAMPLE_RATE)
    if _music_time >= beat_duration * float(pattern.size()):
        _music_time = 0.0
    _last_sample = clampf(sample, -0.8, 0.8)
    return _last_sample

func set_theme(value: String) -> bool:
    if not THEMES.has(value):
        return false
    if theme_id != value:
        theme_id = value
        _music_time = 0.0
    return true

func play_sfx(kind: String) -> void:
    var frequencies := {
        "ui": 620.0, "confirm": 820.0, "hit": 155.0,
        "magic": 510.0, "heal": 740.0, "boss": 92.0,
        "victory": 980.0, "transition": 390.0, "error": 125.0
    }
    if not frequencies.has(kind):
        return
    _sfx_frequency = float(frequencies[kind])
    _sfx_phase = 0.0
    _sfx_remaining = 0.16
    _sfx_volume = 0.15 if kind in ["hit", "boss", "error"] else 0.10

func set_music_enabled(enabled: bool) -> void:
    music_enabled = enabled

func set_music_volume(value: float) -> void:
    music_volume = clampf(value, 0.0, 1.0)
