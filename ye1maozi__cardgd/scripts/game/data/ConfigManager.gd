# 配置管理器
class_name ConfigManager
extends RefCounted

# 预加载配置类
const EffectConfig = preload("res://scripts/game/data/EffectConfig.gd")
const EffectParameter = preload("res://scripts/game/data/EffectParameter.gd")
const TriggerCondition = preload("res://scripts/game/data/TriggerCondition.gd")
const RemoveCondition = preload("res://scripts/game/data/RemoveCondition.gd")
const EffectLogicConfig = preload("res://scripts/game/data/EffectLogicConfig.gd")
const GameVarManager = preload("res://scripts/game/data/GameVarManager.gd")

# 单例实例
static var _game_vars_instance: GameVarManager = null

# 获取游戏变量管理器单例
static func get_game_vars() -> GameVarManager:
	if _game_vars_instance == null:
		_game_vars_instance = GameVarManager.new()
	return _game_vars_instance

# 测试单例模式
static func test_singleton() -> bool:
	var instance1 = get_game_vars()
	var instance2 = get_game_vars()
	return instance1 == instance2

# 获取配置类实例
static func get_effect_config() -> EffectConfig:
	return EffectConfig.new()

static func get_effect_parameter(name: String, type: String, default_value: Variant) -> EffectParameter:
	return EffectParameter.new(name, type, default_value)

static func get_trigger_condition(type: String, condition: String, params: Dictionary = {}) -> TriggerCondition:
	return TriggerCondition.new(type, condition, params)

static func get_remove_condition(type: String, condition: String, params: Dictionary = {}) -> RemoveCondition:
	return RemoveCondition.new(type, condition, params)

static func get_effect_logic_config(type: String, action: String, params: Dictionary = {}, conditions: Array[String] = []) -> EffectLogicConfig:
	return EffectLogicConfig.new(type, action, params, conditions) 