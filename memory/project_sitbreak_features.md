---
name: SitBreak 功能清单与架构决策
description: 记录 SitBreak macOS 应用的全部已实现功能、技术架构、设计决策和迭代历史，防止后续迭代丢失上下文
type: project
originSessionId: ba6bd8ba-a127-4220-9d34-76d238abd209
---
## 功能清单（已上线）

### 核心提醒
- **久坐提醒**：工作间隔 5-120 分钟可调（默认 45 分钟）
- **喝水提醒**：提醒间隔 5-120 分钟可调（默认 30 分钟）
- **两项完全独立**：各自有独立的开关、间隔、状态

### 休息周期（久坐专属）
- 工作倒计时结束 → 弹出强制顶层窗口 + 自动开始休息倒计时
- 休息时长 1-30 分钟可调（默认 5 分钟）
- 休息倒计时结束 → 自动关闭弹窗并开启下一轮工作周期
- 弹窗显示橙色「休息倒计时 MM:SS」实时倒计时

### 喝水量（喝水专属）
- 每次饮水量 50-500ml 可调（默认 200ml，步长 50ml）
- 弹窗显示青色「建议饮水量 XXXml」

### 状态管理
- 工作中 / 休息中 / 已暂停 三种状态
- 统一控制：底部「重置」和「暂停/继续」按钮控制两项
- 合盖睡眠自动暂停，开盖自动恢复
- 设置持久化（UserDefaults + JSON）

### 通知方式
- **强制顶层弹窗**（非系统通知）：NSPanel + level = .screenSaver
- 弹窗居中、跨所有桌面空间、不可被遮挡
- 播放系统提示音（Glass）

### UI 风格
- 苹果液态玻璃风格：.ultraThinMaterial + 白色细边框
- Apple Watch 风格环形进度条：渐变色、粗线条、圆角线帽、进度头部发光光点
- 菜单栏只显示图标 + "SitBreak"（无倒计时）
- 设置面板内嵌于 MenuBarExtra 窗口内（非 sheet，避免被关闭）

## 技术架构

- **Swift 6.0 + SwiftUI + AppKit**
- **MenuBarExtra** 应用类型，不占用 Dock
- **arm64 原生**，macOS 15.0+
- 数据持久化：`TimerState` Codable → UserDefaults

## 文件结构
```
SitBreak/
├── SitBreakApp.swift
├── AppDelegate.swift
├── Models/
│   ├── ReminderType.swift
│   └── TimerState.swift
├── Managers/
│   ├── ReminderManager.swift
│   └── AlertWindowManager.swift
└── Views/
    ├── MenuBarView.swift
    ├── SettingsView.swift
    ├── TimerRingView.swift
    └── LiquidGlassCard.swift
```

## 关键架构决策

**Why:** MenuBarExtra 的 `.sheet` 在 Toggle/Stepper 交互时会触发窗口焦点变化导致窗口关闭
**How to apply:** 设置面板直接嵌入 MenuBarView 内部条件渲染，不使用 `.sheet`

**Why:** 系统通知容易被用户忽略或关闭，失去提醒意义
**How to apply:** 使用 NSPanel + screenSaver level 强制弹窗，必须用户交互才能关闭

**Why:** 久坐提醒需要完整的「工作→休息→下一轮」周期，而不是单次提醒
**How to apply:** TimerState 引入 `isResting` / `restInterval` / `restRemaining`，弹窗休息时自动倒计时

## 迭代历史

- **v1.0 基础版**：MenuBarExtra + 双提醒 + 系统通知 + 设置面板
- **v1.1 弹窗版**：系统通知改为强制 NSPanel 弹窗，修复 SettingsView @EnvironmentObject 闪退
- **v1.2 交互优化版**：去掉菜单栏倒计时，设置面板内嵌化，去掉单独控制按钮
- **v1.3 完整周期版**：Apple Watch 风格环形图，新增休息时长/喝水量设置，弹窗增加倒计时/饮水量显示，自动休息周期
