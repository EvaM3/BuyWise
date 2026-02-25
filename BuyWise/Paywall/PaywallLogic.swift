//
//  PaywallLogic.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz

import Foundation

struct PaywallLogic {

    /// Picks a "lifetime" package identifier from a list of package identifiers.
    /// This is unit-testable without RevenueCat types.
    static func pickLifetimePackageIdentifier(
        packageIDOverride: String?,
        availablePackageIdentifiers: [String],
        lifetimeIdentifier: String?
    ) -> String? {

        if let override = packageIDOverride, !override.isEmpty,
           availablePackageIdentifiers.contains(override) {
            return override
        }

        if let lifetimeIdentifier {
            return lifetimeIdentifier
        }

        let fallback = availablePackageIdentifiers.first(where: {
            let id = $0.lowercased()
            return id.contains("lifetime") || id.contains("one_time") || id.contains("onetime")
        })

        return fallback ?? availablePackageIdentifiers.first
    }

    static func isEntitlementActive(entitlementID: String, activeEntitlementIDs: Set<String>) -> Bool {
        activeEntitlementIDs.contains(entitlementID)
    }
}
