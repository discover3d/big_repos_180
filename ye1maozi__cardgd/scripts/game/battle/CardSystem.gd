# 卡牌系统管理器
class_name CardSystem
extends RefCounted

const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")

# 卡牌类型枚举
enum CardType {
	ATTACK,     # 攻击牌
	SKILL,      # 技能牌
	ABILITY,    # 能力牌
	SPECIAL     # 特殊牌
}

# 卡牌品质枚举
enum CardQuality {
	CURSE,      # 诅咒
	COMMON,     # 普通
	RARE,       # 稀有
	EPIC,       # 史诗
	LEGENDARY   # 传说
}

# 目标类型枚举
enum TargetType {
	SELF,           # 仅自身
	SINGLE_ENEMY,   # 任意单体
	ALL_ENEMIES,    # 敌方全体
	ALL_ALLIES,     # 友方全体
	RANDOM          # 随机目标
}

# 卡牌工厂
var card_factory: CardFactory
var game_vars

func _init():
	card_factory = CardFactory.new()
	game_vars = ConfigManager.get_game_vars()

# 创建卡牌
func create_card(card_data: Dictionary) -> Card:
	return card_factory.create_card(card_data)

# 从CSV数据创建卡牌
func create_card_from_csv(row: Dictionary) -> Card:
	var card_data = {
		"id": row.get("id", ""),
		"name": row.get("name", ""),
		"type": parse_card_type(row.get("type", "skill")),
		"cost": int(row.get("cost", 0)),
		"life_cost": int(row.get("life_cost", 0)),
		"quality": parse_card_quality(row.get("rarity", "common")),
		"class": row.get("class", "universal"),
		"archetype": row.get("archetype", ""),
		"release_time": float(row.get("cast_time", 0.0)),
		"target_type": parse_target_type(row.get("target_type", "single_enemy")),
		"description": row.get("description", ""),
		"effects": parse_effects_from_csv(row.get("effects", "[]")),
		"keywords": parse_keywords_from_csv(row.get("keywords", "[]")),
		"parameters": parse_parameters_from_csv(row.get("parameters", "[]"))
	}
	
	return create_card(card_data)

# 解析卡牌类型
func parse_card_type(type_str: String) -> CardType:
	match type_str.to_lower():
		"attack":
			return CardType.ATTACK
		"skill":
			return CardType.SKILL
		"ability":
			return CardType.ABILITY
		"special":
			return CardType.SPECIAL
		_:
			return CardType.SKILL

# 解析卡牌品质
func parse_card_quality(quality_str: String) -> CardQuality:
	match quality_str.to_lower():
		"curse":
			return CardQuality.CURSE
		"common":
			return CardQuality.COMMON
		"rare":
			return CardQuality.RARE
		"epic":
			return CardQuality.EPIC
		"legendary":
			return CardQuality.LEGENDARY
		_:
			return CardQuality.COMMON

# 解析目标类型
func parse_target_type(target_str: String) -> TargetType:
	match target_str.to_lower():
		"self":
			return TargetType.SELF
		"single_enemy":
			return TargetType.SINGLE_ENEMY
		"all_enemies":
			return TargetType.ALL_ENEMIES
		"all_allies":
			return TargetType.ALL_ALLIES
		"random":
			return TargetType.RANDOM
		_:
			return TargetType.SINGLE_ENEMY

# 从CSV解析效果
func parse_effects_from_csv(effects_str: String) -> Array:
	var effects = []
	var json = JSON.new()
	
	if json.parse(effects_str) == OK:
		var data = json.data
		if data is Array:
			for effect_data in data:
				var effect = create_effect_from_data(effect_data)
				if effect:
					effects.append(effect)
	
	return effects

# 从CSV解析关键词
func parse_keywords_from_csv(keywords_str: String) -> Array:
	var keywords = []
	var json = JSON.new()
	
	if json.parse(keywords_str) == OK:
		var data = json.data
		if data is Array:
			for keyword in data:
				keywords.append(str(keyword))
	
	return keywords

# 从CSV解析参数
func parse_parameters_from_csv(params_str: String) -> Dictionary:
	var params = {}
	var json = JSON.new()
	
	if json.parse(params_str) == OK:
		var data = json.data
		if data is Array:
			for param_data in data:
				if param_data.has("name") and param_data.has("value"):
					params[param_data["name"]] = param_data["value"]
	
	return params

# 从数据创建效果
func create_effect_from_data(effect_data: Dictionary) -> Effect:
	var effect_type = effect_data.get("type", "")
	var target = effect_data.get("target", "single_enemy")
	var amount = effect_data.get("amount", 0)
	
	match effect_type:
		"damage":
			return create_damage_effect(amount, target)
		"heal":
			return create_heal_effect(amount, target)
		"draw_cards":
			return create_draw_effect(amount, target)
		"add_armor":
			return create_armor_effect(amount, target)
		"add_buff":
			return create_buff_effect(effect_data.get("buff_id", ""), target)
		"modify_attribute":
			return create_attribute_effect(effect_data.get("attribute", ""), effect_data.get("value", 0), target)
		_:
			return null

# 创建伤害效果
func create_damage_effect(amount: int, target: String) -> Effect:
	# 这里需要创建具体的伤害效果对象
	# 暂时返回null，后续完善
	return null

# 创建治疗效果
func create_heal_effect(amount: int, target: String) -> Effect:
	# 这里需要创建具体的治疗效果对象
	return null

# 创建抽卡效果
func create_draw_effect(amount: int, target: String) -> Effect:
	# 这里需要创建具体的抽卡效果对象
	return null

# 创建护甲效果
func create_armor_effect(amount: int, target: String) -> Effect:
	# 这里需要创建具体的护甲效果对象
	return null

# 创建Buff效果
func create_buff_effect(buff_id: String, target: String) -> Effect:
	# 这里需要创建具体的Buff效果对象
	return null

# 创建属性修改效果
func create_attribute_effect(attribute: String, value: int, target: String) -> Effect:
	# 这里需要创建具体的属性修改效果对象
	return null

# 计算卡牌伤害
func calculate_card_damage(card: Card, character: BattleCharacter) -> int:
	var base_damage = get_base_damage_by_cost(card.cost)
	var quality_modifier = get_quality_modifier(card.quality)
	var attack_bonus = character.attack
	
	return int((base_damage + attack_bonus) * (1.0 + quality_modifier))

# 根据费用获取基础伤害
func get_base_damage_by_cost(cost: int) -> int:
	match cost:
		0:
			return game_vars.get_int("cost_0_damage", 0)
		1:
			return game_vars.get_int("cost_1_damage", 2)
		2:
			return game_vars.get_int("cost_2_damage", 6)
		3:
			return game_vars.get_int("cost_3_damage", 10)
		4:
			return game_vars.get_int("cost_4_damage", 14)
		5:
			return game_vars.get_int("cost_5_damage", 18)
		_:
			return cost * 3

# 获取品质修正系数
func get_quality_modifier(quality: CardQuality) -> float:
	match quality:
		CardQuality.CURSE:
			return game_vars.get_float("curse_quality_modifier", 0.0)
		CardQuality.COMMON:
			return game_vars.get_float("common_quality_modifier", 0.0)
		CardQuality.RARE:
			return game_vars.get_float("rare_quality_modifier", 0.1)
		CardQuality.EPIC:
			return game_vars.get_float("epic_quality_modifier", 0.2)
		CardQuality.LEGENDARY:
			return game_vars.get_float("legendary_quality_modifier", 0.3)
		_:
			return 0.0

# 检查卡牌使用条件
func can_use_card(card: Card, character: BattleCharacter) -> bool:
	# 检查能量
	if character.current_energy < card.cost:
		return false
	
	# 检查生命消耗
	if card.has_keyword("life_cost") and character.current_hp <= card.get_parameter("life_cost", 0):
		return false
	
	# 检查特殊条件
	if card.has_keyword("stealth_only") and not character.is_stealthed:
		return false
	
	return true

# 获取卡牌描述
func get_card_description(card: Card, character: BattleCharacter = null) -> String:
	var description = card.description
	
	# 替换变量
	if character:
		description = description.replace("{damage}", str(calculate_card_damage(card, character)))
		description = description.replace("{cost}", str(card.cost))
	
	return description

# 卡牌工厂类
class CardFactory:
	extends RefCounted
	
	func create_card(data: Dictionary) -> Card:
		var card = Card.new(
			data.get("id", ""),
			data.get("name", ""),
			data.get("cost", 0),
			data.get("type", "spell"),
			data.get("description", "")
		)
		
		# 添加效果
		var effects = data.get("effects", [])
		for effect in effects:
			card.add_effect(effect)
		
		# 添加关键词
		var keywords = data.get("keywords", [])
		for keyword in keywords:
			card.add_keyword(keyword)
		
		return card 