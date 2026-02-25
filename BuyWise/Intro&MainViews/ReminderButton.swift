//
//  ReminderButton.swift
//  BuyWise
//
//  Created by Eva Sira Madarasz 
//

import SwiftUI
import UserNotifications

struct ReminderButton: View {

    @State private var scheduled = false

    var body: some View {
        Button {
            scheduleReminder()
        } label: {
            Text(scheduled ? "Reminder set for tomorrow." : "Remind me tomorrow")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(BWTheme.accent.opacity(0.35), lineWidth: 1)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private func scheduleReminder() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            content.title = "Still thinking about it?"
            content.body = "Check BuyWise again before you decide."
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 86400, repeats: false)

            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request)
        }

        scheduled = true
        BWHaptics.medium()
    }
}
