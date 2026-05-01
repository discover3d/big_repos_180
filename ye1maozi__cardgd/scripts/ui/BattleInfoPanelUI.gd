# 战斗信息面板UI
class_name BattleInfoPanelUI
extends Panel

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# UI节点引用
@onready var battle_log: RichTextLabel = $VBoxContainer/BattleLog
@onready var end_turn_button: Button = $VBoxContainer/ActionButtonsContainer/EndTurnButton
@onready var concede_button: Button = $VBoxContainer/ActionButtonsContainer/ConcedeButton

# 战斗日志数据
var battle_messages: Array = []

# 信号
signal end_turn_requested()
signal concede_requested()

func _ready():
	setup_ui()
	connect_signals()

# 设置UI
func setup_ui():
	# 初始化战斗日志
	clear_battle_log()

# 连接信号
func connect_signals():
	if end_turn_button:
		end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	if concede_button:
		concede_button.pressed.connect(_on_concede_button_pressed)

# 添加战斗日志
func add_battle_log(message: String, color: String = "white"):
	if battle_log:
		battle_log.append_text("[color=%s]%s[/color]\n" % [color, message])
		battle_messages.append({"message": message, "color": color})

# 显示消息
func show_message(message: String, duration: float = 2.0):
	if battle_log:
		battle_log.append_text("[color=yellow]%s[/color]\n" % message)
		
		# 自动清除消息
		var timer = get_tree().create_timer(duration)
		timer.timeout.connect(func(): clear_battle_log())

# 清空战斗日志
func clear_battle_log():
	if battle_log:
		battle_log.clear()
	battle_messages.clear()

# 设置战斗日志
func set_battle_log(messages: Array):
	battle_messages = messages
	update_battle_log_display()

# 更新战斗日志显示
func update_battle_log_display():
	if not battle_log:
		return
	
	battle_log.clear()
	for message_data in battle_messages:
		var message = message_data.get("message", "")
		var color = message_data.get("color", "white")
		battle_log.append_text("[color=%s]%s[/color]\n" % [color, message])

# 获取战斗日志
func get_battle_log() -> Array:
	return battle_messages.duplicate()

# 设置UI数据（兼容接口）
func set_ui_data(data: Array):
	set_battle_log(data)

# 结束回合按钮事件
func _on_end_turn_button_pressed():
	end_turn_requested.emit()

# 投降按钮事件
func _on_concede_button_pressed():
	concede_requested.emit() 
