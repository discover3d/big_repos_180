# 战斗角色类
class_name BattleCharacter
extends Character

const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")

# 战斗相关属性
var current_hp: int
var max_hp: int
var current_energy: int
var max_energy: int
var armor: int = 0
var fatigue_stacks: int = 0

# 时间相关
var energy_recovery_timer: float = 0.0
var draw_card_timer: float = 0.0
var energy_recovery_interval: float
var draw_card_interval: float

# 牌堆管理
var draw_pile: Array[Card] = []
var hand: Array[Card] = []
var discard_pile: Array[Card] = []
var consumed_pile: Array[Card] = []

# 效果系统
var effect_manager: EffectManager
var active_effects: Array[Effect] = []

# 状态标志
var is_stealthed: bool = false
var is_stunned: bool = false
var is_defense_stance: bool = false
var is_battle_stance: bool = false

# 游戏变量管理器
var game_vars

func _init(p_id: String, p_name: String, p_max_health: int = 100, p_attack: int = 10, p_defense: int = 5):
	super._init(p_id, p_name, p_max_health, p_attack, p_defense)
	
	game_vars = ConfigManager.get_game_vars()
	effect_manager = EffectManager.new()
	
	# 初始化战斗属性
	max_hp = p_max_health
	current_hp = max_hp
	max_energy = game_vars.get_int("max_energy", 10)
	current_energy = game_vars.get_int("initial_energy", 10)
	
	# 初始化时间间隔
	energy_recovery_interval = game_vars.get_float("energy_recovery_interval", 5.0)
	draw_card_interval = game_vars.get_float("draw_card_interval", 10.0)

# 更新角色状态
func update(delta_time: float) -> void:
	update_timers(delta_time)
	update_effects(delta_time)
	check_status_conditions()

# 更新计时器
func update_timers(delta_time: float) -> void:
	# 能量恢复
	energy_recovery_timer += delta_time
	if energy_recovery_timer >= energy_recovery_interval:
		recover_energy(1)
		energy_recovery_timer = 0.0
	
	# 抽卡计时
	draw_card_timer += delta_time
	if draw_card_timer >= draw_card_interval:
		draw_card()
		draw_card_timer = 0.0

# 更新效果
func update_effects(delta_time: float) -> void:
	effect_manager.update_effects(delta_time)

# 检查状态条件
func check_status_conditions() -> void:
	# 检查生命值
	if current_hp <= 0:
		current_hp = 0
		# 触发死亡事件
	
	# 检查能量值
	if current_energy > max_energy:
		current_energy = max_energy

# 受到伤害
func take_damage(amount: int, damage_type: String = "normal") -> void:
	var final_damage = calculate_final_damage(amount, damage_type)
	
	# 护甲优先承受伤害
	if armor > 0:
		var armor_damage = min(armor, final_damage)
		armor -= armor_damage
		final_damage -= armor_damage
	
	# 剩余伤害由生命值承受
	if final_damage > 0:
		current_hp = max(0, current_hp - final_damage)
	
	# 触发受伤事件
	trigger_damage_taken_event(amount, final_damage, damage_type)

# 计算最终伤害
func calculate_final_damage(base_damage: int, damage_type: String) -> int:
	var final_damage = base_damage
	
	match damage_type:
		"true_damage":
			# 真实伤害，无视防御
			return final_damage
		"normal":
			# 普通伤害，受防御减免
			final_damage = max(0, final_damage - defense)
		"piercing":
			# 穿透伤害，部分无视防御
			final_damage = max(0, final_damage - defense / 2)
	
	# 应用效果修正
	final_damage = apply_damage_modifiers(final_damage, damage_type)
	
	return final_damage

# 应用伤害修正
func apply_damage_modifiers(damage: int, damage_type: String) -> int:
	var modified_damage = damage
	
	# 检查脆弱状态
	if has_effect("fragile"):
		modified_damage *= 2
	
	# 检查其他效果
	for effect in active_effects:
		if effect.has_method("modify_damage"):
			modified_damage = effect.modify_damage(modified_damage, damage_type)
	
	return modified_damage

# 治疗
func heal(amount: int) -> void:
	var actual_heal = min(amount, max_hp - current_hp)
	current_hp = min(max_hp, current_hp + actual_heal)

# 恢复能量
func recover_energy(amount: int) -> int:
	var actual_recovery = min(amount, max_energy - current_energy)
	current_energy = min(max_energy, current_energy + actual_recovery)
	return actual_recovery

# 消耗能量
func consume_energy(amount: int) -> bool:
	if current_energy >= amount:
		current_energy -= amount
		return true
	return false

# 添加护甲
func add_armor(amount: int) -> void:
	armor += amount

# 移除护甲
func remove_armor(amount: int) -> void:
	armor = max(0, armor - amount)

# 抽卡
func draw_card() -> Card:
	if draw_pile.size() > 0:
		var card = draw_pile.pop_front()
		if hand.size() < game_vars.get_int("max_hand_size", 10):
			hand.append(card)
			return card
		else:
			# 手牌已满，进入弃牌堆
			discard_pile.append(card)
			return null
	else:
		# 抽牌堆为空，洗牌
		shuffle_discard_pile()
		if draw_pile.size() > 0:
			return draw_card()
		else:
			# 没有卡牌可抽，获得疲劳
			take_fatigue_damage()
			return null

# 洗牌
func shuffle_discard_pile() -> void:
	if discard_pile.size() > 0:
		draw_pile.append_array(discard_pile)
		discard_pile.clear()
		draw_pile.shuffle()
		
		# 增加疲劳层数
		fatigue_stacks += 1

# 疲劳伤害
func take_fatigue_damage() -> void:
	var fatigue_damage = game_vars.get_int("fatigue_damage", 1) * fatigue_stacks
	take_damage(fatigue_damage, "true_damage")

# 使用卡牌
func use_card(card: Card, target: BattleCharacter = null) -> bool:
	if not can_use_card(card):
		return false
	
	# 消耗能量
	if not consume_energy(card.cost):
		return false
	
	# 从手牌移除
	hand.erase(card)
	
	# 执行卡牌效果
	execute_card_effects(card, target)
	
	# 根据卡牌类型决定去向
	if card.has_keyword("consumed"):
		consumed_pile.append(card)
	else:
		discard_pile.append(card)
	
	return true

# 检查是否可以使用卡牌
func can_use_card(card: Card) -> bool:
	# 检查能量
	if current_energy < card.cost:
		return false
	
	# 检查状态
	if is_stunned:
		return false
	
	# 检查特殊条件
	if card.has_keyword("stealth_only") and not is_stealthed:
		return false
	
	return true

# 执行卡牌效果
func execute_card_effects(card: Card, target: BattleCharacter) -> void:
	var context = EffectContext.new(self, target, card)
	
	for effect in card.get_effects():
		effect.execute(context)

# 添加效果
func add_effect(effect: Effect) -> void:
	active_effects.append(effect)
	effect_manager.add_effect(id, effect.config, EffectContext.new(self, self))

# 移除效果
func remove_effect(effect_id: String) -> void:
	for i in range(active_effects.size()):
		if active_effects[i].id == effect_id:
			active_effects.remove_at(i)
			break

# 检查是否有指定效果
func has_effect(effect_id: String) -> bool:
	for effect in active_effects:
		if effect.id == effect_id:
			return true
	return false

# 触发受伤事件
func trigger_damage_taken_event(original_damage: int, actual_damage: int, damage_type: String) -> void:
	# 触发效果
	effect_manager.trigger_effects("on_damage_taken", EffectContext.new(self, self))
	
	# 检查潜行状态
	if is_stealthed:
		is_stealthed = false

# 获取生命值百分比
func get_hp_percentage() -> float:
	return float(current_hp) / float(max_hp) * 100.0

# 获取能量百分比
func get_energy_percentage() -> float:
	return float(current_energy) / float(max_energy) * 100.0

# 获取状态描述
func get_status_description() -> String:
	var status = []
	
	if is_stealthed:
		status.append("潜行")
	if is_stunned:
		status.append("眩晕")
	if is_defense_stance:
		status.append("防御姿态")
	if is_battle_stance:
		status.append("战斗姿态")
	if armor > 0:
		status.append("护甲: " + str(armor))
	if fatigue_stacks > 0:
		status.append("疲劳: " + str(fatigue_stacks))
	
	return ", ".join(status) 