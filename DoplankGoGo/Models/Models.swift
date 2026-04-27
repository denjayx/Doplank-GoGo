import SwiftUI

// MARK: - Plank Session Model

struct PlankSession: Identifiable, Codable {
	var id: UUID = UUID()
	let date: Date
	let duration: TimeInterval
	let perfectDuration: TimeInterval
	let imperfectDuration: TimeInterval
	let score: Int
	let mistakeCount: Int
	let mistakes: [PlankMistake]

	var rating: SessionRating {
		switch score {
		case 95...100: return .excellent
		case 90..<95:  return .good
		case 80..<90:  return .fair
		default:       return .poor
		}
	}
}

// MARK: - Plank Mistake Model

struct PlankMistake: Identifiable, Codable {
	var id: UUID = UUID()
	let timestamp: TimeInterval
	let label: String
	var thumbnail: UIImage?

	enum CodingKeys: String, CodingKey {
		case id, timestamp, label
	}

	init(id: UUID = UUID(), timestamp: TimeInterval, label: String, thumbnail: UIImage? = nil) {
		self.id = id
		self.timestamp = timestamp
		self.label = label
		self.thumbnail = thumbnail
	}

	init(from decoder: Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		id = try container.decode(UUID.self, forKey: .id)
		timestamp = try container.decode(TimeInterval.self, forKey: .timestamp)
		label = try container.decode(String.self, forKey: .label)
		thumbnail = nil
	}

	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(id, forKey: .id)
		try container.encode(timestamp, forKey: .timestamp)
		try container.encode(label, forKey: .label)
	}
}

// MARK: - Session Rating Enum

enum SessionRating: String, Codable {
	case excellent = "Excellent"
	case good      = "Good"
	case fair      = "Fair"
	case poor      = "Needs Work"

	var color: Color {
		switch self {
		case .excellent: return .green
		case .good:      return .mint
		case .fair:      return .yellow
		case .poor:      return .red
		}
	}
}

// MARK: - Sample Data

extension PlankSession {
	static let samples: [PlankSession] = [
		PlankSession(date: .now, duration: 45, perfectDuration: 45, imperfectDuration: 0, score: 100, mistakeCount: 0, mistakes: []),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!,
			duration: 45, perfectDuration: 33, imperfectDuration: 12, score: 74, mistakeCount: 20,
			mistakes: [
				PlankMistake(timestamp: 8,  label: "Hips too low", thumbnail: nil),
				PlankMistake(timestamp: 13, label: "Hips too low", thumbnail: nil),
				PlankMistake(timestamp: 21, label: "Hips too low", thumbnail: nil),
				PlankMistake(timestamp: 22, label: "Head dropped", thumbnail: nil),
				PlankMistake(timestamp: 31, label: "Head dropped", thumbnail: nil),
			]
		),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
			duration: 45, perfectDuration: 44, imperfectDuration: 1, score: 98, mistakeCount: 1,
			mistakes: [PlankMistake(timestamp: 13, label: "Hips too low", thumbnail: nil)]
		),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -3, to: .now)!,
			duration: 30, perfectDuration: 10, imperfectDuration: 20, score: 32, mistakeCount: 12, mistakes: []
		),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -7, to: .now)!,
			duration: 60, perfectDuration: 52, imperfectDuration: 8, score: 88, mistakeCount: 3, mistakes: []
		),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -10, to: .now)!,
			duration: 50, perfectDuration: 45, imperfectDuration: 5, score: 91, mistakeCount: 1, mistakes: []
		),
		PlankSession(
			date: Calendar.current.date(byAdding: .day, value: -14, to: .now)!,
			duration: 35, perfectDuration: 19, imperfectDuration: 16, score: 55, mistakeCount: 8, mistakes: []
		),
	]

	static let sampleData = Self.samples
}
