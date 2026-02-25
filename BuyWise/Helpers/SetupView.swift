//
//  SetupView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI

struct SetupView: View {
   var hasCompletedSetup = true

    let onDone: () -> Void

    @AppStorage("bw_payType") private var payTypeRaw: String = BWPayType.monthly.rawValue
    @AppStorage("bw_monthlyIncome") private var monthlyIncome: Double = 0
    @AppStorage("bw_hourlyWage") private var hourlyWage: Double = 0
    @AppStorage("bw_weeklyHours") private var weeklyHours: Double = 40

    @State private var incomeText: String = ""
    @State private var hourlyText: String = ""
    @State private var hoursText: String = "40"
    @State private var showError = false

    private var payType: BWPayType {
        BWPayType(rawValue: payTypeRaw) ?? .monthly
    }

    var body: some View {
        ZStack {
            BWTheme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                Spacer().frame(height: 28)

                Text("Let’s make it real.")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Be honest. This stays on your device.")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))

                PayTypePicker(payTypeRaw: $payTypeRaw)
                    .padding(.top, 6)

                VStack(spacing: 14) {
                    if payType == .monthly {
                        FieldCard(title: "Monthly pay", placeholder: "e.g. 3200", text: $incomeText, keyboard: .decimalPad)
                    } else {
                        FieldCard(title: "Hourly wage", placeholder: "e.g. 18.50", text: $hourlyText, keyboard: .decimalPad)
                    }

                    FieldCard(title: "Weekly hours", placeholder: "e.g. 35", text: $hoursText, keyboard: .decimalPad)
                }
                .padding(.top, 6)

                if showError {
                    Text("Add a valid pay + weekly hours.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.red.opacity(0.9))
                        .transition(.opacity)
                }

                Spacer()

                Button {
                    save()
                } label: {
                    Text("Continue")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity)
                        .background(BWTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: BWTheme.accent.opacity(0.35), radius: 14, x: 0, y: 8)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            if monthlyIncome > 0 { incomeText = String(format: "%.0f", monthlyIncome) }
            if hourlyWage > 0 { hourlyText = String(format: "%.2f", hourlyWage) }
            if weeklyHours > 0 { hoursText = String(format: "%.1f", weeklyHours) }
        }
    }

    private func save() {
        let hours = Double(hoursText.replacingOccurrences(of: ",", with: ".")) ?? 0
        guard hours >= 1 else {
            withAnimation(.easeInOut(duration: 0.2)) { showError = true }
            BWHaptics.error()
            return
        }

        if payType == .monthly {
            let income = Double(incomeText.replacingOccurrences(of: ",", with: ".")) ?? 0
            guard income > 0 else {
                withAnimation(.easeInOut(duration: 0.2)) { showError = true }
                BWHaptics.error()
                return
            }
            monthlyIncome = income
            hourlyWage = 0
        } else {
            let wage = Double(hourlyText.replacingOccurrences(of: ",", with: ".")) ?? 0
            guard wage > 0 else {
                withAnimation(.easeInOut(duration: 0.2)) { showError = true }
                BWHaptics.error()
                return
            }
            hourlyWage = wage
            monthlyIncome = 0
        }

        weeklyHours = hours
        BWHaptics.success()
        onDone()
    }
}

private struct PayTypePicker: View {
    @Binding var payTypeRaw: String

    var body: some View {
        HStack(spacing: 10) {
            PayChip(title: "Monthly", isOn: payTypeRaw == BWPayType.monthly.rawValue) {
                payTypeRaw = BWPayType.monthly.rawValue
                BWHaptics.light()
            }
            PayChip(title: "Hourly", isOn: payTypeRaw == BWPayType.hourly.rawValue) {
                payTypeRaw = BWPayType.hourly.rawValue
                BWHaptics.light()
            }
        }
    }
}

private struct PayChip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(isOn ? BWTheme.accent.opacity(0.95) : Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(BWTheme.accent.opacity(isOn ? 0.45 : 0.18), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct FieldCard: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let keyboard: UIKeyboardType

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))

            TextField(placeholder, text: $text)
                .focused($focused)
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BWTheme.accent.opacity(focused ? 0.75 : 0.25), lineWidth: 1)
                        )
                )
                .shadow(color: BWTheme.accent.opacity(focused ? 0.22 : 0.0), radius: 16, x: 0, y: 8)
                .animation(.easeInOut(duration: 0.2), value: focused)
        }
    }
}
