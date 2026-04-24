//
//  PlankStartStopDetector.swift
//  fitness-motion-tracking
//
//  Created by Muhammad Fadjar Al Farisyi on 19/04/26.
//

import Foundation

final class PlankStartStopDetector {
	struct Configuration {
		var candidateEnterStableFrames: Int = 3
		var activeEnterStableFrames: Int = 8
		var candidateMissingToleranceFrames: Int = 2
		var activeMissingGracePeriod: TimeInterval = 2.0
	}

	private(set) var state: PlankTrackingState = .idle

	private let configuration: Configuration
	private var stableTrackableFrames = 0
	private var missingFramesInCandidate = 0

	var activeMissingGracePeriod: TimeInterval {
		configuration.activeMissingGracePeriod
	}

	init(configuration: Configuration = .init()) {
		self.configuration = configuration
	}

	@discardableResult
	func update(isTrackable: Bool, now: TimeInterval) -> PlankTrackingState {
		switch state {
		case .idle:
			return updateFromIdle(isTrackable: isTrackable, now: now)
		case .candidate(let candidateStartedAt, _):
			return updateFromCandidate(
				isTrackable: isTrackable,
				now: now,
				candidateStartedAt: candidateStartedAt
			)
		case .active(let activeStartedAt, let lastTrackableAt):
			return updateFromActive(
				isTrackable: isTrackable,
				now: now,
				activeStartedAt: activeStartedAt,
				lastTrackableAt: lastTrackableAt
			)
		case .paused:
			return updateFromPaused(isTrackable: isTrackable, now: now)
		case .ended:
			return updateFromEnded(isTrackable: isTrackable, now: now)
		}
	}

	func reset() {
		state = .idle
		stableTrackableFrames = 0
		missingFramesInCandidate = 0
	}

	@discardableResult
	private func updateFromIdle(isTrackable: Bool, now: TimeInterval) -> PlankTrackingState {
		guard isTrackable else {
			stableTrackableFrames = 0
			missingFramesInCandidate = 0
			state = .idle
			return state
		}

		stableTrackableFrames += 1

		if stableTrackableFrames >= configuration.candidateEnterStableFrames {
			missingFramesInCandidate = 0
			state = .candidate(candidateStartedAt: now, stableTrackableFrames: stableTrackableFrames)
		}

		return state
	}

	@discardableResult
	private func updateFromCandidate(
		isTrackable: Bool,
		now: TimeInterval,
		candidateStartedAt: TimeInterval
	) -> PlankTrackingState {
		if isTrackable {
			stableTrackableFrames += 1
			missingFramesInCandidate = 0

			if stableTrackableFrames >= configuration.activeEnterStableFrames {
				state = .active(activeStartedAt: now, lastTrackableAt: now)
				stableTrackableFrames = 0
				missingFramesInCandidate = 0
				return state
			}

			state = .candidate(
				candidateStartedAt: candidateStartedAt,
				stableTrackableFrames: stableTrackableFrames
			)
			return state
		}

		missingFramesInCandidate += 1
		if missingFramesInCandidate > configuration.candidateMissingToleranceFrames {
			// If we lose tracking in candidate, we drop back to idle or paused.
			// Let's just drop to paused if we already started a session before, but since we don't know, we drop to idle.
			reset()
			return state
		}

		state = .candidate(
			candidateStartedAt: candidateStartedAt,
			stableTrackableFrames: stableTrackableFrames
		)
		return state
	}

	@discardableResult
	private func updateFromActive(
		isTrackable: Bool,
		now: TimeInterval,
		activeStartedAt: TimeInterval,
		lastTrackableAt: TimeInterval
	) -> PlankTrackingState {
		guard !isTrackable else {
			state = .active(activeStartedAt: activeStartedAt, lastTrackableAt: now)
			return state
		}

		let timeSinceLastTrackable = max(0, now - lastTrackableAt)
		guard timeSinceLastTrackable >= configuration.activeMissingGracePeriod else {
			return state
		}

		// Instead of automatically ending, we PAUSE the session
		state = .paused
		stableTrackableFrames = 0
		missingFramesInCandidate = 0
		return state
	}

	@discardableResult
	private func updateFromPaused(isTrackable: Bool, now: TimeInterval) -> PlankTrackingState {
		guard isTrackable else {
			return state
		}

		stableTrackableFrames = 1
		missingFramesInCandidate = 0
		state = .candidate(candidateStartedAt: now, stableTrackableFrames: stableTrackableFrames)
		return state
	}

	@discardableResult
	private func updateFromEnded(isTrackable: Bool, now: TimeInterval) -> PlankTrackingState {
		guard isTrackable else {
			return state
		}

		stableTrackableFrames = 1
		missingFramesInCandidate = 0
		state = .candidate(candidateStartedAt: now, stableTrackableFrames: stableTrackableFrames)
		return state
	}
}

