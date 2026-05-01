# BattleUI节点引用测试脚本
extends Control

func _ready():
	print("=== BattleUI节点引用测试 ===")
	
	# 加载Battle场景
	var battle_scene = preload("res://scenes/Battle.tscn")
	var battle_ui = battle_scene.instantiate()
	
	# 添加到场景
	add_child(battle_ui)
	
	# 等待一帧让节点完全初始化
	await get_tree().process_frame
	
	# 测试节点引用
	test_node_references(battle_ui)
	
	print("=== 测试完成 ===")

func test_node_references(battle_ui: Control):
	print("测试BattleUI节点引用...")
	
	# 测试GameTimeLabel
	var game_time_label = battle_ui.get_node_or_null("GameInfoPanel/GameInfoContainer/GameTimeLabel")
	if game_time_label:
		print("✅ GameTimeLabel 节点存在")
		print("  - 路径: %s" % game_time_label.get_path())
		print("  - 类型: %s" % game_time_label.get_class())
		print("  - 文本: %s" % game_time_label.text)
	else:
		print("❌ GameTimeLabel 节点不存在")
	
	# 测试SettingsButton
	var settings_button = battle_ui.get_node_or_null("GameInfoPanel/GameInfoContainer/SettingsButton")
	if settings_button:
		print("✅ SettingsButton 节点存在")
		print("  - 路径: %s" % settings_button.get_path())
		print("  - 类型: %s" % settings_button.get_class())
		print("  - 文本: %s" % settings_button.text)
	else:
		print("❌ SettingsButton 节点不存在")
	
	# 测试ExitButton
	var exit_button = battle_ui.get_node_or_null("GameInfoPanel/GameInfoContainer/ExitButton")
	if exit_button:
		print("✅ ExitButton 节点存在")
		print("  - 路径: %s" % exit_button.get_path())
		print("  - 类型: %s" % exit_button.get_class())
		print("  - 文本: %s" % exit_button.text)
	else:
		print("❌ ExitButton 节点不存在")
	
	# 测试GameInfoPanel
	var game_info_panel = battle_ui.get_node_or_null("GameInfoPanel")
	if game_info_panel:
		print("✅ GameInfoPanel 节点存在")
		print("  - 路径: %s" % game_info_panel.get_path())
		print("  - 类型: %s" % game_info_panel.get_class())
	else:
		print("❌ GameInfoPanel 节点不存在")
	
	# 测试GameInfoContainer
	var game_info_container = battle_ui.get_node_or_null("GameInfoPanel/GameInfoContainer")
	if game_info_container:
		print("✅ GameInfoContainer 节点存在")
		print("  - 路径: %s" % game_info_container.get_path())
		print("  - 类型: %s" % game_info_container.get_class())
		print("  - 子节点数量: %d" % game_info_container.get_child_count())
	else:
		print("❌ GameInfoContainer 节点不存在") 