# 战斗管理器类
class_name CombatManager
extends RefCounted

var players: Array[Character] = []
var current_turn: int = 0
var buff_registry: Dictionary = {}

func _init():
	pass

# 添加玩家
func add_player(player: Character) -> void:
	players.append(player)

# 添加buff
func add_buff(target_id: String, buff_id: String, duration: float = -1.0) -> void:
	if not buff_registry.has(target_id):
		buff_registry[target_id] = {}
	
	buff_registry[target_id][buff_id] = {
		"duration": duration,
		"start_time": Time.get_time_dict_from_system()
	}

# 移除buff
func remove_buff(target_id: String, buff_id: String) -> void:
	if buff_registry.has(target_id) and buff_registry[target_id].has(buff_id):
		buff_registry[target_id].erase(buff_id)

# 检查buff是否存在
func has_buff(target_id: String, buff_id: String) -> bool:
	return buff_registry.has(target_id) and buff_registry[target_id].has(buff_id)

# 获取目标角色
func get_character_by_id(character_id: String) -> Character:
	for player in players:
		if player.id == character_id:
			return player
	return null

# 更新战斗状态
func update(delta_time: float) -> void:
	# 更新buff持续时间
	for target_id in buff_registry.keys():
		for buff_id in buff_registry[target_id].keys():
			var buff_data = buff_registry[target_id][buff_id]
			if buff_data.duration > 0:
				buff_data.duration -= delta_time
				if buff_data.duration <= 0:
					remove_buff(target_id, buff_id) 