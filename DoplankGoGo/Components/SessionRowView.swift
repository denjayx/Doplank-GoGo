import SwiftUI

struct SessionRowView: View {
	let session: PlankSession

	private var dateLabel: String {
		let cal = Calendar.current
		if cal.isDateInToday(session.date) { return "Today" }
		if cal.isDateInYesterday(session.date) { return "Yesterday" }
		let fmt = DateFormatter()
		fmt.dateFormat = "EEE, d MMM yyyy"
		return fmt.string(from: session.date)
	}

	private var timeLabel: String {
		let fmt = DateFormatter()
		fmt.dateFormat = "hh:mma"
		return fmt.string(from: session.date)
	}

	private var durationLabel: String {
		let s = Int(session.duration)
		return s >= 60 ? "\(s / 60)m\(s % 60 > 0 ? "\(s % 60)s" : "")" : "\(s)s"
	}

	private var perfectRatio: Double {
		session.duration > 0 ? session.perfectDuration / session.duration : 0
	}

	var body: some View {
		HStack(spacing: 16) {
			Text(durationLabel)
				.font(.body.bold())
				.frame(width: 44, height: 44)
				.background(Color(.systemGray5))
				.clipShape(Circle())

			VStack(alignment: .leading, spacing: 6) {
				Text(dateLabel)
					.font(.subheadline).bold()
				Text(timeLabel)
					.font(.caption)
					.foregroundStyle(.secondary)
				GeometryReader { geo in
					ZStack(alignment: .leading) {
						Capsule().fill(Color(.systemGray5)).frame(height: 4)
						Capsule().fill(.green)
							.frame(
								width: geo.size.width * perfectRatio,
								height: 4
							)
					}
				}
				.frame(height: 4)
			}

			Spacer()

			VStack(alignment: .trailing, spacing: 6) {
				HStack(spacing: 4) {
					Text(
						"\(session.mistakeCount) Correction\(session.mistakeCount == 1 ? "" : "s")"
					)
					.font(.caption2)
					.foregroundStyle(.secondary)
					Image(systemName: "chevron.right")
						.font(.caption2)
						.foregroundStyle(.secondary)
				}
				Text("\(session.score)")
					.font(.caption).bold()
					.foregroundStyle(session.rating.color)
			}
		}
		.padding(16)
		.background(Color(.systemGray6))
		.clipShape(RoundedRectangle(cornerRadius: 20))
	}
}

#Preview {
	VStack {
		if let session = PlankSession.samples.first {
			SessionRowView(session: session)
		}
	}
	.padding()
	.preferredColorScheme(.dark)
}
