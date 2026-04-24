//
//  OnboardingPage4View.swift
//  DoplankGoGo
//
//  Halaman onboarding keempat / terakhir (Setup-3 dari 4 total halaman).
//  Menjelaskan fitur audio coaching — tombol CTA kembali orange karena ini akhir onboarding.
//

import SwiftUI

struct OnboardingPage4View: View {
    var onBack: () -> Void = {}
    var onFinish: () -> Void = {}

    var body: some View {
        ZStack(alignment: .bottom) {

            // MARK: - Background
            Color.black
                .ignoresSafeArea()

            // MARK: - Scrollable Content
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {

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

                        Text("Sound keeps you in the zone")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        Text("You never need to look up. Distinct audio cues coach you through session.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.65))
                            .lineSpacing(3)
                    }

                    // SECTION 2: Illustration Placeholder
                    // Alasan Custom: Kotak ilustrasi besar (placeholder) belum ada asset final.
                    // SF Symbol "speaker.wave.3.fill" dipilih karena paling mewakili
                    // fitur audio coaching — suara memandu user tanpa perlu menatap HP.
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(white: 0.14))
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)

                        VStack(spacing: 16) {
                            ZStack {
                                // Lingkaran efek "suara" di belakang icon
                                Circle()
                                    .fill(Color.orange.opacity(0.08))
                                    .frame(width: 100, height: 100)
                                Circle()
                                    .fill(Color.orange.opacity(0.12))
                                    .frame(width: 72, height: 72)

                                Image(systemName: "speaker.wave.3.fill")
                                    .font(.system(size: 36))
                                    .foregroundStyle(.orange.opacity(0.9))
                            }

                            Text("Audio coaching · Hands-free")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    }

                    // SECTION 3: Feature Rows
                    VStack(alignment: .leading, spacing: 20) {

                        AudioFeatureRow(
                            iconName: "speaker.badge.exclamationmark.fill",
                            title: "No need to look up",
                            description: "All coaching happens through audio. The app talks you through session."
                        )

                        Divider()
                            .background(Color.white.opacity(0.12))

                        AudioFeatureRow(
                            iconName: "speaker.wave.2.fill",
                            title: "Heard clearly at distance",
                            description: "Lower into position. Keep arms, hips, and feet aligned."
                        )
                    }

                    // Bottom padding biar konten tidak ketutup tombol
                    Spacer().frame(height: 120)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
            }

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

            // MARK: - Begin Training Button (Orange — CTA utama, akhir onboarding)
            VStack {
                Spacer()
                Button(action: onFinish) {
                    Text("Begin Training")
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
    }
}

// MARK: - Audio Feature Row Component
// Alasan Custom: Pola icon box rounded + teks dua baris sama seperti halaman lain,
// dibuat private agar tidak bocor ke scope lain.
private struct AudioFeatureRow: View {
    let iconName: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon Box
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(white: 0.16))
                    .frame(width: 44, height: 44)
                Image(systemName: iconName)
                    .font(.system(size: 20))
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
    }
}

// MARK: - Preview
#Preview("Onboarding - Page 4 (Setup-3)") {
    OnboardingPage4View(onBack: {}, onFinish: {})
        .preferredColorScheme(.dark)
}
