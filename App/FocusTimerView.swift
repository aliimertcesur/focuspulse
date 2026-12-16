import FocusPulseCore
import SwiftUI

struct FocusTimerView: View {
    @Bindable var viewModel: FocusDashboardViewModel

    private var ringTrim: Double {
        let p = viewModel.timerState.progress
        if p == 0 {
            return viewModel.timerState.isRunning ? 0.03 : 1.0
        }
        return p
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack(spacing: 12) {
                        statPill(
                            icon: "flame.fill",
                            color: .orange,
                            text: "\(viewModel.summary.currentStreakDays)d Streak"
                        )
                        statPill(
                            icon: "target",
                            color: .cyan,
                            text: "\(viewModel.summary.todayMinutes)/\(viewModel.dailyGoalMinutes)m"
                        )
                    }

                    Picker(
                        "Phase",
                        selection: Binding(
                            get: { viewModel.timerState.phase },
                            set: { viewModel.resetTimer(to: $0) }
                        )
                    ) {
                        Text("Focus").tag(PomodoroPhase.focus)
                        Text("Short Break").tag(PomodoroPhase.shortBreak)
                        Text("Long Break").tag(PomodoroPhase.longBreak)
                    }
                    .pickerStyle(.segmented)

                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.08), lineWidth: 18)

                        Circle()
                            .trim(from: 0, to: ringTrim)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.cyan, Color.indigo, Color.purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 18, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.35), value: ringTrim)

                        VStack(spacing: 6) {
                            Text(viewModel.timerState.phase.rawValue.uppercased())
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color.cyan)
                                .tracking(1.4)

                            Text(viewModel.timerState.formattedTime)
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .monospacedDigit()

                            Label(
                                viewModel.selectedCategory.rawValue,
                                systemImage: viewModel.selectedCategory.systemIconName
                            )
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 240, height: 240)
                    .padding(.vertical, 6)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(FocusCategory.allCases) { category in
                                let isSelected = viewModel.selectedCategory == category
                                Button {
                                    viewModel.selectedCategory = category
                                } label: {
                                    Label(category.rawValue, systemImage: category.systemIconName)
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 9)
                                        .background(
                                            isSelected
                                                ? Color.indigo.opacity(0.35)
                                                : Color.white.opacity(0.06)
                                        )
                                        .foregroundStyle(isSelected ? Color.cyan : Color.secondary)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    HStack(spacing: 14) {
                        Button {
                            viewModel.toggleTimer()
                        } label: {
                            Label(
                                viewModel.timerState.isRunning ? "Pause" : "Start Focus",
                                systemImage: viewModel.timerState.isRunning ? "pause.fill" : "play.fill"
                            )
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.indigo)

                        Button {
                            viewModel.resetTimer()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.headline)
                                .padding(12)
                        }
                        .buttonStyle(.bordered)
                    }

                    HStack(spacing: 12) {
                        Button {
                            viewModel.completeCurrentFocusEarly()
                        } label: {
                            Label("Log 25m Sprint", systemImage: "checkmark.circle.fill")
                                .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.bordered)
                        .tint(.cyan)

                        if viewModel.sessions.isEmpty {
                            Button {
                                viewModel.loadDemoData()
                            } label: {
                                Label("Load 7-Day Demo", systemImage: "sparkles")
                                    .font(.footnote.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(.orange)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("FocusPulse")
        }
    }

    private func statPill(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(color)
            Text(text).font(.subheadline.weight(.bold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
