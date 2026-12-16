import FocusPulseCore
import Foundation
import XCTest

final class FocusPulseCoreTests: XCTestCase {
    private var utcCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    func testInitialPomodoroStateFormats25Minutes() {
        let state = PomodoroTimerState()
        XCTAssertEqual(state.phase, .focus)
        XCTAssertEqual(state.formattedTime, "25:00")
        XCTAssertEqual(state.progress, 0.0, accuracy: 0.001)
        XCTAssertFalse(state.isRunning)
    }

    func testTickDecrementsAndCompletesPhase() {
        var state = PomodoroTimerState(phase: .focus, customDurationSeconds: 10)
        state.start()

        let finishedHalfway = state.tick(seconds: 5)
        XCTAssertFalse(finishedHalfway)
        XCTAssertEqual(state.remainingSeconds, 5)
        XCTAssertEqual(state.progress, 0.5, accuracy: 0.001)

        let finished = state.tick(seconds: 5)
        XCTAssertTrue(finished)
        XCTAssertEqual(state.remainingSeconds, 0)
        XCTAssertFalse(state.isRunning)
    }

    func testEveryFourthFocusRoundTransitionsToLongBreak() {
        var state = PomodoroTimerState()

        for expectedBreak in [PomodoroPhase.shortBreak, .shortBreak, .shortBreak, .longBreak] {
            state.advanceToNextPhase()
            XCTAssertEqual(state.phase, expectedBreak)
            state.advanceToNextPhase()
            XCTAssertEqual(state.phase, .focus)
        }

        XCTAssertEqual(state.completedFocusRounds, 4)
    }

    func testResetRestoresFullPhaseDuration() {
        var state = PomodoroTimerState(phase: .focus, customDurationSeconds: 60)
        state.start()
        state.tick(seconds: 25)
        state.reset(to: .shortBreak)

        XCTAssertEqual(state.phase, .shortBreak)
        XCTAssertEqual(state.remainingSeconds, 300)
        XCTAssertFalse(state.isRunning)
    }

    func testStreakCountsConsecutiveActiveDays() {
        let cal = utcCalendar
        let ref = Date(timeIntervalSince1970: 1_797_412_800) // 2026-12-16 12:00 UTC
        let day1 = cal.date(byAdding: .day, value: -1, to: ref)!
        let day2 = cal.date(byAdding: .day, value: -2, to: ref)!
        let olderGapDay = cal.date(byAdding: .day, value: -5, to: ref)!

        let sessions = [
            FocusSession(title: "Today", category: .deepCoding, durationMinutes: 25, completedAt: ref),
            FocusSession(title: "Yesterday", category: .architecture, durationMinutes: 50, completedAt: day1),
            FocusSession(title: "2 Days Ago", category: .learning, durationMinutes: 25, completedAt: day2),
            FocusSession(title: "Gap Day", category: .codeReview, durationMinutes: 25, completedAt: olderGapDay),
        ]

        let summary = FocusAnalyticsCalculator.summarize(
            sessions: sessions,
            referenceDate: ref,
            calendar: cal
        )

        XCTAssertEqual(summary.currentStreakDays, 3)
    }

    func testSummarizeBuildsSevenDayChartAndCategoryTotals() {
        let cal = utcCalendar
        let ref = Date(timeIntervalSince1970: 1_797_412_800)
        let sessions = [
            FocusSession(title: "A", category: .deepCoding, durationMinutes: 50, completedAt: ref),
            FocusSession(title: "B", category: .architecture, durationMinutes: 25, completedAt: ref),
        ]

        let summary = FocusAnalyticsCalculator.summarize(
            sessions: sessions,
            referenceDate: ref,
            dailyGoalMinutes: 100,
            calendar: cal
        )

        XCTAssertEqual(summary.todayMinutes, 75)
        XCTAssertEqual(summary.dailyGoalProgress, 0.75, accuracy: 0.001)
        XCTAssertEqual(summary.last7Days.count, 7)
        XCTAssertEqual(summary.last7Days.last?.minutes, 75)
        XCTAssertEqual(summary.minutesByCategory[.deepCoding], 50)
        XCTAssertEqual(summary.minutesByCategory[.architecture], 25)
    }

    func testJSONRepositoryPersistsAndReloadsSessionsAtomically() throws {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("focuspulse_test_\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let repo = JSONFocusRepository(fileURL: tempURL)
        let stamp = Date(timeIntervalSince1970: 1_797_412_800)
        let original = [
            FocusSession(
                title: "SwiftUI Ring",
                category: .deepCoding,
                durationMinutes: 25,
                completedAt: stamp
            ),
        ]

        try repo.saveSessions(original)
        let loaded = try repo.loadSessions()

        XCTAssertEqual(loaded, original)
    }

    func testJSONRepositoryReturnsEmptyArrayWhenFileDoesNotExist() throws {
        let missingURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("missing_\(UUID().uuidString).json")
        let repo = JSONFocusRepository(fileURL: missingURL)

        let loaded = try repo.loadSessions()
        XCTAssertTrue(loaded.isEmpty)
    }
}
