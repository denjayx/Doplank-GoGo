import Foundation
import Combine

@MainActor
final class SessionResultStore: ObservableObject {
	@Published private(set) var sessions: [PlankSession] = []

	var totalDuration: TimeInterval {
		sessions.reduce(0) { partial, session in
			partial + session.duration
		}
	}

	var averageScore: Int {
		guard !sessions.isEmpty else { return 0 }
		let totalScore = sessions.reduce(0) { partial, session in
			partial + session.score
		}
		return Int((Double(totalScore) / Double(sessions.count)).rounded())
	}

	func add(_ session: PlankSession) {
		sessions.insert(session, at: 0)
	}
}
