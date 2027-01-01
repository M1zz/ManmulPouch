import LeeoKit
import SwiftUI

/// Drawing lots: a cup of sticks, exactly one has a red tip.
struct DrawLotsView: View {
    @State private var count = 4
    @State private var winner = FateRandom.die(sides: 4) - 1
    @State private var drawn: Set<Int> = []

    private var winnerFound: Bool { drawn.contains(winner) }

    var body: some View {
        ZStack {
            FeltBackground()

            VStack(spacing: 0) {
                PropHeader(title: "제비뽑기", caption: "한 명을 정할 때")
                    .padding(.top, 8)

                VStack(spacing: 8) {
                    ChipPicker(values: Array(2...8), selection: $count)
                    Text("명")
                        .font(.system(size: 11, weight: .light))
                        .tracking(4)
                        .foregroundStyle(Pouch.boneDim)
                }
                .padding(.top, 22)

                Spacer(minLength: 0)

                Text(winnerFound ? "당첨" : drawn.isEmpty ? " " : "꽝")
                    .font(.system(size: 46, weight: .bold, design: .serif))
                    .tracking(8)
                    .foregroundStyle(winnerFound ? Pouch.goldHi : Pouch.boneDim)
                    .shadow(color: Pouch.goldMid.opacity(winnerFound ? 0.4 : 0), radius: 20)
                    .id(drawn.count)
                    .transition(.scale(scale: 0.7).combined(with: .opacity))
                    .frame(height: 60)

                cup
                    .padding(.top, 8)

                Spacer(minLength: 0)

                HintText(winnerFound ? "빨간 제비가 나왔습니다" : "돌아가며 제비를 하나씩 뽑으세요")
                    .padding(.bottom, 16)

                Button("다시 섞기") { shuffle() }
                    .buttonStyle(PouchButtonStyle(prominent: winnerFound))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onChange(of: count) { shuffle() }
        .onAppear {
            guard Pouch.demo else { return }
            winner = 2
            drawn = [0, 2]
        }
    }

    private var cup: some View {
        ZStack(alignment: .bottom) {
            HStack(alignment: .bottom, spacing: 9) {
                ForEach(0..<count, id: \.self) { index in
                    stick(index)
                }
            }
            .padding(.bottom, 14)

            // The cup hides every tip until a stick is pulled up.
            CupShape()
                .fill(LinearGradient(colors: [Pouch.leather, Color(red: 0.1, green: 0.06, blue: 0.045)],
                                     startPoint: .top, endPoint: .bottom))
                .overlay {
                    CupShape()
                        .stroke(Pouch.goldLow.opacity(0.55),
                                style: StrokeStyle(lineWidth: 1.2, dash: [4, 5]))
                        .padding(6)
                }
                .frame(width: 300, height: 150)
                .shadow(color: .black.opacity(0.5), radius: 12, y: 8)
                .allowsHitTesting(false)
        }
        .frame(height: 380, alignment: .bottom)
    }

    private func stick(_ index: Int) -> some View {
        let pulled = drawn.contains(index)
        return VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 5)
                .fill(LinearGradient(colors: [Pouch.bone, Color(red: 0.78, green: 0.72, blue: 0.58)],
                                     startPoint: .leading, endPoint: .trailing))
            Rectangle()
                .fill(index == winner ? Pouch.red : Color(red: 0.78, green: 0.72, blue: 0.58))
                .frame(height: 46)
                .clipShape(.rect(bottomLeadingRadius: 5, bottomTrailingRadius: 5))
        }
        .frame(width: 22, height: 200)
        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
        .offset(y: pulled ? -138 : CGFloat((index * 37) % 23) - 11)
        .onTapGesture { draw(index) }
        .accessibilityElement()
        .accessibilityLabel(Text("제비 \(index + 1)"))
        .accessibilityValue(pulled ? Text(index == winner ? "당첨" : "꽝") : Text(""))
        .accessibilityAddTraits(.isButton)
    }

    private func draw(_ index: Int) {
        guard !drawn.contains(index), !winnerFound else { return }
        SoundEngine.shared.cardWhoosh()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            _ = drawn.insert(index)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            if index == winner {
                LeeoAnalyticsCenter.track(.coreAction("prop"))
                LeeoEngagement.shared.registerSignificantEvent()
                SoundEngine.shared.revealChime()
                Haptics.success()
            } else {
                SoundEngine.shared.diceClack()
                Haptics.tap()
            }
        }
    }

    private func shuffle() {
        SoundEngine.shared.diceClack()
        Haptics.click()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { drawn = [] }
        winner = FateRandom.die(sides: count) - 1
    }
}

private struct CupShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let taper = rect.width * 0.09
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX - taper, y: rect.maxY - 16))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - taper - 16, y: rect.maxY),
                          control: CGPoint(x: rect.maxX - taper - 2, y: rect.maxY))
        path.addLine(to: CGPoint(x: taper + 16, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: taper, y: rect.maxY - 16),
                          control: CGPoint(x: taper + 2, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack { DrawLotsView() }
}
