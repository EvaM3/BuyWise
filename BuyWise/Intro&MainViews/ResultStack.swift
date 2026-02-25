//
//  ResultStack.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI

struct ResultStack: View {
    let result: BWResult
    let onUnlockTap: (() -> Void)?

    @EnvironmentObject private var pro: ProManager

    @State private var percentShown = false
    @State private var hoursShown = false
    @State private var verdictShown = false
    @State private var saying: String = ""

    private let fullWorkDayHours: Double = 8

    var body: some View {
        VStack(spacing: 14) {

            if percentShown {
                StatRow(
                    title: "Of your monthly income",
                    value: String(format: "%.1f%%", result.percentOfIncome * 100)
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            if hoursShown {
                VStack(spacing: 6) {
                    StatRow(
                        title: "Hours of your life",
                        value: String(format: "%.1f", result.hoursWorked)
                    )

                    if result.hoursWorked >= fullWorkDayHours {
                        Text(workdayLine)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.65))
                            .transition(.opacity)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            if verdictShown {
                VStack(spacing: 10) {
                    VerdictCard(verdict: result.verdict, message: result.message)

                    Text(saying)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                        .transition(.opacity)

                    // ✅ Paywall nudge (only if NOT Pro AND free try already used)
                    if shouldShowFreeCheckUsedBanner {
                        freeCheckUsedBanner
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    // 24h reminder button only for THINK
                    if result.verdict == .think {
                        ReminderButton()
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            }
        }
        .accessibilityIdentifier("bw_resultStack")
        .onAppear {
            percentShown = false
            hoursShown = false
            verdictShown = false
            saying = BuyWiseSayings.random()

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(.easeInOut(duration: 0.25)) { percentShown = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                withAnimation(.easeInOut(duration: 0.25)) { hoursShown = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.40) {
                withAnimation(.easeInOut(duration: 0.30)) { verdictShown = true }
            }
        }
    }

    private var shouldShowFreeCheckUsedBanner: Bool {
        // Show only if: not Pro, free try is used, and we have an action to unlock
        !pro.isPro && UsageGate.hasUsedFreeTry() && onUnlockTap != nil
    }

    private var freeCheckUsedBanner: some View {
        Button {
            onUnlockTap?()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(BWTheme.accent)

                Text("Free check used — unlock unlimited checks.")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.88))

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(BWTheme.accent.opacity(0.35), lineWidth: 1)
                    )
            )
            .shadow(color: BWTheme.accent.opacity(0.18), radius: 14, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Unlock unlimited checks")
        .accessibilityHint("Opens lifetime access paywall")
    }

    private var workdayLine: String {
        let days = Int((result.hoursWorked / fullWorkDayHours).rounded(.toNearestOrAwayFromZero))
        let clamped = max(1, days)
        return "≈ \(clamped) full workday\(clamped == 1 ? "" : "s")"
    }
}

// MARK: - Small components used by ResultStack

struct StatRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
            Spacer()
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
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

struct VerdictCard: View {
    let verdict: BWVerdict
    let message: String

    private var title: String {
        switch verdict {
        case .smart: return "SMART"
        case .think: return "THINK"
        case .nope:  return "NOT WORTH IT"
        }
    }

    private var icon: String {
        switch verdict {
        case .smart: return "checkmark.circle.fill"
        case .think: return "pause.circle.fill"
        case .nope:  return "xmark.octagon.fill"
        }
    }

    private var accent: Color {
        switch verdict {
        case .smart: return BWTheme.smart
        case .think: return BWTheme.think
        case .nope:  return BWTheme.nope
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(accent)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text(message)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
            }

            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(accent.opacity(0.55), lineWidth: 1)
                )
        )
        .shadow(color: accent.opacity(0.18), radius: 18, x: 0, y: 10)
    }
}
//import SwiftUI
//
//struct ResultStack: View {
//    let result: BWResult
//
//    @State private var percentShown = false
//    @State private var hoursShown = false
//    @State private var verdictShown = false
//    @State private var saying: String = ""
//
//    private let fullWorkDayHours: Double = 8
//
//    var body: some View {
//        VStack(spacing: 14) {
//
//            if percentShown {
//                StatRow(
//                    title: "Of your monthly income",
//                    value: String(format: "%.1f%%", result.percentOfIncome * 100)
//                )
//                .transition(.opacity.combined(with: .move(edge: .bottom)))
//            }
//
//            if hoursShown {
//                VStack(spacing: 6) {
//                    StatRow(
//                        title: "Hours of your life",
//                        value: String(format: "%.1f", result.hoursWorked)
//                    )
//
//                    if result.hoursWorked >= fullWorkDayHours {
//                        Text(workdayLine)
//                            .font(.system(size: 13, weight: .medium, design: .rounded))
//                            .foregroundStyle(.white.opacity(0.65))
//                            .transition(.opacity)
//                    }
//                }
//                .transition(.opacity.combined(with: .move(edge: .bottom)))
//            }
//
//            if verdictShown {
//                VStack(spacing: 10) {
//                    VerdictCard(verdict: result.verdict, message: result.message)
//
//                    Text(saying)
//                        .font(.system(size: 13, weight: .medium, design: .rounded))
//                        .foregroundStyle(.white.opacity(0.6))
//                        .multilineTextAlignment(.center)
//                        .padding(.top, 4)
//                        .transition(.opacity)
//
//                    // 24h reminder button only for THINK
//                    if result.verdict == .think {
//                        ReminderButton()
//                            .transition(.opacity.combined(with: .move(edge: .bottom)))
//                    }
//                }
//            }
//        }
//        .onAppear {
//            percentShown = false
//            hoursShown = false
//            verdictShown = false
//            saying = BuyWiseSayings.random()
//
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
//                withAnimation(.easeInOut(duration: 0.25)) { percentShown = true }
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
//                withAnimation(.easeInOut(duration: 0.25)) { hoursShown = true }
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.40) {
//                withAnimation(.easeInOut(duration: 0.30)) { verdictShown = true }
//            }
//        }
//    }
//
//    private var workdayLine: String {
//        // Round to nearest whole workdays for “hits hard but fair”
//        let days = Int((result.hoursWorked / fullWorkDayHours).rounded(.toNearestOrAwayFromZero))
//        let clamped = max(1, days)
//        return "≈ \(clamped) full workday\(clamped == 1 ? "" : "s")"
//    }
//}
//
//// MARK: - Small components used by ResultStack
//
//struct StatRow: View {
//    let title: String
//    let value: String
//
//    var body: some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14, weight: .semibold, design: .rounded))
//                .foregroundStyle(.white.opacity(0.75))
//            Spacer()
//            Text(value)
//                .font(.system(size: 18, weight: .bold, design: .rounded))
//                .foregroundStyle(.white)
//        }
//        .padding(.horizontal, 14)
//        .padding(.vertical, 12)
//        .background(
//            RoundedRectangle(cornerRadius: 16, style: .continuous)
//                .fill(Color.white.opacity(0.06))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16, style: .continuous)
//                        .stroke(BWTheme.accent.opacity(0.22), lineWidth: 1)
//                )
//        )
//    }
//}
//
//struct VerdictCard: View {
//    let verdict: BWVerdict
//    let message: String
//
//    private var title: String {
//        switch verdict {
//        case .smart: return "SMART"
//        case .think: return "THINK"
//        case .nope:  return "NOT WORTH IT"
//        }
//    }
//
//    private var icon: String {
//        switch verdict {
//        case .smart: return "checkmark.circle.fill"
//        case .think: return "pause.circle.fill"
//        case .nope:  return "xmark.octagon.fill"
//        }
//    }
//
//    private var accent: Color {
//        switch verdict {
//        case .smart: return BWTheme.smart
//        case .think: return BWTheme.think
//        case .nope:  return BWTheme.nope
//        }
//    }
//
//    var body: some View {
//        HStack(spacing: 12) {
//            Image(systemName: icon)
//                .font(.system(size: 22, weight: .bold))
//                .foregroundStyle(accent)
//
//            VStack(alignment: .leading, spacing: 4) {
//                Text(title)
//                    .font(.system(size: 14, weight: .black, design: .rounded))
//                    .foregroundStyle(.white)
//
//                Text(message)
//                    .font(.system(size: 14, weight: .semibold, design: .rounded))
//                    .foregroundStyle(.white.opacity(0.75))
//            }
//
//            Spacer()
//        }
//        .padding(16)
//        .background(
//            RoundedRectangle(cornerRadius: 20, style: .continuous)
//                .fill(Color.white.opacity(0.06))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 20, style: .continuous)
//                        .stroke(accent.opacity(0.55), lineWidth: 1)
//                )
//        )
//        .shadow(color: accent.opacity(0.18), radius: 18, x: 0, y: 10)
//    }
//}
