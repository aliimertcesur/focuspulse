import FocusPulseCore
import Foundation
import Observation

@MainActor
@Observable
final class FocusDashboardViewModel {
    var timerState = PomodoroTimerState()
    var selectedCategory: FocusCategory = .deepCoding
    var sessions: [FocusSession] = []
    var dailyGoalMinutes: Int = 100

    private let repository: FocusRepository
    private var timerTask: Task<Void, Never>?

    init(repository: FocusRepository = JSONFocusRepository()) {
        self.repository = repository
        self.sessions = (try? repository.loadSessions()) ?? []
    }

    var summary: FocusSummary {
        FocusAnalyticsCalculator.summarize(
            sessions: sessions,
            dailyGoalMinutes: dailyGoalMinutes
        )
    }

    func toggleTimer() {
        if timerState.isRunning {
            timerState.pause()
            timerTask?.cancel()
        } else {
            timerState.start()
            startTicker()
        }
    }

    func resetTimer(to phase: PomodoroPhase? = nil) {
        timerTask?.cancel()
        timerState.reset(to: phase)
    }

    func completeCurrentFocusEarly() {
        timerTask?.cancel()
        let minutes = max(5, timerState.totalSeconds / 60)
        recordSession(
            title: "\(selectedCategory.rawValue) Sprint",
            category: selectedCategory,
            durationMinutes: minutes
        )
        timerState.advanceToNextPhase()
    }

    func loadDemoData() {
        let demo = FocusAnalyticsCalculator.sampleSessions()
        sessions = demo.sorted { $0.completedAt > $1.completedAt }
        try? repository.saveSessions(sessions)
    }

    func deleteSession(id: UUID) {
        sessions.removeAll { $0.id == id }
        try? repository.saveSessions(sessions)
    }

    private func startTicker() {
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled && timerState.isRunning {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled && timerState.isRunning else { break }
                let completed = timerState.tick()
                if completed {
                    if timerState.phase == .focus {
                        recordSession(
                            title: "\(selectedCategory.rawValue) Session",
                            category: selectedCategory,
                            durationMinutes: max(1, timerState.totalSeconds / 60)
                        )
                    }
                    timerState.advanceToNextPhase()
                    break
                }
            }
        }
    }

    private func recordSession(title: String, category: FocusCategory, durationMinutes: Int) {
        let entry = FocusSession(
            title: title,
            category: category,
            durationMinutes: durationMinutes
        )
        sessions.insert(entry, at: 0)
        try? repository.saveSessions(sessions)
    }
}
