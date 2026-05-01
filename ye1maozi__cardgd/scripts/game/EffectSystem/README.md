# 效果系统 (EffectSystem)

## 概述

这是一个为Godot卡牌对战游戏设计的高度可配置效果系统，支持通过CSV配置文件定义各种效果，包括词缀效果、状态效果、触发效果等。

## 系统架构

### 核心组件

1. **Effect.gd** - 效果基础类
   - 定义所有效果的基础接口
   - 支持即时、持续、触发、状态、词缀等效果类型

2. **EffectContext.gd** - 效果上下文
   - 传递效果执行时的上下文信息
   - 包含来源、目标、卡牌、战斗管理器等

3. **EffectConfig.gd** - 效果配置
   - 定义效果的配置参数
   - 支持参数、触发条件、效果逻辑、移除条件等

4. **EffectManager.gd** - 效果管理器
   - 管理所有活跃效果
   - 处理效果添加、移除、更新、触发等

5. **EffectFactory.gd** - 效果工厂
   - 根据配置创建不同类型的效果实例
   - 支持插件式扩展

6. **LogicEngine.gd** - 逻辑引擎
   - 执行效果逻辑
   - 支持各种动作处理器

7. **CSVConfigParser.gd** - CSV配置解析器
   - 解析CSV格式的效果配置文件
   - 支持复杂数据结构的JSON嵌入

## 配置文件

### effects.csv - 效果配置

包含所有效果词缀和状态效果的配置，格式如下：

```csv
id,name,type,priority,duration,max_stacks,description,parameters,triggers,logic,remove_conditions,conflicts
```

**字段说明：**
- `id`: 效果唯一标识
- `name`: 效果名称
- `type`: 效果类型 (instant/duration/trigger/status/keyword)
- `priority`: 优先级
- `duration`: 持续时间 (-1表示永久)
- `max_stacks`: 最大叠加层数
- `description`: 效果描述
- `parameters`: 效果参数 (JSON格式)
- `triggers`: 触发条件 (JSON格式)
- `logic`: 效果逻辑 (JSON格式)
- `remove_conditions`: 移除条件 (JSON格式)
- `conflicts`: 冲突规则 (JSON格式)

### cards.csv - 卡牌配置

包含所有卡牌的配置，格式如下：

```csv
id,name,type,class,archetype,rarity,cost,cast_time,description,effects,keywords,parameters
```

**字段说明：**
- `id`: 卡牌唯一标识
- `name`: 卡牌名称
- `type`: 卡牌类型 (attack/skill/ability/status)
- `class`: 职业 (warrior/mage/rogue等)
- `archetype`: 流派 (weapon/defense/berserker等)
- `rarity`: 稀有度 (white/blue/purple/orange/gray)
- `cost`: 费用
- `cast_time`: 施法时间
- `description`: 卡牌描述
- `effects`: 卡牌效果 (JSON格式)
- `keywords`: 卡牌词缀 (JSON格式)
- `parameters`: 卡牌参数 (JSON格式)

## 效果类型

### 1. 词缀效果 (Keyword)
- **流血**: 每次使用卡牌造成固定伤害
- **中毒**: 叠加层数伤害，层数递减
- **铁块**: 抵挡指定次数伤害
- **力场**: 无视指定数值以下攻击
- **抉择**: 从两种效果中选择一种
- **镜像**: 复制卡牌到手牌
- **检索**: 搜索抽牌堆选择卡牌
- **拾荒**: 从消耗堆拾取卡牌
- **复制**: 复制卡牌到手牌
- **固有**: 开局必定在手牌
- **生成**: 生成随机卡牌

### 2. 状态效果 (Status)
- **潜行**: 隐身状态，无法被指定为目标
- **透支**: 能量需要先还债
- **缴械**: 无法使用攻击卡
- **沉默**: 无法使用技能卡
- **无双**: 接下来卡牌使用两次
- **燃烧**: 10秒后未使用则销毁
- **混乱**: 抽到卡牌费用随机
- **流放**: 最左最右卡牌有额外效果
- **减速**: 延长抽卡时间
- **迟缓**: 延长回蓝时间

### 3. Buff状态
- **士气**: 攻击牌额外攻击加成
- **猛击**: 猛击牌伤害提升
- **战斗姿态**: 提升攻击力
- **防御姿态**: 提升防御力
- **以逸待劳**: 进入防御姿态抽卡
- **士气高昂**: 进入战斗姿态攻击加成
- **基础训练**: 打击牌伤害增加
- **荆棘**: 反弹伤害
- **脆弱**: 受到伤害翻倍

## 使用方法

### 1. 初始化效果系统

```gdscript
# 在战斗场景中初始化
var effect_manager = EffectManager.new()
add_child(effect_manager)
```

### 2. 添加效果

```gdscript
# 获取效果配置
var effect_config = effect_manager.get_effect_config("bleed")

# 创建效果上下文
var context = EffectContext.new(source, target, card, combat_manager)

# 添加效果
effect_manager.add_effect(target.id, effect_config, context)
```

### 3. 触发效果

```gdscript
# 触发指定类型的效果
effect_manager.trigger_effects("on_card_use", context)
```

### 4. 更新效果

```gdscript
# 在_process中更新效果
func _process(delta):
    effect_manager.update_effects(delta)
```

## 扩展性

### 1. 添加新效果类型

1. 创建新的效果类继承自Effect
2. 在EffectFactory中注册新的创建器
3. 在LogicEngine中添加相应的动作处理器

### 2. 添加新动作处理器

```gdscript
class CustomActionHandler:
    extends ActionHandler
    
    func execute(parameters: Dictionary, context: EffectContext) -> void:
        # 实现自定义动作逻辑
        pass

# 在LogicEngine中注册
logic_engine.register_handler("custom_action", CustomActionHandler.new())
```

### 3. 插件系统

系统支持插件式扩展，可以通过实现EffectPlugin接口来添加自定义效果和动作。

## 性能优化

1. **效果缓存**: 缓存常用效果实例
2. **批量更新**: 批量处理效果更新
3. **对象池**: 重用效果对象
4. **条件检查**: 优化触发条件检查

## 测试

系统包含完整的测试框架，支持：
- 单元测试
- 集成测试
- 性能测试

## 注意事项

1. 所有配置文件使用UTF-8编码
2. CSV文件中的JSON字符串需要正确转义
3. 效果ID必须唯一
4. 注意效果的优先级和冲突规则
5. 合理设置效果的持续时间和叠加层数

## 示例

参考 `data/effects.csv` 和 `data/cards.csv` 文件中的配置示例。 