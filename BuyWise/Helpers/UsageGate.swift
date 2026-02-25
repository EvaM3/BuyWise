//
//  UseGate.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import Foundation
 
enum UsageGate {
    private static let key = "bw_free_try_used"

    static func hasUsedFreeTry() -> Bool {
        UserDefaults.standard.bool(forKey: key)
    }

    static func markFreeTryUsed() {
        UserDefaults.standard.set(true, forKey: key)
    }

    static func resetForUITests() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
