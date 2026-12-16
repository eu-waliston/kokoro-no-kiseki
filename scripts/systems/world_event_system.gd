class_name WorldEventSystem
extends RefCounted
## Controla condições e execução única de eventos narrativos/de exploração.

const EVENT_DEFINITIONS := {
    "forest_crystal": {"once": true, "map": "forest", "requires_false": "crystal_found"},
    "village_hikari_intro": {"once": true, "map": "village", "requires_value": {"quest_stage": 0}},
    "shrine_guardian": {"once": true, "map": "shrine", "requires_value": {"quest_stage": 2, "boss_defeated": false}}
}

var triggered: Dictionary = {}

func can_trigger(event_id: String, context: Dictionary) -> bool:
    if not EVENT_DEFINITIONS.has(event_id):
        return false
    var definition: Dictionary = EVENT_DEFINITIONS[event_id]
    if bool(definition.get("once", false)) and bool(triggered.get(event_id, false)):
        return false
    if context.get("map_id", "") != definition.get("map", ""):
        return false
    var false_flag := str(definition.get("requires_false", ""))
    if not false_flag.is_empty() and bool(context.get(false_flag, false)):
        return false
    var required: Dictionary = definition.get("requires_value", {})
    for key in required:
        if context.get(key) != required[key]:
            return false
    return true

func mark_triggered(event_id: String) -> void:
    if EVENT_DEFINITIONS.has(event_id):
        triggered[event_id] = true

func serialize() -> Dictionary:
    return {"triggered": triggered.duplicate(true)}

func deserialize(data: Dictionary) -> void:
    triggered = data.get("triggered", {}).duplicate(true)
