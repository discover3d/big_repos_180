# 战斗中间信息UI面板
class_name BattleInfoMiddleUI
extends Panel

# UI节点引用
@onready var turn_label: Label = $VBoxContainer/TurnInfoContainer/TurnLabel
@onready var phase_label: Label = $VBoxContainer/TurnInfoContainer/PhaseLabel
@onready var casting_card_label: Label = $VBoxContainer/CastingContainer/CastingCardLabel
@onready var casting_progress_bar: ProgressBar = $VBoxContainer/CastingContainer/CastingProgressBar
@onready var casting_time_label: Label = $VBoxContainer/CastingContainer/CastingTimeLabel
@onready var battle_log: RichTextLabel = $VBoxContainer/BattleLogContainer/BattleLog
@onready var end_turn_button: Button = $VBoxContainer/ActionButtonsContainer/EndTurnButton
@onready var concede_button: Button = $VBoxContainer/ActionButtonsContainer/ConcedeButton

# 战斗数据
var battle_data: Dictionary = {}

# 信号
signal end_turn_requested()
signal concede_requested()

func _ready():
	setup_ui()
	connect_signals()

# 设置UI
func setup_ui():
	# 初始化为隐藏状态
	visible = false

# 连接信号
func connect_signals():
	if end_turn_button:
		end_turn_button.pressed.connect(_on_end_turn_button_pressed)
	if concede_button:
		concede_button.pressed.connect(_on_concede_button_pressed)

# 设置战斗数据
func set_battle_data(data: Dictionary):
	battle_data = data
	update_display()

# 更新显示
func update_display():
	if battle_data.is_empty():
		return
	
	# 更新回合信息
	update_turn_info()
	
	# 更新施法信息
	update_casting_info()

# 更新回合信息
func update_turn_info():
	if turn_label:
		turn_label.text = "回合: %d" % battle_data.get("current_turn", 1)
	
	if phase_label:
		var phase = battle_data.get("current_phase", "玩家回合")
		phase_label.text = "阶段: %s" % phase

# 更新施法信息
func update_casting_info():
	var casting_data = battle_data.get("casting", {})
	
	if casting_data.is_empty():
		# 没有施法状态
		if casting_card_label:
			casting_card_label.text = "正在施法: 无"
		if casting_progress_bar:
			casting_progress_bar.value = 0
		if casting_time_label:
			casting_time_label.text = "剩余时间: 0.0秒"
	else:
		# 有施法状态
		var card_name = casting_data.get("card_name", "未知卡牌")
		var progress = casting_data.get("progress", 0.0)
		var remaining_time = casting_data.get("remaining_time", 0.0)
		
		if casting_card_label:
			casting_card_label.text = "正在施法: %s" % card_name
		if casting_progress_bar:
			casting_progress_bar.value = progress * 100.0
		if casting_time_label:
			casting_time_label.text = "剩余时间: %.1f秒" % remaining_time

# 添加战斗日志
func add_battle_log(message: String, color: String = "white"):
	if battle_log:
		battle_log.append_text("[color=%s]%s[/color]\n" % [color, message])

# 清空战斗日志
func clear_battle_log():
	if battle_log:
		battle_log.clear()

# 设置战斗日志内容
func set_battle_log_content(content: String):
	if battle_log:
		battle_log.text = content

# 结束回合按钮事件
func _on_end_turn_button_pressed():
	end_turn_requested.emit()

# 投降按钮事件
func _on_concede_button_pressed():
	concede_requested.emit()

# 显示面板
func show_panel():
	visible = true

# 隐藏面板
func hide_panel():
	visible = false

# 设置面板位置
func set_panel_position(pos: Vector2):
	position = pos

# 启用/禁用结束回合按钮
func set_end_turn_enabled(enabled: bool):
	if end_turn_button:
		end_turn_button.disabled = not enabled

# 启用/禁用投降按钮
func set_concede_enabled(enabled: bool):
	if concede_button:
		concede_button.disabled = not enabled

# 更新施法进度
func update_casting_progress(progress: float, remaining_time: float):
	if casting_progress_bar:
		casting_progress_bar.value = progress * 100.0
	if casting_time_label:
		casting_time_label.text = "剩余时间: %.1f秒" % remaining_time

# 设置施法卡牌
func set_casting_card(card_name: String):
	if casting_card_label:
		casting_card_label.text = "正在施法: %s" % card_name

# 清除施法状态
func clear_casting_state():
	if casting_card_label:
		casting_card_label.text = "正在施法: 无"
	if casting_progress_bar:
		casting_progress_bar.value = 0
	if casting_time_label:
		casting_time_label.text = "剩余时间: 0.0秒" 