# 效果上下文类
class_name EffectContext
extends RefCounted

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