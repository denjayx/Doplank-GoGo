//
//  OnboardingPage3View.swift
//  DoplankGoGo
//
//  Halaman onboarding ketiga (Setup-2 dari 4 total halaman).
//  Menjelaskan cara kerja timer otomatis — tiga langkah berurutan.
//

import SwiftUI

struct OnboardingPage3View: View {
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

                    Text("Timer starts itself")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("The camera watches you, detects your form, and starts the timer automatically.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.65))
                        .lineSpacing(3)
                }

                // SECTION 2: Three Steps
                VStack(alignment: .leading, spacing: 0) {

                    StepRow(
                        iconName: "figure.walk",
                        title: "Enter Frame",
                        description: "Stand in front of the camera until your full body is visible."
                    )

                    // Separator line
                    HStack {
                        // Alasan Custom: garis separator hanya di area teks,
                        // disejajarkan dengan konten kanan agar icon tidak tertutup garis.
                        Rectangle()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 1)
                            .padding(.leading, 56) // lebar icon box (40) + spacing (16)
                    }

                    StepRow(
                        iconName: "dumbbell.fill",
                        title: "Hold Plank",
                        description: "Lower into position. Keep arms, hips, and feet aligned."
                    )

                    HStack {
                        Rectangle()
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 1)
                            .padding(.leading, 56)
                    }

                    StepRow(
                        iconName: "timer",
                        title: "Timer Starts",
                        description: "Correct form detected, timer begins automatically."
                    )
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 120) // ruang untuk tombol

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
}

// MARK: - Step Row Component
// Alasan Custom: Setiap step memiliki icon box rounded + teks dua baris.
// Pola ini berulang 3x di halaman ini sehingga dipisah ke private struct.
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
#Preview("Onboarding - Page 3 (Setup-2)") {
    OnboardingPage3View(onBack: {}, onNext: {})
        .preferredColorScheme(.dark)
}
