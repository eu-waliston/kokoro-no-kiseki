extends SceneTree

const Database = preload("res://scripts/data/game_database.gd")
const WorldMaps = preload("res://scripts/systems/world_map_system.gd")
const Chapters = preload("res://scripts/systems/chapter_system.gd")
const Quests = preload("res://scripts/systems/quest_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var maps = WorldMaps.new()
    var result: Dictionary = maps.load_catalog()
    assert(result.ok, "O catálogo de mapas deve carregar sem erros.")
    for map_id in ["midori_grove", "midori_roots", "shiro_peak", "shiro_observatory", "kuro_wastes", "kuro_abyss"]:
        assert(maps.has_map(map_id), "Mapa ausente: " + map_id)

    var midori_gate: Dictionary = maps.find_portal("midori_grove", Vector2(620, 180), {"chapter3_ready":false})
    assert(bool(midori_gate.get("blocked", false)), "A dungeon de Midori deve exigir as três sementes.")
    midori_gate = maps.find_portal("midori_grove", Vector2(620, 180), {"chapter3_ready":true})
    assert(not bool(midori_gate.get("blocked", true)), "A dungeon de Midori deve abrir após coletar as sementes.")
    var shiro_gate: Dictionary = maps.find_portal("shiro_peak", Vector2(620, 180), {"chapter4_ready":false})
    assert(bool(shiro_gate.get("blocked", false)), "O observatório deve exigir os três sinos.")
    var kuro_gate: Dictionary = maps.find_portal("kuro_wastes", Vector2(620, 180), {"chapter5_ready":false})
    assert(bool(kuro_gate.get("blocked", false)), "O abismo deve exigir as três memórias.")

    var chapters = Chapters.new()
    for chapter_id in ["chapter_03", "chapter_04", "chapter_05"]:
        assert(chapters.advance_to(chapter_id), "Capítulo ausente: " + chapter_id)
    assert(chapters.current_id == "chapter_05", "A progressão deve alcançar o Capítulo V.")

    var quests = Quests.new()
    for quest_id in ["chapter_03_midori", "chapter_04_shiro", "chapter_05_kuro"]:
        quests.unlock(quest_id)
        quests.start(quest_id)
        assert(quests.quests[quest_id].status == "active", "Missão não iniciou: " + quest_id)

    for character_id in ["sora", "ren", "mio"]:
        var character: Dictionary = Database.character_data(character_id)
        assert(not character.is_empty(), "Personagem ausente: " + character_id)
        assert(not character.skills.is_empty(), "Personagem sem habilidades: " + character_id)

    for enemy_id in ["midori_guardian", "shiro_guardian", "kage_no_kami"]:
        var enemy: Dictionary = Database.enemy_data(enemy_id)
        assert(not enemy.is_empty() and bool(enemy.boss), "Chefe ausente: " + enemy_id)

    for skill_id in ["thorn_strike", "starfall", "void_lantern"]:
        assert(not Database.skill_data(skill_id).is_empty(), "Habilidade ausente: " + skill_id)

    for item_id in ["midori_seed", "shiro_bell", "kuro_memory"]:
        assert(not Database.item_data(item_id).is_empty(), "Relíquia ausente: " + item_id)

    print("KOKORO_CHAPTERS_III_V_TEST_OK")
    quit(0)
