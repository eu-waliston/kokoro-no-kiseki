class_name CampSystem
extends RefCounted

const SITES := {
    "village": [Vector2(320, 292)],
    "forest": [Vector2(90, 300)],
    "mizuhama": [Vector2(320, 292)],
    "aomi_caves": [Vector2(82, 292)],
    "midori_grove": [Vector2(42, 310)],
    "midori_roots": [Vector2(42, 310)],
    "shiro_peak": [Vector2(320, 235)],
    "shiro_observatory": [Vector2(42, 310)],
    "kuro_wastes": [Vector2(42, 310)],
    "kuro_abyss": [Vector2(42, 310)]
}

var rests: int = 0

func find_site(map_id: String, position: Vector2, radius: float = 38.0) -> bool:
    for site in SITES.get(map_id, []):
        if position.distance_to(site) <= radius:
            return true
    return false

func rest(party: Array, gold: int, cost: int = 30) -> Dictionary:
    if party.is_empty():
        return {"ok":false,"message":"Não há ninguém para descansar."}
    if gold < cost:
        return {"ok":false,"message":"Mon insuficientes para preparar o acampamento."}
    for member in party:
        member["hp"] = int(member.get("max_hp", 1))
        member["mp"] = int(member.get("max_mp", 0))
    rests += 1
    return {"ok":true,"gold":gold-cost,"message":"O grupo descansou. HP e MP restaurados."}

func serialize() -> Dictionary:
    return {"rests":rests}

func deserialize(data: Dictionary) -> void:
    rests = maxi(0, int(data.get("rests", 0)))
