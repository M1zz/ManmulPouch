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

    /// 의견과 지원 ▸ 앞으로 만들 기능. id 는 바꾸지 않는다.
    static var roadmap: [LeeoRoadmapItem] {[
        .init(id: "lots.names", status: .planned,
              title: String(localized: "이름으로 제비뽑기"),
              detail: String(localized: "이름을 적어 두고 그중에서 한 명을 뽑습니다.")),
    ]}
}
