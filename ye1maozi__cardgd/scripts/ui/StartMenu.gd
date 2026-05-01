# 开始菜单脚本
class_name StartMenu
extends Control

# 预加载场景
const BattleScene = preload("res://scenes/Battle.tscn")
const ExampleUIScene = preload("res://scenes/ExampleUI.tscn")

# UI节点引用
@onready var start_game_button: Button = $ButtonContainer/StartGameButton
@onready var test_ui_button: Button = $ButtonContainer/TestUIButton
@onready var settings_button: Button = $ButtonContainer/SettingsButton
@onready var exit_button: Button = $ButtonContainer/ExitButton
@onready var title_label: Label = $TitleLabel

func _ready():
	setup_start_menu()
	connect_signals()

# 设置开始菜单
func setup_start_menu():
	print("开始菜单初始化完成")
	
	# 设置标题
	if title_label:
		title_label.text = "卡牌游戏"

# 连接信号
func connect_signals():
	if start_game_button:
		start_game_button.pressed.connect(_on_start_game_button_pressed)
	if test_ui_button:
		test_ui_button.pressed.connect(_on_test_ui_button_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_button_pressed)
	if exit_button:
		exit_button.pressed.connect(_on_exit_button_pressed)

# 开始游戏按钮点击事件
func _on_start_game_button_pressed():
	print("开始游戏")
	switch_to_battle_scene()

# 测试UI按钮点击事件
func _on_test_ui_button_pressed():
	print("测试UI框架")
	switch_to_example_ui()

# 设置按钮点击事件
func _on_settings_button_pressed():
	print("打开设置")
	show_settings()

# 退出按钮点击事件
func _on_exit_button_pressed():
	print("退出游戏")
	quit_game()

# 切换到战斗场景
func switch_to_battle_scene():
	get_tree().change_scene_to_packed(BattleScene)

# 切换到示例UI场景
func switch_to_example_ui():
	get_tree().change_scene_to_packed(ExampleUIScene)

# 显示设置界面
func show_settings():
	# 这里可以显示设置对话框
	print("显示设置界面")
	# 可以创建一个设置对话框或切换到设置场景

# 退出游戏
func quit_game():
	get_tree().quit()

# 返回主场景
func back_to_main():
	# 如果需要返回主场景，可以重新加载
	get_tree().change_scene_to_file("res://scenes/MainScene.tscn") 
