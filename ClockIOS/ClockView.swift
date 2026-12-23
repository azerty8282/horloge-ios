import SwiftUI

/// Smooth second hand, or one tick per second in Low Power Mode.
struct ClockView: View {
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

    var body: some View {
        Group {
            if lowPower {
                // Aligned to whole seconds so the hand ticks at the right moment.
                TimelineView(.periodic(from: Date(timeIntervalSinceReferenceDate: 0), by: 1)) { dial($0.date) }
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 60)) { dial($0.date) }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)
            .receive(on: DispatchQueue.main)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
    }

    private func dial(_ date: Date) -> some View {
        let c = Calendar.current.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let s = Double(c.second!) + (lowPower ? 0 : Double(c.nanosecond!) / 1e9)
        let m = Double(c.minute!) + s / 60
        let h = Double(c.hour! % 12) + m / 60
        return ZStack {
            RoundedRectangle(cornerRadius: 72, style: .continuous).fill(.black).frame(width: 320, height: 320)
            Circle().fill(.white).frame(width: 280, height: 280)
            ForEach(0..<60) { i in
                Capsule().fill(.black)
                    .frame(width: i % 5 == 0 ? 3 : 1, height: i % 5 == 0 ? 10 : 5)
                    .offset(y: -132)
                    .rotationEffect(.degrees(Double(i) * 6))
            }
            ForEach(1..<13) { i in
                Text("\(i)").font(.system(size: 24, weight: .medium)).foregroundStyle(.black)
                    .offset(x: 108 * sin(Double(i) * .pi / 6), y: -108 * cos(Double(i) * .pi / 6))
            }
            hand(.black, width: 8, length: 70, angle: h * 30)
            hand(.black, width: 6, length: 105, angle: m * 6)
            Circle().fill(.black).frame(width: 16, height: 16)
            hand(.orange, width: 2, length: 120, angle: s * 6)
            Circle().fill(.orange).frame(width: 8, height: 8)
        }
        .frame(width: 320, height: 320)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(date, style: .time))
    }

    private func hand(_ color: Color, width: CGFloat, length: CGFloat, angle: Double) -> some View {
        Capsule().fill(color)
            .frame(width: width, height: length)
            .offset(y: -length / 2)
            .rotationEffect(.degrees(angle))
    }
}
