import SwiftUI

struct HistoryView: View {
	@EnvironmentObject private var sessionResultStore: SessionResultStore

	private var sessions: [PlankSession] {
		sessionResultStore.sessions
	}

	private var averageScoreText: String {
		sessions.isEmpty ? "--" : "\(sessionResultStore.averageScore)"
	}

	private var totalDurationText: String {
		sessions.isEmpty ? "--:--" : sessionResultStore.totalDuration.formatted()
	}

	var body: some View {
		ScrollView {
			VStack(spacing: 32) {
				HStack {
					Text("All \(sessions.count) sessions")
						.font(.subheadline)
						.foregroundStyle(.secondary)
					Spacer()
				}
				.padding(.horizontal)
				.padding(.top, 4)

				HStack(spacing: 16) {
					StatMetricCard(
						title: "Total Time",
						iconName: "clock.fill",
						value: totalDurationText,
						subtitle: nil,
						tintColor: .orange
					)

					StatMetricCard(
						title: "Avg Score",
						iconName: "chart.line.uptrend.xyaxis",
						value: averageScoreText,
						subtitle: nil,
						tintColor: .green
					)
				}
				.padding(.horizontal)

				if sessions.isEmpty {
					EmptyStateCard(
						iconName: "figure.strengthtraining.functional",
						title: "No sessions recorded yet",
						message: "Start from camera, then tap stop to save a real result."
					)
					.padding(.horizontal)
				} else {
					LazyVStack(spacing: 1) {
						ForEach(sessions) { session in
							NavigationLink(destination: SessionDetailView(session: session)) {
								SessionListItem(session: session)
							}
						}
					}
					.clipShape(RoundedRectangle(cornerRadius: 20))
					.padding(.horizontal)
					.buttonStyle(.plain)
				}
			}
			.padding(.bottom, 40)
		}
		.navigationTitle("History")
		.navigationBarTitleDisplayMode(.large)
		.background(Color.black)
		.preferredColorScheme(.dark)
	}
}
#Preview {
	HistoryView()
		.environmentObject(SessionResultStore())
}
