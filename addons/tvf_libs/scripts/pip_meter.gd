@tool
@icon("res://addons/tvf_libs/icons/pip_meter.svg")
## A bar or grid made of icons that change when the meter's [member value]
## changes.
class_name PipMeter extends FlowContainer

## The total number of non-bonus pips.
@export_range(0, 100, 1, "or_greater") var max_value:int = 10:
	set(new):
		max_value = new
		if value > max_value:
			value = max_value
		emit_signal("max_value_changed", [value])
		emit_signal("changed")
		_update_max_value()
	get():
		return max_value
## The current number of filled non-bonus pips.
@export_range(0, 100, 0.01, "or_greater") var value:float = 0.0:
	set(new):
		value = new
		if value > max_value:
			value = max_value
		emit_signal("value_changed", [value])
		emit_signal("changed")
		_update_pips()
	get():
		return value
## The current number of bonus pips.
@export_range(0, 100, 0.01, "or_greater") var bonus:float = 0.0:
	set(new):
		bonus = new
		emit_signal("bonus_changed", [value])
		emit_signal("changed")
		_update_max_value()
	get():
		return bonus
## Whether or not the pips should wrap onto the next row/column when
## no more pips can fit within the meter's [member Control.size] horizontally
## (or vertically if [member FlowContainer.Vertical] is [code]true[/code]).
@export var wrap:bool = true:
	set(new):
		wrap = new
		_update_wrap()
	get():
		return wrap

@export_group("Pips", "pip_")
## The fill direction for each individual pip. See 
## [enum TextureProgressBar.FillMode] for possible values.
@export_enum(
 "Left to Right", "Right to Left", "Top to Bottom", "Bottom to Top",
 "Clockwise", "Counter Clockwise",
 "Bilinear (Left and Right)", "Bilinear (Top and Bottom)",
 "Clockwise and Counter Clockwise")
var pip_fill_mode:int = TextureProgressBar.FILL_LEFT_TO_RIGHT:
	set(new):
		pip_fill_mode = new
		_update_pips()
		notify_property_list_changed()
	get():
		return pip_fill_mode
## The starting angle for radial fill modes. Has no effect if 
## [member pip_fill_mode] is not one of 
## [constant TextureProgressBar.FILL_CLOCKWISE],
## [constant TextureProgressBar.FILL_COUNTER_CLOCKWISE] or
## [constant TextureProgressBar.FILL_CLOCKWISE_AND_COUNTER_CLOCKWISE].
@export_range(0, 360, 0.1, "degrees") var pip_initial_angle:float = 0.0:
	set(new):
		pip_initial_angle = new
		_update_pips()
	get():
		return pip_initial_angle

@export_group("Pips/Textures", "texture_")
## The texture for pips above the meter's current [member value].
@export var texture_empty:Texture2D:
	set(new):
		texture_empty = new
		_update_texture()
	get():
		return texture_empty
## The texture for pips at or below the meter's current [member value].
@export var texture_filled:Texture2D:
	set(new):
		texture_filled = new
		_update_texture()
	get():
		return texture_filled
## The texture for bonus pips above the meter's [member bonus].
@export var texture_bonus:Texture2D:
	set(new):
		texture_bonus = new
		_update_texture()
	get():
		return texture_bonus
@export_group("Pips/Tint", "tint_")
## Multiplies the color of the meter's [member texture_empty] texture.
@export var tint_empty:Color = Color.WHITE:
	set(new):
		tint_empty = new
		_update_pips()
	get():
		return tint_empty
## Multiplies the color of the meter's [member texture_filled] texture.
@export var tint_filled:Color = Color.WHITE:
	set(new):
		tint_filled = new
		_update_pips()
	get():
		return tint_filled
## Multiplies the color of the meter's [member texture_bonus] texture.
@export var tint_bonus:Color = Color.WHITE:
	set(new):
		tint_bonus = new
		_update_pips()
	get():
		return tint_bonus


## An [Array] of [TextureProgressBars]s corresponding to the meter's pips.
@export_storage var pips:Array[TextureProgressBar] = []
var _max_texture_size:Vector2 = Vector2.ZERO
var _old_minimum_size:Vector2 = Vector2.ZERO
var _old_size:Vector2 = Vector2.ZERO

## Emitted when [member value], [member max_value] or 
## [member bonus] changes.
signal changed()
## Emitted when [member value] changes.
signal value_changed(new_value:int)
## Emitted when [member bonus] changes.
signal bonus_changed(new_value:int)
## Emitted when [member max_value] changes.
signal max_value_changed(new_value:int)

func _ready() -> void:
	for child:Node in get_children(true):
		if child is TextureProgressBar:
			child.queue_free()
	pips.clear()
	_max_texture_size = Vector2.ZERO
	if texture_empty != null:
		_max_texture_size = _max_texture_size.max(texture_empty.get_size())
	if texture_filled != null:
		_max_texture_size = _max_texture_size.max(texture_filled.get_size())
	if texture_bonus != null:
		_max_texture_size = _max_texture_size.max(texture_bonus.get_size())
	_update_max_value()
	connect("minimum_size_changed", _on_minimum_size_changed)
	connect("resized", _on_resized)

func _validate_property(property: Dictionary) -> void:
	var radial_fill_modes:Array[int] = [
		TextureProgressBar.FILL_CLOCKWISE,
		TextureProgressBar.FILL_COUNTER_CLOCKWISE,
		TextureProgressBar.FILL_CLOCKWISE_AND_COUNTER_CLOCKWISE
		]
	if property["name"] == "pip_initial_angle" && !(pip_fill_mode in radial_fill_modes):
		property["usage"] &= ~PROPERTY_USAGE_EDITOR

func _on_resized() -> void:
	if wrap:
		_old_size = size

func _on_minimum_size_changed() -> void:
	if wrap:
		_old_minimum_size = custom_minimum_size
	else:
		_update_wrap()

func _add_pip() -> void:
	var new_pip:TextureProgressBar = TextureProgressBar.new()
	new_pip.max_value = 1
	new_pip.step = 0.01
	
	pips.append(new_pip)
	add_child(new_pip)

func _update_pips() -> void:
	for i:int in range(pips.size()):
		if i >= ceil(max_value):
			pips[i].texture_progress = texture_bonus
			pips[i].tint_progress = tint_bonus
			
			if i - max_value >= ceil(bonus):
				pips[i].value = 0.0
			elif i - max_value  < floor(bonus):
				pips[i].value = 1.0
			else:
				pips[i].value = bonus - floor(bonus)
		else:
			pips[i].texture_progress = texture_filled
			pips[i].tint_progress = tint_filled
			pips[i].texture_under = texture_empty
			pips[i].tint_under = tint_empty
			
			if i >= ceil(value):
				pips[i].value = 0.0
			elif i < floor(value):
				pips[i].value = 1.0
			else:
				pips[i].value = value - floor(value)
		
		pips[i].fill_mode = pip_fill_mode
		pips[i].radial_initial_angle = pip_initial_angle
		pips[i].custom_minimum_size = _max_texture_size

func _update_wrap() -> void:
	if wrap:
		custom_minimum_size = _old_minimum_size
		size = _old_size
	else:
		if vertical:
			custom_minimum_size.y = (_max_texture_size.y + get_theme_constant("v_separation")) * pips.size()
		else:
			custom_minimum_size.x = (_max_texture_size.x + get_theme_constant("h_separation")) * pips.size()

func _remove_pip() -> void:
	pips[-1].queue_free()
	pips.remove_at(-1)
	if ceil(max_value) > pips.size():
		max_value = pips.size()

func _update_texture() -> void:
	_max_texture_size = Vector2.ZERO
	if texture_empty != null:
		_max_texture_size = _max_texture_size.max(texture_empty.get_size())
	if texture_filled != null:
		_max_texture_size = _max_texture_size.max(texture_filled.get_size())
	if texture_bonus != null:
		_max_texture_size = _max_texture_size.max(texture_bonus.get_size())
	_update_pips()
	_update_wrap()

func _update_max_value() -> void:
	while pips.size() > ceil(max_value + bonus):
		_remove_pip()
	for i:int in range(ceil(max_value + bonus)):
		if i >= pips.size():
			_add_pip()
	_update_pips()
	_update_wrap()
