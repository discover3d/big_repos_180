# 单例模式测试脚本
extends Node

func _ready():
	test_singleton_pattern()
	test_configuration_access()
	print("所有测试完成!")

# 测试单例模式
func test_singleton_pattern() -> void:
	print("=== 测试单例模式 ===")
	
	# 测试ConfigManager的单例功能
	var is_singleton = ConfigManager.test_singleton()
	print("单例模式测试: " + ("通过" if is_singleton else "失败"))
	
	# 测试多个地方获取的实例是否相同
	var game_vars1 = ConfigManager.get_game_vars()
	var game_vars2 = ConfigManager.get_game_vars()
	var instances_equal = game_vars1 == game_vars2
	print("实例一致性测试: " + ("通过" if instances_equal else "失败"))
	
	# 测试游戏变量加载
	var test_value = game_vars1.get_int("standard_max_hp", -1)
	print("游戏变量加载测试: " + ("通过" if test_value != -1 else "失败") + " (值: " + str(test_value) + ")")

# 测试配置访问
func test_configuration_access() -> void:
	print("=== 测试配置访问 ===")
	
	# 测试从不同地方获取的配置是否一致
	var battle_manager = preload("res://scripts/game/battle/BattleManager.gd").new()
	var battle_character = preload("res://scripts/game/battle/BattleCharacter.gd").new("test", "Test", 100, 10, 5)
	var card_system = preload("res://scripts/game/battle/CardSystem.gd").new()
	
	# 获取各个组件的game_vars实例
	var bm_vars = battle_manager.game_vars
	var bc_vars = battle_character.game_vars
	var cs_vars = card_system.game_vars
	
	# 测试是否都是同一个实例
	var all_same = (bm_vars == bc_vars) and (bc_vars == cs_vars)
	print("配置实例一致性: " + ("通过" if all_same else "失败"))
	
	# 测试从不同实例获取的值是否相同
	var bm_value = bm_vars.get_int("standard_max_hp", -1)
	var bc_value = bc_vars.get_int("standard_max_hp", -1)
	var cs_value = cs_vars.get_int("standard_max_hp", -1)
	
	var values_consistent = (bm_value == bc_value) and (bc_value == cs_value)
	print("配置值一致性: " + ("通过" if values_consistent else "失败") + " (值: " + str(bm_value) + ")")
	
	# 清理
	battle_manager.queue_free()
	battle_character.queue_free() 