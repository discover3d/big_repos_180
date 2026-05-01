# 角色信息UI面板
class_name BattleEntityInfoUI
extends Panel

# UI节点引用
@onready var name_label: Label = $VBoxContainer/BasicStatsContainer/NameLabel
@onready var health_bar: ProgressBar = $VBoxContainer/BasicStatsContainer/HealthContainer/HealthBar
@onready var health_label: Label = $VBoxContainer/BasicStatsContainer/HealthContainer/HealthLabel
@onready var energy_bar: ProgressBar = $VBoxContainer/BasicStatsContainer/EnergyContainer/EnergyBar
@onready var energy_label: Label = $VBoxContainer/BasicStatsContainer/EnergyContainer/EnergyLabel
@onready var attack_label: Label = $VBoxContainer/BasicStatsContainer/CombatStatsContainer/AttackLabel
@onready var defense_label: Label = $VBoxContainer/BasicStatsContainer/CombatStatsContainer/DefenseLabel
@onready var armor_label: Label = $VBoxContainer/BasicStatsContainer/CombatStatsContainer/ArmorLabel
@onready var draw_pile_label: Label = $VBoxContainer/DeckInfoContainer/DeckStatsContainer/DrawPileLabel
@onready var hand_label: Label = $VBoxContainer/DeckInfoContainer/DeckStatsContainer/HandLabel
@onready var discard_label: Label = $VBoxContainer/DeckInfoContainer/DeckStatsContainer/DiscardLabel
@onready var consumed_label: Label = $VBoxContainer/DeckInfoContainer/DeckStatsContainer/ConsumedLabel
@onready var status_list: VBoxContainer = $VBoxContainer/StatusEffectsContainer/StatusList
@onready var draw_timer_label: Label = $VBoxContainer/TimersContainer/DrawTimerLabel
@onready var energy_timer_label: Label = $VBoxContainer/TimersContainer/EnergyTimerLabel
@onready var fatigue_label: Label = $VBoxContainer/TimersContainer/FatigueLabel

# 角色数据
var character_data: Dictionary = {}

func _ready():
	setup_ui()

# 设置UI
func setup_ui():
	# 初始化为隐藏状态
	visible = false

# 设置角色数据
func set_character_data(data: Dictionary):
	character_data = data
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
	if name_label:
		name_label.text = "名称: " + character_data.get("name", "未知角色")
	
	# 更新生命值
	var current_hp = character_data.get("current_hp", 0)
	var max_hp = character_data.get("max_hp", 0)
	var hp_percentage = float(current_hp) / float(max_hp) * 100.0 if max_hp > 0 else 0.0
	
	if health_bar:
		health_bar.value = hp_percentage
		# 根据血量设置颜色
		if hp_percentage > 60:
			health_bar.modulate = Color.GREEN
		elif hp_percentage > 30:
			health_bar.modulate = Color.YELLOW
		else:
			health_bar.modulate = Color.RED
	
	if health_label:
		health_label.text = "生命值: %d/%d" % [current_hp, max_hp]
	
	# 更新能量值
	var current_energy = character_data.get("current_energy", 0)
	var max_energy = character_data.get("max_energy", 0)
	var energy_percentage = float(current_energy) / float(max_energy) * 100.0 if max_energy > 0 else 0.0
	
	if energy_bar:
		energy_bar.value = energy_percentage
		# 根据能量设置颜色
		if energy_percentage > 60:
			energy_bar.modulate = Color.BLUE
		elif energy_percentage > 30:
			energy_bar.modulate = Color.CYAN
		else:
			energy_bar.modulate = Color.ORANGE
	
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
		draw_timer_label.text = "抽卡: %.1fs" % draw_time
	
	if energy_timer_label:
		var energy_time = timers.get("energy_timer", 0.0)
		energy_timer_label.text = "回蓝: %.1fs" % energy_time
	
	if fatigue_label:
		var fatigue_stacks = character_data.get("fatigue_stacks", 0)
		fatigue_label.text = "疲劳: %d层" % fatigue_stacks

# 显示面板
func show_panel():
	visible = true

# 隐藏面板
func hide_panel():
	visible = false

# 设置面板位置
func set_panel_position(pos: Vector2):
	position = pos 