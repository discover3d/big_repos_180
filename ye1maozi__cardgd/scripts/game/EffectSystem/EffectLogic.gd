# 效果逻辑类
class_name EffectLogic
extends RefCounted

var action: String
var parameters: Dictionary
var conditions: Array[String]

func _init(p_action: String, p_parameters: Dictionary = {}, p_conditions: Array[String] = []):
	action = p_action
	parameters = p_parameters
	conditions = p_conditions 