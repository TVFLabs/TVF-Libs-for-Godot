@tool
@icon("res://addons/tvf_libs/icons/node_holder.svg")
## Allows a child [Node2D] to act as if it were a [Control].
## 
## Any [Node2D]s that are children of a [NodeHolder] have their 
## [member Node2D.position] set to [Vector2.ZERO], then the [NodeHolder]
## sets its [member Control.custom_minimum_size] to fit the child's visuals,
## taking into account [Sprite2D]s, [Line2D]s and [TileMapLayer]s, recursively
## (that is, including children of children).[br][br]
## This can be useful for e.g. allowing [Node2D]s to be sorted by [Container]s.
class_name NodeHolder extends Control

func _process(delta: float) -> void:
	custom_minimum_size = Vector2.ZERO
	for child:Node in get_children():
		if child is Node2D || child is Control:
			child.position = Vector2.ZERO
			var c_rect:Rect2 = get_rect_of_recursive(child)
			if c_rect.size != Vector2.ZERO:
				child.position -= c_rect.position
				custom_minimum_size = custom_minimum_size.max(c_rect.size)

## Returns a [Node]'s position and size as a [Rect2]. Only [Control], [Sprite2D]
## [Line2D], and [TileMapLayer] are considered to have a size above 
## [constant Vector2.ZERO].
static func get_rect_of(node:Node) -> Rect2:
	var result:Rect2 = Rect2(Vector2.ZERO, Vector2.ZERO)
	if node is Node2D:
		result.position = node.position
	elif node is Control:
		result = node.get_rect()
	
	if node is Sprite2D:
		result = node.get_rect()
	elif node is Line2D:
		for point:Vector2 in node.points:
			result.position = result.position.min(point)
			result.end = result.end.max(point)
	elif node is MeshInstance2D:
		pass # TODO
	elif node is TileMapLayer:
		result = node.get_used_rect()
	
	return result

## Calls [method get_rect_of] for a [Node] and all its children, and returns
## the combined result.
static func get_rect_of_recursive(node:Node) -> Rect2:
	var result:Rect2 = get_rect_of(node)
	
	for child:Node in node.get_children():
		if child.visible:
			if child is Node2D || child is Control:
				var child_rect:Rect2 = get_rect_of(child)
				child_rect.position += child.position
				if child_rect.size != Vector2.ZERO:
					if result.size == Vector2.ZERO:
						result = child_rect
					else:
						result.position = result.position.min(child_rect.position)
						result.end = result.end.max(child_rect.end)
	
	return result
