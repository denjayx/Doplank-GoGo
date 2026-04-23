import AVFoundation
import SwiftUI

// Wrapper UIView untuk menampilkan feed kamera dari AVFoundation ke SwiftUI
struct CameraPreview: UIViewRepresentable {
	var session: AVCaptureSession

	func makeUIView(context: Context) -> VideoPreviewView {
		let view = VideoPreviewView()
		view.videoPreviewLayer.session = session
		// Menyesuaikan ukuran feed kamera agar menutupi layar tanpa merubah aspect ratio
		view.videoPreviewLayer.videoGravity = .resizeAspectFill
		return view
	}

	func updateUIView(_ uiView: VideoPreviewView, context: Context) {
		uiView.videoPreviewLayer.session = session
	}
}

// Custom UIView yang menggunakan AVCaptureVideoPreviewLayer sebagai layer utamanya
class VideoPreviewView: UIView {
	override class var layerClass: AnyClass {
		return AVCaptureVideoPreviewLayer.self
	}

	var videoPreviewLayer: AVCaptureVideoPreviewLayer {
		return layer as! AVCaptureVideoPreviewLayer
	}
}
