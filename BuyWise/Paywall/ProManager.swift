//
//  ProManager.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import Foundation
import RevenueCat
import Combine

@MainActor
final class ProManager: ObservableObject {
    @Published private(set) var isPro: Bool
    let entitlementID: String

    init(entitlementID: String) {
        self.entitlementID = entitlementID
        self.isPro = false
    }

    func refresh() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            isPro = info.entitlements.active.keys.contains(entitlementID)
        } catch {
            // Silent: don’t block UX
        }
    }
}
