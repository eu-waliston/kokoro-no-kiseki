extends RefCounted

static func character_data(character_id: String) -> Dictionary:
    var records := {
        "akira": {"id":"akira", "name":"Akira", "role":"Espadachim", "max_hp":125, "max_mp":32, "atk":18, "def":12, "matk":8, "mdef":10, "spd":14, "luk":8, "level":1, "exp":0, "sprite":"akira", "skills":["quick_slash", "flame_blade"]},
        "hikari": {"id":"hikari", "name":"Hikari", "role":"Sacerdotisa", "max_hp":98, "max_mp":72, "atk":9, "def":10, "matk":20, "mdef":17, "spd":11, "luk":12, "level":1, "exp":0, "sprite":"hikari", "skills":["mend", "spirit_wave"]},
        "raiden": {"id":"raiden", "name":"Raiden", "role":"Ronin", "max_hp":160, "max_mp":28, "atk":22, "def":18, "matk":5, "mdef":8, "spd":8, "luk":7, "level":2, "exp":45, "sprite":"raiden", "skills":["heavy_strike", "counter_stance"]},
        "yume": {"id":"yume", "name":"Yume", "role":"Kitsune", "max_hp":92, "max_mp":90, "atk":8, "def":9, "matk":23, "mdef":18, "spd":16, "luk":18, "level":2, "exp":45, "sprite":"yume", "skills":["fox_fire", "mend"]},
        "nami": {"id":"nami", "name":"Nami", "role":"Oráculo das Marés", "max_hp":112, "max_mp":86, "atk":10, "def":12, "matk":22, "mdef":20, "spd":13, "luk":15, "level":5, "exp":0, "sprite":"nami", "skills":["tide_lance", "sea_blessing", "storm_call"]}
    }
    if not records.has(character_id):
        return {}
    var character: Dictionary = records[character_id].duplicate(true)
    character["hp"] = character["max_hp"]
    character["mp"] = character["max_mp"]
    character["weapon"] = "training_katana" if character_id == "akira" else "none"
    character["armor"] = "traveler_robe"
    character["accessories"] = []
    character["accessory"] = "none"
    return character

static func starting_party() -> Array:
    return [character_data("akira"), character_data("hikari")]

static func enemy_data(enemy_id: String) -> Dictionary:
    var records := {
        "wisp": {"id":"wisp", "name":"Vulto-Luz", "max_hp":48, "atk":10, "def":4, "exp":22, "mon":10, "weaknesses":["fire"], "resistances":["spirit"], "sprite":"wisp", "boss":false},
        "oni": {"id":"oni", "name":"Oni Errante", "max_hp":92, "atk":14, "def":7, "exp":38, "mon":18, "weaknesses":["spirit"], "resistances":[], "sprite":"oni", "boss":false},
        "corrupted_oni": {"id":"corrupted_oni", "name":"Oni Corrompido", "max_hp":132, "atk":18, "def":10, "exp":62, "mon":28, "weaknesses":["fire"], "resistances":[], "sprite":"oni", "boss":false},
        "guardian": {"id":"guardian", "name":"Guardião do Santuário", "max_hp":285, "atk":18, "def":12, "exp":260, "mon":180, "weaknesses":["spirit"], "resistances":["fire"], "sprite":"guardian", "boss":true},
        "tide_wisp": {"id":"tide_wisp", "name":"Espírito da Arrebentação", "max_hp":118, "atk":19, "def":9, "exp":74, "mon":36, "weaknesses":["lightning"], "resistances":["water"], "sprite":"wisp", "boss":false},
        "coral_oni": {"id":"coral_oni", "name":"Oni de Coral", "max_hp":185, "atk":23, "def":15, "exp":112, "mon":52, "weaknesses":["lightning"], "resistances":["water"], "sprite":"oni", "boss":false},
        "ryujin": {"id":"ryujin", "name":"Ryujin, Dragão das Profundezas", "max_hp":680, "atk":25, "def":18, "exp":680, "mon":500, "weaknesses":["lightning"], "resistances":["water","fire"], "sprite":"guardian", "boss":true}
    }
    if not records.has(enemy_id):
        return {}
    var enemy: Dictionary = records[enemy_id].duplicate(true)
    enemy["hp"] = enemy["max_hp"]
    return enemy

static func skill_data(skill_id: String) -> Dictionary:
    var skills := {
        "quick_slash": {"id":"quick_slash", "name":"Corte Rápido", "type":"physical", "element":"none", "cost":5, "power":1.35, "description":"Um golpe veloz com a katana."},
        "flame_blade": {"id":"flame_blade", "name":"Lâmina Flamejante", "type":"magic", "element":"fire", "cost":12, "power":1.7, "description":"Reveste a lâmina com fogo espiritual."},
        "mend": {"id":"mend", "name":"Sopro Restaurador", "type":"heal", "element":"spirit", "cost":10, "power":1.8, "description":"Restaura a energia de um aliado."},
        "spirit_wave": {"id":"spirit_wave", "name":"Onda Espiritual", "type":"magic_all", "element":"spirit", "cost":20, "power":1.25, "description":"Libera uma onda contra todos os inimigos."},
        "heavy_strike": {"id":"heavy_strike", "name":"Golpe Pesado", "type":"physical", "element":"none", "cost":7, "power":1.8, "description":"Um golpe lento e devastador."},
        "counter_stance": {"id":"counter_stance", "name":"Postura de Contra-ataque", "type":"guard", "element":"none", "cost":6, "power":0.0, "description":"Reduz o próximo dano recebido."},
        "fox_fire": {"id":"fox_fire", "name":"Fogo das Raposas", "type":"magic", "element":"fire", "cost":16, "power":2.0, "description":"Chamas ilusórias atingem um inimigo."},
        "tide_lance": {"id":"tide_lance", "name":"Lança da Maré", "type":"magic", "element":"water", "cost":14, "power":1.9, "description":"Concentra água espiritual em um golpe."},
        "sea_blessing": {"id":"sea_blessing", "name":"Bênção do Oceano", "type":"heal", "element":"water", "cost":18, "power":2.1, "description":"Uma corrente serena restaura as forças do grupo."},
        "storm_call": {"id":"storm_call", "name":"Chamado da Tempestade", "type":"magic_all", "element":"lightning", "cost":26, "power":1.55, "description":"Invoca relâmpagos contra todos os inimigos."}
    }
    return skills.get(skill_id, {}).duplicate(true)

static func item_data(item_id: String) -> Dictionary:
    var items := {
        "healing_potion": {"id":"healing_potion", "name":"Poção de Cura", "type":"consumable", "price":35, "hp":55, "mp":0, "description":"Restaura 55 HP."},
        "spirit_herb": {"id":"spirit_herb", "name":"Erva Espiritual", "type":"consumable", "price":48, "hp":0, "mp":30, "description":"Restaura 30 MP."},
        "sacred_herb": {"id":"sacred_herb", "name":"Erva Sagrada", "type":"quest", "price":0, "hp":0, "mp":0, "description":"Uma erva rara que cresce na Floresta dos Espíritos."},
        "mon_charm": {"id":"mon_charm", "name":"Amuleto de Mon", "type":"accessory", "slot":"accessory", "price":120, "hp":0, "mp":0, "bonuses":{"mdef":2,"luk":3}, "description":"Um pequeno amuleto para viajantes."},
        "iron_katana": {"id":"iron_katana", "name":"Katana de Ferro", "type":"weapon", "slot":"weapon", "price":95, "hp":0, "mp":0, "bonuses":{"atk":4}, "description":"Uma lâmina simples, firme e confiável."},
        "guardian_armor": {"id":"guardian_armor", "name":"Armadura do Guardião", "type":"armor", "slot":"armor", "price":160, "hp":0, "mp":0, "bonuses":{"def":5,"mdef":2}, "description":"Uma armadura leve reforçada com energia espiritual."}
    }
    return items.get(item_id, {}).duplicate(true)

static func shop_stock() -> Array:
    return ["healing_potion", "spirit_herb", "iron_katana", "mon_charm", "guardian_armor"]
