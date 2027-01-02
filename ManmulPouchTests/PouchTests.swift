import LeeoKit
import XCTest
@testable import ManmulPouch

final class PouchTests: XCTestCase {
    func testSpecIsReleasable() {
        let errors = LeeoPreflight.audit(PouchSpec.self).filter { $0.severity == .error }
        XCTAssertTrue(errors.isEmpty, "\(errors)")
    }

    /// 지금 결과는 빼고, 그 앞의 다섯 번을 최근 것부터 보여 준다.
    func testRollHistoryShowsFiveEarlierTotals() {
        var history = RollHistory()
        history.add(1)
        XCTAssertEqual(history.earlier, [])
        (2...8).forEach { history.add($0) }
        XCTAssertEqual(history.earlier, [7, 6, 5, 4, 3])
    }

    /// 6,000번에 한 번이라도 어긋날 확률이 사실상 없는 넉넉한 범위로 본다.
    func testCoinAndDieAreFair() {
        let heads = (0..<6000).filter { _ in FateRandom.coin() }.count
        XCTAssertTrue((2600...3400).contains(heads), "앞면 \(heads)")
        let rolls = Dictionary(grouping: (0..<6000).map { _ in FateRandom.die() }, by: { $0 }).mapValues(\.count)
        XCTAssertEqual(Set(rolls.keys), Set(1...6))
        for (face, count) in rolls { XCTAssertTrue((750...1250).contains(count), "\(face): \(count)") }
    }
}
