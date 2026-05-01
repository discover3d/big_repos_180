# 效果逻辑配置类
class_name EffectLogicConfig
extends RefCounted

var type: String  # "on_gain", "on_trigger", "on_remove", "on_update"
var action: String  # 动作名称
var parameters: Dictionary
var conditions: Array[String] = []

func _init(p_type: String, p_action: String, p_params: Dictionary = {}, p_conditions: Array[String] = []):
	type = p_type
	action = p_action
	parameters = p_params
	conditions = p_conditions 