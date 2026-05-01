# 效果配置类
class_name EffectConfig
extends Resource

@export var id: String
@export var name: String
@export var type: int  # 使用整数表示效果类型
@export var priority: int = 0
@export var duration: float = -1.0
@export var max_stacks: int = 1
@export var description: String = ""

# 效果参数
var parameters: Array[EffectParameter] = []
# 触发条件
var triggers: Array[TriggerCondition] = []
# 效果逻辑
var logic: Array[EffectLogicConfig] = []
# 移除条件
var remove_conditions: Array[RemoveCondition] = []
# 冲突规则
@export var conflicts: Array[String] = []

 