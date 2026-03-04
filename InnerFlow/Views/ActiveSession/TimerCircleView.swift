import SwiftUI

struct TimerCircleView: View {
    let remainingSeconds: Int

    var body: some View {
        VStack(spacing: 4) {
            Text(timeString)
                .font(.system(size: 80, weight: .light, design: .monospaced))
                .foregroundStyle(.primary)
                .contentTransition(.numericText())
                .animation(.default, value: remainingSeconds)

            Text("remaining")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1)
        }
        .accessibilityElement(children: .combine)
    }

    private var timeString: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
