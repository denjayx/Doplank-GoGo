import Foundation
import Combine
import AVFoundation
import Vision
import UIKit

@MainActor
final class SessionViewModel: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
	
	// MARK: - Published UI State
	
	@Published var trackingState: PlankTrackingState = .idle
	@Published var displayElapsedTime: TimeInterval = 0
	@Published var currentMistake: PlankFormMistakeType? = nil
	@Published var activeSideLabel: String? = nil
	@Published var joints: [PlankJointType: CGPoint] = [:]
	@Published var cameraFrameSize: CGSize = .zero
	@Published private(set) var latestSessionResult: PlankSession? = nil
	
	// MARK: - Vision Pipeline
	
	private nonisolated let bodyPoseRequest: VNDetectHumanBodyPoseRequest = {
		let request = VNDetectHumanBodyPoseRequest()
		request.revision = VNDetectHumanBodyPoseRequestRevision1
		return request
	}()
	
	// MARK: - Tracking Core Components
	
	private let frameBuilder = PoseFrameBuilder(minimumConfidence: 0.3)
	private let sideNormalizer = PoseSideNormalizer()
	private let poseSmoother = PoseSmoother()
	private let frameValidator = PoseFrameValidator()
	
	// MARK: - Feedback & Coaching Components
	
	private let mistakeDetector = PlankMistakeDetector()
	private let voiceCoach = PlankVoiceCoach()
	private var lastSpokenMistake: PlankFormMistakeType? = nil
	private var wasRunningInPreviousFrame: Bool = false
	private let alignmentCueInterval: TimeInterval = 5.0
	private var lastAlignmentCueAt: TimeInterval = -999  // -999 supaya langsung bunyi saat pertama kali
	
	// MARK: - Voice Milestones
	
	private var hasSpokenSessionStart: Bool = false
	private var lastSpokenIntervalMark: Int = 0  // dalam detik
	private let intervalCues: [String] = [
		"Fifteen seconds! Great start, keep breathing.",
		"Thirty seconds! Your core is working hard, stay with it.",
		"Forty-five seconds! Almost a minute, you've got this.",
		"One minute! Incredible. You're stronger than you think.",
		"Seventy-five seconds! Elite level endurance right here.",
		"Ninety seconds! Your body is a machine. Don't stop now.",
		"Two minutes! Legendary. Very few people make it this far.",
		"Two fifteen! You are absolutely unstoppable.",
		"Two thirty! Breathe deep. Mind over muscle.",
		"Two forty-five! Stay locked in. The finish line is yours to set.",
		"Three minutes! You just entered the top one percent.",
	]
	
	// MARK: - Session Controllers
	
	private let startStopDetector = PlankStartStopDetector()
	private let timerController = PlankTimerController()
	private var lastStrictElapsedTime: TimeInterval = 0

	// MARK: - Auto Calibration

	/// Menentukan calibration case secara otomatis berdasarkan:
	/// - Orientasi perangkat saat ini (landscape kiri/kanan, portrait)
	/// - Sisi tubuh yang terdeteksi oleh kamera (kiri atau kanan)
	///
	/// Dengan ini, sistem otomatis menyesuaikan threshold dan perhitungan
	/// skor tanpa peduli dari arah mana user melakukan plank.
	private var currentCalibrationCase: PlankCalibrationCase? {
		let side = sideNormalizer.activeSideLabel  // "left" atau "right", nil jika belum terdeteksi
		let orientation = UIDevice.current.orientation

		switch orientation {
		case .landscapeLeft, .landscapeRight:
			// Landscape: kepala bisa di kiri atau kanan frame
			if side == "left" {
				return .landscapeTiltLeftPlankLeft
			} else if side == "right" {
				return .landscapeTiltRightPlankRight
			}
			return nil
		default:
			// Portrait (default): kepala selalu di atas
			if side == "left" {
				return .portraitPlankLeft
			} else if side == "right" {
				return .portraitPlankRight
			}
			return nil
		}
	}

	// MARK: - Result Aggregation

	private var activeFrameCount: Int = 0
	private var cleanFormFrameCount: Int = 0
	private var recordedMistakes: [PlankMistake] = []
	private var lastRecordedMistake: PlankFormMistakeType? = nil
	private var lastRecordedMistakeAt: TimeInterval = 0
	private let mistakeRecordCooldown: TimeInterval = 1.25
	
	// MARK: - Init
	
	override init() {
		super.init()
	}
	
	// MARK: - Capture Output Delegate
	
	nonisolated func captureOutput(
		_ output: AVCaptureOutput,
		didOutput sampleBuffer: CMSampleBuffer,
		from connection: AVCaptureConnection
	) {
		// Dijalankan di background thread oleh AVFoundation
		let handler = VNImageRequestHandler(cmSampleBuffer: sampleBuffer, orientation: .up, options: [:])
		
		let seconds = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds
		let timestamp = (seconds.isFinite && seconds > 0) ? seconds : Date().timeIntervalSince1970
		
		do {
			try handler.perform([bodyPoseRequest])
			guard let observation = bodyPoseRequest.results?.first else {
				// Tidak ada orang yang terdeteksi
				Task { @MainActor in
					self.updatePipelineWithNoPose(now: timestamp)
				}
				return
			}
			
			// Orang terdeteksi, lanjutkan pemrosesan
			Task { @MainActor in
				self.processObservation(observation, sampleBuffer: sampleBuffer, timestamp: timestamp)
			}
			
		} catch {
			print("🚨 Vision request failed: \(error)")
		}
	}
	
	// MARK: - Pipeline Processing
	
	private func processObservation(
		_ observation: VNHumanBodyPoseObservation,
		sampleBuffer: CMSampleBuffer,
		timestamp: TimeInterval
	) {
		let wasRunningBeforeUpdate = wasRunningInPreviousFrame

		// 1. Build Frame
		guard let rawFrame = frameBuilder.buildFrame(from: observation, sampleBuffer: sampleBuffer) else {
			updatePipelineWithNoPose(now: timestamp)
			return
		}
		
		let now = rawFrame.timestamp
		
		// 2. Normalize & Smooth
		let normalizedFrame = sideNormalizer.normalize(frame: rawFrame)
		let smoothedFrame = poseSmoother.smooth(frame: normalizedFrame)
		
		// 3. Validation: cek apakah tubuh terdeteksi
		let isTrackable = frameValidator.isFrameTrackable(smoothedFrame)
		
		// 4. Evaluasi apakah pose benar-benar posisi PLANK (horizontal, elbow & hip valid).
		//    Ini harus dilakukan SEBELUM state machine — karena StartStopDetector
		//    hanya boleh mulai timer jika pose adalah plank sejati, bukan sekadar tubuh terlihat.
		var isEligibleForTimer = false
		if isTrackable {
			isEligibleForTimer = frameValidator.isFrameEligibleForPlankTimer(
				smoothedFrame,
				activeSideLabel: activeSideLabel,
				calibrationCase: currentCalibrationCase
			)
		}
		
		// 5. Session State Machine Update — gunakan isEligibleForTimer, bukan isTrackable,
		//    sehingga timer hanya mulai saat pose benar-benar plank.
		let newState = startStopDetector.update(isTrackable: isEligibleForTimer, now: now)
		let timerSnapshot = timerController.sync(
			with: newState,
			now: now,
			isTrackable: isEligibleForTimer,
			gracePeriod: startStopDetector.activeMissingGracePeriod
		)
		
		let isRunningNow = newState.isRunning
		let justStarted = !wasRunningBeforeUpdate && isRunningNow
		
		if wasRunningBeforeUpdate && !isRunningNow {
			voiceCoach.reset()
			lastSpokenMistake = nil
			lastRecordedMistake = nil
		}
		if !isRunningNow {
			speakAlignmentGuidanceIfNeeded(now: now)
		}
		
		// Umumkan ketika sesi baru saja mulai
		if justStarted && !hasSpokenSessionStart {
			voiceCoach.speak("Go! Your plank has started.", now: now, force: true)
			hasSpokenSessionStart = true
		}

		// 6. Feedback Evaluation (hanya jika sudah eligible)
		var feedbackMistake: PlankFormMistakeType? = nil
		
		if isEligibleForTimer {
			let feedback = mistakeDetector.evaluate(
				frame: smoothedFrame,
				activeSideLabel: activeSideLabel,
				calibrationCase: currentCalibrationCase,
				now: now
			)
			
			// Simpan sisi dominan yang sedang menghadap kamera (kiri/kanan)
			if let side = feedback.metrics.activeSideLabel {
				self.activeSideLabel = side
			}
			
			feedbackMistake = feedback.primaryMistake
			
			// Voice Coaching — Mistake
			if let primaryMistake = feedbackMistake, isRunningNow {
				let isNewPrimaryMistake = primaryMistake != lastSpokenMistake
				voiceCoach.speak(
					primaryMistake.coachingInstruction,
					now: now,
					force: isNewPrimaryMistake
				)
				lastSpokenMistake = primaryMistake
			} else if isRunningNow {
				lastSpokenMistake = nil
				// Voice Coaching — Interval Milestone
				speakIntervalCueIfNeeded(elapsed: timerSnapshot.strictElapsedTime, now: now)
			}
		}

		if isRunningNow {
			// Hanya hitung frame yang benar-benar bisa dievaluasi (pose terdeteksi + eligible).
			// Frame di mana tracking hilang (kamera tertutup sebentar dalam grace period)
			// tidak masuk kalkulasi sama sekali — supaya tidak menurunkan skor secara tidak adil.
			if isTrackable && isEligibleForTimer {
				activeFrameCount += 1
				if feedbackMistake == nil {
					cleanFormFrameCount += 1
				}
			}
			recordMistakeIfNeeded(
				feedbackMistake,
				now: now,
				elapsed: timerSnapshot.strictElapsedTime
			)
		}
		
		// 7. Update UI State
		self.trackingState = newState
		self.displayElapsedTime = timerSnapshot.displayElapsedTime
		self.currentMistake = feedbackMistake
		self.joints = smoothedFrame.joints.mapValues { $0.location }
		self.cameraFrameSize = smoothedFrame.sourceImageSize
		self.lastStrictElapsedTime = timerSnapshot.strictElapsedTime
		self.wasRunningInPreviousFrame = isRunningNow
	}
	
	private func updatePipelineWithNoPose(now: TimeInterval) {
		let wasRunningBeforeUpdate = wasRunningInPreviousFrame

		let newState = startStopDetector.update(isTrackable: false, now: now)
		let timerSnapshot = timerController.sync(
			with: newState,
			now: now,
			isTrackable: false,
			gracePeriod: startStopDetector.activeMissingGracePeriod
		)
		
		self.trackingState = newState
		self.displayElapsedTime = timerSnapshot.displayElapsedTime
		self.currentMistake = nil
		self.joints = [:]
		self.cameraFrameSize = .zero
		self.lastStrictElapsedTime = timerSnapshot.strictElapsedTime
		self.wasRunningInPreviousFrame = newState.isRunning

		if !newState.isRunning {
			speakAlignmentGuidanceIfNeeded(now: now)
		}
		recordMistakeIfNeeded(nil, now: now, elapsed: timerSnapshot.strictElapsedTime)

		if wasRunningBeforeUpdate && !newState.isRunning {
			voiceCoach.reset()
			lastSpokenMistake = nil
			lastRecordedMistake = nil
		}
	}
	
	// MARK: - Actions

	func finalizeSessionResult() -> PlankSession? {
		let duration = max(0, max(timerController.strictElapsedTime, lastStrictElapsedTime))
		guard duration >= 1 else { return nil }

		let ratio = activeFrameCount > 0 ? Double(cleanFormFrameCount) / Double(activeFrameCount) : 1.0
		let perfectDuration = duration * ratio
		let imperfectDuration = duration - perfectDuration

		let result = PlankSession(
			date: .now,
			duration: duration,
			perfectDuration: perfectDuration,
			imperfectDuration: imperfectDuration,
			score: calculateSessionScore(),
			mistakeCount: recordedMistakes.count,
			mistakes: recordedMistakes
		)

		latestSessionResult = result
		return result
	}
	
	func resetSession() {
		startStopDetector.reset()
		timerController.reset()
		mistakeDetector.reset()
		voiceCoach.reset()
		
		trackingState = .idle
		displayElapsedTime = 0
		currentMistake = nil
		activeSideLabel = nil
		lastSpokenMistake = nil
		wasRunningInPreviousFrame = false
		lastStrictElapsedTime = 0

		activeFrameCount = 0
		cleanFormFrameCount = 0
		recordedMistakes = []
		lastRecordedMistake = nil
		lastRecordedMistakeAt = 0
		latestSessionResult = nil
		lastAlignmentCueAt = -999
		hasSpokenSessionStart = false
		lastSpokenIntervalMark = 0
	}

	private func speakAlignmentGuidanceIfNeeded(now: TimeInterval) {
		// Ulangi setiap 5 detik selama user belum align
		guard now - lastAlignmentCueAt >= alignmentCueInterval else { return }
		voiceCoach.speak("Align your body", now: now, force: true)
		lastAlignmentCueAt = now
	}

	private func speakIntervalCueIfNeeded(elapsed: TimeInterval, now: TimeInterval) {
		let intervalSeconds = 15
		let currentMark = Int(elapsed) / intervalSeconds * intervalSeconds
		// Hanya bicara jika kita menyeberangi milestone baru (bukan milestone 0)
		guard currentMark > 0, currentMark > lastSpokenIntervalMark else { return }
		lastSpokenIntervalMark = currentMark
		
		// Pilih kalimat berdasarkan urutan milestone (index 0 = 15s, 1 = 30s, dst)
		let index = (currentMark / intervalSeconds) - 1
		let phrase: String
		if index < intervalCues.count {
			phrase = intervalCues[index]
		} else {
			// Setelah semua kalimat habis, cycling generic phrases
			let genericCues = [
				"Still going! This is what champions are made of.",
				"Every second counts. Keep pushing.",
				"Your mental strength is showing. Don't give up.",
				"Breathe. Tighten your core. You own this.",
			]
			phrase = genericCues[(index - intervalCues.count) % genericCues.count]
		}
		
		voiceCoach.speak(phrase, now: now, force: true)
	}

	private func calculateSessionScore() -> Int {
		guard activeFrameCount > 0 else {
			return recordedMistakes.isEmpty ? 100 : max(0, 100 - min(40, recordedMistakes.count * 4))
		}

		let qualityRatio = Double(cleanFormFrameCount) / Double(activeFrameCount)
		let qualityScore = Int((qualityRatio * 100).rounded())
		let correctionPenalty = min(35, recordedMistakes.count * 2)
		return max(0, min(100, qualityScore - correctionPenalty))
	}

	private func recordMistakeIfNeeded(
		_ mistake: PlankFormMistakeType?,
		now: TimeInterval,
		elapsed: TimeInterval
	) {
		guard let mistake else {
			lastRecordedMistake = nil
			return
		}

		let isNewType = mistake != lastRecordedMistake
		let cooldownPassed = (now - lastRecordedMistakeAt) >= mistakeRecordCooldown
		guard isNewType || cooldownPassed else { return }

		recordedMistakes.append(
			PlankMistake(
				timestamp: max(0, elapsed),
				label: mistake.displayText,
				thumbnail: nil
			)
		)

		lastRecordedMistake = mistake
		lastRecordedMistakeAt = now
	}
}
