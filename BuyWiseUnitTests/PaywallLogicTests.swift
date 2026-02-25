//
//  PaywallLogicTests.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz


import XCTest
@testable import BuyWise


final class PaywallLogicTests: XCTestCase {

    func testPickLifetime_prefersExplicitPackageIDOverride_whenPresentAndMatches() {
        let result = PaywallLogic.pickLifetimePackageIdentifier(
            packageIDOverride: "my_lifetime_pkg",
            availablePackageIdentifiers: ["weekly", "my_lifetime_pkg", "monthly"],
            lifetimeIdentifier: "rc_lifetime"
        )
        XCTAssertEqual(result, "my_lifetime_pkg")
    }

    func testPickLifetime_usesLifetimeIdentifier_whenNoOverride() {
        let result = PaywallLogic.pickLifetimePackageIdentifier(
            packageIDOverride: nil,
            availablePackageIdentifiers: ["weekly", "monthly"],
            lifetimeIdentifier: "rc_lifetime"
        )
        XCTAssertEqual(result, "rc_lifetime")
    }

    func testPickLifetime_fallsBackToHeuristicMatching_whenNoLifetimeProvided() {
        let result = PaywallLogic.pickLifetimePackageIdentifier(
            packageIDOverride: nil,
            availablePackageIdentifiers: ["weekly", "best_onetime_offer", "monthly"],
            lifetimeIdentifier: nil
        )
        XCTAssertEqual(result, "best_onetime_offer")
    }

    func testPickLifetime_fallsBackToFirstAvailable_whenNothingMatches() {
        let result = PaywallLogic.pickLifetimePackageIdentifier(
            packageIDOverride: nil,
            availablePackageIdentifiers: ["weekly", "monthly"],
            lifetimeIdentifier: nil
        )
        XCTAssertEqual(result, "weekly")
    }

    func testPickLifetime_returnsNil_whenNoPackages() {
        let result = PaywallLogic.pickLifetimePackageIdentifier(
            packageIDOverride: nil,
            availablePackageIdentifiers: [],
            lifetimeIdentifier: nil
        )
        XCTAssertNil(result)
    }

    func testEntitlementActive_trueWhenContainsID() {
        XCTAssertTrue(PaywallLogic.isEntitlementActive(
            entitlementID: "lifetime",
            activeEntitlementIDs: ["lifetime", "pro_monthly"]
        ))
    }

    func testEntitlementActive_falseWhenMissingID() {
        XCTAssertFalse(PaywallLogic.isEntitlementActive(
            entitlementID: "lifetime",
            activeEntitlementIDs: ["pro_monthly"]
        ))
    }
}
