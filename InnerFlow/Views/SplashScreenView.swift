//
//  SplashScreenView.swift
//  InnerFlow
//

import SwiftUI

// MARK: - SplashScreenView

/// Full-screen splash that plays automatically on launch.
///
/// Animation sequence:
///   1. Coral blobs stagger in and form the letters "iF"  (0.0 → ~1.0 s)
///   2. "iF" holds as solid letter shapes                 (~1.0 → 1.5 s)
///   3. Blobs stagger back out in reverse order           (1.5 → ~2.3 s)
///   4. Sets `isPresented = false` — parent ZStack
///      handles the cross-fade via .transition(.opacity)
///
/// Technique: metaball-style rendering — three composited passes per frame:
///   • Wide bloom  (blur 20) — ambient coral glow
///   • Body pass   (blur  8) — merges nearby blobs into continuous letter
///                             strokes (the metaball merging look)
///   • Hard core             — crisp centre dot for depth
struct SplashScreenView: View {
    @Binding var isPresented: Bool
    @Environment(\.colorScheme) private var colorScheme

    @State private var animStart: Date? = nil

    private let brand = Color(red: 254 / 255, green: 99 / 255, blue: 78 / 255)

    // 32 blobs that spell "iF"
    private static let blobs = IFBlob.make()

    // Timing (seconds from animStart)
    private let tOut:     Double = 1.5   // blobs start fading back out
    private let tDismiss: Double = 2.6   // view is dismissed

    // MARK: Body

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            if let start = animStart {
                TimelineView(.animation(minimumInterval: 1 / 60)) { tl in
                    let elapsed = tl.date.timeIntervalSince(start)

                    Canvas { ctx, size in
                        let cx = Double(size.width)  / 2
                        let cy = Double(size.height) / 2

                        // Pre-compute active blobs — blobs stay at their resting
                        // positions the entire time; only alpha changes.
                        let active: [(rect: CGRect, alpha: Double)] = Self.blobs.compactMap { blob in
                            // ── Fade in ──────────────────────────────────────────
                            let inAge = elapsed - blob.delay
                            guard inAge > 0 else { return nil }
                            let fadeIn  = min(inAge / 0.4, 1.0)

                            // ── Fade out (mirrored stagger) ───────────────────────
                            let outAge  = elapsed - tOut - blob.outDelay
                            let fadeOut = outAge > 0 ? max(1.0 - outAge / 0.4, 0.0) : 1.0

                            let alpha = fadeIn * fadeOut
                            guard alpha > 0.008 else { return nil }

                            let r = blob.r
                            let x = cx + blob.ox
                            let y = cy + blob.oy
                            return (CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2), alpha)
                        }

                        // ── Pass 1: wide bloom (ambient glow) ─────────────────────
                        ctx.drawLayer { bloom in
                            bloom.addFilter(.blur(radius: 20))
                            for item in active {
                                bloom.fill(Path(ellipseIn: item.rect),
                                           with: .color(brand.opacity(item.alpha * 0.4)))
                            }
                        }

                        // ── Pass 2: body pass with metaball blur ───────────────────
                        // blur(8) makes adjacent blobs merge into one smooth shape.
                        ctx.drawLayer { body in
                            body.addFilter(.blur(radius: 8))
                            for item in active {
                                body.fill(Path(ellipseIn: item.rect),
                                          with: .color(brand.opacity(item.alpha)))
                            }
                        }

                        // ── Pass 3: crisp core (adds depth / solidity) ─────────────
                        for item in active {
                            let inner = item.rect.insetBy(
                                dx: item.rect.width  * 0.30,
                                dy: item.rect.height * 0.30
                            )
                            ctx.fill(Path(ellipseIn: inner),
                                     with: .color(brand.opacity(item.alpha * 0.75)))
                        }
                    }
                }
                .ignoresSafeArea()
            }
        }
        .onAppear(perform: runAnimation)
    }

    // MARK: Helpers

    private var background: Color {
        colorScheme == .dark
            ? .black
            : Color(red: 242 / 255, green: 242 / 255, blue: 242 / 255)
    }

    private func runAnimation() {
        animStart = .now
        Task {
            try? await Task.sleep(for: .seconds(tDismiss))
            isPresented = false
        }
    }
}

// MARK: - Blob Model

/// A single metaball blob that forms part of the "iF" letterforms.
private struct IFBlob {
    let ox, oy:   Double  // Resting offset from screen centre (pt); never changes
    let r:        Double  // Radius (pt)
    let delay:    Double  // Stagger before blob fades in (s)
    let outDelay: Double  // Stagger before blob fades out after tOut (s)
                          // outDelay = maxDelay − delay so fade-out is the
                          // exact mirror of fade-in: last in → first out.

    /// Generates 32 blobs positioned to spell "iF".
    ///
    /// Coordinate origin = screen centre.  Radius = 14 pt, centre spacing
    /// = 10 pt → heavy overlap so the body-pass blur merges strokes into
    /// continuous letterforms.
    ///
    /// Layout:
    /// ```
    ///   "i" body  x = −50   "F" left bar  x =  0
    ///   "i" dot   x = −50   "F" top bar   x = 10 → 50  (y = −60)
    ///                        "F" mid bar   x = 10 → 40  (y = −20)
    /// ```
    /// The ~20 pt visible gap between "i" and "F" keeps them distinct
    /// even with blur applied.
    static func make() -> [IFBlob] {
        func h(_ n: Double) -> Double {
            let v = sin(n) * 43758.5453123
            return v - floor(v)
        }

        let positions: [(Double, Double)] = [
            // ── "i" dot ─────────────────────────────────────────────────
            (-50, -80),

            // ── "i" body  (11 blobs, y = −60 → +40, Δ 10) ─────────────
            (-50, -60), (-50, -50), (-50, -40), (-50, -30), (-50, -20),
            (-50, -10), (-50,   0), (-50,  10), (-50,  20), (-50,  30),
            (-50,  40),

            // ── "F" left bar  (11 blobs, y = −60 → +40, Δ 10) ─────────
            (  0, -60), (  0, -50), (  0, -40), (  0, -30), (  0, -20),
            (  0, -10), (  0,   0), (  0,  10), (  0,  20), (  0,  30),
            (  0,  40),

            // ── "F" top bar   (5 blobs, x = 10 → 50, at y = −60) ───────
            ( 10, -60), ( 20, -60), ( 30, -60), ( 40, -60), ( 50, -60),

            // ── "F" mid bar   (4 blobs, x = 10 → 40, at y = −20) ───────
            ( 10, -20), ( 20, -20), ( 30, -20), ( 40, -20),
        ]

        let maxDelay = 0.45

        return positions.enumerated().map { i, pos in
            let s     = Double(i + 1)
            let delay = h(s * 127.1) * maxDelay
            return IFBlob(
                ox:       pos.0,
                oy:       pos.1,
                r:        14,
                delay:    delay,
                outDelay: maxDelay - delay   // mirror: last in = first out
            )
        }
    }
}
