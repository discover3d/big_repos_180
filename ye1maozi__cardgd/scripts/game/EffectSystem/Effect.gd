# 效果基础类
class_name Effect
extends Resource

enum EffectType {
	INSTANT,    # 即时效果
	DURATION,   # 持续效果
	TRIGGER,    # 触发效果
	STATUS,     # 状态效果
	KEYWORD     # 词缀效果
}

@export var id: String
@export var name: String
@export var type: EffectType
@export var priority: int = 0
@export var duration: float = -1.0  # -1表示永久
@export var max_stacks: int = 1

var current_stacks: int = 1

# 效果执行
func execute(context: EffectContext) -> void:
	pass

# 效果移除
func remove(context: EffectContext) -> void:
	pass

# 效果更新
func update(context: EffectContext, delta_time: float) -> void:
	pass

# 效果叠加
func stack_with(other: Effect) -> bool:
	return false

# 效果冲突检查
func conflicts_with(other: Effect) -> bool:
	return false

# 检查是否有指定触发
func has_trigger(trigger_type: String) -> bool:
	return false

# 获取效果描述
func get_description() -> String:
	return ""

# 检查是否应该移除
func should_remove(context: EffectContext) -> bool:
	return false 