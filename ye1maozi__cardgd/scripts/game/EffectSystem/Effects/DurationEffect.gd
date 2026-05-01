# 持续效果
class_name DurationEffect
extends Effect

var config: EffectConfig
var logic_engine: LogicEngine

func _init(p_config: EffectConfig):
	config = p_config
	id = config.id
	name = config.name
	type = 1  # Effect.EffectType.DURATION
	priority = config.priority
	duration = config.duration
	max_stacks = config.max_stacks
	logic_engine = LogicEngine.new()

func execute(context: EffectContext) -> void:
	# 持续效果在获得时执行一次
	for logic_config in config.logic:
		if logic_config.type == "on_gain":
			var logic = EffectLogic.new(logic_config.action, logic_config.parameters, logic_config.conditions)
			logic_engine.execute(logic, context)

func remove(context: EffectContext) -> void:
	# 移除时执行清理逻辑
	for logic_config in config.logic:
		if logic_config.type == "on_remove":
			var logic = EffectLogic.new(logic_config.action, logic_config.parameters, logic_config.conditions)
			logic_engine.execute(logic, context)

func update(context: EffectContext, delta_time: float) -> void:
	# 持续更新逻辑
	for logic_config in config.logic:
		if logic_config.type == "on_update":
			var logic = EffectLogic.new(logic_config.action, logic_config.parameters, logic_config.conditions)
			logic_engine.execute(logic, context)

func stack_with(other: Effect) -> bool:
	return other.id == id

func conflicts_with(other: Effect) -> bool:
	return config.conflicts.has(other.id)

func has_trigger(trigger_type: String) -> bool:
	for trigger in config.triggers:
		if trigger.type == trigger_type:
			return true
	return false 