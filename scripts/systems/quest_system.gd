class_name QuestSystem
extends RefCounted

var quests: Dictionary = {}

func _init() -> void:
    reset()

func reset() -> void:
    quests = {
        "main_crystal": {"id":"main_crystal", "title":"O Fragmento Desperto", "description":"Converse com Hikari, investigue o fragmento na floresta e purifique o santuário.", "status":"available", "progress":0, "kind":"main"},
        "sacred_herbs": {"id":"sacred_herbs", "title":"Remédio para a Vila", "description":"Encontre três Ervas Sagradas na Floresta dos Espíritos.", "status":"locked", "progress":0, "target":3, "kind":"side"},
        "chapter_02_tides": {"id":"chapter_02_tides", "title":"Ecos das Marés", "description":"Investigue o Porto de Mizuhama, atravesse as Grutas de Aomi e enfrente Ryujin no Santuário Submerso.", "status":"locked", "progress":0, "target":3, "kind":"main"},
        "sea_echoes": {"id":"sea_echoes", "title":"Ecos na Arrebentação", "description":"Derrote três espíritos marinhos que ameaçam os barcos de Mizuhama.", "status":"locked", "progress":0, "target":3, "kind":"side"},
        "coral_memory": {"id":"coral_memory", "title":"Memórias de Coral", "description":"Recupere dois Fragmentos de Coral Antigo nas Grutas de Aomi.", "status":"locked", "progress":0, "target":2, "kind":"side"},
        "chapter_03_midori": {"id":"chapter_03_midori", "title":"Vozes da Floresta", "description":"Investigue o Bosque de Midori, reúna as três sementes espirituais e purifique a Raiz Ancestral.", "status":"locked", "progress":0, "target":3, "kind":"main"},
        "chapter_04_shiro": {"id":"chapter_04_shiro", "title":"O Último Guardião", "description":"Suba as Montanhas Celestiais, desperte os sinos do firmamento e enfrente o guardião do observatório.", "status":"locked", "progress":0, "target":3, "kind":"main"},
        "chapter_05_kuro": {"id":"chapter_05_kuro", "title":"O Coração Esquecido", "description":"Recupere as três memórias perdidas e atravesse o Abismo do Esquecimento até Kage-no-Kami.", "status":"locked", "progress":0, "target":3, "kind":"main"}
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
        var defaults: Dictionary = quests.duplicate(true)
        quests = data.duplicate(true)
        for quest_id in defaults:
            if not quests.has(quest_id):
                quests[quest_id] = defaults[quest_id]
