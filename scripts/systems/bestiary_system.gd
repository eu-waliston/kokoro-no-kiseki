class_name BestiarySystem
extends RefCounted

var records: Dictionary = {}

func register_encounter(enemy_id: String) -> void:
    if enemy_id.is_empty():
        return
    if not records.has(enemy_id):
        records[enemy_id] = {"seen":0,"defeated":0,"known":true}
    records[enemy_id]["seen"] = int(records[enemy_id].get("seen", 0)) + 1

func register_defeat(enemy_id: String) -> void:
    if enemy_id.is_empty():
        return
    if not records.has(enemy_id):
        records[enemy_id] = {"seen":1,"defeated":0,"known":true}
    records[enemy_id]["defeated"] = int(records[enemy_id].get("defeated", 0)) + 1

func is_known(enemy_id: String) -> bool:
    return records.has(enemy_id) and bool(records[enemy_id].get("known", false))

func get_entry(enemy_id: String) -> Dictionary:
    if not is_known(enemy_id):
        return {"name":"Desconhecido","description":"Nenhum registro disponível.","seen":0,"defeated":0}
    var data: Dictionary = Database.enemy_data(enemy_id)
    var weaknesses := PackedStringArray(data.get("weaknesses", []))
    var resistances := PackedStringArray(data.get("resistances", []))
    return {"name":data.get("name", enemy_id),"description":"Fraquezas: %s | Resistências: %s" % [", ".join(weaknesses), ", ".join(resistances)],"seen":int(records[enemy_id].get("seen",0)),"defeated":int(records[enemy_id].get("defeated",0))}

const Database = preload("res://scripts/data/game_database.gd")

func serialize() -> Dictionary:
    return records.duplicate(true)

func deserialize(data: Dictionary) -> void:
    records = data.duplicate(true) if data is Dictionary else {}
