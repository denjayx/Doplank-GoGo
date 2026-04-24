import Foundation
import CoreGraphics

struct PlankJointSample {
    let location: CGPoint
    let confidence: Float
    var isInferred: Bool = false
}

struct PlankPoseFrame {
    let timestamp: TimeInterval
    let joints: [PlankJointType: PlankJointSample]
    let sourceImageSize: CGSize

    var hasPose: Bool { !joints.isEmpty }

    func sample(for joint: PlankJointType) -> PlankJointSample? {
        joints[joint]
    }
}
