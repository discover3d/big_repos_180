# 主场景脚本
class_name MainScene
extends Node

# 预加载场景
const StartMenuScene = preload("res://scenes/StartMenu.tscn")

# UI节点引用
@onready var start_button: Button = $StartButton

func _ready():
	setup_main_scene()
	connect_signals()

# 设置主场景
func setup_main_scene():
	print("主场景初始化完成")

# 连接信号
func connect_signals():
	if start_button:
		start_button.pressed.connect(_on_start_button_pressed)

# 开始按钮点击事件
func _on_start_button_pressed():
	print("切换到开始菜单")
	switch_to_start_menu()

# 切换到开始菜单
func switch_to_start_menu():
	# 加载并切换到开始菜单场景
	get_tree().change_scene_to_packed(StartMenuScene)

# 初始化游戏
func initialize_game():
	print("游戏初始化...")
	
	# 这里可以添加游戏初始化逻辑
	# 例如：加载配置、初始化管理器等
	
	print("游戏初始化完成") 