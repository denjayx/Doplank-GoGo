import Foundation

// MARK: - TimeInterval Formatting

extension TimeInterval {
	func formatted() -> String {
		String(format: "%02d:%02d", Int(self) / 60, Int(self) % 60)
	}
}

// MARK: - String Helpers

extension String {
	func iconFor() -> String {
		let l = self.lowercased()
		if l.contains("hip")   { return "figure.mind.and.body" }
		if l.contains("knee")  { return "figure.walk.motion" }
		if l.contains("head")  { return "brain.head.profile" }
		if l.contains("elbow") { return "figure.strengthtraining.traditional" }
		if l.contains("back")  { return "figure.walk" }
		return "exclamationmark.triangle"
	}

	func adviceFor() -> String {
		let l = self.lowercased()
		if l.contains("hip") {
			return "Engage your core and glutes. Your body should form a straight line from head to heels — avoid letting the hips sag downward."
		}
		if l.contains("head") {
			return "Keep your gaze a few inches ahead of your hands. Avoid dropping your chin toward your chest."
		}
		if l.contains("knee") {
			return "Keep both legs long and active. Press your heels back and avoid bending the knees while holding plank."
		}
		if l.contains("elbow") {
			return "Stack your elbows under shoulders and keep forearms steady. Avoid collapsing inward or flaring too wide."
		}
		if l.contains("back") {
			return "Pull your navel toward your spine and avoid arching. Think of your body as one rigid plank of wood."
		}
		return "Focus on maintaining full-body tension and alignment throughout the hold."
	}
}
