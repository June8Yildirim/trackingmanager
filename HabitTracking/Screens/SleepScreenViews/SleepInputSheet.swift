//
//  SleepInputSheet.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftData
import SwiftUI
import HealthKit

struct SleepInputSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SleepRecord.date, order: .reverse) private var sleepRecords: [SleepRecord]
    
    let selectedDate: Date
    
//    @StateObject private var healthKitManager = HealthKitManager.shared
    
    @State private var bedtime: Date = Date()
    @State private var wakeTime: Date = Date()
    @State private var quality: SleepQuality = SleepQuality.good
    @State private var notes: String = ""
    @State private var timesAwakened: Int = 0
    @State private var isLoadingHealthKit = false
    @State private var healthKitError: String? = nil
    @State private var hasHealthKitData = false
    
    private let calendar = Calendar.current
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date") {
                    DatePicker("Sleep Date", selection: Binding(
                        get: { selectedDate },
                        set: { _ in }
                    ), displayedComponents: .date)
                    .disabled(true)
                }
                
                Section("Sleep Times") {
                    // HealthKit import button
                    if !hasHealthKitData {
                        Button(action: {
                            Task {
                                await fetchFromHealthKit()
                            }
                        }) {
                            HStack {
                                if isLoadingHealthKit {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "heart.text.square.fill")
                                        .foregroundColor(.red)
                                }
                                Text(isLoadingHealthKit ? "Loading from Health..." : "Import from Health App")
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                        }
                        .disabled(isLoadingHealthKit)
                        
                        if let error = healthKitError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    } else {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Data imported from Health App")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    DatePicker("Bedtime", selection: $bedtime, displayedComponents: .hourAndMinute)
                    DatePicker("Wake Time", selection: $wakeTime, displayedComponents: .hourAndMinute)
                    
                    if calculatedDuration > 0 {
                        HStack {
                            Text("Duration")
                            Spacer()
                            Text(formattedDuration)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section("Sleep Quality") {
                    Picker("Quality", selection: $quality) {
                        ForEach(SleepQuality.allCases, id: \.self) { quality in
                            HStack {
                                Text(quality.emoji)
                                Text(quality.displayName)
                            }
                            .tag(quality)
                        }
                    }
                    
                    Stepper("Times Awakened: \(timesAwakened)", value: $timesAwakened, in: 0...10)
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Log Sleep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSleep()
                    }
                }
            }
            .onAppear {
                loadExistingRecord()
                // Automatically try to fetch from HealthKit if no existing record
                if !hasExistingRecord() {
                    Task {
                        await fetchFromHealthKit()
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    private var calculatedDuration: TimeInterval {
        // Handle case where bedtime is previous day
        let bedtimeDate = calendar.startOfDay(for: bedtime)
        let wakeDate = calendar.startOfDay(for: wakeTime)
        
        // If wake time is before bedtime, assume it's the next day
        if wakeDate <= bedtimeDate {
            if let nextDayWake = calendar.date(byAdding: .day, value: 1, to: wakeTime) {
                return nextDayWake.timeIntervalSince(bedtime)
            }
        }
        
        return wakeTime.timeIntervalSince(bedtime)
    }
    
    private var formattedDuration: String {
        let hours = Int(calculatedDuration / 3600)
        let minutes = Int((calculatedDuration.truncatingRemainder(dividingBy: 3600)) / 60)
        return "\(hours)h \(minutes)m"
    }
    
    private func hasExistingRecord() -> Bool {
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return sleepRecords.contains { record in
            let recordDay = calendar.startOfDay(for: record.date)
            return recordDay >= dayStart && recordDay < dayEnd
        }
    }
    
    private func loadExistingRecord() {
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        if let existingRecord = sleepRecords.first(where: { record in
            let recordDay = calendar.startOfDay(for: record.date)
            return recordDay >= dayStart && recordDay < dayEnd
        }) {
            if let existingBedtime = existingRecord.bedtime {
                bedtime = existingBedtime
            }
            if let existingWakeTime = existingRecord.wakeTime {
                wakeTime = existingWakeTime
            }
            quality = existingRecord.quality
            notes = existingRecord.notes ?? ""
            timesAwakened = existingRecord.timesAwakened
            hasHealthKitData = false // Existing record, not from HealthKit
        } else {
            // Set default times (yesterday evening for bedtime, today morning for wake)
            let yesterday = calendar.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
            bedtime = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: yesterday) ?? bedtime
            wakeTime = calendar.date(bySettingHour: 7, minute: 0, second: 0, of: selectedDate) ?? wakeTime
        }
    }
    
    private func fetchFromHealthKit() async {
        isLoadingHealthKit = true
        healthKitError = nil
        
        // Check if HealthKit is available
        guard HKHealthStore.isHealthDataAvailable() else {
            healthKitError = "HealthKit is not available on this device"
            isLoadingHealthKit = false
            return
        }
        
//        // Request authorization if needed
//        if !healthKitManager.checkAuthorizationStatus() {
//            let authorized = await healthKitManager.requestAuthorization()
//            if !authorized {
//                healthKitError = "HealthKit authorization denied. Please enable in Settings > Privacy & Security > Health."
//                isLoadingHealthKit = false
//                return
//            }
//        }
//        
//        // Fetch sleep data
//        if let sleepData = await healthKitManager.fetchSleepData(for: selectedDate) {
//            if let bedtimeData = sleepData.bedtime {
//                bedtime = bedtimeData
//            }
//            if let wakeTimeData = sleepData.wakeTime {
//                wakeTime = wakeTimeData
//            }
//            hasHealthKitData = true
//            healthKitError = nil
//        } else {
//            healthKitError = "No sleep data found in Health App for this date"
//        }
//        
        isLoadingHealthKit = false
    }
    
    private func saveSleep() {
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        // Check if sleep record already exists for this date
        if let existingRecord = sleepRecords.first(where: { record in
            let recordDay = calendar.startOfDay(for: record.date)
            return recordDay >= dayStart && recordDay < dayEnd
        }) {
            // Update existing record
            existingRecord.bedtime = bedtime
            existingRecord.wakeTime = wakeTime
            existingRecord.sleepDuration = calculatedDuration
            existingRecord.quality = quality
            existingRecord.notes = notes.isEmpty ? nil : notes
            existingRecord.timesAwakened = timesAwakened
            existingRecord.updatedAt = Date()
        } else {
            // Create new record
            let newRecord = SleepRecord(
                date: dayStart,
                bedtime: bedtime,
                wakeTime: wakeTime,
                sleepDuration: calculatedDuration,
                quality: quality,
                notes: notes.isEmpty ? nil : notes,
                timesAwakened: timesAwakened
            )
            modelContext.insert(newRecord)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to save sleep record: \(error)")
        }
        
        dismiss()
    }
}
