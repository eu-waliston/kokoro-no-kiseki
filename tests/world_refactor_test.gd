extends SceneTree

const WorldMaps = preload("res://scripts/systems/world_map_system.gd")
const WorldEvents = preload("res://scripts/systems/world_event_system.gd")
const Chapters = preload("res://scripts/systems/chapter_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    _test_map_catalog()
    _test_world_events()
    _test_chapter_progression()
    print("KOKORO_WORLD_REFACTOR_OK")
    quit(0)

func _test_map_catalog() -> void:
    var maps = WorldMaps.new()
    var loaded: Dictionary = maps.load_catalog()
    assert(loaded.ok, "Catálogo de mapas deve carregar.")
    assert(loaded.count == 3, "A vertical slice deve registrar três mapas.")
    assert(maps.get_background_path("forest") == "res://assets/backgrounds/forest.png", "Floresta deve resolver seu fundo.")
    assert(maps.get_obstacles("village").size() > 0, "Colisões devem vir da definição externa.")
    assert(maps.get_npcs("village").size() == 3, "NPCs da vila devem ser carregados.")
    assert(maps.get_npcs("shrine", {"raiden_not_recruited": false}).is_empty(), "Raiden não deve reaparecer após recrutamento.")

    var blocked: Dictionary = maps.find_portal("forest", Vector2(620, 170), {"crystal_found": false})
    assert(blocked.get("blocked", false), "A passagem do santuário deve respeitar a flag do cristal.")
    var open: Dictionary = maps.find_portal("forest", Vector2(620, 170), {"crystal_found": true})
    assert(not open.get("blocked", true), "A passagem deve abrir após obter o cristal.")
    assert(open.get("target", "") == "shrine", "Portal deve apontar ao santuário.")
    assert(open.get("spawn", Vector2.ZERO) == Vector2(75, 180), "Portal deve definir ponto de entrada.")

func _test_world_events() -> void:
    var events = WorldEvents.new()
    var context := {"map_id":"forest", "crystal_found":false, "quest_stage":1}
    assert(events.can_trigger("forest_crystal", context), "Evento do cristal deve ser elegível.")
    events.mark_triggered("forest_crystal")
    assert(not events.can_trigger("forest_crystal", context), "Evento único não deve repetir.")
    var serialized: Dictionary = events.serialize()
    var restored = WorldEvents.new()
    restored.deserialize(serialized)
    assert(not restored.can_trigger("forest_crystal", context), "Eventos executados devem persistir.")

func _test_chapter_progression() -> void:
    var chapters = Chapters.new()
    assert(chapters.get_title().begins_with("Prólogo"), "Campanha nova começa no prólogo.")
    assert(chapters.advance_to("chapter_01"), "Capítulo I deve existir.")
    assert(chapters.completed.has("prologue"), "Avançar deve concluir o capítulo anterior.")
    var restored = Chapters.new()
    restored.deserialize(chapters.serialize())
    assert(restored.current_id == "chapter_01", "Capítulo atual deve persistir.")
    assert(restored.completed.has("prologue"), "Histórico de capítulos deve persistir.")
    assert(not restored.advance_to("chapter_inexistente"), "Capítulos desconhecidos devem ser rejeitados.")
