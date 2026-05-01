# UI基础类
class_name UIBase
extends Control

# UI状态枚举
enum UIState {
	HIDDEN,
	VISIBLE,
	ANIMATING_IN,
	ANIMATING_OUT
}

# 当前UI状态
var current_state: UIState = UIState.HIDDEN

# UI配置
var ui_config: Dictionary = {
	"animation_duration": 0.3,
	"fade_in_curve": Tween.EASE_OUT,
	"fade_out_curve": Tween.EASE_IN,
	"scale_in_curve": Tween.EASE_OUT,
	"scale_out_curve": Tween.EASE_IN
}

# 动画Tween
var animation_tween: Tween

# 信号
signal ui_shown()
signal ui_hidden()
signal ui_animation_started()
signal ui_animation_finished()

func _ready():
	# 初始化UI
	setup_ui()
	connect_signals()

# 设置UI
func setup_ui():
	# 子类重写此方法
	pass

# 连接信号
func connect_signals():
	# 子类重写此方法
	pass

# 显示UI
func show_ui(animate: bool = true):
	if current_state == UIState.VISIBLE:
		return
	
	current_state = UIState.ANIMATING_IN if animate else UIState.VISIBLE
	visible = true
	
	if animate:
		animate_in()
	else:
		ui_shown.emit()

# 隐藏UI
func hide_ui(animate: bool = true):
	if current_state == UIState.HIDDEN:
		return
	
	current_state = UIState.ANIMATING_OUT if animate else UIState.HIDDEN
	
	if animate:
		animate_out()
	else:
		visible = false
		ui_hidden.emit()

# 淡入动画
func animate_in():
	if animation_tween:
		animation_tween.kill()
	
	animation_tween = create_tween()
	animation_tween.set_parallel(true)
	
	# 透明度动画
	modulate.a = 0.0
	animation_tween.tween_property(self, "modulate:a", 1.0, ui_config.animation_duration)
	animation_tween.set_ease(ui_config.fade_in_curve)
	
	# 缩放动画
	scale = Vector2(0.8, 0.8)
	animation_tween.tween_property(self, "scale", Vector2.ONE, ui_config.animation_duration)
	animation_tween.set_ease(ui_config.scale_in_curve)
	
	ui_animation_started.emit()
	animation_tween.finished.connect(_on_animate_in_finished)

# 淡出动画
func animate_out():
	if animation_tween:
		animation_tween.kill()
	
	animation_tween = create_tween()
	animation_tween.set_parallel(true)
	
	# 透明度动画
	animation_tween.tween_property(self, "modulate:a", 0.0, ui_config.animation_duration)
	animation_tween.set_ease(ui_config.fade_out_curve)
	
	# 缩放动画
	animation_tween.tween_property(self, "scale", Vector2(0.8, 0.8), ui_config.animation_duration)
	animation_tween.set_ease(ui_config.scale_out_curve)
	
	ui_animation_started.emit()
	animation_tween.finished.connect(_on_animate_out_finished)

# 动画完成回调
func _on_animate_in_finished():
	current_state = UIState.VISIBLE
	ui_animation_finished.emit()
	ui_shown.emit()

func _on_animate_out_finished():
	current_state = UIState.HIDDEN
	visible = false
	ui_animation_finished.emit()
	ui_hidden.emit()

# 设置UI配置
func set_ui_config(config: Dictionary):
	ui_config.merge(config)

# 获取UI状态
func get_ui_state() -> UIState:
	return current_state

# 检查UI是否可见
func is_ui_visible() -> bool:
	return current_state == UIState.VISIBLE

# 检查UI是否正在动画中
func is_animating() -> bool:
	return current_state == UIState.ANIMATING_IN or current_state == UIState.ANIMATING_OUT 