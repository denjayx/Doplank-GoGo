//
//  PlankFormMistakeType.swift
//  fitness-motion-tracking
//
//  Created by Muhammad Fadjar Al Farisyi on 19/04/26.
//

import Foundation

enum PlankFormMistakeType: String, CaseIterable, Hashable, Identifiable {
	case hipsTooLow
	case hipsTooHigh
	case kneeBent
	case headDropped
	case elbowMisaligned

	var id: String { rawValue }

	var displayText: String {
		switch self {
		case .hipsTooLow:
			return "Hips too low"
		case .hipsTooHigh:
			return "Hips too high"
		case .kneeBent:
			return "Knee bent"
		case .headDropped:
			return "Head dropped"
		case .elbowMisaligned:
			return "Elbow misaligned"
		}
	}

	var priorityRank: Int {
		switch self {
		case .hipsTooLow, .hipsTooHigh:
			return 1
		case .kneeBent:
			return 2
		case .headDropped:
			return 3
		case .elbowMisaligned:
			return 4
		}
	}

	var coachingInstruction: String {
		switch self {
		case .hipsTooLow:
			return "Lift your hips and keep your body in one line"
		case .hipsTooHigh:
			return "Lower your hips slightly and brace your core"
		case .kneeBent:
			return "Straighten your knees and push your heels back"
		case .headDropped:
			return "Keep your neck neutral and look down"
		case .elbowMisaligned:
			return "Place your elbows under your shoulders"
		}
	}
}

