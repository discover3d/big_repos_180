# 单例模式实现总结

## 问题描述

用户发现代码中存在多处 `GameVarManager` 实例化：
```gdscript
game_vars = preload("res://scripts/game/data/GameVarManager.gd").new()
```

这会导致：
1. 多个 `GameVarManager` 实例同时存在
2. 配置数据重复加载
3. 内存浪费
4. 潜在的数据不一致问题

## 解决方案

### 1. 修改 ConfigManager.gd

在 `ConfigManager` 中实现单例模式：

```gdscript
# 单例实例
static var _game_vars_instance: GameVarManager = null

# 获取游戏变量管理器单例
static func get_game_vars() -> GameVarManager:
	if _game_vars_instance == null:
		_game_vars_instance = GameVarManager.new()
	return _game_vars_instance

# 测试单例模式
static func test_singleton() -> bool:
	var instance1 = get_game_vars()
	var instance2 = get_game_vars()
	return instance1 == instance2
```

### 2. 更新所有引用

将以下文件中的直接实例化改为通过 `ConfigManager` 获取：

#### 修改的文件：
1. **scripts/game/battle/BattleCharacter.gd**
   - 添加：`const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")`
   - 修改：`game_vars = ConfigManager.get_game_vars()`

2. **scripts/game/battle/BattleManager.gd**
   - 添加：`const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")`
   - 修改：`game_vars = ConfigManager.get_game_vars()`

3. **scripts/game/battle/CardSystem.gd**
   - 添加：`const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")`
   - 修改：`game_vars = ConfigManager.get_game_vars()`

4. **scripts/game/battle/BattleExample.gd**
   - 添加：`const ConfigManager = preload("res://scripts/game/data/ConfigManager.gd")`
   - 修改：`game_vars = ConfigManager.get_game_vars()`

### 3. 创建测试脚本

创建 `scripts/game/test_singleton.gd` 来验证单例模式的正确性：

```gdscript
# 测试单例模式
func test_singleton_pattern() -> void:
	var is_singleton = ConfigManager.test_singleton()
	var game_vars1 = ConfigManager.get_game_vars()
	var game_vars2 = ConfigManager.get_game_vars()
	var instances_equal = game_vars1 == game_vars2
	# ... 更多测试
```

### 4. 更新文档

更新 `scripts/game/battle/README.md`：
- 添加 `ConfigManager` 作为核心组件
- 说明单例模式的优势
- 更新目录结构
- 添加配置管理使用示例

## 优势

### 1. 内存效率
- 只有一个 `GameVarManager` 实例
- 避免重复加载配置文件
- 减少内存占用

### 2. 数据一致性
- 所有组件访问相同的配置数据
- 避免配置数据不一致的问题
- 确保全局状态统一

### 3. 简化访问
- 统一的配置访问入口
- 清晰的依赖关系
- 易于维护和调试

### 4. 扩展性
- 可以轻松添加其他配置类的单例
- 支持配置热重载
- 便于添加配置验证逻辑

## 验证方法

运行测试脚本验证单例模式：
```gdscript
# 在 Godot 编辑器中运行
var test = preload("res://scripts/game/test_singleton.gd").new()
add_child(test)
```

预期输出：
```
=== 测试单例模式 ===
单例模式测试: 通过
实例一致性测试: 通过
游戏变量加载测试: 通过 (值: 180)
=== 测试配置访问 ===
配置实例一致性: 通过
配置值一致性: 通过 (值: 180)
所有测试完成!
```

## 注意事项

1. **线程安全**：当前实现不是线程安全的，如果需要在多线程环境中使用，需要添加锁机制
2. **生命周期**：单例实例在程序运行期间一直存在，不会被自动释放
3. **测试**：建议在开发过程中定期运行测试脚本验证单例模式的正确性
4. **扩展**：可以基于此模式为其他配置类（如 `CSVConfigParser`）实现单例模式 