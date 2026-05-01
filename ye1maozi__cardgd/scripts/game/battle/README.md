# 战斗系统

## 概述

战斗系统是卡牌对战游戏的核心模块，负责管理所有与战斗相关的逻辑、状态管理和交互。本系统基于《杀戮尖塔》的战斗机制，结合PVP对战特点设计。

## 系统架构

### 核心组件

1. **ConfigManager** - 配置管理器
   - 提供所有配置类的单例访问
   - 确保 `GameVarManager` 全局唯一实例
   - 统一配置数据访问入口

2. **GameVarManager** - 游戏变量管理器
   - 管理 `gamevar.csv` 中的配置变量
   - 提供类型安全的变量访问接口
   - 支持动态配置调整
   - 通过 `ConfigManager.get_game_vars()` 获取单例实例

2. **BattleCharacter** - 战斗角色类
   - 继承自 `Character` 基类
   - 管理生命值、能量、护甲等战斗属性
   - 处理牌堆管理（抽牌堆、手牌、弃牌堆、消耗堆）
   - 集成效果系统

3. **BattleManager** - 战斗管理器
   - 控制整个战斗流程
   - 管理回合切换
   - 处理胜负判定
   - 提供事件信号系统

4. **CardSystem** - 卡牌系统管理器
   - 卡牌创建和解析
   - 效果计算和验证
   - 卡牌类型和品质管理

### 目录结构

```
scripts/game/battle/
├── BattleCharacter.gd     # 战斗角色类
├── BattleManager.gd       # 战斗管理器
├── CardSystem.gd          # 卡牌系统管理器
├── BattleExample.gd       # 使用示例
└── README.md             # 本文档

scripts/game/data/
├── ConfigManager.gd       # 配置管理器（单例模式）
├── GameVarManager.gd      # 游戏变量管理器
└── CSVConfigParser.gd     # CSV配置解析器
```

## 配置文件

### gamevar.csv

游戏变量配置文件，包含所有硬编码的数值：

```csv
name,type,value,desc
standard_battle_duration,float,300.0,标准对局时长(秒)
energy_to_damage_ratio,float,3.0,能量转化率(1能量=3伤害)
standard_max_hp,int,180,标准最大生命值
energy_recovery_interval,float,5.0,能量恢复间隔(秒/点)
draw_card_interval,float,10.0,抽卡间隔(秒/张)
# ... 更多配置
```

## 配置管理

### 单例模式

系统使用单例模式确保配置数据的一致性：

```gdscript
# 获取游戏变量管理器（单例）
var game_vars = ConfigManager.get_game_vars()

# 获取配置值
var max_hp = game_vars.get_int("standard_max_hp", 180)
var battle_duration = game_vars.get_float("standard_battle_duration", 300.0)
```

**优势：**
- 确保全局只有一个 `GameVarManager` 实例
- 避免重复加载配置文件
- 保证配置数据的一致性
- 简化配置访问方式

## 使用方法

### 1. 初始化战斗

```gdscript
# 创建战斗管理器
var battle_manager = preload("res://scripts/game/battle/BattleManager.gd").new()

# 准备角色数据
var player_data = {
    "id": "warrior",
    "name": "武器战",
    "max_hp": 180,
    "attack": 0,
    "defense": 0,
    "max_energy": 10,
    "initial_energy": 10
}

var enemy_data = {
    "id": "warrior", 
    "name": "防战",
    "max_hp": 200,
    "attack": 0,
    "defense": 2,
    "max_energy": 8,
    "initial_energy": 8
}

# 初始化战斗
battle_manager.initialize_battle(player_data, enemy_data)
```

### 2. 连接事件信号

```gdscript
# 连接战斗事件
battle_manager.battle_started.connect(_on_battle_started)
battle_manager.battle_ended.connect(_on_battle_ended)
battle_manager.turn_started.connect(_on_turn_started)
battle_manager.card_used.connect(_on_card_used)
battle_manager.damage_dealt.connect(_on_damage_dealt)
```

### 3. 开始战斗

```gdscript
# 开始战斗
battle_manager.start_battle()

# 在 _process 中更新战斗状态
func _process(delta):
    battle_manager.update(delta)
```

### 4. 使用卡牌

```gdscript
# 使用卡牌
if battle_manager.player.hand.size() > 0:
    var card = battle_manager.player.hand[0]
    battle_manager.use_card(battle_manager.player, card, battle_manager.enemy)
```

## 战斗流程

### 1. 战斗初始化阶段
- 加载对战双方角色数据
- 初始化牌堆和手牌
- 设置初始状态和Buff
- 确定先手顺序

### 2. 回合执行阶段
- 回合开始事件
- 状态效果检查
- 玩家操作阶段
- 回合结束事件
- 状态更新
- 胜负检查

### 3. 战斗结束阶段
- 胜负判定
- 奖励计算
- 数据统计
- 战斗记录保存

## 角色属性系统

### 基础属性
- **最大生命值** - 角色最大生命值
- **当前生命值** - 当前生命值
- **生命百分比** - 生命值百分比
- **生命恢复速度** - 每秒恢复量
- **最大能量值** - 最大能量值
- **当前能量值** - 当前能量值
- **能量恢复间隔** - 恢复1点能量所需时间
- **攻击力** - 攻击加成
- **防御力** - 防御加成

### 扩展属性
- **能量消耗降低** - 使用卡牌时能量消耗减少
- **额外抽卡概率** - 额外抽卡几率

## 卡牌系统

### 卡牌类型
- **攻击牌** - 所有可以造成直接伤害的卡牌
- **技能牌** - 不会造成直接伤害的卡牌
- **能力牌** - 一次性生效，提升角色某种能力
- **特殊牌** - 异常卡，比如抽到时掉血

### 牌堆管理
- **抽牌堆** - 待抽取的卡牌
- **手牌** - 当前可使用的卡牌
- **弃牌堆** - 已使用或丢弃的卡牌
- **消耗堆** - 被消耗的卡牌（通常不再循环）

### 卡牌状态
- **正常状态** - 可正常使用
- **燃烧状态** - 10秒后自动销毁
- **消耗状态** - 使用后进入消耗堆
- **固有状态** - 开局必定在手牌中

## 效果系统集成

战斗系统与效果系统紧密集成：

```gdscript
# 添加效果
character.add_effect(effect)

# 移除效果
character.remove_effect(effect_id)

# 检查效果
if character.has_effect("fragile"):
    # 处理脆弱状态
    pass
```

## 数值平衡系统

### 基础数值标准
- **标准对局时长**: 300秒
- **能量转化率**: 1能量 = 3伤害
- **标准生命值**: 180
- **能量恢复间隔**: 5秒/1点
- **抽卡间隔**: 10秒/1张
- **平均卡牌费用**: 2费

### 品质修正系统
| 品质 | 修正系数 | 说明 |
|------|---------|------|
| 诅咒 | 0% | 负面效果 |
| 普通 | 0% | 基础强度 |
| 稀有 | 10% | 略强于普通 |
| 史诗 | 20% | 明显强于普通 |
| 传说 | 30% | 最强品质 |

### 费用标准伤害
| 费用 | 标准伤害 | 修正系数 |
|------|---------|---------|
| 0 | 0 | 0 |
| 1 | 2 | -1 |
| 2 | 6 | 0 |
| 3 | 10 | 1 |
| 4 | 14 | 2 |
| 5 | 18 | 3 |

## 事件系统

### 战斗事件
- `battle_started` - 战斗开始
- `battle_ended(winner)` - 战斗结束
- `turn_started(character)` - 回合开始
- `turn_ended(character)` - 回合结束
- `card_used(card, user, target)` - 卡牌使用
- `damage_dealt(attacker, target, damage)` - 造成伤害
- `character_died(character)` - 角色死亡

### 使用示例

```gdscript
func _on_battle_started():
    print("战斗开始!")

func _on_card_used(card, user, target):
    print(user.name + " 使用 " + card.name + " 攻击 " + target.name)

func _on_damage_dealt(attacker, target, damage):
    print(attacker.name + " 对 " + target.name + " 造成 " + str(damage) + " 点伤害")
```

## 扩展性设计

### 新职业支持
- 职业特性系统
- 职业专属卡牌池
- 职业专属Buff效果

### 新机制扩展
- 效果词缀扩展接口
- Buff状态扩展接口
- 卡牌类型扩展接口

### 平衡性调整
- 数值参数配置化
- 实时平衡调整接口
- 数据统计和分析系统

## 性能优化

### 计算优化
- 缓存计算结果
- 批量更新机制
- 延迟计算策略

### 内存优化
- 对象池管理
- 资源复用机制
- 内存泄漏检测

## 测试

运行测试示例：

```gdscript
var example = preload("res://scripts/game/battle/BattleExample.gd").new()
example.run_all_tests()
```

## 注意事项

1. **配置驱动**: 所有硬编码数值都通过 `gamevar.csv` 配置
2. **事件驱动**: 使用信号系统进行解耦
3. **类型安全**: 使用强类型定义确保代码质量
4. **模块化**: 各系统独立，便于维护和扩展
5. **性能考虑**: 避免频繁的对象创建和销毁

## 后续开发

1. **AI系统**: 完善AI决策逻辑
2. **网络同步**: 添加多人对战支持
3. **UI系统**: 创建战斗界面
4. **音效系统**: 添加战斗音效
5. **动画系统**: 添加战斗动画 