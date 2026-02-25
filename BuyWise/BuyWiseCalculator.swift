//
//  BuyWiseCalculator.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz 
//

import Foundation

enum BWVerdict {
    case smart, think, nope
}

enum BWPayType: String {
    case monthly = "monthly"
    case hourly = "hourly"
}

struct BWResult {
    let price: Double
    let percentOfIncome: Double
    let hoursWorked: Double
    let verdict: BWVerdict
    let message: String
}

struct BuyWiseCalculator {
    let payType: BWPayType
    let monthlyIncome: Double      // used if payType == .monthly
    let hourlyWage: Double         // used if payType == .hourly
    let weeklyHours: Double

    // Under 3%: Smart | 3–8%: Think | Over 8%: Not worth it
    private let smartThreshold: Double = 0.03
    private let thinkThreshold: Double = 0.08

    func evaluate(price: Double) -> BWResult {
        let safeWeeklyHours = max(1.0, weeklyHours)
        let hoursPerMonth = safeWeeklyHours * 4.0

        let effectiveMonthlyIncome: Double
        let effectiveHourlyRate: Double

        switch payType {
        case .monthly:
            effectiveMonthlyIncome = max(1.0, monthlyIncome)
            effectiveHourlyRate = max(0.01, effectiveMonthlyIncome / max(1.0, hoursPerMonth))
        case .hourly:
            effectiveHourlyRate = max(0.01, hourlyWage)
            effectiveMonthlyIncome = max(1.0, effectiveHourlyRate * hoursPerMonth)
        }

        let pct = price / effectiveMonthlyIncome
        let hours = price / effectiveHourlyRate

        let verdict: BWVerdict
        let message: String

        if pct < smartThreshold {
            verdict = .smart
            message = "You’re good. No guilt."
        } else if pct < thinkThreshold {
            verdict = .think
            message = "Sleep on it."
        } else {
            verdict = .nope
            message = "That’s a long shift."
        }

        return BWResult(
            price: price,
            percentOfIncome: pct,
            hoursWorked: hours,
            verdict: verdict,
            message: message
        )
    }
}
