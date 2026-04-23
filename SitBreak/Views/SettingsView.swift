import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager = ReminderManager.shared
    var onClose: (() -> Void)? = nil

    @State private var sitInterval: Int = 45
    @State private var sitRestInterval: Int = 5
    @State private var waterInterval: Int = 30
    @State private var waterAmount: Int = 200

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            section(title: "久坐提醒", icon: "figure.walk") {
                Toggle("启用", isOn: Binding(
                    get: { manager.sitBreakState.isActive },
                    set: { _ in manager.toggleActive(.sitBreak) }
                ))

                HStack {
                    Text("工作间隔")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Stepper(value: $sitInterval, in: 5...120, step: 5) {
                        Text("\(sitInterval) 分钟")
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                    }
                    .disabled(!manager.sitBreakState.isActive)
                }

                HStack {
                    Text("休息时长")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Stepper(value: $sitRestInterval, in: 1...30, step: 1) {
                        Text("\(sitRestInterval) 分钟")
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                    }
                    .disabled(!manager.sitBreakState.isActive)
                }
            }

            Divider()

            section(title: "喝水提醒", icon: "drop.fill") {
                Toggle("启用", isOn: Binding(
                    get: { manager.waterState.isActive },
                    set: { _ in manager.toggleActive(.water) }
                ))

                HStack {
                    Text("提醒间隔")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Stepper(value: $waterInterval, in: 5...120, step: 5) {
                        Text("\(waterInterval) 分钟")
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                    }
                    .disabled(!manager.waterState.isActive)
                }

                HStack {
                    Text("每次饮水量")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Stepper(value: $waterAmount, in: 50...500, step: 50) {
                        Text("\(waterAmount) ml")
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                    }
                    .disabled(!manager.waterState.isActive)
                }
            }

            Spacer()
        }
        .onAppear {
            sitInterval = Int(manager.sitBreakState.interval / 60)
            sitRestInterval = Int(manager.sitBreakState.restInterval / 60)
            waterInterval = Int(manager.waterState.interval / 60)
            waterAmount = manager.waterState.waterAmount
        }
        .onChange(of: sitInterval) { _, newValue in
            manager.updateInterval(.sitBreak, minutes: newValue)
        }
        .onChange(of: sitRestInterval) { _, newValue in
            manager.updateRestInterval(.sitBreak, minutes: newValue)
        }
        .onChange(of: waterInterval) { _, newValue in
            manager.updateInterval(.water, minutes: newValue)
        }
        .onChange(of: waterAmount) { _, newValue in
            manager.updateWaterAmount(.water, amount: newValue)
        }
    }

    @ViewBuilder
    private func section(title: String, icon: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
            }

            VStack(alignment: .leading, spacing: 8) {
                content()
            }
            .padding(.leading, 4)
        }
    }
}
