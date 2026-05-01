# 效果系统编码设计 (Godot/GDScript版本)

## 设计原则

### 1. 可配置性
- 所有效果通过CSV配置文件定义
- 支持效果组合和嵌套
- 运行时动态加载效果配置

### 2. 可扩展性
- 插件式效果系统
- 支持自定义效果类型
- 效果间松耦合设计

### 3. 性能优化
- 效果缓存机制
- 批量更新优化
- 对象池管理

## 核心架构设计

### 1. 效果基础类

```gdscript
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

# 效果上下文类
class EffectContext:
	var source: Character      # 效果来源
	var target: Character      # 效果目标
	var card: Card            # 触发卡牌
	var combat: CombatManager # 战斗管理器
	var data: Dictionary      # 额外数据
	
	func _init(p_source: Character, p_target: Character, p_card: Card = null, p_combat: CombatManager = null):
		source = p_source
		target = p_target
		card = p_card
		combat = p_combat
		data = {}
```

### 2. 效果配置系统

```gdscript
# 效果配置类
class_name EffectConfig
extends Resource

@export var id: String
@export var name: String
@export var type: Effect.EffectType
@export var priority: int = 0
@export var duration: float = -1.0
@export var max_stacks: int = 1
@export var description: String = ""

# 效果参数
@export var parameters: Array[EffectParameter] = []
# 触发条件
@export var triggers: Array[TriggerCondition] = []
# 效果逻辑
@export var logic: Array[EffectLogic] = []
# 移除条件
@export var remove_conditions: Array[RemoveCondition] = []
# 冲突规则
@export var conflicts: Array[String] = []

# 效果参数类
class EffectParameter:
	var name: String
	var type: String  # "number", "string", "bool", "enum"
	var default_value: Variant
	var min_value: float = 0.0
	var max_value: float = 999.0
	var options: Array[String] = []
	
	func _init(p_name: String, p_type: String, p_default: Variant):
		name = p_name
		type = p_type
		default_value = p_default

# 触发条件类
class TriggerCondition:
	var type: String
	var condition: String  # 条件表达式
	var parameters: Dictionary
	
	func _init(p_type: String, p_condition: String, p_params: Dictionary = {}):
		type = p_type
		condition = p_condition
		parameters = p_params

# 效果逻辑类
class EffectLogic:
	var type: String  # "on_gain", "on_trigger", "on_remove", "on_update"
	var action: String  # 动作名称
	var parameters: Dictionary
	var conditions: Array[String] = []
	
	func _init(p_type: String, p_action: String, p_params: Dictionary = {}, p_conditions: Array[String] = []):
		type = p_type
		action = p_action
		parameters = p_params
		conditions = p_conditions

# 移除条件类
class RemoveCondition:
	var type: String
	var condition: String
	var parameters: Dictionary
	
	func _init(p_type: String, p_condition: String, p_params: Dictionary = {}):
		type = p_type
		condition = p_condition
		parameters = p_params
```

### 3. 效果管理器

```gdscript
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

# 加载效果配置
func load_effect_configs() -> void:
	# 从CSV文件加载效果定义
	var csv_data = load_csv_file("res://data/effects.csv")
	for row in csv_data:
		var config = parse_effect_config(row)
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
```

### 4. 效果工厂

```gdscript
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
func register_creator(type: Effect.EffectType, creator: EffectCreator) -> void:
	effect_creators[type] = creator

# 注册默认创建器
func register_default_creators() -> void:
	register_creator(Effect.EffectType.INSTANT, InstantEffectCreator.new())
	register_creator(Effect.EffectType.DURATION, DurationEffectCreator.new())
	register_creator(Effect.EffectType.TRIGGER, TriggerEffectCreator.new())
	register_creator(Effect.EffectType.STATUS, StatusEffectCreator.new())
	register_creator(Effect.EffectType.KEYWORD, KeywordEffectCreator.new())

# 效果创建器基类
class EffectCreator:
	extends RefCounted
	
	func create(config: EffectConfig) -> Effect:
		return null
```

### 5. 具体效果实现

```gdscript
# 即时效果
class_name InstantEffect
extends Effect

var config: EffectConfig
var logic_engine: LogicEngine

func _init(p_config: EffectConfig):
	config = p_config
	id = config.id
	name = config.name
	type = Effect.EffectType.INSTANT
	priority = config.priority
	duration = config.duration
	max_stacks = config.max_stacks
	logic_engine = LogicEngine.new()

func execute(context: EffectContext) -> void:
	for logic in config.logic:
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

# 持续效果
class_name DurationEffect
extends Effect

var config: EffectConfig
var logic_engine: LogicEngine

func _init(p_config: EffectConfig):
	config = p_config
	id = config.id
	name = config.name
	type = Effect.EffectType.DURATION
	priority = config.priority
	duration = config.duration
	max_stacks = config.max_stacks
	logic_engine = LogicEngine.new()

func execute(context: EffectContext) -> void:
	# 持续效果在获得时执行一次
	for logic in config.logic:
		if logic.type == "on_gain":
			logic_engine.execute(logic, context)

func remove(context: EffectContext) -> void:
	# 移除时执行清理逻辑
	for logic in config.logic:
		if logic.type == "on_remove":
			logic_engine.execute(logic, context)

func update(context: EffectContext, delta_time: float) -> void:
	# 持续更新逻辑
	for logic in config.logic:
		if logic.type == "on_update":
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

# 效果创建器实现
class InstantEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return InstantEffect.new(config)

class DurationEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return DurationEffect.new(config)
```

### 6. 逻辑引擎

```gdscript
# 逻辑引擎
class_name LogicEngine
extends RefCounted

var action_handlers: Dictionary = {}

func _init():
	register_default_handlers()

# 执行逻辑
func execute(logic: EffectLogic, context: EffectContext) -> void:
	var handler = action_handlers.get(logic.action)
	if not handler:
		push_error("Unknown action: " + logic.action)
		return
	
	# 检查执行条件
	if logic.conditions.size() > 0:
		for condition in logic.conditions:
			if not evaluate_condition(condition, context):
				return
	
	handler.execute(logic.parameters, context)

# 注册动作处理器
func register_handler(action: String, handler: ActionHandler) -> void:
	action_handlers[action] = handler

# 注册默认处理器
func register_default_handlers() -> void:
	register_handler("damage", DamageActionHandler.new())
	register_handler("heal", HealActionHandler.new())
	register_handler("add_buff", AddBuffActionHandler.new())
	register_handler("remove_buff", RemoveBuffActionHandler.new())
	register_handler("modify_attribute", ModifyAttributeActionHandler.new())
	register_handler("draw_card", DrawCardActionHandler.new())
	register_handler("discard_card", DiscardCardActionHandler.new())
	register_handler("add_keyword", AddKeywordActionHandler.new())
	register_handler("remove_keyword", RemoveKeywordActionHandler.new())

# 评估条件
func evaluate_condition(condition: String, context: EffectContext) -> bool:
	# 实现条件表达式解析和评估
	# 这里可以使用简单的表达式解析器
	return true  # 简化实现

# 动作处理器基类
class ActionHandler:
	extends RefCounted
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		pass

# 具体动作处理器实现
class DamageActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var amount = parameters.get("amount", 0)
		var damage_type = parameters.get("type", "normal")
		
		# 计算最终伤害
		var final_damage = calculate_damage(amount, damage_type, context)
		
		# 应用伤害
		context.target.take_damage(final_damage, damage_type)
	
	func calculate_damage(amount: Variant, damage_type: String, context: EffectContext) -> int:
		# 根据伤害类型和上下文计算最终伤害
		var base_damage = int(amount)
  
		# 这里可以添加各种伤害修正逻辑
		if damage_type == "true_damage":
			return base_damage
		elif damage_type == "normal":
			# 考虑防御力等
			var defense = context.target.get_defense()
			return max(0, base_damage - defense)
		
		return base_damage

class HealActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var amount = parameters.get("amount", 0)
		context.target.heal(int(amount))

class AddBuffActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var buff_id = parameters.get("buff_id", "")
		var duration = parameters.get("duration", -1.0)
		
		if buff_id != "":
			context.combat.add_buff(context.target.id, buff_id, duration)
```

### 7. CSV配置文件示例

```csv
# effects.csv - 效果配置文件
id,name,type,priority,duration,max_stacks,description,parameters,triggers,logic,remove_conditions,conflicts
bleed,流血,keyword,1,-1,10,每次使用卡牌造成固定伤害,"[{""name"":""damage"",""type"":""number"",""default_value"":5,""min_value"":1,""max_value"":20}]","[{""type"":""on_card_use"",""condition"":""true"",""parameters"":{}}]","[{""type"":""on_trigger"",""action"":""damage"",""parameters"":{""amount"":""{damage}"",""type"":""true_damage""}}]","[{""type"":""manual"",""condition"":""true"",""parameters"":{}}]","[]"
poison,中毒,status,2,-1,99,叠加层数伤害层数递减,"[{""name"":""damage"",""type"":""number"",""default_value"":3,""min_value"":1,""max_value"":10}]","[{""type"":""on_card_use"",""condition"":""true"",""parameters"":{}}]","[{""type"":""on_trigger"",""action"":""damage"",""parameters"":{""amount"":""{damage} * stacks"",""type"":""true_damage""}},{""type"":""on_trigger"",""action"":""modify_stacks"",""parameters"":{""amount"":-1}}]","[{""type"":""stacks_zero"",""condition"":""stacks <= 0"",""parameters"":{}}]","[]"
stealth,潜行,status,3,10,1,隐身状态无法被指定为目标,"[]","[]","[{""type"":""on_gain"",""action"":""add_keyword"",""parameters"":{""keyword"":""untargetable""}}]","[{""type"":""on_damage"",""condition"":""true"",""parameters"":{}},{""type"":""on_attack_card"",""condition"":""true"",""parameters"":{}}]","[]"
iron_block,铁块,keyword,1,-1,5,抵挡指定次数伤害,"[{""name"":""blocks"",""type"":""number"",""default_value"":3,""min_value"":1,""max_value"":10}]","[{""type"":""on_damage"",""condition"":""true"",""parameters"":{}}]","[{""type"":""on_trigger"",""action"":""block_damage"",""parameters"":{""blocks"":""{blocks}""}}]","[{""type"":""blocks_zero"",""condition"":""blocks <= 0"",""parameters"":{}}]","[]"
morale,士气,status,2,-1,1,攻击牌额外攻击加成,"[{""name"":""bonus"",""type"":""number"",""default_value"":2,""min_value"":1,""max_value"":5}]","[{""type"":""on_attack_card"",""condition"":""true"",""parameters"":{}}]","[{""type"":""on_trigger"",""action"":""modify_attack"",""parameters"":{""bonus"":""{bonus}""}}]","[{""type"":""on_attack_card"",""condition"":""true"",""parameters"":{}}]","[]"
```

### CSV配置解析器

```gdscript
# CSV配置解析器
class_name CSVConfigParser
extends RefCounted

# 解析效果配置
func parse_effect_config(row: Dictionary) -> EffectConfig:
	var config = EffectConfig.new()
	
	config.id = row.get("id", "")
	config.name = row.get("name", "")
	config.type = parse_effect_type(row.get("type", ""))
	config.priority = int(row.get("priority", 0))
	config.duration = float(row.get("duration", -1.0))
	config.max_stacks = int(row.get("max_stacks", 1))
	config.description = row.get("description", "")
	
	# 解析参数
	config.parameters = parse_parameters(row.get("parameters", "[]"))
	
	# 解析触发条件
	config.triggers = parse_triggers(row.get("triggers", "[]"))
	
	# 解析效果逻辑
	config.logic = parse_logic(row.get("logic", "[]"))
	
	# 解析移除条件
	config.remove_conditions = parse_remove_conditions(row.get("remove_conditions", "[]"))
	
	# 解析冲突规则
	config.conflicts = parse_conflicts(row.get("conflicts", "[]"))
	
	return config

# 解析效果类型
func parse_effect_type(type_str: String) -> Effect.EffectType:
	match type_str.to_lower():
		"instant":
			return Effect.EffectType.INSTANT
		"duration":
			return Effect.EffectType.DURATION
		"trigger":
			return Effect.EffectType.TRIGGER
		"status":
			return Effect.EffectType.STATUS
		"keyword":
			return Effect.EffectType.KEYWORD
		_:
			return Effect.EffectType.INSTANT

# 解析参数
func parse_parameters(params_str: String) -> Array[EffectParameter]:
	var params: Array[EffectParameter] = []
	var json = JSON.new()
	
	if json.parse(params_str) == OK:
		var data = json.data
		if data is Array:
			for param_data in data:
				var param = EffectParameter.new(
					param_data.get("name", ""),
					param_data.get("type", "number"),
					param_data.get("default_value", 0)
				)
				param.min_value = float(param_data.get("min_value", 0.0))
				param.max_value = float(param_data.get("max_value", 999.0))
				param.options = param_data.get("options", [])
				params.append(param)
	
	return params

# 解析触发条件
func parse_triggers(triggers_str: String) -> Array[TriggerCondition]:
	var triggers: Array[TriggerCondition] = []
	var json = JSON.new()
	
	if json.parse(triggers_str) == OK:
		var data = json.data
		if data is Array:
			for trigger_data in data:
				var trigger = TriggerCondition.new(
					trigger_data.get("type", ""),
					trigger_data.get("condition", ""),
					trigger_data.get("parameters", {})
				)
				triggers.append(trigger)
	
	return triggers

# 解析效果逻辑
func parse_logic(logic_str: String) -> Array[EffectLogic]:
	var logic_array: Array[EffectLogic] = []
	var json = JSON.new()
	
	if json.parse(logic_str) == OK:
		var data = json.data
		if data is Array:
			for logic_data in data:
				var logic = EffectLogic.new(
					logic_data.get("type", ""),
					logic_data.get("action", ""),
					logic_data.get("parameters", {}),
					logic_data.get("conditions", [])
				)
				logic_array.append(logic)
	
	return logic_array

# 解析移除条件
func parse_remove_conditions(conditions_str: String) -> Array[RemoveCondition]:
	var conditions: Array[RemoveCondition] = []
	var json = JSON.new()
	
	if json.parse(conditions_str) == OK:
		var data = json.data
		if data is Array:
			for condition_data in data:
				var condition = RemoveCondition.new(
					condition_data.get("type", ""),
					condition_data.get("condition", ""),
					condition_data.get("parameters", {})
				)
				conditions.append(condition)
	
	return conditions

# 解析冲突规则
func parse_conflicts(conflicts_str: String) -> Array[String]:
	var conflicts: Array[String] = []
	var json = JSON.new()
	
	if json.parse(conflicts_str) == OK:
		var data = json.data
		if data is Array:
			for conflict in data:
				conflicts.append(str(conflict))
	
	return conflicts

# 加载CSV文件
func load_csv_file(file_path: String) -> Array[Dictionary]:
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Cannot open CSV file: " + file_path)
		return []
	
	var rows: Array[Dictionary] = []
	var headers: Array[String] = []
	var is_first_line = true
	
	while not file.eof_reached():
		var line = file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		
		if is_first_line:
			headers = line.split(",")
			is_first_line = false
		else:
			var values = line.split(",")
			var row: Dictionary = {}
			
			for i in range(min(headers.size(), values.size())):
				row[headers[i]] = values[i]
			
			rows.append(row)
	
	file.close()
	return rows
```

### 8. 卡牌效果集成

```gdscript
# 卡牌效果系统
class_name CardEffectSystem
extends RefCounted

var effect_manager: EffectManager

func _init(p_effect_manager: EffectManager):
	effect_manager = p_effect_manager

# 执行卡牌效果
func execute_card_effects(card: Card, context: EffectContext) -> void:
	# 执行卡牌基础效果
	for effect in card.effects:
		execute_effect(effect, context)
	
	# 执行卡牌词缀效果
	for keyword in card.keywords:
		execute_keyword(keyword, context)

# 执行单个效果
func execute_effect(effect: Effect, context: EffectContext) -> void:
	var effect_config = load_effect_config(effect.id)
	if effect_config:
		# 合并卡牌参数和效果参数
		var merged_config = merge_parameters(effect_config, effect.parameters)
		effect_manager.add_effect(context.target.id, merged_config, context)

# 执行词缀
func execute_keyword(keyword: Keyword, context: EffectContext) -> void:
	var keyword_config = load_effect_config(keyword.id)
	if keyword_config:
		var merged_config = merge_parameters(keyword_config, keyword.parameters)
		effect_manager.add_effect(context.target.id, merged_config, context)

# 合并参数
func merge_parameters(config: EffectConfig, card_parameters: Dictionary) -> EffectConfig:
	var merged = config.duplicate()
	if card_parameters:
		for param in merged.parameters:
			if card_parameters.has(param.name):
				param.default_value = card_parameters[param.name]
	return merged

# 加载效果配置
func load_effect_config(effect_id: String) -> EffectConfig:
	# 从配置系统加载效果配置
	return effect_manager.get_effect_config(effect_id)
```

## 系统集成

### 1. 战斗管理器集成

```gdscript
# 战斗管理器中的效果系统集成
class_name CombatManager
extends Node

var effect_manager: EffectManager
var card_effect_system: CardEffectSystem

func _ready():
	effect_manager = EffectManager.new()
	add_child(effect_manager)
	card_effect_system = CardEffectSystem.new(effect_manager)

# 执行卡牌
func play_card(card: Card, source: Character, target: Character) -> void:
	var context = EffectContext.new(source, target, card, self)
	
	# 执行卡牌效果
	card_effect_system.execute_card_effects(card, context)
	
	# 触发相关效果
	effect_manager.trigger_effects("on_card_play", context)

# 更新战斗
func _process(delta: float) -> void:
	# 更新效果
	effect_manager.update_effects(delta)
	
	# 其他战斗逻辑...

# 添加Buff
func add_buff(target_id: String, buff_id: String, duration: float = -1.0) -> void:
	var buff_config = effect_manager.get_effect_config(buff_id)
	if buff_config:
		var context = EffectContext.new(null, get_character(target_id), null, self)
		effect_manager.add_effect(target_id, buff_config, context)

# 获取角色
func get_character(character_id: String) -> Character:
	# 实现获取角色的逻辑
	return null
```

### 2. 配置管理

```gdscript
# 配置管理器
class_name ConfigManager
extends RefCounted

var configs: Dictionary = {}
var csv_parser: CSVConfigParser

func _init():
	csv_parser = CSVConfigParser.new()

# 加载配置
func load_config(config_type: String, config_path: String) -> void:
	var csv_data = csv_parser.load_csv_file(config_path)
	
	match config_type:
		"effects":
			load_effects_config(csv_data)
		"cards":
			load_cards_config(csv_data)
		"characters":
			load_characters_config(csv_data)

# 加载效果配置
func load_effects_config(csv_data: Array[Dictionary]) -> void:
	for row in csv_data:
		var config = csv_parser.parse_effect_config(row)
		configs[config.id] = config

# 获取配置
func get_config(config_type: String, config_id: String) -> Variant:
	return configs.get(config_id)

# 热重载配置
func reload_config(config_type: String, config_path: String) -> void:
	# 清理旧配置
	configs.clear()
	
	# 重新加载配置
	load_config(config_type, config_path)
```

## 性能优化

### 1. 效果缓存

```gdscript
# 效果缓存系统
class_name EffectCache
extends RefCounted

var effect_cache: Dictionary = {}
var config_cache: Dictionary = {}

# 获取效果
func get_effect(effect_id: String) -> Effect:
	return effect_cache.get(effect_id)

# 缓存效果
func cache_effect(effect_id: String, effect: Effect) -> void:
	effect_cache[effect_id] = effect

# 获取配置
func get_config(config_id: String) -> EffectConfig:
	return config_cache.get(config_id)

# 缓存配置
func cache_config(config_id: String, config: EffectConfig) -> void:
	config_cache[config_id] = config

# 清理缓存
func clear_cache() -> void:
	effect_cache.clear()
	config_cache.clear()

# 检查缓存大小
func get_cache_size() -> int:
	return effect_cache.size() + config_cache.size()
```

### 2. 批量更新

```gdscript
# 批量更新管理器
class_name BatchUpdateManager
extends RefCounted

var update_queue: Array[UpdateTask] = []
var is_updating: bool = false

# 添加更新任务
func add_update_task(task: UpdateTask) -> void:
	update_queue.append(task)

# 执行批量更新
func execute_batch_update() -> void:
	if is_updating:
		return
	
	is_updating = true
	
	var tasks = update_queue.duplicate()
	update_queue.clear()
	
	for task in tasks:
		task.execute()
	
	is_updating = false

# 更新任务基类
class UpdateTask:
	extends RefCounted
	
	func execute() -> void:
		pass

# 效果更新任务
class EffectUpdateTask:
	extends UpdateTask
	
	var effect: Effect
	var context: EffectContext
	var delta_time: float
	
	func _init(p_effect: Effect, p_context: EffectContext, p_delta_time: float):
		effect = p_effect
		context = p_context
		delta_time = p_delta_time
	
	func execute() -> void:
		effect.update(context, delta_time)
```

## 扩展性设计

### 1. 插件系统

```gdscript
# 效果插件接口
class_name EffectPlugin
extends RefCounted

var name: String
var version: String

# 注册自定义效果
func register_effects(factory: EffectFactory) -> void:
	pass

# 注册自定义动作
func register_actions(engine: LogicEngine) -> void:
	pass

# 初始化插件
func initialize(context: PluginContext) -> void:
	pass

# 清理插件
func cleanup() -> void:
	pass

# 插件上下文
class PluginContext:
	var effect_factory: EffectFactory
	var logic_engine: LogicEngine
	
	func _init(p_factory: EffectFactory, p_engine: LogicEngine):
		effect_factory = p_factory
		logic_engine = p_engine

# 插件管理器
class_name PluginManager
extends RefCounted

var plugins: Dictionary = {}
var effect_factory: EffectFactory
var logic_engine: LogicEngine

func _init(p_factory: EffectFactory, p_engine: LogicEngine):
	effect_factory = p_factory
	logic_engine = p_engine

# 加载插件
func load_plugin(plugin: EffectPlugin) -> void:
	var context = PluginContext.new(effect_factory, logic_engine)
	
	plugin.initialize(context)
	plugin.register_effects(effect_factory)
	plugin.register_actions(logic_engine)
	
	plugins[plugin.name] = plugin

# 卸载插件
func unload_plugin(plugin_name: String) -> void:
	var plugin = plugins.get(plugin_name)
	if plugin:
		plugin.cleanup()
		plugins.erase(plugin_name)

# 获取插件
func get_plugin(plugin_name: String) -> EffectPlugin:
	return plugins.get(plugin_name)
```

### 2. 自定义效果示例

```gdscript
# 自定义效果示例
class_name CustomEffectPlugin
extends EffectPlugin

func _init():
	name = "CustomEffects"
	version = "1.0.0"

func initialize(context: PluginContext) -> void:
	# 初始化逻辑
	print("CustomEffectPlugin initialized")

func register_effects(factory: EffectFactory) -> void:
	factory.register_creator(Effect.EffectType.STATUS, CustomEffectCreator.new())

func register_actions(engine: LogicEngine) -> void:
	engine.register_handler("custom_action", CustomActionHandler.new())

func cleanup() -> void:
	# 清理逻辑
	print("CustomEffectPlugin cleaned up")

# 自定义效果创建器
class CustomEffectCreator:
	extends EffectCreator
	
	func create(config: EffectConfig) -> Effect:
		return CustomEffect.new(config)

# 自定义效果
class_name CustomEffect
extends Effect

func _init(p_config: EffectConfig):
	super._init(p_config)
	# 自定义初始化逻辑

func execute(context: EffectContext) -> void:
	# 自定义执行逻辑
	print("Custom effect executed: " + name)

func update(context: EffectContext, delta_time: float) -> void:
	# 自定义更新逻辑
	pass

# 自定义动作处理器
class CustomActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		# 自定义动作逻辑
		print("Custom action executed with parameters: ", parameters)
```

## 测试策略

### 1. 单元测试

```gdscript
# 效果测试
extends GutTest

var effect_manager: EffectManager

func before_each():
	effect_manager = EffectManager.new()
	add_child_autofree(effect_manager)

func test_add_effect_correctly():
	var config = load_test_config("bleed")
	var context = create_test_context()
	
	effect_manager.add_effect("target1", config, context)
	
	var effects = effect_manager.get_active_effects("target1")
	assert_eq(effects.size(), 1)
	assert_eq(effects[0].effect.id, "bleed")

func test_handle_effect_conflicts():
	# 测试效果冲突处理
	var config1 = load_test_config("stealth")
	var config2 = load_test_config("stealth")  # 相同效果
	var context = create_test_context()
	
	effect_manager.add_effect("target1", config1, context)
	effect_manager.add_effect("target1", config2, context)
	
	var effects = effect_manager.get_active_effects("target1")
	# 应该只有一个效果，因为冲突
	assert_eq(effects.size(), 1)

func test_stack_effects_correctly():
	# 测试效果叠加
	var config = load_test_config("poison")
	var context = create_test_context()
	
	effect_manager.add_effect("target1", config, context)
	effect_manager.add_effect("target1", config, context)
	
	var effects = effect_manager.get_active_effects("target1")
	assert_eq(effects.size(), 1)  # 应该叠加而不是新增
	assert_eq(effects[0].stacks, 2)  # 层数应该为2

# 辅助函数
func load_test_config(effect_id: String) -> EffectConfig:
	# 加载测试配置
	var config = EffectConfig.new()
	config.id = effect_id
	config.name = "Test Effect"
	config.type = Effect.EffectType.STATUS
	return config

func create_test_context() -> EffectContext:
	# 创建测试上下文
	var source = Character.new()
	var target = Character.new()
	return EffectContext.new(source, target, null, null)
```

### 2. 集成测试

```gdscript
# 战斗集成测试
extends GutTest

func test_execute_card_effects_in_combat():
	var combat = CombatManager.new()
	add_child_autofree(combat)
	
	var card = create_test_card()
	var source = create_test_character()
	var target = create_test_character()
	
	combat.play_card(card, source, target)
	
	# 验证效果是否正确应用
	var target_effects = combat.get_character_effects(target.id)
	assert_eq(target_effects.size(), 1)

func test_effect_trigger_system():
	var combat = CombatManager.new()
	add_child_autofree(combat)
	
	var config = load_test_config("bleed")
	var context = create_test_context()
	
	# 添加效果
	combat.effect_manager.add_effect("target1", config, context)
	
	# 触发效果
	combat.effect_manager.trigger_effects("on_card_use", context)
	
	# 验证触发是否正确
	# 这里需要根据具体实现来验证

# 辅助函数
func create_test_card() -> Card:
	var card = Card.new()
	card.id = "test_card"
	card.name = "Test Card"
	card.effects = []
	card.keywords = []
	return card

func create_test_character() -> Character:
	var character = Character.new()
	character.id = "test_character"
	character.name = "Test Character"
	return character
```

### 3. 性能测试

```gdscript
# 性能测试
extends GutTest

func test_effect_performance():
	var effect_manager = EffectManager.new()
	add_child_autofree(effect_manager)
	
	var start_time = Time.get_ticks_msec()
	
	# 添加大量效果
	for i in range(1000):
		var config = load_test_config("bleed")
		var context = create_test_context()
		effect_manager.add_effect("target" + str(i), config, context)
	
	var end_time = Time.get_ticks_msec()
	var duration = end_time - start_time
	
	# 验证性能
	assert_lt(duration, 1000)  # 应该在1秒内完成

func test_update_performance():
	var effect_manager = EffectManager.new()
	add_child_autofree(effect_manager)
	
	# 添加大量活跃效果
	for i in range(100):
		var config = load_test_config("poison")
		var context = create_test_context()
		effect_manager.add_effect("target" + str(i), config, context)
	
	var start_time = Time.get_ticks_msec()
	
	# 更新效果
	for i in range(100):
		effect_manager.update_effects(0.016)  # 60fps
	
	var end_time = Time.get_ticks_msec()
	var duration = end_time - start_time
	
	# 验证性能
	assert_lt(duration, 100)  # 应该在100ms内完成
```

## 总结

这个效果系统设计具有以下特点：

1. **高度可配置**: 所有效果通过CSV配置文件定义，便于策划编辑
2. **强扩展性**: 支持插件式扩展和自定义效果，便于程序员扩展
3. **性能优化**: 包含缓存、批量更新等优化机制，适合实时游戏
4. **Godot原生**: 使用GDScript和Godot引擎特性，完全适配项目
5. **易于测试**: 模块化设计便于单元测试和集成测试
6. **运行时动态**: 支持热重载配置和动态效果创建

### 主要优势

- **CSV配置**: 使用CSV格式便于策划在Excel中编辑，支持注释和复杂数据结构
- **GDScript实现**: 完全使用Godot的GDScript语言，充分利用引擎特性
- **Resource系统**: 利用Godot的Resource系统进行数据管理
- **节点树集成**: 效果管理器作为Node集成到Godot的节点树中
- **类型安全**: 使用GDScript的类型注解提供编译时检查

### 实际应用

通过这个设计，可以轻松地：
- 通过CSV配置文件组合出新的卡牌效果
- 在运行时动态加载和修改效果配置
- 扩展自定义效果类型和动作处理器
- 保持系统的稳定性和可维护性
- 充分利用Godot引擎的性能优势

这个系统完全适配Godot项目，使用GDScript和CSV配置，为卡牌对战游戏提供了强大而灵活的效果系统基础。 