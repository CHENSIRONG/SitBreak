import SwiftUI
import AppKit

@MainActor
class AlertWindowManager {
    static let shared = AlertWindowManager()
    private var window: NSPanel?
    private var timer: Timer?
    private var dismissAction: (() -> Void)?

    func showReminder(type: ReminderType, restDuration: TimeInterval? = nil, waterAmount: Int? = nil, onDismiss: @escaping () -> Void) {
        close()
        self.dismissAction = onDismiss

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 260),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = false
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.animationBehavior = .alertPanel
        panel.center()

        let contentView = AlertContentView(
            type: type,
            restDuration: restDuration,
            waterAmount: waterAmount,
            onDismiss: { [weak self] in
                self?.closeAndDismiss()
            }
        )
        .preferredColorScheme(.dark)

        let hostingView = NSHostingView(rootView: contentView)
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentView = hostingView
        panel.makeKeyAndOrderFront(nil)
        panel.orderFrontRegardless()

        NSApp.activate(ignoringOtherApps: true)

        window = panel

        // 休息倒计时自动关闭
        if let restDuration = restDuration {
            startRestTimer(duration: restDuration)
        }

        NSSound(named: "Glass")?.play()
    }

    private func startRestTimer(duration: TimeInterval) {
        timer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.closeAndDismiss()
            }
        }
    }

    func close() {
        timer?.invalidate()
        timer = nil
        window?.close()
        window = nil
    }

    private func closeAndDismiss() {
        close()
        dismissAction?()
        dismissAction = nil
    }
}

struct AlertContentView: View {
    let type: ReminderType
    let restDuration: TimeInterval?
    let waterAmount: Int?
    let onDismiss: () -> Void

    @State private var restRemaining: TimeInterval = 0
    private let updateTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: type.icon)
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(type == .sitBreak ? .mint : .cyan)
                .shadow(color: (type == .sitBreak ? Color.mint : Color.cyan).opacity(0.4), radius: 8, x: 0, y: 0)

            VStack(spacing: 4) {
                Text(type.notificationTitle)
                    .font(.system(size: 20, weight: .bold))

                Text(type.notificationBody)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if let waterAmount = waterAmount {
                HStack(spacing: 4) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.cyan)
                    Text("建议饮水量 \(waterAmount)ml")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.cyan)
                }
                .padding(.vertical, 4)
            }

            if let _ = restDuration {
                Text("休息倒计时 \(formattedTime)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.orange)
                    .onReceive(updateTimer) { _ in
                        restRemaining = max(0, restRemaining - 1)
                    }
            }

            Button(action: onDismiss) {
                Text("我知道了")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.regular)
            .keyboardShortcut(.defaultAction)
        }
        .padding(28)
        .frame(width: 420, height: 260)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 30, x: 0, y: 12)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onAppear {
            if let restDuration = restDuration {
                restRemaining = restDuration
            }
        }
    }

    private var formattedTime: String {
        let totalSeconds = Int(restRemaining)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
