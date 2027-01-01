import LeeoKit
import SwiftUI

@main
struct ManmulPouchApp: App {
    init() { LeeoKit.bootstrap(PouchSpec.self) }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(.dark)
                .task { await TipJar.shared.start() }
                .leeoCelebrations(appName: PouchSpec.displayName)
                .leeoSatisfactionCheck(PouchSpec.self)
                .leeoFeedbackReplyNotice(PouchSpec.self)
        }
    }
}

// MARK: - Everything in the pouch, in the order it is shown

enum Prop: String, CaseIterable, Identifiable {
    case coin, dice, lots, referee, counter, hourglass, bell, sign, candle, popper

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .coin: "황금 동전"
        case .dice: "주사위"
        case .lots: "제비뽑기"
        case .referee: "심판 세트"
        case .counter: "계수기"
        case .hourglass: "모래시계"
        case .bell: "탁상 벨"
        case .sign: "전광판"
        case .candle: "생일초"
        case .popper: "폭죽"
        }
    }

    var subtitle: LocalizedStringKey {
        switch self {
        case .coin: "앞 아니면 뒤"
        case .dice: "하나부터 여섯 개"
        case .lots: "한 명만 당첨"
        case .referee: "호루라기와 카드"
        case .counter: "눌러서 세기"
        case .hourglass: "뒤집어서 시간 재기"
        case .bell: "눌러서 부르기"
        case .sign: "멀리서도 보이는 글자"
        case .candle: "불어서 끄는 촛불"
        case .popper: "당겨서 터뜨리기"
        }
    }

    @ViewBuilder var icon: some View {
        switch self {
        case .coin: MiniCoinIcon()
        case .dice: MiniDiceIcon()
        case .lots: MiniLotsIcon()
        case .referee: MiniRefereeIcon()
        case .counter: MiniCounterIcon()
        case .hourglass: MiniSymbolIcon(name: "hourglass")
        case .bell: MiniSymbolIcon(name: "bell.fill")
        case .sign: MiniSignIcon()
        case .candle: MiniCandleIcon()
        case .popper: MiniSymbolIcon(name: "party.popper.fill")
        }
    }

    @ViewBuilder var screen: some View {
        switch self {
        case .coin: CoinFlipView()
        case .dice: DiceView()
        case .lots: DrawLotsView()
        case .referee: RefereeView()
        case .counter: TallyCounterView()
        case .hourglass: HourglassView()
        case .bell: DeskBellView()
        case .sign: SignboardView()
        case .candle: CandleView()
        case .popper: PartyPopperView()
        }
    }
}

// MARK: - Home (the pouch)

struct HomeView: View {
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    /// `-prop bell` on the command line opens that prop directly (used for screenshots).
    @State private var path = [UserDefaults.standard.string(forKey: "prop")].compactMap { $0.flatMap(Prop.init) }

    @State private var showsSupport = false

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                FeltBackground()

                ScrollView {
                    VStack(spacing: 0) {
                        header
                            .padding(.top, 10)
                            .padding(.bottom, 22)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Prop.allCases) { prop in
                                NavigationLink(value: prop) {
                                    ItemPlaque(title: prop.title, subtitle: prop.subtitle) { prop.icon }
                                }
                            }
                        }
                        .padding(.horizontal, 18)

                        Text("동전과 주사위, 제비는 누구도 미리 알 수 없게 정해집니다")
                            .font(.system(size: 11, weight: .light))
                            .tracking(1)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Pouch.boneDim.opacity(0.7))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 26)

                        VStack(spacing: 18) {
                            TipMenu()
                            Button { showsSupport = true } label: {
                                Label("의견과 지원", systemImage: "envelope").font(.body)
                            }
                        }
                        .padding(.bottom, 26)
                    }
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Prop.self) { $0.screen }
        }
        .tint(Pouch.goldMid)
        .sheet(isPresented: $showsSupport) { SupportView() }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Text("필요할 때 꺼내 쓰는 소품")
                .font(.system(size: 11, weight: .light))
                .tracking(5)
                .foregroundStyle(Pouch.boneDim)
            Text("만물 주머니")
                .font(.system(size: 34, weight: .bold))
                .tracking(8)
                .foregroundStyle(Pouch.bone)
                .shadow(color: .black.opacity(0.6), radius: 0, y: 1)
            Rectangle()
                .fill(Pouch.goldMid)
                .frame(width: 44, height: 1)
                .padding(.top, 4)
        }
    }
}

// MARK: - Leather plaque tile

struct ItemPlaque<Icon: View>: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    @ViewBuilder let icon: () -> Icon

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Pouch.feltDeep, .black.opacity(0.85)],
                            center: .center, startRadius: 2, endRadius: 40
                        )
                    )
                Circle()
                    .strokeBorder(Pouch.goldLow, lineWidth: 1)
                icon()
                    .frame(width: 40, height: 40)
            }
            .frame(width: 56, height: 56)

            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(Pouch.bone)
                Text(subtitle)
                    .font(.system(size: 11, weight: .light))
                    .foregroundStyle(Pouch.boneDim)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        colors: [Pouch.leather, Pouch.leather.opacity(0.75)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.5), radius: 10, y: 5)
            // Stitched border, like a leather pouch seam
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(
                    Pouch.goldLow.opacity(0.55),
                    style: StrokeStyle(lineWidth: 1.2, dash: [4, 5])
                )
                .padding(5)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Mini icons

struct MiniCoinIcon: View {
    var body: some View {
        ZStack {
            Circle().fill(
                RadialGradient(colors: [Pouch.goldHi, Pouch.goldMid, Pouch.goldLow],
                               center: .init(x: 0.38, y: 0.32), startRadius: 1, endRadius: 26)
            )
            Circle().strokeBorder(Pouch.goldHi.opacity(0.8), lineWidth: 1).padding(3)
            Image(systemName: "sun.max.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Pouch.goldDark)
        }
    }
}

struct MiniRefereeIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color(red: 0.85, green: 0.13, blue: 0.13))
                .frame(width: 15, height: 21)
                .rotationEffect(.degrees(12))
                .offset(x: 8, y: -2)
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color(red: 0.98, green: 0.82, blue: 0.1))
                .frame(width: 15, height: 21)
                .rotationEffect(.degrees(-8))
                .offset(x: -1, y: 1)
            WhistleShape()
                .fill(
                    LinearGradient(colors: [Pouch.goldHi, Pouch.goldLow],
                                   startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 24, height: 16)
                .rotationEffect(.degrees(-16))
                .offset(x: -9, y: 9)
        }
    }
}

struct MiniDiceIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(
                    LinearGradient(colors: [Pouch.bone, Color(red: 0.78, green: 0.74, blue: 0.64)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            PipsView(value: 5, pipColor: Pouch.goldDark)
                .padding(6)
        }
        .frame(width: 32, height: 32)
        .rotationEffect(.degrees(-8))
    }
}

struct MiniCandleIcon: View {
    var body: some View {
        VStack(spacing: 0) {
            FlameShape()
                .fill(
                    LinearGradient(colors: [Color(red: 1.0, green: 0.85, blue: 0.35),
                                            Color(red: 1.0, green: 0.5, blue: 0.1)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 11, height: 16)
            Capsule()
                .fill(.black.opacity(0.8))
                .frame(width: 1.5, height: 3)
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(colors: [Pouch.bone,
                                            Color(red: 0.8, green: 0.73, blue: 0.6)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .overlay {
                    Rectangle()
                        .fill(Pouch.goldMid.opacity(0.85))
                        .frame(height: 2.5)
                        .rotationEffect(.degrees(-28))
                }
                .clipShape(RoundedRectangle(cornerRadius: 2))
                .frame(width: 8, height: 18)
        }
    }
}

struct MiniSymbolIcon: View {
    let name: String
    var body: some View {
        Image(systemName: name)
            .font(.system(size: 27, weight: .semibold))
            .foregroundStyle(
                LinearGradient(colors: [Pouch.goldHi, Pouch.goldMid],
                               startPoint: .top, endPoint: .bottom)
            )
    }
}

struct MiniCounterIcon: View {
    var body: some View {
        Text(verbatim: "007")
            .font(.system(size: 15, weight: .bold, design: .monospaced))
            .foregroundStyle(Pouch.bone)
            .padding(.horizontal, 4)
            .padding(.vertical, 3)
            .background {
                RoundedRectangle(cornerRadius: 4).fill(.black)
                RoundedRectangle(cornerRadius: 4).strokeBorder(Pouch.goldMid, lineWidth: 1.5)
            }
    }
}

struct MiniSignIcon: View {
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { _ in
                Circle().fill(Color(red: 1.0, green: 0.72, blue: 0.1)).frame(width: 6, height: 6)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 4).fill(.black)
            RoundedRectangle(cornerRadius: 4).strokeBorder(Pouch.goldLow, lineWidth: 1)
        }
    }
}

struct MiniLotsIcon: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                VStack(spacing: 0) {
                    Rectangle().fill(index == 1 ? Pouch.red : Pouch.bone).frame(height: 8)
                    Rectangle().fill(Pouch.bone)
                }
                .frame(width: 6, height: index == 1 ? 34 : 26)
                .clipShape(RoundedRectangle(cornerRadius: 2))
            }
        }
    }
}

#Preview {
    HomeView()
}
