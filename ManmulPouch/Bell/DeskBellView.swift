import SwiftUI

/// A counter-top call bell. Press the plunger, it rings.
struct DeskBellView: View {
    @State private var pressed = false
    @State private var rings = 0

    var body: some View {
        ZStack {
            FeltBackground()

            VStack(spacing: 0) {
                PropHeader(title: "탁상 벨", caption: "누군가를 부를 때")
                    .padding(.top, 8)

                Spacer()

                bell

                Spacer()

                HintText("벨을 누르면 땡 하고 울립니다")
                    .padding(.bottom, 32)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private var bell: some View {
        ZStack {
            // Sound rings
            ForEach(0..<2, id: \.self) { index in
                Circle()
                    .stroke(Pouch.goldMid, lineWidth: 1.5)
                    .frame(width: 200, height: 200)
                    .phaseAnimator([0, 1, 2], trigger: rings) { ring, phase in
                        ring
                            .scaleEffect(phase == 2 ? 1.9 + Double(index) * 0.35 : 1)
                            .opacity(phase == 1 ? 0.55 : 0)
                    } animation: { phase in
                        phase == 2 ? .easeOut(duration: 0.9).delay(Double(index) * 0.12)
                                   : .linear(duration: 0.01)
                    }
            }

            VStack(spacing: 0) {
                // Plunger
                VStack(spacing: -2) {
                    Circle()
                        .fill(RadialGradient(colors: [Pouch.goldHi, Pouch.goldLow],
                                             center: .init(x: 0.35, y: 0.3),
                                             startRadius: 1, endRadius: 22))
                        .frame(width: 34, height: 34)
                    Rectangle()
                        .fill(LinearGradient(colors: [Pouch.goldLow, Pouch.goldHi, Pouch.goldLow],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: 10, height: 22)
                }
                .offset(y: pressed ? 14 : 0)
                .zIndex(-1)

                // Dome
                DomeShape()
                    .fill(
                        RadialGradient(colors: [Pouch.goldHi, Pouch.goldMid, Pouch.goldLow],
                                       center: .init(x: 0.32, y: 0.3),
                                       startRadius: 6, endRadius: 190)
                    )
                    .overlay(DomeShape().stroke(Pouch.goldDark.opacity(0.7), lineWidth: 1.5))
                    .frame(width: 230, height: 122)

                // Base
                Capsule()
                    .fill(LinearGradient(colors: [Pouch.leather, .black],
                                         startPoint: .top, endPoint: .bottom))
                    .overlay(Capsule().strokeBorder(Pouch.goldLow.opacity(0.6), lineWidth: 1))
                    .frame(width: 262, height: 26)
            }
            .scaleEffect(pressed ? 0.985 : 1, anchor: .bottom)
            .shadow(color: .black.opacity(0.55), radius: 16, y: 10)
            .animation(.spring(duration: 0.12), value: pressed)
        }
        .frame(height: 380)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !pressed else { return }
                    pressed = true
                    ring()
                }
                .onEnded { _ in pressed = false }
        )
        .accessibilityElement()
        .accessibilityLabel("탁상 벨")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ring() }
    }

    private func ring() {
        rings += 1
        SoundEngine.shared.noiseBurst(gain: 0.05, decaySeconds: 0.02)
        SoundEngine.shared.ping([2217, 5290, 8650], gain: 0.11, decaySeconds: 1.8)
        Haptics.snap()
    }
}

private struct DomeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.midX, y: 0),
                      control1: CGPoint(x: 0, y: rect.height * 0.35),
                      control2: CGPoint(x: rect.width * 0.22, y: 0))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.maxY),
                      control1: CGPoint(x: rect.width * 0.78, y: 0),
                      control2: CGPoint(x: rect.maxX, y: rect.height * 0.35))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack { DeskBellView() }
}
