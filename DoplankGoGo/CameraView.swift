import SwiftUI

struct CameraView: View {

	// MARK: — Camera
	@StateObject private var camera = CameraManager()

	// MARK: — Timer State
	@State private var elapsedSeconds: Int = 0
	@State private var isPaused: Bool = false
	@State private var timer: Timer? = nil

	// MARK: — HUD
	@State private var showHUD: Bool = true

	// Teks alert postur (hardcoded untuk saat ini)
	private let alertText: String = "Hips too low"

	var body: some View {
		CameraPreview(session: camera.session)
			.ignoresSafeArea()
			.toolbar(.hidden, for: .navigationBar)
			.onAppear {
				camera.requestPermissionAndStart()
				startTimer()
			}
			.onDisappear {
				camera.stopSession()
				stopTimer()
			}
			.sheet(isPresented: $showHUD) {
				controlHUD
					.presentationDetents([.height(160)])
					.interactiveDismissDisabled()
					.presentationBackground(.ultraThinMaterial)
					.presentationBackgroundInteraction(.enabled(upThrough: .height(160)))
					.presentationDragIndicator(.hidden)
					.presentationCornerRadius(32)
			}
	}

	// MARK: — Control HUD

	private var controlHUD: some View {
		VStack(spacing: 16) {
			HStack(spacing: 32) {
				// Tombol Stop
				Button {
					stopTimer()
				} label: {
					Image(systemName: "square.fill")
						.font(.headline)
						.foregroundStyle(.red)
						.frame(width: 44, height: 44)
						.background(Color.black.opacity(0.4))
						.clipShape(Circle())
				}

				// Timer
				Text(formattedTime)
					.font(.largeTitle)
					.fontWeight(.bold)
					.monospacedDigit()
					.foregroundStyle(.yellow)
					.frame(minWidth: 150)

				// Tombol Pause / Resume
				Button {
					isPaused ? resumeTimer() : pauseTimer()
				} label: {
					Image(systemName: isPaused ? "play.fill" : "pause.fill")
						.font(.headline)
						.foregroundStyle(.white)
						.frame(width: 44, height: 44)
						.background(Color.orange)
						.clipShape(Circle())
				}
			}

			// Alert Postur
			Text(alertText)
				.font(.title3)
				.fontWeight(.bold)
				.foregroundStyle(.white)
				.padding(.bottom, 16)
		}
		.padding(.top, 32)
		.padding(.horizontal, 24)
		.environment(\.colorScheme, .dark)
	}

	// MARK: — Timer Logic

	private var formattedTime: String {
		let minutes = elapsedSeconds / 60
		let seconds = elapsedSeconds % 60
		return String(format: "%02d:%02d", minutes, seconds)
	}

	private func startTimer() {
		timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
			elapsedSeconds += 1
		}
	}

	private func pauseTimer() {
		isPaused = true
		timer?.invalidate()
		timer = nil
	}

	private func resumeTimer() {
		isPaused = false
		startTimer()
	}

	private func stopTimer() {
		timer?.invalidate()
		timer = nil
		elapsedSeconds = 0
		isPaused = false
	}
}

#Preview {
	CameraView()
}

