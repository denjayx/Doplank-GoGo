//
//  DoplankGoGoApp.swift
//  DoplankGoGo
//
//  Created by Deni Wijaya on 23/04/26.
//

import SwiftUI

@main
struct DoplankGoGoApp: App {
	@StateObject private var sessionResultStore = SessionResultStore()

    // Flag onboarding — disimpan di UserDefaults agar hanya tampil sekali
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                HomeView()
                    .environmentObject(sessionResultStore)
                    .preferredColorScheme(.dark)
            } else {
                OnboardingContainerView()
                    .environmentObject(sessionResultStore)
            }
        }
    }
}
