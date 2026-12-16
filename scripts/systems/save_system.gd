class_name SaveSystem
extends RefCounted

const SAVE_VERSION := 1
const SLOT_MIN := 1
const SLOT_MAX := 3

func save_slot(slot: int, payload: Dictionary) -> Dictionary:
    if not _valid_slot(slot):
        return {"ok":false, "message":"Slot inválido."}
    if payload.is_empty():
        return {"ok":false, "message":"Não há dados para salvar."}

    var directory := "user://saves"
    var absolute_directory := ProjectSettings.globalize_path(directory)
    var directory_error := DirAccess.make_dir_recursive_absolute(absolute_directory)
    if directory_error != OK:
        return {"ok":false, "message":"Não foi possível preparar a pasta de salvamentos."}

    var data := payload.duplicate(true)
    data["save_version"] = SAVE_VERSION
    data["saved_at"] = Time.get_datetime_string_from_system(false, true)
    var path := "%s/slot_%d.json" % [directory, slot]
    var temp_path := path + ".tmp"
    var backup_path := path + ".bak"

    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        return {"ok":false, "message":"Não foi possível criar o arquivo temporário de salvamento."}
    file.store_string(JSON.stringify(data, "\t"))
    file.flush()
    var write_error := file.get_error()
    file.close()
    if write_error != OK:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
        return {"ok":false, "message":"Falha ao gravar os dados do salvamento."}

    var absolute_path := ProjectSettings.globalize_path(path)
    var absolute_temp := ProjectSettings.globalize_path(temp_path)
    var absolute_backup := ProjectSettings.globalize_path(backup_path)
    var moved_previous := false

    if FileAccess.file_exists(path):
        var previous := _read_save(path)
        if previous.ok:
            if FileAccess.file_exists(backup_path):
                DirAccess.remove_absolute(absolute_backup)
            var backup_error := DirAccess.rename_absolute(absolute_path, absolute_backup)
            if backup_error != OK:
                DirAccess.remove_absolute(absolute_temp)
                return {"ok":false, "message":"Não foi possível proteger o salvamento anterior."}
            moved_previous = true
        else:
            DirAccess.remove_absolute(absolute_path)

    var commit_error := DirAccess.rename_absolute(absolute_temp, absolute_path)
    if commit_error != OK:
        if moved_previous:
            DirAccess.rename_absolute(absolute_backup, absolute_path)
        DirAccess.remove_absolute(absolute_temp)
        return {"ok":false, "message":"Não foi possível finalizar o salvamento."}

    return {"ok":true, "message":"Jogo salvo no slot %d." % slot}

func load_slot(slot: int) -> Dictionary:
    if not _valid_slot(slot):
        return {"ok":false, "message":"Slot inválido."}

    var path := "user://saves/slot_%d.json" % slot
    var primary := _read_save(path)
    if primary.ok:
        return primary

    var backup_path := path + ".bak"
    if FileAccess.file_exists(backup_path):
        var backup := _read_save(backup_path)
        if backup.ok:
            backup["recovered"] = true
            backup["message"] = "Salvamento recuperado da cópia de segurança."
            return backup

    return primary

func has_save(slot: int = 1) -> bool:
    return load_slot(slot).ok

func _valid_slot(slot: int) -> bool:
    return slot >= SLOT_MIN and slot <= SLOT_MAX

func _read_save(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {"ok":false, "message":"Nenhum salvamento encontrado."}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return {"ok":false, "message":"Falha ao abrir o salvamento."}
    var json := JSON.new()
    var parse_error := json.parse(file.get_as_text())
    file.close()
    if parse_error != OK:
        return {"ok":false, "message":"Arquivo de salvamento inválido."}
    var parsed = json.data
    if typeof(parsed) != TYPE_DICTIONARY:
        return {"ok":false, "message":"Arquivo de salvamento inválido."}
    var version := int(parsed.get("save_version", 0))
    if version > SAVE_VERSION:
        return {"ok":false, "message":"Este salvamento foi criado por uma versão mais recente."}
    if version < 1:
        return {"ok":false, "message":"Versão de salvamento inválida ou não suportada."}
    return {"ok":true, "data":parsed, "message":"Salvamento carregado."}
