//
//  SettingsView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("bw_monthlyIncome") private var monthlyIncome: Double = 0
    @AppStorage("bw_weeklyHours") private var weeklyHours: Double = 40

    @AppStorage("bw_hasCompletedSetup") private var hasCompletedSetup: Bool = true
    @AppStorage("bw_hasCompletedIntro") private var hasCompletedIntro: Bool = true

    @State private var incomeText: String = ""
    @State private var hoursText: String = ""

    var body: some View {
        ZStack {
            BWTheme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                Text("Settings")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                FieldRow(title: "Monthly income", text: $incomeText, keyboard: .decimalPad)
                FieldRow(title: "Weekly hours", text: $hoursText, keyboard: .numberPad)

                Button {
                    save()
                } label: {
                    Text("Save")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(BWTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.top, 8)

                Divider().opacity(0.2).padding(.vertical, 6)

                Button(role: .destructive) {
                    resetOnboarding()
                } label: {
                    Text("Replay intro & setup")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                }

                Spacer()
            }
            .padding(22)
        }
        .onAppear {
            incomeText = monthlyIncome > 0 ? String(format: "%.0f", monthlyIncome) : ""
            hoursText = weeklyHours > 0 ? String(format: "%.0f", weeklyHours) : "40"
        }
    }

    private func save() {
        let income = Double(incomeText.replacingOccurrences(of: ",", with: ".")) ?? monthlyIncome
        let hours = Double(hoursText) ?? weeklyHours
        monthlyIncome = max(0, income)
        weeklyHours = max(1, hours)
        BWHaptics.success()
    }

    private func resetOnboarding() {
        hasCompletedIntro = false
        hasCompletedSetup = false
        BWHaptics.medium()
    }
}

private struct FieldRow: View {
    let title: String
    @Binding var text: String
    let keyboard: UIKeyboardType

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
            TextField("", text: $text)
                .keyboardType(keyboard)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BWTheme.accent.opacity(0.22), lineWidth: 1)
                        )
                )
        }
    }
}
