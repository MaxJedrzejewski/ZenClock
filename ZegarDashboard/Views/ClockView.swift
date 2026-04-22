//
//  ClockView.swift
//  ZegarDashboard
//
//  A large centered digital clock showing hours:minutes with smaller
//  seconds, plus the full date and day of the week below.
//

import SwiftUI

struct ClockView: View {
    let currentDate: Date

    // MARK: - Formatted strings

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: currentDate)
    }

    private var secondsString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "ss"
        return formatter.string(from: currentDate)
    }

    /// e.g. "Monday, 21 April 2026"
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: currentDate)
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { geo in
            let timeFontSize = min(geo.size.height * 0.55, geo.size.width * 0.21)
            let secondsFontSize = timeFontSize * 0.36
            let dateFontSize = max(timeFontSize * 0.12, 16)

            VStack(spacing: geo.size.height * 0.04) {
                // Main time display
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(timeString)
                        .font(.system(size: timeFontSize, weight: .ultraLight))
                        .monospacedDigit()
                        .foregroundStyle(.white)

                    Text(":\(secondsString)")
                        .font(.system(size: secondsFontSize, weight: .ultraLight))
                        .monospacedDigit()
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.leading, 4)
                }

                // Date and day of week
                Text(dateString)
                    .font(.system(size: dateFontSize, weight: .light))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    ClockView(currentDate: .now)
        .background(.black)
}
