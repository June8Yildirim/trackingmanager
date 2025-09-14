import Observation
//
//  TimeCalculator.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-09-14.
//
import SwiftUI

@Observable
class TimerViewModel {
    var timeElapsed = 0
    var timerIsRunning = false
    var activeTimers: [UUID: (isRunning: Bool, elapsedTime: Int)] = [:]

    func startTimer(for id: UUID) {
        activeTimers[id] = (true, activeTimers[id]?.elapsedTime ?? 0)
    }
    enum TimeFormatStyle {
        case hoursMinutes  // "1h 30m" - compact with units
        case compact  // "1:30"   - minimal formatting
        case verbose  // "1 hour 30 minutes" - full words
        case full  // "1:30:00" - includes seconds
    }
    func pauseTimer(for id: UUID) {
        if var timer = activeTimers[id] {
            timer.isRunning = false
            activeTimers[id] = timer
        }
    }
    func stopTimer(for id: UUID) {
        if var timer = activeTimers[id] {
            timer.isRunning = false
            activeTimers[id] = timer
        }
    }

    func resetTimer(for id: UUID) {
        activeTimers[id] = (false, 0)
    }

    func updateTime(for id: UUID) {
        if var timer = activeTimers[id], timer.isRunning {
            timer.elapsedTime += 1
            activeTimers[id] = timer
        }
    }

    func getTime(for id: UUID) -> Int {
        return activeTimers[id]?.elapsedTime ?? 0
    }

    func isRunning(for id: UUID) -> Bool {
        return activeTimers[id]?.isRunning ?? false
    }

    func formatTime(_ totalSeconds: Int, style: TimeFormatStyle = .hoursMinutes)
        -> String
    {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        switch style {
        case .hoursMinutes:
            if hours > 0 {
                return String(format: "%dh %02dm", hours, minutes)
            } else {
                return String(format: "%dm", minutes)
            }
        case .compact:
            if hours > 0 {
                return String(format: "%d:%02d", hours, minutes)
            } else {
                return String(format: "%d:%02d", minutes, seconds)
            }

        case .verbose:
            switch (hours, minutes) {
            case (0, 0):
                return "Less than a minute"
            case (0, 1):
                return "1 minute"
            case (0, _):
                return "\(minutes) minutes"
            case (1, 0):
                return "1 hour"
            case (1, 1):
                return "1 hour 1 minute"
            case (1, _):
                return "1 hour \(minutes) minutes"
            case (_, 0):
                return "\(hours) hours"
            case (_, 1):
                return "\(hours) hours 1 minute"
            case (_, _):
                return "\(hours) hours \(minutes) minutes"
            }

        case .full:
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
    }
}
