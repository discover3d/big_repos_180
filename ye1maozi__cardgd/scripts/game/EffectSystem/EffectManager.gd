# 效果管理器
class_name EffectManager
extends Node

var effects: Dictionary = {}
var active_effects: Dictionary = {}
var effect_configs: Dictionary = {}
var effect_factory: EffectFactory

func _ready():
	effect_factory = EffectFactory.new()
	load_effect_configs()

# 添加效果
func add_effect(target_id: String, effect_config: EffectConfig, context: EffectContext) -> void:
	var effect = effect_factory.create_effect(effect_config)
	var active_effect = ActiveEffect.new(effect, context)
	
	if not active_effects.has(target_id):
		active_effects[target_id] = []
	
	var target_effects = active_effects[target_id]
	
	# 检查冲突
	if check_conflicts(target_effects, effect):
		return
	
	# 检查叠加
	var existing_effect = find_existing_effect(target_effects, effect.id)
	if existing_effect and effect.stack_with(existing_effect.effect):
		existing_effect.add_stack()
	else:
		target_effects.append(active_effect)
	
	# 执行效果
	effect.execute(context)

# 移除效果
func remove_effect(target_id: String, effect_id: String, context: EffectContext) -> void:
	if not active_effects.has(target_id):
		return
	
	var target_effects = active_effects[target_id]
	var effect_index = find_effect_index(target_effects, effect_id)
	if effect_index >= 0:
		var active_effect = target_effects[effect_index]
		active_effect.effect.remove(context)
		target_effects.remove_at(effect_index)

# 更新效果
func update_effects(delta_time: float) -> void:
	for target_id in active_effects.keys():
		var effects = active_effects[target_id]
		for i in range(effects.size() - 1, -1, -1):
			var active_effect = effects[i]
			
			# 更新持续时间
			if active_effect.duration > 0:
				active_effect.duration -= delta_time
				if active_effect.duration <= 0:
					remove_effect(target_id, active_effect.effect.id, active_effect.context)
					continue
			
			# 更新效果
			active_effect.effect.update(active_effect.context, delta_time)

# 触发效果
func trigger_effects(trigger_type: String, context: EffectContext) -> void:
	if not active_effects.has(context.target.id):
		return
	
	var target_effects = active_effects[context.target.id]
	for active_effect in target_effects:
		if active_effect.effect.has_trigger(trigger_type):
			active_effect.effect.execute(context)

# 检查冲突
func check_conflicts(effects: Array, new_effect: Effect) -> bool:
	for active_effect in effects:
		if new_effect.conflicts_with(active_effect.effect):
			return true
	return false

# 查找现有效果
func find_existing_effect(effects: Array, effect_id: String) -> ActiveEffect:
	for active_effect in effects:
		if active_effect.effect.id == effect_id:
			return active_effect
	return null

# 查找效果索引
func find_effect_index(effects: Array, effect_id: String) -> int:
	for i in range(effects.size()):
		if effects[i].effect.id == effect_id:
			return i
	return -1

# 获取活跃效果
func get_active_effects(target_id: String) -> Array:
	return active_effects.get(target_id, [])

# 获取效果配置
func get_effect_config(effect_id: String) -> EffectConfig:
	return effect_configs.get(effect_id)

# 加载效果配置
func load_effect_configs() -> void:
	# 从CSV文件加载效果定义
	var csv_parser = preload("res://scripts/game/data/CSVConfigParser.gd").new()
	var csv_data = csv_parser.load_csv_file("res://data/effects.csv")
	for row in csv_data:
		var config = csv_parser.parse_effect_config(row)
		effect_configs[config.id] = config

# 活跃效果类
class ActiveEffect:
	var effect: Effect
	var context: EffectContext
	var duration: float = -1.0
	var stacks: int = 1
	
	func _init(p_effect: Effect, p_context: EffectContext):
		effect = p_effect
		context = p_context
		duration = effect.duration
	
	func add_stack() -> void:
		if stacks < effect.max_stacks:
			stacks += 1 