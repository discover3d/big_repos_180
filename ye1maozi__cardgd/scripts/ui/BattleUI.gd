# 战斗UI界面 - 主控制器
class_name BattleUI
extends Control

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# 预加载场景
const GameInfoPanelScene = preload("res://scenes/GameInfoPanel.tscn")
const EnemyInfoPanelScene = preload("res://scenes/CharacterInfoPanel.tscn")
const PlayerInfoPanelScene = preload("res://scenes/CharacterInfoPanel.tscn")
const BattleInfoPanelScene = preload("res://scenes/Battleinfo.tscn")
const HandPanelScene = preload("res://scenes/HandPanel.tscn")

# UI节点引用 - 基于新的场景结构
@onready var game_info_panel_container: Panel = $GameInfoPanelContainer
@onready var enemy_info_panel_container: Panel = $EnemyInfoPanelContainer
@onready var battle_info_panel_container: Panel = $BattleInfoPanelContainer
@onready var hand_panel_container: Panel = $HandPanelContainer
@onready var player_info_panel_container: Panel = $PlayerInfoPanelContainer

# 动态加载的UI组件
var game_info_panel: Control
var enemy_info_panel: Control
var battle_info_panel: Control
var hand_panel: Control
var player_info_panel: Control

# 战斗数据
var battle_data: Dictionary = {}
var game_time: float = 0.0
var is_timer_running: bool = false

# 信号
signal end_turn_requested()
signal card_played(card_data: Dictionary, target_position: Vector2)
signal settings_requested()
signal exit_requested()

func _ready():
	setup_battle_ui()
	connect_signals()
	load_dynamic_ui()
	start_game_timer()

func _process(delta):
	update_game_time(delta)

# 设置战斗UI
func setup_battle_ui():
	# 初始化UI状态
	update_battle_display()
	print("战斗UI初始化完成")

# 连接信号
func connect_signals():
	# 信号连接将在动态加载组件后处理
	pass

# 加载动态UI组件
func load_dynamic_ui():
	# 加载游戏信息面板
	load_game_info_panel()
	
	# 加载敌方信息面板
	load_enemy_info_panel()
	
	# 加载战斗信息面板
	load_battle_info_panel()
	
	# 加载手牌面板
	load_hand_panel()
	
	# 加载玩家信息面板
	load_player_info_panel()

# 加载游戏信息面板
func load_game_info_panel():
	if GameInfoPanelScene:
		game_info_panel = GameInfoPanelScene.instantiate()
		if game_info_panel:
			game_info_panel_container.add_child(game_info_panel)
			# 连接信号
			if game_info_panel.has_signal("settings_requested"):
				game_info_panel.settings_requested.connect(_on_settings_requested)
			if game_info_panel.has_signal("exit_requested"):
				game_info_panel.exit_requested.connect(_on_exit_requested)
			print("✅ GameInfoPanel 加载成功")
		else:
			print("❌ GameInfoPanel 实例化失败")
	else:
		print("❌ GameInfoPanelScene 加载失败")

# 加载敌方信息面板
func load_enemy_info_panel():
	if EnemyInfoPanelScene:
		enemy_info_panel = EnemyInfoPanelScene.instantiate()
		if enemy_info_panel:
			enemy_info_panel_container.add_child(enemy_info_panel)
			enemy_info_panel.visible = true  # 确保初始状态为显示
			print("✅ EnemyInfoPanel 加载成功，visible=%s" % enemy_info_panel.visible)
		else:
			print("❌ EnemyInfoPanel 实例化失败")
	else:
		print("❌ EnemyInfoPanelScene 加载失败")

# 加载战斗信息面板
func load_battle_info_panel():
	if BattleInfoPanelScene:
		battle_info_panel = BattleInfoPanelScene.instantiate()
		if battle_info_panel:
			battle_info_panel_container.add_child(battle_info_panel)
			print("✅ BattleInfoPanel 加载成功")
		else:
			print("❌ BattleInfoPanel 实例化失败")
	else:
		print("❌ BattleInfoPanelScene 加载失败")

# 加载手牌面板
func load_hand_panel():
	if HandPanelScene:
		hand_panel = HandPanelScene.instantiate()
		if hand_panel:
			hand_panel_container.add_child(hand_panel)
			# 连接手牌点击信号
			if hand_panel.has_signal("card_clicked"):
				hand_panel.card_clicked.connect(_on_card_clicked)
			print("✅ HandPanel 加载成功")
		else:
			print("❌ HandPanel 实例化失败")
	else:
		print("❌ HandPanelScene 加载失败")

# 加载玩家信息面板
func load_player_info_panel():
	if PlayerInfoPanelScene:
		player_info_panel = PlayerInfoPanelScene.instantiate()
		if player_info_panel:
			player_info_panel_container.add_child(player_info_panel)
			print("✅ PlayerInfoPanel 加载成功")
		else:
			print("❌ PlayerInfoPanel 实例化失败")
	else:
		print("❌ PlayerInfoPanelScene 加载失败")

# 设置按钮点击事件
func _on_settings_requested():
	print("设置按钮被点击")
	settings_requested.emit()

# 退出按钮点击事件
func _on_exit_requested():
	print("退出按钮被点击")
	exit_requested.emit()

# 开始游戏计时
func start_game_timer():
	is_timer_running = true
	print("游戏计时开始")

# 停止游戏计时
func stop_game_timer():
	is_timer_running = false
	print("游戏计时停止")

# 更新游戏时间
func update_game_time(delta: float):
	if is_timer_running:
		game_time += delta
		update_game_time_display()

# 更新游戏时间显示
func update_game_time_display():
	if game_info_panel and game_info_panel.has_method("set_game_time"):
		game_info_panel.set_game_time(game_time)

# 设置战斗数据
func set_battle_data(data: Dictionary):
	battle_data = data
	update_battle_display()

# 更新战斗显示
func update_battle_display():
	if battle_data.is_empty():
		return
	
	# 更新敌方信息
	update_enemy_info()
	
	# 更新玩家信息
	update_player_info()
	
	# 更新手牌显示
	update_hand_display()
	
	# 更新战斗日志
	update_battle_log()

# 更新敌方信息
func update_enemy_info():
	var enemy_data = battle_data.get("enemy", {})
	
	if enemy_info_panel and enemy_info_panel.has_method("set_character_data"):
		enemy_info_panel.set_character_data(enemy_data, false)  # false表示敌方

# 更新玩家信息
func update_player_info():
	var player_data = battle_data.get("player", {})
	
	if player_info_panel and player_info_panel.has_method("set_character_data"):
		player_info_panel.set_character_data(player_data, true)  # true表示玩家

# 更新手牌显示
func update_hand_display():
	var player_data = battle_data.get("player", {})
	var player_hand = player_data.get("hand", [])
	
	if hand_panel and hand_panel.has_method("set_hand_data"):
		hand_panel.set_hand_data(player_hand)

# 更新战斗日志
func update_battle_log():
	var battle_log_messages = battle_data.get("battle_log", [])
	
	if battle_info_panel and battle_info_panel.has_method("set_battle_log"):
		battle_info_panel.set_battle_log(battle_log_messages)

# 添加战斗日志
func add_battle_log(message: String, color: String = "white"):
	if battle_info_panel and battle_info_panel.has_method("add_battle_log"):
		battle_info_panel.add_battle_log(message, color)

# 显示消息
func show_message(message: String, duration: float = 2.0):
	add_battle_log(message, "yellow")

# 卡牌点击事件
func _on_card_clicked(card_data: Dictionary):
	# 检查是否有足够的能量值
	var player_data = battle_data.get("player", {})
	var player_energy = player_data.get("current_energy", 0)
	var card_cost = card_data.get("cost", 0)
	
	if player_energy >= card_cost:
		# 显示目标选择UI或直接播放卡牌
		card_played.emit(card_data, Vector2.ZERO)
	else:
		# 显示能量值不足提示
		show_message("能量值不足！")

# 设置UI数据（重写父类方法）
func set_ui_data(data: Dictionary):
	set_battle_data(data)

# 获取焦点时
func on_gain_focus():
	# 战斗UI获得焦点时的处理
	pass

# 失去焦点时
func on_lose_focus():
	# 战斗UI失去焦点时的处理
	pass

# 显示胜利/失败界面
func show_battle_result(is_victory: bool):
	var result_text = "胜利！" if is_victory else "失败！"
	var result_color = "green" if is_victory else "red"
	
	add_battle_log(result_text, result_color)
	
	# 停止游戏计时
	stop_game_timer()
	
	# 这里可以显示更多结果信息，如奖励等

# 获取游戏时间
func get_game_time() -> float:
	return game_time

# 设置游戏时间
func set_game_time(time: float):
	game_time = time
	update_game_time_display()

# 调试函数 - 检查所有面板状态
func debug_panel_status():
	print("=== 面板状态调试 ===")
	print("game_info_panel: %s" % ("已加载" if game_info_panel else "未加载"))
	if game_info_panel:
		print("  - visible: %s" % game_info_panel.visible)
	
	print("enemy_info_panel: %s" % ("已加载" if enemy_info_panel else "未加载"))
	if enemy_info_panel:
		print("  - visible: %s" % enemy_info_panel.visible)
		print("  - parent: %s" % enemy_info_panel.get_parent().name if enemy_info_panel.get_parent() else "无父节点")
	
	print("battle_info_panel: %s" % ("已加载" if battle_info_panel else "未加载"))
	if battle_info_panel:
		print("  - visible: %s" % battle_info_panel.visible)
	
	print("hand_panel: %s" % ("已加载" if hand_panel else "未加载"))
	if hand_panel:
		print("  - visible: %s" % hand_panel.visible)
	
	print("player_info_panel: %s" % ("已加载" if player_info_panel else "未加载"))
	if player_info_panel:
		print("  - visible: %s" % player_info_panel.visible)
	print("==================")

# 测试功能 - 显示/隐藏动态UI
func _input(event):
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				# 按1键显示/隐藏游戏信息面板
				if game_info_panel:
					game_info_panel.visible = !game_info_panel.visible
					print("游戏信息面板: %s" % ("显示" if game_info_panel.visible else "隐藏"))
			KEY_2:
				# 按2键显示/隐藏敌方信息面板
				if enemy_info_panel:
					var current_visible = enemy_info_panel.visible
					enemy_info_panel.visible = !current_visible
					print("敌方信息面板: %s -> %s" % ["显示" if current_visible else "隐藏", "显示" if enemy_info_panel.visible else "隐藏"])
					print("面板状态: visible=%s, parent_visible=%s" % [enemy_info_panel.visible, enemy_info_panel.get_parent().visible if enemy_info_panel.get_parent() else "无父节点"])
				else:
					print("❌ enemy_info_panel 未初始化")
			KEY_3:
				# 按3键显示/隐藏战斗信息面板
				if battle_info_panel:
					battle_info_panel.visible = !battle_info_panel.visible
					print("战斗信息面板: %s" % ("显示" if battle_info_panel.visible else "隐藏"))
			KEY_4:
				# 按4键显示/隐藏手牌面板
				if hand_panel:
					hand_panel.visible = !hand_panel.visible
					print("手牌面板: %s" % ("显示" if hand_panel.visible else "隐藏"))
			KEY_5:
				# 按5键显示/隐藏玩家信息面板
				if player_info_panel:
					player_info_panel.visible = !player_info_panel.visible
					print("玩家信息面板: %s" % ("显示" if player_info_panel.visible else "隐藏"))
			KEY_0:
				# 按0键调试面板状态
				debug_panel_status() 
