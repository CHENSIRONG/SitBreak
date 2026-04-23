# SitBreak - 久坐/喝水提醒 macOS 应用

## 项目定位
Menu Bar 原生 macOS 应用，Apple Silicon 原生适配（arm64），帮助用户定时起身活动和喝水。

## 技术栈
- Swift 6.0
- SwiftUI
- macOS 15.0+
- AppKit（NSPanel 强制弹窗）

## 架构
- **App 类型**: Menu Bar Extra（`MenuBarExtra`），不占用 Dock
- **窗口**: 菜单栏弹出面板 + 强制顶层提醒弹窗（NSPanel，level = .screenSaver）
- **数据持久化**: `UserDefaults` + `JSONEncoder`

## 设计风格
- 苹果 Liquid Glass（液态玻璃）风格
- `.ultraThinMaterial` + 折射光晕 + 柔和圆角
- 色彩：系统强调色 + 中性灰，不使用高饱和配色

## 文件结构
```
SitBreak/
├── SitBreakApp.swift              # App 入口，MenuBarExtra 声明
├── AppDelegate.swift              # 应用生命周期、睡眠/唤醒监听
├── Models/
│   ├── ReminderType.swift         # 提醒类型枚举
│   └── TimerState.swift           # 计时器状态
├── Managers/
│   ├── ReminderManager.swift      # 核心计时与状态管理
│   └── AlertWindowManager.swift   # 强制顶层弹窗管理
├── Views/
│   ├── MenuBarView.swift          # 菜单栏弹出面板（主交互）
│   ├── SettingsView.swift         # 设置面板
│   ├── LiquidGlassCard.swift      # 液态玻璃卡片组件
│   └── TimerRingView.swift        # 环形进度条
└── Assets.xcassets/
```

## 功能规格
- 两种独立提醒：久坐（默认45min）、喝水（默认30min）
- 每项可独立开关、调整间隔（5min-120min）
- 菜单栏图标显示最近一条提醒的剩余时间
- 点击菜单栏：弹出液态玻璃面板，显示两个倒计时环
- 支持"立即重置"和"暂停/继续"
- **强制顶层弹窗提醒**：时间到后弹出不可忽略的 NSPanel（level = .screenSaver），居中显示，播放提示音

## 测试验证规则
每次修改后、运行前必须执行以下验证：

1. **编译零错误**：`xcodebuild -project SitBreak.xcodeproj -scheme SitBreak -destination 'platform=macOS' build`
   - 必须 `BUILD SUCCEEDED`，无 error、无 warning（AppIntents 提示除外）

2. **设置面板交互测试**：
   - 点击菜单栏图标打开面板
   - 点击齿轮打开设置
   - 点击「久坐提醒」开关：不应闪退，状态正确切换
   - 点击「喝水提醒」开关：不应闪退，状态正确切换
   - 调整 Stepper 间隔：不应闪退，数值正确变化，计时器重置
   - 点击「完成」关闭设置

3. **弹窗提醒测试**（可临时调低间隔到 1 分钟验证）：
   - 时间到后必须弹出居中顶层窗口
   - 窗口必须置顶，不可被其他应用遮挡
   - 点击「我知道了」后窗口关闭，计时器重置

4. **状态持久化测试**：
   - 修改设置后退出应用（Cmd+Q 或点击退出）
   - 重新打开应用，设置应保持一致

5. **睡眠/唤醒测试**：
   - 合盖后计时器自动暂停
   - 开盖后计时器自动恢复
