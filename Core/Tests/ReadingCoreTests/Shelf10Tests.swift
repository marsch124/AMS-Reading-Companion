import XCTest
@testable import ReadingCore

/// The rules of version 0.10: no teal, no mint, and one colour for one meaning.
final class Shelf10Tests: XCTestCase {
    func testNoShelfNoteKindOrNumberLineUsesTealOrMint() {
        let banned: Set<String> = ["teal", "mint", "cyan"]
        XCTAssertTrue(NoteKind.start.allSatisfy { !banned.contains($0.colour) })
        XCTAssertEqual(NoteKind.start.first { $0.id == "thought" }?.colour, "gold")
        XCTAssertFalse(NoteKind.ownColours.contains { banned.contains($0) })
        let data = LibraryData.sample
        let shelves = data.shelves()
        XCTAssertFalse(shelves.isEmpty)
        XCTAssertTrue(shelves.allSatisfy { !banned.contains($0.colour) })
        let n = data.numbers()
        XCTAssertTrue((n.kinds + n.languages + n.stores + n.reading).allSatisfy { !banned.contains($0.colour) })
        // Lock-free keeps its own colour, which no other shelf uses.
        let lock = shelves.first { $0.id == "lockfree" }
        if let lock { XCTAssertEqual(lock.colour, "lime"); XCTAssertEqual(shelves.filter { $0.colour == "lime" }.count, 1) }
    }
}
