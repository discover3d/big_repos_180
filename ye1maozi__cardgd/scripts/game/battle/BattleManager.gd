# 战斗管理器
class_name BattleManager
extends Node

const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")

# 战斗状态
enum BattleState {
	INITIALIZING,    # 初始化中
	WAITING,         # 等待开始
	PLAYER_TURN,     # 玩家回合
	ENEMY_TURN,      # 敌人回合
	FINISHED         # 战斗结束
}

# 战斗参与者
var player: BattleCharacter
var enemy: BattleCharacter
var current_state: BattleState = BattleState.INITIALIZING

# 战斗配置
var game_vars
var battle_duration: float = 300.0
var battle_timer: float = 0.0

# 事件信号
signal battle_started
signal battle_ended(winner: BattleCharacter)
signal turn_started(character: BattleCharacter)
signal turn_ended(character: BattleCharacter)
signal card_used(card: Card, user: BattleCharacter, target: BattleCharacter)
signal damage_dealt(attacker: BattleCharacter, target: BattleCharacter, damage: int)
signal character_died(character: BattleCharacter)

func _init():
	game_vars = ConfigManager.get_game_vars()
	battle_duration = game_vars.get_float("standard_battle_duration", 300.0)

# 初始化战斗
func initialize_battle(player_data: Dictionary, enemy_data: Dictionary) -> void:
	current_state = BattleState.INITIALIZING
	
	# 创建角色
	player = create_battle_character(player_data)
	enemy = create_battle_character(enemy_data)
	
	# 初始化牌堆
	initialize_decks()
	
	# 设置初始状态
	setup_initial_state()
	
	current_state = BattleState.WAITING

# 创建战斗角色
func create_battle_character(data: Dictionary) -> BattleCharacter:
	var character = preload("res://scripts/game/battle/BattleCharacter.gd").new(
		data.get("id", ""),
		data.get("name", ""),
		data.get("max_hp", 180),
		data.get("attack", 0),
		data.get("defense", 0)
	)
	
	# 设置额外属性
	character.max_energy = data.get("max_energy", 10)
	character.current_energy = data.get("initial_energy", 10)
	
	return character

# 初始化牌堆
func initialize_decks() -> void:
	# 加载卡牌数据
	var csv_parser = preload("res://scripts/game/data/CSVConfigParser.gd").new()
	var card_rows = csv_parser.load_csv_file("res://data/cards.csv")
	
	# 为玩家创建牌堆
	create_deck_for_character(player, card_rows)
	
	# 为敌人创建牌堆
	create_deck_for_character(enemy, card_rows)

# 为角色创建牌堆
func create_deck_for_character(character: BattleCharacter, card_rows: Array) -> void:
	var deck: Array[Card] = []
	
	for row in card_rows:
		if row.get("class", "") == character.id or row.get("class", "") == "universal":
			var card = create_card_from_row(row)
			if card:
				deck.append(card)
	
	# 洗牌
	deck.shuffle()
	character.draw_pile = deck

# 从CSV行创建卡牌
func create_card_from_row(row: Dictionary) -> Card:
	var card = Card.new(
		row.get("id", ""),
		row.get("name", ""),
		int(row.get("cost", 0)),
		row.get("type", "spell"),
		row.get("description", "")
	)
	
	# 解析效果
	var effects_str = row.get("effects", "[]")
	var effects = parse_card_effects(effects_str)
	for effect in effects:
		card.add_effect(effect)
	
	# 解析关键词
	var keywords_str = row.get("keywords", "[]")
	var keywords = parse_keywords(keywords_str)
	for keyword in keywords:
		card.add_keyword(keyword)
	
	return card

# 解析卡牌效果
func parse_card_effects(effects_str: String) -> Array:
	var effects = []
	var json = JSON.new()
	
	if json.parse(effects_str) == OK:
		var data = json.data
		if data is Array:
			for effect_data in data:
				# 这里需要根据效果类型创建相应的效果对象
				# 暂时返回空数组，后续完善
				pass
	
	return effects

# 解析关键词
func parse_keywords(keywords_str: String) -> Array:
	var keywords = []
	var json = JSON.new()
	
	if json.parse(keywords_str) == OK:
		var data = json.data
		if data is Array:
			for keyword in data:
				keywords.append(str(keyword))
	
	return keywords

# 设置初始状态
func setup_initial_state() -> void:
	# 设置初始手牌
	draw_initial_hand(player)
	draw_initial_hand(enemy)
	
	# 应用固有效果
	apply_inherent_effects(player)
	apply_inherent_effects(enemy)

# 抽取初始手牌
func draw_initial_hand(character: BattleCharacter) -> void:
	var initial_hand_size = game_vars.get_int("initial_hand_size", 2)
	
	for i in range(initial_hand_size):
		character.draw_card()

# 应用固有效果
func apply_inherent_effects(character: BattleCharacter) -> void:
	# 检查固有卡牌
	for card in character.hand:
		if card.has_keyword("inherent"):
			# 应用固有效果
			pass

# 开始战斗
func start_battle() -> void:
	current_state = BattleState.PLAYER_TURN
	battle_timer = 0.0
	battle_started.emit()
	start_turn(player)

# 开始回合
func start_turn(character: BattleCharacter) -> void:
	turn_started.emit(character)
	
	# 回合开始效果
	trigger_turn_start_effects(character)
	
	# 如果是AI角色，执行AI行动
	if character == enemy:
		execute_ai_turn()

# 结束回合
func end_turn(character: BattleCharacter) -> void:
	# 回合结束效果
	trigger_turn_end_effects(character)
	
	turn_ended.emit(character)
	
	# 切换到下一个角色
	if character == player:
		start_turn(enemy)
	else:
		start_turn(player)

# 触发回合开始效果
func trigger_turn_start_effects(character: BattleCharacter) -> void:
	character.effect_manager.trigger_effects("on_turn_start", 
		preload("res://scripts/game/EffectSystem/EffectContext.gd").new(character, character))

# 触发回合结束效果
func trigger_turn_end_effects(character: BattleCharacter) -> void:
	character.effect_manager.trigger_effects("on_turn_end", 
		preload("res://scripts/game/EffectSystem/EffectContext.gd").new(character, character))

# 执行AI回合
func execute_ai_turn() -> void:
	# 简单的AI逻辑
	var ai_cards = enemy.hand.duplicate()
	
	for card in ai_cards:
		if enemy.can_use_card(card):
			# 选择目标（简单逻辑：总是攻击玩家）
			use_card(enemy, card, player)
			
			# 等待一段时间再出下一张牌
			await get_tree().create_timer(1.0).timeout
	
	# AI回合结束
	end_turn(enemy)

# 使用卡牌
func use_card(user: BattleCharacter, card: Card, target: BattleCharacter) -> bool:
	if not user.can_use_card(card):
		return false
	
	# 使用卡牌
	var success = user.use_card(card, target)
	
	if success:
		card_used.emit(card, user, target)
		
		# 执行卡牌效果
		execute_card_effects(card, user, target)
	
	return success

# 执行卡牌效果
func execute_card_effects(card: Card, user: BattleCharacter, target: BattleCharacter) -> void:
	var context = preload("res://scripts/game/EffectSystem/EffectContext.gd").new(user, target, card)
	
	for effect in card.get_effects():
		effect.execute(context)

# 处理伤害
func deal_damage(attacker: BattleCharacter, target: BattleCharacter, damage: int, damage_type: String = "normal") -> void:
	var final_damage = target.calculate_final_damage(damage, damage_type)
	target.take_damage(final_damage, damage_type)
	
	damage_dealt.emit(attacker, target, final_damage)
	
	# 检查死亡
	check_character_death(target)

# 检查角色死亡
func check_character_death(character: BattleCharacter) -> void:
	if character.current_hp <= 0:
		character_died.emit(character)
		end_battle(get_opponent(character))

# 获取对手
func get_opponent(character: BattleCharacter) -> BattleCharacter:
	if character == player:
		return enemy
	else:
		return player

# 结束战斗
func end_battle(winner: BattleCharacter) -> void:
	current_state = BattleState.FINISHED
	battle_ended.emit(winner)

# 更新战斗
func update(delta_time: float) -> void:
	if current_state == BattleState.PLAYER_TURN or current_state == BattleState.ENEMY_TURN:
		battle_timer += delta_time
		
		# 检查战斗超时
		if battle_timer >= battle_duration:
			end_battle_by_timeout()
		
		# 更新角色状态
		player.update(delta_time)
		enemy.update(delta_time)

# 超时结束战斗
func end_battle_by_timeout() -> void:
	# 生命值高的获胜
	var winner = player if player.current_hp > enemy.current_hp else enemy
	if player.current_hp == enemy.current_hp:
		winner = null  # 平局
	
	end_battle(winner)

# 获取战斗状态
func get_battle_state() -> BattleState:
	return current_state

# 获取战斗信息
func get_battle_info() -> Dictionary:
	return {
		"state": current_state,
		"timer": battle_timer,
		"duration": battle_duration,
		"player": {
			"hp": player.current_hp,
			"max_hp": player.max_hp,
			"energy": player.current_energy,
			"max_energy": player.max_energy,
			"hand_size": player.hand.size(),
			"deck_size": player.draw_pile.size(),
			"discard_size": player.discard_pile.size()
		},
		"enemy": {
			"hp": enemy.current_hp,
			"max_hp": enemy.max_hp,
			"energy": enemy.current_energy,
			"max_energy": enemy.max_energy,
			"hand_size": enemy.hand.size(),
			"deck_size": enemy.draw_pile.size(),
			"discard_size": enemy.discard_pile.size()
		}
	} 