extends SceneTree

const CharacterSprite = preload("res://scripts/visual/character_sprite.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    assert(CharacterSprite.frame_rect("down", 0).position == Vector2(0, 0), "Down row must be first.")
    assert(CharacterSprite.frame_rect("left", 0).position == Vector2(0, 64), "Left row must be second.")
    assert(CharacterSprite.frame_rect("right", 0).position == Vector2(0, 128), "Right row must be third.")
    assert(CharacterSprite.frame_rect("up", 0).position == Vector2(0, 192), "Up row must be fourth.")
    assert(CharacterSprite.frame_rect("down", 3).position == Vector2(144, 0), "Fourth frame must use the last column.")
    assert(CharacterSprite.frame_rect("unknown", 0).position == Vector2(0, 0), "Unknown direction must safely fall back to down.")
    assert(CharacterSprite.animation_frame(0.25, true, 8.0) == 2, "Animation frame should advance at 8 FPS.")
    assert(CharacterSprite.animation_frame(0.50, true, 8.0) == 0, "Animation should loop after four frames.")
    assert(CharacterSprite.animation_frame(3.0, false, 8.0) == 0, "Idle must use the first frame.")
    assert(CharacterSprite.animation_frame(3.0, true, 0.0) == 0, "Zero FPS must be safe.")

    print("KOKORO_CHARACTER_SPRITE_TEST_OK")
    quit(0)
