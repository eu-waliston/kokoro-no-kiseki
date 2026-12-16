extends RefCounted
## Helpers for the 4x4 directional Akira spritesheet.
## Sheet layout: rows down/left/right/up, columns are animation frames.

const FRAME_WIDTH := 48
const FRAME_HEIGHT := 64
const FRAME_COUNT := 4
const DIRECTION_ROWS := {
    "down": 0,
    "left": 1,
    "right": 2,
    "up": 3
}

static func frame_rect(direction: String, frame_index: int) -> Rect2:
    var row: int = int(DIRECTION_ROWS.get(direction, 0))
    var column: int = posmod(frame_index, FRAME_COUNT)
    return Rect2(
        Vector2(column * FRAME_WIDTH, row * FRAME_HEIGHT),
        Vector2(FRAME_WIDTH, FRAME_HEIGHT)
    )

static func animation_frame(time_seconds: float, moving: bool, fps: float = 8.0) -> int:
    if not moving or fps <= 0.0:
        return 0
    var elapsed := maxf(time_seconds, 0.0)
    return int(floor(elapsed * fps)) % FRAME_COUNT
