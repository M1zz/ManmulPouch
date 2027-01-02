import Foundation
import LeeoKit

/// LeeoKit 계약. 의견 · 리뷰 요청 · 사용 통계 · 크래시 진단 · 백업이 여기서 켜진다.
/// 팁은 아무 기능도 열지 않으므로 앱은 무료다 (`TipJar`).
enum PouchSpec: LeeoAppSpec {
    static let appName = "만물 주머니"
    static let developerEmail = "leeo@kakao.com"

    static let feedback = LeeoFeedbackConfig(
        containerIdentifier: "iCloud.com.Ysoup.FeedbackHub",
        appIdentifier: "com.leeo.manmulpouch"
    )

    private static let isKorean = Bundle.main.preferredLocalizations.first == "ko"
    static let legal = LeeoLegalConfig(
        privacyURL: URL(string: "https://m1zz.github.io/ManmulPouch/\(isKorean ? "" : "en/")privacy.html")!,
        supportURL: URL(string: "https://m1zz.github.io/ManmulPouch/\(isKorean ? "" : "en/")support.html")!,
        createsAccounts: false
    )

    static let monetization = LeeoMonetization.free
    static let analytics: any LeeoAnalytics = LeeoUsageAnalytics(spec: PouchSpec.self)

    static let capabilities = LeeoCapabilities(
        implemented: [.crashReporting, .analytics, .feedbackChannel, .policyLinks, .supportPage, .automatedTests],
        notApplicable: [.accountDeletion: "No accounts."]
    )

    /// 앞으로 만들 기능. id 는 바꾸지 않는다.
    static var roadmap: [LeeoRoadmapItem] {[
        .init(id: "dice.history", status: .building,
              title: String(localized: "주사위 지난 결과 보기"),
              detail: String(localized: "주사위를 여러 번 굴릴 때 앞서 나온 합계 다섯 개를 함께 보여 줍니다."),
              preview: true),
    ]}
}
