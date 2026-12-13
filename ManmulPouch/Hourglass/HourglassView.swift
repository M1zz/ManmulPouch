import SwiftUI
import UIKit

/// A sand timer. Tap to start or pause, flip to start over.
struct HourglassView: View {
    @State private var minutes = 3
    @State private var startedAt: Date?
    @State private var elapsedBefore: TimeInterval = 0
    @State private var flipAngle: Double = 0

    private var total: TimeInterval { Double(minutes) * 60 }
    private var running: Bool { startedAt != nil }
    private var finished: Bool { !running && elapsedBefore >= total }

    private func elapsed(at now: Date) -> TimeInterval {
        min(total, elapsedBefore + (startedAt.map { now.timeIntervalSince($0) } ?? 0))
    }

    var body: some View {
        ZStack {
            FeltBackground()

            VStack(spacing: 0) {
                PropHeader(title: "모래시계", caption: "시간을 잴 때")
                    .padding(.top, 8)

                VStack(spacing: 8) {
                    ChipPicker(values: [1, 3, 5, 10], selection: $minutes, disabled: running)
                    Text("분")
                        .font(.system(size: 11, weight: .light))
                        .tracking(4)
                        .foregroundStyle(Pouch.boneDim)
                }
                .padding(.top, 22)

                Spacer(minLength: 0)

                TimelineView(.animation(paused: !running)) { context in
                    let now = elapsed(at: context.date)
                    VStack(spacing: 18) {
                        HourglassFigure(progress: now / total, running: running)
                            .frame(width: 190, height: 300)
                            .rotationEffect(.degrees(flipAngle))
                            .contentShape(Rectangle())
                            .onTapGesture { toggle() }

                        Text(verbatim: Self.clock(total - now))
                            .font(.system(size: 40, weight: .bold, design: .serif))
                            .monospacedDigit()
                            .foregroundStyle(finished ? Pouch.goldHi : Pouch.bone)
                    }
                }

                Spacer(minLength: 0)

                HintText(finished ? "시간이 다 됐습니다"
                         : running ? "누르면 잠시 멈춥니다" : "모래시계를 누르면 시작합니다")
                    .padding(.bottom, 16)

                Button("뒤집기") { flip() }
                    .buttonStyle(PouchButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onChange(of: minutes) { elapsedBefore = 0 }
        .onChange(of: running) { UIApplication.shared.isIdleTimerDisabled = running }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onAppear {
            guard Pouch.demo else { return }
            elapsedBefore = total * 0.42
            startedAt = Date()
        }
        .task(id: startedAt) {
            // Wake up exactly when the last grain falls.
            guard let startedAt else { return }
            let left = total - elapsedBefore - Date().timeIntervalSince(startedAt)
            try? await Task.sleep(for: .seconds(max(0, left)))
            if !Task.isCancelled { finish() }
        }
    }

    private static func clock(_ seconds: TimeInterval) -> String {
        let s = Int(seconds.rounded(.up))
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private func toggle() {
        if finished {
            flip()
        } else if let startedAt {
            elapsedBefore += Date().timeIntervalSince(startedAt)
            self.startedAt = nil
            Haptics.tap()
        } else {
            startedAt = Date()
            Haptics.click()
        }
    }

    /// Turn it over: the sand goes back to the top and starts falling again.
    private func flip() {
        startedAt = nil
        SoundEngine.shared.cardWhoosh()
        Haptics.thud()
        withAnimation(.easeInOut(duration: 0.5)) { flipAngle = 180 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.52) {
            flipAngle = 0
            elapsedBefore = 0
            startedAt = Date()
        }
    }

    private func finish() {
        startedAt = nil
        elapsedBefore = total
        Haptics.success()
        for index in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.45) {
                SoundEngine.shared.ping([1568, 2093, 3136], gain: 0.07, decaySeconds: 0.9)
            }
        }
    }
}

// MARK: - Drawing

private struct HourglassFigure: View {
    let progress: Double
    let running: Bool

    var body: some View {
        VStack(spacing: 0) {
            cap
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)
                let glass = HourglassGlass().path(in: rect)
                let half = size.height / 2
                let p = min(1, max(0, progress))
                let sand = GraphicsContext.Shading.linearGradient(
                    Gradient(colors: [Pouch.goldHi, Pouch.goldMid]),
                    startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0))

                context.fill(glass, with: .color(.white.opacity(0.07)))

                context.drawLayer { layer in
                    layer.clip(to: glass)

                    // Top chamber empties from the surface down.
                    let top = 14 + (half - 14) * p
                    layer.fill(Path(CGRect(x: 0, y: top, width: size.width, height: half - top)),
                               with: sand)

                    // Bottom chamber grows a mound.
                    let pile = (half - 14) * p
                    var mound = Path()
                    let edge = size.height - pile * 0.8
                    mound.move(to: CGPoint(x: 0, y: size.height))
                    mound.addLine(to: CGPoint(x: 0, y: edge))
                    mound.addQuadCurve(to: CGPoint(x: size.width, y: edge),
                                       control: CGPoint(x: size.width / 2,
                                                        y: size.height - pile * 1.4))
                    mound.addLine(to: CGPoint(x: size.width, y: size.height))
                    mound.closeSubpath()
                    layer.fill(mound, with: sand)

                    if running && p < 1 {
                        layer.fill(Path(CGRect(x: size.width / 2 - 1.5, y: half - 6,
                                               width: 3, height: half + 6)),
                                   with: .color(Pouch.goldHi))
                    }
                }

                context.stroke(glass, with: .color(Pouch.bone.opacity(0.75)), lineWidth: 2)
            }
            cap
        }
        .shadow(color: .black.opacity(0.5), radius: 14, y: 8)
    }

    private var cap: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(LinearGradient(colors: [Pouch.goldMid, Pouch.goldLow],
                                 startPoint: .top, endPoint: .bottom))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Pouch.goldDark, lineWidth: 1))
            .frame(height: 16)
    }
}

private struct HourglassGlass: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let inset = w * 0.08, neck = w * 0.035
        var path = Path()
        path.move(to: CGPoint(x: inset, y: 0))
        path.addLine(to: CGPoint(x: w - inset, y: 0))
        path.addCurve(to: CGPoint(x: w / 2 + neck, y: h / 2),
                      control1: CGPoint(x: w - inset, y: h * 0.30),
                      control2: CGPoint(x: w / 2 + neck, y: h * 0.40))
        path.addCurve(to: CGPoint(x: w - inset, y: h),
                      control1: CGPoint(x: w / 2 + neck, y: h * 0.60),
                      control2: CGPoint(x: w - inset, y: h * 0.70))
        path.addLine(to: CGPoint(x: inset, y: h))
        path.addCurve(to: CGPoint(x: w / 2 - neck, y: h / 2),
                      control1: CGPoint(x: inset, y: h * 0.70),
                      control2: CGPoint(x: w / 2 - neck, y: h * 0.60))
        path.addCurve(to: CGPoint(x: inset, y: 0),
                      control1: CGPoint(x: w / 2 - neck, y: h * 0.40),
                      control2: CGPoint(x: inset, y: h * 0.30))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack { HourglassView() }
}
