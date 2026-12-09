## A node used to easily retrieve all file paths that have the specified
## extension within a given directory or directories, including all
## subdirectories.
class_name DataLoader extends Node

## A list of directories to search within, including their subdirectories.
@export_dir var directories:Array[String] = ["res://"]
## A list of directory names and paths to explicitly exclude from the search,
## even if they are subdirectories of a directory listed in 
## [member directories].
@export_dir var exclude_directories:Array[String] = ["res://addons"]
## A list of file names and paths to explicitly exclude from the search,
## even if they are contained within a directory listed in 
## [member directories].
@export_file_path() var exclude_files:Array[String] = []
## Only file paths ending with this extension will be included in the search.
## If set to [code]""[/code], files will be included regardless of extension. 
@export var extension:String = ".gd"
## The list of file paths found by the search.[br][br]
## You can add to it manually, from either the editor or a script, and any
## items you add will remain there when performing a search (at least until 
## [method clear_items] is called).
@export_file_path() var items:Array[String] = []

func _enter_tree() -> void:
	load_items()

## Returns a copy of the [DataLoader]'s loaded [member items].
func get_items() -> Array[String]:
	return items.duplicate()

## Manually adds an [param item] to the [DataLoader]'s 
## [member items]. Has no effect if [member items] already contains a matching
## [param item].[br][br]
## Returns [code]true[/code] if anything was added, [code]false[/code]
## otherwise.
func add_item(item:String) -> bool:
	if !items.has(item):
		items.append(item)
		return true
	return false

## Manually removes an [param item] from the [DataLoader]'s
## [member items]. Has no effect if [member items] does not contain a matching
## [param item].[br][br]
## Returns [code]true[/code] if anything was removed, [code]false[/code]
## otherwise.
func remove_item(item:String) -> bool:
	var idx:int = items.find(item)
	if idx != -1:
		items.remove_at(idx)
		return true
	return false

## Manually clears all items from the [DataLoader]'s [member items].
func clear_items() -> void:
	items.clear()

## Loads all file paths from the [DataLoader]'s current [member directories]
## that end with the current [member extension] into the [DataLoader]'s 
## [member items] (if they are not already present).[br][br]
## Note that calling this function does not overwrite the current contents of 
## [member items].[br][br]
## This function is automatically called on [method Node._enter_tree].
## If you set [member directories], [member exclude_directories], 
## [member exclude_files] or [member extension] at any point after that, you 
## may want to call it again manually.
func load_items() -> void:
	for path:String in directories:
		for file:String in _get_files_at_recursive(path):
			if (!items.has(file)) && (extension == "" || file.ends_with(extension)):
				items.append(file)

func _get_files_at_recursive(file_path:String) -> Array[String]:
	var result:Array[String] = []
	for file:String in DirAccess.get_files_at(file_path):
		var excluded:bool = false
		for exclude_path:String in exclude_files:
			if file_path.path_join(file).contains(exclude_path):
				excluded = true
				break
		if excluded: continue
		result.append(file_path.path_join(file))
	for dir:String in DirAccess.get_directories_at(file_path):
		var excluded:bool = false
		for exclude_path:String in exclude_directories:
			if file_path.path_join(dir).contains(exclude_path):
				excluded = true
				break
		if excluded: continue
		result.append_array(_get_files_at_recursive(file_path.path_join(dir)))
	return result
