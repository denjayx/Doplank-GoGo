import AVFoundation
import Combine

final class CameraManager: ObservableObject {

	// Gunakan 'let' bukan '@Published' karena session-nya tidak pernah diganti, hanya dikonfigurasi
	let session = AVCaptureSession()

	private let sessionQueue = DispatchQueue(label: "com.doplank.sessionQueue", qos: .userInitiated)

	func requestPermissionAndStart() {
		switch AVCaptureDevice.authorizationStatus(for: .video) {
		case .authorized:
			startSession()
		case .notDetermined:
			AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
				if granted { self?.startSession() }
			}
		default:
			break
		}
	}

	func startSession() {
		sessionQueue.async { [weak self] in
			guard let self else { return }
			guard !self.session.isRunning else { return }

			self.session.beginConfiguration()

			guard
				let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
				let input = try? AVCaptureDeviceInput(device: device),
				self.session.canAddInput(input)
			else {
				self.session.commitConfiguration()
				return
			}

			self.session.addInput(input)
			self.session.commitConfiguration()
			self.session.startRunning()
		}
	}

	func stopSession() {
		sessionQueue.async { [weak self] in
			guard let self, self.session.isRunning else { return }
			self.session.stopRunning()
		}
	}
}

