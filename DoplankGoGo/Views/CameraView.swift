import SwiftUI

struct CameraView: View {
	@Environment(\.dismiss) private var dismiss
	@EnvironmentObject private var sessionResultStore: SessionResultStore

	// MARK: — Dependencies
	@StateObject private var camera = CameraManager()
	@StateObject private var viewModel = SessionViewModel()

	// MARK: — View States
	@State private var showHUD: Bool = true
	@State private var completedSession: PlankSession?
	@State private var pendingCompletedSession: PlankSession?
	@State private var shouldDismissAfterHUDCloses = false
	@State private var isStopping = false
	@State private var showPausedAlert = false

	var body: some View {
		ZStack {
			// Layer 1: Camera Feed
			CameraPreview(session: camera.session)
				.ignoresSafeArea()

			// Layer 1.5: Skeleton Overlay
			SkeletonView(joints: viewModel.joints, cameraSize: viewModel.cameraFrameSize)
				.ignoresSafeArea()

			// Layer 2: On-screen tracking state instruction (Removed, now in HUD)

			// Layer 3: HUD Overlay
			if showHUD {
				VStack {
					Spacer()
					CameraHUD(
						elapsedTime: viewModel.displayElapsedTime,
						stateLabel: viewModel.trackingState.label,
						currentMistakeLabel: viewModel.currentMistake?.displayText
					)
					.frame(maxWidth: .infinity)
					.background {
						UnevenRoundedRectangle(
							topLeadingRadius: 40,
							bottomLeadingRadius: 64,
							bottomTrailingRadius: 64,
							topTrailingRadius: 40
						)
							.fill(.ultraThinMaterial)
							// Hapus .ignoresSafeArea(edges: .bottom) jika ingin bawahnya melayang (floating) dan terlihat melengkung
							.ignoresSafeArea(edges: .bottom)
					}
				}
				.transition(.move(edge: .bottom))
				.zIndex(1)
			}
		}
		.animation(.easeInOut, value: showHUD)
		.toolbar(.hidden, for: .navigationBar)
		.onAppear {
			// Menyalakan kamera dan pass viewModel sebagai penerima frame
			camera.requestPermissionAndStart(delegate: viewModel)
		}
		.onDisappear {
			camera.stopSession()
			viewModel.resetSession()
		}

		.onChange(of: showHUD) { _, isPresented in
			guard !isPresented else { return }
			isStopping = false

			if let pending = pendingCompletedSession {
				completedSession = pending
				pendingCompletedSession = nil
				return
			}

			if shouldDismissAfterHUDCloses {
				shouldDismissAfterHUDCloses = false
				dismiss()
			}
		}
		.onChange(of: viewModel.trackingState) { _, newState in
			if case .paused = newState {
				showPausedAlert = true
			} else {
				showPausedAlert = false
			}

			if case .ended = newState, !isStopping {
				handleStopSession()
			}
		}
		.alert("Session Paused", isPresented: $showPausedAlert) {
			Button("End Session", role: .destructive) {
				handleStopSession()
			}
		} message: {
			Text("Ready to wrap up? End your session here, or get back into position to resume.")
		}
		.fullScreenCover(item: $completedSession) { session in
			NavigationStack {
				SessionDetailView(
					session: session,
					onDone: {
						completedSession = nil
						viewModel.resetSession()
						dismiss()
					}
				)
			}
			.preferredColorScheme(.dark)
		}
	}

	// MARK: — Actions

	private func handleStopSession() {
		guard !isStopping else { return }
		isStopping = true
		camera.stopSession()
		if let result = viewModel.finalizeSessionResult() {
			sessionResultStore.add(result)
			pendingCompletedSession = result
			showHUD = false
		} else {
			viewModel.resetSession()
			shouldDismissAfterHUDCloses = true
			showHUD = false
		}
	}
}

// MARK: - Subviews



#Preview {
	CameraView()
		.environmentObject(SessionResultStore())
}

