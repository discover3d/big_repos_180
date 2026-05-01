# BattleUI子场景使用修复

## 问题描述

当BattleUI被作为子场景实例化时（如在ExampleUI中），出现了节点引用失败的问题：

```
检查GameTimeLabel @onready变量
❌ GameTimeLabel 引用失败 - @onready变量未初始化
  - 节点也不存在，检查场景结构
检查SettingsButton @onready变量
❌ SettingsButton 引用失败 - @onready变量未初始化
  - 节点也不存在，检查场景结构
检查ExitButton @onready变量
❌ ExitButton 引用失败 - @onready变量未初始化
  - 节点也不存在，检查场景结构
```

## 问题分析

### 1. 根本原因
当BattleUI被作为子场景实例化时，节点路径发生了变化：
- **独立运行时**: `GameInfoPanel/GameInfoContainer/GameTimeLabel`
- **作为子场景时**: `BattleUI/GameInfoPanel/GameInfoContainer/GameTimeLabel`

### 2. @onready变量的限制
`@onready`变量在节点进入场景树后初始化，但当作为子场景时，节点路径可能无法正确解析。

## 修复方案

### 1. 移除@onready变量
将节点引用从`@onready`变量改为普通变量：

```gdscript
# 修改前
@onready var game_time_label: Label = $GameInfoPanel/GameInfoContainer/GameTimeLabel
@onready var settings_button: Button = $GameInfoPanel/GameInfoContainer/SettingsButton
@onready var exit_button: Button = $GameInfoPanel/GameInfoContainer/ExitButton

# 修改后
var game_time_label: Label
var settings_button: Button
var exit_button: Button
```

### 2. 改进节点初始化函数
更新`ensure_node_references()`函数，支持多种路径：

```gdscript
func ensure_node_references():
    # 初始化节点引用，支持作为子场景使用
    game_time_label = get_node_or_null("GameInfoPanel/GameInfoContainer/GameTimeLabel")
    if not game_time_label:
        game_time_label = get_node_or_null("BattleUI/GameInfoPanel/GameInfoContainer/GameTimeLabel")
    if game_time_label:
        print("✅ GameTimeLabel 引用初始化成功")
    else:
        print("❌ GameTimeLabel 引用初始化失败")
    
    # 类似地处理其他节点...
```

### 3. 简化测试函数
更新`test_node_references()`函数，提供更清晰的输出：

```gdscript
func test_node_references():
    print("=== 测试BattleUI节点引用 ===")
    
    print("检查GameTimeLabel 引用")
    if game_time_label:
        print("✅ GameTimeLabel 引用成功")
        print("  - 节点路径: %s" % game_time_label.get_path())
        print("  - 节点类型: %s" % game_time_label.get_class())
        print("  - 文本内容: %s" % game_time_label.text)
    else:
        print("❌ GameTimeLabel 引用失败")
```

## 技术要点

### 1. 子场景节点路径
- 当场景作为子场景使用时，节点路径会包含根节点名称
- 需要支持多种路径格式以确保兼容性

### 2. 初始化时机
- 在`_ready()`函数中调用`ensure_node_references()`
- 确保在动态加载UI组件之前完成基础节点初始化

### 3. 错误处理
- 提供详细的初始化状态信息
- 支持多种路径尝试，提高兼容性

## 使用场景

### 1. 独立运行
BattleUI可以作为独立场景运行，此时使用标准路径。

### 2. 作为子场景
BattleUI可以作为子场景添加到其他UI中，此时自动适配路径。

### 3. 动态实例化
通过代码动态创建BattleUI实例，支持灵活的UI组合。

## 验证方法

1. **独立运行Battle场景**: 验证基础功能
2. **在ExampleUI中测试**: 验证作为子场景的功能
3. **检查控制台输出**: 确认节点引用初始化状态
4. **测试UI交互**: 验证按钮点击和信号连接

## 优势

1. **兼容性**: 支持多种使用场景
2. **可靠性**: 提供备选路径和错误处理
3. **可维护性**: 清晰的初始化流程和状态报告
4. **灵活性**: 支持动态UI组合和重用

## 后续建议

1. **统一模式**: 为其他UI组件采用类似的初始化模式
2. **路径管理**: 考虑创建路径管理工具类
3. **测试覆盖**: 为所有使用场景添加测试用例
4. **文档更新**: 及时更新UI组件的使用说明 