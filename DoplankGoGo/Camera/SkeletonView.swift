import SwiftUI

struct SkeletonView: View {
	let joints: [PlankJointType: CGPoint]
	let cameraSize: CGSize
	
	// Daftar hubungan antar sendi untuk membentuk skeleton
	let connections: [(PlankJointType, PlankJointType)] = [
		(.neck, .nose),
		(.neck, .leftShoulder),
		(.neck, .rightShoulder),
		(.neck, .root),
		(.root, .leftHip),
		(.root, .rightHip),
		(.leftShoulder, .leftElbow),
		(.leftElbow, .leftWrist),
		(.rightShoulder, .rightElbow),
		(.rightElbow, .rightWrist),
		(.leftHip, .leftKnee),
		(.leftKnee, .leftAnkle),
		(.rightHip, .rightKnee),
		(.rightKnee, .rightAnkle)
	]
	
	var body: some View {
		GeometryReader { geometry in
			Canvas { context, size in
				// 1. Gambar Garis Tulang (Bones)
				for connection in connections {
					if let startNormalized = joints[connection.0],
					   let endNormalized = joints[connection.1] {
						
						let start = point(from: startNormalized, size: size)
						let end = point(from: endNormalized, size: size)
						
						var path = Path()
						path.move(to: start)
						path.addLine(to: end)
						
						context.stroke(
							path,
							with: .color(.green.opacity(0.8)),
							style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)
						)
					}
				}
				
				// 2. Gambar Titik Sendi (Joints)
				for joint in joints.values {
					let pt = point(from: joint, size: size)
					let rect = CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10)
					context.fill(Path(ellipseIn: rect), with: .color(.white))
				}
			}
		}
	}
	
	// Mengkonversi koordinat Vision (0...1) ke titik koordinat layar aktual dengan aspectFill.
	private func point(from normalized: CGPoint, size: CGSize) -> CGPoint {
		guard cameraSize.width > 0, cameraSize.height > 0 else {
			return CGPoint(
				x: normalized.x * size.width,
				y: (1.0 - normalized.y) * size.height
			)
		}
		
		let viewRatio = size.width / size.height
		let cameraRatio = cameraSize.width / cameraSize.height
		
		let scale: CGFloat
		if cameraRatio > viewRatio {
			// Kamera lebih lebar dari layar (relatif), skala berdasarkan tinggi
			scale = size.height / cameraSize.height
		} else {
			scale = size.width / cameraSize.width
		}
		
		let scaledWidth = cameraSize.width * scale
		let scaledHeight = cameraSize.height * scale
		
		// Karena aspectFill, bagian kiri/kanan (atau atas/bawah) akan di-crop.
		// offset ini akan bernilai negatif untuk bagian yang ter-crop.
		let offsetX = (size.width - scaledWidth) / 2.0
		let offsetY = (size.height - scaledHeight) / 2.0
		
		return CGPoint(
			x: offsetX + normalized.x * scaledWidth,
			y: offsetY + (1.0 - normalized.y) * scaledHeight
		)
	}
}
