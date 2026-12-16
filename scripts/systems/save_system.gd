class_name SaveSystem
extends RefCounted

const SAVE_VERSION := 1

func save_slot(slot: int, payload: Dictionary) -> Dictionary:
    if slot < 1 or slot > 3:
        return {"ok":false, "message":"Slot inválido."}
    var directory := "user://saves"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
    var data := payload.duplicate(true)
    data["save_version"] = SAVE_VERSION
    data["saved_at"] = Time.get_datetime_string_from_system(false, true)
    var file := FileAccess.open("%s/slot_%d.json" % [directory, slot], FileAccess.WRITE)
    if file == null:
        return {"ok":false, "message":"Não foi possível criar o arquivo de salvamento."}
    file.store_string(JSON.stringify(data, "\t"))
    file.close()
    return {"ok":true, "message":"Jogo salvo no slot %d." % slot}

func load_slot(slot: int) -> Dictionary:
    if slot < 1 or slot > 3:
        return {"ok":false, "message":"Slot inválido."}
    var path := "user://saves/slot_%d.json" % slot
    if not FileAccess.file_exists(path):
        return {"ok":false, "message":"Nenhum salvamento encontrado no slot %d." % slot}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok":false, "message":"Falha ao abrir o salvamento."}
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        return {"ok":false, "message":"Arquivo de salvamento inválido."}
    if int(parsed.get("save_version", 0)) > SAVE_VERSION:
        return {"ok":false, "message":"Este salvamento foi criado por uma versão mais recente."}
    return {"ok":true, "data":parsed}

func has_save(slot: int = 1) -> bool:
    return FileAccess.file_exists("user://saves/slot_%d.json" % slot)
