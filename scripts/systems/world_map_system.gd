class_name WorldMapSystem
extends RefCounted
## Catálogo de mapas. Os dados de cenário ficam fora do controlador principal.

const MAP_FILES := [
    "res://data/maps/village.json",
    "res://data/maps/forest.json",
    "res://data/maps/shrine.json",
    "res://data/maps/mizuhama.json",
    "res://data/maps/aomi_caves.json",
    "res://data/maps/undersea_shrine.json",
    "res://data/maps/midori_grove.json",
    "res://data/maps/midori_roots.json",
    "res://data/maps/shiro_peak.json",
    "res://data/maps/shiro_observatory.json",
    "res://data/maps/kuro_wastes.json",
    "res://data/maps/kuro_abyss.json"
]

var maps: Dictionary = {}

func load_catalog() -> Dictionary:
    maps.clear()
    for path in MAP_FILES:
        if not FileAccess.file_exists(path):
            return {"ok": false, "message": "Definição de mapa ausente: %s" % path}
        var file := FileAccess.open(path, FileAccess.READ)
        if file == null:
            return {"ok": false, "message": "Não foi possível abrir: %s" % path}
        var parsed = JSON.parse_string(file.get_as_text())
        file.close()
        if typeof(parsed) != TYPE_DICTIONARY:
            return {"ok": false, "message": "JSON inválido em: %s" % path}
        var map_id := str(parsed.get("id", ""))
        if map_id.is_empty() or maps.has(map_id):
            return {"ok": false, "message": "ID de mapa vazio ou duplicado: %s" % map_id}
        maps[map_id] = parsed
    return {"ok": true, "count": maps.size()}

func has_map(map_id: String) -> bool:
    return maps.has(map_id)

func get_map(map_id: String) -> Dictionary:
    return maps.get(map_id, {}).duplicate(true)

func get_background_path(map_id: String) -> String:
    return str(maps.get(map_id, {}).get("background", ""))

func get_music(map_id: String, flags: Dictionary = {}) -> String:
    var map_data: Dictionary = maps.get(map_id, {})
    var music: Dictionary = map_data.get("music", {})
    if map_id == "shrine" and bool(flags.get("boss_defeated", false)):
        return str(music.get("after_boss", music.get("default", "")))
    return str(music.get("default", ""))

func get_obstacles(map_id: String) -> Array[Rect2]:
    var result: Array[Rect2] = []
    for item in maps.get(map_id, {}).get("obstacles", []):
        if item is Array and item.size() == 4:
            result.append(Rect2(float(item[0]), float(item[1]), float(item[2]), float(item[3])))
    return result

func get_npcs(map_id: String, flags: Dictionary = {}) -> Array:
    var result: Array = []
    for npc in maps.get(map_id, {}).get("npcs", []):
        var required_flag := str(npc.get("requires_flag", ""))
        if not required_flag.is_empty() and not bool(flags.get(required_flag, false)):
            continue
        result.append({
            "id": str(npc.get("id", "")),
            "pos": Vector2(float(npc.get("x", 0)), float(npc.get("y", 0))),
            "sprite": str(npc.get("sprite", "")),
            "name": str(npc.get("name", ""))
        })
    return result

func find_portal(map_id: String, position: Vector2, flags: Dictionary = {}) -> Dictionary:
    for portal in maps.get(map_id, {}).get("portals", []):
        var area_data: Array = portal.get("area", [])
        if area_data.size() != 4:
            continue
        var area := Rect2(float(area_data[0]), float(area_data[1]), float(area_data[2]), float(area_data[3]))
        if not area.has_point(position):
            continue
        var required_flag := str(portal.get("requires_flag", ""))
        if not required_flag.is_empty() and not bool(flags.get(required_flag, false)):
            return {"blocked": true, "message": str(portal.get("blocked_message", "O caminho está fechado."))}
        return {
            "blocked": false,
            "target": str(portal.get("target", "")),
            "spawn": Vector2(float(portal.get("spawn_x", 32)), float(portal.get("spawn_y", 180))),
            "id": str(portal.get("id", ""))
        }
    return {}
