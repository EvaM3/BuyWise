//
//  BuyWiseSayings.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import Foundation

struct BuyWiseSayings {

    static let lines = [
        "Impulse fades. Ownership stays.",
        "Want it… or want the feeling?",
        "Clarity > urgency.",
        "Future you is watching.",
        "Pause. Then decide.",
        "Sleep beats regret.",
        "Still worth your time?",
        "Level head. Strong move.",
        "Comfort now, cost later?",
        "You’re trading hours."
    ]

    static func random() -> String {
        lines.randomElement() ?? ""
    }
}
