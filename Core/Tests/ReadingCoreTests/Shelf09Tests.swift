import XCTest
@testable import ReadingCore

/// The rules of version 0.9, one small test each.
final class Shelf09Tests: XCTestCase {
    func testTappingTheCurrentStarKeepsTheRating() {
        XCTAssertEqual(StarRule.tap(3, current: 3), 3, "the current star keeps the rating (it dropped to 2 before 0.9)")
        XCTAssertEqual(StarRule.tap(5, current: 2), 5)
        XCTAssertEqual(StarRule.tap(1, current: 4), 1)
        XCTAssertEqual(StarRule.cleared, 0, "only Clear removes the stars")
    }

    func testEveryStoreHasItsOwnSign() {
        let signs = BookStore.allCases.map(\.short)
        XCTAssertEqual(Set(signs).count, BookStore.allCases.count, "no two stores share a sign")
        XCTAssertFalse(signs.contains(""))
        XCTAssertEqual(Set(BookStore.keyOrder), Set(BookStore.allCases), "the key names every store")
    }
}
