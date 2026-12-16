class_name InventorySystem
extends RefCounted

const Database = preload("res://scripts/data/game_database.gd")

const CAPACITY := 50
var items: Dictionary = {}
var gold: int = 80
var equipment: Dictionary = {}

func add(item_id: String, amount: int = 1) -> bool:
    if Database.item_data(item_id).is_empty() or amount <= 0:
        return false
    if not items.has(item_id) and items.size() >= CAPACITY:
        return false
    items[item_id] = int(items.get(item_id, 0)) + amount
    return true

func remove(item_id: String, amount: int = 1) -> bool:
    if amount <= 0 or int(items.get(item_id, 0)) < amount:
        return false
    items[item_id] = int(items[item_id]) - amount
    if int(items[item_id]) <= 0:
        items.erase(item_id)
    return true

func count(item_id: String) -> int:
    return int(items.get(item_id, 0))

func has(item_id: String, amount: int = 1) -> bool:
    return amount > 0 and count(item_id) >= amount

func consume(item_id: String) -> Dictionary:
    if not has(item_id):
        return {"ok":false, "message":"Esse item não está no inventário."}
    var data: Dictionary = Database.item_data(item_id)
    if data.get("type", "") != "consumable":
        return {"ok":false, "message":"Esse item não pode ser usado agora."}
    remove(item_id)
    return {"ok":true, "data":data, "message":"%s utilizado." % data.get("name", "Item")}

func purchase(item_id: String) -> Dictionary:
    var data: Dictionary = Database.item_data(item_id)
    if data.is_empty():
        return {"ok":false, "message":"Item desconhecido."}
    var price := int(data.get("price", 0))
    if price <= 0:
        return {"ok":false, "message":"Esse item não está disponível para compra."}
    if gold < price:
        return {"ok":false, "message":"Mon insuficientes."}
    if not add(item_id):
        return {"ok":false, "message":"Inventário cheio."}
    gold -= price
    return {"ok":true, "message":"%s comprado." % data.get("name", "Item")}

func equip_item(item_id: String, member: Dictionary) -> Dictionary:
    var data: Dictionary = Database.item_data(item_id)
    if member.is_empty() or data.is_empty() or not ["weapon", "armor", "accessory"].has(data.get("type", "")):
        return {"ok":false, "message":"Esse item não pode ser equipado."}
    if not has(item_id):
        return {"ok":false, "message":"Esse item não está no inventário."}

    var slot := str(data.get("slot", ""))
    if not ["weapon", "armor", "accessory"].has(slot):
        return {"ok":false, "message":"Slot de equipamento inválido."}
    var current_id := str(member.get(slot, ""))
    if current_id == item_id:
        return {"ok":false, "message":"Esse item já está equipado."}

    var old_data: Dictionary = Database.item_data(current_id) if current_id not in ["", "none"] else {}
    var removes_last_copy := count(item_id) == 1
    var old_needs_new_slot := not old_data.is_empty() and count(current_id) == 0
    var resulting_slots := items.size() - (1 if removes_last_copy else 0) + (1 if old_needs_new_slot else 0)
    if resulting_slots > CAPACITY:
        return {"ok":false, "message":"Não há espaço para guardar o equipamento substituído."}

    if not remove(item_id):
        return {"ok":false, "message":"Não foi possível retirar o item do inventário."}
    if not old_data.is_empty():
        add(current_id)

    if not old_data.is_empty():
        var old_bonuses: Dictionary = old_data.get("bonuses", {})
        for stat in old_bonuses.keys():
            member[stat] = max(1, int(member.get(stat, 0)) - int(old_bonuses[stat]))

    var bonuses: Dictionary = data.get("bonuses", {})
    for stat in bonuses.keys():
        member[stat] = int(member.get(stat, 0)) + int(bonuses[stat])
    member[slot] = item_id
    equipment[str(member.get("id", "unknown"))] = {"slot":slot, "item_id":item_id}
    return {"ok":true, "message":"%s equipado por %s." % [data.get("name", item_id), member.get("name", "personagem")]}

func serialize() -> Dictionary:
    return {"items":items.duplicate(true), "gold":gold, "equipment":equipment.duplicate(true)}

func deserialize(data: Dictionary) -> void:
    var loaded_items: Variant = data.get("items", {})
    var loaded_equipment: Variant = data.get("equipment", {})
    items = loaded_items.duplicate(true) if loaded_items is Dictionary else {}
    equipment = loaded_equipment.duplicate(true) if loaded_equipment is Dictionary else {}
    gold = maxi(0, int(data.get("gold", 80)))
