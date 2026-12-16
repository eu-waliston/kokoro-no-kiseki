class_name WorldTransitionSystem
extends Node
## Fade global de mundo com callback executado no ponto de troca.

var alpha := 0.0
var active := false

func is_active() -> bool:
    return active

func play(on_swap: Callable, fade_out: float = 0.18, fade_in: float = 0.22) -> bool:
    if active:
        return false
    active = true
    var tween := create_tween()
    tween.tween_property(self, "alpha", 1.0, maxf(0.01, fade_out))
    tween.tween_callback(func():
        if on_swap.is_valid():
            on_swap.call()
    )
    tween.tween_property(self, "alpha", 0.0, maxf(0.01, fade_in))
    tween.tween_callback(func(): active = false)
    return true
