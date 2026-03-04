import SwiftUI

// MARK: - Aceternity-style Animated Gradient Background
//
// Recreates the fluid lava-lamp blob effect from Aceternity UI's
// "Background Gradient Animation" component, ported to pure SwiftUI.
//
// Why TimelineView instead of withAnimation { phase = 1 }?
//   All motion paths use sin/cos, which return the same value at t=0
//   and t=1 (e.g. sin(0) == sin(2π) == 0). SwiftUI's withAnimation only
//   sees the start/end states; because both endpoints are identical it
//   detects no change and never animates. TimelineView feeds a continuously
//   growing `elapsed` time value directly into the trig functions,
//   sidestepping that problem entirely.
//
// How it works:
//   6 large, heavily blurred circles ("blobs") each move on their own
//   independent path driven by elapsed time: Lissajous figure-8, large
//   circular orbits, a compound diagonal sweep, tall and flat ellipses.
//   A separate "pulse" function makes each blob breathe (±15-20%) at its
//   own offset so they never all expand at the same moment.
//
// Colors: Warm white → Light coral → Salmon → #FE634E accent (light) /
//         Near-black → Deep coral → Rich coral → Vivid coral-red (dark)
//
// Theme: Responds automatically to the app's light/dark/system toggle
//        via @Environment(\.colorScheme).
//
// Usage:
//   ZStack {
//       AnimatedGradientBackground()
//       // Your content here
//   }

struct AnimatedGradientBackground: View {

    // MARK: - Theme
    @Environment(\.colorScheme) private var colorScheme

    /// Placeholder; real value set in .onAppear so elapsed always starts near zero.
    @State private var startDate = Date.distantPast

    // MARK: - Cycle durations (seconds per full loop)
    private let dur1:     CGFloat = 28   // Lissajous figure-8
    private let dur2:     CGFloat = 18   // reverse circular orbit
    private let dur3:     CGFloat = 38   // wide slow orbit
    private let dur4:     CGFloat = 32   // compound diagonal drift
    private let dur5:     CGFloat = 22   // tall elliptical orbit
    private let dur6:     CGFloat = 35   // wide flat ellipse
    private let durPulse: CGFloat = 12   // blob breathing

    // MARK: - Color Palette

    private func themed(_ light: Color, _ dark: Color) -> Color {
        colorScheme == .dark ? dark : light
    }

    private var bgStart:    Color { themed(.init(red: 0.93, green: 0.92, blue: 0.91), .init(red: 0.09, green: 0.06, blue: 0.04)) }
    private var bgEnd:      Color { themed(.init(red: 0.89, green: 0.88, blue: 0.87), .init(red: 0.13, green: 0.08, blue: 0.05)) }
    private var blob1Color: Color { themed(.init(red: 1.00, green: 0.78, blue: 0.68), .init(red: 0.40, green: 0.14, blue: 0.08)) }
    private var blob2Color: Color { themed(.init(red: 1.00, green: 0.62, blue: 0.52), .init(red: 0.55, green: 0.20, blue: 0.12)) }
    private var blob3Color: Color { themed(.init(red: 0.99, green: 0.52, blue: 0.40), .init(red: 0.62, green: 0.24, blue: 0.14)) }
    private var blob4Color: Color { themed(.init(red: 0.996, green: 0.388, blue: 0.306), .init(red: 0.72, green: 0.28, blue: 0.18)) }
    private var blob5Color: Color { themed(.init(red: 1.00, green: 0.74, blue: 0.64), .init(red: 0.30, green: 0.10, blue: 0.06)) }
    private var blob6Color: Color { themed(.init(red: 1.00, green: 0.70, blue: 0.60), .init(red: 0.48, green: 0.18, blue: 0.10)) }

    // MARK: - Body

    var body: some View {
        // TimelineView re-evaluates its content closure every display frame,
        // passing the current Date. We convert that to elapsed seconds and
        // feed it directly into sin/cos — no SwiftUI animation state needed.
        TimelineView(.animation) { timeline in
            let elapsed = CGFloat(timeline.date.timeIntervalSince(startDate))

            GeometryReader { geo in
                let base = max(geo.size.width, geo.size.height) * 0.8
                let tp   = elapsed / durPulse  // pulse time ratio

                // Per-blob breathing: diameter oscillates ±15-20 %
                let d1 = base        * pulse(t: tp, offset: 0.0, amp: 0.18)
                let d2 = base        * pulse(t: tp, offset: 1.0, amp: 0.14)
                let d3 = base        * pulse(t: tp, offset: 2.1, amp: 0.16)
                let d4 = base * 0.85 * pulse(t: tp, offset: 3.2, amp: 0.20)
                let d5 = base        * pulse(t: tp, offset: 4.4, amp: 0.15)
                let d6 = base * 0.90 * pulse(t: tp, offset: 5.5, amp: 0.18)

                ZStack {
                    // Base gradient
                    LinearGradient(
                        colors: [bgStart, bgEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Blob 1 — Lissajous figure-8 (2:1 x:y frequency ratio)
                    blob(color: blob1Color, diameter: d1,
                         offset: lissajousOffset(t: elapsed / dur1, in: geo.size))

                    // Blob 2 — large reverse circular orbit ↺
                    blob(color: blob2Color, diameter: d2,
                         offset: circleOffset(
                            t: elapsed / dur2, radius: 0.42,
                            reverse: true, tOffset: 0.33, in: geo.size))

                    // Blob 3 — very wide slow orbit ↻, nudged off-centre
                    blob(color: blob3Color, diameter: d3,
                         offset: circleOffset(
                            t: elapsed / dur3, radius: 0.48,
                            reverse: false, tOffset: 0.66, in: geo.size,
                            nudge: CGSize(
                                width:  -geo.size.width  * 0.10,
                                height:  geo.size.height * 0.10)))

                    // Blob 4 — compound diagonal drift (sin + cos(2t) = Lissajous 1:2)
                    blob(color: blob4Color, diameter: d4,
                         offset: diagonalOffset(t: elapsed / dur4, in: geo.size))

                    // Blob 5 — tall elliptical orbit, nudged to one side
                    blob(color: blob5Color, diameter: d5,
                         offset: ellipseOffset(
                            t: elapsed / dur5,
                            xRadius: 0.30, yRadius: 0.48,
                            reverse: false, tOffset: 0.50, in: geo.size,
                            nudge: CGSize(
                                width:   geo.size.width  * 0.15,
                                height: -geo.size.height * 0.10)))

                    // Blob 6 — wide flat ellipse, slow reverse drift
                    blob(color: blob6Color, diameter: d6,
                         offset: ellipseOffset(
                            t: elapsed / dur6,
                            xRadius: 0.50, yRadius: 0.22,
                            reverse: true, tOffset: 0.15, in: geo.size,
                            nudge: CGSize(
                                width:  -geo.size.width  * 0.05,
                                height:  geo.size.height * 0.05)))
                }
            }
        }
        .ignoresSafeArea()
        .onAppear { startDate = Date() }
    }

    // MARK: - Single Blob

    private func blob(color: Color, diameter: CGFloat, offset: CGSize) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.85), color.opacity(0)],
                    center: .center,
                    startRadius: diameter * 0.05,
                    endRadius:   diameter * 0.5
                )
            )
            .frame(width: diameter, height: diameter)
            .blur(radius: diameter * 0.15)
            .blendMode(.plusLighter)
            .offset(offset)
    }

    // MARK: - Motion Paths
    // All functions take `t` = elapsed / period, which grows without bound,
    // so sin/cos never stagnate at a repeated endpoint value.

    /// Breathing multiplier: 1 ± amp, offset in radians for phase stagger.
    private func pulse(t: CGFloat, offset: CGFloat, amp: CGFloat) -> CGFloat {
        1.0 + sin(t * 2 * .pi + offset) * amp
    }

    /// Lissajous figure-8: x at 2× the frequency of y, sweeping wide diagonally.
    private func lissajousOffset(t: CGFloat, in size: CGSize) -> CGSize {
        let a = t * 2 * .pi
        return CGSize(
            width:  sin(a * 2 + .pi / 6) * size.width  * 0.48,
            height: sin(a)               * size.height * 0.42
        )
    }

    /// Circular orbit. `tOffset` (in cycles) staggers the starting position.
    private func circleOffset(
        t: CGFloat,
        radius: CGFloat,
        reverse: Bool,
        tOffset: CGFloat = 0,
        in size: CGSize,
        nudge: CGSize = .zero
    ) -> CGSize {
        let r = min(size.width, size.height) * radius
        let a = (reverse ? -1 : 1) * (t + tOffset) * 2 * .pi
        return CGSize(
            width:  cos(a) * r + nudge.width,
            height: sin(a) * r + nudge.height
        )
    }

    /// Elliptical orbit with independent x/y radii.
    private func ellipseOffset(
        t: CGFloat,
        xRadius: CGFloat,
        yRadius: CGFloat,
        reverse: Bool,
        tOffset: CGFloat = 0,
        in size: CGSize,
        nudge: CGSize = .zero
    ) -> CGSize {
        let a = (reverse ? -1 : 1) * (t + tOffset) * 2 * .pi
        return CGSize(
            width:  cos(a) * size.width  * xRadius + nudge.width,
            height: sin(a) * size.height * yRadius + nudge.height
        )
    }

    /// Compound diagonal: sin(t) × wide X, cos(2t) × tall Y — Lissajous 1:2 shape.
    private func diagonalOffset(t: CGFloat, in size: CGSize) -> CGSize {
        let a = t * 2 * .pi
        return CGSize(
            width:  sin(a)     * size.width  * 0.52,
            height: cos(a * 2) * size.height * 0.36
        )
    }
}

// MARK: - Preview

private struct PreviewContent: View {
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            VStack(spacing: 14) {
                Text("Inner Flow")
                    .font(.system(size: 44, weight: .thin))
                    .tracking(6)
                    .foregroundStyle(.white.opacity(0.9))
                Text("Breathe")
                    .font(.title3)
                    .fontWeight(.ultraLight)
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
    }
}

#Preview("Light") { PreviewContent() }
#Preview("Dark")  { PreviewContent().preferredColorScheme(.dark) }
