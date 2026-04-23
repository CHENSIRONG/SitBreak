import Foundation

enum ReminderType: String, CaseIterable, Identifiable {
    case sitBreak = "sitBreak"
    case water = "water"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sitBreak: return "久坐提醒"
        case .water: return "喝水提醒"
        }
    }

    var icon: String {
        switch self {
        case .sitBreak: return "figure.walk"
        case .water: return "drop.fill"
        }
    }

    var defaultInterval: TimeInterval {
        switch self {
        case .sitBreak: return 45 * 60
        case .water: return 30 * 60
        }
    }

    var defaultRestInterval: TimeInterval {
        switch self {
        case .sitBreak: return 5 * 60
        case .water: return 0
        }
    }

    var defaultWaterAmount: Int {
        switch self {
        case .sitBreak: return 0
        case .water: return 200
        }
    }

    var notificationTitle: String {
        switch self {
        case .sitBreak: return "该起来活动了"
        case .water: return "该喝水了"
        }
    }

    var notificationBody: String {
        switch self {
        case .sitBreak: return "久坐伤身，起来走走吧"
        case .water: return "保持水分充足，身体更健康"
        }
    }
}
