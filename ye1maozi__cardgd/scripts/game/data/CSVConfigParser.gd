# CSV配置解析器
class_name CSVConfigParser
extends RefCounted

# 解析效果配置
func parse_effect_config(row: Dictionary) -> EffectConfig:
	var config = ConfigManager.get_effect_config()
	
	config.id = row.get("id", "")
	config.name = row.get("name", "")
	config.type = parse_effect_type(row.get("type", ""))
	config.priority = int(row.get("priority", 0))
	config.duration = float(row.get("duration", -1.0))
	config.max_stacks = int(row.get("max_stacks", 1))
	config.description = row.get("description", "")
	
	# 解析参数
	config.parameters = parse_parameters(row.get("parameters", "[]"))
	
	# 解析触发条件
	config.triggers = parse_triggers(row.get("triggers", "[]"))
	
	# 解析效果逻辑
	config.logic = parse_logic(row.get("logic", "[]"))
	
	# 解析移除条件
	config.remove_conditions = parse_remove_conditions(row.get("remove_conditions", "[]"))
	
	# 解析冲突规则
	config.conflicts = parse_conflicts(row.get("conflicts", "[]"))
	
	return config

# 解析效果类型
func parse_effect_type(type_str: String) -> int:
	match type_str.to_lower():
		"instant":
			return 0  # Effect.EffectType.INSTANT
		"duration":
			return 1  # Effect.EffectType.DURATION
		"trigger":
			return 2  # Effect.EffectType.TRIGGER
		"status":
			return 3  # Effect.EffectType.STATUS
		"keyword":
			return 4  # Effect.EffectType.KEYWORD
		_:
			return 0  # Effect.EffectType.INSTANT

# 解析参数
func parse_parameters(params_str: String) -> Array[EffectParameter]:
	var params: Array[EffectParameter] = []
	var json = JSON.new()
	
	if json.parse(params_str) == OK:
		var data = json.data
		if data is Array:
			for param_data in data:
				var param = ConfigManager.get_effect_parameter(
					param_data.get("name", ""),
					param_data.get("type", "number"),
					param_data.get("default_value", 0)
				)
				param.min_value = float(param_data.get("min_value", 0.0))
				param.max_value = float(param_data.get("max_value", 999.0))
				param.options = param_data.get("options", [])
				params.append(param)
	
	return params

# 解析触发条件
func parse_triggers(triggers_str: String) -> Array[TriggerCondition]:
	var triggers: Array[TriggerCondition] = []
	var json = JSON.new()
	
	if json.parse(triggers_str) == OK:
		var data = json.data
		if data is Array:
			for trigger_data in data:
				var trigger = ConfigManager.get_trigger_condition(
					trigger_data.get("type", ""),
					trigger_data.get("condition", ""),
					trigger_data.get("parameters", {})
				)
				triggers.append(trigger)
	
	return triggers

# 解析效果逻辑
func parse_logic(logic_str: String) -> Array[EffectLogicConfig]:
	var logic_array: Array[EffectLogicConfig] = []
	var json = JSON.new()
	
	if json.parse(logic_str) == OK:
		var data = json.data
		if data is Array:
			for logic_data in data:
				var logic = ConfigManager.get_effect_logic_config(
					logic_data.get("type", ""),
					logic_data.get("action", ""),
					logic_data.get("parameters", {}),
					logic_data.get("conditions", [])
				)
				logic_array.append(logic)
	
	return logic_array

# 解析移除条件
func parse_remove_conditions(conditions_str: String) -> Array[RemoveCondition]:
	var conditions: Array[RemoveCondition] = []
	var json = JSON.new()
	
	if json.parse(conditions_str) == OK:
		var data = json.data
		if data is Array:
			for condition_data in data:
				var condition = ConfigManager.get_remove_condition(
					condition_data.get("type", ""),
					condition_data.get("condition", ""),
					condition_data.get("parameters", {})
				)
				conditions.append(condition)
	
	return conditions

# 解析冲突规则
func parse_conflicts(conflicts_str: String) -> Array[String]:
	var conflicts: Array[String] = []
	var json = JSON.new()
	
	if json.parse(conflicts_str) == OK:
		var data = json.data
		if data is Array:
			for conflict in data:
				conflicts.append(str(conflict))
	
	return conflicts

# 加载CSV文件
func load_csv_file(file_path: String) -> Array[Dictionary]:
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Cannot open CSV file: " + file_path)
		return []
	
	var rows: Array[Dictionary] = []
	var headers: Array[String] = []
	var is_first_line = true
	
	while not file.eof_reached():
		var line = file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		
		if is_first_line:
			headers = line.split(",")
			is_first_line = false
		else:
			var values = line.split(",")
			var row: Dictionary = {}
			
			for i in range(min(headers.size(), values.size())):
				row[headers[i]] = values[i]
			
			rows.append(row)
	
	file.close()
	return rows 