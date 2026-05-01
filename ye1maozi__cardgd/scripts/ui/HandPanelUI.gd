# 手牌面板UI
class_name HandPanelUI
extends Panel

# 预加载UI基础类和卡牌UI类
const UIBase = preload("res://scripts/framework/UIBase.gd")
const CardUI = preload("res://scripts/ui/CardUI.gd")

# UI节点引用
@onready var hand_container: HBoxContainer = $HandContainer

# 手牌数据
var player_hand: Array = []

# 信号
signal card_clicked(card_data: Dictionary)
signal card_dragged(card_data: Dictionary, target_position: Vector2)

func _ready():
	setup_ui()

# 设置UI
func setup_ui():
	# 初始化手牌容器
	clear_hand()

# 设置手牌数据
func set_hand_data(hand_data: Array):
	player_hand = hand_data
	update_hand_display()

# 更新手牌显示
func update_hand_display():
	# 清空现有手牌
	clear_hand()
	
	# 显示玩家手牌
	for card_data in player_hand:
		var card_ui = create_card_ui(card_data)
		if card_ui:
			hand_container.add_child(card_ui)
			# 连接卡牌点击信号
			if card_ui.has_signal("card_clicked"):
				card_ui.card_clicked.connect(_on_card_clicked)

# 清空手牌容器
func clear_hand():
	if not hand_container:
		return
	
	for child in hand_container.get_children():
		child.queue_free()

# 创建卡牌UI
func create_card_ui(card_data: Dictionary, is_face_down: bool = false) -> Control:
	# 创建简单的卡牌UI（不使用预制体）
	var card_ui = CardUI.new()
	card_ui.set_card_data(card_data)
	
	if is_face_down:
		card_ui.set_card_state(CardUI.CardState.DISABLED)
		# 这里可以设置背面纹理
	
	return card_ui

# 卡牌点击事件
func _on_card_clicked(card_data: Dictionary):
	card_clicked.emit(card_data)

# 添加卡牌到手牌
func add_card(card_data: Dictionary):
	player_hand.append(card_data)
	update_hand_display()

# 移除卡牌
func remove_card(card_data: Dictionary):
	for i in range(player_hand.size()):
		if player_hand[i].get("id") == card_data.get("id"):
			player_hand.remove_at(i)
			break
	update_hand_display()

# 获取手牌数量
func get_hand_count() -> int:
	return player_hand.size()

# 设置UI数据（兼容接口）
func set_ui_data(data: Array):
	set_hand_data(data) 