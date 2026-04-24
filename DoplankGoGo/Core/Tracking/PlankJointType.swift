import Vision

enum PlankJointType: String, CaseIterable, Hashable {
    case nose, neck, root
    case leftShoulder, leftElbow, leftWrist
    case leftHip, leftKnee, leftAnkle
    case rightShoulder, rightElbow, rightWrist
    case rightHip, rightKnee, rightAnkle

    var visionJointName: VNHumanBodyPoseObservation.JointName? {
        switch self {
        case .nose:           return .nose
        case .neck:           return .neck
        case .root:           return .root
        case .leftShoulder:   return .leftShoulder
        case .leftElbow:      return .leftElbow
        case .leftWrist:      return .leftWrist
        case .leftHip:        return .leftHip
        case .leftKnee:       return .leftKnee
        case .leftAnkle:      return .leftAnkle
        case .rightShoulder:  return .rightShoulder
        case .rightElbow:     return .rightElbow
        case .rightWrist:     return .rightWrist
        case .rightHip:       return .rightHip
        case .rightKnee:      return .rightKnee
        case .rightAnkle:     return .rightAnkle
        }
    }
}
