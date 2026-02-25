//
//  PaywallUITests.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import XCTest
@testable import BuyWise


final class PaywallViewUITests: XCTestCase {


        override func setUp() {
            super.setUp()
            continueAfterFailure = false
        }

        func testPaywallCloses_byTappingTopRight() {
            let app = XCUIApplication()
            app.launchArguments += ["-ui_paywall"]
            app.launch()

           
           let paywall = app.otherElements["bw_paywall"]
         
            paywall.tapNormalized(dx: 0.93, dy: 0.08)

            XCTAssertFalse(paywall.waitForExistence(timeout: 2), "Paywall should dismiss after tapping close area")
        }
    
}

private extension XCUIElement {
    func tapNormalized(dx: CGFloat, dy: CGFloat) {
        let normalized = self.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: dy))
      //  normalized.tap()
    }
}
