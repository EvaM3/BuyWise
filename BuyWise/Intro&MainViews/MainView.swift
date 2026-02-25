//
//  MainView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI

struct MainView: View {
    @AppStorage("bw_payType") private var payTypeRaw: String = BWPayType.monthly.rawValue
    @AppStorage("bw_monthlyIncome") private var monthlyIncome: Double = 0
    @AppStorage("bw_hourlyWage") private var hourlyWage: Double = 0
    @AppStorage("bw_weeklyHours") private var weeklyHours: Double = 40

    @State private var priceText: String
    @State private var result: BWResult? = nil

    @State private var showResult = false
    @State private var animateGlow = false

    init() {
        let args = ProcessInfo.processInfo.arguments

        if args.contains("-ui_testing"),
           let idx = args.firstIndex(of: "-bw_price"),
           idx + 1 < args.count {
            _priceText = State(initialValue: args[idx + 1])
        } else {
            _priceText = State(initialValue: "")
        }
    }

    // ✅ Paywall
    @EnvironmentObject private var pro: ProManager
    @State private var showPaywall = false

    private var payType: BWPayType {
        BWPayType(rawValue: payTypeRaw) ?? .monthly
    }

    private var hasPay: Bool {
        switch payType {
        case .monthly: return monthlyIncome > 0
        case .hourly:  return hourlyWage > 0
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                BWTheme.bg.ignoresSafeArea()

                // subtle purple pulse behind results
                if showResult {
                    RadialGradient(
                        colors: [BWTheme.accent.opacity(animateGlow ? 0.14 : 0.08), BWTheme.bg.opacity(0.0)],
                        center: .center,
                        startRadius: 80,
                        endRadius: 520
                    )
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animateGlow)
                }

                // ✅ Scroll wrapper (minimal layout change)
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        header

                        priceInputCard

                        if let result, showResult {
                            ResultStack(result: result, onUnlockTap: {
                                showPaywall = true
                            })
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        } else {
                            Spacer().frame(height: 10)
                        }

                        Spacer()

                        Button {
                            Task { await gateThenCheck() }
                        } label: {
                            Text("Check it")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity)
                                .background(BWTheme.accent)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: BWTheme.accent.opacity(0.35), radius: 14, x: 0, y: 8)
                        }
                        .buttonStyle(.plain)
                        .disabled(cleanPrice == nil || !hasPay)
                        .opacity((cleanPrice == nil || !hasPay) ? 0.55 : 1.0)
                        .padding(.bottom, 18)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Check it")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityIdentifier("bw_checkButton")
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 10)
                }
                .scrollDismissesKeyboard(.interactively) // iOS 16+
            }
            .onAppear {
                animateGlow = true
                // Optional: keep pro state fresh
                Task { await pro.refresh() }
            }
            .sheet(isPresented: $showPaywall, onDismiss: {
                Task { await pro.refresh() }
            }) {
                PaywallView(
                    entitlementID: pro.entitlementID,
                    onClose: { showPaywall = false },
                    onUnlocked: {
                        showPaywall = false
                        Task { await pro.refresh() }
                    }
                )
            }
        }
    }

    // ✅ Gate logic: 1 free try ever, unless Pro
    @MainActor
    private func gateThenCheck() async {
        await pro.refresh()

        if pro.isPro {
            check()
            return
        }

        if UsageGate.hasUsedFreeTry() {
            showPaywall = true
            return
        }

        // First free check
        check()
        UsageGate.markFreeTryUsed()
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("BUYWISE")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text("Turn price into life.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))

                Text(contextLine)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.top, 2)
            }

            Spacer()

            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(10)
                    .background(Color.white.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(BWTheme.accent.opacity(0.22), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("bw_settingsButton")
        }
        .padding(.top, 10)
    }

    private var contextLine: String {
        let hours = max(1, Int(weeklyHours.rounded()))
        switch payType {
        case .monthly:
            if monthlyIncome > 0 {
                return "Monthly: \(formatMoney(monthlyIncome)) • \(hours)h/week"
            } else {
                return "Set your pay in Settings"
            }
        case .hourly:
            if hourlyWage > 0 {
                return "Hourly: \(formatMoney(hourlyWage))/h • \(hours)h/week"
            } else {
                return "Set your pay in Settings"
            }
        }
    }

    private var priceInputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How much is it?")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))

            TextField("e.g. 129", text: $priceText)
                .keyboardType(.decimalPad)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(BWTheme.accent.opacity(0.30), lineWidth: 1)
                        )
                )
                // ✅ Accessibility belongs to the TextField (not the background shape)
                .accessibilityIdentifier("bw_priceField")
                .accessibilityLabel("Price")

            Text("We’ll translate price into time — fast.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(16)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .padding(.top, 6)
    }

    private var cleanPrice: Double? {
        let normalized = priceText.replacingOccurrences(of: ",", with: ".")
        let value = Double(normalized)
        if let v = value, v > 0 { return v }
        return nil
    }

    private func check() {
        guard let price = cleanPrice else {
            BWHaptics.warning()
            return
        }

        let calc = BuyWiseCalculator(
            payType: payType,
            monthlyIncome: monthlyIncome,
            hourlyWage: hourlyWage,
            weeklyHours: weeklyHours
        )

        let res = calc.evaluate(price: price)
        result = res

        withAnimation(.easeInOut(duration: 0.35)) {
            showResult = true
        }

        // verdict haptic
        switch res.verdict {
        case .smart:
            BWHaptics.success()
        case .think:
            BWHaptics.medium()
        case .nope:
            BWHaptics.warning()
        }

        // dismiss keyboard
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func formatMoney(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.2f", value)
        }
    }
}
