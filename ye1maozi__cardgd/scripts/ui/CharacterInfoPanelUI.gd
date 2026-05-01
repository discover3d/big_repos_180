# 角色信息面板UI - 统一处理玩家和敌方角色信息
class_name CharacterInfoPanelUI
extends Panel

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# UI节点引用
@onready var character_name_label: Label = $CharacterInfoContainer/CharacterNameLabel
@onready var health_bar: ProgressBar = $CharacterInfoContainer/BasicStatsContainer/HealthContainer/HealthBar
@onready var health_label: Label = $CharacterInfoContainer/BasicStatsContainer/HealthContainer/HealthLabel
@onready var energy_bar: ProgressBar = $CharacterInfoContainer/BasicStatsContainer/EnergyContainer/EnergyBar
@onready var energy_label: Label = $CharacterInfoContainer/BasicStatsContainer/EnergyContainer/EnergyLabel
@onready var attack_label: Label = $CharacterInfoContainer/BasicStatsContainer/CombatStatsContainer/AttackLabel
@onready var defense_label: Label = $CharacterInfoContainer/BasicStatsContainer/CombatStatsContainer/DefenseLabel
@onready var armor_label: Label = $CharacterInfoContainer/BasicStatsContainer/CombatStatsContainer/ArmorLabel
@onready var draw_pile_label: Label = $CharacterInfoContainer/DeckInfoContainer/DeckStatsContainer/DrawPileLabel
@onready var hand_label: Label = $CharacterInfoContainer/DeckInfoContainer/DeckStatsContainer/HandLabel
@onready var discard_label: Label = $CharacterInfoContainer/DeckInfoContainer/DeckStatsContainer/DiscardLabel
@onready var consumed_label: Label = $CharacterInfoContainer/DeckInfoContainer/DeckStatsContainer/ConsumedLabel
@onready var status_list: VBoxContainer = $CharacterInfoContainer/StatusEffectsContainer/StatusList
@onready var draw_timer_label: Label = $CharacterInfoContainer/TimersContainer/DrawTimerLabel
@onready var energy_timer_label: Label = $CharacterInfoContainer/TimersContainer/EnergyTimerLabel
@onready var fatigue_label: Label = $CharacterInfoContainer/TimersContainer/FatigueLabel

# 角色数据
var character_data: Dictionary = {}
var is_player: bool = false

func _ready():
	setup_ui()

# 设置UI
func setup_ui():
	# 初始化UI状态
	update_display()

# 设置角色数据
func set_character_data(data: Dictionary, player: bool = false):
	character_data = data
	is_player = player
	update_display()

# 更新显示
func update_display():
	if character_data.is_empty():
		return
	
	# 更新基础信息
	update_basic_info()
	
	# 更新战斗属性
	update_combat_stats()
	
	# 更新牌堆信息
	update_deck_info()
	
	# 更新状态效果
	update_status_effects()
	
	# 更新计时器
	update_timers()

# 更新基础信息
func update_basic_info():
	if character_name_label:
		var name_text = character_data.get("name", "未知角色")
		if is_player:
			character_name_label.text = "玩家: " + name_text
		else:
			character_name_label.text = "敌方: " + name_text
	
	# 更新生命值
	var current_hp = character_data.get("current_hp", 0)
	var max_hp = character_data.get("max_hp", 0)
	var hp_percentage = float(current_hp) / float(max_hp) * 100.0 if max_hp > 0 else 0.0
	
	if health_bar:
		health_bar.value = hp_percentage
		# 根据血量设置颜色
		update_health_bar_color(health_bar, hp_percentage)
	
	if health_label:
		health_label.text = "生命值: %d/%d" % [current_hp, max_hp]
	
	# 更新能量值
	var current_energy = character_data.get("current_energy", 0)
	var max_energy = character_data.get("max_energy", 0)
	var energy_percentage = float(current_energy) / float(max_energy) * 100.0 if max_energy > 0 else 0.0
	
	if energy_bar:
		energy_bar.value = energy_percentage
		# 根据能量设置颜色
		update_energy_bar_color(energy_bar, energy_percentage)
	
	if energy_label:
		energy_label.text = "能量: %d/%d" % [current_energy, max_energy]

# 更新战斗属性
func update_combat_stats():
	if attack_label:
		attack_label.text = "攻击: %d" % character_data.get("attack", 0)
	
	if defense_label:
		defense_label.text = "防御: %d" % character_data.get("defense", 0)
	
	if armor_label:
		armor_label.text = "护甲: %d" % character_data.get("armor", 0)

# 更新牌堆信息
func update_deck_info():
	var deck_data = character_data.get("deck", {})
	
	if draw_pile_label:
		draw_pile_label.text = "抽牌堆: %d" % deck_data.get("draw_pile_size", 0)
	
	if hand_label:
		hand_label.text = "手牌: %d" % deck_data.get("hand_size", 0)
	
	if discard_label:
		discard_label.text = "弃牌堆: %d" % deck_data.get("discard_pile_size", 0)
	
	if consumed_label:
		consumed_label.text = "消耗: %d" % deck_data.get("consumed_pile_size", 0)

# 更新状态效果
func update_status_effects():
	if not status_list:
		return
	
	# 清空现有状态
	for child in status_list.get_children():
		child.queue_free()
	
	# 添加状态效果
	var status_effects = character_data.get("status_effects", [])
	if status_effects.is_empty():
		var no_status_label = Label.new()
		no_status_label.text = "• 无状态效果"
		status_list.add_child(no_status_label)
	else:
		for effect in status_effects:
			var effect_label = Label.new()
			effect_label.text = "• %s (%s)" % [effect.get("name", ""), effect.get("description", "")]
			status_list.add_child(effect_label)

# 更新计时器
func update_timers():
	var timers = character_data.get("timers", {})
	
	if draw_timer_label:
		var draw_time = timers.get("draw_timer", 0.0)
		draw_timer_label.text = "抽卡: %.1f秒" % draw_time
	
	if energy_timer_label:
		var energy_time = timers.get("energy_timer", 0.0)
		energy_timer_label.text = "回蓝: %.1f秒" % energy_time
	
	if fatigue_label:
		var fatigue_stacks = character_data.get("fatigue_stacks", 0)
		fatigue_label.text = "疲劳: %d层" % fatigue_stacks

# 更新生命值条颜色
func update_health_bar_color(health_bar: ProgressBar, percentage: float):
	if percentage > 60.0:
		health_bar.modulate = Color.GREEN
	elif percentage > 30.0:
		health_bar.modulate = Color.YELLOW
	else:
		health_bar.modulate = Color.RED

# 更新能量条颜色
func update_energy_bar_color(energy_bar: ProgressBar, percentage: float):
	if percentage > 60.0:
		energy_bar.modulate = Color.BLUE
	elif percentage > 30.0:
		energy_bar.modulate = Color.CYAN
	else:
		energy_bar.modulate = Color.ORANGE

# 更新手牌数量
func update_hand_count(count: int):
	if hand_label:
		hand_label.text = "手牌: %d" % count

# 更新计时器
func update_timers_data(draw_timer: float, energy_timer: float):
	if draw_timer_label:
		draw_timer_label.text = "抽卡: %.1f秒" % draw_timer
	if energy_timer_label:
		energy_timer_label.text = "回蓝: %.1f秒" % energy_timer

# 设置UI数据（兼容接口）
func set_ui_data(data: Dictionary):
	set_character_data(data, data.get("is_player", false))

# 从BattleCharacter对象更新数据
func update_from_battle_character(character):
	if not character:
		return
	
	var data = {
		"name": character.name,
		"current_hp": character.current_hp,
		"max_hp": character.max_hp,
		"current_energy": character.current_energy,
		"max_energy": character.max_energy,
		"attack": character.attack,
		"defense": character.defense,
		"armor": character.armor,
		"fatigue_stacks": character.fatigue_stacks,
		"deck": {
			"draw_pile_size": character.draw_pile.size(),
			"hand_size": character.hand.size(),
			"discard_pile_size": character.discard_pile.size(),
			"consumed_pile_size": character.consumed_pile.size()
		},
		"timers": {
			"draw_timer": character.draw_card_timer,
			"energy_timer": character.energy_recovery_timer
		},
		"status_effects": get_status_effects_from_character(character)
	}
	
	set_character_data(data, is_player)

# 从角色获取状态效果
func get_status_effects_from_character(character) -> Array:
	var effects = []
	
	# 检查各种状态
	if character.is_stealthed:
		effects.append({"name": "潜行", "description": "无法被攻击"})
	if character.is_stunned:
		effects.append({"name": "眩晕", "description": "无法行动"})
	if character.is_defense_stance:
		effects.append({"name": "防御姿态", "description": "防御力提升"})
	if character.is_battle_stance:
		effects.append({"name": "战斗姿态", "description": "攻击力提升"})
	
	# 添加活跃效果
	for effect in character.active_effects:
		effects.append({
			"name": effect.name if effect.has("name") else "效果",
			"description": effect.description if effect.has("description") else ""
		})
	
	return effects 