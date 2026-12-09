@tool
extends VBoxContainer

var plugin:EditorPlugin
var presses:int = 0

func _ready() -> void:
	reset_initialize_project_settings_button()
	if !$InitializeProjectSettings/Button.is_connected("pressed", _on_initialize_project_settings_button_pressed):
		$InitializeProjectSettings/Button.connect("pressed", _on_initialize_project_settings_button_pressed)
	if !$ConfirmTimer.is_connected("timeout", _on_confirm_timer_timeout):
		$ConfirmTimer.connect("timeout", _on_confirm_timer_timeout)
	
	if ProjectSettings.get_setting("tvf_libs/quick_setup_dock/already_initialized", false):
		load_settings()
	else:
		reset_settings()

func reset_initialize_project_settings_button() -> void:
	presses = 0
	$InitializeProjectSettings/Button.text = "Initialize Project Settings"
	$InitializeProjectSettings/Button.modulate = Color.WHITE

func _on_initialize_project_settings_button_pressed() -> void:
	if presses == 0:
		presses += 1
		$InitializeProjectSettings/Button.text = "Are You Sure?"
		$InitializeProjectSettings/Button.modulate = Color.RED
	else:
		reset_initialize_project_settings_button()
		
		ProjectSettings.set("tvf_libs/quick_setup_dock/already_initialized", true)
		ProjectSettings.set_as_internal("tvf_libs/quick_setup_dock/already_initialized", true)
	
		set_settings()
		
		var parent:Node = get_parent()
		if parent is EditorDock:
			parent.close()

func _on_confirm_timer_timeout() -> void:
	reset_initialize_project_settings_button()

func load_settings() -> void:
	$PropertiesScroll/Properties/Resolution/XValue.value = ProjectSettings.get_setting(
			"display/window/size/viewport_width", 1152)
	$PropertiesScroll/Properties/Resolution/YValue.value = ProjectSettings.get_setting(
		"display/window/size/viewport_height", 648)
	$PropertiesScroll/Properties/WindowMode/Value.select(ProjectSettings.get_setting(
		"display/window/size/mode", 0))
	$PropertiesScroll/Properties/Advanced/AdvancedProperties/AddGlobalsAutoload/Value.button_pressed = false
	$PropertiesScroll/Properties/Advanced/AdvancedProperties/ConvertTextResourcesToBinary/Value.button_pressed = ProjectSettings.get_setting(
		"editor/export/convert_text_resources_to_binary", true)


func reset_settings() -> void:
	$PropertiesScroll/Properties/Resolution/XValue.value = 1920
	$PropertiesScroll/Properties/Resolution/YValue.value = 1080
	$PropertiesScroll/Properties/WindowMode/Value.select(0)
	$PropertiesScroll/Properties/Advanced/AdvancedProperties/AddGlobalsAutoload/Value.button_pressed = true
	$PropertiesScroll/Properties/Advanced/AdvancedProperties/ConvertTextResourcesToBinary/Value.button_pressed = false


func set_settings() -> void:
	ProjectSettings.set(
		"display/window/size/viewport_width",
		$PropertiesScroll/Properties/Resolution/XValue.value)
	ProjectSettings.set(
		"display/window/size/viewport_height",
		$PropertiesScroll/Properties/Resolution/YValue.value)
	ProjectSettings.set(
		"display/window/size/mode",
		$PropertiesScroll/Properties/WindowMode/Value.selected)
	
	if $PropertiesScroll/Properties/Advanced/AdvancedProperties/AddGlobalsAutoload/Value.button_pressed:
		if !FileAccess.file_exists("res://globals.gd"):
			var file:FileAccess = FileAccess.open("res://globals.gd", FileAccess.WRITE_READ)
			file.store_string("extends Node\n")
			file.close()
			plugin.add_autoload_singleton("Globals", "res://globals.gd")
			EditorInterface.get_resource_filesystem().scan()
	
	ProjectSettings.set(
		"editor/export/convert_text_resources_to_binary",
		$PropertiesScroll/Properties/Advanced/AdvancedProperties/ConvertTextResourcesToBinary/Value.button_pressed)
