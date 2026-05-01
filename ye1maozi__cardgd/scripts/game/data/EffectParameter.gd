# 效果参数类
class_name EffectParameter
extends RefCounted

var name: String
var type: String  # "number", "string", "bool", "enum"
var default_value: Variant
var min_value: float = 0.0
var max_value: float = 999.0
var options: Array[String] = []

func _init(p_name: String, p_type: String, p_default: Variant):
	name = p_name
	type = p_type
	default_value = p_default 