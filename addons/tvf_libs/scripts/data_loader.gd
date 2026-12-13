@icon("res://addons/tvf_libs/icons/data_loader.svg")
## A node used to easily retrieve all file paths that have the specified
## extension within a given directory or directories, including all
## subdirectories.
class_name DataLoader extends Node

## A newline-separated list of directories to search within, including their
## subdirectories.
@export_multiline("no_wrap") var directories:String = "res://":
	get():
		return "\n".join(_directories_array)
	set(new):
		var result:PackedStringArray = new.split("\n", false)
		for i:int in range(result.size()):
			result[i] = result[i].strip_edges()
		_directories_array = result
## Only file paths ending with a string in this newline-separated list will be
## included in the search. If empty, all files will be included.
@export_multiline("no_wrap") var extensions:String = "":
	get():
		return "\n".join(_extensions_array)
	set(new):
		var result:PackedStringArray = new.split("\n", false)
		for i:int in range(result.size()):
			result[i] = result[i].strip_edges()
		_extensions_array = result
@export_group("Advanced")
## A newline-separated list of directory path substrings to explicitly exclude
## from the search, even if they are subdirectories of a directory listed in 
## [member directories].
@export_multiline("no_wrap") var exclude_directories:String = "res://addons":
	get():
		return "\n".join(_exclude_directories_array)
	set(new):
		var result:PackedStringArray = new.split("\n", false)
		for i:int in range(result.size()):
			result[i] = result[i].strip_edges()
		_exclude_directories_array = result
## A newline-separated list of file path substrings to explicitly exclude from
## the search, even if they are contained within a directory listed in 
## [member directories].
@export_multiline("no_wrap") var exclude_files:String = "":
	get():
		return "\n".join(_exclude_files_array)
	set(new):
		var result:PackedStringArray = new.split("\n", false)
		for i:int in range(result.size()):
			result[i] = result[i].strip_edges()
		_exclude_files_array = result
## The list of file paths found by the search.[br][br]
## You can add to it manually, from either the editor or a script, and any
## items you add will remain there when performing a search (at least until 
## [method clear_items] is called).
@export_file_path() var items:Array[String] = []

var _directories_array:PackedStringArray = ["res://"]
var _extensions_array:PackedStringArray = []
var _exclude_directories_array:PackedStringArray = ["res://addons"]
var _exclude_files_array:PackedStringArray = []

## Returns a new [DataLoader] with the specified [member directories], 
## [member extensions], [member exclude_directories], [member exclude_files],
## and [member items].[br][br]
## Also automatically calls [method locate_items] on the returned
## [DataLoader].
static func create(
 directories:String,
 extensions:String,
 exclude_directories:String = "res://addons",
 exclude_files:String = "",
 items:Array[String] = []) -> DataLoader:
	var result:DataLoader = DataLoader.new()
	result.directories = directories
	result.extensions = extensions
	result.exclude_directories = exclude_directories
	result.exclude_files = exclude_files
	result.items = items
	result.locate_items()
	return result

func _enter_tree() -> void:
	locate_items()

## Returns a copy of the [DataLoader]'s located [member items].
func get_items() -> Array[String]:
	return items.duplicate()

## Static version of [method get_items].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method get_items] on an existing [DataLoader].[/note]
static func get_items_at(directories:String,
 extensions:String,
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Array[String]:
	var items:Array[String] = []
	var _directories_array:PackedStringArray = directories.split("\n", false)
	for i:int in range(_directories_array.size()):
		_directories_array[i] = _directories_array[i].strip_edges()
	var _exclude_directories_array:PackedStringArray = exclude_directories.split("\n", false)
	for i:int in range(_exclude_directories_array.size()):
		_exclude_directories_array[i] = _exclude_directories_array[i].strip_edges()
	var _exclude_files_array:PackedStringArray = exclude_files.split("\n", false)
	for i:int in range(_exclude_files_array.size()):
		_exclude_files_array[i] = _exclude_files_array[i].strip_edges()
	for path:String in _directories_array:
		for file:String in _get_files_at_recursive(
			path,
			_exclude_directories_array,
			_exclude_files_array):
			if items.has(file):
				continue
			if !_has_extension_from_list(file, extensions):
				continue
			items.append(file)
	return items

## Returns a dictionary containing the contents of items in [member items] as
## [String]s, with keys corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded.
func load_text(extensions_filter:String = "") -> Dictionary[String, String]:
	var result:Dictionary[String, String] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var file:FileAccess = FileAccess.open(item, FileAccess.READ)
		result[item] = file.get_as_text()
		file.close()
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [PackedByteArray]s, with keys corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_bytes(extensions_filter:String = "") -> Dictionary[String, PackedByteArray]:
	var result:Dictionary[String, PackedByteArray] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var file:FileAccess = FileAccess.open(item, FileAccess.READ)
		result[item] = file.get_buffer(file.get_length())
		file.close()
	return result

## Returns a dictionary containing the contents of items in [member items] as
## JSON data (via [method JSON.parse_string]), with keys corresponding to their 
## file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_json(extensions_filter:String = ".json") -> Dictionary[String, Variant]:
	var result:Dictionary[String, Variant] = {}
	var text:Dictionary[String, String] = load_text(extensions_filter)
	for key:String in text.keys():
		var json = JSON.parse_string(text[key])
		if json != null:
			result[key] = json
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [GDScript]s, with keys corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_gdscripts(extensions_filter:String = ".gd") -> Dictionary[String, GDScript]:
	var result:Dictionary[String, GDScript] = {}
	var text:Dictionary[String, String] = load_text(extensions_filter)
	for key:String in text.keys():
		var gdscript:GDScript = GDScript.new()
		gdscript.source_code = text[key]
		var err = gdscript.reload()
		if err == OK:
			result[key] = gdscript
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [Resource]s (via [method @GDScript.load]), with keys corresponding to their
## file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_resources(extensions_filter:String = ".tres\n.res") -> Dictionary[String, Resource]:
	var result:Dictionary[String, Resource] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var resource = load(item)
		if resource != null:
			result[item] = resource
	return result

## Returns a dictionary containing the contents of items in [member items]
## as [PackedScene]s (via [method @GDScript.load]), with keys corresponding to
## their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_packed_scenes(extensions_filter:String = ".tscn\n.scn") -> Dictionary[String, PackedScene]:
	var result:Dictionary[String, PackedScene] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var resource = load(item)
		if resource is PackedScene:
			result[item] = resource
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [Node]s (via [method PackedScene.instantiate]), with keys corresponding to
## their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_nodes(extensions_filter:String = ".tscn\n.scn") -> Dictionary[String, Node]:
	var result:Dictionary[String, Node] = {}
	var packed_scenes:Dictionary[String, PackedScene] = load_packed_scenes(extensions_filter)
	for key:String in packed_scenes.keys():
		var node = packed_scenes[key].instantiate()
		result[key] = node
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [Image]s (via [method Image.load_from_file]), with keys corresponding to
## their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_images(extensions_filter:String =
 ".png\n.jpg\n.jpeg\n.svg\n.webp\n.bmp\n.tga\n.dds\n.exr\n.ktx") -> Dictionary[String, Image]:
	var result:Dictionary[String, Image] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var image:Image = Image.load_from_file(item)
		if image != null:
			result[item] = image
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [ImageTexture]s (via [method ImageTexture.create_from_image]), with keys
## corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_image_textures(extensions_filter:String =
 ".png\n.jpg\n.jpeg\n.svg\n.webp\n.bmp\n.tga\n.dds\n.exr\n.ktx") -> Dictionary[String, ImageTexture]:
	var result:Dictionary[String, ImageTexture] = {}
	var images:Dictionary[String, Image] = load_images(extensions_filter)
	for key:String in images.keys():
		var image_texture:ImageTexture = ImageTexture.create_from_image(images[key])
		result[key] = image_texture
	return result

## Returns a dictionary containing the contents of items in [member items] 
## as [AudioStreamMP3]s (via [method AudioStreamMP3.load_from_file]), with keys
## corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_mp3s(extensions_filter:String = ".mp3") -> Dictionary[String, AudioStreamMP3]:
	var result:Dictionary[String, AudioStreamMP3] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var mp3 = AudioStreamMP3.load_from_file(item)
		result[item] = mp3
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [AudioStreamOggVorbis]es (via [method AudioStreamOggVorbis.load_from_file]),
## with keys corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_oggs(extensions_filter:String = ".ogg") -> Dictionary[String, AudioStreamOggVorbis]:
	var result:Dictionary[String, AudioStreamOggVorbis] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var ogg = AudioStreamOggVorbis.load_from_file(item)
		result[item] = ogg
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [AudioStreamWAV]s (via [method AudioStreamWAV.load_from_file]), with keys
## corresponding to their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_wavs(extensions_filter:String = ".wav") -> Dictionary[String, AudioStreamWAV]:
	var result:Dictionary[String, AudioStreamWAV] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var wav = AudioStreamWAV.load_from_file(item)
		result[item] = wav
	return result

## Returns a dictionary containing the contents of items in [member items] as
## [ConfigFile]s (via [method ConfigFile.load]), with keys corresponding to
## their file paths.[br][br]
## [param extensions_filter] is a newline-separated list. If empty, all items
## in [member items] will be loaded. Otherwise, only files ending in one of the
## specified extensions will be loaded. 
func load_config_files(extensions_filter:String = ".cfg\n.ini") -> Dictionary[String, ConfigFile]:
	var result:Dictionary[String, ConfigFile] = {}
	for item:String in items:
		if !_has_extension_from_list(item, extensions_filter):
			continue
		var config:ConfigFile = ConfigFile.new()
		var err:Error = config.load(item)
		if err == OK:
			result[item] = config
	return result

## Static version of [method load_text].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_text] on an existing [DataLoader].[/note]
static func load_text_at(directories:String,
 extensions:String,
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, String]:
	var result:Dictionary[String, String] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_text("")
	data_loader.free()
	return result

## Static version of [method load_bytes].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_bytes] on an existing [DataLoader].[/note]
static func load_bytes_at(directories:String,
 extensions:String,
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, PackedByteArray]:
	var result:Dictionary[String, PackedByteArray] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_bytes("")
	data_loader.free()
	return result

## Static version of [method load_json].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_json] on an existing [DataLoader].[/note]
static func load_json_at(directories:String,
 extensions:String = ".json",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, Variant]:
	var result:Dictionary[String, Variant] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_json("")
	data_loader.free()
	return result

## Static version of [method load_gdscripts].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_gdscripts] on an existing [DataLoader].[/note]
static func load_gdscripts_at(directories:String,
 extensions:String = ".gd",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, GDScript]:
	var result:Dictionary[String, GDScript] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_gdscripts("")
	data_loader.free()
	return result

## Static version of [method load_resources].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_resources] on an existing [DataLoader].[/note]
static func load_resources_at(directories:String,
 extensions:String = ".tres\n.res",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, Resource]:
	var result:Dictionary[String, Resource] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_resources("")
	data_loader.free()
	return result

## Static version of [method load_packed_scenes].[br][br]
## [note]If used multiple times, this is much slower than calling 
## [method load_packed_scenes] on an existing [DataLoader].[/note]
static func load_packed_scenes_at(directories:String,
 extensions:String = ".tscn\n.scn",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, PackedScene]:
	var result:Dictionary[String, PackedScene] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_packed_scenes("")
	data_loader.free()
	return result

## Static version of [method load_nodes].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_nodes] on an existing [DataLoader].[/note]
static func load_nodes_at(directories:String,
 extensions:String = ".tscn\n.scn",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, Node]:
	var result:Dictionary[String, Node] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_nodes("")
	data_loader.free()
	return result

## Static version of [method load_images].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_images] on an existing [DataLoader].[/note]
static func load_images_at(directories:String,
 extensions:String =
 ".png\n.jpg\n.jpeg\n.svg\n.webp\n.bmp\n.tga\n.dds\n.exr\n.ktx",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, Image]:
	var result:Dictionary[String, Image] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_images("")
	data_loader.free()
	return result

## Static version of [method load_image_textures].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_image_textures] on an existing [DataLoader].[/note]
static func load_image_textures_at(directories:String,
 extensions:String =
 ".png\n.jpg\n.jpeg\n.svg\n.webp\n.bmp\n.tga\n.dds\n.exr\n.ktx",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, ImageTexture]:
	var result:Dictionary[String, ImageTexture] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_image_textures("")
	data_loader.free()
	return result

## Static version of [method load_mp3s].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_mp3s] on an existing [DataLoader].[/note]
static func load_mp3s_at(directories:String,
 extensions:String = ".mp3",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, AudioStreamMP3]:
	var result:Dictionary[String, AudioStreamMP3] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_mp3s("")
	data_loader.free()
	return result

## Static version of [method load_oggs].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_oggs] on an existing [DataLoader].[/note]
static func load_oggs_at(directories:String,
 extensions:String = ".ogg",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, AudioStreamOggVorbis]:
	var result:Dictionary[String, AudioStreamOggVorbis] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_oggs("")
	data_loader.free()
	return result

## Static version of [method load_wavs].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_wavs] on an existing [DataLoader].[/note]
static func load_wavs_at(directories:String,
 extensions:String = ".wav",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, AudioStreamWAV]:
	var result:Dictionary[String, AudioStreamWAV] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_wavs("")
	data_loader.free()
	return result

## Static version of [method load_config_files].[br][br]
## [note]If used multiple times, this is much slower than calling
## [method load_config_files] on an existing [DataLoader].[/note]
static func load_config_files_at(directories:String,
 extensions:String = ".cfg\n.ini",
 exclude_directories:String = "res://addons",
 exclude_files:String = "") -> Dictionary[String, ConfigFile]:
	var result:Dictionary[String, ConfigFile] = {}
	var data_loader = DataLoader.create(directories, extensions,
	 exclude_directories, exclude_files)
	result = data_loader.load_config_files("")
	data_loader.free()
	return result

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

## Locates all file paths from the [DataLoader]'s current [member directories]
## that end with the current [member extension] and adds them to the [DataLoader]'s 
## [member items] (if they are not already present).[br][br]
## Note that calling this function does not overwrite the current contents of 
## [member items].[br][br]
## This function is automatically called on [method Node._enter_tree], as well 
## as when created with [method DataLoader.create].
## If you set [member directories], [member exclude_directories], 
## [member exclude_files] or [member extension] at any point after that, you 
## may want to call it again manually.
func locate_items() -> void:
	for path:String in _directories_array:
		for file:String in _get_files_at_recursive(
			path,
			_exclude_directories_array,
			_exclude_files_array):
			if items.has(file):
				continue
			if !_has_extension_from_array(file, _extensions_array):
				continue
			items.append(file)

static func _has_extension_from_array(item:String, extensions_array:Array[String]) -> bool:
	if (extensions_array.is_empty()):
		return true
	else:
		var included:bool = false
		for extension:String in extensions_array:
			if item.ends_with(extension):
				included = true
				break
		if included:
			return true
	return false

static func _has_extension_from_list(item:String, extensions_list:String) -> bool:
	var extensions_array:PackedStringArray = extensions_list.split("\n", false)
	for i:int in range(extensions_array.size()):
		extensions_array[i] = extensions_array[i].strip_edges()
	return _has_extension_from_array(item, extensions_array)

static func _get_files_at_recursive(file_path:String,
 exclude_directories_array:Array[String],
 exclude_files_array:Array[String]) -> Array[String]:
	var result:Array[String] = []
	for file:String in DirAccess.get_files_at(file_path):
		var excluded:bool = false
		for exclude_path:String in exclude_files_array:
			if file_path.path_join(file).contains(exclude_path):
				excluded = true
				break
		if excluded: continue
		result.append(file_path.path_join(file))
	for dir:String in DirAccess.get_directories_at(file_path):
		var excluded:bool = false
		for exclude_path:String in exclude_directories_array:
			if file_path.path_join(dir).contains(exclude_path):
				excluded = true
				break
		if excluded: continue
		result.append_array(_get_files_at_recursive(
			file_path.path_join(dir),
			exclude_directories_array,
			exclude_files_array))
	return result
