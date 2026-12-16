class_name ChapterSystem
extends RefCounted
## Estado narrativo persistente, separado dos objetivos individuais de missão.

const CHAPTERS := {
    "prologue": {"title": "Prólogo — O Despertar", "objective": "Conheça Hikari e investigue a floresta."},
    "chapter_01": {"title": "Capítulo I — Cinzas do Passado", "objective": "Purifique o Guardião e retorne à Vila de Sakura."},
    "chapter_02": {"title": "Capítulo II — Ecos das Marés", "objective": "Investigue o desaparecimento dos pescadores em Mizuhama."},
    "chapter_03": {"title": "Capítulo III — Vozes da Floresta", "objective": "Investigue o despertar do Cristal Midori no Bosque de Midori."},
    "chapter_04": {"title": "Capítulo IV — O Último Guardião", "objective": "Alcance as Montanhas Celestiais e descubra a verdade dos cinco guardiões."},
    "chapter_05": {"title": "Capítulo V — O Coração Esquecido", "objective": "Atravesse as Terras Esquecidas e confronte Kage-no-Kami."}
}

var current_id := "prologue"
var completed: Array[String] = []

func start_new_campaign() -> void:
    current_id = "prologue"
    completed.clear()

func advance_to(chapter_id: String) -> bool:
    if not CHAPTERS.has(chapter_id):
        return false
    if current_id != chapter_id and not completed.has(current_id):
        completed.append(current_id)
    current_id = chapter_id
    return true

func complete_current() -> void:
    if not completed.has(current_id):
        completed.append(current_id)

func get_title() -> String:
    return str(CHAPTERS.get(current_id, CHAPTERS.prologue).get("title", "Jornada"))

func get_objective() -> String:
    return str(CHAPTERS.get(current_id, CHAPTERS.prologue).get("objective", ""))

func serialize() -> Dictionary:
    return {"current_id": current_id, "completed": completed.duplicate()}

func deserialize(data: Dictionary) -> void:
    var requested := str(data.get("current_id", "prologue"))
    current_id = requested if CHAPTERS.has(requested) else "prologue"
    completed.clear()
    for chapter_id in data.get("completed", []):
        if CHAPTERS.has(str(chapter_id)) and not completed.has(str(chapter_id)):
            completed.append(str(chapter_id))
