import Foundation

public struct PomodoroTimerState: Equatable, Sendable {
    public private(set) var phase: PomodoroPhase
    public private(set) var totalSeconds: Int
    public private(set) var remainingSeconds: Int
    public private(set) var isRunning: Bool
    public private(set) var completedFocusRounds: Int

    public init(
        phase: PomodoroPhase = .focus,
        customDurationSeconds: Int? = nil,
        completedFocusRounds: Int = 0
    ) {
        let duration = max(1, customDurationSeconds ?? phase.defaultDurationSeconds)
        self.phase = phase
        self.totalSeconds = duration
        self.remainingSeconds = duration
        self.isRunning = false
        self.completedFocusRounds = completedFocusRounds
    }

    public var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        let elapsed = Double(totalSeconds - remainingSeconds)
        return min(1.0, max(0.0, elapsed / Double(totalSeconds)))
    }

    public var formattedTime: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        let minPad = mins < 10 ? "0" : ""
        let secPad = secs < 10 ? "0" : ""
        return "\(minPad)\(mins):\(secPad)\(secs)"
    }

    public mutating func start() {
        guard remainingSeconds > 0 else { return }
        isRunning = true
    }

    public mutating func pause() {
        isRunning = false
    }

    public mutating func reset(to newPhase: PomodoroPhase? = nil) {
        let targetPhase = newPhase ?? phase
        phase = targetPhase
        totalSeconds = targetPhase.defaultDurationSeconds
        remainingSeconds = targetPhase.defaultDurationSeconds
        isRunning = false
    }

    @discardableResult
    public mutating func tick(seconds: Int = 1) -> Bool {
        guard isRunning, seconds > 0 else { return false }
        remainingSeconds = max(0, remainingSeconds - seconds)
        if remainingSeconds == 0 {
            isRunning = false
            return true
        }
        return false
    }

    public mutating func advanceToNextPhase() {
        switch phase {
        case .focus:
            completedFocusRounds += 1
            let next: PomodoroPhase = (completedFocusRounds % 4 == 0) ? .longBreak : .shortBreak
            reset(to: next)
        case .shortBreak, .longBreak:
            reset(to: .focus)
        }
    }
}
