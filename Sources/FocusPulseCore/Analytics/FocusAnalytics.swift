import Foundation

public struct DailyFocusPoint: Equatable, Identifiable, Sendable {
    public let date: Date
    public let label: String
    public let minutes: Int

    public var id: Date { date }

    public init(date: Date, label: String, minutes: Int) {
        self.date = date
        self.label = label
        self.minutes = minutes
    }
}

public struct FocusSummary: Equatable, Sendable {
    public let todayMinutes: Int
    public let dailyGoalMinutes: Int
    public let totalSessionsCount: Int
    public let currentStreakDays: Int
    public let last7Days: [DailyFocusPoint]
    public let minutesByCategory: [FocusCategory: Int]

    public var dailyGoalProgress: Double {
        guard dailyGoalMinutes > 0 else { return 0 }
        return min(1.0, Double(todayMinutes) / Double(dailyGoalMinutes))
    }
}

public enum FocusAnalyticsCalculator {
    private static let weekdaySymbols = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    public static func summarize(
        sessions: [FocusSession],
        referenceDate: Date = Date(),
        dailyGoalMinutes: Int = 100,
        calendar: Calendar = .current
    ) -> FocusSummary {
        let refDay = calendar.startOfDay(for: referenceDate)
        var minutesByDay: [Date: Int] = [:]
        var categoryTotals: [FocusCategory: Int] = [:]

        for session in sessions {
            let day = calendar.startOfDay(for: session.completedAt)
            minutesByDay[day, default: 0] += session.durationMinutes
            categoryTotals[session.category, default: 0] += session.durationMinutes
        }

        let todayMinutes = minutesByDay[refDay] ?? 0

        var streak = 0
        var cursor = refDay
        if (minutesByDay[cursor] ?? 0) == 0,
           let yesterday = calendar.date(byAdding: .day, value: -1, to: refDay),
           (minutesByDay[yesterday] ?? 0) > 0 {
            cursor = yesterday
        }

        while (minutesByDay[cursor] ?? 0) > 0 {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else {
                break
            }
            cursor = previous
        }

        var points: [DailyFocusPoint] = []
        for offset in stride(from: -6, through: 0, by: 1) {
            if let day = calendar.date(byAdding: .day, value: offset, to: refDay) {
                let weekdayIndex = max(1, min(7, calendar.component(.weekday, from: day))) - 1
                points.append(
                    DailyFocusPoint(
                        date: day,
                        label: weekdaySymbols[weekdayIndex],
                        minutes: minutesByDay[day] ?? 0
                    )
                )
            }
        }

        return FocusSummary(
            todayMinutes: todayMinutes,
            dailyGoalMinutes: dailyGoalMinutes,
            totalSessionsCount: sessions.count,
            currentStreakDays: streak,
            last7Days: points,
            minutesByCategory: categoryTotals
        )
    }

    public static func sampleSessions(
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [FocusSession] {
        let refDay = calendar.startOfDay(for: referenceDate)
        let specs: [(Int, String, FocusCategory, Int)] = [
            (-5, "Clean Architecture Setup", .architecture, 50),
            (-4, "Drift SQLite Layer", .deepCoding, 75),
            (-3, "PR Review & Refactor", .codeReview, 50),
            (-2, "Expo TypeScript Dashboard", .deepCoding, 100),
            (-1, "Swift 6 Concurrency Notes", .learning, 75),
            (0, "SwiftUI Pomodoro Engine", .deepCoding, 50),
            (0, "Chart Layout Polish", .architecture, 25),
        ]

        return specs.compactMap { offset, title, category, mins in
            guard let day = calendar.date(byAdding: .day, value: offset, to: refDay),
                  let stamp = calendar.date(byAdding: .hour, value: 10, to: day)
            else {
                return nil
            }
            return FocusSession(
                title: title,
                category: category,
                durationMinutes: mins,
                completedAt: stamp
            )
        }
    }
}
