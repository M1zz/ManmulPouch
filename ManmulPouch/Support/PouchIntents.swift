import AppIntents

/// 앱을 열지 않고 동전을 던진다.
struct FlipCoinIntent: AppIntent {
    static let title: LocalizedStringResource = "동전 던지기"
    static let description = IntentDescription("동전을 던져 앞뒤를 알려 줍니다.")

    func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
        let heads = FateRandom.coin()
        return .result(value: heads, dialog: heads ? "앞면이 나왔어요." : "뒷면이 나왔어요.")
    }
}

/// 앱을 열지 않고 주사위를 굴린다.
struct RollDieIntent: AppIntent {
    static let title: LocalizedStringResource = "주사위 굴리기"
    static let description = IntentDescription("주사위 하나를 굴려 나온 눈을 알려 줍니다.")

    func perform() async throws -> some IntentResult & ReturnsValue<Int> & ProvidesDialog {
        let value = FateRandom.die()
        return .result(value: value, dialog: "나온 눈: \(value)")
    }
}

struct PouchShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: FlipCoinIntent(), phrases: ["Flip a coin with \(.applicationName)"],
                    shortTitle: "동전 던지기", systemImageName: "circle.circle")
        AppShortcut(intent: RollDieIntent(), phrases: ["Roll a die with \(.applicationName)"],
                    shortTitle: "주사위 굴리기", systemImageName: "dice")
    }
}
