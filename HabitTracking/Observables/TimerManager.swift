//
//  TimerManager.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-14.
//

import SwiftUI

// MARK: - Timer Manager
@Observable
class TimerManager {
    private var timer: Timer?
    private var startTime: Date?
    private var pausedRemaining: TimeInterval?
    private var backgroundDate: Date?
    
    func startTimer(duration: TimeInterval, onTick: @escaping (TimeInterval) -> Void, onComplete: @escaping () -> Void) {
        stopTimer()
        
        var remaining = duration
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            remaining -= 1
            onTick(remaining)
            
            if remaining <= 0 {
                self.stopTimer()
                onComplete()
            }
        }
        
        // Add timer to run loop
        RunLoop.current.add(timer!, forMode: .common)
    }
    
    func pauseTimer() {
        guard let timer = timer else { return }
        timer.invalidate()
        self.timer = nil
        
        // Save remaining time if we have a start time
        if let startTime = startTime {
            let elapsed = Date().timeIntervalSince(startTime)
            pausedRemaining = elapsed
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        startTime = nil
        pausedRemaining = nil
    }
    
    func saveBackgroundTime() {
        if timer != nil {
            backgroundDate = Date()
        }
    }
    
    func restoreBackgroundTime() {
        guard let backgroundDate = backgroundDate,
              let startTime = startTime else { return }
        
        let backgroundDuration = Date().timeIntervalSince(backgroundDate)
        pausedRemaining = (pausedRemaining ?? 0) + backgroundDuration
        self.backgroundDate = nil
    }
}
