import Charts
import FocusPulseCore
import SwiftUI

struct FocusAnalyticsView: View {
    var viewModel: FocusDashboardViewModel

    var body: some View {
        let summary = viewModel.summary

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 10) {
                        kpiCard(title: "Streak", value: "\(summary.currentStreakDays)d", icon: "flame.fill", tint: .orange)
                        kpiCard(title: "Today", value: "\(summary.todayMinutes)m", icon: "bolt.fill", tint: .cyan)
                        kpiCard(title: "Sessions", value: "\(summary.totalSessionsCount)", icon: "checkmark.circle.fill", tint: .mint)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Last 7 Days").font(.headline)
                            Spacer()
                            Text("Goal: \(viewModel.dailyGoalMinutes)m/day")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Chart {
                            RuleMark(y: .value("Goal", viewModel.dailyGoalMinutes))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                                .foregroundStyle(Color.orange.opacity(0.7))

                            ForEach(summary.last7Days) { point in
                                BarMark(
                                    x: .value("Day", point.label),
                                    y: .value("Minutes", point.minutes)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.cyan, Color.indigo],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            }
                        }
                        .frame(height: 190)
                    }
                    .padding()
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Text("Recent Focus Sessions").font(.headline)

                    ForEach(viewModel.sessions.prefix(8)) { session in
                        HStack(spacing: 12) {
                            Image(systemName: session.category.systemIconName)
                                .foregroundStyle(Color.cyan)
                                .frame(width: 34, height: 34)
                                .background(Color.indigo.opacity(0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.title).font(.subheadline.weight(.semibold))
                                Text(session.category.rawValue).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(session.durationMinutes)m")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(Color.mint)
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding()
            }
            .navigationTitle("Productivity")
        }
    }

    private func kpiCard(title: String, value: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(.title3.weight(.bold))
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
