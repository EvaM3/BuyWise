//
//  PayWallView.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz
//

import SwiftUI
import RevenueCat

struct PaywallView: View {

    // MARK: - RevenueCat config
    let entitlementID: String              // e.g. "lifetime"
    let offeringID: String? = nil          // optional; nil uses current offering
    let packageID: String? = nil           // optional; exact package identifier if you want

    // MARK: - Routing
    let onClose: () -> Void
    let onUnlocked: () -> Void

    // MARK: - UI State
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var selectedPackage: Package?

    @State private var errorMessage: String?
    @State private var showError = false

    @State private var showSuccess = false
    @State private var successMessage = "Unlocked. Welcome to BuyWise."

    // MARK: - Legal URLs (replace with your real links)
    private let termsURL = URL(string: "https://example.com/buywise/terms")!
    private let privacyURL = URL(string: "https://example.com/buywise/privacy")!

    // Apple Standard EULA (public link)
    private let appleEULAURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    var body: some View {
        ZStack {
            BWTheme.bg.ignoresSafeArea()

            VStack(spacing: 18) {
                header

                Spacer(minLength: 8)

                valueCard
                features

                Spacer(minLength: 10)

                purchaseButton
                restoreRow
                legalLinksRow
                legalFootnote
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 18)
        }
        .accessibilityIdentifier("bw_paywall")
        .task {
            await loadOffering()
            await refreshCustomerInfoAndAutoUnlockIfNeeded()
        }
        .overlay(alignment: .top) {
            if showSuccess {
                toast(text: successMessage, systemImage: "checkmark.seal.fill")
                    .padding(.top, 14)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .alert("Something went wrong", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage ?? "Unknown error.")
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Unlock BuyWise")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)

                Text("One-time lifetime access.\nMake smarter money decisions—fast.")
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .accessibilityIdentifier("bw_paywall")
            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(10)
                    .background(Circle().fill(.white.opacity(0.08)))
            }
            .accessibilityIdentifier("bw_paywallClose")
            .accessibilityLabel("Close")
        }
    }

    // MARK: - Value Card
    private var valueCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Lifetime Access")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)

                Spacer()

                Text(priceString)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(BWTheme.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(BWTheme.accent.opacity(0.18)))
            }

            Text("Pay once, keep it forever. Perfect for quick, confident decisions—anytime.")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.72))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(BWTheme.accent.opacity(0.25), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 10)
    }

    private var priceString: String {
        selectedPackage?.storeProduct.localizedPriceString ?? "CHF 6.99"
    }

    // MARK: - Features
    private var features: some View {
        VStack(alignment: .leading, spacing: 12) {
            featureRow("checkmark.seal.fill", "Smart spending clarity", "Decide with structure, not impulse.")
            featureRow("chart.line.uptrend.xyaxis", "Long-term thinking", "See beyond the moment purchase.")
            featureRow("sparkles", "Premium flow", "Clean, focused, distraction-free experience.")
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private func featureRow(_ icon: String, _ title: String, _ subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(BWTheme.accent)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(BWTheme.accent.opacity(0.15))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.70))
            }

            Spacer(minLength: 0)
        }
    }

    // MARK: - Purchase Button
    private var purchaseButton: some View {
        Button {
            Task { await purchase() }
        } label: {
            HStack(spacing: 10) {
                if isPurchasing {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 14, weight: .semibold))
                }

                Text(isPurchasing ? "Processing..." : "Unlock Lifetime Access")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(BWTheme.accent)
                    .shadow(color: BWTheme.accent.opacity(0.45), radius: 18, x: 0, y: 10)
            )
        }
        .buttonStyle(.plain)
        .disabled(isPurchasing || isRestoring || selectedPackage == nil)
        .opacity(selectedPackage == nil ? 0.75 : 1.0)
        .accessibilityIdentifier("bw_paywallCTA")
    }

    // MARK: - Restore Row
    private var restoreRow: some View {
        HStack {
            Button {
                Task { await restore() }
            } label: {
                HStack(spacing: 8) {
                    if isRestoring {
                        ProgressView().tint(.white.opacity(0.85))
                    } else {
                        Image(systemName: "arrow.clockwise")
                    }
                    Text(isRestoring ? "Restoring..." : "Restore Purchase")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing || isRestoring)
            .accessibilityIdentifier("bw_paywallRestore")

            Spacer()

            Text("One-time • \(priceString)")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.60))
        }
        .padding(.top, 2)
    }

    // MARK: - Legal Links Row (Terms / Privacy / Apple EULA)
    private var legalLinksRow: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                Link("Terms of Use", destination: termsURL)
                Text("•").foregroundStyle(.white.opacity(0.35))
                Link("Privacy Policy", destination: privacyURL)
                Text("•").foregroundStyle(.white.opacity(0.35))
                Link("Apple EULA", destination: appleEULAURL)
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white.opacity(0.70))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .frame(maxWidth: .infinity)
            .padding(.top, 2)

           
            Button {
                Task { await restore() }
            } label: {
                Text(isRestoring ? "Restoring..." : "Restore Purchases")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.70))
            }
            .buttonStyle(.plain)
            .disabled(isPurchasing || isRestoring)
            .accessibilityIdentifier("bw_paywallRestoreSecondary")
        }
        .padding(.top, 2)
    }

    // MARK: - Legal Footnote
    private var legalFootnote: some View {
        VStack(spacing: 6) {
            Text("Payment is charged to your Apple ID account at confirmation.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.50))
                .multilineTextAlignment(.center)

            Text("If you previously purchased, use Restore.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.50))
        }
        .padding(.top, 4)
    }

    // MARK: - RevenueCat
    @MainActor
    private func loadOffering() async {
        do {
            let offerings = try await Purchases.shared.offerings()
            let chosen = (offeringID.flatMap { offerings.offering(identifier: $0) }) ?? offerings.current
            self.selectedPackage = pickLifetimePackage(from: chosen)
        } catch {
            present(message: "Unable to load purchase options. Please try again.")
        }
    }

    @MainActor
    private func refreshCustomerInfoAndAutoUnlockIfNeeded() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            if info.entitlements.active.keys.contains(entitlementID) {
                showUnlockedToastAndExit()
            }
        } catch { }
    }

    @MainActor
    private func purchase() async {
        guard let pkg = selectedPackage else {
            present(message: "Purchase option not available. Please try again.")
            return
        }

        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await Purchases.shared.purchase(package: pkg)
            if result.customerInfo.entitlements.active.keys.contains(entitlementID) {
                showUnlockedToastAndExit()
            } else {
                present(message: "Purchase completed, but access wasn't unlocked. Please restore purchases.")
            }
        } catch {
            let ns = error as NSError
            if ns.code == ErrorCode.purchaseCancelledError.rawValue { return }
            present(message: ns.localizedDescription.isEmpty ? "Purchase failed. Please try again." : ns.localizedDescription)
        }
    }

    @MainActor
    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }

        do {
            let info = try await Purchases.shared.restorePurchases()
            if info.entitlements.active.keys.contains(entitlementID) {
                showUnlockedToastAndExit()
            } else {
                present(message: "No previous purchase found for this Apple ID.")
            }
        } catch {
            let ns = error as NSError
            present(message: ns.localizedDescription.isEmpty ? "Restore failed. Please try again." : ns.localizedDescription)
        }
    }

    private func pickLifetimePackage(from offering: Offering?) -> Package? {
        guard let offering else { return nil }

        if let packageID, !packageID.isEmpty,
           let match = offering.availablePackages.first(where: { $0.identifier == packageID }) {
            return match
        }

        if let lifetime = offering.lifetime { return lifetime }

        let fallback = offering.availablePackages.first(where: {
            let id = $0.identifier.lowercased()
            return id.contains("lifetime") || id.contains("one_time") || id.contains("onetime")
        })
        return fallback ?? offering.availablePackages.first
    }

    // MARK: - Toast / Errors
    @MainActor
    private func showUnlockedToastAndExit() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            showSuccess = true
        }
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            withAnimation(.easeOut(duration: 0.2)) {
                showSuccess = false
            }
            onUnlocked()
        }
    }

    @MainActor
    private func present(message: String) {
        errorMessage = message
        showError = true
    }

    private func toast(text: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(BWTheme.accent)

            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BWTheme.accent.opacity(0.35), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
    }
}

#Preview {
    PaywallView(
        entitlementID: "lifetime",
        onClose: { },
        onUnlocked: { }
    )
}
