# 即时效果
class_name InstantEffect
extends Effect

var config: EffectConfig
var logic_engine: LogicEngine

func _init(p_config: EffectConfig):
	config = p_config
	id = config.id
	name = config.name
	type = 0  # Effect.EffectType.INSTANT
	priority = config.priority
	duration = config.duration
	max_stacks = config.max_stacks
	logic_engine = LogicEngine.new()

func execute(context: EffectContext) -> void:
	for logic_config in config.logic:
		var logic = EffectLogic.new(logic_config.action, logic_config.parameters, logic_config.conditions)
		logic_engine.execute(logic, context)

func remove(context: EffectContext) -> void:
	# 即时效果通常不需要移除逻辑
	pass

func update(context: EffectContext, delta_time: float) -> void:
	# 即时效果不需要更新
	pass

func stack_with(other: Effect) -> bool:
	return false  # 即时效果不叠加

func conflicts_with(other: Effect) -> bool:
	return config.conflicts.has(other.id)

func has_trigger(trigger_type: String) -> bool:
	for trigger in config.triggers:
		if trigger.type == trigger_type:
			return true
	return false 