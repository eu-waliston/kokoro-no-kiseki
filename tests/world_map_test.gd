extends SceneTree

const MainScript = preload("res://scripts/main.gd")
const QuestScript = preload("res://scripts/systems/quest_system.gd")
const ChapterScript = preload("res://scripts/systems/chapter_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var game = MainScript.new()
    game.quests = QuestScript.new()
    game.chapter_system = ChapterScript.new()
    game.map_id = "village"

    assert(game._world_map_current_index() == 0, "A campanha inicial deve selecionar Sakura.")
    assert(game._world_region_unlocked(MainScript.WORLD_DESTINATIONS[0]), "Sakura deve estar sempre acessível.")

    for index in range(1, MainScript.WORLD_DESTINATIONS.size()):
        assert(not game._world_region_unlocked(MainScript.WORLD_DESTINATIONS[index]), "Reinos futuros devem começar selados.")

    for quest_id in ["chapter_02_tides", "chapter_03_midori", "chapter_04_shiro", "chapter_05_kuro"]:
        game.quests.unlock(quest_id)
        assert(game._world_region_unlocked(_destination_for_quest(game, quest_id)), "A missão deve revelar a região: " + quest_id)

    game.map_id = "undersea_shrine"
    assert(game._world_map_current_index() == 1, "Áreas submersas devem pertencer à região de Mizuhama.")
    game.map_id = "midori_roots"
    assert(game._world_map_current_index() == 2, "O santuário das raízes deve pertencer a Midori.")
    game.map_id = "shiro_observatory"
    assert(game._world_map_current_index() == 3, "O observatório deve pertencer a Shiro.")
    game.map_id = "kuro_abyss"
    assert(game._world_map_current_index() == 4, "O abismo deve pertencer a Kuro.")

    game.free()
    print("KOKORO_WORLD_MAP_TEST_OK")
    quit(0)

func _destination_for_quest(game, quest_id: String) -> Dictionary:
    for destination in MainScript.WORLD_DESTINATIONS:
        if str(destination.get("chapter", "")) == quest_id:
            return destination
    return {}
