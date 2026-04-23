import SwiftUI

struct TimerRingView: View {
    let progress: Double
    let icon: String
    let remaining: TimeInterval
    let color: Color
    let isResting: Bool

    var body: some View {
        ZStack {
            // 外圈装饰环
            Circle()
                .stroke(color.opacity(0.06), lineWidth: 16)

            // 背景轨道
            Circle()
                .stroke(Color.white.opacity(0.06), lineWidth: 14)

            // 进度环 - Apple Watch 风格
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            color.opacity(0.5),
                            color,
                            color.opacity(0.8)
                        ]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.smooth(duration: 0.5), value: progress)

            // 发光效果
            Circle()
                .trim(from: max(0, progress - 0.02), to: progress)
                .stroke(
                    color.opacity(0.6),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .blur(radius: 4)
                .animation(.smooth(duration: 0.5), value: progress)

            // 进度头部光点
            if progress > 0.02 {
                GeometryReader { geometry in
                    let size = min(geometry.size.width, geometry.size.height)
                    let radius = (size - 14) / 2
                    let angle = Angle(degrees: -90 + progress * 360)
                    let x = geometry.size.width / 2 + cos(angle.radians) * radius
                    let y = geometry.size.height / 2 + sin(angle.radians) * radius

                    Circle()
                        .fill(color)
                        .frame(width: 8, height: 8)
                        .shadow(color: color.opacity(0.6), radius: 4, x: 0, y: 0)
                        .position(x: x, y: y)
                }
                .animation(.smooth(duration: 0.5), value: progress)
            }

            // 中心内容
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(isResting ? .orange : color)

                Text(formattedTime)
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
            }
        }
    }

    private var formattedTime: String {
        let totalSeconds = Int(remaining)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}
