import SwiftUI

/// A party popper. Pull the string, confetti flies.
struct PartyPopperView: View {
    private struct Piece {
        let angle: Double
        let speed: Double
        let color: Color
        let spin: Double
        let size: Double
        let sway: Double
    }

    private struct Burst: Identifiable {
        let id = UUID()
        let start = Date()
        let pieces: [Piece]
    }

    private static let palette: [Color] = [
        Pouch.goldHi, Pouch.goldMid, Pouch.bone, Pouch.red,
        Color(red: 0.3, green: 0.75, blue: 0.95), Color(red: 0.4, green: 0.85, blue: 0.5),
        Color(red: 1.0, green: 0.5, blue: 0.75),
    ]
    private static let lifetime: TimeInterval = 5

    @State private var bursts: [Burst] = []
    @State private var pull: CGFloat = 0
    @State private var recoil = false
    @AppStorage("popper.count") private var popCount = 0

    var body: some View {
        ZStack {
            FeltBackground()

            GeometryReader { proxy in
                let mouth = CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.40)

                popper
                    .position(x: mouth.x, y: mouth.y + 150)

                TimelineView(.animation(paused: bursts.isEmpty)) { timeline in
                    Canvas { context, _ in
                        draw(in: &context, from: mouth, now: timeline.date)
                    }
                }
                .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                PropHeader(title: "폭죽", caption: "축하할 때")
                    .padding(.top, 8)
                Spacer()
                HintText("줄을 아래로 당기면 터집니다")
                    .padding(.bottom, 32)
            }
            .allowsHitTesting(false)
        }
        .onAppear { if Pouch.demo { pop() } }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    // MARK: Popper

    private var popper: some View {
        VStack(spacing: 0) {
            ConeShape()
                .fill(LinearGradient(colors: [Pouch.goldHi, Pouch.goldMid, Pouch.goldLow],
                                     startPoint: .leading, endPoint: .trailing))
                .overlay {
                    // Candy stripes
                    VStack(spacing: 22) {
                        ForEach(0..<4, id: \.self) { _ in
                            Rectangle().fill(Pouch.red).frame(height: 12)
                        }
                    }
                    .rotationEffect(.degrees(-18))
                    .clipShape(ConeShape())
                }
                .overlay(ConeShape().stroke(Pouch.goldDark.opacity(0.7), lineWidth: 1.5))
                .frame(width: 120, height: 190)
                .scaleEffect(recoil ? 0.93 : 1, anchor: .bottom)
                .shadow(color: .black.opacity(0.5), radius: 14, y: 8)

            // String with a ring to pull
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Pouch.bone)
                    .frame(width: 2, height: 46 + pull)
                Circle()
                    .strokeBorder(Pouch.goldHi, lineWidth: 4)
                    .frame(width: 34, height: 34)
            }
            .frame(width: 90, alignment: .center)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        pull = min(90, max(0, value.translation.height))
                    }
                    .onEnded { value in
                        let pulled = pull > 45 || value.velocity.height > 600
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) { pull = 0 }
                        if pulled { pop() }
                    }
            )
            .onTapGesture { pop() }
            .accessibilityElement()
            .accessibilityLabel("폭죽 터뜨리기")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { pop() }
        }
        .frame(height: 300, alignment: .top)
    }

    private func pop() {
        let now = Date()
        bursts.removeAll { now.timeIntervalSince($0.start) > Self.lifetime }
        bursts.append(Burst(pieces: (0..<130).map { _ in
            Piece(angle: .pi / 2 + Double.random(in: -0.62...0.62),
                  speed: Double.random(in: 380...1500),
                  color: Self.palette.randomElement()!,
                  spin: Double.random(in: -9...9),
                  size: Double.random(in: 7...13),
                  sway: Double.random(in: 1.5...4))
        }))
        popCount += 1

        SoundEngine.shared.noiseBurst(gain: 0.28, decaySeconds: 0.10)
        SoundEngine.shared.ping([190, 95], gain: 0.2, decaySeconds: 0.12)
        Haptics.thud()
        recoil = true
        withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) { recoil = false }
    }

    // MARK: Confetti

    private func draw(in context: inout GraphicsContext, from mouth: CGPoint, now: Date) {
        let drag = 1.7
        for burst in bursts {
            let t = now.timeIntervalSince(burst.start)
            guard t < Self.lifetime else { continue }
            let reach = (1 - exp(-drag * t)) / drag
            let fade = min(1, (Self.lifetime - t) / 1.2)

            for piece in burst.pieces {
                let x = mouth.x + cos(piece.angle) * piece.speed * reach
                    + sin(t * piece.sway) * 10
                let y = mouth.y - sin(piece.angle) * piece.speed * reach
                    + 55 * t * t + 20 * t

                var layer = context
                layer.opacity = fade
                layer.translateBy(x: x, y: y)
                layer.rotate(by: .radians(piece.spin * t))
                // Flutter: the paper turns edge-on as it tumbles.
                layer.scaleBy(x: 1, y: max(0.15, abs(cos(t * piece.spin * 0.9))))
                layer.fill(
                    Path(CGRect(x: -piece.size / 2, y: -piece.size / 4,
                                width: piece.size, height: piece.size / 2)),
                    with: .color(piece.color))
            }
        }
    }
}

private struct ConeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: 0),
                          control: CGPoint(x: rect.midX, y: rect.height * 0.10))
        path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.09, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.09, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack { PartyPopperView() }
}
