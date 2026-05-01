# 效果系统使用示例
extends Node

var effect_manager: EffectManager
var csv_parser

func _ready():
	# 初始化效果系统
	effect_manager = EffectManager.new()
	add_child(effect_manager)
	
	# 初始化CSV解析器
	csv_parser = preload("res://scripts/game/data/CSVConfigParser.gd").new()
	
	# 加载配置文件
	load_configs()
	
	# 运行示例
	run_examples()

func load_configs():
	# 加载效果配置
	var effects_data = csv_parser.load_csv_file("res://data/effects.csv")
	for row in effects_data:
		var config = csv_parser.parse_effect_config(row)
		effect_manager.effect_configs[config.id] = config
	
	print("加载了 " + str(effects_data.size()) + " 个效果配置")

func run_examples():
	print("=== 效果系统使用示例 ===")
	
	# 示例1: 添加流血效果
	example_bleed_effect()
	
	# 示例2: 添加中毒效果
	example_poison_effect()
	
	# 示例3: 添加潜行效果
	example_stealth_effect()
	
	# 示例4: 触发效果
	example_trigger_effects()

func example_bleed_effect():
	print("\n--- 示例1: 流血效果 ---")
	
	# 获取流血效果配置
	var bleed_config = effect_manager.get_effect_config("bleed")
	if bleed_config:
		print("流血效果: " + bleed_config.description)
		
		# 创建模拟上下文
		var context = create_mock_context()
		
		# 添加流血效果
		effect_manager.add_effect("player1", bleed_config, context)
		print("已添加流血效果到玩家1")
		
		# 检查效果是否添加成功
		var active_effects = effect_manager.get_active_effects("player1")
		print("玩家1当前效果数量: " + str(active_effects.size()))

func example_poison_effect():
	print("\n--- 示例2: 中毒效果 ---")
	
	# 获取中毒效果配置
	var poison_config = effect_manager.get_effect_config("poison")
	if poison_config:
		print("中毒效果: " + poison_config.description)
		
		# 创建模拟上下文
		var context = create_mock_context()
		
		# 添加中毒效果
		effect_manager.add_effect("player2", poison_config, context)
		print("已添加中毒效果到玩家2")
		
		# 再次添加中毒效果（测试叠加）
		effect_manager.add_effect("player2", poison_config, context)
		print("再次添加中毒效果（测试叠加）")
		
		# 检查效果
		var active_effects = effect_manager.get_active_effects("player2")
		print("玩家2当前效果数量: " + str(active_effects.size()))
		if active_effects.size() > 0:
			print("第一个效果的层数: " + str(active_effects[0].stacks))

func example_stealth_effect():
	print("\n--- 示例3: 潜行效果 ---")
	
	# 获取潜行效果配置
	var stealth_config = effect_manager.get_effect_config("stealth")
	if stealth_config:
		print("潜行效果: " + stealth_config.description)
		print("持续时间: " + str(stealth_config.duration) + " 秒")
		
		# 创建模拟上下文
		var context = create_mock_context()
		
		# 添加潜行效果
		effect_manager.add_effect("player3", stealth_config, context)
		print("已添加潜行效果到玩家3")
		
		# 模拟时间流逝
		print("模拟时间流逝...")
		for i in range(5):
			effect_manager.update_effects(1.0)  # 每秒更新一次
			var active_effects = effect_manager.get_active_effects("player3")
			print("第 " + str(i + 1) + " 秒后，玩家3效果数量: " + str(active_effects.size()))

func example_trigger_effects():
	print("\n--- 示例4: 触发效果 ---")
	
	# 创建模拟上下文
	var context = create_mock_context()
	
	# 触发卡牌使用效果
	print("触发卡牌使用效果...")
	effect_manager.trigger_effects("on_card_use", context)
	
	# 触发攻击卡效果
	print("触发攻击卡效果...")
	effect_manager.trigger_effects("on_attack_card", context)

func create_mock_context() -> EffectContext:
	# 创建模拟的角色和战斗管理器
	var mock_source = MockCharacter.new("source")
	var mock_target = MockCharacter.new("target")
	var mock_combat = MockCombatManager.new()
	
	return EffectContext.new(mock_source, mock_target, null, mock_combat)

# 模拟角色类
class MockCharacter:
	var id: String
	
	func _init(character_id: String):
		id = character_id
	
	func take_damage(amount: int, damage_type: String):
		print("角色 " + id + " 受到 " + str(amount) + " 点 " + damage_type + " 伤害")
	
	func heal(amount: int):
		print("角色 " + id + " 恢复 " + str(amount) + " 点生命")
	
	func get_defense() -> int:
		return 2
	
	func modify_attribute(attribute: String, value: int, duration: float):
		print("角色 " + id + " 的 " + attribute + " 属性修改 " + str(value) + "，持续 " + str(duration) + " 秒")
	
	func draw_cards(count: int):
		print("角色 " + id + " 抽取 " + str(count) + " 张卡牌")
	
	func discard_cards(count: int):
		print("角色 " + id + " 丢弃 " + str(count) + " 张卡牌")
	
	func add_keyword(keyword: String):
		print("角色 " + id + " 获得词缀: " + keyword)
	
	func remove_keyword(keyword: String):
		print("角色 " + id + " 移除词缀: " + keyword)

# 模拟战斗管理器类
class MockCombatManager:
	func add_buff(target_id: String, buff_id: String, duration: float):
		print("为角色 " + target_id + " 添加Buff: " + buff_id + "，持续 " + str(duration) + " 秒")
	
	func remove_buff(target_id: String, buff_id: String):
		print("为角色 " + target_id + " 移除Buff: " + buff_id)
	
	func get_character(character_id: String) -> MockCharacter:
		return MockCharacter.new(character_id) 