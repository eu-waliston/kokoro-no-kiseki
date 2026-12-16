extends SceneTree

const WorldMapScript = preload("res://scripts/systems/world_map_system.gd")
const ChapterScript = preload("res://scripts/systems/chapter_system.gd")
const QuestScript = preload("res://scripts/systems/quest_system.gd")
const Database = preload("res://scripts/data/game_database.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var maps = WorldMapScript.new()
    var loaded: Dictionary = maps.load_catalog()
    assert(loaded.ok, "Catálogo de mapas não carregou.")
    for map_id in ["village", "forest", "shrine", "mizuhama", "aomi_caves", "undersea_shrine"]:
        assert(maps.has_map(map_id), "Mapa ausente: %s" % map_id)

    var chapter = ChapterScript.new()
    assert(chapter.advance_to("chapter_02"), "Não foi possível avançar para o Capítulo II.")
    assert(chapter.get_title().contains("Capítulo II"), "Título do capítulo incorreto.")

    var nami: Dictionary = Database.character_data("nami")
    assert(not nami.is_empty(), "Nami não foi registrada.")
    assert(nami.skills.has("storm_call"), "Habilidade de Nami ausente.")

    var ryujin: Dictionary = Database.enemy_data("ryujin")
    assert(not ryujin.is_empty() and bool(ryujin.get("boss", false)), "Ryujin não está configurado como chefe.")

    var quests = QuestScript.new()
    quests.deserialize({"main_crystal":{"id":"main_crystal","status":"completed"}})
    assert(quests.quests.has("chapter_02_tides"), "Migração de missão para saves antigos falhou.")

    print("KOKORO_CHAPTER_02_TEST_OK")
    quit()
