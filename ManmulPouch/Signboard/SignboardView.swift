import SwiftUI
import UIKit

/// An LED signboard: type a few words, fill the screen with them.
struct SignboardView: View {
    @AppStorage("sign.text") private var message = ""
    @AppStorage("sign.color") private var colorIndex = 0
    @AppStorage("sign.scrolls") private var scrolls = true
    @State private var showing = Pouch.demo && UserDefaults.standard.bool(forKey: "demo.sign")
    @FocusState private var typing: Bool

    static let colors: [Color] = [
        Color(red: 1.0, green: 0.72, blue: 0.1),    // amber
        Color(red: 1.0, green: 0.22, blue: 0.2),    // red
        Color(red: 0.3, green: 1.0, blue: 0.4),     // green
        Color(red: 0.35, green: 0.8, blue: 1.0),    // blue
        Color(red: 1.0, green: 0.45, blue: 0.8),    // pink
        .white,
    ]

    private var color: Color { Self.colors[min(max(0, colorIndex), Self.colors.count - 1)] }
    private var shownText: String {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? String(localized: "여기예요") : trimmed
    }

    var body: some View {
        ZStack {
            FeltBackground()
                .onTapGesture { typing = false }

            VStack(spacing: 0) {
                PropHeader(title: "전광판", caption: "멀리서 알릴 때")
                    .padding(.top, 8)

                LEDBoard(text: shownText, color: color, scrolls: scrolls)
                    .frame(height: 130)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Pouch.goldLow.opacity(0.6), lineWidth: 1))
                    .shadow(color: .black.opacity(0.5), radius: 10, y: 5)
                    .padding(.top, 26)

                TextField("", text: $message,
                          prompt: Text("보여 줄 글자").foregroundStyle(Pouch.boneDim.opacity(0.7)))
                    .focused($typing)
                    .submitLabel(.done)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Pouch.bone)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background {
                        RoundedRectangle(cornerRadius: 14).fill(Pouch.leather)
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Pouch.goldLow.opacity(0.5), lineWidth: 1)
                    }
                    .padding(.top, 20)

                HStack(spacing: 14) {
                    ForEach(Self.colors.indices, id: \.self) { index in
                        Button {
                            colorIndex = index
                            Haptics.tap()
                        } label: {
                            Circle()
                                .fill(Self.colors[index])
                                .frame(width: 30, height: 30)
                                .overlay {
                                    Circle()
                                        .strokeBorder(Pouch.bone, lineWidth: 2)
                                        .padding(-5)
                                        .opacity(colorIndex == index ? 1 : 0)
                                }
                        }
                        .accessibilityLabel(Text("색 \(index + 1)"))
                        .accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                    }
                }
                .padding(.top, 24)

                Picker("움직임", selection: $scrolls) {
                    Text("흐르는 글자").tag(true)
                    Text("멈춘 글자").tag(false)
                }
                .pickerStyle(.segmented)
                .padding(.top, 24)

                Spacer(minLength: 0)

                HintText("화면을 가로로 가득 채웁니다 · 다시 누르면 닫힙니다")
                    .padding(.bottom, 16)

                Button("크게 띄우기") {
                    typing = false
                    showing = true
                }
                .buttonStyle(PouchButtonStyle())
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showing) {
            GeometryReader { proxy in
                // The app stays in portrait, so the board itself lies on its side.
                LEDBoard(text: shownText, color: color, scrolls: scrolls)
                    .frame(width: proxy.size.height, height: proxy.size.width)
                    .rotationEffect(.degrees(90))
                    .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
            .ignoresSafeArea()
            .background(.black)
            .statusBarHidden()
            .persistentSystemOverlays(.hidden)
            .onTapGesture { showing = false }
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
            .accessibilityLabel(Text(verbatim: shownText))
            .accessibilityAddTraits(.isButton)
        }
    }
}

// MARK: - LED board

struct LEDBoard: View {
    let text: String
    let color: Color
    let scrolls: Bool

    var body: some View {
        TimelineView(.animation(paused: !scrolls)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))

                var fontSize = size.height * 0.62
                func resolve() -> GraphicsContext.ResolvedText {
                    context.resolve(
                        Text(verbatim: text)
                            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                            .foregroundColor(color))
                }
                let unbounded = CGSize(width: CGFloat.infinity, height: size.height)
                var glyphs = resolve()
                var width = glyphs.measure(in: unbounded).width

                var point = CGPoint(x: size.width / 2, y: size.height / 2)
                var anchor = UnitPoint.center
                if scrolls {
                    let span = width + size.width
                    let travelled = (time * size.height * 0.9)
                        .truncatingRemainder(dividingBy: span)
                    point.x = size.width - travelled
                    anchor = .leading
                } else if width > size.width * 0.92 {
                    fontSize *= size.width * 0.92 / width
                    glyphs = resolve()
                    width = glyphs.measure(in: unbounded).width
                }

                // Glow underneath, crisp letters on top.
                context.drawLayer { layer in
                    layer.addFilter(.blur(radius: size.height * 0.05))
                    layer.opacity = 0.7
                    layer.draw(glyphs, at: point, anchor: anchor)
                }
                context.draw(glyphs, at: point, anchor: anchor)

                // Dark grid on top turns the letters into LED dots.
                let pitch = max(3, size.height / 30)
                var grid = Path()
                var x = pitch
                while x < size.width {
                    grid.move(to: CGPoint(x: x, y: 0))
                    grid.addLine(to: CGPoint(x: x, y: size.height))
                    x += pitch
                }
                var y = pitch
                while y < size.height {
                    grid.move(to: CGPoint(x: 0, y: y))
                    grid.addLine(to: CGPoint(x: size.width, y: y))
                    y += pitch
                }
                context.stroke(grid, with: .color(.black), lineWidth: pitch * 0.3)
            }
        }
        .background(.black)
    }
}

#Preview {
    NavigationStack { SignboardView() }
}
