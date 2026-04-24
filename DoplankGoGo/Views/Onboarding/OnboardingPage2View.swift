//
//  OnboardingPage2View.swift
//  DoplankGoGo
//
//  Halaman onboarding kedua (dari 3 total halaman setelah pivot).
//  Menggabungkan instruksi posisi HP + alur timer otomatis dalam satu halaman,
//  menggunakan step-row style yang konsisten dan mudah dipahami.
//

import SwiftUI

struct OnboardingPage2View: View {
    var onBack: () -> Void = {}
    var onNext: () -> Void = {}

    var body: some View {
        ZStack(alignment: .bottom) {

            // MARK: - Background
            Color.black
                .ignoresSafeArea()

            // MARK: - Main Content
            VStack(alignment: .leading, spacing: 36) {

                // Back Button — teks saja, secondary, paling atas layout
                Button(action: onBack) {
                    Text("Back")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .leading)

                // SECTION 1: Label + Headline + Subtext
                VStack(alignment: .leading, spacing: 8) {
                    Text("HOW IT WORKS")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.orange)
                        .kerning(1.2)

                    Text("Set up and start in seconds")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("Follow these steps once — the app handles everything else automatically.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // SECTION 2: Step Rows (4 langkah gabungan)
                VStack(alignment: .leading, spacing: 0) {

                    StepRow(
                        iconName: "iphone",
                        title: "Position your phone",
                        description: "Place your phone 1.5–2m away, portrait mode, camera beside you."
                    )

                    stepSeparator

                    StepRow(
                        iconName: "figure.walk",
                        title: "Enter frame",
                        description: "Stand in front of the camera until your full body is visible."
                    )

                    stepSeparator

                    StepRow(
                        iconName: "dumbbell.fill",
                        title: "Hold plank",
                        description: "Lower into position. Keep arms, hips, and feet aligned."
                    )

                    stepSeparator

                    StepRow(
                        iconName: "timer",
                        title: "Timer starts itself",
                        description: "Correct form detected, timer begins automatically."
                    )
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 120)

            // MARK: - Bottom Gradient Fade
            VStack {
                Spacer()
                LinearGradient(
                    colors: [.clear, .black],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 120)
            }
            .ignoresSafeArea()

            // MARK: - Continue Button
            VStack {
                Spacer()
                Button(action: onNext) {
                    Text("Continue")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(white: 0.18))
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
    }

    // Alasan Custom: garis separator hanya di area teks (kanan icon),
    // disejajarkan agar icon tidak tertutup.
    private var stepSeparator: some View {
        Rectangle()
            .fill(Color.white.opacity(0.1))
            .frame(height: 1)
            .padding(.leading, 56) // icon 40 + spacing 16
    }
}

// MARK: - Step Row Component
// Alasan Custom: Pola icon box rounded + teks dua baris berulang 4x.
// Dibuat private struct agar tidak bocor ke scope lain.
private struct StepRow: View {
    let iconName: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon Box
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(white: 0.16))
                    .frame(width: 40, height: 40)
                Image(systemName: iconName)
                    .font(.system(size: 18))
                    .foregroundStyle(.orange)
            }

            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 20)
    }
}

// MARK: - Preview
#Preview("Onboarding - Page 2 (Merged)") {
    OnboardingPage2View(onBack: {}, onNext: {})
        .preferredColorScheme(.dark)
}
