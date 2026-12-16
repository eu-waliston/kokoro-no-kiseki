class_name QuestSystem
extends RefCounted

var quests: Dictionary = {}

func _init() -> void:
    reset()

func reset() -> void:
    quests = {
        "main_crystal": {"id":"main_crystal", "title":"O Fragmento Desperto", "description":"Converse com Hikari, investigue o fragmento na floresta e purifique o santuário.", "status":"available", "progress":0, "kind":"main"},
        "sacred_herbs": {"id":"sacred_herbs", "title":"Remédio para a Vila", "description":"Encontre três Ervas Sagradas na Floresta dos Espíritos.", "status":"locked", "progress":0, "target":3, "kind":"side"}
    }

func start(quest_id: String) -> void:
    if quests.has(quest_id) and quests[quest_id].status == "available":
        quests[quest_id].status = "active"

func set_progress(quest_id: String, value: int) -> void:
    if quests.has(quest_id):
        quests[quest_id].progress = value

func add_progress(quest_id: String, amount: int = 1) -> void:
    if quests.has(quest_id):
        quests[quest_id].progress = int(quests[quest_id].get("progress", 0)) + amount

func complete(quest_id: String) -> void:
    if quests.has(quest_id):
        quests[quest_id].status = "completed"

func unlock(quest_id: String) -> void:
    if quests.has(quest_id) and quests[quest_id].status == "locked":
        quests[quest_id].status = "available"

func get_active() -> Array:
    var result: Array = []
    for quest in quests.values():
        if quest.status == "active" or quest.status == "available":
            result.append(quest.duplicate(true))
    return result

func serialize() -> Dictionary:
    return quests.duplicate(true)

func deserialize(data: Dictionary) -> void:
    if not data.is_empty():
        quests = data.duplicate(true)
