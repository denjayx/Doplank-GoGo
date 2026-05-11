import Charts
import SwiftUI

struct HomeView: View {
	@EnvironmentObject var store: SessionResultStore

	// MARK: - Computed Properties

	private var hasAnySession: Bool { !store.sessions.isEmpty }

	private var todaySessions: [PlankSession] {
		store.sessions.filter { Calendar.current.isDateInToday($0.date) }
	}

	private var todayAverageScore: Int {
		guard !todaySessions.isEmpty else { return 0 }
		let totalScore = todaySessions.reduce(0) { $0 + $1.score }
		return Int((Double(totalScore) / Double(todaySessions.count)).rounded())
	}

	private var todayTotalPerfectDuration: TimeInterval {
		todaySessions.reduce(0) { $0 + $1.perfectDuration }
	}

	private var todayTotalDuration: TimeInterval {
		todaySessions.reduce(0) { $0 + $1.duration }
	}

	private var todayRatingColor: Color {
		let score = todayAverageScore
		switch score {
		case 95...100: return .green
		case 90..<95:  return .mint
		case 80..<90:  return .yellow
		default:       return .red
		}
	}

	private var dayStreak: Int {
		let cal = Calendar.current
		var streak = 0
		var checkDate = cal.startOfDay(for: Date())
		while true {
			guard
				store.sessions.contains(where: {
					cal.isDate($0.date, inSameDayAs: checkDate)
				})
			else { break }
			streak += 1
			guard let prev = cal.date(byAdding: .day, value: -1, to: checkDate)
			else { break }
			checkDate = prev
		}
		return streak
	}

	private var bestTime: TimeInterval {
		store.sessions.map(\.duration).max() ?? 0
	}

	/// 7 total-duration values for the current week [Sun...Sat]
	private var weeklyDurations: [Double] {
		let cal = Calendar.current
		let today = Date()
		let weekday = cal.component(.weekday, from: today)
		let startOfWeek = cal.date(
			byAdding: .day,
			value: -(weekday - 1),
			to: cal.startOfDay(for: today)
		)!
		return (0..<7).map { offset in
			guard
				let day = cal.date(
					byAdding: .day,
					value: offset,
					to: startOfWeek
				)
			else { return 0 }
			return store.sessions
				.filter { cal.isDate($0.date, inSameDayAs: day) }
				.reduce(0) { $0 + $1.duration }
		}
	}

	private var weeklyLongest: TimeInterval { weeklyDurations.max() ?? 0 }

	/// Skala Y tetap: minimal 60 detik agar placeholder bar selalu terlihat meski belum ada data
	private var yMax: Double { max(weeklyLongest, 60.0) }

	private var weekRangeLabel: String {
		let cal = Calendar.current
		let today = Date()
		let weekday = cal.component(.weekday, from: today)
		let start = cal.date(byAdding: .day, value: -(weekday - 1), to: today)!
		let end = cal.date(byAdding: .day, value: 6, to: start)!
		let fmt = DateFormatter()
		fmt.dateFormat = "d MMM"
		let year = cal.component(.year, from: today)
		return "\(fmt.string(from: start)) – \(fmt.string(from: end)) \(year)"
	}

	private func formatDuration(_ seconds: TimeInterval) -> String {
		let m = Int(seconds) / 60
		let s = Int(seconds) % 60
		return String(format: "%d:%02d", m, s)
	}

	// MARK: - Body

	var body: some View {
		NavigationStack {
			ZStack(alignment: .bottom) {
				ScrollView {
					VStack(spacing: 32) {
						headerSection
						heroSection
						weeklyChartSection
						statsGridSection
						recentActivitySection
					}
				}

				// Bottom gradient fade
				VStack {
					Spacer()
					LinearGradient(
						colors: [.black.opacity(0), .black],
						startPoint: .top,
						endPoint: .bottom
					)
					.frame(height: 180)
				}
				.ignoresSafeArea()

				// Start Session Button
				VStack {
					Spacer()
					NavigationLink(destination: CameraView()) {
						HStack(spacing: 8) {
							Image(
								systemName: "figure.strengthtraining.functional"
							)
							Text("Start Session")
						}
					}
					.primaryButtonStyle(color: .orange)
					.padding(.horizontal)
					.padding(.bottom, 10)
				}
			}
			.background(Color.black)
		}
	}

	// MARK: - Header

	private var headerSection: some View {
		VStack(spacing: 4) {
			Text("Today")
				.font(.title3).bold()
			Text(Date(), format: .dateTime.day().month(.wide).year())
				.font(.footnote)
				.foregroundStyle(.secondary)
		}
		.padding(.top, 20)
	}

	// MARK: - Hero

	@ViewBuilder
	private var heroSection: some View {
		if !todaySessions.isEmpty {
			VStack(spacing: 8) {
				Text("\(todayAverageScore)")
					.font(.system(size: 80, weight: .bold, design: .rounded))
					.foregroundStyle(todayRatingColor)
				Text("Today's Avg Score")
					.font(.headline).bold()
				Text(
					"\(Int(todayTotalPerfectDuration))s of solid plank from \(Int(todayTotalDuration))s total time today"
				)
				.font(.subheadline)
				.foregroundStyle(.secondary)
				.multilineTextAlignment(.center)
				.padding(.horizontal, 40)
			}
		} else if hasAnySession {
			VStack(spacing: 8) {
				Text("💪")
					.font(.system(size: 80))
				Text("Ready?")
					.font(.headline).bold()
				Text("You haven't planked today.\nLet's go! 🔥")
					.font(.subheadline)
					.foregroundStyle(.secondary)
					.multilineTextAlignment(.center)
					.padding(.horizontal, 40)
			}
		} else {
			VStack(spacing: 8) {
				Text("👋")
					.font(.system(size: 80))
				Text("Welcome!")
					.font(.headline).bold()
				Text(
					"Start your first plank session\nand track your progress here."
				)
				.font(.subheadline)
				.foregroundStyle(.secondary)
				.multilineTextAlignment(.center)
				.padding(.horizontal, 40)
			}
		}
	}

	// MARK: - Weekly Chart

	private struct WeekDay: Identifiable {
		let id = UUID()
		let label: String
		let duration: Double
	}

	private var weekDays: [WeekDay] {
		let labels = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
		return zip(labels, weeklyDurations).map {
			WeekDay(label: $0, duration: $1)
		}
	}

	private var weeklyChartSection: some View {
		VStack(spacing: 16) {
			HStack {
				VStack(alignment: .leading, spacing: 2) {
					Text("This Week")
						.font(.headline).bold()
						.foregroundStyle(.white)
					Text(weekRangeLabel)
						.font(.caption)
						.foregroundStyle(.white.opacity(0.7))
				}
				Spacer()
				VStack(alignment: .trailing, spacing: 2) {
					Text(
						weeklyLongest > 0
							? formatDuration(weeklyLongest) : "--:--"
					)
					.font(.headline).bold()
					.foregroundStyle(.white)
					Text("Longest")
						.font(.caption)
						.foregroundStyle(.white.opacity(0.7))
				}
			}

			Chart(weekDays) { day in
				// Placeholder bar — putih tipis, selalu penuh tinggi
				RectangleMark(
					x: .value("Day", day.label),
					yStart: .value("", 0),
					yEnd: .value("", yMax)
				)
				.foregroundStyle(Color.white.opacity(0.15))
				// Value bar — putih solid, di atas placeholder
				BarMark(
					x: .value("Day", day.label),
					y: .value("Duration", day.duration)
				)
				.foregroundStyle(.white)
				.cornerRadius(6)
			}
			.chartYScale(domain: 0...yMax)
			.chartXAxis {
				AxisMarks(values: .automatic) { _ in
					AxisValueLabel()
						.foregroundStyle(.white.opacity(0.8))
						.font(.caption2)
				}
			}
			.chartYAxis(.hidden)
			.chartPlotStyle { plot in plot.background(.clear) }
			.frame(height: 100)
		}
		.padding(20)
		.background(.white.opacity(0.1))
		.clipShape(RoundedRectangle(cornerRadius: 24))
		.padding(.horizontal)
	}

	// MARK: - Stats Grid

	private var statsGridSection: some View {
		LazyVGrid(
			columns: [GridItem(.flexible()), GridItem(.flexible())],
			spacing: 16
		) {
			StatMetricCard(
				title: "Day Streak",
				iconName: "flame.fill",
				value: hasAnySession ? "\(dayStreak)" : "-",
				subtitle: hasAnySession
					? "You're on fire! Keep the momentum going."
					: "Start today to\nbuild your streak.",
				tintColor: .orange,
				valueColor: hasAnySession ? .primary : .secondary
			)
			StatMetricCard(
				title: "Best Time",
				iconName: "medal",
				value: hasAnySession ? formatDuration(bestTime) : "-",
				subtitle: hasAnySession
					? "Your all-time record.\nReady to break it?"
					: "Push yourself to\nset a record.",
				tintColor: .green,
				valueColor: hasAnySession ? .primary : .secondary
			)
		}
		.padding(.horizontal)
	}

	// MARK: - Recent Activity

	private var recentActivitySection: some View {
		VStack(spacing: 12) {
			HStack {
				Text("Recent Activity")
					.font(.title3).bold()
				Spacer()
				if hasAnySession {
					NavigationLink(destination: HistoryView()) {
						HStack(spacing: 4) {
							Image(systemName: "clock.arrow.circlepath").font(
								.footnote
							)
							Text("History")
						}
					}
					.font(.subheadline).bold()
					.foregroundStyle(.orange)
				}
			}

			if store.sessions.isEmpty {
				EmptyStateCard(
					iconName: "figure.run",
					title: "No activity yet.",
					message: "Complete your first session\nto see it here."
				)
			} else {
				let todaySessions = store.sessions.filter {
					Calendar.current.isDateInToday($0.date)
				}
				if todaySessions.isEmpty {
					EmptyStateCard(
						iconName: "figure.run",
						title: "No activity today.",
						message: "Start a session to see your progress here."
					)
				} else {
					VStack(spacing: 12) {
						ForEach(Array(todaySessions.prefix(5))) { session in
							NavigationLink(
								destination: SessionDetailView(session: session)
							) {
								SessionRowView(session: session)
							}
							.buttonStyle(.plain)
						}
					}
				}
			}
		}
		.padding(.horizontal)
		.padding(.bottom, 120)
	}
}

// MARK: - Previews

#Preview("Empty State") {
	HomeView()
		.environmentObject(SessionResultStore())
		.preferredColorScheme(.dark)
}

#Preview("Has Sessions") {
	let store = SessionResultStore()
	PlankSession.samples.forEach { store.add($0) }
	return HomeView()
		.environmentObject(store)
		.preferredColorScheme(.dark)
}
