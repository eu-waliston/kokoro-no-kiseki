extends Control
## Menu principal e identidade visual da Etapa 01.
## Mantém a resolução lógica 640x360 e utiliza os sistemas existentes do jogo.

const MENU_ITEMS := [
    {"label": "Nova Jornada", "action": "new_game"},
    {"label": "Continuar", "action": "continue"},
    {"label": "Carregar Jogo", "action": "load"},
    {"label": "Configurações", "action": "settings"},
    {"label": "Galeria", "action": "gallery"},
    {"label": "Créditos", "action": "credits"}
]

const PANEL_BG := Color(0.025, 0.035, 0.065, 0.96)
const PANEL_BORDER := Color(0.78, 0.52, 0.48, 0.95)
const TEXT_MAIN := Color(0.96, 0.90, 0.82)
const TEXT_MUTED := Color(0.68, 0.73, 0.81)
const ACCENT := Color(1.0, 0.78, 0.61)

var game: Node
var page := "main"
var focus_index := 0
var focusables: Array[Control] = []
var content: VBoxContainer
var config := ConfigFile.new()
var master_volume := 0.8
var fullscreen := false

func _ready() -> void:
    game = get_parent()
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_PASS
    _load_settings()
    _build_page()

func _process(_delta: float) -> void:
    visible = game != null and game.has_method("_new_game") and str(game.get("mode")) == "title"

func _input(event: InputEvent) -> void:
    if not visible or not (event is InputEventKey):
        return
    var key_event := event as InputEventKey
    if not key_event.pressed or key_event.echo:
        return
    if key_event.keycode == KEY_UP or key_event.keycode == KEY_W:
        _move_focus(-1)
        get_viewport().set_input_as_handled()
    elif key_event.keycode == KEY_DOWN or key_event.keycode == KEY_S:
        _move_focus(1)
        get_viewport().set_input_as_handled()
    elif key_event.keycode == KEY_LEFT or key_event.keycode == KEY_RIGHT:
        _adjust_focused(-1 if key_event.keycode == KEY_LEFT else 1)
        get_viewport().set_input_as_handled()
    elif key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER or key_event.keycode == KEY_SPACE:
        _activate_focus()
        get_viewport().set_input_as_handled()
    elif key_event.keycode == KEY_ESCAPE and page != "main":
        _show_page("main")
        get_viewport().set_input_as_handled()

func _load_settings() -> void:
    config.load("user://settings.cfg")
    master_volume = float(config.get_value("audio", "master_volume", 0.8))
    fullscreen = bool(config.get_value("video", "fullscreen", false))
    var bus := AudioServer.get_bus_index("Master")
    if bus >= 0:
        AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(master_volume, 0.001)))
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func _save_settings() -> void:
    config.set_value("audio", "master_volume", master_volume)
    config.set_value("video", "fullscreen", fullscreen)
    config.save("user://settings.cfg")

func _build_page() -> void:
    for child in get_children():
        child.queue_free()
    focusables.clear()
    focus_index = 0

    var shade := ColorRect.new()
    # O cenário do título já é desenhado por Main._draw_title().
    # Não aplicar uma camada escura sobre a arte na página principal.
    shade.color = Color(0.008, 0.012, 0.025, 0.30)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    shade.visible = page != "main"
    add_child(shade)

    if page == "main":
        _build_title_page()
        return

    var panel := PanelContainer.new()
    panel.position = Vector2(64, 177)
    panel.size = Vector2(248, 174)
    panel.add_theme_stylebox_override("panel", _panel_style(PANEL_BG, PANEL_BORDER, 10))
    add_child(panel)

    content = VBoxContainer.new()
    content.add_theme_constant_override("separation", 4)
    panel.add_child(content)

    var heading := Label.new()
    heading.text = _page_heading()
    heading.add_theme_color_override("font_color", ACCENT)
    heading.add_theme_font_size_override("font_size", 12)
    content.add_child(heading)

    match page:
        "main":
            _build_main()
        "saves":
            _build_saves()
        "settings":
            _build_settings()
        "gallery":
            _build_gallery()
        "credits":
            _build_credits()

    var hint := Label.new()
    hint.text = "↑ ↓ navegar   ENTER selecionar   ESC voltar"
    hint.add_theme_color_override("font_color", TEXT_MUTED)
    hint.add_theme_font_size_override("font_size", 7)
    content.add_child(hint)

    var signature := Label.new()
    signature.text = "YAMATSUKUNI  •  ETAPA 01"
    signature.position = Vector2(438, 332)
    signature.add_theme_color_override("font_color", Color(0.86, 0.68, 0.68, 0.88))
    signature.add_theme_font_size_override("font_size", 8)
    add_child(signature)

    if not focusables.is_empty():
        focusables[0].grab_focus()

func _build_title_page() -> void:
    # Composição de tela cheia: identidade no centro e navegação discreta na base.
    var title_block := VBoxContainer.new()
    title_block.position = Vector2(70, 62)
    title_block.size = Vector2(500, 104)
    title_block.add_theme_constant_override("separation", 1)
    title_block.alignment = BoxContainer.ALIGNMENT_CENTER
    add_child(title_block)

    var japanese_title := Label.new()
    japanese_title.text = "心の奇跡"
    japanese_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    japanese_title.add_theme_color_override("font_color", Color(1.0, 0.84, 0.73))
    japanese_title.add_theme_font_size_override("font_size", 38)
    title_block.add_child(japanese_title)

    var roman_title := Label.new()
    roman_title.text = "K O K O R O   N O   K I S E K I"
    roman_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    roman_title.add_theme_color_override("font_color", TEXT_MAIN)
    roman_title.add_theme_font_size_override("font_size", 14)
    title_block.add_child(roman_title)

    var subtitle := Label.new()
    subtitle.text = "O MILAGRE DO CORAÇÃO"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_color_override("font_color", TEXT_MUTED)
    subtitle.add_theme_font_size_override("font_size", 8)
    title_block.add_child(subtitle)

    var menu := VBoxContainer.new()
    menu.position = Vector2(190, 190)
    menu.size = Vector2(260, 150)
    menu.add_theme_constant_override("separation", 2)
    add_child(menu)

    var icons := ["✦", "▶", "◇", "⚙", "❖", "i"]
    for i in range(MENU_ITEMS.size()):
        var item: Dictionary = MENU_ITEMS[i]
        _add_title_button("%s   %s" % [icons[i], str(item.label)], func(): _on_main_action(str(item.action)), menu)

    var hint := Label.new()
    hint.text = "↑  ↓  NAVEGAR      ENTER  CONFIRMAR"
    hint.position = Vector2(0, 337)
    hint.size = Vector2(640, 12)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", Color(0.68, 0.73, 0.81, 0.82))
    hint.add_theme_font_size_override("font_size", 7)
    add_child(hint)

    var signature := Label.new()
    signature.text = "YAMATSUKUNI  •  v0.2 SAKURA"
    signature.position = Vector2(0, 350)
    signature.size = Vector2(640, 9)
    signature.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    signature.add_theme_color_override("font_color", Color(0.75, 0.62, 0.68, 0.78))
    signature.add_theme_font_size_override("font_size", 6)
    add_child(signature)

    if not focusables.is_empty():
        focusables[0].grab_focus()

func _add_title_button(label: String, callback: Callable, parent: VBoxContainer) -> void:
    var button := Button.new()
    button.text = label
    button.alignment = HORIZONTAL_ALIGNMENT_CENTER
    button.focus_mode = Control.FOCUS_ALL
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.custom_minimum_size = Vector2(260, 22)
    button.add_theme_font_size_override("font_size", 9)
    button.add_theme_color_override("font_color", Color(0.83, 0.84, 0.88, 0.92))
    button.add_theme_color_override("font_hover_color", ACCENT)
    button.add_theme_color_override("font_pressed_color", ACCENT)
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.025, 0.035, 0.065, 0.18), Color(0.0, 0.0, 0.0, 0.0), 4))
    button.add_theme_stylebox_override("hover", _panel_style(Color(0.20, 0.085, 0.13, 0.72), Color(0.82, 0.52, 0.50, 0.78), 4))
    button.add_theme_stylebox_override("focus", _panel_style(Color(0.20, 0.085, 0.13, 0.72), ACCENT, 4))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.25, 0.10, 0.15, 0.88), ACCENT, 4))
    button.pressed.connect(callback)
    parent.add_child(button)
    focusables.append(button)
    button.focus_entered.connect(func(): focus_index = focusables.find(button))

func _page_heading() -> String:
    match page:
        "main": return "SUA JORNADA COMEÇA AQUI"
        "saves": return "ARQUIVOS DE JORNADA"
        "settings": return "CONFIGURAÇÕES"
        "gallery": return "MEMÓRIAS DE YAMATSUKUNI"
        "credits": return "CRÉDITOS"
    return "KOKORO NO KISEKI"

func _build_main() -> void:
    for item in MENU_ITEMS:
        _add_button(str(item.label), func(): _on_main_action(str(item.action)))

func _on_main_action(action: String) -> void:
    match action:
        "new_game":
            if game != null and game.has_method("_new_game"):
                game.call_deferred("_new_game")
        "continue":
            var latest_slot := _latest_save_slot()
            if latest_slot > 0:
                _load_slot(latest_slot)
            else:
                _show_page("saves")
        "load":
            _show_page("saves")
        "settings":
            _show_page("settings")
        "gallery":
            _show_page("gallery")
        "credits":
            _show_page("credits")

func _build_saves() -> void:
    for slot in range(1, 4):
        var label := "Slot %d  •  vazio" % slot
        if game.save_system.has_save(slot):
            var result: Dictionary = game.save_system.load_slot(slot)
            if result.ok:
                var data: Dictionary = result.data
                var map_name := str(data.get("map_id", "village")).capitalize()
                var saved_at := str(data.get("saved_at", "Salvamento disponível"))
                label = "Slot %d  •  %s  •  %s" % [slot, map_name, saved_at]
            else:
                label = "Slot %d  •  arquivo inválido" % slot
        _add_button(label, func(): _load_slot(slot))
    _add_button("Voltar", func(): _show_page("main"))

func _latest_save_slot() -> int:
    var latest_slot := 0
    var latest_time := ""
    for slot in range(1, 4):
        if not game.save_system.has_save(slot):
            continue
        var result: Dictionary = game.save_system.load_slot(slot)
        if not result.ok:
            continue
        var saved_at := str(result.data.get("saved_at", ""))
        if latest_slot == 0 or saved_at > latest_time:
            latest_slot = slot
            latest_time = saved_at
    return latest_slot

func _load_slot(slot: int) -> void:
    var result: Dictionary = game.save_system.load_slot(slot)
    if result.ok:
        game._restore_game(result.data)
        game.mode = "world"
        game._show_notice("Jornada carregada do slot %d." % slot)
    else:
        _show_page("saves")

func _build_settings() -> void:
    var volume_label := Label.new()
    volume_label.text = "Volume geral: %d%%" % roundi(master_volume * 100.0)
    volume_label.add_theme_color_override("font_color", TEXT_MAIN)
    volume_label.add_theme_font_size_override("font_size", 9)
    content.add_child(volume_label)

    var volume_slider := HSlider.new()
    volume_slider.min_value = 0.0
    volume_slider.max_value = 1.0
    volume_slider.step = 0.05
    volume_slider.value = master_volume
    volume_slider.custom_minimum_size = Vector2(205, 18)
    volume_slider.value_changed.connect(func(value: float):
        master_volume = value
        volume_label.text = "Volume geral: %d%%" % roundi(master_volume * 100.0)
        var bus := AudioServer.get_bus_index("Master")
        if bus >= 0:
            AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(master_volume, 0.001)))
        _save_settings()
    )
    content.add_child(volume_slider)
    focusables.append(volume_slider)
    volume_slider.focus_entered.connect(func(): focus_index = focusables.find(volume_slider))

    var fullscreen_toggle := CheckButton.new()
    fullscreen_toggle.text = "Tela cheia"
    fullscreen_toggle.button_pressed = fullscreen
    fullscreen_toggle.add_theme_color_override("font_color", TEXT_MAIN)
    fullscreen_toggle.toggled.connect(func(enabled: bool):
        fullscreen = enabled
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
        _save_settings()
    )
    content.add_child(fullscreen_toggle)
    focusables.append(fullscreen_toggle)
    fullscreen_toggle.focus_entered.connect(func(): focus_index = focusables.find(fullscreen_toggle))

    var effects_toggle := CheckButton.new()
    effects_toggle.text = "Efeitos visuais"
    effects_toggle.button_pressed = game.effects_enabled
    effects_toggle.add_theme_color_override("font_color", TEXT_MAIN)
    effects_toggle.toggled.connect(func(enabled: bool): game.effects_enabled = enabled)
    content.add_child(effects_toggle)
    focusables.append(effects_toggle)
    effects_toggle.focus_entered.connect(func(): focus_index = focusables.find(effects_toggle))

    _add_button("Voltar", func(): _show_page("main"))

func _build_gallery() -> void:
    _add_info("Sakura • A vila sob as flores", TEXT_MAIN)
    _add_info("Floresta dos Espíritos • O primeiro fragmento", TEXT_MUTED)
    _add_info("Santuário Antigo • O selo desperto", TEXT_MUTED)
    _add_info("Novas memórias serão reveladas conforme a jornada avançar.", TEXT_MUTED)
    _add_button("Voltar", func(): _show_page("main"))

func _build_credits() -> void:
    _add_info("KOKORO NO KISEKI  •  心の奇跡", ACCENT)
    _add_info("Conceito, narrativa e desenvolvimento", TEXT_MAIN)
    _add_info("Projeto independente • Godot Engine", TEXT_MUTED)
    _add_info("Arte e trilha: produção original do projeto", TEXT_MUTED)
    _add_button("Voltar", func(): _show_page("main"))

func _add_info(value: String, color: Color) -> void:
    var label := Label.new()
    label.text = value
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_color_override("font_color", color)
    label.add_theme_font_size_override("font_size", 8)
    content.add_child(label)

func _add_button(label: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = label
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.custom_minimum_size = Vector2(216, 20)
    button.add_theme_font_size_override("font_size", 9)
    button.add_theme_color_override("font_color", TEXT_MAIN)
    button.add_theme_color_override("font_hover_color", ACCENT)
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.075, 0.11, 0.75), Color(0.25, 0.22, 0.27, 0.6), 4))
    button.add_theme_stylebox_override("hover", _panel_style(Color(0.24, 0.10, 0.15, 0.98), PANEL_BORDER, 4))
    button.add_theme_stylebox_override("focus", _panel_style(Color(0.24, 0.10, 0.15, 0.98), ACCENT, 4))
    button.pressed.connect(callback)
    content.add_child(button)
    focusables.append(button)
    button.focus_entered.connect(func(): focus_index = focusables.find(button))

func _panel_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.content_margin_left = 8
    style.content_margin_right = 8
    style.content_margin_top = 5
    style.content_margin_bottom = 5
    return style

func _show_page(next_page: String) -> void:
    page = next_page
    _build_page()

func _move_focus(direction: int) -> void:
    if focusables.is_empty():
        return
    focus_index = posmod(focus_index + direction, focusables.size())
    focusables[focus_index].grab_focus()

func _adjust_focused(direction: int) -> void:
    var focused := get_viewport().gui_get_focus_owner()
    if focused is HSlider:
        var slider := focused as HSlider
        slider.value = clampf(slider.value + slider.step * direction, slider.min_value, slider.max_value)
    elif focused is CheckButton:
        var toggle := focused as CheckButton
        toggle.button_pressed = not toggle.button_pressed
        toggle.toggled.emit(toggle.button_pressed)

func _activate_focus() -> void:
    if focusables.is_empty():
        return
    var focused := get_viewport().gui_get_focus_owner()
    if focused is Button:
        (focused as Button).emit_signal("pressed")
    elif focused is CheckButton:
        var toggle := focused as CheckButton
        toggle.button_pressed = not toggle.button_pressed
        toggle.toggled.emit(toggle.button_pressed)
    elif focused is HSlider:
        var slider := focused as HSlider
        slider.value = minf(slider.max_value, slider.value + slider.step)
