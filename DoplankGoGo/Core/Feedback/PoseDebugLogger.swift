//
//  PlankPoseDebugLogger.swift
//  fitness-motion-tracking
//
//  Created by Muhammad Fadjar Al Farisyi on 19/04/26.
//

import Foundation

final class PlankPoseDebugLogger {
	struct Configuration {
		var isEnabled: Bool = true
		var minimumLogInterval: TimeInterval = 0.35
	}

	private let configuration: Configuration
	private var lastLoggedAt: TimeInterval = 0

	init(configuration: Configuration = .init()) {
		self.configuration = configuration
	}

	func log(
		frame: PlankPoseFrame,
		feedback: PlankFeedbackFrame,
		now: TimeInterval
	) {
		guard configuration.isEnabled else { return }
		guard now - lastLoggedAt >= configuration.minimumLogInterval else { return }
		lastLoggedAt = now

		let caseLabel = feedback.calibrationCase?.shortLabel ?? "UNSET"
		let sideLabel = feedback.metrics.activeSideLabel ?? "unknown"
		let primaryMistake = feedback.primaryMistakeText ?? "none"

		print("[POSE][\(caseLabel)] side=\(sideLabel) t=\(format(now)) primary=\(primaryMistake)")

		let keypointDump = PlankJointType.allCases.map { joint -> String in
			guard let sample = frame.sample(for: joint) else {
				return "\(joint.rawValue)=nil"
			}
			return "\(joint.rawValue)=x:\(format(sample.location.x)) y:\(format(sample.location.y)) c:\(format(sample.confidence))"
		}.joined(separator: " | ")

		print("[POSE][KEYPOINTS] \(keypointDump)")

		let metricsDump = [
			"hipDev:\(format(feedback.metrics.hipDeviationFromBodyLine))",
			"slope:\(format(feedback.metrics.shoulderToAnkleSlopeDegrees))",
			"kneeAngle:\(format(feedback.metrics.kneeAngleDegrees))",
			"elbowAngle:\(format(feedback.metrics.elbowAngleDegrees))",
			"headDelta:\(format(feedback.metrics.noseToShoulderDelta))",
			"avgConf:\(format(feedback.metrics.averageTrackedConfidence))"
		].joined(separator: " | ")

		print("[POSE][METRICS] \(metricsDump)")

		if feedback.mistakeScores.isEmpty {
			print("[POSE][SCORES] none")
			return
		}

		let scoreDump = feedback.mistakeScores
			.sorted { $0.key.priorityRank < $1.key.priorityRank }
			.map { "\($0.key.displayText):\(format($0.value))" }
			.joined(separator: " | ")
		print("[POSE][SCORES] \(scoreDump)")
	}

	private func format(_ value: CGFloat?) -> String {
		guard let value else { return "nil" }
		return String(format: "%.4f", value)
	}

	private func format(_ value: Float) -> String {
		String(format: "%.4f", value)
	}

	private func format(_ value: TimeInterval) -> String {
		String(format: "%.3f", value)
	}
}

