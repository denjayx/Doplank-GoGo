//
//  OnboardingContainerView.swift
//  DoplankGoGo
//
//  Container yang mengatur alur navigasi 3 halaman onboarding (setelah pivot).
//  Page 2 (position + timer) sudah digabung, total sekarang 3 halaman.
//  Menggunakan @AppStorage untuk menyimpan status onboarding selesai.
//

import SwiftUI

struct OnboardingContainerView: View {
    // Alasan Custom: @AppStorage diperlukan untuk menyimpan flag onboarding selesai
    // ke UserDefaults agar tidak tampil lagi setelah app di-reopen. Ini bukan data model —
    // hanya satu boolean flag sederhana, standar iOS untuk onboarding flow.
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // Halaman aktif saat ini (0–2)
    @State private var currentPage = 0

    var body: some View {
        TabView(selection: $currentPage) {

            // Halaman 1: Value proposition utama
            OnboardingPage1View(onNext: { currentPage = 1 })
                .tag(0)

            // Halaman 2: Setup + timer flow (gabungan)
            OnboardingPage2View(
                onBack: { currentPage = 0 },
                onNext: { currentPage = 2 }
            )
            .tag(1)

            // Halaman 3: Audio coaching (halaman terakhir)
            OnboardingPage4View(
                onBack: { currentPage = 1 },
                onFinish: { hasCompletedOnboarding = true }
            )
            .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.3), value: currentPage)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Preview
#Preview("Onboarding Flow") {
    OnboardingContainerView()
}
