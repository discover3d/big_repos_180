# 音频管理器 - 单例模式
class_name AudioManager
extends RefCounted

# 单例实例
static var _instance: AudioManager = null

# 音频播放器
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer

# 音频配置
var audio_config: Dictionary = {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"voice_volume": 1.0,
	"music_enabled": true,
	"sfx_enabled": true,
	"voice_enabled": true
}

# 音频缓存
var audio_cache: Dictionary = {}

# 音频类型枚举
enum AudioType {
	MUSIC,
	SFX,
	VOICE
}

# 信号
signal audio_played(audio_name: String, audio_type: AudioType)
signal audio_stopped(audio_name: String, audio_type: AudioType)
signal volume_changed(volume_type: String, volume: float)

# 获取单例实例
static func get_instance() -> AudioManager:
	if _instance == null:
		_instance = AudioManager.new()
	return _instance

# 初始化音频管理器
func initialize():
	_create_audio_players()
	_load_audio_config()
	_apply_volume_settings()
	print("音频管理器初始化完成")

# 创建音频播放器
func _create_audio_players():
	# 创建音乐播放器
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	
	# 创建音效播放器
	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "SFXPlayer"
	sfx_player.bus = "SFX"
	
	# 创建语音播放器
	voice_player = AudioStreamPlayer.new()
	voice_player.name = "VoicePlayer"
	voice_player.bus = "Voice"
	
	# 添加到场景树（需要有一个根节点）
	var root = Engine.get_main_loop().get_root()
	root.add_child(music_player)
	root.add_child(sfx_player)
	root.add_child(voice_player)

# 加载音频配置
func _load_audio_config():
	var config_file = ConfigFile.new()
	var config_path = "user://audio_config.cfg"
	
	if config_file.load(config_path) == OK:
		audio_config.master_volume = config_file.get_value("audio", "master_volume", 1.0)
		audio_config.music_volume = config_file.get_value("audio", "music_volume", 0.8)
		audio_config.sfx_volume = config_file.get_value("audio", "sfx_volume", 1.0)
		audio_config.voice_volume = config_file.get_value("audio", "voice_volume", 1.0)
		audio_config.music_enabled = config_file.get_value("audio", "music_enabled", true)
		audio_config.sfx_enabled = config_file.get_value("audio", "sfx_enabled", true)
		audio_config.voice_enabled = config_file.get_value("audio", "voice_enabled", true)

# 保存音频配置
func _save_audio_config():
	var config_file = ConfigFile.new()
	var config_path = "user://audio_config.cfg"
	
	config_file.set_value("audio", "master_volume", audio_config.master_volume)
	config_file.set_value("audio", "music_volume", audio_config.music_volume)
	config_file.set_value("audio", "sfx_volume", audio_config.sfx_volume)
	config_file.set_value("audio", "voice_volume", audio_config.voice_volume)
	config_file.set_value("audio", "music_enabled", audio_config.music_enabled)
	config_file.set_value("audio", "sfx_enabled", audio_config.sfx_enabled)
	config_file.set_value("audio", "voice_enabled", audio_config.voice_enabled)
	
	config_file.save(config_path)

# 应用音量设置
func _apply_volume_settings():
	if music_player:
		music_player.volume_db = linear_to_db(audio_config.master_volume * audio_config.music_volume)
	if sfx_player:
		sfx_player.volume_db = linear_to_db(audio_config.master_volume * audio_config.sfx_volume)
	if voice_player:
		voice_player.volume_db = linear_to_db(audio_config.master_volume * audio_config.voice_volume)

# 播放音乐
func play_music(audio_path: String, fade_in: bool = true):
	if not audio_config.music_enabled:
		return
	
	var audio_stream = _get_audio_stream(audio_path)
	if audio_stream and music_player:
		music_player.stream = audio_stream
		music_player.play()
		
		if fade_in:
			_fade_in_music()
		
		audio_played.emit(audio_path, AudioType.MUSIC)
		print("播放音乐: %s" % audio_path)

# 播放音效
func play_sfx(audio_path: String):
	if not audio_config.sfx_enabled:
		return
	
	var audio_stream = _get_audio_stream(audio_path)
	if audio_stream and sfx_player:
		sfx_player.stream = audio_stream
		sfx_player.play()
		
		audio_played.emit(audio_path, AudioType.SFX)
		print("播放音效: %s" % audio_path)

# 播放语音
func play_voice(audio_path: String):
	if not audio_config.voice_enabled:
		return
	
	var audio_stream = _get_audio_stream(audio_path)
	if audio_stream and voice_player:
		voice_player.stream = audio_stream
		voice_player.play()
		
		audio_played.emit(audio_path, AudioType.VOICE)
		print("播放语音: %s" % audio_path)

# 获取音频流
func _get_audio_stream(audio_path: String) -> AudioStream:
	# 检查缓存
	if audio_cache.has(audio_path):
		return audio_cache[audio_path]
	
	# 加载音频文件
	var audio_stream = load(audio_path)
	if audio_stream:
		audio_cache[audio_path] = audio_stream
		return audio_stream
	
	print("无法加载音频文件: %s" % audio_path)
	return null

# 停止音乐
func stop_music(fade_out: bool = true):
	if music_player and music_player.playing:
		if fade_out:
			_fade_out_music()
		else:
			music_player.stop()
		
		audio_stopped.emit("music", AudioType.MUSIC)
		print("停止音乐")

# 停止音效
func stop_sfx():
	if sfx_player and sfx_player.playing:
		sfx_player.stop()
		audio_stopped.emit("sfx", AudioType.SFX)
		print("停止音效")

# 停止语音
func stop_voice():
	if voice_player and voice_player.playing:
		voice_player.stop()
		audio_stopped.emit("voice", AudioType.VOICE)
		print("停止语音")

# 音乐淡入
func _fade_in_music():
	if not music_player:
		return
	
	music_player.volume_db = -80.0
	var tween = music_player.create_tween()
	tween.tween_property(music_player, "volume_db", linear_to_db(audio_config.master_volume * audio_config.music_volume), 1.0)

# 音乐淡出
func _fade_out_music():
	if not music_player:
		return
	
	var tween = music_player.create_tween()
	tween.tween_property(music_player, "volume_db", -80.0, 1.0)
	tween.tween_callback(music_player.stop)

# 设置主音量
func set_master_volume(volume: float):
	audio_config.master_volume = clamp(volume, 0.0, 1.0)
	_apply_volume_settings()
	_save_audio_config()
	volume_changed.emit("master", audio_config.master_volume)

# 设置音乐音量
func set_music_volume(volume: float):
	audio_config.music_volume = clamp(volume, 0.0, 1.0)
	_apply_volume_settings()
	_save_audio_config()
	volume_changed.emit("music", audio_config.music_volume)

# 设置音效音量
func set_sfx_volume(volume: float):
	audio_config.sfx_volume = clamp(volume, 0.0, 1.0)
	_apply_volume_settings()
	_save_audio_config()
	volume_changed.emit("sfx", audio_config.sfx_volume)

# 设置语音音量
func set_voice_volume(volume: float):
	audio_config.voice_volume = clamp(volume, 0.0, 1.0)
	_apply_volume_settings()
	_save_audio_config()
	volume_changed.emit("voice", audio_config.voice_volume)

# 启用/禁用音乐
func set_music_enabled(enabled: bool):
	audio_config.music_enabled = enabled
	_save_audio_config()
	
	if not enabled and music_player and music_player.playing:
		stop_music()

# 启用/禁用音效
func set_sfx_enabled(enabled: bool):
	audio_config.sfx_enabled = enabled
	_save_audio_config()
	
	if not enabled and sfx_player and sfx_player.playing:
		stop_sfx()

# 启用/禁用语音
func set_voice_enabled(enabled: bool):
	audio_config.voice_enabled = enabled
	_save_audio_config()
	
	if not enabled and voice_player and voice_player.playing:
		stop_voice()

# 获取音频配置
func get_audio_config() -> Dictionary:
	return audio_config.duplicate()

# 检查音乐是否正在播放
func is_music_playing() -> bool:
	return music_player and music_player.playing

# 检查音效是否正在播放
func is_sfx_playing() -> bool:
	return sfx_player and sfx_player.playing

# 检查语音是否正在播放
func is_voice_playing() -> bool:
	return voice_player and voice_player.playing

# 清理资源
func cleanup():
	# 停止所有音频
	stop_music(false)
	stop_sfx()
	stop_voice()
	
	# 清理缓存
	audio_cache.clear()
	
	# 保存配置
	_save_audio_config()
	
	print("音频管理器清理完成") 
