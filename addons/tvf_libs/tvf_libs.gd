@tool
extends EditorPlugin

var dock:EditorDock

func _enter_tree() -> void:
	var dock_scene:Node = preload("res://addons/tvf_libs/scenes/quick_setup_dock.tscn").instantiate()
	dock_scene.plugin = self
	
	dock = EditorDock.new()
	dock.add_child(dock_scene)
	dock.title = "Quick Setup"
	dock.global = true
	dock.available_layouts = EditorDock.DOCK_LAYOUT_HORIZONTAL | EditorDock.DOCK_LAYOUT_FLOATING
	
	dock.default_slot = EditorDock.DOCK_SLOT_BOTTOM_L
	
	if ProjectSettings.get_setting("tvf_libs/quick_setup_dock/already_initialized", false):
		dock.default_slot = EditorDock.DOCK_SLOT_NONE
	
	add_dock(dock)
	
	add_custom_type("DataLoader", "Node", load("res://addons/tvf_libs/scripts/data_loader.gd"), load("res://addons/tvf_libs/icons/data_loader.svg"))
	add_custom_type("NodeHolder", "Control", load("res://addons/tvf_libs/scripts/node_holder.gd"), load("res://addons/tvf_libs/icons/node_holder.svg"))
	add_custom_type("PipMeter", "FlowContainer", load("res://addons/tvf_libs/scripts/pip_meter.gd"), load("res://addons/tvf_libs/icons/pip_meter.svg"))
	add_custom_type("SceneTransferButton", "Button", load("res://addons/tvf_libs/scripts/scene_transfer_button.gd"), load("res://addons/tvf_libs/icons/scene_transfer_button.svg"))
	add_custom_type("VisibilityButton", "Button", load("res://addons/tvf_libs/scripts/visibility_button.gd"), load("res://addons/tvf_libs/icons/visibility_button.svg"))

func _exit_tree() -> void:
	remove_dock(dock)
	dock.queue_free()
	
	remove_custom_type("DataLoader")
	remove_custom_type("NodeHolder")
	remove_custom_type("PipMeter")
	remove_custom_type("SceneTransferButton")
	remove_custom_type("VisibilityButton")
