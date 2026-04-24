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

    var body: some Scene {
        WindowGroup {
            HomeView()
				.environmentObject(sessionResultStore)
				.preferredColorScheme(.dark)
        }

    }
}
