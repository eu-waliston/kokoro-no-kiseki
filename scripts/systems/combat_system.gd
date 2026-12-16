class_name CombatSystem
extends RefCounted

const Database = preload("res://scripts/data/game_database.gd")

const BOSS_ENRAGE_CHANCE := 0.25
const BOSS_ENRAGE_MULTIPLIER := 1.35

var party: Array = []
var enemies: Array = []
var turn_index: int = 0
var round_number: int = 1
var sync_meter: int = 0
var result: String = ""
var log: Array[String] = []
var guarded: Dictionary = {}
var boss_battle: bool = false
var events: Array = []  # mudanças de HP da última ação, para a apresentação

func start(party_members: Array, enemy_definitions: Array, is_boss: bool = false) -> void:
    party = party_members
    enemies.clear()
    for definition in enemy_definitions:
        var enemy: Dictionary = definition.duplicate(true)
        enemy["hp"] = int(enemy.get("max_hp", 50))
        enemies.append(enemy)
    turn_index = 0
    round_number = 1
    sync_meter = 0
    result = ""
    log.clear()
    guarded.clear()
    boss_battle = is_boss
    _skip_to_living_actor()
    if living_party().is_empty():
        result = "defeat"
    _add_log("A batalha começou! Escolha suas ações.")

func current_actor() -> Dictionary:
    if turn_index >= 0 and turn_index < party.size():
        return party[turn_index]
    return {}

func living_enemies() -> Array:
    var alive: Array = []
    for i in range(enemies.size()):
        if int(enemies[i].get("hp", 0)) > 0:
            alive.append(i)
    return alive

func living_party() -> Array:
    var alive: Array = []
    for i in range(party.size()):
        if int(party[i].get("hp", 0)) > 0:
            alive.append(i)
    return alive

func is_over() -> bool:
    return result != ""

func perform(action: String, target_index: int = 0, skill_id: String = "") -> Dictionary:
    events.clear()
    if is_over() or current_actor().is_empty():
        return {"ok":false, "message":"Nenhuma ação disponível."}
    var actor: Dictionary = party[turn_index]
    var message := ""
    match action:
        "attack":
            if living_enemies().is_empty():
                return {"ok":false, "message":"Não há alvos."}
            target_index = _safe_enemy_target(target_index)
            var target: Dictionary = enemies[target_index]
            var damage := _physical_damage(actor, target, 1.0)
            _record("enemy", target_index, -mini(damage, int(target.hp)))
            target.hp = max(0, int(target.hp) - damage)
            message = "%s ataca %s causando %d de dano." % [actor.name, target.name, damage]
            sync_meter = min(100, sync_meter + 13)
            if int(target.hp) == 0:
                message += " %s foi derrotado!" % target.name
        "skill":
            var skill: Dictionary = Database.skill_data(skill_id)
            if skill.is_empty():
                return {"ok":false, "message":"Habilidade inválida."}
            if int(actor.mp) < int(skill.cost):
                return {"ok":false, "message":"MP insuficiente."}
            actor.mp = int(actor.mp) - int(skill.cost)
            var skill_type: String = skill.type
            if skill_type == "heal":
                var ally_index := _lowest_hp_ally()
                if ally_index < 0:
                    ally_index = turn_index
                var ally: Dictionary = party[ally_index]
                var amount := int(actor.matk * float(skill.power) + 12)
                var before := int(ally.hp)
                ally.hp = min(int(ally.max_hp), int(ally.hp) + amount)
                _record("party", ally_index, int(ally.hp) - before)
                message = "%s usa %s e restaura %d HP de %s." % [actor.name, skill.name, int(ally.hp) - before, ally.name]
                sync_meter = min(100, sync_meter + 10)
            elif skill_type == "guard":
                guarded[str(actor.id)] = true
                message = "%s assume %s." % [actor.name, skill.name]
                sync_meter = min(100, sync_meter + 8)
            elif skill_type == "magic_all":
                var total := 0
                for enemy in enemies:
                    if int(enemy.hp) > 0:
                        var d := _magic_damage(actor, enemy, float(skill.power), str(skill.element))
                        _record("enemy", enemies.find(enemy), -mini(d, int(enemy.hp)))
                        enemy.hp = max(0, int(enemy.hp) - d)
                        total += d
                message = "%s lança %s causando %d de dano total." % [actor.name, skill.name, total]
                sync_meter = min(100, sync_meter + 18)
            else:
                target_index = _safe_enemy_target(target_index)
                var target_enemy: Dictionary = enemies[target_index]
                var damage := _physical_damage(actor, target_enemy, float(skill.power)) if skill_type == "physical" else _magic_damage(actor, target_enemy, float(skill.power), str(skill.element))
                _record("enemy", target_index, -mini(damage, int(target_enemy.hp)))
                target_enemy.hp = max(0, int(target_enemy.hp) - damage)
                message = "%s usa %s em %s causando %d de dano." % [actor.name, skill.name, target_enemy.name, damage]
                sync_meter = min(100, sync_meter + 16)
                if int(target_enemy.hp) == 0:
                    message += " %s foi derrotado!" % target_enemy.name
        "guard":
            guarded[str(actor.id)] = true
            message = "%s assume uma postura defensiva." % actor.name
            sync_meter = min(100, sync_meter + 10)
        "sync":
            if sync_meter < 100:
                return {"ok":false, "message":"A Sincronia ainda não está completa."}
            var total := 0
            for enemy in enemies:
                if int(enemy.hp) > 0:
                    var d := int((int(actor.atk) + int(actor.matk)) * 1.25)
                    _record("enemy", enemies.find(enemy), -mini(d, int(enemy.hp)))
                    enemy.hp = max(0, int(enemy.hp) - d)
                    total += d
            sync_meter = 0
            message = "%s libera uma Técnica de Sincronia! %d de dano total." % [actor.name, total]
        "run":
            if boss_battle:
                return {"ok":false, "message":"Não é possível fugir deste confronto."}
            result = "escaped"
            message = "O grupo recuou da batalha."
        _:
            return {"ok":false, "message":"Ação desconhecida."}
    _add_log(message)
    if result == "":
        _check_battle_end()
    if result == "":
        _advance_turn()
    return {"ok":true, "message":message, "result":result}

func apply_item(item_data: Dictionary, target_index: int = -1) -> Dictionary:
    events.clear()
    if is_over() or current_actor().is_empty():
        return {"ok":false, "message":"Nenhuma ação disponível."}
    if item_data.is_empty() or int(item_data.get("hp", 0)) <= 0 and int(item_data.get("mp", 0)) <= 0:
        return {"ok":false, "message":"Esse item não restaura HP ou MP."}
    var actor: Dictionary = party[turn_index]
    var safe_target := turn_index if target_index < 0 else target_index
    if safe_target < 0 or safe_target >= party.size() or int(party[safe_target].get("hp", 0)) <= 0:
        return {"ok":false, "message":"Escolha um aliado consciente."}
    var target: Dictionary = party[safe_target]
    var hp_gain := maxi(0, int(item_data.get("hp", 0)))
    var mp_gain := maxi(0, int(item_data.get("mp", 0)))
    var old_hp := int(target.hp)
    var old_mp := int(target.mp)
    if old_hp >= int(target.max_hp) and old_mp >= int(target.max_mp):
        return {"ok":false, "message":"Esse aliado já está com HP e MP completos."}
    target.hp = min(int(target.max_hp), int(target.hp) + hp_gain)
    target.mp = min(int(target.max_mp), int(target.mp) + mp_gain)
    if int(target.hp) == old_hp and int(target.mp) == old_mp:
        return {"ok":false, "message":"Esse item não teria efeito nesse aliado."}
    _record("party", party.find(target), int(target.hp) - old_hp)
    var message := "%s usa %s em %s." % [actor.name, item_data.get("name", "Item"), target.name]
    if int(target.hp) > old_hp:
        message += " +%d HP" % (int(target.hp) - old_hp)
    if int(target.mp) > old_mp:
        message += " +%d MP" % (int(target.mp) - old_mp)
    _add_log(message)
    _check_battle_end()
    if result == "":
        _advance_turn()
    return {"ok":true, "message":message, "result":result}

func _advance_turn() -> void:
    turn_index += 1
    _skip_to_living_actor()
    if turn_index >= party.size():
        _enemy_phase()
        _check_battle_end()
        if result == "":
            round_number += 1
            guarded.clear()
            turn_index = 0
            _skip_to_living_actor()
            _add_log("Rodada %d." % round_number)

func _skip_to_living_actor() -> void:
    var attempts := 0
    while turn_index < party.size() and int(party[turn_index].get("hp", 0)) <= 0 and attempts < party.size():
        turn_index += 1
        attempts += 1

func _enemy_phase() -> void:
    for enemy in enemies:
        if int(enemy.get("hp", 0)) <= 0:
            continue
        var targets := living_party()
        if targets.is_empty():
            break
        var target_index: int = targets[randi_range(0, targets.size() - 1)]
        var target: Dictionary = party[target_index]
        var raw_damage := float(enemy.atk) - float(target.def) * 0.5
        var damage: int = maxi(1, int(raw_damage * randf_range(0.92, 1.08)))
        if bool(guarded.get(str(target.id), false)):
            damage = max(1, int(damage * 0.4))
        if bool(enemy.get("boss", false)) and int(enemy.hp) < int(enemy.max_hp) / 2 and randf() < BOSS_ENRAGE_CHANCE:
            damage = int(damage * BOSS_ENRAGE_MULTIPLIER)
            _add_log("%s concentra energia sombria!" % enemy.name)
        _record("party", target_index, -mini(damage, int(target.hp)), true)
        target.hp = max(0, int(target.hp) - damage)
        _add_log("%s atinge %s causando %d de dano." % [enemy.name, target.name, damage])
        if int(target.hp) == 0:
            _add_log("%s não pode mais lutar!" % target.name)

func _check_battle_end() -> void:
    if living_enemies().is_empty():
        result = "victory"
    elif living_party().is_empty():
        result = "defeat"

func _safe_enemy_target(index: int) -> int:
    if index >= 0 and index < enemies.size() and int(enemies[index].hp) > 0:
        return index
    var alive := living_enemies()
    return int(alive[0]) if not alive.is_empty() else 0

func _lowest_hp_ally() -> int:
    var selected := -1
    var lowest := 2.0
    for i in range(party.size()):
        if int(party[i].hp) > 0:
            var ratio: float = float(party[i].hp) / maxf(1.0, float(party[i].max_hp))
            if ratio < lowest:
                lowest = ratio
                selected = i
    return selected

func _physical_damage(actor: Dictionary, target: Dictionary, multiplier: float) -> int:
    var raw := float(actor.atk) * multiplier - float(target.def) * 0.5
    return max(1, int(raw * randf_range(0.9, 1.1)))

func _magic_damage(actor: Dictionary, target: Dictionary, multiplier: float, element: String) -> int:
    var magic_defense := float(target.get("mdef", float(target.get("def", 0)) * 0.7))
    var raw := float(actor.matk) * multiplier - magic_defense * 0.35
    var damage: int = maxi(1, int(raw * randf_range(0.92, 1.08)))
    if element in target.get("weaknesses", []):
        damage = int(damage * 1.5)
    if element in target.get("resistances", []):
        damage = int(damage * 0.5)
    return damage

func _record(side: String, index: int, amount: int, counter: bool = false) -> void:
    if amount != 0:
        events.append({"side":side, "index":index, "amount":amount, "counter":counter})

func _add_log(message: String) -> void:
    log.append(message)
    while log.size() > 8:
        log.pop_front()
