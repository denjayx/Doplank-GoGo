//
//  OnboardingPage1View.swift
//  DoplankGoGo
//
//  Halaman onboarding pertama (dari 4 total halaman).
//  Menampilkan value proposition utama app dengan dua fitur unggulan.
//

import SwiftUI

struct OnboardingPage1View: View {
    var onNext: () -> Void = {}

    var body: some View {
        ZStack(alignment: .bottom) {

            // MARK: - Background Gradient
            // Alasan Custom: Desain menggunakan gradient orange-gelap khas
            // yang tidak bisa dicapai dengan background native biasa.
            LinearGradient(
                colors: [
                    Color(red: 0.55, green: 0.27, blue: 0.0),  // Dark burnt orange (atas)
                    Color.black                                  // Hitam pekat (bawah)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // MARK: - Main Content
            VStack(alignment: .leading, spacing: 0) {

                Spacer()

                // SECTION 1: Headline
                VStack(alignment: .leading, spacing: 8) {
                    // Alasan Custom: Desain butuh dua baris warna berbeda
                    // dalam satu headline — tidak bisa dicapai dengan Text native tunggal.
                    Group {
                        Text("Stop guessing.")
                            .foregroundStyle(.orange)
                        + Text("\nStart planking\nright.")
                            .foregroundStyle(.white)
                    }
                    // Alasan Custom: .largeTitle (~34pt) tidak cukup besar;
                    // desain butuh ukuran ~44pt agar impactful di hero area.
                    .font(.system(size: 44, weight: .bold))
                    .lineSpacing(2)

                    Text("Every feature is designed so you can focus on\nform, not fiddling.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                        .lineSpacing(3)
                }
                .padding(.bottom, 40)

                // SECTION 2: Feature Rows
                VStack(alignment: .leading, spacing: 20) {

                    // Feature 1: Hands-free
                    FeatureRow(
                        iconName: "camera.circle",
                        title: "Completely hands-free",
                        description: "Once your session starts, never touch your phone. The entire workout is voice + visual."
                    )

                    Divider()
                        .background(Color.white.opacity(0.15))

                    // Feature 2: Live form detection
                    FeatureRow(
                        iconName: "person.crop.circle.badge.checkmark",
                        title: "Live form detection",
                        description: "We watches your posture in real-time and signals the instant alignment slips."
                    )
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 120) // Beri ruang untuk tombol di bawah

            // MARK: - Bottom Gradient Fade
            // Biar tombol tidak tertutup tanpa mengganggu konten di atasnya
            VStack {
                Spacer()
                LinearGradient(
                    colors: [.clear, .black.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 160)
            }
            .ignoresSafeArea()

            // MARK: - Get Started Button
            VStack {
                Spacer()
                Button(action: onNext) {
                    Text("Get Started")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(.orange)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
        .background(Color.black)
    }
}

// MARK: - Feature Row Component
// Alasan Custom: Struktur icon bulat + teks dua baris tidak tersedia
// sebagai native component — dibuat minimal sesuai kebutuhan desain.
private struct FeatureRow: View {
    let iconName: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon Container
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundStyle(.orange)
            }

            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                    .lineSpacing(2)
            }
        }
    }
}

// MARK: - Preview
#Preview("Onboarding - Page 1") {
    OnboardingPage1View(onNext: {})
        .preferredColorScheme(.dark)
}
