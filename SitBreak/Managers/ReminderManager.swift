import Foundation
import AppKit

@MainActor
class ReminderManager: ObservableObject {
    static let shared = ReminderManager()

    @Published var sitBreakState: TimerState
    @Published var waterState: TimerState

    private var timer: Timer?

    init() {
        sitBreakState = TimerState(
            interval: ReminderType.sitBreak.defaultInterval,
            restInterval: ReminderType.sitBreak.defaultRestInterval
        )
        waterState = TimerState(
            interval: ReminderType.water.defaultInterval,
            waterAmount: ReminderType.water.defaultWaterAmount
        )

        loadSettings()
        startTimer()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSleep),
            name: .init("SitBreakWillSleep"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWake),
            name: .init("SitBreakDidWake"),
            object: nil
        )
    }

    func reset(_ type: ReminderType) {
        switch type {
        case .sitBreak:
            sitBreakState.reset()
        case .water:
            waterState.reset()
        }
        saveSettings()
    }

    func togglePause(_ type: ReminderType) {
        switch type {
        case .sitBreak:
            if sitBreakState.isPaused {
                sitBreakState.resume()
            } else {
                sitBreakState.pause()
            }
        case .water:
            if waterState.isPaused {
                waterState.resume()
            } else {
                waterState.pause()
            }
        }
        saveSettings()
    }

    func updateInterval(_ type: ReminderType, minutes: Int) {
        switch type {
        case .sitBreak:
            sitBreakState.updateInterval(TimeInterval(minutes * 60))
        case .water:
            waterState.updateInterval(TimeInterval(minutes * 60))
        }
        saveSettings()
    }

    func updateRestInterval(_ type: ReminderType, minutes: Int) {
        switch type {
        case .sitBreak:
            sitBreakState.updateRestInterval(TimeInterval(minutes * 60))
        case .water:
            break
        }
        saveSettings()
    }

    func updateWaterAmount(_ type: ReminderType, amount: Int) {
        switch type {
        case .sitBreak:
            break
        case .water:
            waterState.updateWaterAmount(amount)
        }
        saveSettings()
    }

    func toggleActive(_ type: ReminderType) {
        switch type {
        case .sitBreak:
            sitBreakState.isActive.toggle()
            if sitBreakState.isActive { sitBreakState.reset() }
        case .water:
            waterState.isActive.toggle()
            if waterState.isActive { waterState.reset() }
        }
        saveSettings()
    }

    func pauseAllOnSleep() {
        if !sitBreakState.isPaused { sitBreakState.pause() }
        if !waterState.isPaused { waterState.pause() }
    }

    func resumeAllOnWake() {
        if sitBreakState.isActive { sitBreakState.resume() }
        if waterState.isActive { waterState.resume() }
    }

    @objc private func handleSleep() {
        pauseAllOnSleep()
    }

    @objc private func handleWake() {
        resumeAllOnWake()
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        sitBreakState.tick()
        waterState.tick()

        checkAndNotify(.sitBreak)
        checkAndNotify(.water)
    }

    private func checkAndNotify(_ type: ReminderType) {
        let state: TimerState
        switch type {
        case .sitBreak: state = sitBreakState
        case .water: state = waterState
        }

        guard state.isActive && !state.isPaused else { return }

        if state.isResting {
            // 休息倒计时结束，自动开始下一轮工作
            if state.restRemaining <= 0 {
                switch type {
                case .sitBreak:
                    sitBreakState.finishRest()
                    saveSettings()
                case .water:
                    break
                }
            }
            return
        }

        // 工作倒计时结束，显示弹窗
        guard state.remaining <= 0 else { return }

        switch type {
        case .sitBreak:
            sitBreakState.startRest()
            AlertWindowManager.shared.showReminder(
                type: type,
                restDuration: sitBreakState.restInterval,
                onDismiss: { [weak self] in
                    // 弹窗关闭后不结束休息，休息倒计时继续运行
                    self?.saveSettings()
                }
            )
        case .water:
            waterState.pause()
            AlertWindowManager.shared.showReminder(
                type: type,
                waterAmount: waterState.waterAmount,
                onDismiss: { [weak self] in
                    self?.waterState.reset()
                    self?.saveSettings()
                }
            )
        }

        saveSettings()
    }

    private func saveSettings() {
        let defaults = UserDefaults.standard
        if let sitData = try? JSONEncoder().encode(sitBreakState) {
            defaults.set(sitData, forKey: "sitBreakState")
        }
        if let waterData = try? JSONEncoder().encode(waterState) {
            defaults.set(waterData, forKey: "waterState")
        }
    }

    private func loadSettings() {
        let defaults = UserDefaults.standard
        if let sitData = defaults.data(forKey: "sitBreakState"),
           let state = try? JSONDecoder().decode(TimerState.self, from: sitData) {
            sitBreakState = state
        }
        if let waterData = defaults.data(forKey: "waterState"),
           let state = try? JSONDecoder().decode(TimerState.self, from: waterData) {
            waterState = state
        }
    }
}
