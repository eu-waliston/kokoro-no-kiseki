extends Node2D

const Database = preload("res://scripts/data/game_database.gd")

const InventoryScript = preload("res://scripts/systems/inventory_system.gd")
const QuestScript = preload("res://scripts/systems/quest_system.gd")
const CombatScript = preload("res://scripts/systems/combat_system.gd")
const SaveScript = preload("res://scripts/systems/save_system.gd")
const WorldMapScript = preload("res://scripts/systems/world_map_system.gd")
const WorldEventScript = preload("res://scripts/systems/world_event_system.gd")
const ChapterScript = preload("res://scripts/systems/chapter_system.gd")
const TransitionScript = preload("res://scripts/systems/world_transition_system.gd")
const VisualFX = preload("res://scripts/visual/visual_fx.gd")
const CharacterSprite = preload("res://scripts/visual/character_sprite.gd")
const BestiaryScript = preload("res://scripts/systems/bestiary_system.gd")
const CampScript = preload("res://scripts/systems/camp_system.gd")
const AudioScript = preload("res://scripts/systems/audio_system.gd")

const WORLD_SPEED := 118.0
const RUN_MULTIPLIER := 1.5
const ACCELERATION := 900.0
const TEXT_SPEED := 55.0
const VIEW_SIZE := Vector2(640, 360)

var inventory
var quests
var combat
var save_system
var world_maps
var world_events
var chapter_system
var transition_system
var bestiary
var camp_system
var audio_system
var bestiary_ids: Array = []
var party: Array = []
var mode := "title"
var menu_page := "pause"
var menu_index := 0
var world_map_index := 0
var title_index := 0
var selected_save_slot := 1
var combat_index := 0
var sub_index := 0
var target_index := 0
var map_id := "village"
var player_pos := Vector2(320, 245)
var player_facing := "down"
var dialogue_lines: Array[String] = []
var dialogue_index := 0
var dialogue_event := ""
var notice := ""
var notice_timer := 0.0
var encounter_cooldown := 3.0
var encounter_roll_timer := 0.0
var play_time := 0.0
var quest_stage := 0
var crystal_found := false
var boss_defeated := false
var nami_recruited := false
var chapter2_stage := 0
var aomi_seal_open := false
var ryujin_defeated := false
var raiden_recruited := false
var yume_recruited := false
var side_quest_started := false
var collected_herbs: Array[Vector2] = [Vector2(135, 86), Vector2(270, 245), Vector2(500, 80)]
var shop_stock: Array = []
var selected_shop_item := 0
var battle_reward := {}
var player_sprite: Texture2D
var sheets: Dictionary = {}
var props: Dictionary = {}
var player_is_moving := false
var player_animation_time := 0.0
var textures: Dictionary = {}
var backgrounds: Dictionary = {}
var current_music := ""
var visual_time := 0.0
var velocity := Vector2.ZERO
var dialogue_reveal := 0.0
var combat_fx: Array = []
var shake_time := 0.0
var effects_enabled := true
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    inventory = InventoryScript.new()
    quests = QuestScript.new()
    bestiary = BestiaryScript.new()
    camp_system = CampScript.new()
    combat = CombatScript.new()
    save_system = SaveScript.new()
    world_maps = WorldMapScript.new()
    world_events = WorldEventScript.new()
    chapter_system = ChapterScript.new()
    transition_system = TransitionScript.new()
    add_child(transition_system)
    var map_result: Dictionary = world_maps.load_catalog()
    if not map_result.ok:
        push_warning(str(map_result.message))
    _load_assets()
    audio_system = AudioScript.new()
    add_child(audio_system)
    _play_music("title")
    queue_redraw()

func _load_assets() -> void:
    for map_key in ["village", "forest", "shrine", "mizuhama", "aomi_caves", "undersea_shrine", "midori_grove", "midori_roots", "shiro_peak", "shiro_observatory", "kuro_wastes", "kuro_abyss"]:
        var background_path: String = world_maps.get_background_path(map_key)
        if not background_path.is_empty():
            backgrounds[map_key] = load(background_path)
    for sprite_id in ["akira", "hikari", "raiden", "yume", "oni", "wisp", "guardian", "elder", "merchant"]:
        textures[sprite_id] = load("res://assets/sprites/%s.png" % sprite_id)
    for sprite_id in ["akira", "hikari", "raiden", "yume", "elder", "merchant"]:
        var path := "res://assets/sprites/%s_directional.png" % sprite_id
        if ResourceLoader.exists(path):
            sheets[sprite_id] = load(path)

    var index = JSON.parse_string(FileAccess.get_file_as_string("res://assets/props/index.json"))
    if index is Dictionary:
        for id in index:
            props[id] = []
            for p in index[id]:
                props[id].append({"tex": load("res://assets/props/" + p[0]), "pos": Vector2(p[1], p[2]), "y": float(p[3])})

func _process(delta: float) -> void:
    visual_time += delta
    dialogue_reveal += delta * TEXT_SPEED
    shake_time = maxf(0.0, shake_time - delta)
    for fx in combat_fx:
        fx.age += delta
    combat_fx = combat_fx.filter(func(fx): return fx.age < 0.9)
    if notice_timer > 0.0:
        notice_timer -= delta
        if notice_timer <= 0.0:
            notice = ""
    if mode == "world":
        play_time += delta
        encounter_cooldown = max(0.0, encounter_cooldown - delta)
        _update_world(delta)
    else:
        player_is_moving = false
        velocity = Vector2.ZERO
    queue_redraw()

func _update_world(delta: float) -> void:
    player_is_moving = false
    if transition_system.is_active():
        velocity = Vector2.ZERO
        return
    var direction := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): direction.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): direction.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): direction.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): direction.y += 1.0
    var running := Input.is_key_pressed(KEY_SHIFT)
    if direction != Vector2.ZERO:
        direction = direction.normalized()
        if abs(direction.x) > abs(direction.y):
            player_facing = "right" if direction.x > 0 else "left"
        else:
            player_facing = "down" if direction.y > 0 else "up"
    var target_velocity := direction * WORLD_SPEED * (RUN_MULTIPLIER if running else 1.0)
    velocity = velocity.move_toward(target_velocity, ACCELERATION * delta)
    var before := player_pos
    # Um eixo por vez: o personagem desliza junto aos obstáculos em vez de travar.
    var step_x := Vector2(velocity.x * delta, 0)
    var step_y := Vector2(0, velocity.y * delta)
    if not _is_blocked(player_pos + step_x):
        player_pos += step_x
    else:
        velocity.x = 0.0
    if not _is_blocked(player_pos + step_y):
        player_pos += step_y
    else:
        velocity.y = 0.0
    var moved := player_pos.distance_to(before)
    if moved > 0.01:
        player_is_moving = true
        player_animation_time += moved / WORLD_SPEED  # animação segue a velocidade real
        _check_portals()
        _check_encounters()
    else:
        player_animation_time = 0.0

func _is_blocked(pos: Vector2) -> bool:
    if pos.x < 12 or pos.x > 628 or pos.y < 25 or pos.y > 344:
        return true
    # O personagem ocupa uma área nos pés, não apenas um ponto.
    var feet := Rect2(pos.x - 8, pos.y - 8, 16, 10)
    for area in world_maps.get_obstacles(map_id):
        if area.intersects(feet):
            return true
    for npc in _get_npcs():
        if Rect2(npc.pos.x - 14, npc.pos.y - 10, 28, 12).intersects(feet):
            return true
    return false

func _check_portals() -> void:
    var portal: Dictionary = world_maps.find_portal(map_id, player_pos, _world_flags())
    if portal.is_empty():
        return
    if bool(portal.get("blocked", false)):
        player_pos.x = 600.0 if player_pos.x > 320.0 else 20.0
        _show_notice(str(portal.get("message", "O caminho está fechado.")))
        return
    var destination := str(portal.get("target", ""))
    if world_maps.has_map(destination):
        _change_map(destination, portal.get("spawn", Vector2(32, 180)))

func _world_flags() -> Dictionary:
    return {
        "crystal_found": crystal_found,
        "chapter3_ready": inventory.count("midori_seed") >= 3,
        "chapter4_ready": inventory.count("shiro_bell") >= 3,
        "chapter5_ready": inventory.count("kuro_memory") >= 3,
        "boss_defeated": boss_defeated,
        "raiden_not_recruited": not raiden_recruited,
        "quest_stage": quest_stage,
        "map_id": map_id,
        "aomi_seal_open": aomi_seal_open,
        "chapter2_stage": chapter2_stage
    }

func _change_map(new_map: String, spawn: Vector2) -> void:
    if not world_maps.has_map(new_map):
        _show_notice("Mapa indisponível: %s" % new_map)
        return
    transition_system.play(func(): _apply_map_change(new_map, spawn))

func _apply_map_change(new_map: String, spawn: Vector2) -> void:
    map_id = new_map
    player_pos = spawn
    velocity = Vector2.ZERO
    encounter_cooldown = 2.5
    encounter_roll_timer = 0.0
    var track: String = world_maps.get_music(map_id, _world_flags())
    if effects_enabled:
        audio_system.play_sfx("transition")
    _play_music(track)

func _check_encounters() -> void:
    if mode != "world" or transition_system.is_active():
        return
    if map_id == "shrine":
        if player_pos.x > 525 and world_events.can_trigger("shrine_guardian", _world_flags()):
            start_battle(["guardian"], true)
        return
    if map_id == "undersea_shrine":
        if player_pos.x > 525 and not ryujin_defeated:
            start_battle(["ryujin"], true)
        elif encounter_cooldown <= 0.0 and player_pos.distance_to(Vector2(320, 180)) > 90.0:
            encounter_roll_timer += get_process_delta_time()
            if encounter_roll_timer >= 2.0:
                encounter_roll_timer = 0.0
                if rng.randf() < 0.16:
                    start_battle(["tide_wisp", "coral_oni"] if rng.randf() < 0.5 else ["tide_wisp"])
        return
    if map_id == "aomi_caves" and encounter_cooldown <= 0.0:
        encounter_roll_timer += get_process_delta_time()
        if encounter_roll_timer >= 2.4:
            encounter_roll_timer = 0.0
            if rng.randf() < 0.18:
                start_battle(["coral_oni"] if rng.randf() < 0.55 else ["tide_wisp", "tide_wisp"])
        return
    if map_id == "midori_roots":
        if player_pos.x > 525 and quests.quests.get("chapter_03_midori", {}).get("status", "") != "completed":
            start_battle(["midori_guardian"], true)
        elif encounter_cooldown <= 0.0 and rng.randf() < 0.10:
            start_battle(["kodama_wraith", "root_oni"])
        return
    if map_id == "shiro_observatory":
        if player_pos.x > 525 and quests.quests.get("chapter_04_shiro", {}).get("status", "") != "completed":
            start_battle(["shiro_guardian"], true)
        elif encounter_cooldown <= 0.0 and rng.randf() < 0.12:
            start_battle(["celestial_tengu", "shiro_sentinel"])
        return
    if map_id == "kuro_abyss":
        if player_pos.x > 525 and quests.quests.get("chapter_05_kuro", {}).get("status", "") != "completed":
            start_battle(["kage_no_kami"], true)
        elif encounter_cooldown <= 0.0 and rng.randf() < 0.14:
            start_battle(["forgotten_wraith", "abyss_oni"])
        return
    if map_id != "forest" or encounter_cooldown > 0.0 or quest_stage < 1:
        return
    encounter_roll_timer += get_process_delta_time()
    if encounter_roll_timer < 1.6:
        return
    encounter_roll_timer = 0.0
    if rng.randf() < 0.22:
        encounter_cooldown = 10.0
        var group := ["wisp", "oni"] if rng.randf() < 0.55 else ["oni"]
        start_battle(group)

func _play_music(track: String) -> void:
    if current_music == track or audio_system == null:
        return
    var themes := {
        "title":"title", "village":"village", "forest":"forest",
        "shrine":"shrine", "battle":"battle", "boss":"boss",
        "mizuhama":"mizuhama", "aomi":"aomi", "undersea_boss":"boss",
        "undersea":"undersea", "midori":"midori", "shiro":"shiro",
        "kuro":"kuro", "ending":"ending"
    }
    if not themes.has(track):
        return
    audio_system.set_theme(str(themes[track]))
    current_music = track

func _unhandled_input(event: InputEvent) -> void:
    if not (event is InputEventKey):
        return
    var key_event := event as InputEventKey
    if not key_event.pressed or key_event.echo:
        return
    var key := key_event.keycode
    match mode:
        "title": _handle_title_input(key)
        "world": _handle_world_input(key)
        "world_map": _handle_world_map_input(key)
        "dialogue": _handle_dialogue_input(key)
        "menu": _handle_menu_input(key)
        "combat": _handle_combat_input(key)
        "combat_end":
            if key == KEY_ENTER or key == KEY_SPACE:
                _finish_battle()
        "shop": _handle_shop_input(key)
        "ending", "credits":
            if key == KEY_ENTER or key == KEY_SPACE:
                mode = "title"
                title_index = 0
        "game_over":
            if key == KEY_ENTER or key == KEY_SPACE:
                _recover_party()
                _change_map("village", Vector2(320, 245))
                mode = "world"
                _show_notice("O grupo foi resgatado. O progresso permanece.")
    queue_redraw()

func _handle_title_input(key: int) -> void:
    if key == KEY_UP or key == KEY_W:
        title_index = max(0, title_index - 1)
    elif key == KEY_DOWN or key == KEY_S:
        title_index = min(2, title_index + 1)
    elif key == KEY_ENTER or key == KEY_SPACE:
        if title_index == 0:
            _new_game()
        elif title_index == 1:
            var loaded: Dictionary = save_system.load_slot(1)
            if loaded.ok:
                _restore_game(loaded.data)
                mode = "world"
                _show_notice("Campanha carregada.")
            else:
                _show_notice(loaded.message)
        else:
            mode = "credits"

func _new_game() -> void:
    party = Database.starting_party()
    world_events = WorldEventScript.new()
    chapter_system = ChapterScript.new()
    chapter_system.start_new_campaign()
    inventory = InventoryScript.new()
    inventory.gold = 80
    inventory.add("healing_potion", 3)
    inventory.add("spirit_herb", 2)
    quests = QuestScript.new()
    bestiary = BestiaryScript.new()
    camp_system = CampScript.new()
    combat = CombatScript.new()
    map_id = "village"
    player_pos = Vector2(320, 245)
    quest_stage = 0
    crystal_found = false
    boss_defeated = false
    raiden_recruited = false
    yume_recruited = false
    side_quest_started = false
    nami_recruited = false
    chapter2_stage = 0
    aomi_seal_open = false
    ryujin_defeated = false
    collected_herbs = [Vector2(135, 86), Vector2(270, 245), Vector2(500, 80)]
    play_time = 0.0
    _change_map("village", player_pos)
    mode = "world"
    _start_dialogue([
        "Yamatsukuni, uma terra onde o mundo dos vivos toca o mundo dos espíritos.",
        "Há séculos, cinco cristais mantêm essa fronteira em equilíbrio.",
        "Mas, nesta noite, algo antigo voltou a se mover..."
    ], "intro")

func _handle_world_input(key: int) -> void:
    match key:
        KEY_E, KEY_ENTER, KEY_SPACE:
            _interact_world()
        KEY_ESCAPE:
            mode = "menu"
            menu_page = "pause"
            menu_index = 0
        KEY_I:
            mode = "menu"
            menu_page = "inventory"
            menu_index = 0
        KEY_M:
            mode = "world_map"
            world_map_index = _world_map_current_index()
        KEY_Q:
            mode = "menu"
            menu_page = "quests"
            menu_index = 0
        KEY_B:
            mode = "menu"
            menu_page = "bestiary"
            bestiary_ids = bestiary.records.keys()
            bestiary_ids.sort()
            menu_index = 0
        KEY_G:
            if camp_system.find_site(map_id, player_pos):
                var rest_result: Dictionary = camp_system.rest(party, inventory.gold)
                if rest_result.ok:
                    inventory.gold = int(rest_result.gold)
                _show_notice(str(rest_result.message))
            else:
                _show_notice("Não há um local seguro para acampar por perto.")
        KEY_C:
            mode = "menu"
            menu_page = "party"
            menu_index = 0
        KEY_F5:
            _save_game()
        KEY_F9:
            var loaded: Dictionary = save_system.load_slot(1)
            if loaded.ok:
                _restore_game(loaded.data)
                mode = "world"
                _show_notice("Campanha carregada.")
            else:
                _show_notice(loaded.message)

const WORLD_DESTINATIONS := [
    {"id":"sakura","name":"Sakura","subtitle":"Reino do Despertar","map":"village","chapter":"","pos":Vector2(105,178),"color":Color(0.96,0.66,0.72)},
    {"id":"mizuhama","name":"Mizuhama","subtitle":"Reino das Marés","map":"mizuhama","chapter":"chapter_02_tides","pos":Vector2(245,92),"color":Color(0.40,0.78,0.94)},
    {"id":"midori","name":"Midori","subtitle":"Reino das Raízes","map":"midori_grove","chapter":"chapter_03_midori","pos":Vector2(380,155),"color":Color(0.45,0.84,0.52)},
    {"id":"shiro","name":"Shiro","subtitle":"Reino Celestial","map":"shiro_peak","chapter":"chapter_04_shiro","pos":Vector2(500,78),"color":Color(0.76,0.84,1.0)},
    {"id":"kuro","name":"Kuro","subtitle":"Reino Esquecido","map":"kuro_wastes","chapter":"chapter_05_kuro","pos":Vector2(520,260),"color":Color(0.75,0.52,0.88)}
]

func _world_map_current_index() -> int:
    for i in range(WORLD_DESTINATIONS.size()):
        var destination: Dictionary = WORLD_DESTINATIONS[i]
        if map_id == str(destination.map) or (str(destination.id) == "mizuhama" and map_id in ["aomi_caves", "undersea_shrine"]) or (str(destination.id) == "midori" and map_id == "midori_roots") or (str(destination.id) == "shiro" and map_id == "shiro_observatory") or (str(destination.id) == "kuro" and map_id == "kuro_abyss"):
            return i
    return 0

func _world_region_unlocked(destination: Dictionary) -> bool:
    var chapter_id := str(destination.get("chapter", ""))
    if chapter_id.is_empty():
        return true
    var quest: Dictionary = quests.quests.get(chapter_id, {})
    return str(quest.get("status", "locked")) in ["available", "active", "completed"] or chapter_system.current_id == chapter_id

func _handle_world_map_input(key: int) -> void:
    if key == KEY_ESCAPE or key == KEY_M:
        mode = "world"
    elif key == KEY_LEFT or key == KEY_A or key == KEY_UP or key == KEY_W:
        world_map_index = posmod(world_map_index - 1, WORLD_DESTINATIONS.size())
    elif key == KEY_RIGHT or key == KEY_D or key == KEY_DOWN or key == KEY_S:
        world_map_index = posmod(world_map_index + 1, WORLD_DESTINATIONS.size())
    elif key == KEY_ENTER or key == KEY_SPACE:
        var destination: Dictionary = WORLD_DESTINATIONS[world_map_index]
        if not _world_region_unlocked(destination):
            _show_notice("Este reino ainda não foi revelado pelas missões.")
            return
        var target := str(destination.map)
        if target == map_id:
            mode = "world"
            return
        _change_map(target, Vector2(320, 245) if target == "village" else Vector2(48, 180))
        mode = "world"
        _show_notice("Viagem iniciada: %s." % str(destination.name))

func _draw_world_map() -> void:
    draw_rect(Rect2(0, 0, 640, 360), Color(0.025, 0.045, 0.085), true)
    for y in range(0, 360, 24):
        draw_line(Vector2(0, y), Vector2(640, y + 18), Color(0.22, 0.42, 0.52, 0.10), 1.0)
    _text(Vector2(24, 28), "YAMATSUKUNI", 19, Color(0.96, 0.84, 0.66))
    _text(Vector2(25, 46), "MAPA-MÚNDI  •  ROTAS ENTRE OS CINCO REINOS", 8, Color(0.65, 0.78, 0.86))
    var route_points := PackedVector2Array()
    for destination in WORLD_DESTINATIONS:
        route_points.append(destination.pos)
    for i in range(route_points.size() - 1):
        draw_line(route_points[i], route_points[i + 1], Color(0.66, 0.70, 0.67, 0.42), 2.0)
        var mid := (route_points[i] + route_points[i + 1]) * 0.5
        draw_circle(mid, 2.0, Color(0.95, 0.80, 0.55, 0.65))
    for i in range(WORLD_DESTINATIONS.size()):
        var destination: Dictionary = WORLD_DESTINATIONS[i]
        var unlocked := _world_region_unlocked(destination)
        var point: Vector2 = destination.pos
        var color: Color = destination.color if unlocked else Color(0.28, 0.32, 0.40)
        var selected := i == world_map_index
        draw_circle(point, 34 if selected else 27, Color(color.r, color.g, color.b, 0.10))
        draw_circle(point, 23 if selected else 18, Color(0.025, 0.055, 0.09, 0.95))
        draw_arc(point, 22 if selected else 18, 0.0, TAU, 40, color, 2.0 if selected else 1.0)
        if not unlocked:
            draw_line(point + Vector2(-5, -5), point + Vector2(5, 5), color, 2.0)
            draw_line(point + Vector2(5, -5), point + Vector2(-5, 5), color, 2.0)
        else:
            draw_circle(point, 5, color)
            draw_circle(point, 2, Color(1.0, 0.95, 0.82))
        _text(point + Vector2(-26, 42), str(destination.name), 9, color)
    var selected_destination: Dictionary = WORLD_DESTINATIONS[world_map_index]
    var unlocked_selected := _world_region_unlocked(selected_destination)
    _panel(Rect2(18, 286, 604, 54), Color(0.025, 0.045, 0.08, 0.96), Color(0.66, 0.58, 0.43))
    _text(Vector2(30, 304), str(selected_destination.name) + "  •  " + str(selected_destination.subtitle), 10, selected_destination.color)
    _text(Vector2(30, 322), "ENTER: viajar" if unlocked_selected else "REGIÃO SELADA  •  avance nas missões para revelar esta rota", 8, Color(0.84, 0.86, 0.90))
    _text(Vector2(30, 350), "A/D ou SETAS: selecionar     M/ESC: voltar", 8, Color(0.66, 0.74, 0.82))

func _interact_world() -> void:
    if map_id == "midori_grove" and _interact_midori_grove():
        return
    elif map_id == "shiro_peak" and _interact_shiro_peak():
        return
    elif map_id == "kuro_wastes" and _interact_kuro_wastes():
        return
    if map_id == "aomi_caves" and player_pos.distance_to(Vector2(320, 180)) < 42.0 and not aomi_seal_open:
        _start_dialogue([
            "Runas antigas cercam uma concha negra. A inscrição fala de uma maré que só responde a quem protege o oceano.",
            "Nami reconhece o selo: é a chave que mantém fechado o caminho para o santuário submerso.",
            "A água se ilumina. O selo de Aomi foi desfeito."
        ], "aomi_seal")
        return
    if map_id == "forest":
        for i in range(collected_herbs.size()):
            if player_pos.distance_to(collected_herbs[i]) < 27:
                if inventory.add("sacred_herb"):
                    collected_herbs.remove_at(i)
                    quests.add_progress("sacred_herbs", 1)
                    _show_notice("Erva Sagrada coletada (%d/3)." % inventory.count("sacred_herb"))
                else:
                    _show_notice("Inventário cheio.")
                return
        if player_pos.distance_to(Vector2(492, 83)) < 42 and world_events.can_trigger("forest_crystal", _world_flags()):
            _start_dialogue([
                "Um fragmento rubro pulsa entre as raízes de uma árvore antiga.",
                "Ao tocá-lo, Akira ouve uma voz: 'O primeiro selo despertou. Procure o santuário.'",
                "O caminho a leste se abriu. Algo está esperando do outro lado."
            ], "crystal_found")
            return
    var npc := _nearest_npc()
    if npc.is_empty():
        _show_notice("Não há nada para interagir aqui.")
        return
    _interact_npc(str(npc.id))

func _interact_midori_grove() -> bool:
    var points := [Vector2(135, 95), Vector2(500, 155), Vector2(320, 235)]
    for point in points:
        if player_pos.distance_to(point) < 28.0 and inventory.count("midori_seed") < 3:
            if inventory.add("midori_seed"):
                quests.add_progress("chapter_03_midori", 1)
                _show_notice("Semente de Midori recuperada (%d/3)." % inventory.count("midori_seed"))
            else:
                _show_notice("Inventário cheio.")
            return true
    return false

func _interact_shiro_peak() -> bool:
    var points := [Vector2(120, 180), Vector2(320, 85), Vector2(520, 180)]
    for point in points:
        if player_pos.distance_to(point) < 28.0 and inventory.count("shiro_bell") < 3:
            if inventory.add("shiro_bell"):
                quests.add_progress("chapter_04_shiro", 1)
                _show_notice("Sino Celestial recuperado (%d/3)." % inventory.count("shiro_bell"))
            else:
                _show_notice("Inventário cheio.")
            return true
    return false

func _interact_kuro_wastes() -> bool:
    var points := [Vector2(125, 180), Vector2(320, 90), Vector2(510, 180)]
    for point in points:
        if player_pos.distance_to(point) < 28.0 and inventory.count("kuro_memory") < 3:
            if inventory.add("kuro_memory"):
                quests.add_progress("chapter_05_kuro", 1)
                _show_notice("Memória recuperada (%d/3)." % inventory.count("kuro_memory"))
            else:
                _show_notice("Inventário cheio.")
            return true
    return false

func _nearest_npc() -> Dictionary:
    var npcs := _get_npcs()
    var nearest := {}
    var best := 38.0
    for npc in npcs:
        var distance := player_pos.distance_to(npc.pos)
        if distance < best:
            best = distance
            nearest = npc
    return nearest

func _get_npcs() -> Array:
    return world_maps.get_npcs(map_id, _world_flags())

func _has_party_member(character_id: String) -> bool:
    for member in party:
        if str(member.get("id", "")) == character_id:
            return true
    return false

func _interact_npc(npc_id: String) -> void:
    match npc_id:
        "hikari":
            if quest_stage == 0 and world_events.can_trigger("village_hikari_intro", _world_flags()):
                _start_dialogue([
                    "Akira... você também sentiu aquela presença? O cristal do santuário está enfraquecendo.",
                    "Os espíritos estão inquietos. Precisamos investigar o fragmento que apareceu na floresta.",
                    "Não vou deixar você enfrentar isso sozinho. Minha energia espiritual pode ajudar."
                ], "hikari_intro")
            elif quest_stage == 2 and boss_defeated and chapter2_stage == 0:
                _start_dialogue([
                    "O guardião foi purificado, mas o cristal revelou uma visão: o oceano está perdendo sua proteção.",
                    "Em Mizuhama, as marés recuaram e pescadores desapareceram. A origem parece estar sob um santuário esquecido.",
                    "Partiremos para o Porto de Mizuhama. Precisamos encontrar alguém que conheça as correntes antigas."
                ], "chapter2_launch")
            else:
                _start_dialogue(["Os cristais estão conectados. Precisamos entender o que os está corrompendo.", "A floresta ainda guarda respostas, Akira."], "none")
        "elder":
            if not side_quest_started:
                _start_dialogue([
                    "Viajantes, a floresta está tomada por espíritos inquietos.",
                    "Preciso de três Ervas Sagradas para preparar um remédio para os moradores feridos.",
                    "Tragam-nas até mim e a vila reconhecerá sua ajuda."
                ], "elder_start")
            elif inventory.count("sacred_herb") >= 3:
                _start_dialogue(["Vocês encontraram as três ervas! A vila agradece. Aceitem esta recompensa.", "Uma pequena raposa espiritual apareceu perto do santuário. Talvez ela queira acompanhá-los."], "elder_reward")
            else:
                _start_dialogue(["Ainda precisamos de três Ervas Sagradas. Vocês encontraram %d." % inventory.count("sacred_herb")], "none")
        "merchant":
            mode = "shop"
            shop_stock = Database.shop_stock()
            selected_shop_item = 0
        "nami":
            if ryujin_defeated and chapter_system.current_id == "chapter_02":
                _start_dialogue(["O segundo cristal despertou, mas uma voz antiga chama do Bosque de Midori.", "As raízes estão adoecendo. Se o terceiro cristal cair, a fronteira espiritual ficará vulnerável."], "chapter3_launch")
            elif not nami_recruited:
                _start_dialogue([
                    "Meu nome é Nami. Sou guardiã das correntes de Mizuhama. As marés começaram a recuar sem motivo, e os pescadores desapareceram.",
                    "As Grutas de Aomi escondem a origem dessa perturbação. Posso guiá-los, mas não enfrentarei aquilo sozinha.",
                    "Se vamos até o santuário, lutarei ao lado de vocês."
                ], "nami_recruit")
            else:
                _start_dialogue(["As correntes estão inquietas. O chamado vem das profundezas."], "none")
        "sora":
            if quests.quests.get("chapter_03_midori", {}).get("status", "") == "completed":
                _start_dialogue(["O Cristal Midori despertou. As Montanhas Celestiais revelarão a verdade que os guardiões esconderam."], "chapter4_launch")
            elif not _has_party_member("sora"):
                _start_dialogue(["Sou Sora, guardião do Bosque de Midori. As raízes perderam sua memória e os espíritos estão se voltando uns contra os outros.", "Encontrem as três sementes antigas. Eu os guiarei até a Raiz Ancestral."], "sora_recruit")
            else:
                _start_dialogue(["A floresta se lembra de cada passo. As sementes apontam o caminho para a dungeon."], "none")
        "ren":
            if quests.quests.get("chapter_04_shiro", {}).get("status", "") == "completed":
                _start_dialogue(["O Cristal Shiro mostrou a verdade. A última resposta está nas Terras Esquecidas."], "chapter5_launch")
            elif not _has_party_member("ren"):
                _start_dialogue(["Sou Ren, monge do último observatório. O Cristal Shiro guarda a verdade sobre os cinco guardiões.", "Acompanhem-me. Não permitirei que a história seja apagada novamente."], "ren_recruit")
            else:
                _start_dialogue(["Os sinos celestes precisam ressoar juntos. Só então o observatório se abrirá."], "none")
        "mio":
            if not _has_party_member("mio"):
                _start_dialogue(["Meu nome é Mio... ou era. As Terras Esquecidas levaram quase tudo que eu fui.", "Se recuperarem três fragmentos de memória, lembrarei como alcançar o coração do abismo."], "mio_recruit")
            else:
                _start_dialogue(["Kage-no-Kami não é apenas uma sombra. Há uma história inteira escondida dentro dele."], "none")
        "harbormaster":
            _interact_harbormaster()
        "raiden":
            _start_dialogue([
                "Finalmente alguém abriu a cela. Sou Raiden, ronin sem clã.",
                "O guardião corrompeu este santuário. Vou lutar ao lado de vocês até que isso termine."
            ], "raiden_recruit")

func _interact_harbormaster() -> void:
    if chapter2_stage == 0:
        _start_dialogue(["Desde a última lua, o mar recuou e deixou à mostra a entrada das Grutas de Aomi.", "Ninguém que entrou voltou. A jovem Nami conhece os antigos caminhos das marés."], "none")
    elif quests.quests.get("sea_echoes", {}).get("status", "locked") == "locked":
        _start_dialogue(["Os espíritos marinhos estão atacando os barcos. Derrotem três deles e poderemos voltar a pescar.", "Tragam notícias quando a arrebentação estiver tranquila."], "sea_echoes_start")
    elif quests.quests.get("sea_echoes", {}).get("status", "") == "active":
        if int(quests.quests["sea_echoes"].get("progress", 0)) >= 3:
            _start_dialogue(["As águas estão mais calmas! Aceitem esta lança, forjada pelos antigos guardiões do porto."], "sea_echoes_reward")
        else:
            _start_dialogue(["Ainda há espíritos rondando os barcos. Vocês derrotaram %d de 3." % int(quests.quests["sea_echoes"].get("progress", 0))], "none")
    elif quests.quests.get("coral_memory", {}).get("status", "locked") == "locked":
        _start_dialogue(["Nami contou sobre fragmentos de coral que guardam memórias do santuário.", "Recuperem dois nas Grutas de Aomi. Os antigos artesãos saberão transformá-los em proteção."], "coral_memory_start")
    elif quests.quests.get("coral_memory", {}).get("status", "") == "active":
        if int(quests.quests["coral_memory"].get("progress", 0)) >= 2:
            _start_dialogue(["Esses fragmentos ainda guardam a luz do oceano. Recebam este manto e esta escama como agradecimento."], "coral_memory_reward")
        else:
            _start_dialogue(["Precisamos de dois Fragmentos de Coral Antigo. Vocês encontraram %d." % int(quests.quests["coral_memory"].get("progress", 0))], "none")
    else:
        _start_dialogue(["O porto voltou a respirar. Agradecemos por proteger Mizuhama."], "none")

func _start_dialogue(lines: Array, event_id: String) -> void:
    dialogue_lines.clear()
    for line in lines:
        dialogue_lines.append(str(line))
    dialogue_index = 0
    dialogue_reveal = 0.0
    dialogue_event = event_id
    mode = "dialogue"

func _handle_dialogue_input(key: int) -> void:
    if key != KEY_ENTER and key != KEY_SPACE and key != KEY_E:
        return
    if dialogue_index < dialogue_lines.size() and dialogue_reveal < dialogue_lines[dialogue_index].length():
        dialogue_reveal = dialogue_lines[dialogue_index].length()
        return
    dialogue_index += 1
    dialogue_reveal = 0.0
    if dialogue_index >= dialogue_lines.size():
        _finish_dialogue()

func _finish_dialogue() -> void:
    match dialogue_event:
        "hikari_intro":
            world_events.mark_triggered("village_hikari_intro")
            chapter_system.advance_to("chapter_01")
            quest_stage = 1
            quests.start("main_crystal")
            _show_notice("Nova missão: O Fragmento Desperto.")
        "elder_start":
            side_quest_started = true
            quests.unlock("sacred_herbs")
            quests.start("sacred_herbs")
            _show_notice("Missão secundária adicionada.")
        "elder_reward":
            quests.complete("sacred_herbs")
            inventory.remove("sacred_herb", 3)
            inventory.gold += 90
            inventory.add("healing_potion", 2)
            if not yume_recruited:
                var yume: Dictionary = Database.character_data("yume")
                party.append(yume)
                yume_recruited = true
            _show_notice("+90 Mon, 2 Poções e Yume se juntou ao grupo!")
        "sea_echoes_start":
            quests.unlock("sea_echoes")
            quests.start("sea_echoes")
            _show_notice("Missão secundária: Ecos na Arrebentação.")
        "sea_echoes_reward":
            quests.complete("sea_echoes")
            inventory.gold += 180
            inventory.add("tideguard_spear")
            quests.unlock("coral_memory")
            _show_notice("Missão concluída! +180 Mon e Lança do Guardião das Marés.")
        "coral_memory_start":
            quests.unlock("coral_memory")
            quests.start("coral_memory")
            _show_notice("Missão secundária: Memórias de Coral.")
        "coral_memory_reward":
            quests.complete("coral_memory")
            inventory.remove("coral_fragment", 2)
            inventory.add("ocean_robe")
            inventory.add("ryujin_scale")
            _show_notice("Missão concluída! Manto das Profundezas e Escama de Ryujin recebidos.")
        "midori_after":
            chapter_system.complete_current()
            mode = "world"
            _show_notice("Capítulo III concluído. O caminho para Shiro foi revelado.")
        "shiro_after":
            chapter_system.complete_current()
            mode = "world"
            _show_notice("Capítulo IV concluído. O caminho para as Terras Esquecidas foi revelado.")
        "kuro_after":
            mode = "ending"
            _play_music("village")
            _show_notice("Os cinco cristais voltaram a ressoar. Yamatsukuni encontrou um novo equilíbrio.")
            return
        "chapter3_launch":
            chapter_system.advance_to("chapter_03")
            quests.unlock("chapter_03_midori")
            quests.start("chapter_03_midori")
            _change_map("midori_grove", Vector2(320, 220))
            _start_dialogue(["CAPÍTULO III — VOZES DA FLORESTA", "O Bosque de Midori sussurra nomes que ninguém lembra. Sora aguarda entre as raízes."], "chapter3_arrival")
            return
        "chapter3_arrival":
            mode = "world"
            _show_notice("Capítulo III iniciado: Vozes da Floresta.")
        "sora_recruit":
            if not _has_party_member("sora"):
                party.insert(mini(2, party.size()), Database.character_data("sora"))
            _show_notice("Sora entrou para o grupo.")
        "chapter4_launch":
            chapter_system.advance_to("chapter_04")
            quests.complete("chapter_03_midori")
            quests.unlock("chapter_04_shiro")
            quests.start("chapter_04_shiro")
            _change_map("shiro_peak", Vector2(320, 220))
            _start_dialogue(["CAPÍTULO IV — O ÚLTIMO GUARDIÃO", "Acima das nuvens, o observatório preserva a memória dos cinco guardiões."], "chapter4_arrival")
            return
        "chapter4_arrival":
            mode = "world"
            _show_notice("Capítulo IV iniciado: O Último Guardião.")
        "ren_recruit":
            if not _has_party_member("ren"):
                party.insert(mini(2, party.size()), Database.character_data("ren"))
            _show_notice("Ren entrou para o grupo.")
        "chapter5_launch":
            chapter_system.advance_to("chapter_05")
            quests.complete("chapter_04_shiro")
            quests.unlock("chapter_05_kuro")
            quests.start("chapter_05_kuro")
            _change_map("kuro_wastes", Vector2(320, 220))
            _start_dialogue(["CAPÍTULO V — O CORAÇÃO ESQUECIDO", "As Terras Esquecidas não aparecem em nenhum mapa. Cada passo apaga uma lembrança."], "chapter5_arrival")
            return
        "chapter5_arrival":
            mode = "world"
            _show_notice("Capítulo V iniciado: O Coração Esquecido.")
        "mio_recruit":
            if not _has_party_member("mio"):
                party.insert(mini(2, party.size()), Database.character_data("mio"))
            _show_notice("Mio entrou para o grupo.")
        "crystal_found":
            world_events.mark_triggered("forest_crystal")
            crystal_found = true
            quest_stage = 2
            quests.set_progress("main_crystal", 1)
            _show_notice("O caminho para o Santuário foi aberto.")
        "chapter2_launch":
            chapter_system.advance_to("chapter_02")
            chapter2_stage = 1
            quests.unlock("chapter_02_tides")
            quests.start("chapter_02_tides")
            _change_map("mizuhama", Vector2(320, 220))
            _start_dialogue([
                "PORTO DE MIZUHAMA — O cheiro de sal e madeira molhada anuncia uma nova jornada.",
                "Ao longe, barcos abandonados balançam numa água estranhamente imóvel.",
                "Encontre Nami e descubra o que aconteceu com os pescadores."
            ], "chapter2_arrival")
            return
        "chapter2_arrival":
            mode = "world"
            _show_notice("Capítulo II iniciado: Ecos das Marés.")
        "nami_recruit":
            if not nami_recruited:
                party.insert(mini(2, party.size()), Database.character_data("nami"))
                nami_recruited = true
                quests.set_progress("chapter_02_tides", 1)
                _show_notice("Nami entrou para o grupo.")
        "aomi_seal":
            aomi_seal_open = true
            chapter2_stage = 2
            quests.set_progress("chapter_02_tides", 2)
            _show_notice("O selo de Aomi foi aberto. O caminho submerso está livre.")
        "ryujin_after":
            ryujin_defeated = true
            chapter2_stage = 3
            quests.complete("chapter_02_tides")
            chapter_system.complete_current()
            _change_map("mizuhama", Vector2(320, 220))
            _show_notice("Capítulo II concluído. As marés voltaram a respirar.")
            mode = "world"
        "raiden_recruit":
            if not raiden_recruited:
                party.append(Database.character_data("raiden"))
                raiden_recruited = true
                _show_notice("Raiden entrou para o grupo.")
        "ending":
            quests.complete("main_crystal")
            chapter_system.complete_current()
            mode = "ending"
            _play_music("village")
            return
    dialogue_event = ""
    mode = "world"

func _handle_menu_input(key: int) -> void:
    if key == KEY_ESCAPE:
        if menu_page == "save_slots":
            _restore_menu_page("pause")
        else:
            mode = "world"
        return
    var max_index := 0
    if menu_page == "pause": max_index = 6
    elif menu_page == "bestiary": max_index = max(0, bestiary_ids.size() - 1)
    elif menu_page == "save_slots": max_index = 3
    elif menu_page == "inventory": max_index = max(0, inventory.items.size() - 1)
    elif menu_page == "quests": max_index = max(0, quests.quests.size() - 1)
    elif menu_page == "party": max_index = max(0, party.size() - 1)
    if key == KEY_UP or key == KEY_W:
        menu_index = max(0, menu_index - 1)
    elif key == KEY_DOWN or key == KEY_S:
        menu_index = min(max_index, menu_index + 1)
    elif key == KEY_ENTER or key == KEY_SPACE:
        if menu_page == "pause":
            match menu_index:
                0:
                    mode = "world"
                1:
                    _restore_menu_page("save_slots")
                2:
                    _restore_menu_page("party")
                3:
                    effects_enabled = not effects_enabled
                4:
                    mode = "menu"
                    menu_page = "bestiary"
                    bestiary_ids = bestiary.records.keys()
                    bestiary_ids.sort()
                    menu_index = 0
                5:
                    mode = "title"
                6:
                    audio_system.set_music_enabled(not audio_system.music_enabled)
                    _show_notice("Trilha sonora %s." % ("ativada" if audio_system.music_enabled else "desativada"))
        elif menu_page == "save_slots":
            if menu_index < 3:
                selected_save_slot = menu_index + 1
                _save_game(selected_save_slot)
                mode = "world"
            else:
                _restore_menu_page("pause")
        elif menu_page == "inventory":
            var ids: Array = inventory.items.keys()
            if menu_index < ids.size():
                var item_id: String = str(ids[menu_index])
                var item_data: Dictionary = Database.item_data(item_id)
                if item_data.get("type", "") in ["weapon", "armor", "accessory"]:
                    if target_index < party.size():
                        var equipped: Dictionary = inventory.equip_item(item_id, party[target_index])
                        _show_notice(equipped.message)
                else:
                    var used: Dictionary = inventory.consume(item_id)
                    if used.ok:
                        _use_item_outside_battle(used.data, target_index)
                        _show_notice(used.message)
        elif menu_page == "party":
            if menu_index < party.size():
                target_index = menu_index
                menu_page = "inventory"
                menu_index = 0

func _restore_menu_page(page: String) -> void:
    menu_page = page
    menu_index = 0

func _handle_shop_input(key: int) -> void:
    if key == KEY_ESCAPE:
        mode = "world"
    elif key == KEY_UP or key == KEY_W:
        selected_shop_item = max(0, selected_shop_item - 1)
    elif key == KEY_DOWN or key == KEY_S:
        selected_shop_item = min(shop_stock.size() - 1, selected_shop_item + 1)
    elif key == KEY_ENTER or key == KEY_SPACE:
        if selected_shop_item >= 0 and selected_shop_item < shop_stock.size():
            var result: Dictionary = inventory.purchase(str(shop_stock[selected_shop_item]))
            _show_notice(result.message)

func _use_item_outside_battle(data: Dictionary, member_index: int = 0) -> void:
    if party.is_empty(): return
    var safe_index := clampi(member_index, 0, party.size() - 1)
    var target: Dictionary = party[safe_index]
    target.hp = min(int(target.max_hp), int(target.hp) + int(data.get("hp", 0)))
    target.mp = min(int(target.max_mp), int(target.mp) + int(data.get("mp", 0)))

func _handle_combat_input(key: int) -> void:
    if key == KEY_UP or key == KEY_W:
        if menu_page == "skills" or menu_page == "items":
            sub_index = max(0, sub_index - 1)
        else:
            combat_index = max(0, combat_index - 1)
    elif key == KEY_DOWN or key == KEY_S:
        if menu_page == "skills":
            sub_index = min(max(0, _current_skills().size() - 1), sub_index + 1)
        elif menu_page == "items":
            sub_index = min(max(0, _combat_item_ids().size() - 1), sub_index + 1)
        else:
            combat_index = min(5, combat_index + 1)
    elif key == KEY_LEFT or key == KEY_A:
        target_index = max(0, target_index - 1)
    elif key == KEY_RIGHT or key == KEY_D:
        target_index = min(combat.enemies.size() - 1, target_index + 1)
    elif key == KEY_ESCAPE:
        if menu_page == "skills" or menu_page == "items": menu_page = "battle"
    elif key == KEY_ENTER or key == KEY_SPACE:
        if menu_page == "skills":
            var skills := _current_skills()
            if sub_index >= 0 and sub_index < skills.size():
                _combat_action("skill", 0, str(skills[sub_index]))
            menu_page = "battle"
        elif menu_page == "items":
            var items := _combat_item_ids()
            if sub_index >= 0 and sub_index < items.size():
                var item_id: String = items[sub_index]
                var item_data: Dictionary = Database.item_data(item_id)
                var outcome: Dictionary = combat.apply_item(item_data, combat.turn_index)
                if outcome.ok:
                    inventory.remove(item_id)
                    _after_combat_action(outcome)
                else:
                    _show_notice(outcome.message)
            menu_page = "battle"
        else:
            match combat_index:
                0:
                    _combat_action("attack")
                1:
                    menu_page = "skills"
                    sub_index = 0
                2:
                    _combat_action("guard")
                3:
                    menu_page = "items"
                    sub_index = 0
                4:
                    _combat_action("sync")
                5:
                    _combat_action("run")

func _current_skills() -> Array:
    var actor: Dictionary = combat.current_actor()
    return actor.get("skills", []) if not actor.is_empty() else []

func _combat_item_ids() -> Array:
    var result: Array = []
    for item_id in inventory.items.keys():
        var data: Dictionary = Database.item_data(str(item_id))
        if data.get("type", "") == "consumable":
            result.append(str(item_id))
    return result

func _combat_action(action: String, target: int = -1, skill_id: String = "") -> void:
    var chosen_target := target_index if target < 0 else target
    var outcome: Dictionary = combat.perform(action, chosen_target, skill_id)
    if not outcome.ok:
        _show_notice(outcome.message)
        return
    _after_combat_action(outcome)

func _after_combat_action(outcome: Dictionary) -> void:
    if not outcome.get("ok", false):
        _show_notice(str(outcome.get("message", "Ação inválida.")))
        return
    _spawn_combat_fx()
    if effects_enabled and not combat.events.is_empty():
        var first_event: Dictionary = combat.events[0]
        var sound := "heal" if int(first_event.get("amount", 0)) > 0 else ("magic" if str(outcome.get("message", "")).contains("usa") else "hit")
        audio_system.play_sfx(sound)
    if combat.is_over():
        mode = "combat_end"
        battle_reward = {"result":combat.result}
        if combat.result == "victory":
            _play_music("boss" if combat.boss_battle else "battle")
        return
    combat_index = 0
    var alive: Array = combat.living_enemies()
    if not alive.has(target_index) and not alive.is_empty():
        target_index = alive[0]

func _spawn_combat_fx() -> void:
    combat_fx.clear()
    for i in range(combat.events.size()):
        var fx: Dictionary = combat.events[i].duplicate()
        # contra-ataques aparecem depois do golpe do jogador
        fx.age = -0.35 if fx.counter else 0.0
        combat_fx.append(fx)
    if effects_enabled and not combat_fx.is_empty():
        shake_time = 0.18

func _draw_combat_fx() -> void:
    var stacked := {}
    for fx in combat_fx:
        if fx.age < 0.0:
            continue
        var is_party: bool = fx.side == "party"
        var x: float = (78.0 if is_party else 420.0) + float(fx.index) * 82.0
        var key := "%s%d" % [fx.side, fx.index]
        var row: int = stacked.get(key, 0)
        stacked[key] = row + 1
        var damage: bool = fx.amount < 0
        var color := Color(1.0, 0.55, 0.45) if damage else Color(0.55, 1.0, 0.65)
        if effects_enabled and damage and fx.age < 0.2:
            draw_circle(Vector2(x, 148), 14.0 + fx.age * 80.0, Color(1, 0.95, 0.8, 0.45 - fx.age * 2.0))
        var rise: float = fx.age * 24.0 if effects_enabled else 0.0
        _text(Vector2(x - 10, 122 - rise - row * 14), ("-%d" if damage else "+%d") % absi(fx.amount), 14, color)

func _current_active_party() -> Array:
    var active: Array = []
    for member in party:
        if int(member.hp) > 0 and active.size() < 3:
            active.append(member)
    if active.size() < 3:
        for member in party:
            if not active.has(member) and active.size() < 3:
                active.append(member)
    return active

func start_battle(enemy_ids: Array, boss: bool = false) -> void:
    if mode == "combat" or mode == "combat_end": return
    var encounter: Array = []
    for enemy_id in enemy_ids:
        bestiary.register_encounter(str(enemy_id))
        var enemy: Dictionary = Database.enemy_data(str(enemy_id))
        if not enemy.is_empty(): encounter.append(enemy)
    if encounter.is_empty(): return
    # Keep all recruited characters available; living party members act in initiative order.
    combat.start(_current_active_party(), encounter, boss)
    menu_page = "battle"
    combat_index = 0
    target_index = 0
    combat_fx.clear()
    mode = "combat"
    if effects_enabled:
        audio_system.play_sfx("boss" if boss else "confirm")
    _play_music("boss" if boss else "battle")

func _finish_battle() -> void:
    if combat.result == "victory":
        if effects_enabled:
            audio_system.play_sfx("victory")
        var total_exp := 0
        var total_gold := 0
        for enemy in combat.enemies:
            total_exp += int(enemy.get("exp", 0))
            total_gold += int(enemy.get("mon", 0))
            bestiary.register_defeat(str(enemy.get("id", "")))
            if str(enemy.get("id", "")) in ["tide_wisp", "coral_oni"] and quests.quests.get("sea_echoes", {}).get("status", "") == "active":
                quests.add_progress("sea_echoes", 1)
            if str(enemy.get("id", "")) == "coral_oni" and quests.quests.get("coral_memory", {}).get("status", "") == "active" and rng.randf() < 0.55:
                if inventory.add("coral_fragment"):
                    quests.add_progress("coral_memory", 1)
        inventory.gold += total_gold
        _grant_experience(total_exp)
        if rng.randf() < 0.35:
            inventory.add("healing_potion")
        if combat.boss_battle and map_id == "midori_roots":
            quests.complete("chapter_03_midori")
            inventory.remove("midori_seed", inventory.count("midori_seed"))
            _change_map("midori_grove", Vector2(585, 180))
            _start_dialogue(["A serpente ancestral se desfaz em folhas luminosas. O Cristal Midori volta a pulsar.", "Sora: a floresta não esqueceu. Ela estava esperando alguém disposto a ouvir."], "midori_after")
        elif combat.boss_battle and map_id == "shiro_observatory":
            quests.complete("chapter_04_shiro")
            inventory.remove("shiro_bell", inventory.count("shiro_bell"))
            _change_map("shiro_peak", Vector2(585, 180))
            _start_dialogue(["O guardião celestial baixa as asas. O Cristal Shiro revela a memória dos cinco guardiões.", "Ren: agora sabemos por que Kage-no-Kami foi selado. A última resposta está no vazio."], "shiro_after")
        elif combat.boss_battle and map_id == "kuro_abyss":
            quests.complete("chapter_05_kuro")
            inventory.remove("kuro_memory", inventory.count("kuro_memory"))
            chapter_system.complete_current()
            _start_dialogue(["Kage-no-Kami encara Akira. A sombra não desaparece: ela finalmente é compreendida.", "Os cinco cristais ressoam, e a fronteira entre os mundos encontra um novo equilíbrio."], "kuro_after")
        elif combat.boss_battle and map_id == "undersea_shrine":
            ryujin_defeated = true
            chapter2_stage = 3
            quests.set_progress("chapter_02_tides", 3)
            _start_dialogue([
                "Ryujin ruge uma última vez. A corrente escura se rompe e a água volta a fluir pelo santuário.",
                "Nami: o oceano está livre. As almas dos pescadores poderão finalmente encontrar o caminho de volta.",
                "Uma luz azul sobe das profundezas. O segundo cristal despertou."
            ], "ryujin_after")
        elif combat.boss_battle:
            boss_defeated = true
            quest_stage = 2
            _change_map("forest", Vector2(560, 180))
            _start_dialogue([
                "O Guardião do Santuário cai de joelhos. A corrupção se desfaz como fumaça.",
                "O cristal rubro recupera seu brilho, mas uma sombra distante responde ao chamado.",
                "Hikari: precisamos voltar à vila. Há algo que você precisa saber sobre os outros cristais."
            ], "boss_after")
        else:
            mode = "world"
            _play_music("forest" if map_id == "forest" else "village")
            _show_notice("Vitória! +%d EXP e +%d Mon." % [total_exp, total_gold])
    elif combat.result == "escaped":
        mode = "world"
        _play_music("forest" if map_id == "forest" else "village")
    else:
        mode = "game_over"
    if combat.boss_battle and combat.result == "victory" and dialogue_event.is_empty():
        dialogue_event = "boss_after"
    battle_reward.clear()

func _grant_experience(amount: int) -> void:
    for member in party:
        if int(member.hp) <= 0:
            continue
        member.exp = int(member.get("exp", 0)) + amount
        while int(member.exp) >= _exp_to_next(int(member.level)) and int(member.level) < 40:
            member.exp = int(member.exp) - _exp_to_next(int(member.level))
            member.level = int(member.level) + 1
            member.max_hp = int(member.max_hp) + 12
            member.max_mp = int(member.max_mp) + 5
            member.atk = int(member.atk) + 2
            member.def = int(member.def) + 1
            member.matk = int(member.matk) + 2
            member.mdef = int(member.mdef) + 1
            member.spd = int(member.spd) + 1
            member.hp = member.max_hp
            member.mp = member.max_mp
            _show_notice("%s alcançou o nível %d!" % [member.name, member.level])

func _exp_to_next(level: int) -> int:
    return 80 + level * 45

func _recover_party() -> void:
    for member in party:
        member.hp = max(1, int(int(member.max_hp) / 2))
        member.mp = max(1, int(int(member.max_mp) / 2))

func _save_game(slot: int = 1) -> void:
    var payload := {
        "party":party,
        "inventory":inventory.serialize(),
        "quests":quests.serialize(),
        "map_id":map_id,
        "player_pos":{"x":player_pos.x, "y":player_pos.y},
        "quest_stage":quest_stage,
        "crystal_found":crystal_found,
        "boss_defeated":boss_defeated,
        "nami_recruited":nami_recruited,
        "chapter2_stage":chapter2_stage,
        "aomi_seal_open":aomi_seal_open,
        "ryujin_defeated":ryujin_defeated,
        "raiden_recruited":raiden_recruited,
        "yume_recruited":yume_recruited,
        "side_quest_started":side_quest_started,
        "collected_herbs":_herb_positions_to_data(),
        "play_time":play_time,
        "world_events":world_events.serialize(),
        "chapter":chapter_system.serialize(),
        "bestiary":bestiary.serialize(),
        "camp":camp_system.serialize()
    }
    var result: Dictionary = save_system.save_slot(slot, payload)
    _show_notice(result.message)

func _herb_positions_to_data() -> Array:
    var result: Array = []
    for pos in collected_herbs:
        result.append({"x":pos.x, "y":pos.y})
    return result

func _restore_game(data: Dictionary) -> void:
    party = data.get("party", Database.starting_party()).duplicate(true)
    inventory = InventoryScript.new()
    inventory.deserialize(data.get("inventory", {}))
    quests = QuestScript.new()
    quests.deserialize(data.get("quests", {}))
    map_id = str(data.get("map_id", "village"))
    var p: Dictionary = data.get("player_pos", {"x":320, "y":245})
    player_pos = Vector2(float(p.get("x", 320)), float(p.get("y", 245)))
    quest_stage = int(data.get("quest_stage", 0))
    crystal_found = bool(data.get("crystal_found", false))
    boss_defeated = bool(data.get("boss_defeated", false))
    nami_recruited = bool(data.get("nami_recruited", false))
    chapter2_stage = int(data.get("chapter2_stage", 0))
    aomi_seal_open = bool(data.get("aomi_seal_open", false))
    ryujin_defeated = bool(data.get("ryujin_defeated", false))
    raiden_recruited = bool(data.get("raiden_recruited", false))
    yume_recruited = bool(data.get("yume_recruited", false))
    side_quest_started = bool(data.get("side_quest_started", false))
    collected_herbs.clear()
    for point in data.get("collected_herbs", []):        collected_herbs.append(Vector2(float(point.get("x", 0)), float(point.get("y", 0))))
    play_time = float(data.get("play_time", 0.0))
    world_events = WorldEventScript.new()
    world_events.deserialize(data.get("world_events", {}))
    chapter_system = ChapterScript.new()
    bestiary = BestiaryScript.new()
    bestiary.deserialize(data.get("bestiary", {}))
    camp_system = CampScript.new()
    camp_system.deserialize(data.get("camp", {}))
    if data.has("chapter"):
        chapter_system.deserialize(data.get("chapter", {}))
    elif quest_stage > 0:
        chapter_system.advance_to("chapter_01")
    if not world_maps.has_map(map_id):
        map_id = "village"
    if _is_blocked(player_pos):
        player_pos = {"village": Vector2(320, 245), "forest": Vector2(35, 180), "shrine": Vector2(75, 180), "mizuhama": Vector2(320, 220), "aomi_caves": Vector2(42, 180), "undersea_shrine": Vector2(42, 180)}.get(map_id, player_pos)
    _play_music(world_maps.get_music(map_id, _world_flags()))

func _show_notice(message: String) -> void:
    notice = message
    notice_timer = 3.0

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.055, 0.055, 0.09), true)
    match mode:
        "title": _draw_title()
        "world": _draw_world()
        "world_map": _draw_world_map()
        "dialogue":
            _draw_world()
            _draw_dialogue()
        "menu":
            _draw_world()
            _draw_menu()
        "combat":
            _draw_combat()
        "combat_end":
            _draw_combat()
            _draw_combat_end()
        "shop":
            _draw_world()
            _draw_shop()
        "ending": _draw_ending()
        "game_over": _draw_game_over()
        "credits": _draw_credits()
    if transition_system.alpha > 0.001:
        draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color(0.008, 0.01, 0.025, transition_system.alpha), true)

func _text(pos: Vector2, value: String, size: int = 12, color: Color = Color(0.94, 0.91, 0.84)) -> void:
    draw_string(ThemeDB.fallback_font, pos + Vector2(1, 1), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.015, 0.02, 0.035, 0.88))
    draw_string(ThemeDB.fallback_font, pos, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _panel(rect: Rect2, fill: Color = Color(0.07, 0.08, 0.13, 0.96), border: Color = Color(0.76, 0.62, 0.39)) -> void:
    draw_rect(Rect2(rect.position + Vector2(3, 4), rect.size), Color(0.008, 0.012, 0.025, 0.62), true)
    draw_rect(rect, fill, true)
    draw_rect(rect, border, false, 2.0)
    draw_line(rect.position + Vector2(4, 3), Vector2(rect.end.x - 4, rect.position.y + 3), Color(1.0, 0.88, 0.67, 0.24), 1.0)
    draw_line(Vector2(rect.position.x + 4, rect.end.y - 3), rect.end - Vector2(4, 3), Color(0.015, 0.02, 0.035, 0.7), 1.0)
    draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(3, 3)), Color(1.0, 0.88, 0.65, 0.8), true)
    draw_rect(Rect2(rect.end - Vector2(5, 5), Vector2(3, 3)), Color(1.0, 0.88, 0.65, 0.8), true)

func _meter(pos: Vector2, width: float, value: float, maximum: float, color: Color) -> void:
    draw_rect(Rect2(pos, Vector2(width, 5)), Color(0.025, 0.035, 0.05, 0.95), true)
    var ratio := clampf(value / maxf(maximum, 1.0), 0.0, 1.0)
    if ratio > 0.0:
        draw_rect(Rect2(pos + Vector2(1, 1), Vector2((width - 2.0) * ratio, 3)), color, true)
        draw_rect(Rect2(pos + Vector2(1, 1), Vector2((width - 2.0) * ratio, 1)), color.lightened(0.28), true)

func _draw_title() -> void:
    for band in range(18):
        var ratio := float(band) / 17.0
        var color := Color(0.025, 0.035, 0.085).lerp(Color(0.20, 0.105, 0.17), ratio)
        draw_rect(Rect2(0, band * 20, 640, 21), color, true)
    draw_circle(Vector2(505, 83), 48, Color(0.95, 0.61, 0.67, 0.08))
    draw_circle(Vector2(505, 83), 36, Color(0.97, 0.82, 0.73, 0.96))
    draw_circle(Vector2(519, 70), 34, Color(0.075, 0.06, 0.12, 0.98))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0, 240), Vector2(90, 160), Vector2(165, 224), Vector2(280, 136),
        Vector2(390, 225), Vector2(500, 160), Vector2(640, 232), Vector2(640, 360), Vector2(0, 360)
    ]), Color(0.105, 0.16, 0.23))
    draw_colored_polygon(PackedVector2Array([
        Vector2(0, 278), Vector2(135, 214), Vector2(236, 274), Vector2(355, 203),
        Vector2(470, 275), Vector2(570, 212), Vector2(640, 262), Vector2(640, 360), Vector2(0, 360)
    ]), Color(0.055, 0.105, 0.15))
    draw_rect(Rect2(468, 205, 8, 102), Color(0.18, 0.075, 0.10), true)
    draw_rect(Rect2(548, 205, 8, 102), Color(0.18, 0.075, 0.10), true)
    draw_rect(Rect2(455, 194, 114, 8), Color(0.24, 0.09, 0.12), true)
    draw_rect(Rect2(446, 187, 132, 7), Color(0.40, 0.12, 0.17), true)
    draw_rect(Rect2(479, 210, 66, 5), Color(0.40, 0.12, 0.17), true)
    for i in range(34):
        var x := float((i * 73) % 640)
        var y := float((i * 37) % 190)
        var twinkle := 0.42 + 0.32 * sin(visual_time * 1.5 + float(i))
        draw_rect(Rect2(x, y, 1.5, 1.5), Color(1.0, 0.86, 0.79, twinkle), true)
    VisualFX.draw_title_particles(self, visual_time)
    # A interface do título é renderizada pelo Control TitleScreen.
    # Mantemos aqui apenas o cenário de fundo e os efeitos atmosféricos.

func _draw_world() -> void:
    var bg: Texture2D = backgrounds.get(map_id)
    if bg != null:
        draw_texture_rect(bg, Rect2(0,0,640,360), false)
    if map_id == "village":
        _text(Vector2(250,18), "VILA DE SAKURA", 10, Color(1.0,0.87,0.67))
        _text(Vector2(579,160), "FLORESTA →", 8, Color(0.98,0.88,0.66))
    elif map_id == "forest":
        for herb in collected_herbs:
            draw_circle(herb, 7, Color(0.54,0.9,0.58,0.3))
            draw_circle(herb, 3, Color(0.78,1.0,0.66))
        if not crystal_found:
            draw_circle(Vector2(492,83), 16, Color(0.77,0.35,0.9,0.25))
            draw_colored_polygon(PackedVector2Array([Vector2(492,65),Vector2(502,78),Vector2(499,94),Vector2(485,94),Vector2(481,78)]), Color(0.77,0.4,0.95))
        _text(Vector2(230,18), "FLORESTA DOS ESPÍRITOS", 10, Color(0.85,1.0,0.84))
        if crystal_found: _text(Vector2(540,160), "SANTUÁRIO →", 8, Color(1.0,0.84,0.66))
    elif map_id == "shrine":
        _text(Vector2(245,18), "SANTUÁRIO ANTIGO", 10, Color(0.92,0.82,1.0))
        if not boss_defeated:
            _text(Vector2(270,295), "O guardião aguarda no altar...", 9, Color(0.93,0.75,1.0))
    elif map_id == "mizuhama":
        _draw_mizuhama_background()
        _text(Vector2(250,18), "PORTO DE MIZUHAMA", 10, Color(0.76,0.91,1.0))
        _text(Vector2(565,160), "GRUTAS →", 8, Color(0.70,0.89,1.0))
    elif map_id == "aomi_caves":
        _draw_aomi_background()
        _text(Vector2(235,18), "GRUTAS DE AOMI", 10, Color(0.65,0.91,0.94))
        _text(Vector2(560,160), "SANTUÁRIO →", 8, Color(0.65,0.91,0.94))
        _text(Vector2(250,215), "ALTAR DAS MARÉS", 8, Color(0.80,0.94,1.0))
    elif map_id == "undersea_shrine":
        _draw_undersea_background()
        _text(Vector2(220,18), "SANTUÁRIO SUBMERSO", 10, Color(0.58,0.88,1.0))
        if not ryujin_defeated:
            _text(Vector2(245,295), "Uma presença desperta nas profundezas...", 8, Color(0.63,0.86,1.0))
    elif map_id in ["midori_grove", "midori_roots", "shiro_peak", "shiro_observatory", "kuro_wastes", "kuro_abyss"]:
        _draw_expansion_background(str(world_maps.get_map(map_id).get("theme", "nature")))
        var region_names := {
            "midori_grove":"BOSQUE DE MIDORI",
            "midori_roots":"SANTUÁRIO DAS RAÍZES",
            "shiro_peak":"MONTANHAS CELESTIAIS",
            "shiro_observatory":"OBSERVATÓRIO DO FIRMAMENTO",
            "kuro_wastes":"TERRAS ESQUECIDAS",
            "kuro_abyss":"ABISMO DO ESQUECIMENTO"
        }
        _text(Vector2(220,18), str(region_names.get(map_id, "YAMATSUKUNI")), 10, Color(0.88,0.88,1.0))
        if map_id == "midori_grove":
            for point in [Vector2(135,95), Vector2(500,155), Vector2(320,235)]:
                if inventory.count("midori_seed") < 3:
                    draw_circle(point, 8, Color(0.40,0.95,0.55,0.25))
                    draw_circle(point, 3, Color(0.70,1.0,0.65))
        elif map_id == "shiro_peak":
            for point in [Vector2(120,180), Vector2(320,85), Vector2(520,180)]:
                if inventory.count("shiro_bell") < 3:
                    draw_circle(point, 8, Color(0.75,0.85,1.0,0.25))
                    draw_circle(point, 3, Color(0.95,0.97,1.0))
        elif map_id == "kuro_wastes":
            for point in [Vector2(125,180), Vector2(320,90), Vector2(510,180)]:
                if inventory.count("kuro_memory") < 3:
                    draw_circle(point, 8, Color(0.65,0.40,0.95,0.25))
                    draw_circle(point, 3, Color(0.82,0.70,1.0))
    for site in CampScript.SITES.get(map_id, []):
        draw_circle(site, 10, Color(0.95,0.58,0.30,0.20))
        draw_circle(site, 4, Color(1.0,0.74,0.43))
    _draw_sorted()
    VisualFX.draw_world_ambience(self, map_id, visual_time)
    _draw_hud()
    if camp_system.find_site(map_id, player_pos):
        _text(Vector2(18, 340), "G  •  ACAMPAR", 8, Color(0.92,0.78,0.55))
        draw_circle(player_pos, 7, Color(0.93,0.55,0.31,0.35))
        draw_circle(player_pos, 3, Color(1.0,0.75,0.42))
    if notice != "":
        _panel(Rect2(140, 84, 360, 30), Color(0.04,0.05,0.09,0.94), Color(0.88,0.72,0.46))
        _text(Vector2(152,104), notice, 10, Color(1.0,0.9,0.72))

func _draw_expansion_background(theme: String) -> void:
    var top := Color(0.035, 0.10, 0.075)
    var bottom := Color(0.10, 0.22, 0.14)
    match theme:
        "nature", "nature_dungeon":
            top = Color(0.025, 0.12, 0.075)
            bottom = Color(0.12, 0.28, 0.16)
        "celestial", "celestial_dungeon":
            top = Color(0.08, 0.12, 0.25)
            bottom = Color(0.35, 0.42, 0.58)
        "shadow", "shadow_dungeon":
            top = Color(0.035, 0.025, 0.09)
            bottom = Color(0.18, 0.08, 0.22)
    for band in range(12):
        var ratio := float(band) / 11.0
        draw_rect(Rect2(0, band * 30, 640, 31), top.lerp(bottom, ratio), true)
    for i in range(7):
        var x := float(i) * 110.0 - 35.0
        var sway := sin(visual_time * 0.35 + float(i)) * 5.0
        if theme.begins_with("nature"):
            draw_colored_polygon(PackedVector2Array([Vector2(x,210),Vector2(x+45,95+sway),Vector2(x+90,210)]), Color(0.035,0.12,0.085,0.9))
            draw_rect(Rect2(x+42,185,7,100), Color(0.16,0.10,0.075))
        elif theme.begins_with("celestial"):
            draw_colored_polygon(PackedVector2Array([Vector2(x,220),Vector2(x+55,65+sway),Vector2(x+110,220)]), Color(0.22,0.28,0.42,0.85))
            draw_circle(Vector2(x+55,105+sway), 3, Color(0.9,0.92,1.0,0.8))
        else:
            draw_colored_polygon(PackedVector2Array([Vector2(x,225),Vector2(x+50,105+sway),Vector2(x+100,225)]), Color(0.07,0.045,0.12,0.95))
            draw_circle(Vector2(x+50,150+sway), 2, Color(0.72,0.55,0.95,0.65))
    if theme.begins_with("nature"):
        for i in range(9):
            var root_x := float(28 + i * 74)
            var root_y := 250.0 + sin(visual_time * 0.4 + float(i)) * 7.0
            draw_line(Vector2(root_x, 360), Vector2(root_x + 18, root_y), Color(0.22, 0.42, 0.22, 0.62), 5.0)
            draw_circle(Vector2(root_x + 18, root_y), 13, Color(0.20, 0.48, 0.25, 0.42))
            draw_circle(Vector2(root_x + 18, root_y), 5, Color(0.48, 0.76, 0.34, 0.35))
    elif theme.begins_with("celestial"):
        draw_circle(Vector2(500, 74), 43, Color(0.72, 0.84, 1.0, 0.045))
        draw_arc(Vector2(500, 74), 53, visual_time * 0.08, visual_time * 0.08 + TAU * 0.82, 72, Color(0.80, 0.88, 1.0, 0.36), 1.5)
        draw_arc(Vector2(500, 74), 64, -visual_time * 0.05, -visual_time * 0.05 + TAU * 0.72, 72, Color(0.65, 0.77, 1.0, 0.22), 1.0)
        for i in range(5):
            var peak_x := 40.0 + float(i) * 145.0
            draw_colored_polygon(PackedVector2Array([Vector2(peak_x, 250), Vector2(peak_x + 42, 165), Vector2(peak_x + 84, 250)]), Color(0.52, 0.62, 0.78, 0.30))
    else:
        for i in range(7):
            var rift_x := 55.0 + float(i) * 88.0
            var rift_y := 135.0 + sin(visual_time * 0.7 + float(i)) * 24.0
            draw_line(Vector2(rift_x - 12, rift_y - 22), Vector2(rift_x + 8, rift_y + 8), Color(0.76, 0.35, 0.92, 0.24), 2.0)
            draw_line(Vector2(rift_x + 8, rift_y + 8), Vector2(rift_x - 5, rift_y + 28), Color(0.48, 0.25, 0.75, 0.30), 1.5)
            draw_circle(Vector2(rift_x, rift_y), 16, Color(0.56, 0.22, 0.78, 0.045))
    for i in range(24):
        var x := float((i * 83) % 640)
        var y := float((i * 47) % 300)
        draw_circle(Vector2(x,y), 1.2, Color(0.85,0.9,1.0,0.22 + 0.12 * sin(visual_time + float(i))))

func _draw_mizuhama_background() -> void:
    for band in range(12):
        var ratio := float(band) / 11.0
        draw_rect(Rect2(0, band * 30, 640, 31), Color(0.07, 0.16, 0.23).lerp(Color(0.12, 0.31, 0.38), ratio), true)
    draw_colored_polygon(PackedVector2Array([Vector2(0,175),Vector2(95,125),Vector2(185,170),Vector2(275,118),Vector2(370,170),Vector2(470,126),Vector2(640,175),Vector2(640,360),Vector2(0,360)]), Color(0.12,0.24,0.29))
    draw_rect(Rect2(0,205,640,155), Color(0.08,0.30,0.39), true)
    for i in range(8):
        var y := 218.0 + float(i) * 18.0
        draw_line(Vector2(0,y), Vector2(640,y + sin(visual_time + float(i))*3.0), Color(0.40,0.72,0.76,0.24), 1.0)
    draw_rect(Rect2(30,135,580,18), Color(0.27,0.18,0.14), true)
    draw_rect(Rect2(55,153,530,12), Color(0.39,0.25,0.17), true)
    draw_colored_polygon(PackedVector2Array([Vector2(90,112),Vector2(155,112),Vector2(172,143),Vector2(73,143)]), Color(0.19,0.13,0.13))
    draw_colored_polygon(PackedVector2Array([Vector2(420,100),Vector2(485,100),Vector2(506,137),Vector2(398,137)]), Color(0.19,0.13,0.13))
    draw_line(Vector2(452,80), Vector2(452,130), Color(0.75,0.70,0.60), 2.0)
    draw_colored_polygon(PackedVector2Array([Vector2(452,82),Vector2(500,112),Vector2(452,112)]), Color(0.83,0.79,0.67))

func _draw_aomi_background() -> void:
    draw_rect(Rect2(0,0,640,360), Color(0.025,0.075,0.12), true)
    draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(640,0),Vector2(640,95),Vector2(545,68),Vector2(455,105),Vector2(340,55),Vector2(220,102),Vector2(100,60),Vector2(0,105)]), Color(0.055,0.12,0.17))
    draw_rect(Rect2(0,230,640,130), Color(0.035,0.18,0.23), true)
    for i in range(9):
        var x := float(i) * 78.0 + 12.0
        draw_colored_polygon(PackedVector2Array([Vector2(x,0),Vector2(x+18,0),Vector2(x+10,48+float(i%3)*15),Vector2(x+5,60+float(i%3)*15)]), Color(0.13,0.22,0.25))
    for i in range(7):
        var x := 35.0 + float(i) * 94.0
        draw_ellipse_placeholder(Vector2(x,265.0 + float(i%2)*28.0), Vector2(34,8), Color(0.12,0.49,0.55,0.38))
    draw_circle(Vector2(320,180), 42, Color(0.20,0.72,0.78,0.12))
    draw_circle(Vector2(320,180), 25, Color(0.28,0.80,0.84,0.18))
    draw_circle(Vector2(320,180), 8, Color(0.62,0.94,0.91))

func _draw_undersea_background() -> void:
    for band in range(12):
        var ratio := float(band) / 11.0
        draw_rect(Rect2(0, band * 30, 640, 31), Color(0.015,0.055,0.13).lerp(Color(0.025,0.22,0.31), ratio), true)
    draw_colored_polygon(PackedVector2Array([Vector2(0,0),Vector2(95,0),Vector2(145,360),Vector2(0,360)]), Color(0.04,0.16,0.22,0.6))
    draw_colored_polygon(PackedVector2Array([Vector2(545,0),Vector2(640,0),Vector2(640,360),Vector2(495,360)]), Color(0.04,0.16,0.22,0.6))
    for x in [105.0, 235.0, 405.0, 535.0]:
        draw_rect(Rect2(x,65,18,220), Color(0.10,0.29,0.37))
        draw_rect(Rect2(x-9,58,36,12), Color(0.23,0.49,0.53))
        draw_rect(Rect2(x-9,280,36,12), Color(0.23,0.49,0.53))
    for i in range(18):
        var x := float((i * 97) % 620) + 10.0
        var y := fposmod(float(i * 53) + visual_time * (8.0 + float(i%4)*2.0), 330.0) + 15.0
        draw_circle(Vector2(x,y), 1.5 + float(i%3), Color(0.55,0.89,0.96,0.22))

func draw_ellipse_placeholder(center: Vector2, radius: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for segment in range(24):
        var angle := TAU * float(segment) / 24.0
        points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
    draw_colored_polygon(points, color)
    draw_arc(center, radius.x, 0.0, TAU, 24, color.lightened(0.18), 1.0)

func _draw_sorted() -> void:
    # Quem tem a base mais baixa na tela é desenhado por último (na frente).
    var items: Array = props.get(map_id, []).duplicate()
    for npc in _get_npcs():
        items.append({"y": npc.pos.y, "npc": npc})
    items.append({"y": player_pos.y, "npc": {"pos": player_pos, "sprite": "akira", "name": ""}})
    items.sort_custom(func(a, b): return a.y < b.y)
    for item in items:
        if item.has("tex"):
            draw_texture(item.tex, item.pos)
        else:
            _draw_entity(item.npc.pos, item.npc.sprite, item.npc.name)

func _draw_entity(pos: Vector2, sprite_id: String, name: String) -> void:
    var texture: Texture2D = textures.get(sprite_id)
    var bob := sin(visual_time * 2.1 + pos.x * 0.035) * 1.15
    draw_colored_polygon(PackedVector2Array([
        Vector2(pos.x - 12, pos.y - 1), Vector2(pos.x - 7, pos.y - 4),
        Vector2(pos.x + 7, pos.y - 4), Vector2(pos.x + 12, pos.y - 1),
        Vector2(pos.x + 7, pos.y + 1), Vector2(pos.x - 7, pos.y + 1)
    ]), Color(0.015, 0.02, 0.035, 0.48))
    if sheets.has(sprite_id):
        var is_player := name == ""
        var facing := player_facing
        var frame := CharacterSprite.animation_frame(player_animation_time, player_is_moving, 8.0)
        if not is_player:
            # NPCs se viram para o jogador quando ele está por perto
            var to_player := player_pos - pos
            facing = "down"
            if to_player.length() < 60.0:
                if absf(to_player.x) > absf(to_player.y):
                    facing = "right" if to_player.x > 0 else "left"
                elif to_player.y < 0:
                    facing = "up"
            frame = 0
        draw_texture_rect_region(sheets[sprite_id], Rect2(roundf(pos.x) - 24, roundf(pos.y) - 62, 48, 64), CharacterSprite.frame_rect(facing, frame))
    elif texture != null:
        draw_texture_rect(texture, Rect2(pos.x - 18, pos.y - 46 - bob, 36, 48), false)
    elif sprite_id == "nami":
        draw_colored_polygon(PackedVector2Array([Vector2(pos.x-11,pos.y-34-bob),Vector2(pos.x+11,pos.y-34-bob),Vector2(pos.x+14,pos.y-5),Vector2(pos.x-14,pos.y-5)]), Color(0.20,0.63,0.72))
        draw_circle(Vector2(pos.x,pos.y-43-bob), 9, Color(0.91,0.75,0.65))
        draw_colored_polygon(PackedVector2Array([Vector2(pos.x-10,pos.y-46-bob),Vector2(pos.x-5,pos.y-57-bob),Vector2(pos.x+8,pos.y-54-bob),Vector2(pos.x+11,pos.y-43-bob),Vector2(pos.x+4,pos.y-48-bob)]), Color(0.08,0.20,0.28))
    if name != "":
        var plate_width := maxf(38.0, name.length() * 5.5 + 12.0)
        var plate := Rect2(pos.x - plate_width * 0.5, pos.y - 74, plate_width, 13)
        draw_rect(plate, Color(0.025, 0.035, 0.06, 0.88), true)
        draw_rect(Rect2(plate.position, Vector2(plate.size.x, 1)), Color(0.89, 0.70, 0.48, 0.72), true)
        _text(Vector2(plate.position.x + 5, plate.position.y + 10), name, 7, Color(1.0, 0.94, 0.83))

func _draw_hud() -> void:
    _panel(Rect2(8, 8, 218, 70), Color(0.025, 0.035, 0.065, 0.93), Color(0.78, 0.61, 0.43))
    var main_member: Dictionary = party[0] if not party.is_empty() else {}
    if not main_member.is_empty():
        _text(Vector2(20, 25), "%s  Nv.%d" % [main_member.name, main_member.level], 10, Color(1.0, 0.87, 0.69))
        _text(Vector2(20, 41), "HP", 7, Color(0.83, 0.88, 0.91))
        _meter(Vector2(43, 36), 105, float(main_member.hp), float(main_member.max_hp), Color(0.30, 0.78, 0.56))
        _text(Vector2(154, 41), "%d/%d" % [main_member.hp, main_member.max_hp], 7, Color(0.80, 0.91, 0.84))
        _text(Vector2(20, 56), "MP", 7, Color(0.83, 0.88, 0.91))
        _meter(Vector2(43, 51), 105, float(main_member.mp), float(main_member.max_mp), Color(0.39, 0.62, 0.94))
        _text(Vector2(154, 56), "%d/%d" % [main_member.mp, main_member.max_mp], 7, Color(0.79, 0.86, 1.0))
    _text(Vector2(20, 70), "◈ %d Mon" % inventory.gold, 8, Color(1.0, 0.82, 0.52))
    var objective := "Fale com Hikari" if quest_stage == 0 else ("Encontre o fragmento" if quest_stage == 1 else ("Purifique o santuário" if not boss_defeated else "Retorne para Hikari"))
    if chapter_system.current_id == "chapter_02":
        objective = "Encontre Nami no porto" if chapter2_stage == 1 and not nami_recruited else ("Abra o selo nas Grutas de Aomi" if chapter2_stage == 1 else ("Atravesse o santuário submerso" if chapter2_stage == 2 else "As marés foram restauradas"))
    elif chapter_system.current_id == "chapter_03":
        objective = "Reúna 3 Sementes de Midori (%d/3)" % inventory.count("midori_seed") if inventory.count("midori_seed") < 3 else "Atravesse o Santuário das Raízes"
    elif chapter_system.current_id == "chapter_04":
        objective = "Reúna 3 Sinos Celestiais (%d/3)" % inventory.count("shiro_bell") if inventory.count("shiro_bell") < 3 else "Entre no Observatório do Firmamento"
    elif chapter_system.current_id == "chapter_05":
        objective = "Recupere 3 Memórias (%d/3)" % inventory.count("kuro_memory") if inventory.count("kuro_memory") < 3 else "Atravesse o Abismo do Esquecimento"
    _panel(Rect2(390, 8, 242, 64), Color(0.025, 0.035, 0.065, 0.93), Color(0.78, 0.61, 0.43))
    _text(Vector2(403, 21), chapter_system.get_title(), 7, Color(0.83, 0.67, 0.49))
    _text(Vector2(403, 33), chapter_system.get_objective(), 6, Color(0.72, 0.76, 0.82))
    _text(Vector2(403, 47), "OBJETIVO ATUAL", 6, Color(0.83, 0.67, 0.49))
    _text(Vector2(403, 62), objective, 7, Color(0.97, 0.90, 0.78))
    draw_rect(Rect2(8, 332, 624, 20), Color(0.018, 0.025, 0.045, 0.82), true)
    draw_line(Vector2(8, 332), Vector2(632, 332), Color(0.70, 0.53, 0.42, 0.42), 1.0)
    _text(Vector2(17, 346), "SHIFT correr   E interagir   I itens   Q missões   B bestiário   G acampar   ESC menu", 7, Color(0.80, 0.82, 0.85))

func _draw_dialogue() -> void:
    _panel(Rect2(22, 238, 596, 110), Color(0.025, 0.035, 0.075, 0.98), Color(0.88, 0.69, 0.47))
    var speaker := "AKIRA"
    var portrait_id := "akira"
    if dialogue_event.begins_with("hikari"):
        speaker = "HIKARI"
        portrait_id = "hikari"
    elif dialogue_event.begins_with("elder"):
        speaker = "ANCIÃO"
        portrait_id = "elder"
    elif dialogue_event == "raiden_recruit":
        speaker = "RAIDEN"
        portrait_id = "raiden"
    elif dialogue_event == "nami_recruit":
        speaker = "NAMI"
        portrait_id = "nami"
    elif dialogue_event.begins_with("sora"):
        speaker = "SORA"
        portrait_id = "yume"
    elif dialogue_event.begins_with("ren"):
        speaker = "REN"
        portrait_id = "raiden"
    elif dialogue_event.begins_with("mio"):
        speaker = "MIO"
        portrait_id = "hikari"
    var portrait: Texture2D = textures.get(portrait_id)
    draw_rect(Rect2(34, 250, 66, 80), Color(0.10, 0.075, 0.10, 0.95), true)
    draw_rect(Rect2(34, 250, 66, 80), Color(0.72, 0.50, 0.43, 0.82), false, 1.0)
    if portrait != null:
        draw_texture_rect(portrait, Rect2(43, 258, 48, 64), false)
    elif portrait_id == "nami":
        draw_circle(Vector2(67,273), 15, Color(0.91,0.75,0.65))
        draw_colored_polygon(PackedVector2Array([Vector2(48,274),Vector2(54,251),Vector2(77,250),Vector2(86,274),Vector2(74,265),Vector2(58,266)]), Color(0.08,0.20,0.28))
        draw_rect(Rect2(47,288,40,35), Color(0.20,0.63,0.72), true)
    _text(Vector2(112, 261), speaker, 8, Color(1.0, 0.79, 0.58))
    if dialogue_index < dialogue_lines.size():
        var line := dialogue_lines[dialogue_index]
        var shown := int(dialogue_reveal)
        var split_at := 68
        if line.length() > split_at:
            var word_break := line.rfind(" ", split_at)
            if word_break > 30:
                split_at = word_break
            _text(Vector2(112, 285), line.substr(0, mini(shown, split_at)), 10, Color(0.96, 0.94, 0.88))
            if shown > split_at:
                _text(Vector2(112, 304), line.substr(split_at, shown - split_at).strip_edges(), 10, Color(0.96, 0.94, 0.88))
        else:
            _text(Vector2(112, 291), line.substr(0, shown), 10, Color(0.96, 0.94, 0.88))
    _text(Vector2(500, 334), "ENTER / E  ▶", 8, Color(0.94, 0.78, 0.55))

func _draw_menu() -> void:
    _panel(Rect2(92, 42, 456, 276), Color(0.035,0.045,0.08,0.98), Color(0.83,0.68,0.43))
    var heading := menu_page.to_upper()
    _text(Vector2(116, 70), heading, 15, Color(1.0,0.84,0.61))
    if menu_page == "pause":
        var opts := ["Voltar ao jogo", "Salvar campanha", "Ver grupo", "Efeitos de batalha: %s" % ("sim" if effects_enabled else "não"), "Bestiário", "Sair para o título", "Trilha sonora: %s" % ("ligada" if audio_system.music_enabled else "desligada")]
        for i in range(opts.size()): _text(Vector2(130, 116+i*35), ("▶ " if i==menu_index else "  ")+opts[i], 12, Color(1.0,0.86,0.65) if i==menu_index else Color(0.83,0.84,0.88))
    elif menu_page == "save_slots":
        for i in range(3):
            var label := "Slot %d  •  %s" % [i + 1, "ocupado" if save_system.has_save(i + 1) else "vazio"]
            _text(Vector2(130, 116+i*35), ("▶ " if i==menu_index else "  ")+label, 11, Color(1.0,0.86,0.65) if i==menu_index else Color(0.83,0.84,0.88))
        _text(Vector2(130, 221), ("▶ " if menu_index==3 else "  ")+"Voltar", 11, Color(1.0,0.86,0.65) if menu_index==3 else Color(0.83,0.84,0.88))
    elif menu_page == "inventory":
        var ids: Array = inventory.items.keys()
        if target_index < party.size():
            _text(Vector2(120, 91), "Usando ou equipando em: %s" % party[target_index].name, 8, Color(0.7,0.86,0.83))
        if ids.is_empty(): _text(Vector2(120,115), "Inventário vazio.", 11)
        for i in range(ids.size()):
            var data: Dictionary = Database.item_data(str(ids[i]))
            _text(Vector2(120, 110+i*25), ("▶ " if i==menu_index else "  ")+"%s  x%d" % [data.get("name",ids[i]), inventory.count(str(ids[i]))], 10, Color(1,0.86,0.65) if i==menu_index else Color(0.83,0.84,0.88))
            if i==menu_index: _text(Vector2(120, 280), str(data.get("description", "")), 9, Color(0.7,0.85,0.86))
    elif menu_page == "quests":
        var values: Array = quests.quests.values()
        for i in range(values.size()):
            var q: Dictionary = values[i]
            var y := 105 + i * 35
            _text(Vector2(120, y), ("▶ " if i==menu_index else "  ")+str(q.title), 9, Color(1,0.86,0.65) if i==menu_index else Color(0.83,0.84,0.88))
            _text(Vector2(140, y + 14), "%s • %d/%d" % [q.status, int(q.get("progress",0)), int(q.get("target",1))], 7, Color(0.72,0.78,0.82))
    elif menu_page == "bestiary":
        if bestiary_ids.is_empty():
            _text(Vector2(120, 125), "Nenhuma criatura registrada ainda.", 11)
            _text(Vector2(120, 151), "Explore o mundo e enfrente inimigos para preencher o bestiário.", 8, Color(0.72,0.78,0.82))
        else:
            for i in range(bestiary_ids.size()):
                var enemy_id := str(bestiary_ids[i])
                var entry: Dictionary = bestiary.get_entry(enemy_id)
                var y := 102 + i * 22
                _text(Vector2(120, y), ("▶ " if i == menu_index else "  ") + str(entry.name), 10, Color(1,0.86,0.65) if i == menu_index else Color(0.83,0.84,0.88))
                _text(Vector2(350, y), "Encontros %d  •  Vitórias %d" % [entry.seen, entry.defeated], 7, Color(0.72,0.86,0.82))
                if i == menu_index:
                    _text(Vector2(120, 275), str(entry.description), 8, Color(0.70,0.85,0.86))
    elif menu_page == "party":
        for i in range(party.size()):
            var member: Dictionary = party[i]
            _text(Vector2(120, 112+i*38), ("▶ " if i==menu_index else "  ")+"%s • %s • Nv.%d" % [member.name, member.role, member.level], 10, Color(1,0.86,0.65) if i==menu_index else Color(0.83,0.84,0.88))
            _text(Vector2(145, 128+i*38), "HP %d/%d  MP %d/%d  ATK %d  DEF %d" % [member.hp, member.max_hp, member.mp, member.max_mp, member.atk, member.def], 8, Color(0.72,0.86,0.82))
    var help := "↑↓ navegar  ENTER selecionar  ESC voltar"
    if menu_page == "bestiary": help = "B ou ESC voltar • Registros de criaturas encontradas"
    _text(Vector2(116, 302), help, 9, Color(0.71,0.73,0.79))

func _draw_combat() -> void:
    draw_rect(Rect2(0, 0, 640, 360), Color(0.035, 0.04, 0.075), true)
    var is_boss := false
    for foe in combat.enemies:
        if bool(foe.get("boss", false)):
            is_boss = true
    if effects_enabled and shake_time > 0.0:
        draw_set_transform(Vector2(sin(visual_time * 90.0), cos(visual_time * 70.0)) * shake_time * 14.0)
    VisualFX.draw_battle_backdrop(self, visual_time, is_boss)
    draw_rect(Rect2(0, 205, 640, 155), Color(0.025, 0.035, 0.06, 0.94), true)
    draw_line(Vector2(0, 205), Vector2(640, 205), Color(0.72, 0.50, 0.47, 0.35), 1.0)
    for i in range(min(3, party.size())):
        var member: Dictionary = party[i]
        var x := 78.0 + float(i) * 82.0
        var y := 155.0 + sin(visual_time * 2.2 + float(i)) * 1.2
        var sprite_id := str(member.get("sprite", "akira"))
        var portrait: Texture2D = textures.get(sprite_id)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x - 17, 178), Vector2(x - 11, 173), Vector2(x + 11, 173),
            Vector2(x + 17, 178), Vector2(x + 11, 182), Vector2(x - 11, 182)
        ]), Color(0.01, 0.015, 0.03, 0.52))
        if sheets.has(sprite_id):
            draw_texture_rect_region(sheets[sprite_id], Rect2(x - 24, roundf(y) - 62, 48, 64), CharacterSprite.frame_rect("right", 0))
        elif portrait != null:
            draw_texture_rect(portrait, Rect2(x - 21, y - 54, 42, 56), false)
        if i == combat.turn_index and mode == "combat":
            _text(Vector2(x - 5, 92), "▼", 11, Color(1.0, 0.86, 0.4))
        _text(Vector2(x - 25, 188), str(member.get("name", "")), 7, Color(0.85, 0.90, 0.93))
    for i in range(combat.enemies.size()):
        var enemy: Dictionary = combat.enemies[i]
        var x := 420.0 + float(i) * 82.0
        var tex: Texture2D = textures.get(str(enemy.get("sprite", "oni")))
        var enemy_scale := 1.0 if not bool(enemy.get("boss", false)) else 1.45
        var sprite_size := Vector2(54, 58) * enemy_scale
        var sprite_y := 128.0 - sin(visual_time * 2.0 + float(i) * 1.6) * 1.4
        draw_colored_polygon(PackedVector2Array([
            Vector2(x - 22 * enemy_scale, 169), Vector2(x - 14 * enemy_scale, 164),
            Vector2(x + 14 * enemy_scale, 164), Vector2(x + 22 * enemy_scale, 169),
            Vector2(x + 14 * enemy_scale, 174), Vector2(x - 14 * enemy_scale, 174)
        ]), Color(0.01, 0.012, 0.025, 0.62))
        if str(enemy.get("id", "")) == "ryujin":
            draw_colored_polygon(PackedVector2Array([Vector2(x-48,sprite_y+8),Vector2(x-27,sprite_y-20),Vector2(x-4,sprite_y-31),Vector2(x+26,sprite_y-20),Vector2(x+48,sprite_y+8),Vector2(x+24,sprite_y+27),Vector2(x-28,sprite_y+25)]), Color(0.10,0.48,0.60))
            draw_colored_polygon(PackedVector2Array([Vector2(x-26,sprite_y-20),Vector2(x-45,sprite_y-43),Vector2(x-12,sprite_y-33)]), Color(0.35,0.76,0.79))
            draw_colored_polygon(PackedVector2Array([Vector2(x+23,sprite_y-20),Vector2(x+45,sprite_y-43),Vector2(x+12,sprite_y-33)]), Color(0.35,0.76,0.79))
            draw_circle(Vector2(x+13,sprite_y-4), 3.0, Color(1.0,0.78,0.39))
        elif tex != null:
            draw_texture_rect(tex, Rect2(Vector2(x, sprite_y) - sprite_size * 0.5, sprite_size), false)
        if i == target_index and int(enemy.hp) > 0 and mode == "combat":
            draw_arc(Vector2(x, 169), 26.0 * enemy_scale, 0.0, TAU, 32, Color(1.0, 0.86, 0.4), 1.5)
            _text(Vector2(x - 5, 76), "▼", 11, Color(1.0, 0.86, 0.4))
        _text(Vector2(x - 35, 88), str(enemy.name), 7, Color(1.0, 0.84, 0.79))
        var bar_w := 56.0
        draw_rect(Rect2(x - 28, 96, bar_w, 5), Color(0.18, 0.08, 0.11), true)
        draw_rect(Rect2(x - 27, 97, (bar_w - 2.0) * clampf(float(enemy.hp) / maxf(1.0, float(enemy.max_hp)), 0.0, 1.0), 3), Color(0.84, 0.26, 0.34), true)
    draw_set_transform(Vector2.ZERO)
    _draw_combat_fx()
    _panel(Rect2(12, 226, 300, 122), Color(0.025, 0.035, 0.075, 0.98), Color(0.79, 0.65, 0.43))
    _text(Vector2(27, 246), "GRUPO", 9, Color(1, 0.84, 0.61))
    for i in range(min(3, party.size())):
        var member: Dictionary = party[i]
        var y := 266 + i * 25
        _text(Vector2(27, y), "%s  Nv.%d" % [member.name, member.level], 8)
        _meter(Vector2(128, y - 5), 74, float(member.hp), float(member.max_hp), Color(0.30, 0.78, 0.56))
        _text(Vector2(208, y), "%d/%d" % [member.hp, member.max_hp], 7, Color(0.72, 0.91, 0.80))
        _text(Vector2(265, y), "MP %d" % member.mp, 7, Color(0.70, 0.82, 1.0))
    _panel(Rect2(326, 226, 302, 122), Color(0.025, 0.035, 0.075, 0.98), Color(0.79, 0.65, 0.43))
    if menu_page == "battle":
        var actor: Dictionary = combat.current_actor()
        _text(Vector2(340, 246), "TURNO: %s" % actor.get("name", "-"), 9, Color(1, 0.84, 0.61))
        var opts := ["Ataque", "Habilidade", "Defender", "Item", "Sincronia (%d%%)" % combat.sync_meter, "Fugir"]
        for i in range(opts.size()):
            var x := 342.0 if i < 3 else 488.0
            var y := 270.0 + float(i % 3) * 22.0
            if i == combat_index:
                draw_rect(Rect2(x - 3, y - 12, 135, 16), Color(0.27, 0.12, 0.16, 0.94), true)
            _text(Vector2(x, y), ("▶ " if i == combat_index else "  ") + opts[i], 8, Color(1, 0.86, 0.65) if i == combat_index else Color(0.82, 0.84, 0.89))
    elif menu_page == "skills":
        _text(Vector2(340, 246), "HABILIDADES", 9, Color(1, 0.84, 0.61))
        var skills := _current_skills()
        for i in range(skills.size()):
            var data: Dictionary = Database.skill_data(str(skills[i]))
            if i == sub_index:
                draw_rect(Rect2(338, 258 + i * 18, 280, 16), Color(0.27, 0.12, 0.16, 0.94), true)
            _text(Vector2(344, 270 + i * 18), ("▶ " if i == sub_index else "  ") + "%s  MP %d" % [data.get("name", "?"), data.get("cost", 0)], 8, Color(1, 0.86, 0.65) if i == sub_index else Color(0.82, 0.84, 0.89))
    elif menu_page == "items":
        _text(Vector2(340, 246), "ITENS DE COMBATE", 9, Color(1, 0.84, 0.61))
        var ids := _combat_item_ids()
        for i in range(ids.size()):
            var data: Dictionary = Database.item_data(str(ids[i]))
            if i == sub_index:
                draw_rect(Rect2(338, 258 + i * 18, 280, 16), Color(0.27, 0.12, 0.16, 0.94), true)
            _text(Vector2(344, 270 + i * 18), ("▶ " if i == sub_index else "  ") + "%s x%d" % [data.get("name", ids[i]), inventory.count(str(ids[i]))], 8, Color(1, 0.86, 0.65) if i == sub_index else Color(0.82, 0.84, 0.89))
    var recent: Array = combat.log.slice(max(0, combat.log.size() - 2), combat.log.size())
    if not recent.is_empty():
        _text(Vector2(18, 216), str(recent[recent.size() - 1]), 7, Color(0.94, 0.86, 0.78))

func _draw_combat_end() -> void:
    _panel(Rect2(170, 118, 300, 116), Color(0.025,0.035,0.06,0.98), Color(0.85,0.7,0.46))
    var title := "VITÓRIA" if combat.result == "victory" else ("RECUO" if combat.result == "escaped" else "DERROTA")
    _text(Vector2(250, 153), title, 22, Color(1.0,0.84,0.6))
    _text(Vector2(207, 184), "A batalha terminou.", 10)
    _text(Vector2(225, 215), "ENTER para continuar", 9, Color(0.8,0.83,0.88))

func _draw_shop() -> void:
    _panel(Rect2(115, 38, 410, 284), Color(0.035,0.045,0.08,0.98), Color(0.83,0.68,0.43))
    _text(Vector2(140, 68), "MERCADOR DA VILA", 15, Color(1,0.84,0.61))
    _text(Vector2(140, 88), "Mon: %d" % inventory.gold, 9, Color(0.98,0.82,0.48))
    for i in range(shop_stock.size()):
        var item: Dictionary = Database.item_data(str(shop_stock[i]))
        _text(Vector2(150, 125+i*36), ("▶ " if i==selected_shop_item else "  ")+"%s  •  %d Mon" % [item.name, item.price], 10, Color(1,0.86,0.65) if i==selected_shop_item else Color(0.83,0.84,0.88))
    _text(Vector2(140, 290), "↑↓ escolher  ENTER comprar  ESC sair", 9, Color(0.71,0.73,0.79))

func _draw_ending() -> void:
    draw_rect(Rect2(0,0,640,360), Color(0.04,0.045,0.09), true)
    draw_circle(Vector2(510,82), 42, Color(0.85,0.68,0.72,0.8))
    for i in range(36):
        var x := float((i*83)%640)
        var y := float((i*31)%360)
        draw_circle(Vector2(x,y), 2, Color(0.95,0.7,0.78,0.7))
    _text(Vector2(115, 102), "OS CINCO CRISTAIS VOLTARAM A RESPLANDECER", 15, Color(1,0.85,0.65))
    _text(Vector2(115, 145), "Akira e seus aliados restauraram o equilíbrio entre os mundos.", 10)
    _text(Vector2(115, 169), "Kage-no-Kami finalmente teve sua história compreendida.", 10)
    _text(Vector2(115, 245), "KOKORO NO KISEKI", 20, Color(0.95,0.78,0.68))
    _text(Vector2(115, 290), "FIM DA JORNADA PRINCIPAL", 10, Color(0.76,0.8,0.86))
    _text(Vector2(115, 330), "ENTER para voltar ao título", 9, Color(0.84,0.8,0.72))

func _draw_game_over() -> void:
    draw_rect(Rect2(0,0,640,360), Color(0.07,0.025,0.05), true)
    _text(Vector2(218, 140), "O GRUPO FOI DERROTADO", 17, Color(1.0,0.72,0.72))
    _text(Vector2(170, 195), "Os moradores encontraram vocês e os levaram de volta à vila.", 9)
    _text(Vector2(240, 240), "ENTER para continuar", 10, Color(1.0,0.86,0.65))

func _draw_credits() -> void:
    draw_rect(Rect2(0,0,640,360), Color(0.035,0.035,0.07), true)
    _text(Vector2(275, 80), "CRÉDITOS", 18, Color(1.0,0.84,0.61))
    _text(Vector2(180, 130), "KOKORO NO KISEKI", 16)
    _text(Vector2(180, 165), "Conceito, design e desenvolvimento: Projeto independente", 9)
    _text(Vector2(180, 187), "Arte: pixel art original gerada para o protótipo", 9)
    _text(Vector2(180, 209), "Música: síntese original para a versão de demonstração", 9)
    _text(Vector2(180, 260), "ENTER para voltar", 10, Color(0.84,0.8,0.72))

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and mode == "world":
        _save_game()