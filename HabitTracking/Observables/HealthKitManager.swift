////
////  HealthKitManager.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//import Foundation
//import HealthKit
//import Observation
//
//@MainActor
//class HealthKitManager: ObservableObject {
//    static let shared = HealthKitManager()
//    
//    private let healthStore = HKHealthStore()
//    private var isAuthorized = false
//    
//    private init() {}
//    
//    // MARK: - Authorization
//    
//    /// Request authorization to read sleep data
//    func requestAuthorization() async -> Bool {
//        guard HKHealthStore.isHealthDataAvailable() else {
//            print("HealthKit is not available on this device")
//            return false
//        }
//        
//        let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
//        
//        let readTypes: Set<HKObjectType> = [sleepType]
//        
//        do {
//            try await healthStore.requestAuthorization(toShare: [], read: readTypes)
//            isAuthorized = true
//            return true
//        } catch {
//            print("Failed to request HealthKit authorization: \(error)")
//            return false
//        }
//    }
//    
//    /// Check if HealthKit is authorized
//    func checkAuthorizationStatus() -> Bool {
//        guard HKHealthStore.isHealthDataAvailable() else { return false }
//        
//        let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
//        let status = healthStore.authorizationStatus(for: sleepType)
//        
//        return status == .sharingAuthorized
//    }
//    
//    // MARK: - Sleep Data
//    
//    /// Fetch sleep data for a specific date
//    /// Returns bedtime, wake time, and duration
//    func fetchSleepData(for date: Date) async -> (bedtime: Date?, wakeTime: Date?, duration: TimeInterval)? {
//        guard HKHealthStore.isHealthDataAvailable() else {
//            print("HealthKit is not available")
//            return nil
//        }
//        
//        // Check authorization
//        if !checkAuthorizationStatus() {
//            let authorized = await requestAuthorization()
//            if !authorized {
//                return nil
//            }
//        }
//        
//        let calendar = Calendar.current
//        let startOfDay = calendar.startOfDay(for: date)
//        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
//        
//        // Also check previous day's evening (for bedtime)
//        let previousDayStart = calendar.date(byAdding: .day, value: -1, to: startOfDay)!
//        
//        let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
//        let predicate = HKQuery.predicateForSamples(
//            withStart: previousDayStart,
//            end: endOfDay,
//            options: .strictStartDate
//        )
//        
//        return await withCheckedContinuation { continuation in
//            let query = HKSampleQuery(
//                sampleType: sleepType,
//                predicate: predicate,
//                limit: HKObjectQueryNoLimit,
//                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
//            ) { _, samples, error in
//                if let error = error {
//                    print("Error fetching sleep data: \(error)")
//                    continuation.resume(returning: nil)
//                    return
//                }
//                
//                guard let samples = samples as? [HKCategorySample] else {
//                    continuation.resume(returning: nil)
//                    return
//                }
//                
//                // Filter for sleep samples that overlap with the target date
//                let sleepSamples = samples.filter { sample in
//                    let sampleStart = sample.startDate
//                    let sampleEnd = sample.endDate
//                    
//                    // Check if sleep period overlaps with the target date
//                    return (sampleStart < endOfDay && sampleEnd > startOfDay)
//                }
//                
//                if sleepSamples.isEmpty {
//                    continuation.resume(returning: nil)
//                    return
//                }
//                
//                // Find the earliest bedtime and latest wake time
//                var earliestBedtime: Date?
//                var latestWakeTime: Date?
//                var totalDuration: TimeInterval = 0
//                
//                for sample in sleepSamples {
//                    // Only consider actual sleep (not in bed time)
//                    if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue ||
//                       sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue {
//                        
//                        let sampleStart = sample.startDate
//                        let sampleEnd = sample.endDate
//                        
//                        // Bedtime is the start of the first sleep sample
//                        if earliestBedtime == nil || sampleStart < earliestBedtime! {
//                            earliestBedtime = sampleStart
//                        }
//                        
//                        // Wake time is the end of the last sleep sample
//                        if latestWakeTime == nil || sampleEnd > latestWakeTime! {
//                            latestWakeTime = sampleEnd
//                        }
//                        
//                        // Add to total duration
//                        totalDuration += sampleEnd.timeIntervalSince(sampleStart)
//                    }
//                }
//                
//                // If we found sleep data, return it
//                if let bedtime = earliestBedtime, let wakeTime = latestWakeTime {
//                    continuation.resume(returning: (bedtime: bedtime, wakeTime: wakeTime, duration: totalDuration))
//                } else {
//                    continuation.resume(returning: nil)
//                }
//            }
//            
//            healthStore.execute(query)
//        }
//    }
//    
//    /// Fetch sleep data for a date range
//    func fetchSleepData(from startDate: Date, to endDate: Date) async -> [(date: Date, bedtime: Date?, wakeTime: Date?, duration: TimeInterval)] {
//        var results: [(date: Date, bedtime: Date?, wakeTime: Date?, duration: TimeInterval)] = []
//        
//        let calendar = Calendar.current
//        var currentDate = startDate
//        
//        while currentDate <= endDate {
//            if let sleepData = await fetchSleepData(for: currentDate) {
//                results.append((
//                    date: currentDate,
//                    bedtime: sleepData.bedtime,
//                    wakeTime: sleepData.wakeTime,
//                    duration: sleepData.duration
//                ))
//            }
//            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? endDate
//        }
//        
//        return results
//    }
//    
//    /// Get the most recent sleep data (last night)
//    func fetchLastNightSleep() async -> (bedtime: Date?, wakeTime: Date?, duration: TimeInterval)? {
//        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
//        return await fetchSleepData(for: yesterday)
//    }
//}
