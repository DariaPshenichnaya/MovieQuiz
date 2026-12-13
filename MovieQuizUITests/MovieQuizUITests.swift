import XCTest

final class MovieQuizUITests: XCTestCase {
    private let alertTitle = "Этот раунд окончен!"
    private let restartTitle = "Сыграть еще раз"

    @MainActor
    func testYesChangesPosterAndCounter() {
        checkPosterChanges(afterTapping: "yesButton")
    }

    @MainActor
    func testNoChangesPosterAndCounter() {
        checkPosterChanges(afterTapping: "noButton")
    }

    @MainActor
    func testShowsResultsAtEndOfRound() {
        let app = launchQuiz()
        defer { app.terminate() }
        finishRound(in: app)

        let alert = app.alerts[alertTitle]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        XCTAssertTrue(alert.staticTexts[alertTitle].exists)
        XCTAssertTrue(alert.buttons[restartTitle].exists)
        XCTAssertTrue(alert.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "10/10")).firstMatch.exists)
    }

    @MainActor
    func testRestartDismissesAlertAndResetsCounter() {
        let app = launchQuiz()
        defer { app.terminate() }
        finishRound(in: app)

        let alert = app.alerts[alertTitle]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons[restartTitle].tap()

        waitForQuestion(1, in: app)
        XCTAssertFalse(alert.exists)
    }

    @MainActor
    private func launchQuiz() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()
        waitForQuestion(1, in: app)
        return app
    }

    @MainActor
    private func checkPosterChanges(afterTapping buttonID: String) {
        let app = launchQuiz()
        defer { app.terminate() }
        let poster = app.images["moviePoster"]
        XCTAssertTrue(poster.exists)
        let firstPoster = poster.screenshot().pngRepresentation

        app.buttons[buttonID].tap()

        waitForQuestion(2, in: app)
        XCTAssertTrue(poster.exists)
        XCTAssertNotEqual(poster.screenshot().pngRepresentation, firstPoster)
    }

    @MainActor
    private func finishRound(in app: XCUIApplication) {
        for index in 1...10 {
            waitForQuestion(index, in: app)
            app.buttons["yesButton"].tap()
        }
    }

    @MainActor
    private func waitForQuestion(_ index: Int, in app: XCUIApplication) {
        let counter = app.staticTexts["indexLabel"]
        let predicate = NSPredicate(format: "label == %@", "\(index)/10")
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: counter)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed)
    }
}
