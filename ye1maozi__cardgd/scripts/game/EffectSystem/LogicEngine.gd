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
	if logic.conditions != null and logic.conditions.size() > 0:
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

class RemoveBuffActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var buff_id = parameters.get("buff_id", "")
		if buff_id != "":
			context.combat.remove_buff(context.target.id, buff_id)

class ModifyAttributeActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var attribute = parameters.get("attribute", "")
		var value = parameters.get("value", 0)
		var duration = parameters.get("duration", -1.0)
		
		if attribute != "":
			context.target.modify_attribute(attribute, value, duration)

class DrawCardActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var count = parameters.get("count", 1)
		context.target.draw_cards(int(count))

class DiscardCardActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var count = parameters.get("count", 1)
		context.target.discard_cards(int(count))

class AddKeywordActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var keyword = parameters.get("keyword", "")
		if keyword != "":
			context.target.add_keyword(keyword)

class RemoveKeywordActionHandler:
	extends ActionHandler
	
	func execute(parameters: Dictionary, context: EffectContext) -> void:
		var keyword = parameters.get("keyword", "")
		if keyword != "":
			context.target.remove_keyword(keyword) 