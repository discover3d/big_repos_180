# 卡牌类
class_name Card
extends RefCounted

var id: String
var name: String
var cost: int
var card_type: String
var description: String
var effects: Array[Effect] = []

func _init(p_id: String, p_name: String, p_cost: int = 0, p_card_type: String = "spell", p_description: String = ""):
	id = p_id
	name = p_name
	cost = p_cost
	card_type = p_card_type
	description = p_description

# 添加效果
func add_effect(effect: Effect) -> void:
	effects.append(effect)

# 获取效果列表
func get_effects() -> Array[Effect]:
	return effects

# 执行卡牌效果
func execute_effects(context: EffectContext) -> void:
	for effect in effects:
		effect.execute(context) 
