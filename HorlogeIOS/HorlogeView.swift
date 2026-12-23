import SwiftUI

/// Trotteuse fluide, ou seconde par seconde en mode économie d'énergie.
struct HorlogeView: View {
    @State private var eco = ProcessInfo.processInfo.isLowPowerModeEnabled

    var body: some View {
        Group {
            if eco {
                // Calé sur une seconde entière pour sauter au bon moment.
                TimelineView(.periodic(from: Date(timeIntervalSinceReferenceDate: 0), by: 1)) { cadran($0.date) }
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 60)) { cadran($0.date) }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)
            .receive(on: DispatchQueue.main)) { _ in
            eco = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
    }

    private func cadran(_ date: Date) -> some View {
        let c = Calendar.current.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let s = Double(c.second!) + (eco ? 0 : Double(c.nanosecond!) / 1e9)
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
            aiguille(.black, largeur: 8, longueur: 70, angle: h * 30)
            aiguille(.black, largeur: 6, longueur: 105, angle: m * 6)
            Circle().fill(.black).frame(width: 16, height: 16)
            aiguille(.orange, largeur: 2, longueur: 120, angle: s * 6)
            Circle().fill(.orange).frame(width: 8, height: 8)
        }
        .frame(width: 320, height: 320)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(date, style: .time))
    }

    private func aiguille(_ couleur: Color, largeur: CGFloat, longueur: CGFloat, angle: Double) -> some View {
        Capsule().fill(couleur)
            .frame(width: largeur, height: longueur)
            .offset(y: -longueur / 2)
            .rotationEffect(.degrees(angle))
    }
}
