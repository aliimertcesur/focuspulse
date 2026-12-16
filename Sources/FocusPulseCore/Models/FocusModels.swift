import Foundation

public enum FocusCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case deepCoding = "Deep Coding"
    case architecture = "System Design"
    case codeReview = "Code Review"
    case learning = "R&D Study"

    public var id: String { rawValue }

    public var systemIconName: String {
        switch self {
        case .deepCoding:
            return "chevron.left.forwardslash.chevron.right"
        case .architecture:
            return "cpu"
        case .codeReview:
            return "checkmark.seal"
        case .learning:
            return "book.closed"
        }
    }
}

public enum PomodoroPhase: String, Codable, Equatable, Sendable {
    case focus = "Focus"
    case shortBreak = "Short Break"
    case longBreak = "Long Break"

    public var defaultDurationSeconds: Int {
        switch self {
        case .focus:
            return 25 * 60
        case .shortBreak:
            return 5 * 60
        case .longBreak:
            return 15 * 60
        }
    }
}

public struct FocusSession: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public let title: String
    public let category: FocusCategory
    public let durationMinutes: Int
    public let completedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        category: FocusCategory,
        durationMinutes: Int,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.durationMinutes = durationMinutes
        self.completedAt = completedAt
    }
}
