import SwiftUI

struct CameraHUD: View {
	let elapsedTime: TimeInterval
	let isRunning: Bool
	let currentMistakeLabel: String?
	let isStopping: Bool
	
	let onStop: () -> Void
	let onPause: () -> Void
	
	var body: some View {
		VStack(spacing: 16) {
			HStack(spacing: 32) {
				// Tombol Stop
				Button {
					onStop()
				} label: {
					Image(systemName: "square.fill")
						.font(.headline)
						.foregroundStyle(.red)
						.frame(width: 44, height: 44)
						.background(Color.black.opacity(0.4))
						.clipShape(Circle())
				}
				.disabled(isStopping)

				// Timer (Real dari Vision Pipeline)
				Text(elapsedTime.formatted())
					.font(.largeTitle)
					.fontWeight(.bold)
					.monospacedDigit()
					.foregroundStyle(.yellow)
					.frame(minWidth: 150)

				// Tombol Pause / Resume
				Button {
					onPause()
				} label: {
					Image(systemName: "pause.fill")
						.font(.headline)
						.foregroundStyle(.white)
						.frame(width: 44, height: 44)
						.background(Color.orange)
						.clipShape(Circle())
				}
			}

			// Alert Postur (Dinamis dari MistakeDetector)
			if let mistakeLabel = currentMistakeLabel {
				Text(mistakeLabel)
					.font(.title3)
					.fontWeight(.bold)
					.foregroundStyle(.red)
					.padding(.bottom, 16)
			} else {
				Text(isRunning ? "Perfect Form" : "Align your body")
					.font(.title3)
					.fontWeight(.bold)
					.foregroundStyle(.white)
					.padding(.bottom, 16)
			}
		}
		.padding(.top, 32)
		.padding(.horizontal, 24)
		.environment(\.colorScheme, .dark)
	}
}

#Preview {
	ZStack {
		Color.gray
		CameraHUD(
			elapsedTime: 45,
			isRunning: true,
			currentMistakeLabel: nil,
			isStopping: false,
			onStop: {},
			onPause: {}
		)
	}
}
