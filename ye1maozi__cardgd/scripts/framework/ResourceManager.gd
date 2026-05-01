# 资源管理器 - 单例模式
class_name ResourceManager
extends RefCounted

# 单例实例
static var _instance: ResourceManager = null

# 资源缓存
var resource_cache: Dictionary = {}
var texture_cache: Dictionary = {}
var audio_cache: Dictionary = {}
var scene_cache: Dictionary = {}

# 资源路径配置
var resource_paths: Dictionary = {
	"textures": "res://resource/textures/",
	"audio": "res://resource/audio/",
	"scenes": "res://scenes/",
	"data": "res://data/"
}

# 资源类型枚举
enum ResourceType {
	TEXTURE,
	AUDIO,
	SCENE,
	DATA
}

# 信号
signal resource_loaded(resource_path: String, resource: Resource)
signal resource_load_failed(resource_path: String, error: String)
signal cache_cleared()

# 获取单例实例
static func get_instance() -> ResourceManager:
	if _instance == null:
		_instance = ResourceManager.new()
	return _instance

# 预加载资源
func preload_resource(path: String, resource_type: ResourceType = ResourceType.TEXTURE) -> Resource:
	if resource_cache.has(path):
		return resource_cache[path]
	
	var resource = load(path)
	if resource:
		resource_cache[path] = resource
		resource_loaded.emit(path, resource)
		return resource
	else:
		resource_load_failed.emit(path, "Failed to load resource")
		return null

# 异步加载资源
func load_resource_async(path: String, callback: Callable):
	if resource_cache.has(path):
		callback.call(resource_cache[path])
		return
	
	# 使用ResourceLoader异步加载
	var loader = ResourceLoader.load_threaded_get(path)
	if loader:
		resource_cache[path] = loader
		resource_loaded.emit(path, loader)
		callback.call(loader)
	else:
		# 如果异步加载失败，尝试同步加载
		var resource = load(path)
		if resource:
			resource_cache[path] = resource
			resource_loaded.emit(path, resource)
			callback.call(resource)
		else:
			resource_load_failed.emit(path, "Failed to load resource")
			callback.call(null)

# 加载纹理
func load_texture(path: String) -> Texture2D:
	if texture_cache.has(path):
		return texture_cache[path]
	
	var texture = preload_resource(path, ResourceType.TEXTURE) as Texture2D
	if texture:
		texture_cache[path] = texture
	return texture

# 加载音频
func load_audio(path: String) -> AudioStream:
	if audio_cache.has(path):
		return audio_cache[path]
	
	var audio = preload_resource(path, ResourceType.AUDIO) as AudioStream
	if audio:
		audio_cache[path] = audio
	return audio

# 加载场景
func load_scene(path: String) -> PackedScene:
	if scene_cache.has(path):
		return scene_cache[path]
	
	var scene = preload_resource(path, ResourceType.SCENE) as PackedScene
	if scene:
		scene_cache[path] = scene
	return scene

# 加载CSV数据
func load_csv_data(path: String) -> Array:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		resource_load_failed.emit(path, "Failed to open CSV file")
		return []
	
	var data = []
	var headers = []
	var is_first_line = true
	
	while not file.eof_reached():
		var line = file.get_line()
		if line.is_empty():
			continue
		
		var values = line.split(",")
		if is_first_line:
			headers = values
			is_first_line = false
		else:
			var row = {}
			for i in range(min(headers.size(), values.size())):
				row[headers[i]] = values[i]
			data.append(row)
	
	file.close()
	resource_loaded.emit(path, data)
	return data

# 获取资源路径
func get_resource_path(resource_name: String, resource_type: ResourceType) -> String:
	match resource_type:
		ResourceType.TEXTURE:
			return resource_paths.textures + resource_name
		ResourceType.AUDIO:
			return resource_paths.audio + resource_name
		ResourceType.SCENE:
			return resource_paths.scenes + resource_name
		ResourceType.DATA:
			return resource_paths.data + resource_name
		_:
			return resource_name

# 检查资源是否存在
func resource_exists(path: String) -> bool:
	return FileAccess.file_exists(path)

# 获取缓存大小
func get_cache_size() -> int:
	return resource_cache.size()

# 获取纹理缓存大小
func get_texture_cache_size() -> int:
	return texture_cache.size()

# 获取音频缓存大小
func get_audio_cache_size() -> int:
	return audio_cache.size()

# 获取场景缓存大小
func get_scene_cache_size() -> int:
	return scene_cache.size()

# 清理缓存
func clear_cache():
	resource_cache.clear()
	texture_cache.clear()
	audio_cache.clear()
	scene_cache.clear()
	cache_cleared.emit()

# 清理特定类型的缓存
func clear_cache_by_type(resource_type: ResourceType):
	match resource_type:
		ResourceType.TEXTURE:
			texture_cache.clear()
		ResourceType.AUDIO:
			audio_cache.clear()
		ResourceType.SCENE:
			scene_cache.clear()
		ResourceType.DATA:
			# 数据缓存通常不清理
			pass

# 设置资源路径
func set_resource_path(path_type: String, path: String):
	if resource_paths.has(path_type):
		resource_paths[path_type] = path

# 获取所有资源路径
func get_resource_paths() -> Dictionary:
	return resource_paths.duplicate()

# 预加载常用资源
func preload_common_resources():
	# 预加载UI纹理
	var ui_textures = [
		"button_normal.png",
		"button_pressed.png",
		"button_hover.png",
		"card_background.png",
		"card_frame.png"
	]
	
	for texture_name in ui_textures:
		var path = get_resource_path(texture_name, ResourceType.TEXTURE)
		if resource_exists(path):
			load_texture(path)
	
	# 预加载音频
	var audio_files = [
		"card_play.wav",
		"card_draw.wav",
		"button_click.wav"
	]
	
	for audio_name in audio_files:
		var path = get_resource_path(audio_name, ResourceType.AUDIO)
		if resource_exists(path):
			load_audio(path)

# 获取内存使用情况
func get_memory_usage() -> Dictionary:
	var usage = {
		"total_cache_size": get_cache_size(),
		"texture_cache_size": get_texture_cache_size(),
		"audio_cache_size": get_audio_cache_size(),
		"scene_cache_size": get_scene_cache_size()
	}
	return usage 