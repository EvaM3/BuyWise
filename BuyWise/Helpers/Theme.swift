//
//  Theme.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI

enum BWTheme {
     static let bg = Color(hex: "#121218")
     static let accent = Color(hex: "#7C3AED")

    // Verdict accents (secondary)
    static let smart = Color.green
    static let think = Color.orange
    static let nope  = Color.red
}

extension Color {
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexSanitized.hasPrefix("#") { hexSanitized.removeFirst() }

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}
