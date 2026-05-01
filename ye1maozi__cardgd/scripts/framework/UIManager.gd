# UI管理器 - 单例模式
class_name UIManager
extends RefCounted

# 预加载UI基础类
const UIBase = preload("res://scripts/framework/UIBase.gd")

# 单例实例
static var _instance: UIManager = null

# UI层级枚举
enum UILayer {
	BACKGROUND = 0,
	MAIN = 1,
	OVERLAY = 2,
	MODAL = 3,
	TOOLTIP = 4
}

# UI注册表
var ui_registry: Dictionary = {}
var active_uis: Dictionary = {}
var ui_layers: Dictionary = {}

# 当前焦点UI
var focused_ui: UIBase = null

# 信号
signal ui_registered(ui_name: String, ui_class: String)
signal ui_activated(ui_name: String)
signal ui_deactivated(ui_name: String)
signal ui_focus_changed(old_ui: UIBase, new_ui: UIBase)

# 获取单例实例
static func get_instance() -> UIManager:
	if _instance == null:
		_instance = UIManager.new()
	return _instance

# 注册UI
func register_ui(ui_name: String, ui_scene: PackedScene, layer: UILayer = UILayer.MAIN):
	if ui_registry.has(ui_name):
		push_warning("UI '%s' 已经注册过了" % ui_name)
		return
	
	ui_registry[ui_name] = {
		"scene": ui_scene,
		"layer": layer,
		"instance": null
	}
	
	if not ui_layers.has(layer):
		ui_layers[layer] = []
	
	ui_layers[layer].append(ui_name)
	ui_registered.emit(ui_name, ui_scene.resource_path)

# 显示UI
func show_ui(ui_name: String, animate: bool = true, data: Dictionary = {}) -> UIBase:
	if not ui_registry.has(ui_name):
		push_error("UI '%s' 未注册" % ui_name)
		return null
	
	var ui_info = ui_registry[ui_name]
	var ui_instance: UIBase
	
	# 如果UI实例不存在，创建新实例
	if ui_info.instance == null:
		ui_instance = ui_info.scene.instantiate() as UIBase
		if ui_instance == null:
			push_error("UI '%s' 不是 UIBase 的子类" % ui_name)
			return null
		
		ui_info.instance = ui_instance
		ui_instance.ui_shown.connect(_on_ui_shown.bind(ui_name))
		ui_instance.ui_hidden.connect(_on_ui_hidden.bind(ui_name))
	
	ui_instance = ui_info.instance
	
	# 设置UI数据
	if data.size() > 0:
		ui_instance.set_ui_data(data)
	
	# 添加到场景树
	if not ui_instance.is_inside_tree():
		var layer_container = _get_layer_container(ui_info.layer)
		if layer_container:
			layer_container.add_child(ui_instance)
	
	# 显示UI
	ui_instance.show_ui(animate)
	active_uis[ui_name] = ui_instance
	
	# 设置焦点
	set_focused_ui(ui_instance)
	
	ui_activated.emit(ui_name)
	return ui_instance

# 隐藏UI
func hide_ui(ui_name: String, animate: bool = true):
	if not active_uis.has(ui_name):
		return
	
	var ui_instance = active_uis[ui_name]
	ui_instance.hide_ui(animate)
	
	# 如果UI隐藏后没有动画，立即从活动列表中移除
	if not animate:
		active_uis.erase(ui_name)
		ui_deactivated.emit(ui_name)

# 隐藏所有UI
func hide_all_uis(animate: bool = true):
	for ui_name in active_uis.keys():
		hide_ui(ui_name, animate)

# 隐藏指定层级的所有UI
func hide_layer_uis(layer: UILayer, animate: bool = true):
	if not ui_layers.has(layer):
		return
	
	for ui_name in ui_layers[layer]:
		if active_uis.has(ui_name):
			hide_ui(ui_name, animate)

# 获取UI实例
func get_ui(ui_name: String) -> UIBase:
	if ui_registry.has(ui_name):
		return ui_registry[ui_name].instance
	return null

# 检查UI是否激活
func is_ui_active(ui_name: String) -> bool:
	return active_uis.has(ui_name)

# 设置焦点UI
func set_focused_ui(ui: UIBase):
	if focused_ui == ui:
		return
	
	var old_focused = focused_ui
	focused_ui = ui
	
	# 移除旧焦点
	if old_focused and old_focused.has_method("on_lose_focus"):
		old_focused.on_lose_focus()
	
	# 设置新焦点
	if focused_ui and focused_ui.has_method("on_gain_focus"):
		focused_ui.on_gain_focus()
	
	ui_focus_changed.emit(old_focused, focused_ui)

# 获取当前焦点UI
func get_focused_ui() -> UIBase:
	return focused_ui

# 获取层级容器
func _get_layer_container(layer: UILayer) -> Control:
	# 这里需要根据你的场景结构来实现
	# 通常每个层级都有一个对应的容器节点
	var scene_tree = Engine.get_main_loop().get_root()
	
	# 示例：假设有一个UI根节点
	var ui_root = scene_tree.get_node_or_null("UI")
	if ui_root == null:
		# 如果没有UI根节点，创建一个
		ui_root = Control.new()
		ui_root.name = "UI"
		ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scene_tree.add_child(ui_root)
	
	# 获取或创建层级容器
	var layer_name = UILayer.keys()[layer].to_lower()
	var layer_container = ui_root.get_node_or_null(layer_name)
	if layer_container == null:
		layer_container = Control.new()
		layer_container.name = layer_name
		layer_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ui_root.add_child(layer_container)
	
	return layer_container

# UI显示回调
func _on_ui_shown(ui_name: String):
	ui_activated.emit(ui_name)

# UI隐藏回调
func _on_ui_hidden(ui_name: String):
	if active_uis.has(ui_name):
		active_uis.erase(ui_name)
		ui_deactivated.emit(ui_name)

# 清理资源
func cleanup():
	for ui_name in active_uis.keys():
		var ui_instance = active_uis[ui_name]
		if ui_instance and is_instance_valid(ui_instance):
			ui_instance.queue_free()
	
	active_uis.clear()
	ui_registry.clear()
	ui_layers.clear()
	focused_ui = null 