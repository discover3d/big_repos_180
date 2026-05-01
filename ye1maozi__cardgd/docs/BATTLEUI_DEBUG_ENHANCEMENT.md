# BattleUI调试增强

## 问题背景

在BattleUI作为子场景使用时，节点引用初始化失败。为了诊断问题，我们添加了详细的调试功能。

## 调试功能

### 1. 节点路径调试
在`ensure_node_references()`函数中添加了节点路径打印：

```gdscript
# 首先打印当前节点的路径，帮助调试
print("当前BattleUI节点路径: %s" % get_path())
```

### 2. 多种路径尝试
尝试多种可能的节点路径：

```gdscript
var possible_paths = [
    "GameInfoPanel/GameInfoContainer/GameTimeLabel",
    "BattleUI/GameInfoPanel/GameInfoContainer/GameTimeLabel",
    "../GameInfoPanel/GameInfoContainer/GameTimeLabel",
    "../../GameInfoPanel/GameInfoContainer/GameTimeLabel"
]
```

### 3. 节点树结构打印
添加了`print_child_nodes()`函数来打印完整的节点树结构：

```gdscript
func print_child_nodes(node: Node, depth: int):
    var indent = ""
    for i in range(depth):
        indent += "  "
    print("%s%s (%s)" % [indent, node.name, node.get_class()])
    for child in node.get_children():
        print_child_nodes(child, depth + 1)
```

### 4. 名称查找功能
添加了`find_node_by_name()`函数来通过名称查找节点：

```gdscript
func find_node_by_name(node: Node, target_name: String) -> Node:
    if node.name == target_name:
        return node
    for child in node.get_children():
        var result = find_node_by_name(child, target_name)
        if result:
            return result
    return null
```

## 调试输出

### 1. 初始化阶段
- 打印当前BattleUI节点路径
- 尝试多种路径并报告成功/失败
- 如果失败，打印完整的节点树结构

### 2. 测试阶段
- 打印当前节点路径
- 检查每个节点引用
- 如果引用失败，尝试通过名称查找节点

## 预期输出

当调试功能正常工作时，应该看到类似以下的输出：

```
当前BattleUI节点路径: ExampleUI/BattleUI
✅ GameTimeLabel 找到路径: GameInfoPanel/GameInfoContainer/GameTimeLabel
✅ GameTimeLabel 引用初始化成功
✅ SettingsButton 找到路径: GameInfoPanel/GameInfoContainer/SettingsButton
✅ SettingsButton 引用初始化成功
✅ ExitButton 找到路径: GameInfoPanel/GameInfoContainer/ExitButton
✅ ExitButton 引用初始化成功
```

## 故障排除

### 1. 如果所有路径都失败
检查节点树结构输出，确认：
- GameInfoPanel节点是否存在
- GameInfoContainer节点是否存在
- 目标节点是否在正确的位置

### 2. 如果通过名称查找成功但路径查找失败
说明节点存在但路径不正确，需要：
- 分析节点树结构
- 确定正确的相对路径
- 更新路径数组

### 3. 如果通过名称查找也失败
说明节点可能：
- 还没有被创建
- 在不同的场景中
- 名称发生了变化

## 使用建议

1. **开发阶段**: 保留调试功能，帮助诊断问题
2. **生产阶段**: 可以移除或禁用详细的调试输出
3. **维护阶段**: 保留核心的节点查找逻辑

## 后续优化

1. **路径缓存**: 一旦找到正确路径，可以缓存起来
2. **自动路径检测**: 自动检测节点树结构并生成正确路径
3. **配置化**: 将路径配置外部化，便于维护 