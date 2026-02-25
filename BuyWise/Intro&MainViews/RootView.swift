//
//  RootView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//


import SwiftUI

struct RootView: View {
    @StateObject private var pro = ProManager(entitlementID: "")

    @AppStorage("bw_hasCompletedIntro") private var hasCompletedIntro: Bool = false
    @AppStorage("bw_hasCompletedSetup") private var hasCompletedSetup: Bool = false

    private var isUITestStartMain: Bool {
        ProcessInfo.processInfo.arguments.contains("-ui_start_main")
    }

    var body: some View {
        Group {
            // ✅ UI tests: always start at MainView
            if isUITestStartMain {
                MainView()
            } else {
                // ✅ Normal routing
                if !hasCompletedIntro {
                    IntroView {
                        hasCompletedIntro = true
                    }
                } else if !hasCompletedSetup {
                    SetupView {
                        hasCompletedSetup = true
                    }
                } else {
                    MainView()
                }
            }
        }
        .environmentObject(pro)          // ✅ injected into everything
        .preferredColorScheme(.dark)
    }
}
