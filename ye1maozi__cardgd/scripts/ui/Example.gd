# UI框架和资源管理系统使用示例
class_name UIExample
extends Control

# 预加载管理器
const UIManager = preload("res://scripts/framework/UIManager.gd")
const ResourceManager = preload("res://scripts/framework/ResourceManager.gd")
const AudioManager = preload("res://scripts/framework/AudioManager.gd")

# 管理器实例
var ui_manager: UIManager
var resource_manager: ResourceManager
var audio_manager: AudioManager

func _ready():
	# 初始化管理器
	initialize_managers()
	
	# 设置示例UI
	setup_example_ui()
	
	# 连接按钮信号
	connect_button_signals()
	
	# 演示资源加载
	demonstrate_resource_loading()
	
	# 演示音频管理
	demonstrate_audio_management()

# 初始化管理器
func initialize_managers():
	# 获取管理器实例
	ui_manager = UIManager.get_instance()
	resource_manager = ResourceManager.get_instance()
	audio_manager = AudioManager.get_instance()
	
	# 初始化音频管理器
	audio_manager.initialize()
	
	# 设置资源路径
	resource_manager.set_resource_path("textures", "res://resource/textures/")
	resource_manager.set_resource_path("audio", "res://resource/audio/")
	
	# 预加载常用资源
	resource_manager.preload_common_resources()

# 设置示例UI
func setup_example_ui():
	# 注册UI（这里假设有相应的场景文件）
	# ui_manager.register_ui("main_menu", main_menu_scene, UIManager.UILayer.MAIN)
	# ui_manager.register_ui("battle_ui", battle_scene, UIManager.UILayer.MAIN)
	# ui_manager.register_ui("settings", settings_scene, UIManager.UILayer.MODAL)
	
	# 连接UI事件
	ui_manager.ui_activated.connect(_on_ui_activated)
	ui_manager.ui_deactivated.connect(_on_ui_deactivated)
	
	print("UI管理器初始化完成")

# 连接按钮信号
func connect_button_signals():
	var test_card_button = get_node_or_null("ButtonContainer/TestCardButton")
	var test_battle_button = get_node_or_null("ButtonContainer/TestBattleButton")
	var test_resource_button = get_node_or_null("ButtonContainer/TestResourceButton")
	var test_audio_button = get_node_or_null("ButtonContainer/TestAudioButton")
	var test_modular_battle_button = get_node_or_null("ButtonContainer/TestModularBattleButton")
	var test_individual_components_button = get_node_or_null("ButtonContainer/TestIndividualComponentsButton")
	var test_battle_info_button = get_node_or_null("ButtonContainer/TestBattleInfoButton")
	
	if test_card_button:
		test_card_button.pressed.connect(_on_test_card_button_pressed)
	if test_battle_button:
		test_battle_button.pressed.connect(_on_test_battle_button_pressed)
	if test_resource_button:
		test_resource_button.pressed.connect(_on_test_resource_button_pressed)
	if test_audio_button:
		test_audio_button.pressed.connect(_on_test_audio_button_pressed)
	if test_modular_battle_button:
		test_modular_battle_button.pressed.connect(_on_test_modular_battle_button_pressed)
	if test_individual_components_button:
		test_individual_components_button.pressed.connect(_on_test_individual_components_button_pressed)
	if test_battle_info_button:
		test_battle_info_button.pressed.connect(_on_test_battle_info_button_pressed)

# 演示资源加载
func demonstrate_resource_loading():
	print("=== 资源加载演示 ===")
	
	# 同步加载纹理
	var texture = resource_manager.load_texture("card_background.png")
	if texture:
		print("纹理加载成功: card_background.png")
	else:
		print("纹理加载失败: card_background.png")
	
	# 异步加载音频
	resource_manager.load_resource_async("battle_music.ogg", _on_audio_loaded)
	
	# 加载CSV数据
	var card_data = resource_manager.load_csv_data("res://data/cards.csv")
	print("加载了 %d 张卡牌数据" % card_data.size())
	
	# 显示缓存信息
	var memory_usage = resource_manager.get_memory_usage()
	print("缓存使用情况:")
	print("  总缓存: %d" % memory_usage.total_cache_size)
	print("  纹理缓存: %d" % memory_usage.texture_cache_size)
	print("  音频缓存: %d" % memory_usage.audio_cache_size)

# 演示音频管理
func demonstrate_audio_management():
	print("=== 音频管理演示 ===")
	
	# 播放背景音乐
	audio_manager.play_music("battle_music.ogg", true)
	print("播放背景音乐")
	
	# 播放音效
	audio_manager.play_sfx("card_play.wav")
	print("播放卡牌音效")
	
	# 设置音量
	audio_manager.set_master_volume(0.8)
	audio_manager.set_music_volume(0.6)
	audio_manager.set_sfx_volume(1.0)
	print("设置音量: 主音量=0.8, 音乐=0.6, 音效=1.0")
	
	# 显示音频配置
	var audio_config = audio_manager.get_audio_config()
	print("音频配置:")
	print("  主音量: %.1f" % audio_config.master_volume)
	print("  音乐音量: %.1f" % audio_config.music_volume)
	print("  音效音量: %.1f" % audio_config.sfx_volume)
	print("  音乐启用: %s" % audio_config.music_enabled)

# 演示UI管理
func demonstrate_ui_management():
	print("=== UI管理演示 ===")
	
	# 显示UI（假设已注册）
	# ui_manager.show_ui("main_menu", true, {"title": "卡牌游戏"})
	# print("显示主菜单")
	
	# 显示战斗UI
	# ui_manager.show_ui("battle_ui", true, {
	#     "player_health": 100,
	#     "enemy_health": 80,
	#     "current_turn": 1
	# })
	# print("显示战斗界面")

# 演示卡牌UI
func demonstrate_card_ui():
	print("=== 卡牌UI演示 ===")
	
	# 创建卡牌UI
	var card_ui = preload("res://scripts/ui/CardUI.gd").new()
	
	# 设置卡牌数据
	card_ui.set_card_data({
		"name": "火球术",
		"cost": 3,
		"description": "造成3点伤害",
		"image_path": "res://resource/textures/fireball.png"
	})
	
	# 连接信号
	card_ui.card_clicked.connect(_on_card_clicked)
	card_ui.card_hovered.connect(_on_card_hovered)
	
	# 添加到场景
	add_child(card_ui)
	
	print("创建卡牌UI: 火球术")

# 演示战斗UI
func demonstrate_battle_ui():
	print("=== 战斗UI演示 ===")
	
	# 加载战斗UI场景
	var battle_scene = preload("res://scenes/Battle.tscn")
	var battle_ui = battle_scene.instantiate()
	
	# 设置战斗数据 - 适配新的数据结构
	var battle_data = {
		"player": {
			"name": "玩家",
			"current_hp": 100,
			"max_hp": 100,
			"current_energy": 5,
			"max_energy": 10,
			"deck": {
				"draw_pile_size": 20,
				"hand_size": 5,
				"discard_pile_size": 3
			},
			"hand": [
				{"id": 1, "name": "火球术", "cost": 3, "description": "造成3点伤害"},
				{"id": 2, "name": "治疗术", "cost": 2, "description": "恢复2点生命值"},
				{"id": 3, "name": "护盾术", "cost": 1, "description": "获得2点护盾"}
			],
			"status": "无",
			"timers": {
				"draw_timer": 3.2,
				"energy_timer": 1.8
			}
		},
		"enemy": {
			"name": "敌方角色",
			"current_hp": 80,
			"max_hp": 100,
			"current_energy": 3,
			"max_energy": 5,
			"deck": {
				"draw_pile_size": 15,
				"hand_size": 4,
				"discard_pile_size": 8
			},
			"status": "无"
		},
		"battle_log": [
			"战斗开始！",
			"玩家回合开始",
			"抽到一张卡牌"
		],
		"game_time": 0.0
	}
	
	battle_ui.set_battle_data(battle_data)
	
	# 连接信号
	battle_ui.end_turn_requested.connect(_on_end_turn_requested)
	battle_ui.card_played.connect(_on_card_played)
	battle_ui.settings_requested.connect(_on_settings_requested)
	battle_ui.exit_requested.connect(_on_exit_requested)
	
	# 添加到场景
	add_child(battle_ui)
	
	print("创建战斗UI - 使用新的重构结构")
	print("游戏信息面板: 设置按钮、游戏时间、退出按钮")
	print("敌方信息面板: 生命值、能量、牌堆信息")
	print("战斗信息面板: 战斗日志")
	print("手牌面板: 玩家手牌")
	print("玩家信息面板: 生命值、能量、牌堆信息、计时器")

# 回调函数
func _on_audio_loaded(audio_stream):
	if audio_stream:
		print("音频加载成功: battle_music.ogg")
	else:
		print("音频加载失败: battle_music.ogg")

func _on_ui_activated(ui_name: String):
	print("UI激活: %s" % ui_name)

func _on_ui_deactivated(ui_name: String):
	print("UI停用: %s" % ui_name)

func _on_card_clicked(card_data: Dictionary):
	print("卡牌被点击: %s" % card_data.name)
	audio_manager.play_sfx("card_click.wav")

func _on_card_hovered(card_data: Dictionary):
	print("鼠标悬停卡牌: %s" % card_data.name)

func _on_end_turn_requested():
	print("请求结束回合")
	audio_manager.play_sfx("turn_end.wav")

func _on_card_played(card_data: Dictionary, target_position: Vector2):
	print("播放卡牌: %s 到位置 %s" % [card_data.name, target_position])
	audio_manager.play_sfx("card_play.wav")

func _on_settings_requested():
	print("设置按钮被点击")
	log_message("打开设置界面")

func _on_exit_requested():
	print("退出按钮被点击")
	log_message("退出战斗")

# 测试战斗信息面板的回调函数
func _on_test_end_turn_requested():
	print("测试: 结束回合按钮被点击")
	log_message("测试: 结束回合")

func _on_test_concede_requested():
	print("测试: 投降按钮被点击")
	log_message("测试: 投降")

# 清理资源
func _exit_tree():
	print("清理资源...")
	
	# 清理缓存
	resource_manager.clear_cache()
	
	# 停止音频
	audio_manager.stop_music()
	audio_manager.stop_sfx()
	
	# 清理UI
	ui_manager.cleanup()
	
	print("资源清理完成")

# 按钮事件处理
func _on_test_card_button_pressed():
	print("=== 测试卡牌UI ===")
	demonstrate_card_ui()
	log_message("测试卡牌UI")

func _on_test_battle_button_pressed():
	print("=== 测试战斗UI ===")
	demonstrate_battle_ui()
	log_message("测试战斗UI")

func _on_test_resource_button_pressed():
	print("=== 测试资源管理 ===")
	demonstrate_resource_loading()
	log_message("测试资源管理")

func _on_test_audio_button_pressed():
	print("=== 测试音频管理 ===")
	demonstrate_audio_management()
	log_message("测试音频管理")

func _on_test_modular_battle_button_pressed():
	print("=== 测试模块化战斗UI ===")
	demonstrate_battle_ui()
	log_message("测试模块化战斗UI")

func _on_test_individual_components_button_pressed():
	print("=== 测试单个UI组件 ===")
	test_individual_ui_components()
	log_message("测试单个UI组件")

func _on_test_battle_info_button_pressed():
	print("=== 测试战斗信息面板 ===")
	test_battle_info_panel()
	log_message("测试战斗信息面板")

# 测试单个UI组件
func test_individual_ui_components():
	print("=== 测试单个UI组件 ===")
	
	# 测试游戏信息面板
	var game_info_panel_scene = preload("res://scenes/GameInfoPanel.tscn")
	var game_info_panel = game_info_panel_scene.instantiate()
	game_info_panel.set_ui_data({
		"game_time": 125.5,
		"timer_running": true
	})
	add_child(game_info_panel)
	game_info_panel.position = Vector2(50, 50)
	
	# 测试敌方信息面板
	var enemy_panel_scene = preload("res://scenes/CharacterInfoPanel.tscn")
	var enemy_panel = enemy_panel_scene.instantiate()
	enemy_panel.set_character_data({
		"name": "测试敌人",
		"current_hp": 75,
		"max_hp": 100,
		"current_energy": 2,
		"max_energy": 5,
		"attack": 8,
		"defense": 3,
		"armor": 0,
		"deck": {
			"draw_pile_size": 12,
			"hand_size": 3,
			"discard_pile_size": 5,
			"consumed_pile_size": 1
		},
		"status_effects": [
			{"name": "中毒", "description": "每回合受到1点伤害"}
		],
		"timers": {
			"draw_timer": 3.2,
			"energy_timer": 1.5
		},
		"fatigue_stacks": 0
	}, false)  # false表示敌方
	add_child(enemy_panel)
	enemy_panel.position = Vector2(50, 120)
	
	# 测试玩家信息面板
	var player_panel_scene = preload("res://scenes/CharacterInfoPanel.tscn")
	var player_panel = player_panel_scene.instantiate()
	player_panel.set_character_data({
		"name": "测试玩家",
		"current_hp": 90,
		"max_hp": 100,
		"current_energy": 4,
		"max_energy": 10,
		"attack": 12,
		"defense": 5,
		"armor": 2,
		"deck": {
			"draw_pile_size": 18,
			"hand_size": 6,
			"discard_pile_size": 2,
			"consumed_pile_size": 0
		},
		"status_effects": [
			{"name": "护盾", "description": "减少受到的伤害"}
		],
		"timers": {
			"draw_timer": 2.5,
			"energy_timer": 0.8
		},
		"fatigue_stacks": 0
	}, true)  # true表示玩家
	add_child(player_panel)
	player_panel.position = Vector2(50, 260)
	
	# 测试手牌面板
	var hand_panel_scene = preload("res://scenes/HandPanel.tscn")
	var hand_panel = hand_panel_scene.instantiate()
	hand_panel.set_hand_data([
		{"id": 1, "name": "火球术", "cost": 3, "description": "造成3点伤害"},
		{"id": 2, "name": "治疗术", "cost": 2, "description": "恢复2点生命值"},
		{"id": 3, "name": "护盾术", "cost": 1, "description": "获得2点护盾"}
	])
	add_child(hand_panel)
	hand_panel.position = Vector2(50, 400)
	
	# 测试战斗信息面板
	var battle_info_scene = preload("res://scenes/Battleinfo.tscn")
	var battle_info = battle_info_scene.instantiate()
	battle_info.add_battle_log("测试消息1", "green")
	battle_info.add_battle_log("测试消息2", "red")
	battle_info.add_battle_log("测试消息3", "blue")
	
	# 连接按钮信号
	if battle_info.has_signal("end_turn_requested"):
		battle_info.end_turn_requested.connect(_on_test_end_turn_requested)
	if battle_info.has_signal("concede_requested"):
		battle_info.concede_requested.connect(_on_test_concede_requested)
	
	add_child(battle_info)
	battle_info.position = Vector2(400, 50)
	
	print("所有UI组件测试完成")
	log_message("测试单个UI组件")

# 测试战斗信息面板
func test_battle_info_panel():
	print("=== 测试战斗信息面板 ===")
	
	# 创建战斗信息面板
	var battle_info_scene = preload("res://scenes/Battleinfo.tscn")
	var battle_info = battle_info_scene.instantiate()
	
	# 设置初始内容
	battle_info.add_battle_log("战斗开始！", "green")
	battle_info.add_battle_log("玩家回合开始", "blue")
	battle_info.add_battle_log("抽到一张卡牌", "yellow")
	battle_info.add_battle_log("使用火球术", "red")
	battle_info.add_battle_log("对敌人造成6点伤害", "red")
	battle_info.add_battle_log("敌人生命值: 74/80", "yellow")
	
	# 连接按钮信号
	if battle_info.has_signal("end_turn_requested"):
		battle_info.end_turn_requested.connect(_on_test_end_turn_requested)
	if battle_info.has_signal("concede_requested"):
		battle_info.concede_requested.connect(_on_test_concede_requested)
	
	# 添加到场景
	add_child(battle_info)
	battle_info.position = Vector2(400, 50)
	
	# 设置面板大小
	battle_info.size = Vector2(300, 400)
	
	print("战斗信息面板测试完成")
	print("功能包括:")
	print("  - 战斗日志显示")
	print("  - 富文本支持")
	print("  - 颜色标记")
	print("  - 结束回合按钮")
	print("  - 投降按钮")
	
	log_message("战斗信息面板测试完成")

# 日志输出
func log_message(message: String):
	var log_label = get_node_or_null("LogContainer/LogLabel")
	if log_label:
		log_label.append_text("[color=green]%s[/color]\n" % message)

# 测试函数
func run_tests():
	print("=== 运行测试 ===")
	
	# 测试单例模式
	var ui_manager1 = UIManager.get_instance()
	var ui_manager2 = UIManager.get_instance()
	print("UI管理器单例测试: %s" % (ui_manager1 == ui_manager2))
	
	var resource_manager1 = ResourceManager.get_instance()
	var resource_manager2 = ResourceManager.get_instance()
	print("资源管理器单例测试: %s" % (resource_manager1 == resource_manager2))
	
	var audio_manager1 = AudioManager.get_instance()
	var audio_manager2 = AudioManager.get_instance()
	print("音频管理器单例测试: %s" % (audio_manager1 == audio_manager2))
	
	print("所有测试完成!") 
