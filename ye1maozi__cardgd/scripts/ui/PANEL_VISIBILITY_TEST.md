# 面板可见性测试说明

## 问题描述

敌方信息面板的显示/隐藏功能没有正常工作，按2键时打印了状态变化，但面板实际没有显示或隐藏。

## 调试步骤

### 1. 启动游戏并测试
1. 启动游戏，进入战斗场景
2. 按 `0` 键查看所有面板的调试状态
3. 按 `2` 键测试敌方信息面板的显示/隐藏
4. 观察控制台输出的调试信息

### 2. 检查调试信息
控制台应该输出类似以下信息：
```
=== 面板状态调试 ===
game_info_panel: 已加载
  - visible: true
enemy_info_panel: 已加载
  - visible: true
  - parent: EnemyInfoPanelContainer
battle_info_panel: 已加载
  - visible: true
hand_panel: 已加载
  - visible: true
player_info_panel: 已加载
  - visible: true
==================

敌方信息面板: 显示 -> 隐藏
面板状态: visible=false, parent_visible=true
```

### 3. 可能的问题原因

#### 3.1 面板未正确加载
- 检查 `enemy_info_panel` 是否为 `null`
- 检查加载函数是否正常执行

#### 3.2 父容器影响可见性
- 检查 `EnemyInfoPanelContainer` 的 `visible` 属性
- 如果父容器被隐藏，子面板也会被隐藏

#### 3.3 场景文件问题
- 检查 `CharacterInfoPanel.tscn` 是否正确
- 检查脚本是否正确附加

#### 3.4 布局问题
- 检查面板的位置和大小是否正确
- 检查是否被其他元素遮挡

### 4. 修复建议

#### 4.1 如果面板未加载
```gdscript
# 在 _ready() 函数中添加延迟检查
func _ready():
	setup_battle_ui()
	connect_signals()
	load_dynamic_ui()
	start_game_timer()
	
	# 延迟检查面板状态
	await get_tree().process_frame
	debug_panel_status()
```

#### 4.2 如果父容器影响可见性
```gdscript
# 确保父容器可见
func load_enemy_info_panel():
	if EnemyInfoPanelScene:
		enemy_info_panel = EnemyInfoPanelScene.instantiate()
		if enemy_info_panel:
			enemy_info_panel_container.add_child(enemy_info_panel)
			enemy_info_panel_container.visible = true  # 确保父容器可见
			enemy_info_panel.visible = true
			print("✅ EnemyInfoPanel 加载成功，visible=%s" % enemy_info_panel.visible)
```

#### 4.3 如果布局问题
```gdscript
# 检查面板的rect属性
func debug_panel_status():
	if enemy_info_panel:
		print("  - rect: %s" % enemy_info_panel.get_rect())
		print("  - global_position: %s" % enemy_info_panel.global_position)
```

### 5. 测试快捷键

- **0键**: 调试面板状态
- **1键**: 显示/隐藏游戏信息面板
- **2键**: 显示/隐藏敌方信息面板
- **3键**: 显示/隐藏战斗信息面板
- **4键**: 显示/隐藏手牌面板
- **5键**: 显示/隐藏玩家信息面板

### 6. 预期结果

按2键时，敌方信息面板应该：
1. 在控制台输出状态变化信息
2. 实际在屏幕上显示或隐藏
3. 父容器保持可见状态

如果面板仍然没有变化，请检查：
1. 面板是否正确加载到场景中
2. 父容器的可见性状态
3. 面板的位置和大小设置
4. 是否有其他脚本影响面板的可见性 