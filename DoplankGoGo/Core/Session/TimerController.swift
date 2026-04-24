//
//  PlankTimerController.swift
//  fitness-motion-tracking
//
//  Created by Muhammad Fadjar Al Farisyi on 19/04/26.
//

import Foundation

struct PlankTimerSnapshot {
	let displayElapsedTime: TimeInterval
	let strictElapsedTime: TimeInterval
}

final class PlankTimerController {
	private(set) var displayElapsedTime: TimeInterval = 0
	private(set) var strictElapsedTime: TimeInterval = 0

	private var accumulatedDisplayTime: TimeInterval = 0
	private var accumulatedStrictTime: TimeInterval = 0
	private var currentActiveStartedAt: TimeInterval? = nil
	private var wasMissingWithinGrace = false

	@discardableResult
	func sync(
		with state: PlankTrackingState,
		now: TimeInterval,
		isTrackable: Bool,
		gracePeriod: TimeInterval
	) -> PlankTimerSnapshot {
		switch state {
		case .idle:
			// True fresh start — reset everything
			displayElapsedTime = 0
			strictElapsedTime = 0
			accumulatedDisplayTime = 0
			accumulatedStrictTime = 0
			currentActiveStartedAt = nil
			wasMissingWithinGrace = false

		case .candidate:
			// Freeze display at accumulated values:
			// - First session: accumulated = 0, shows 0 ✓
			// - After pause: accumulated = last valid time (e.g. 28s), shows 28s ✓
			displayElapsedTime = accumulatedDisplayTime
			strictElapsedTime = accumulatedStrictTime
			currentActiveStartedAt = nil
			wasMissingWithinGrace = false

		case .paused:
			// Snap display back to the last valid (strict) plank time
			commitPausingSession()

		case .active(let activeStartedAt, let lastTrackableAt):
			if currentActiveStartedAt != activeStartedAt {
				currentActiveStartedAt = activeStartedAt
			}

			let currentDisplaySessionTime = max(0, now - activeStartedAt)
			displayElapsedTime = accumulatedDisplayTime + currentDisplaySessionTime

			let strictFromPose = max(0, lastTrackableAt - activeStartedAt)
			if isTrackable {
				if wasMissingWithinGrace {
					// Pose recovered within grace: strict catches up to display
					strictElapsedTime = displayElapsedTime
				} else {
					strictElapsedTime = max(strictElapsedTime, accumulatedStrictTime + strictFromPose)
				}
				wasMissingWithinGrace = false
			} else {
				strictElapsedTime = max(strictElapsedTime, accumulatedStrictTime + strictFromPose)
				let missingDuration = max(0, now - lastTrackableAt)
				wasMissingWithinGrace = missingDuration <= gracePeriod
			}

		case .ended(_, _, let duration):
			commitPausingSession()
			strictElapsedTime = max(strictElapsedTime, duration)
			displayElapsedTime = max(displayElapsedTime, strictElapsedTime)
			wasMissingWithinGrace = false
		}

		return PlankTimerSnapshot(
			displayElapsedTime: displayElapsedTime,
			strictElapsedTime: strictElapsedTime
		)
	}

	/// Commits the current session segment when pausing.
	/// Crucially, `accumulatedDisplayTime` is snapped to `strictElapsedTime`
	/// so the display timer **jumps back** to the last valid plank time.
	private func commitPausingSession() {
		guard currentActiveStartedAt != nil else { return }
		accumulatedDisplayTime = strictElapsedTime  // ← snap display back to last valid time
		accumulatedStrictTime = strictElapsedTime
		displayElapsedTime = strictElapsedTime      // ← immediately update published value
		currentActiveStartedAt = nil
		wasMissingWithinGrace = false
	}

	func reset() {
		displayElapsedTime = 0
		strictElapsedTime = 0
		accumulatedDisplayTime = 0
		accumulatedStrictTime = 0
		currentActiveStartedAt = nil
		wasMissingWithinGrace = false
	}
}

