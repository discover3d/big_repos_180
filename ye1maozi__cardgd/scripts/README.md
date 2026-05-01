# 卡牌游戏框架完整文档

## 概述

这是一个完整的Godot卡牌游戏框架，包含UI框架、资源管理系统、战斗系统、效果系统等核心模块。框架采用模块化设计，易于扩展和维护。

## 项目结构

```
scripts/
├── framework/        # 框架核心
│   ├── UIBase.gd     # UI基础类
│   ├── UIManager.gd  # UI管理器
│   ├── ResourceManager.gd  # 资源管理器
│   ├── AudioManager.gd     # 音频管理器
│   └── README.md     # 框架文档
├── ui/               # UI组件
│   ├── CardUI.gd     # 卡牌UI组件
│   ├── BattleUI.gd   # 战斗UI界面
│   ├── Example.gd    # 使用示例
│   └── README.md     # UI框架文档
├── game/             # 游戏逻辑
│   ├── data/         # 数据管理
│   │   ├── ConfigManager.gd    # 配置管理器
│   │   ├── CSVConfigParser.gd  # CSV配置解析器
│   │   ├── GameVarManager.gd   # 游戏变量管理器
│   │   └── ...                 # 其他数据类
│   ├── EffectSystem/ # 效果系统
│   │   ├── Effect.gd     # 效果基类
│   │   ├── EffectManager.gd    # 效果管理器
│   │   ├── Effects/      # 具体效果实现
│   │   └── ...           # 其他效果系统文件
│   ├── battle/        # 战斗系统
│   │   ├── BattleManager.gd    # 战斗管理器
│   │   ├── BattleCharacter.gd  # 战斗角色
│   │   ├── CardSystem.gd       # 卡牌系统
│   │   └── ...                 # 其他战斗系统文件
│   └── README.md      # 游戏逻辑文档
└── README.md          # 本文件
```

## 核心模块

### 1. UI框架 (`framework/` + `ui/`)

提供完整的用户界面管理系统：

#### UIBase.gd - UI基础类
所有UI组件的基类，提供通用的UI功能：
- **动画系统**: 淡入淡出、缩放动画
- **状态管理**: 隐藏、可见、动画中状态
- **信号系统**: UI显示/隐藏事件

```gdscript
# 使用示例
extends UIBase

func _ready():
    # 显示UI（带动画）
    show_ui(true)
    
    # 隐藏UI（无动画）
    hide_ui(false)
```

#### UIManager.gd - UI管理器
单例模式的UI管理器，负责管理所有UI界面：
- **UI注册**: 注册UI场景和层级
- **UI显示/隐藏**: 统一管理UI的显示和隐藏
- **层级管理**: 支持多个UI层级（背景、主界面、覆盖层等）
- **焦点管理**: 管理UI焦点切换

```gdscript
# 使用示例
var ui_manager = UIManager.get_instance()

# 注册UI
ui_manager.register_ui("battle_ui", battle_scene, UIManager.UILayer.MAIN)

# 显示UI
ui_manager.show_ui("battle_ui", true, {"player_health": 100})

# 隐藏UI
ui_manager.hide_ui("battle_ui", true)
```

#### CardUI.gd - 卡牌UI组件
专门用于显示卡牌的UI组件：
- **卡牌状态**: 正常、高亮、选中、禁用
- **交互事件**: 鼠标悬停、点击事件
- **动画效果**: 抽牌、出牌、弃牌动画

```gdscript
# 使用示例
var card_ui = CardUI.new()
card_ui.set_card_data({
    "name": "火球术",
    "cost": 3,
    "description": "造成3点伤害"
})

# 连接信号
card_ui.card_clicked.connect(_on_card_clicked)
```

#### BattleUI.gd - 战斗UI界面
战斗场景的主UI界面：
- **战斗信息显示**: 生命值、法力值、回合数
- **手牌管理**: 玩家和敌人的手牌显示
- **战斗日志**: 实时显示战斗信息
- **交互控制**: 结束回合、出牌等操作

```gdscript
# 使用示例
var battle_ui = BattleUI.new()
battle_ui.set_battle_data({
    "player_health": 100,
    "player_current_mana": 5,
    "player_max_mana": 10,
    "current_turn": 1
})

# 更新手牌
battle_ui.update_hand_display(player_hand, enemy_hand)
```

**UI层级系统**:
UIManager支持5个UI层级：
1. **BACKGROUND (0)**: 背景层
2. **MAIN (1)**: 主界面层
3. **OVERLAY (2)**: 覆盖层
4. **MODAL (3)**: 模态对话框层
5. **TOOLTIP (4)**: 工具提示层

### 2. 资源管理系统 (`framework/`)

负责游戏资源的加载、缓存和管理：

#### ResourceManager.gd - 资源管理器
单例模式的资源管理器，负责所有游戏资源的加载和缓存：
- **资源缓存**: 自动缓存已加载的资源
- **异步加载**: 支持异步资源加载
- **路径管理**: 统一的资源路径管理
- **内存管理**: 资源使用情况监控

```gdscript
# 使用示例
var resource_manager = ResourceManager.get_instance()

# 加载纹理
var texture = resource_manager.load_texture("res://resource/textures/card.png")

# 异步加载资源
resource_manager.load_resource_async("res://resource/audio/music.ogg", _on_resource_loaded)

func _on_resource_loaded(resource):
    if resource:
        print("资源加载成功")
```

#### AudioManager.gd - 音频管理器
专门管理游戏音频的播放和控制：
- **多声道支持**: 音乐、音效、语音独立控制
- **音量管理**: 主音量、音乐音量、音效音量、语音音量
- **淡入淡出**: 音乐淡入淡出效果
- **配置持久化**: 音频设置自动保存

```gdscript
# 使用示例
var audio_manager = AudioManager.get_instance()

# 初始化音频管理器
audio_manager.initialize()

# 播放音乐
audio_manager.play_music("res://resource/audio/battle_music.ogg", true)

# 播放音效
audio_manager.play_sfx("res://resource/audio/card_play.wav")

# 设置音量
audio_manager.set_master_volume(0.8)
audio_manager.set_music_volume(0.6)
```

**资源类型**:
ResourceManager支持以下资源类型：
1. **TEXTURE**: 纹理资源（PNG、JPG等）
2. **AUDIO**: 音频资源（OGG、WAV等）
3. **SCENE**: 场景资源（TSCN文件）
4. **DATA**: 数据文件（CSV、JSON等）

### 3. 数据管理系统 (`game/data/`)

管理游戏配置和数据：

- **ConfigManager.gd**: 配置管理器，提供单例模式访问
- **CSVConfigParser.gd**: CSV配置文件解析器
- **GameVarManager.gd**: 游戏变量管理器

**特性**:
- 单例模式确保数据一致性
- CSV数据解析
- 游戏变量管理
- 配置热重载支持

### 4. 效果系统 (`game/EffectSystem/`)

处理卡牌效果和游戏机制：

- **Effect.gd**: 效果基类
- **EffectManager.gd**: 效果管理器
- **Effects/**: 具体效果实现（即时效果、持续效果、触发效果等）

**特性**:
- 模块化效果系统
- 效果链式执行
- 条件触发机制
- 效果参数化

### 5. 战斗系统 (`game/battle/`)

处理战斗逻辑和流程：

- **BattleManager.gd**: 战斗管理器
- **BattleCharacter.gd**: 战斗角色
- **CardSystem.gd**: 卡牌系统

**特性**:
- 回合制战斗
- 卡牌出牌机制
- 角色状态管理
- 战斗流程控制

## 快速开始

### 1. 初始化框架

```gdscript
# 在游戏启动时初始化所有管理器
func _ready():
    # 初始化UI管理器
    var ui_manager = UIManager.get_instance()
    
    # 初始化资源管理器
    var resource_manager = ResourceManager.get_instance()
    resource_manager.set_resource_path("textures", "res://resource/textures/")
    resource_manager.set_resource_path("audio", "res://resource/audio/")
    
    # 初始化音频管理器
    var audio_manager = AudioManager.get_instance()
    audio_manager.initialize()
    
    # 初始化配置管理器
    var config_manager = ConfigManager.get_instance()
```

### 2. 创建UI界面

```gdscript
# 注册UI
ui_manager.register_ui("main_menu", main_menu_scene, UIManager.UILayer.MAIN)
ui_manager.register_ui("battle_ui", battle_scene, UIManager.UILayer.MAIN)

# 显示UI
ui_manager.show_ui("main_menu", true, {"title": "卡牌游戏"})
```

### 3. 加载资源

```gdscript
# 加载纹理
var texture = resource_manager.load_texture("card.png")

# 加载音频
var audio = resource_manager.load_audio("music.ogg")

# 加载CSV数据
var card_data = resource_manager.load_csv_data("res://data/cards.csv")
```

### 4. 播放音频

```gdscript
# 播放背景音乐
audio_manager.play_music("battle_music.ogg", true)

# 播放音效
audio_manager.play_sfx("card_play.wav")

# 设置音量
audio_manager.set_master_volume(0.8)
```

## 详细使用指南

### UI框架使用流程

#### 1. 初始化UI管理器

```gdscript
# 在游戏启动时初始化
func _ready():
    var ui_manager = UIManager.get_instance()
    
    # 注册所有UI
    ui_manager.register_ui("main_menu", main_menu_scene, UIManager.UILayer.MAIN)
    ui_manager.register_ui("battle_ui", battle_scene, UIManager.UILayer.MAIN)
    ui_manager.register_ui("settings", settings_scene, UIManager.UILayer.MODAL)
```

#### 2. 显示UI界面

```gdscript
# 显示主菜单
ui_manager.show_ui("main_menu")

# 显示战斗界面并传递数据
ui_manager.show_ui("battle_ui", true, {
    "player_health": 100,
    "enemy_health": 80
})
```

#### 3. 处理UI事件

```gdscript
# 连接UI事件
ui_manager.ui_activated.connect(_on_ui_activated)
ui_manager.ui_deactivated.connect(_on_ui_deactivated)

func _on_ui_activated(ui_name: String):
    print("UI激活: ", ui_name)

func _on_ui_deactivated(ui_name: String):
    print("UI停用: ", ui_name)
```

### 资源管理系统使用流程

#### 1. 初始化资源管理器

```gdscript
# 在游戏启动时初始化
func _ready():
    var resource_manager = ResourceManager.get_instance()
    
    # 设置资源路径
    resource_manager.set_resource_path("textures", "res://resource/textures/")
    resource_manager.set_resource_path("audio", "res://resource/audio/")
    
    # 预加载常用资源
    resource_manager.preload_common_resources()
```

#### 2. 加载资源

```gdscript
# 同步加载
var texture = resource_manager.load_texture("card_background.png")
var audio = resource_manager.load_audio("button_click.wav")
var scene = resource_manager.load_scene("battle.tscn")

# 异步加载
resource_manager.load_resource_async("large_texture.png", _on_texture_loaded)

func _on_texture_loaded(texture):
    if texture:
        sprite.texture = texture
```

#### 3. 加载CSV数据

```gdscript
# 加载卡牌数据
var card_data = resource_manager.load_csv_data("res://data/cards.csv")

# 处理数据
for card in card_data:
    print("卡牌: ", card.name, " 费用: ", card.cost)
```

#### 4. 音频管理

```gdscript
# 初始化音频管理器
var audio_manager = AudioManager.get_instance()
audio_manager.initialize()

# 播放背景音乐
audio_manager.play_music("battle_music.ogg", true)

# 播放卡牌音效
audio_manager.play_sfx("card_play.wav")

# 调整音量
audio_manager.set_master_volume(0.8)
audio_manager.set_music_volume(0.6)
audio_manager.set_sfx_volume(1.0)
```

### 资源路径配置

默认的资源路径配置：

```gdscript
resource_paths = {
    "textures": "res://resource/textures/",
    "audio": "res://resource/audio/",
    "scenes": "res://scenes/",
    "data": "res://data/"
}
```

#### 自定义路径

```gdscript
# 设置自定义路径
resource_manager.set_resource_path("textures", "res://assets/images/")
resource_manager.set_resource_path("audio", "res://assets/sounds/")

# 获取完整路径
var texture_path = resource_manager.get_resource_path("card.png", ResourceManager.ResourceType.TEXTURE)
# 结果: "res://assets/images/card.png"
```

### 缓存管理

#### 缓存状态查询

```gdscript
# 获取缓存大小
var total_cache = resource_manager.get_cache_size()
var texture_cache = resource_manager.get_texture_cache_size()
var audio_cache = resource_manager.get_audio_cache_size()

# 获取内存使用情况
var memory_usage = resource_manager.get_memory_usage()
print("总缓存: ", memory_usage.total_cache_size)
```

#### 缓存清理

```gdscript
# 清理所有缓存
resource_manager.clear_cache()

# 清理特定类型缓存
resource_manager.clear_cache_by_type(ResourceManager.ResourceType.TEXTURE)
resource_manager.clear_cache_by_type(ResourceManager.ResourceType.AUDIO)
```

### 音频配置

#### 音频设置

AudioManager支持以下音频设置：

- **master_volume**: 主音量 (0.0 - 1.0)
- **music_volume**: 音乐音量 (0.0 - 1.0)
- **sfx_volume**: 音效音量 (0.0 - 1.0)
- **voice_volume**: 语音音量 (0.0 - 1.0)
- **music_enabled**: 音乐开关
- **sfx_enabled**: 音效开关
- **voice_enabled**: 语音开关

#### 配置持久化

音频配置会自动保存到 `user://audio_config.cfg`：

```gdscript
# 获取当前配置
var config = audio_manager.get_audio_config()

# 修改配置
audio_manager.set_master_volume(0.8)
audio_manager.set_music_enabled(false)
```

## 设计模式

### 1. 单例模式

多个管理器使用单例模式确保全局唯一实例：

```gdscript
# 获取管理器实例
var ui_manager = UIManager.get_instance()
var resource_manager = ResourceManager.get_instance()
var audio_manager = AudioManager.get_instance()
```

### 2. 观察者模式

使用信号系统实现组件间通信：

```gdscript
# 连接信号
ui_manager.ui_activated.connect(_on_ui_activated)
card_ui.card_clicked.connect(_on_card_clicked)

# 发送信号
ui_shown.emit()
card_clicked.emit(card_data)
```

### 3. 工厂模式

效果系统使用工厂模式创建效果实例：

```gdscript
# 创建效果
var effect = EffectFactory.create_effect("damage", {"amount": 5})
```

## 扩展指南

### 添加新的UI组件

1. 继承 `UIBase` 类
2. 重写 `setup_ui()` 和 `connect_signals()` 方法
3. 实现 `set_ui_data()` 方法处理数据
4. 在 `UIManager` 中注册

```gdscript
class_name CustomUI
extends UIBase

func setup_ui():
    # 设置UI元素
    pass

func connect_signals():
    # 连接信号
    pass

func set_ui_data(data: Dictionary):
    # 处理数据
    pass
```

### 添加新的效果类型

1. 在 `Effects/` 目录下创建新的效果类
2. 继承相应的效果基类
3. 实现效果逻辑
4. 在 `EffectFactory` 中注册

```gdscript
class_name CustomEffect
extends InstantEffect

func execute(context: EffectContext):
    # 实现效果逻辑
    pass
```

### 添加新的资源类型

1. 在 `ResourceManager` 中添加新的资源类型枚举
2. 实现相应的加载方法
3. 更新缓存管理

## 最佳实践

### 1. 资源管理

```gdscript
# 预加载重要资源
func preload_essential_resources():
    var essential_textures = [
        "ui/button_normal.png",
        "ui/button_pressed.png",
        "cards/card_background.png"
    ]
    
    for texture_path in essential_textures:
        resource_manager.load_texture(texture_path)

# 异步加载大型资源
func load_large_resources():
    var large_resources = [
        "backgrounds/forest.png",
        "audio/music.ogg"
    ]
    
    for resource_path in large_resources:
        resource_manager.load_resource_async(resource_path, _on_large_resource_loaded)
```

### 2. 音频管理

```gdscript
# 场景切换时的音频处理
func on_scene_changed(new_scene: String):
    match new_scene:
        "battle":
            audio_manager.play_music("battle_music.ogg", true)
        "menu":
            audio_manager.play_music("menu_music.ogg", true)
        _:
            audio_manager.stop_music()

# 音效播放
func play_card_sound(card_type: String):
    match card_type:
        "attack":
            audio_manager.play_sfx("attack.wav")
        "heal":
            audio_manager.play_sfx("heal.wav")
        "spell":
            audio_manager.play_sfx("spell.wav")
```

### 3. UI设计

- 合理使用UI层级
- 为UI切换添加动画效果
- 使用信号系统处理UI事件

### 4. 性能优化

```gdscript
# 定期清理缓存
func cleanup_cache():
    var memory_usage = resource_manager.get_memory_usage()
    
    if memory_usage.total_cache_size > 100:
        resource_manager.clear_cache_by_type(ResourceManager.ResourceType.TEXTURE)

# 场景卸载时清理
func _exit_tree():
    resource_manager.clear_cache()
    audio_manager.cleanup()
```

### 5. 代码组织

- 保持模块间的低耦合
- 使用清晰的命名规范
- 添加适当的注释和文档

## 测试

框架包含完整的测试示例：

```gdscript
# 运行测试
var example = preload("res://scripts/ui/Example.gd").new()
add_child(example)
example.run_tests()
```

## 错误处理

```gdscript
# 检查资源是否存在
if resource_manager.resource_exists("texture.png"):
    var texture = resource_manager.load_texture("texture.png")
else:
    print("资源不存在: texture.png")

# 处理加载失败
resource_manager.load_resource_async("missing.ogg", func(resource):
    if not resource:
        print("资源加载失败: missing.ogg")
)
```

## 注意事项

1. **内存管理**: 及时清理资源，避免内存泄漏
2. **错误处理**: 检查资源是否存在，处理加载失败
3. **线程安全**: 当前实现不是线程安全的
4. **版本兼容**: 确保Godot版本兼容性
5. **性能监控**: 定期检查内存使用情况
6. **资源路径**: 确保资源路径正确，使用相对路径
7. **异步加载**: 大型资源使用异步加载，避免卡顿
8. **缓存管理**: 及时清理不需要的缓存，避免内存泄漏
9. **音频配置**: 音频设置会自动保存，无需手动管理
10. **UI层级**: UI层级从低到高渲染，高层级会覆盖低层级
11. **模态UI**: 模态UI会阻止底层UI的交互
12. **动画处理**: 动画过程中避免重复触发动画

## 贡献指南

1. 遵循现有的代码风格
2. 添加适当的注释和文档
3. 确保新功能不会破坏现有功能
4. 添加相应的测试用例

## 许可证

本项目采用MIT许可证，详见LICENSE文件。 