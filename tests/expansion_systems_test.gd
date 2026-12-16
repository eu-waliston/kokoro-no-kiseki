extends SceneTree

const Bestiary = preload("res://scripts/systems/bestiary_system.gd")
const Camp = preload("res://scripts/systems/camp_system.gd")
const Inventory = preload("res://scripts/systems/inventory_system.gd")
const Database = preload("res://scripts/data/game_database.gd")
const Quests = preload("res://scripts/systems/quest_system.gd")

func _initialize() -> void:
    var bestiary = Bestiary.new()
    bestiary.register_encounter("oni")
    bestiary.register_defeat("oni")
    assert(bestiary.is_known("oni"))
    assert(bestiary.get_entry("oni").defeated == 1)
    var restored = Bestiary.new()
    restored.deserialize(bestiary.serialize())
    assert(restored.get_entry("oni").seen == 1)

    var camp = Camp.new()
    assert(camp.find_site("village", Vector2(320,292)))
    var party = Database.starting_party()
    var result = camp.rest(party, 80)
    assert(result.ok and result.gold == 50)
    assert(party[0].hp == party[0].max_hp and party[0].mp == party[0].max_mp)
    assert(not camp.rest(party, 10).ok)

    var inventory = Inventory.new()
    var fighter: Dictionary = party[0]
    assert(inventory.add("tideguard_spear"))
    var base_atk := int(fighter.atk)
    var equipped: Dictionary = inventory.equip_item("tideguard_spear", fighter)
    assert(equipped.ok and int(fighter.atk) == base_atk + 7, "Bônus da lança não foi aplicado.")
    for item_id in ["ocean_robe","ryujin_scale"]:
        assert(not Database.item_data(item_id).is_empty(), "Equipamento ausente: "+item_id)
    for skill_id in ["water_cut","spirit_barrier","moonlight_pulse"]:
        assert(not Database.skill_data(skill_id).is_empty(), "Habilidade ausente: "+skill_id)
    var quests = Quests.new()
    quests.deserialize({"main_crystal":{"id":"main_crystal","status":"completed"}})
    assert(quests.quests.has("sea_echoes") and quests.quests.has("coral_memory"), "Saves antigos não receberam as novas missões.")
    assert(quests.quests.has("chapter_02_tides"), "Migração removeu a missão do Capítulo II.")
    print("KOKORO_EXPANSION_SYSTEMS_TEST_OK")
    quit()
