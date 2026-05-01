# 角色类
class_name Character
extends RefCounted

var id: String
var name: String
var max_health: int
var current_health: int
var attack: int
var defense: int
var keywords: Array[String] = []
var buffs: Array[String] = []
var attributes: Dictionary = {}

func _init(p_id: String, p_name: String, p_max_health: int = 100, p_attack: int = 10, p_defense: int = 5):
	id = p_id
	name = p_name
	max_health = p_max_health
	current_health = max_health
	attack = p_attack
	defense = p_defense

# 受到伤害
func take_damage(amount: int, damage_type: String = "normal") -> void:
	current_health = max(0, current_health - amount)

# 治疗
func heal(amount: int) -> void:
	current_health = min(max_health, current_health + amount)

# 获取防御力
func get_defense() -> int:
	return defense

# 添加关键词
func add_keyword(keyword: String) -> void:
	if not keywords.has(keyword):
		keywords.append(keyword)

# 移除关键词
func remove_keyword(keyword: String) -> void:
	keywords.erase(keyword)

# 修改属性
func modify_attribute(attribute: String, value: int, duration: float = -1.0) -> void:
	attributes[attribute] = value

# 抽卡
func draw_cards(count: int) -> void:
	# 这里需要连接到实际的卡牌系统
	pass

# 弃卡
func discard_cards(count: int) -> void:
	# 这里需要连接到实际的卡牌系统
	pass 