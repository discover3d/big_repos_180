# 卡牌UI组件
class_name CardUI
extends Control

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# 卡牌数据
var card_data: Dictionary = {}

# UI节点引用
@onready var card_name_label: Label = $CardName
@onready var card_cost_label: Label = $CardCost
@onready var card_description_label: Label = $CardDescription
@onready var card_image: TextureRect = $CardImage
@onready var card_background: Panel = $Background
@onready var highlight_effect: Panel = $HighlightEffect

# 卡牌状态
enum CardState {
	NORMAL,
	HIGHLIGHTED,
	SELECTED,
	DISABLED
}

var current_state: CardState = CardState.NORMAL

# 信号
signal card_clicked(card_data: Dictionary)
signal card_hovered(card_data: Dictionary)
signal card_unhovered(card_data: Dictionary)

func _ready():
	setup_card_ui()

# 设置卡牌UI
func setup_card_ui():
	# 连接鼠标事件
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)

# 设置卡牌数据
func set_card_data(data: Dictionary):
	card_data = data
	update_card_display()

# 更新卡牌显示
func update_card_display():
	if card_data.is_empty():
		return
	
	# 设置卡牌名称
	if card_name_label:
		card_name_label.text = card_data.get("name", "未知卡牌")
	
	# 设置卡牌费用
	if card_cost_label:
		card_cost_label.text = str(card_data.get("cost", 0))
	
	# 设置卡牌描述
	if card_description_label:
		card_description_label.text = card_data.get("description", "")
	
	# 设置卡牌图片
	if card_image and card_data.has("image_path"):
		var texture = load(card_data.image_path)
		if texture:
			card_image.texture = texture

# 设置卡牌状态
func set_card_state(state: CardState):
	if current_state == state:
		return
	
	current_state = state
	update_card_appearance()

# 更新卡牌外观
func update_card_appearance():
	match current_state:
		CardState.NORMAL:
			modulate = Color.WHITE
			if highlight_effect:
				highlight_effect.visible = false
		
		CardState.HIGHLIGHTED:
			modulate = Color(1.2, 1.2, 1.2)
			if highlight_effect:
				highlight_effect.visible = true
		
		CardState.SELECTED:
			modulate = Color(1.5, 1.5, 1.0)
			if highlight_effect:
				highlight_effect.visible = true
		
		CardState.DISABLED:
			modulate = Color(0.5, 0.5, 0.5)
			if highlight_effect:
				highlight_effect.visible = false

# 鼠标进入事件
func _on_mouse_entered():
	if current_state != CardState.DISABLED:
		set_card_state(CardState.HIGHLIGHTED)
		card_hovered.emit(card_data)

# 鼠标离开事件
func _on_mouse_exited():
	if current_state == CardState.HIGHLIGHTED:
		set_card_state(CardState.NORMAL)
		card_unhovered.emit(card_data)

# 输入事件
func _on_gui_input(event: InputEvent):
	if current_state == CardState.DISABLED:
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			card_clicked.emit(card_data)

# 设置UI数据（重写父类方法）
func set_ui_data(data: Dictionary):
	set_card_data(data)

# 获取焦点时
func on_gain_focus():
	set_card_state(CardState.HIGHLIGHTED)

# 失去焦点时
func on_lose_focus():
	if current_state == CardState.HIGHLIGHTED:
		set_card_state(CardState.NORMAL)

# 播放卡牌动画
func play_card_animation(animation_type: String):
	match animation_type:
		"draw":
			_play_draw_animation()
		"play":
			_play_play_animation()
		"discard":
			_play_discard_animation()

# 抽牌动画
func _play_draw_animation():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# 从牌堆位置移动到手牌位置
	position = Vector2(100, 100)  # 牌堆位置
	tween.tween_property(self, "position", Vector2(200, 300), 0.5)
	
	# 旋转动画
	rotation = PI / 4
	tween.tween_property(self, "rotation", 0.0, 0.5)
	
	# 缩放动画
	scale = Vector2(0.5, 0.5)
	tween.tween_property(self, "scale", Vector2.ONE, 0.5)

# 出牌动画
func _play_play_animation():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# 移动到战场中心
	tween.tween_property(self, "position", Vector2(400, 200), 0.3)
	
	# 放大效果
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.15)
	tween.tween_property(self, "scale", Vector2.ONE, 0.15).set_delay(0.15)

# 弃牌动画
func _play_discard_animation():
	var tween = create_tween()
	tween.set_parallel(true)
	
	# 移动到弃牌堆
	tween.tween_property(self, "position", Vector2(600, 100), 0.3)
	
	# 淡出效果
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	
	# 旋转效果
	tween.tween_property(self, "rotation", PI / 2, 0.3) 