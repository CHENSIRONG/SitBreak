import SwiftUI

@main
struct SitBreakApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(ReminderManager.shared)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "figure.seated.side")
                    .font(.system(size: 13, weight: .medium))
                Text("SitBreak")
                    .font(.system(size: 12, weight: .medium))
            }
        }
        .menuBarExtraStyle(.window)
    }
}
