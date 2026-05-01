# 战斗系统使用示例
class_name BattleExample
extends Node

const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")

# 战斗管理器
var battle_manager
var game_vars

func _init():
	game_vars = ConfigManager.get_game_vars()
	battle_manager = preload("res://scripts/game/battle/BattleManager.gd").new()

# 运行示例战斗
func run_example_battle() -> void:
	print("=== 战斗系统示例 ===")
	
	# 1. 初始化战斗
	initialize_battle()
	
	# 2. 连接信号
	connect_signals()
	
	# 3. 开始战斗
	battle_manager.start_battle()
	
	# 4. 模拟玩家操作
	simulate_player_actions()
	
	print("=== 示例完成 ===")

# 初始化战斗
func initialize_battle() -> void:
	# 玩家数据
	var player_data = {
		"id": "warrior",
		"name": "武器战",
		"max_hp": 180,
		"attack": 0,
		"defense": 0,
		"max_energy": 10,
		"initial_energy": 10
	}
	
	# 敌人数据
	var enemy_data = {
		"id": "warrior",
		"name": "防战",
		"max_hp": 200,
		"attack": 0,
		"defense": 2,
		"max_energy": 8,
		"initial_energy": 8
	}
	
	# 初始化战斗
	battle_manager.initialize_battle(player_data, enemy_data)
	print("战斗已初始化")

# 连接信号
func connect_signals() -> void:
	battle_manager.battle_started.connect(_on_battle_started)
	battle_manager.battle_ended.connect(_on_battle_ended)
	battle_manager.turn_started.connect(_on_turn_started)
	battle_manager.turn_ended.connect(_on_turn_ended)
	battle_manager.card_used.connect(_on_card_used)
	battle_manager.damage_dealt.connect(_on_damage_dealt)
	battle_manager.character_died.connect(_on_character_died)

# 模拟玩家操作
func simulate_player_actions() -> void:
	# 等待一段时间让战斗开始
	await get_tree().create_timer(0.1).timeout
	
	# 模拟使用卡牌
	if battle_manager.player.hand.size() > 0:
		var card = battle_manager.player.hand[0]
		print("玩家使用卡牌: " + card.name)
		battle_manager.use_card(battle_manager.player, card, battle_manager.enemy)
	
	# 等待AI回合
	await get_tree().create_timer(2.0).timeout

# 信号回调函数
func _on_battle_started() -> void:
	print("战斗开始!")
	print_battle_status()

func _on_battle_ended(winner: BattleCharacter) -> void:
	if winner:
		print("战斗结束! 获胜者: " + winner.name)
	else:
		print("战斗结束! 平局")
	print_battle_status()

func _on_turn_started(character: BattleCharacter) -> void:
	print("回合开始: " + character.name)
	print_character_status(character)

func _on_turn_ended(character: BattleCharacter) -> void:
	print("回合结束: " + character.name)

func _on_card_used(card: Card, user: BattleCharacter, target: BattleCharacter) -> void:
	print(user.name + " 使用 " + card.name + " 攻击 " + target.name)

func _on_damage_dealt(attacker: BattleCharacter, target: BattleCharacter, damage: int) -> void:
	print(attacker.name + " 对 " + target.name + " 造成 " + str(damage) + " 点伤害")

func _on_character_died(character: BattleCharacter) -> void:
	print(character.name + " 死亡!")

# 打印战斗状态
func print_battle_status() -> void:
	var info = battle_manager.get_battle_info()
	print("=== 战斗状态 ===")
	print("状态: " + str(info.state))
	print("时间: " + str(info.timer) + "/" + str(info.duration))
	print("玩家: HP " + str(info.player.hp) + "/" + str(info.player.max_hp) + 
		  ", 能量 " + str(info.player.energy) + "/" + str(info.player.max_energy) +
		  ", 手牌 " + str(info.player.hand_size))
	print("敌人: HP " + str(info.enemy.hp) + "/" + str(info.enemy.max_hp) + 
		  ", 能量 " + str(info.enemy.energy) + "/" + str(info.enemy.max_energy) +
		  ", 手牌 " + str(info.enemy.hand_size))
	print("================")

# 打印角色状态
func print_character_status(character: BattleCharacter) -> void:
	print("=== " + character.name + " 状态 ===")
	print("生命值: " + str(character.current_hp) + "/" + str(character.max_hp))
	print("能量: " + str(character.current_energy) + "/" + str(character.max_energy))
	print("攻击力: " + str(character.attack))
	print("防御力: " + str(character.defense))
	print("护甲: " + str(character.armor))
	print("手牌数量: " + str(character.hand.size()))
	print("牌堆数量: " + str(character.draw_pile.size()))
	print("弃牌堆数量: " + str(character.discard_pile.size()))
	print("状态: " + character.get_status_description())
	print("==================")

# 测试游戏变量系统
func test_game_vars() -> void:
	print("=== 游戏变量测试 ===")
	
	# 测试基础配置
	print("标准对局时长: " + str(game_vars.get_float("standard_battle_duration")) + " 秒")
	print("能量转化率: " + str(game_vars.get_float("energy_to_damage_ratio")))
	print("标准最大生命值: " + str(game_vars.get_int("standard_max_hp")))
	print("能量恢复间隔: " + str(game_vars.get_float("energy_recovery_interval")) + " 秒")
	print("抽卡间隔: " + str(game_vars.get_float("draw_card_interval")) + " 秒")
	
	# 测试品质修正
	print("稀有品质修正: " + str(game_vars.get_float("rare_quality_modifier")))
	print("史诗品质修正: " + str(game_vars.get_float("epic_quality_modifier")))
	print("传说品质修正: " + str(game_vars.get_float("legendary_quality_modifier")))
	
	# 测试费用伤害
	print("1费标准伤害: " + str(game_vars.get_int("cost_1_damage")))
	print("2费标准伤害: " + str(game_vars.get_int("cost_2_damage")))
	print("3费标准伤害: " + str(game_vars.get_int("cost_3_damage")))
	
	print("==================")

# 测试卡牌系统
func test_card_system() -> void:
	print("=== 卡牌系统测试 ===")
	
	var card_system = preload("res://scripts/game/battle/CardSystem.gd").new()
	
	# 测试卡牌类型解析
	print("攻击牌类型: " + str(card_system.parse_card_type("attack")))
	print("技能牌类型: " + str(card_system.parse_card_type("skill")))
	print("能力牌类型: " + str(card_system.parse_card_type("ability")))
	
	# 测试品质解析
	print("普通品质: " + str(card_system.parse_card_quality("common")))
	print("稀有品质: " + str(card_system.parse_card_quality("rare")))
	print("史诗品质: " + str(card_system.parse_card_quality("epic")))
	
	# 测试目标类型解析
	print("自身目标: " + str(card_system.parse_target_type("self")))
	print("单体敌人: " + str(card_system.parse_target_type("single_enemy")))
	print("全体敌人: " + str(card_system.parse_target_type("all_enemies")))
	
	print("==================")

# 运行所有测试
func run_all_tests() -> void:
	print("开始运行战斗系统测试...")
	
	# 测试游戏变量系统
	test_game_vars()
	
	# 测试卡牌系统
	test_card_system()
	
	# 运行示例战斗
	run_example_battle()
	
	print("所有测试完成!") 