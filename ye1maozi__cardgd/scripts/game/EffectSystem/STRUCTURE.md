# EffectSystem 项目结构

## 目录结构

### scripts/game/EffectSystem/
包含所有效果系统的脚本文件：

#### 核心类
- `Effect.gd` - 效果基类
- `EffectContext.gd` - 效果上下文
- `EffectManager.gd` - 效果管理器
- `EffectFactory.gd` - 效果工厂
- `LogicEngine.gd` - 逻辑引擎

#### 游戏实体类
- `Character.gd` - 角色类
- `Card.gd` - 卡牌类
- `CombatManager.gd` - 战斗管理器

#### 配置管理
- `CSVConfigParser.gd` - CSV配置解析器

#### 效果逻辑
- `EffectLogic.gd` - 效果逻辑类

#### 示例和文档
- `Example.gd` - 使用示例
- `README.md` - 系统说明文档

#### Effects/ 子目录
包含各种效果类型的具体实现：
- `InstantEffect.gd` - 即时效果
- `DurationEffect.gd` - 持续效果
- `TriggerEffect.gd` - 触发效果
- `StatusEffect.gd` - 状态效果
- `KeywordEffect.gd` - 词缀效果

### scripts/game/data/
包含所有配置相关的类：

#### 配置类
- `ConfigManager.gd` - 配置管理器
- `EffectConfig.gd` - 效果配置类
- `EffectParameter.gd` - 效果参数类
- `TriggerCondition.gd` - 触发条件类
- `RemoveCondition.gd` - 移除条件类
- `EffectLogicConfig.gd` - 效果逻辑配置类

### data/
包含所有数据文件：

#### 数据文件
- `effects.csv` - 效果配置数据
- `cards.csv` - 卡牌配置数据
- `characters.csv` - 角色配置数据

## 使用说明

### 访问配置类
在脚本中需要使用配置类时，通过ConfigManager访问：

```gdscript
# 创建效果配置
var config = ConfigManager.get_effect_config()

# 创建效果参数
var param = ConfigManager.get_effect_parameter("damage", "number", 10)

# 创建触发条件
var trigger = ConfigManager.get_trigger_condition("on_attack", "target.health > 0")

# 创建移除条件
var remove_cond = ConfigManager.get_remove_condition("on_turn_end", "duration <= 0")

# 创建效果逻辑配置
var logic = ConfigManager.get_effect_logic_config("on_gain", "damage", {"amount": 5})
```

### 加载配置数据
使用CSVConfigParser加载CSV配置文件：

```gdscript
var parser = CSVConfigParser.new()
var rows = parser.load_csv_file("res://data/effects.csv")

for row in rows:
    var config = parser.parse_effect_config(row)
    # 使用配置创建效果
    var effect = effect_factory.create_effect(config)
```

## 迁移说明

原EffectSystem目录中的文件已按以下规则重新组织：

1. **脚本文件** → `scripts/game/EffectSystem/`
2. **配置类** → `scripts/game/data/`
3. **数据文件** → `data/`（保持原有位置）

所有对配置类的引用现在通过ConfigManager进行，确保代码的一致性和可维护性。 