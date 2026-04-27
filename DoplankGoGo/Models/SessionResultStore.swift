import Foundation
import Combine

@MainActor
final class SessionResultStore: ObservableObject {
	@Published private(set) var sessions: [PlankSession] = []
	private let userDefaultsKey = "saved_plank_sessions"

	init() {
		loadSessions()
	}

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
		saveSessions()
	}

	private func saveSessions() {
		do {
			let data = try JSONEncoder().encode(sessions)
			UserDefaults.standard.set(data, forKey: userDefaultsKey)
		} catch {
			print("Error saving sessions: \(error)")
		}
	}

	private func loadSessions() {
		guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else { return }
		do {
			let decoded = try JSONDecoder().decode([PlankSession].self, from: data)
			self.sessions = decoded
		} catch {
			print("Error loading sessions: \(error)")
		}
	}
}
