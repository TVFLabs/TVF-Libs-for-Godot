@icon("res://addons/tvf_libs/icons/scene_transfer_button.svg")
## A button that changes the current scene to a [PackedScene] when pressed.
class_name SceneTransferButton extends Button

## The [PackedScene] to change to when the button is pressed.
@export var scene:PackedScene

func _ready() -> void:
	connect("pressed", _on_pressed)

func _on_pressed() -> void:
	get_tree().change_scene_to_packed(scene)
