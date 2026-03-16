## Handles screen transitions with a full-screen fade-to-black overlay.
## Call change_screen() to swap the active screen with a fade transition.
extends Node

var _screen_container: Node = null
var _overlay: ColorRect = null
var _current_screen: Node = null
var _is_transitioning: bool = false

# ─────────────────────────────────────────────
# INITIALIZATION
# ─────────────────────────────────────────────
## Called by main.gd _ready() to wire up the container and overlay nodes.
func initialize(screen_container: Node, overlay: ColorRect) -> void:
	_screen_container = screen_container
	_overlay = overlay
	_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Load the first screen without a transition animation.
func load_initial_screen(scene_path: String) -> void:
	if _screen_container == null:
		push_error("SceneManager: not initialized. Call initialize() first.")
		return
	var packed: PackedScene = load(scene_path)
	if packed == null:
		push_error("SceneManager: could not load scene '%s'" % scene_path)
		return
	_current_screen = packed.instantiate()
	_screen_container.add_child(_current_screen)

# ─────────────────────────────────────────────
# TRANSITION
# ─────────────────────────────────────────────
## Fade to black, swap screen, fade back in.
func change_screen(scene_path: String) -> void:
	if _is_transitioning:
		return
	if _screen_container == null:
		push_error("SceneManager: not initialized.")
		return
	_is_transitioning = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	# Fade out.
	var tween_out: Tween = _overlay.create_tween()
	tween_out.tween_property(_overlay, "color:a", 1.0, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	await tween_out.finished

	# Swap scene.
	if is_instance_valid(_current_screen):
		_current_screen.queue_free()
		_current_screen = null
	await get_tree().process_frame  # Let queue_free propagate.

	var packed: PackedScene = load(scene_path)
	if packed == null:
		push_error("SceneManager: could not load scene '%s'" % scene_path)
		_is_transitioning = false
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	_current_screen = packed.instantiate()
	_screen_container.add_child(_current_screen)

	# Fade in.
	var tween_in: Tween = _overlay.create_tween()
	tween_in.tween_property(_overlay, "color:a", 0.0, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tween_in.finished

	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
