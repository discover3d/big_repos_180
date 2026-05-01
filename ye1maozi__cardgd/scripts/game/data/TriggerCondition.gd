# 触发条件类
class_name TriggerCondition
extends RefCounted

var type: String
var condition: String  # 条件表达式
var parameters: Dictionary

func _init(p_type: String, p_condition: String, p_params: Dictionary = {}):
	type = p_type
	condition = p_condition
	parameters = p_params 