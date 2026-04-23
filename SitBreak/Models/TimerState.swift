import Foundation
import SwiftUI

struct TimerState: Codable, Equatable {
    var isActive: Bool = true
    var isPaused: Bool = false
    var interval: TimeInterval
    var remaining: TimeInterval
    var lastReset: Date = Date()

    // 休息相关（久坐提醒）
    var isResting: Bool = false
    var restInterval: TimeInterval = 5 * 60
    var restRemaining: TimeInterval = 5 * 60

    // 喝水量（喝水提醒）
    var waterAmount: Int = 200

    init(interval: TimeInterval, restInterval: TimeInterval = 0, waterAmount: Int = 0) {
        self.interval = interval
        self.remaining = interval
        self.restInterval = restInterval
        self.restRemaining = restInterval
        self.waterAmount = waterAmount
    }

    mutating func tick() {
        guard isActive && !isPaused else { return }

        let elapsed = Date().timeIntervalSince(lastReset)

        if isResting {
            restRemaining = max(0, restInterval - elapsed)
        } else {
            remaining = max(0, interval - elapsed)
        }
    }

    mutating func startRest() {
        isResting = true
        restRemaining = restInterval
        lastReset = Date()
    }

    mutating func finishRest() {
        isResting = false
        remaining = interval
        lastReset = Date()
    }

    mutating func reset() {
        isResting = false
        remaining = interval
        restRemaining = restInterval
        lastReset = Date()
        isPaused = false
    }

    mutating func pause() {
        isPaused = true
    }

    mutating func resume() {
        isPaused = false
        lastReset = Date().addingTimeInterval(-(isResting ? restInterval - restRemaining : interval - remaining))
    }

    mutating func updateInterval(_ newInterval: TimeInterval) {
        interval = newInterval
        remaining = newInterval
        lastReset = Date()
    }

    mutating func updateRestInterval(_ newInterval: TimeInterval) {
        restInterval = newInterval
        restRemaining = newInterval
    }

    mutating func updateWaterAmount(_ newAmount: Int) {
        waterAmount = newAmount
    }

    var progress: Double {
        let total = isResting ? restInterval : interval
        let current = isResting ? restRemaining : remaining
        guard total > 0 else { return 0 }
        return 1.0 - (current / total)
    }

    var currentRemaining: TimeInterval {
        isResting ? restRemaining : remaining
    }

    var statusText: String {
        if isResting {
            return "休息中"
        } else if isPaused {
            return "已暂停"
        } else {
            return "工作中"
        }
    }

    var statusColor: Color {
        if isResting {
            return .orange
        } else if isPaused {
            return .yellow
        } else {
            return .green
        }
    }
}
