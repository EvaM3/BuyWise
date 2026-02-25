//
//  BuyWiseApp.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI
import RevenueCat

@main
struct BuyWiseApp: App {

    init() {
        Purchases.logLevel = .info
        Purchases.configure(withAPIKey: "YOUR_PUBLIC_SDK_KEY")
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(ProManager(entitlementID: "lifetime"))
        }
    }
}
