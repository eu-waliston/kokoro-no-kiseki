extends SceneTree

const Database = preload("res://scripts/data/game_database.gd")
const Inventory = preload("res://scripts/systems/inventory_system.gd")
const Combat = preload("res://scripts/systems/combat_system.gd")
const Saves = preload("res://scripts/systems/save_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    _test_save_recovery()
    _test_inventory_equipment()
    _test_combat_item_validation()
    print("KOKORO_BIG_FIX_REGRESSION_OK")
    quit(0)

func _test_save_recovery() -> void:
    var saves = Saves.new()
    assert(not saves.save_slot(0, {"value":1}).ok, "Slot zero deve ser rejeitado.")
    assert(not saves.save_slot(4, {"value":1}).ok, "Slots fora do intervalo devem ser rejeitados.")
    assert(not saves.save_slot(1, {}).ok, "Payload vazio deve ser rejeitado.")

    var first: Dictionary = saves.save_slot(1, {"marker":"backup"})
    assert(first.ok, "Primeiro salvamento deve funcionar.")
    var second: Dictionary = saves.save_slot(1, {"marker":"current"})
    assert(second.ok, "Segundo salvamento deve funcionar.")

    var path := "user://saves/slot_1.json"
    var corrupt := FileAccess.open(path, FileAccess.WRITE)
    assert(corrupt != null, "Arquivo de teste deve abrir.")
    corrupt.store_string("{ json inválido")
    corrupt.close()

    var restored: Dictionary = saves.load_slot(1)
    assert(restored.ok, "O sistema deve recuperar a cópia de segurança.")
    assert(restored.get("recovered", false), "A recuperação deve ser sinalizada.")
    assert(restored.data.get("marker", "") == "backup", "A cópia anterior deve ser preservada.")
    assert(saves.has_save(1), "has_save deve validar o conteúdo, não apenas a existência.")

    _remove_if_exists("user://saves/slot_1.json")
    _remove_if_exists("user://saves/slot_1.json.bak")
    _remove_if_exists("user://saves/slot_1.json.tmp")

func _test_inventory_equipment() -> void:
    var inventory = Inventory.new()
    var akira: Dictionary = Database.character_data("akira")
    assert(inventory.add("iron_katana"), "Katana deve entrar no inventário.")
    var equipped: Dictionary = inventory.equip_item("iron_katana", akira)
    assert(equipped.ok, "Equipamento válido deve ser aplicado.")
    assert(int(akira.atk) == 22, "Bônus de ataque deve ser aplicado uma vez.")
    assert(not inventory.has("iron_katana"), "Item equipado deve sair do inventário.")

    assert(inventory.add("iron_katana"), "Uma segunda cópia deve poder ser armazenada.")
    var duplicate_equip: Dictionary = inventory.equip_item("iron_katana", akira)
    assert(not duplicate_equip.ok, "Reequipar o mesmo item não deve duplicar bônus.")
    assert(int(akira.atk) == 22, "Atributo não pode acumular bônus duplicados.")
    assert(inventory.count("iron_katana") == 1, "A cópia não utilizada deve permanecer no inventário.")

func _test_combat_item_validation() -> void:
    var party: Array = Database.starting_party()
    var combat = Combat.new()
    combat.start(party, [Database.enemy_data("wisp")])
    var turn_before: int = combat.turn_index
    var full_health: Dictionary = combat.apply_item(Database.item_data("healing_potion"), turn_before)
    assert(not full_health.ok, "Poção não deve ser consumida sem efeito.")
    assert(combat.turn_index == turn_before, "Uso inválido não deve avançar o turno.")

    party[turn_before].hp = 20
    var used: Dictionary = combat.apply_item(Database.item_data("healing_potion"), turn_before)
    assert(used.ok, "Poção deve funcionar em aliado ferido.")
    assert(int(party[turn_before].hp) > 20, "Poção deve restaurar HP.")

    var defeated_party: Array = Database.starting_party()
    for member in defeated_party:
        member.hp = 0
    var defeated_combat = Combat.new()
    defeated_combat.start(defeated_party, [Database.enemy_data("oni")])
    assert(defeated_combat.result == "defeat", "Combate não pode iniciar sem personagens vivos.")

func _remove_if_exists(path: String) -> void:
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
