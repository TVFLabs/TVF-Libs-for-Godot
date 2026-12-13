@icon("res://addons/tvf_libs/icons/visibility_button.svg")
## A button that changes a [Node]'s visibility when pressed.
class_name VisibilityButton extends Button

enum VisibilityMode { 
## Toggle the [member target]'s visibility.
	VISIBILITY_MODE_TOGGLE,
## Hide the [member target] if it's currently visible.
	VISIBILITY_MODE_HIDE,
## Show the [member target] if it's currently hidden.
	VISIBILITY_MODE_SHOW,
## Hide all siblings of 
## the [member target], then show the [member target] if it's currently hidden.
	VISIBILITY_MODE_HIDE_SIBLINGS_THEN_SHOW
}

## The [Node] to change the visibility of.
@export var target:Node
## How to alter the [member target]'s visibility.
@export_custom(PROPERTY_HINT_ENUM, "Toggle,Hide,Show,Hide Siblings Then Show")
var mode:VisibilityMode = VisibilityMode.VISIBILITY_MODE_TOGGLE

func _ready() -> void:
	connect("pressed", _on_pressed)

func _on_pressed() -> void:
	if target != null:
		match mode:
			VisibilityMode.VISIBILITY_MODE_TOGGLE:
				target.visible = !target.visible
			VisibilityMode.VISIBILITY_MODE_HIDE:
				target.hide()
			VisibilityMode.VISIBILITY_MODE_SHOW:
				target.show()
			VisibilityMode.VISIBILITY_MODE_HIDE_SIBLINGS_THEN_SHOW:
				if !target.visible:
					for sibling:Node in target.get_parent().get_children():
						if sibling.has_method("hide"):
							sibling.hide()
					target.show()
	
