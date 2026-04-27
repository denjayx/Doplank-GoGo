import SwiftUI

struct CameraHUD: View {
	let elapsedTime: TimeInterval
	let stateLabel: String
	let currentMistakeLabel: String?

	
	var body: some View {
		VStack(spacing: 12) {
			// 1. Indikator Status (Idle, Active, dll)
			Text(stateLabel.uppercased())
				.font(.subheadline)
				.fontWeight(.bold)
				.foregroundStyle(.white)
				.padding(.horizontal, 16)
				.padding(.vertical, 6)
				.background(Color.white.opacity(0.2))
				.clipShape(Capsule())

			// 2. Timer
			Text(elapsedTime.formatted())
				.font(.system(size: 72, weight: .bold, design: .monospaced))
				.foregroundStyle(.yellow)
				.multilineTextAlignment(.center)

			// 3. Feedback Postur
			if let mistakeLabel = currentMistakeLabel {
				Text(mistakeLabel)
					.font(.title3)
					.fontWeight(.bold)
					.foregroundStyle(.red)
					.padding(.bottom, 8)
			} else {
				Text(stateLabel == "Active" ? "Perfect Form" : "Align your body")
					.font(.title3)
					.fontWeight(.bold)
					.foregroundStyle(.white)
					.padding(.bottom, 8)
			}
		}
		.padding(.top, 32)
		// .padding(.bottom, 24)
		.padding(.horizontal, 24)
		.environment(\.colorScheme, .dark)
	}
}

#Preview {
	ZStack {
		Color.gray
		CameraHUD(
			elapsedTime: 45,
			stateLabel: "Active",
			currentMistakeLabel: nil
		)
	}
}
