## Root scene. Wires SceneManager to the screen container and transition overlay.
extends Node

@onready var _screen_container: Node       = $ScreenContainer
@onready var _transition_overlay: ColorRect = $TransitionLayer/TransitionOverlay


func _ready() -> void:
	SceneManager.initialize(_screen_container, _transition_overlay)
	SceneManager.load_initial_screen("res://scenes/screens/character_creation.tscn")
