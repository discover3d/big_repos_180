# 游戏变量管理器
class_name GameVarManager
extends RefCounted

var game_vars: Dictionary = {}

func _init():
	load_game_vars()

# 加载游戏变量
func load_game_vars() -> void:
	var csv_parser = CSVConfigParser.new()
	var rows = csv_parser.load_csv_file("res://data/gamevar.csv")
	
	for row in rows:
		var name = row.get("name", "")
		var type = row.get("type", "string")
		var value = row.get("value", "")
		var desc = row.get("desc", "")
		
		if name != "" and not name.begins_with("#"):
			game_vars[name] = {
				"type": type,
				"value": parse_value(value, type),
				"desc": desc
			}

# 解析值
func parse_value(value_str: String, type: String) -> Variant:
	match type:
		"int":
			return int(value_str)
		"float":
			return float(value_str)
		"bool":
			return value_str.to_lower() == "true"
		_:
			return value_str

# 获取游戏变量
func get_var(name: String, default_value: Variant = null) -> Variant:
	if game_vars.has(name):
		return game_vars[name]["value"]
	return default_value

# 获取整数变量
func get_int(name: String, default_value: int = 0) -> int:
	var value = get_var(name, default_value)
	if value is int:
		return value
	return default_value

# 获取浮点数变量
func get_float(name: String, default_value: float = 0.0) -> float:
	var value = get_var(name, default_value)
	if value is float:
		return value
	return default_value

# 获取布尔变量
func get_bool(name: String, default_value: bool = false) -> bool:
	var value = get_var(name, default_value)
	if value is bool:
		return value
	return default_value

# 获取字符串变量
func get_string(name: String, default_value: String = "") -> String:
	var value = get_var(name, default_value)
	if value is String:
		return value
	return default_value

# 获取变量描述
func get_var_desc(name: String) -> String:
	if game_vars.has(name):
		return game_vars[name]["desc"]
	return ""

# 获取所有变量
func get_all_vars() -> Dictionary:
	return game_vars.duplicate() 