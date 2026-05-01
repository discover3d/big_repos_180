# 角色信息面板统一化重构总结

## 概述
本次重构将原本分离的敌方信息面板（EnemyInfoPanelUI）和玩家信息面板（PlayerInfoPanelUI）统一为一个通用的角色信息面板（CharacterInfoPanelUI），实现了代码复用和一致性。

## 主要变更

### 1. 新增统一脚本
- **文件**: `scripts/ui/CharacterInfoPanelUI.gd`
- **UID**: `uid://c8x9y7z6w5v4u`
- **功能**: 统一处理玩家和敌方角色信息显示

### 2. 场景文件更新
- **CharacterInfoPanel.tscn**: 统一场景文件，用于玩家和敌方角色信息显示
- ~~**EnemyInfoPanel.tscn**: 已删除，使用统一场景替代~~
- ~~**PlayerInfoPanel.tscn**: 已删除，使用统一场景替代~~

### 3. 删除的旧文件
- `scripts/ui/EnemyInfoPanelUI.gd` ❌
- `scripts/ui/PlayerInfoPanelUI.gd` ❌
- `scripts/ui/EnemyInfoPanelUI.gd.uid` ❌
- `scripts/ui/PlayerInfoPanelUI.gd.uid` ❌
- `scenes/EnemyInfoPanel.tscn` ❌
- `scenes/PlayerInfoPanel.tscn` ❌

### 4. 更新的引用文件
- `scripts/ui/BattleUI.gd`: 更新方法调用为 `set_character_data()`
- `scripts/ui/Example.gd`: 更新测试数据和方法调用

## 统一后的功能特性

### 显示信息
1. **基础信息**
   - 角色名称（区分玩家/敌方）
   - 生命值条和数值
   - 能量条和数值

2. **战斗属性**
   - 攻击力
   - 防御力
   - 护甲值

3. **牌堆信息**
   - 抽牌堆数量
   - 手牌数量
   - 弃牌堆数量
   - 消耗牌堆数量

4. **状态效果**
   - 动态显示当前状态效果列表
   - 支持多个状态效果同时显示

5. **计时器信息**
   - 抽卡计时器
   - 能量恢复计时器
   - 疲劳层数

### 数据接口
```gdscript
# 设置角色数据
func set_character_data(data: Dictionary, player: bool = false)

# 从BattleCharacter对象更新数据
func update_from_battle_character(character)

# 兼容接口
func set_ui_data(data: Dictionary)
```

### 数据格式
```gdscript
{
    "name": "角色名称",
    "current_hp": 100,
    "max_hp": 100,
    "current_energy": 10,
    "max_energy": 10,
    "attack": 12,
    "defense": 5,
    "armor": 0,
    "fatigue_stacks": 0,
    "deck": {
        "draw_pile_size": 15,
        "hand_size": 4,
        "discard_pile_size": 8,
        "consumed_pile_size": 2
    },
    "timers": {
        "draw_timer": 3.2,
        "energy_timer": 1.8
    },
    "status_effects": [
        {"name": "状态名称", "description": "状态描述"}
    ]
}
```

## 使用方法

### 在BattleUI中使用
```gdscript
# 更新敌方信息
func update_enemy_info():
    var enemy_data = battle_data.get("enemy", {})
    if enemy_info_panel and enemy_info_panel.has_method("set_character_data"):
        enemy_info_panel.set_character_data(enemy_data, false)  # false表示敌方

# 更新玩家信息
func update_player_info():
    var player_data = battle_data.get("player", {})
    if player_info_panel and player_info_panel.has_method("set_character_data"):
        player_info_panel.set_character_data(player_data, true)  # true表示玩家
```

### 从BattleCharacter对象更新
```gdscript
# 直接更新来自BattleCharacter的数据
enemy_info_panel.update_from_battle_character(enemy_character)
player_info_panel.update_from_battle_character(player_character)
```

## 优势

1. **代码复用**: 消除了重复代码，统一了信息显示逻辑
2. **一致性**: 确保玩家和敌方信息面板显示格式一致
3. **维护性**: 只需要维护一个脚本文件
4. **扩展性**: 新增属性或功能只需要在一个地方修改
5. **兼容性**: 保持了与现有系统的兼容性

## 注意事项

1. 所有引用旧脚本的地方都已更新
2. 场景文件保持原有的UID不变，确保引用不中断
3. 新的统一脚本支持所有原有功能
4. 测试用例已更新以验证新功能

## 测试验证

运行 `Example.gd` 中的测试可以验证：
- 敌方信息面板正确显示
- 玩家信息面板正确显示
- 所有数据字段正确更新
- 状态效果正确显示
- 计时器正确显示 