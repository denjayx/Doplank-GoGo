import AVFoundation
import Combine

final class CameraManager: ObservableObject {

	// Gunakan 'let' bukan '@Published' karena session-nya tidak pernah diganti, hanya dikonfigurasi
	let session = AVCaptureSession()

	private let sessionQueue = DispatchQueue(label: "com.doplank.sessionQueue", qos: .userInitiated)
	private let videoOutput = AVCaptureVideoDataOutput()

	func requestPermissionAndStart(delegate: AVCaptureVideoDataOutputSampleBufferDelegate) {
		switch AVCaptureDevice.authorizationStatus(for: .video) {
		case .authorized:
			startSession(delegate: delegate)
		case .notDetermined:
			AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
				if granted { self?.startSession(delegate: delegate) }
			}
		default:
			break
		}
	}

	private func startSession(delegate: AVCaptureVideoDataOutputSampleBufferDelegate) {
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

			// Setup Video Output for Vision
			self.videoOutput.alwaysDiscardsLateVideoFrames = true
			self.videoOutput.videoSettings = [
				(kCVPixelBufferPixelFormatTypeKey as String): Int(kCVPixelFormatType_32BGRA)
			]
			self.videoOutput.setSampleBufferDelegate(delegate, queue: self.sessionQueue)

			if self.session.canAddOutput(self.videoOutput) {
				self.session.addOutput(self.videoOutput)

				if let connection = self.videoOutput.connection(with: .video),
				   connection.isVideoOrientationSupported {
					// Set portrait so we don't have to rotate images manually
					connection.videoOrientation = .portrait
				}
			}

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
