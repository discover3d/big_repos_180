# 效果工厂
class_name EffectFactory
extends RefCounted

var effect_creators: Dictionary = {}

func _init():
	register_default_creators()

# 创建效果
func create_effect(config: EffectConfig) -> Effect:
	var creator = effect_creators.get(config.type)
	if not creator:
		push_error("Unknown effect type: " + str(config.type))
		return null
	
	return creator.create(config)

# 注册效果创建器
func register_creator(type: int, creator: EffectCreator) -> void:
	effect_creators[type] = creator

# 注册默认创建器
func register_default_creators() -> void:
	register_creator(0, InstantEffectCreator.new())  # Effect.EffectType.INSTANT
	register_creator(1, DurationEffectCreator.new())  # Effect.EffectType.DURATION
	register_creator(2, TriggerEffectCreator.new())  # Effect.EffectType.TRIGGER
	register_creator(3, StatusEffectCreator.new())  # Effect.EffectType.STATUS
	register_creator(4, KeywordEffectCreator.new())  # Effect.EffectType.KEYWORD

# 效果创建器基类
class EffectCreator:
	extends RefCounted
	
	func create(config: EffectConfig) -> Effect:
		return null

# 即时效果创建器
class InstantEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return InstantEffect.new(config)

# 持续效果创建器
class DurationEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return DurationEffect.new(config)

# 触发效果创建器
class TriggerEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return TriggerEffect.new(config)

# 状态效果创建器
class StatusEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return StatusEffect.new(config)

# 词缀效果创建器
class KeywordEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return KeywordEffect.new(config) 