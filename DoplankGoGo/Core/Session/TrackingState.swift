//
//  PlankTrackingState.swift
//  fitness-motion-tracking
//
//  Created by Muhammad Fadjar Al Farisyi on 19/04/26.
//

import Foundation

enum PlankTrackingState: Equatable {
	case idle
	case candidate(candidateStartedAt: TimeInterval, stableTrackableFrames: Int)
	case active(activeStartedAt: TimeInterval, lastTrackableAt: TimeInterval)
	case paused
	case ended(startedAt: TimeInterval, endedAt: TimeInterval, duration: TimeInterval)

	var label: String {
		switch self {
		case .idle:
			return "Idle"
		case .candidate:
			return "Candidate"
		case .active:
			return "Active"
		case .paused:
			return "Paused"
		case .ended:
			return "Ended"
		}
	}

	var isRunning: Bool {
		if case .active = self {
			return true
		}
		return false
	}
}

