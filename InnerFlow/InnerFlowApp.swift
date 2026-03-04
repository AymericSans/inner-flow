//
//  InnerFlowApp.swift
//  InnerFlow
//
//  Created by Aymeric Sans on 3/1/26.
//

import SwiftUI

@main
struct InnerFlowApp: App {
    @State private var dataService = DataService()
    @State private var isShowingLaunch = true
    @AppStorage("appearanceMode") private var appearanceMode = "system"

    private var preferredColorScheme: ColorScheme? {
        switch appearanceMode {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                TabView {
                    Tab("Sessions", systemImage: "moon.stars.fill") {
                        SessionsTabView()
                    }
                    Tab("Exercises", systemImage: "figure.mind.and.body") {
                        ExercisesTabView()
                    }
                }
                .environment(dataService)

                if isShowingLaunch {
                    SplashScreenView(isPresented: $isShowingLaunch)
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .preferredColorScheme(preferredColorScheme)
            .animation(.easeOut(duration: 0.5), value: isShowingLaunch)
            .task { dataService.loadData() }
        }
    }
}
