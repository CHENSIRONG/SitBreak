import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var manager: ReminderManager
    @State private var showSettings = false

    var body: some View {
        Group {
            if showSettings {
                settingsPanel
            } else {
                mainPanel
            }
        }
        .frame(width: 360)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                )
        )
    }

    private var mainPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "figure.seated.side")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                Text("SitBreak")
                    .font(.system(size: 15, weight: .semibold))

                Spacer()

                Button(action: { showSettings = true }) {
                    Image(systemName: "gear")
                        .font(.system(size: 13, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Divider()
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            HStack(spacing: 24) {
                timerCard(
                    type: .sitBreak,
                    state: manager.sitBreakState,
                    color: .mint
                )

                timerCard(
                    type: .water,
                    state: manager.waterState,
                    color: .cyan
                )
            }
            .padding(.horizontal, 20)

            Divider()
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

            HStack(spacing: 10) {
                Button(action: {
                    manager.reset(.sitBreak)
                    manager.reset(.water)
                }) {
                    Label("重置", systemImage: "arrow.clockwise")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Button(action: {
                    manager.togglePause(.sitBreak)
                    manager.togglePause(.water)
                }) {
                    Label(
                        manager.sitBreakState.isPaused ? "继续" : "暂停",
                        systemImage: manager.sitBreakState.isPaused ? "play.fill" : "pause.fill"
                    )
                    .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)

            Divider()
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

            HStack {
                Spacer()

                Button("退出") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
    }

    private var settingsPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: { showSettings = false }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Spacer()

                Text("设置")
                    .font(.system(size: 15, weight: .semibold))

                Spacer()

                Color.clear
                    .frame(width: 20, height: 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Divider()
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            SettingsView(onClose: { showSettings = false })
                .padding(.horizontal, 16)

            Spacer()
        }
    }

    @ViewBuilder
    private func timerCard(type: ReminderType, state: TimerState, color: Color) -> some View {
        VStack(spacing: 8) {
            TimerRingView(
                progress: state.isActive ? state.progress : 0,
                icon: type.icon,
                remaining: state.currentRemaining,
                color: state.isActive ? color : .gray,
                isResting: state.isResting
            )
            .frame(width: 130, height: 130)
            .opacity(state.isActive ? 1.0 : 0.4)

            HStack(spacing: 6) {
                Circle()
                    .fill(state.isActive ? (state.isPaused ? .yellow : state.statusColor) : .gray)
                    .frame(width: 6, height: 6)

                Text(state.isActive ? state.statusText : type.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
