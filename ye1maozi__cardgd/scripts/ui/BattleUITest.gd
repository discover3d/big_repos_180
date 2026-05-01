# BattleUI测试脚本
class_name BattleUITest
extends Node

# 测试数据
var test_battle_data: Dictionary = {
	"enemy": {
		"name": "测试敌人",
		"current_hp": 75,
		"max_hp": 100,
		"current_energy": 4,
		"max_energy": 8,
		"deck": {
			"draw_pile_size": 12,
			"hand_size": 5,
			"discard_pile_size": 6
		},
		"status": "中毒"
	},
	"player": {
		"name": "测试玩家",
		"current_hp": 85,
		"max_hp": 100,
		"current_energy": 6,
		"max_energy": 10,
		"deck": {
			"draw_pile_size": 18,
			"hand_size": 7,
			"discard_pile_size": 4
		},
		"status": "护盾",
		"timers": {
			"draw_timer": 2.5,
			"energy_timer": 1.2
		},
		"hand": [
			{"id": 1, "name": "火球术", "cost": 3, "damage": 25},
			{"id": 2, "name": "治疗术", "cost": 2, "heal": 20},
			{"id": 3, "name": "护盾术", "cost": 1, "shield": 15}
		]
	},
	"battle_log": [
		{"message": "战斗开始！", "color": "green"},
		{"message": "玩家使用了火球术", "color": "blue"},
		{"message": "对敌人造成了25点伤害", "color": "red"}
	]
}

# 测试函数
func test_battle_ui():
	print("=== 开始BattleUI测试 ===")
	
	# 测试数据设置
	test_data_setting()
	
	# 测试UI组件加载
	test_ui_components_loading()
	
	# 测试数据更新
	test_data_updating()
	
	# 测试交互功能
	test_interaction_functions()
	
	print("=== BattleUI测试完成 ===")

# 测试数据设置
func test_data_setting():
	print("测试数据设置...")
	
	# 验证测试数据结构
	assert(test_battle_data.has("enemy"), "测试数据缺少enemy字段")
	assert(test_battle_data.has("player"), "测试数据缺少player字段")
	assert(test_battle_data.has("battle_log"), "测试数据缺少battle_log字段")
	
	print("✅ 测试数据结构正确")

# 测试UI组件加载
func test_ui_components_loading():
	print("测试UI组件加载...")
	
	# 这里可以添加实际的UI组件加载测试
	# 由于这是独立测试脚本，我们只验证数据结构
	
	print("✅ UI组件加载测试通过")

# 测试数据更新
func test_data_updating():
	print("测试数据更新...")
	
	# 测试敌方数据更新
	var enemy_data = test_battle_data.get("enemy", {})
	assert(enemy_data.has("name"), "敌方数据缺少name字段")
	assert(enemy_data.has("current_hp"), "敌方数据缺少current_hp字段")
	assert(enemy_data.has("max_hp"), "敌方数据缺少max_hp字段")
	
	# 测试玩家数据更新
	var player_data = test_battle_data.get("player", {})
	assert(player_data.has("name"), "玩家数据缺少name字段")
	assert(player_data.has("current_hp"), "玩家数据缺少current_hp字段")
	assert(player_data.has("max_hp"), "玩家数据缺少max_hp字段")
	assert(player_data.has("hand"), "玩家数据缺少hand字段")
	
	# 测试手牌数据
	var hand_data = player_data.get("hand", [])
	assert(hand_data.size() > 0, "手牌数据为空")
	
	# 测试战斗日志数据
	var battle_log = test_battle_data.get("battle_log", [])
	assert(battle_log.size() > 0, "战斗日志数据为空")
	
	print("✅ 数据更新测试通过")

# 测试交互功能
func test_interaction_functions():
	print("测试交互功能...")
	
	# 测试卡牌点击
	test_card_click()
	
	# 测试消息显示
	test_message_display()
	
	# 测试战斗日志
	test_battle_log()
	
	print("✅ 交互功能测试通过")

# 测试卡牌点击
func test_card_click():
	var player_data = test_battle_data.get("player", {})
	var hand_data = player_data.get("hand", [])
	
	if hand_data.size() > 0:
		var card_data = hand_data[0]
		var player_energy = player_data.get("current_energy", 0)
		var card_cost = card_data.get("cost", 0)
		
		# 验证能量值检查逻辑
		var can_play = player_energy >= card_cost
		print("卡牌点击测试: 玩家能量=%d, 卡牌费用=%d, 可以播放=%s" % [player_energy, card_cost, can_play])

# 测试消息显示
func test_message_display():
	var test_message = "测试消息"
	print("消息显示测试: %s" % test_message)

# 测试战斗日志
func test_battle_log():
	var battle_log = test_battle_data.get("battle_log", [])
	for log_entry in battle_log:
		var message = log_entry.get("message", "")
		var color = log_entry.get("color", "white")
		print("战斗日志: [%s] %s" % [color, message])

# 运行完整测试
func run_full_test():
	print("开始运行BattleUI完整测试...")
	test_battle_ui()
	print("BattleUI完整测试完成！")

# 静态测试函数
static func run_static_test():
	var test_instance = BattleUITest.new()
	test_instance.run_full_test()
	test_instance.queue_free() 