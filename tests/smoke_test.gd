extends SceneTree

const Database = preload("res://scripts/data/game_database.gd")
const Inventory = preload("res://scripts/systems/inventory_system.gd")
const Quests = preload("res://scripts/systems/quest_system.gd")
const Combat = preload("res://scripts/systems/combat_system.gd")
const Saves = preload("res://scripts/systems/save_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var party := Database.starting_party()
    assert(party.size() == 2, "A party inicial deve ter Akira e Hikari.")
    assert(party[0].id == "akira", "Akira deve ser o protagonista.")
    assert(not Database.skill_data("quick_slash").is_empty(), "O banco deve disponibilizar habilidades.")

    var inventory = Inventory.new()
    assert(inventory.add("healing_potion", 2), "Deve adicionar consumíveis.")
    assert(inventory.count("healing_potion") == 2, "Quantidade de itens incorreta.")
    var purchase: Dictionary = inventory.purchase("mon_charm")
    assert(not purchase.ok, "A compra deve falhar sem Mon suficiente.")
    inventory.gold = 500
    purchase = inventory.purchase("mon_charm")
    assert(purchase.ok, "A compra deve funcionar com Mon suficiente.")
    var equipped: Dictionary = inventory.equip_item("mon_charm", party[0])
    assert(equipped.ok and party[0].mdef == 12, "O equipamento deve aplicar seus bônus.")

    var quests = Quests.new()
    quests.start("main_crystal")
    assert(quests.quests["main_crystal"].status == "active", "A missão principal deve iniciar.")

    var combat = Combat.new()
    combat.start(party, [Database.enemy_data("wisp")])
    assert(not combat.is_over(), "O combate deve iniciar ativo.")
    var first_action: Dictionary = combat.perform("attack", 0)
    assert(first_action.ok, "O ataque básico deve ser executado.")

    assert(combat.events.size() > 0 and combat.events[0].side == "enemy", "O ataque deve gerar evento visual.")

    var skill_party := Database.starting_party()
    var skill_combat = Combat.new()
    skill_combat.start(skill_party, [Database.enemy_data("oni")])
    var mp_before: int = skill_party[0].mp
    var skill_action: Dictionary = skill_combat.perform("skill", 0, "quick_slash")
    assert(skill_action.ok, "A habilidade deve ser executada sem erro de referência ao banco.")
    assert(skill_party[0].mp == mp_before - 5, "A habilidade deve consumir MP.")

    var saves = Saves.new()
    var saved: Dictionary = saves.save_slot(3, {"smoke_test":"ok"})
    assert(saved.ok, "O SaveSystem deve gravar um slot.")
    var loaded: Dictionary = saves.load_slot(3)
    assert(loaded.ok and loaded.data.get("smoke_test", "") == "ok", "O SaveSystem deve restaurar os dados.")
    var save_path := ProjectSettings.globalize_path("user://saves/slot_3.json")
    DirAccess.remove_absolute(save_path)

    print("KOKORO_NO_KISEKI_SMOKE_TEST_OK")
    quit(0)
