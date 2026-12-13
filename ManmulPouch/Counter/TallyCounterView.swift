import SwiftUI

/// A hand tally counter: press the thumb button, the number goes up.
struct TallyCounterView: View {
    @AppStorage("tally.count") private var count = 0
    @State private var pressed = false
    @State private var confirmingReset = false

    var body: some View {
        ZStack {
            FeltBackground()

            VStack(spacing: 0) {
                PropHeader(title: "계수기", caption: "하나씩 셀 때")
                    .padding(.top, 8)

                Spacer()

                counterBody

                Spacer()

                HintText("어디든 누르면 하나 올라갑니다")
                    .padding(.bottom, 16)

                HStack(spacing: 12) {
                    Button("하나 빼기") {
                        guard count > 0 else { return }
                        count -= 1
                        Haptics.tap()
                    }
                    Button("0으로") { confirmingReset = true }
                }
                .buttonStyle(PouchButtonStyle(prominent: false))
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .confirmationDialog("숫자를 0으로 되돌릴까요?", isPresented: $confirmingReset,
                            titleVisibility: .visible) {
            Button("0으로 되돌리기", role: .destructive) {
                count = 0
                Haptics.warning()
            }
        }
    }

    private var counterBody: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(colors: [Pouch.goldHi, Pouch.goldMid, Pouch.goldLow],
                                   center: .init(x: 0.36, y: 0.28), startRadius: 6, endRadius: 250)
                )
                .overlay(Circle().strokeBorder(Pouch.goldDark.opacity(0.7), lineWidth: 2))
                .shadow(color: .black.opacity(0.55), radius: 18, y: 10)

            VStack(spacing: 26) {
                // Number window
                Text(verbatim: String(format: "%04d", count % 10000))
                    .font(.system(size: 54, weight: .bold, design: .monospaced))
                    .foregroundStyle(Pouch.bone)
                    .contentTransition(.numericText(value: Double(count)))
                    .animation(.snappy(duration: 0.18), value: count)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 10).fill(.black.opacity(0.82))
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(Pouch.goldDark, lineWidth: 2)
                    }

                // Thumb button
                Circle()
                    .fill(
                        RadialGradient(colors: [Pouch.bone, Color(red: 0.72, green: 0.68, blue: 0.58)],
                                       center: .init(x: 0.4, y: 0.3), startRadius: 2, endRadius: 50)
                    )
                    .overlay(Circle().strokeBorder(Pouch.goldDark.opacity(0.6), lineWidth: 2))
                    .frame(width: 78, height: 78)
                    .scaleEffect(pressed ? 0.9 : 1)
                    .shadow(color: .black.opacity(0.45), radius: pressed ? 2 : 6, y: pressed ? 1 : 4)
                    .animation(.spring(duration: 0.12), value: pressed)
            }
            .offset(y: 10)
        }
        .frame(width: 270, height: 270)
        .padding(40)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !pressed else { return }
                    pressed = true
                    count += 1
                    SoundEngine.shared.cardSnap()
                    Haptics.snap()
                }
                .onEnded { _ in pressed = false }
        )
        .accessibilityElement()
        .accessibilityLabel("계수기")
        .accessibilityValue(Text(verbatim: "\(count)"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { count += 1 }
    }
}

#Preview {
    NavigationStack { TallyCounterView() }
}
