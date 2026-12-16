extends SceneTree

const AudioScript = preload("res://scripts/systems/audio_system.gd")
const CombatScript = preload("res://scripts/systems/combat_system.gd")
const Database = preload("res://scripts/data/game_database.gd")

func _initialize() -> void:
    _run_tests()

func _run_tests() -> void:
    var audio = AudioScript.new()
    for theme in AudioScript.THEMES:
        assert(audio.set_theme(theme), "Trilha não reconhecida: " + theme)
    assert(not audio.set_theme("missing_track"), "Trilha inexistente não deve ser aceita.")
    audio.set_music_volume(2.0)
    assert(is_equal_approx(audio.music_volume, 1.0), "Volume deve respeitar o limite superior.")
    audio.set_music_volume(-1.0)
    assert(is_equal_approx(audio.music_volume, 0.0), "Volume deve respeitar o limite inferior.")
    audio.play_sfx("heal")
    assert(audio._sfx_remaining > 0.0, "Efeito de cura deve iniciar.")
    audio.play_sfx("not_a_sound")
    assert(audio._sfx_remaining > 0.0, "Efeito inválido não deve interromper o efeito ativo.")

    var combat = CombatScript.new()
    var caster := {"matk":80, "atk":80}
    var soft_magic_target := {"def":0, "mdef":0, "weaknesses":[], "resistances":[]}
    var resistant_magic_target := {"def":0, "mdef":120, "weaknesses":[], "resistances":[]}
    var soft_magic_damage := combat._magic_damage(caster, soft_magic_target, 1.0, "spirit")
    var resistant_magic_damage := combat._magic_damage(caster, resistant_magic_target, 1.0, "spirit")
    assert(resistant_magic_damage < soft_magic_damage, "MDEF deve reduzir dano mágico.")

    var soft_physical_target := {"def":0}
    var resistant_physical_target := {"def":100}
    var soft_physical_damage := combat._physical_damage(caster, soft_physical_target, 1.0)
    var resistant_physical_damage := combat._physical_damage(caster, resistant_physical_target, 1.0)
    assert(resistant_physical_damage < soft_physical_damage, "DEF deve reduzir dano físico.")

    assert(is_equal_approx(CombatScript.BOSS_ENRAGE_CHANCE, 0.25), "Chance de enfurecimento deve permanecer controlada.")
    assert(is_equal_approx(CombatScript.BOSS_ENRAGE_MULTIPLIER, 1.35), "Multiplicador de chefe deve permanecer controlado.")

    for enemy_id in ["guardian", "ryujin", "midori_guardian", "shiro_guardian", "kage_no_kami"]:
        var boss: Dictionary = Database.enemy_data(enemy_id)
        assert(not boss.is_empty() and bool(boss.get("boss", false)), "Chefe ausente no banco: " + enemy_id)
        assert(int(boss.get("max_hp", 0)) > 0 and int(boss.get("atk", 0)) > 0, "Atributos inválidos: " + enemy_id)

    print("KOKORO_FINAL_POLISH_TEST_OK")
    quit(0)
