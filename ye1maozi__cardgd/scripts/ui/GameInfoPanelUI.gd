# 游戏信息面板UI
class_name GameInfoPanelUI
extends Panel

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# UI节点引用
@onready var settings_button: Button = $GameInfoContainer/SettingsButton
@onready var game_time_label: Label = $GameInfoContainer/GameTimeLabel
@onready var exit_button: Button = $GameInfoContainer/ExitButton

# 游戏时间
var game_time: float = 0.0
var is_timer_running: bool = false

# 信号
signal settings_requested()
signal exit_requested()

func _ready():
	setup_ui()
	connect_signals()

# 设置UI
func setup_ui():
	# 初始化UI状态
	update_game_time_display()
	print("游戏信息面板初始化完成")

# 连接信号
func connect_signals():
	if settings_button:
		settings_button.pressed.connect(_on_settings_button_pressed)
	if exit_button:
		exit_button.pressed.connect(_on_exit_button_pressed)

# 设置按钮点击事件
func _on_settings_button_pressed():
	print("设置按钮被点击")
	settings_requested.emit()

# 退出按钮点击事件
func _on_exit_button_pressed():
	print("退出按钮被点击")
	exit_requested.emit()

# 更新游戏时间
func _process(delta):
	if is_timer_running:
		game_time += delta
		update_game_time_display()

# 更新游戏时间显示
func update_game_time_display():
	if game_time_label:
		var minutes = int(game_time) / 60
		var seconds = int(game_time) % 60
		game_time_label.text = "游戏时间: %02d:%02d" % [minutes, seconds]

# 开始计时
func start_timer():
	is_timer_running = true
	print("游戏计时开始")

# 停止计时
func stop_timer():
	is_timer_running = false
	print("游戏计时停止")

# 重置计时
func reset_timer():
	game_time = 0.0
	update_game_time_display()
	print("游戏计时重置")

# 设置游戏时间
func set_game_time(time: float):
	game_time = time
	update_game_time_display()

# 获取游戏时间
func get_game_time() -> float:
	return game_time

# 设置UI数据（兼容接口）
func set_ui_data(data: Dictionary):
	if data.has("game_time"):
		set_game_time(data.get("game_time", 0.0))
	if data.has("timer_running"):
		is_timer_running = data.get("timer_running", false) 