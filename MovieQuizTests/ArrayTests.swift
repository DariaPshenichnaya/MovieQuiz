import XCTest
@testable import MovieQuiz

final class ArrayTests: XCTestCase {
    func testReturnsElementAtValidIndex() {
        XCTAssertEqual(["A", "B"][safe: 1], "B")
    }

    func testReturnsNilForNegativeIndex() {
        XCTAssertNil(["A", "B"][safe: -1])
    }

    func testReturnsNilForIndexEqualToCount() {
        XCTAssertNil(["A", "B"][safe: 2])
    }

    func testReturnsNilForEmptyArray() {
        XCTAssertNil([String]()[safe: 0])
    }
}
