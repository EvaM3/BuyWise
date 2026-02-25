//
//  IntroView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//
import SwiftUI

struct IntroView: View {
    let onContinue: () -> Void

    @State private var glow = false
    @State private var stage: Stage = .black

    // Demo values for intro
    private let demoPrice: Double = 240
    private let demoIncome: Double = 3000
    private let demoWeeklyHours: Double = 40

    private enum Stage {
        case black
        case hook
        case notForNeeds
        case impulseMoment
        case price
        case hours
        case verdict
        case brand
    }

    var body: some View {
        ZStack {
            BWTheme.bg.ignoresSafeArea()

            // Ambient purple glow (subtle pulse)
            RadialGradient(
                colors: [
                    BWTheme.accent.opacity(glow ? 0.14 : 0.08),
                    BWTheme.bg.opacity(0.0)
                ],
                center: .top,
                startRadius: 50,
                endRadius: 420
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: glow)

            VStack(spacing: 18) {
                Spacer()

                content

                Spacer()

                if stage == .brand {
                    VStack(spacing: 10) {
                        Text("For impulse buys — not necessities.")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.65))

                        Button(action: {
                            BWHaptics.medium()
                            onContinue()
                        }) {
                            Text("Stop the scroll-buy")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.vertical, 14)
                                .frame(maxWidth: 280)
                                .background(BWTheme.accent)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .shadow(color: BWTheme.accent.opacity(0.35), radius: 14, x: 0, y: 8)
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))

                        .buttonStyle(.plain)
                    }
                    .padding(.bottom, 18)
                }
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            glow = true
            runSequence()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch stage {

        case .black:
            Color.clear.frame(height: 1)

        case .hook:
            VStack(spacing: 10) {
                Text("You don’t need help buying")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))

                Text("You need help **pausing.**")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                
                Text("Like… just 10 seconds.")
                           .font(.system(size: 14, weight: .semibold, design: .rounded))
                           .foregroundStyle(.white.opacity(0.7))
                           .padding(.top, 4)
            }
            .multilineTextAlignment(.center)
            .transition(.opacity)

        case .notForNeeds:
            VStack(spacing: 10) {
                Text("Not for rent.")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Not for groceries.")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Not for meds.")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("We’re not judging necessities.")
                          .font(.system(size: 14, weight: .semibold, design: .rounded))
                          .foregroundStyle(.white.opacity(0.7))
                          .padding(.top, 6)

                Text("We’re judging the \"limited-time\" hoodie at 1:12am.")
                          .font(.system(size: 14, weight: .semibold, design: .rounded))
                          .foregroundStyle(.white.opacity(0.85))
                          .multilineTextAlignment(.center)
                          .padding(.top, 2)
                
                Text("For the random stuff you won’t remember buying.")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.top, 6)
            }
            .multilineTextAlignment(.center)
            .transition(.opacity.combined(with: .scale(scale: 0.98)))

        case .impulseMoment:
            VStack(spacing: 10) {
                Text("That moment when you’re about to tap")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))

                Text("“Buy Now.”")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text("BuyWise turns price into **time**.")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.top, 4)
            }
            .multilineTextAlignment(.center)
            .transition(.opacity)

        case .price:
            VStack(spacing: 10) {
                Text("Let’s be honest.")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))

                Text("$\(Int(demoPrice))")
                    .font(.system(size: 54, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .transition(.opacity.combined(with: .scale(scale: 0.98)))

        case .hours:
            HoursRevealView(hours: demoHoursWorked, subline: "Not money. Time.")
                .transition(.opacity.combined(with: .scale(scale: 0.98)))

        case .verdict:
            VStack(spacing: 14) {
                HoursRevealView(hours: demoHoursWorked, subline: "This is what you’re trading.")
                VerdictCard(verdict: .think, message: "Sleep on it.")
                    .frame(maxWidth: 360)

                Text("A 10-second check can save a week of regret.")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))

        case .brand:
            VStack(spacing: 10) {
                Text("BUYWISE")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Capsule()
                    .fill(BWTheme.accent)
                    .frame(width: 120, height: 3)
                    .transition(.scale)

                Text("Turn price into life.")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.top, 2)
            }
            .transition(.opacity)
        }
    }

    private var demoHourlyRate: Double {
        let monthlyHours = demoWeeklyHours * 4.0
        return max(0.01, demoIncome / max(1.0, monthlyHours))
    }

    private var demoHoursWorked: Double {
        demoPrice / demoHourlyRate
    }

    private func runSequence() {
        stage = .black

        // 1️⃣ Hook
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.6)) { stage = .hook }
        }

        // Give them time to read the witty hook
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            withAnimation(.easeInOut(duration: 0.5)) { stage = .notForNeeds }
        }

        // Let the jokes breathe
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.8) {
            withAnimation(.easeInOut(duration: 0.5)) { stage = .impulseMoment }
        }

        // Pause before price reveal
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.5) {
            withAnimation(.easeInOut(duration: 0.4)) { stage = .price }
        }

        // Slight delay before turning price into time
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.7) {
            withAnimation(.easeInOut(duration: 0.4)) { stage = .hours }
        }

        // Let hours sink in before verdict
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.9) {
            withAnimation(.easeInOut(duration: 0.4)) { stage = .verdict }
            BWHaptics.light()
        }

        // Brand reveal with authority
        DispatchQueue.main.asyncAfter(deadline: .now() + 12.2) {
            withAnimation(.easeInOut(duration: 0.5)) { stage = .brand }
        }
    }
}

private struct HoursRevealView: View {
    let hours: Double
    var subline: String? = nil

    @State private var animatedValue: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            Text("= \(animatedValue, specifier: "%.1f") hours of your life")
                .font(.system(size: 26, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(BWTheme.accent.opacity(0.35), lineWidth: 1)
                        )
                )
                .shadow(color: BWTheme.accent.opacity(0.18), radius: 18, x: 0, y: 10)

            if let subline {
                Text(subline)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .transition(.opacity)
            }
        }
        .onAppear {
            animatedValue = 0
            withAnimation(.easeInOut(duration: 0.65)) {
                animatedValue = hours
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                BWHaptics.light()
            }
        }
    }
}
//import SwiftUI
//
//struct IntroView: View {
//    let onContinue: () -> Void
//
//    @State private var glow = false
//    @State private var stage: Stage = .black
//
//    // Demo values for intro
//    private let demoPrice: Double = 240
//    private let demoIncome: Double = 3000
//    private let demoWeeklyHours: Double = 40
//
//    private enum Stage {
//        case black
//        case statement
//        case price
//        case hours
//        case verdict
//        case brand
//    }
//
//    var body: some View {
//        ZStack {
//            BWTheme.bg.ignoresSafeArea()
//
//            // Ambient purple glow (subtle pulse)
//            RadialGradient(
//                colors: [
//                    BWTheme.accent.opacity(glow ? 0.14 : 0.08),
//                    BWTheme.bg.opacity(0.0)
//                ],
//                center: .top,
//                startRadius: 50,
//                endRadius: 420
//            )
//            .ignoresSafeArea()
//            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: glow)
//
//            VStack(spacing: 18) {
//                Spacer()
//
//                content
//
//                Spacer()
//
//                if stage == .brand {
//                    Button(action: {
//                        BWHaptics.medium()
//                        onContinue()
//                    }) {
//                        Text("Let’s check yours")
//                            .font(.headline.weight(.semibold))
//                            .foregroundStyle(.white)
//                            .padding(.vertical, 14)
//                            .frame(maxWidth: 280)
//                            .background(BWTheme.accent)
//                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
//                            .shadow(color: BWTheme.accent.opacity(0.35), radius: 14, x: 0, y: 8)
//                    }
//                    .buttonStyle(.plain)
//                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
//                    .padding(.bottom, 22)
//                }
//            }
//            .padding(.horizontal, 22)
//        }
//        .onAppear {
//            glow = true
//            runSequence()
//        }
//    }
//
//    @ViewBuilder
//    private var content: some View {
//        switch stage {
//        case .black:
//            Color.clear.frame(height: 1)
//
//        case .statement:
//            Text("Money is time.")
//                .font(.system(size: 34, weight: .semibold, design: .rounded))
//                .foregroundStyle(.white)
//                .transition(.opacity)
//
//        case .price:
//            Text("$\(Int(demoPrice))")
//                .font(.system(size: 54, weight: .bold, design: .rounded))
//                .foregroundStyle(.white)
//                .transition(.opacity.combined(with: .scale(scale: 0.98)))
//
//        case .hours:
//            HoursRevealView(hours: demoHoursWorked)
//                .transition(.opacity.combined(with: .scale(scale: 0.98)))
//
//        case .verdict:
//            VStack(spacing: 14) {
//                HoursRevealView(hours: demoHoursWorked)
//                VerdictCard(verdict: .think, message: "Sleep on it.")
//                    .frame(maxWidth: 360)
//            }
//            .transition(.opacity.combined(with: .move(edge: .bottom)))
//
//        case .brand:
//            VStack(spacing: 10) {
//                Text("BUYWISE")
//                    .font(.system(size: 38, weight: .black, design: .rounded))
//                    .foregroundStyle(.white)
//
//                Capsule()
//                    .fill(BWTheme.accent)
//                    .frame(width: 120, height: 3)
//                    .transition(.scale)
//
//                Text("Turn price into life.")
//                    .font(.system(size: 16, weight: .medium, design: .rounded))
//                    .foregroundStyle(.white.opacity(0.8))
//                    .padding(.top, 2)
//            }
//            .transition(.opacity)
//        }
//    }
//
//    private var demoHourlyRate: Double {
//        let monthlyHours = demoWeeklyHours * 4.0
//        return max(0.01, demoIncome / max(1.0, monthlyHours))
//    }
//
//    private var demoHoursWorked: Double {
//        demoPrice / demoHourlyRate
//    }
//
//    private func runSequence() {
//        // Total ~5 seconds, staged
//        stage = .black
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
//            withAnimation(.easeInOut(duration: 0.55)) { stage = .statement }
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
//            withAnimation(.easeInOut(duration: 0.35)) { stage = .price }
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.05) {
//            withAnimation(.easeInOut(duration: 0.35)) { stage = .hours }
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.75) {
//            withAnimation(.easeInOut(duration: 0.35)) { stage = .verdict }
//            BWHaptics.light()
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 3.90) {
//            withAnimation(.easeInOut(duration: 0.45)) { stage = .brand }
//        }
//    }
//}
//
//private struct HoursRevealView: View {
//    let hours: Double
//    @State private var animatedValue: Double = 0
//
//    var body: some View {
//        VStack(spacing: 10) {
//            Text("= \(animatedValue, specifier: "%.1f") hours of your life")
//                .font(.system(size: 26, weight: .semibold, design: .rounded))
//                .foregroundStyle(.white)
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .background(
//                    RoundedRectangle(cornerRadius: 16, style: .continuous)
//                        .fill(Color.white.opacity(0.06))
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 16, style: .continuous)
//                                .stroke(BWTheme.accent.opacity(0.35), lineWidth: 1)
//                        )
//                )
//                .shadow(color: BWTheme.accent.opacity(0.18), radius: 18, x: 0, y: 10)
//        }
//        .onAppear {
//            animatedValue = 0
//            withAnimation(.easeInOut(duration: 0.65)) {
//                animatedValue = hours
//            }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
//                BWHaptics.light()
//            }
//        }
//    }
//}
