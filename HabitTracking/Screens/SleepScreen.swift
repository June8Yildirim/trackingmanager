//
//  SleepScreen.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftData
import SwiftUI

struct SleepScreen: View {
    @Query(sort: \SleepRecord.date, order: .reverse) private var sleepRecords: [SleepRecord]
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @State private var isAddSleepVisible: Bool = false
    @State private var selectedDate: Date = Date()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Today's sleep summary
                        if let todayRecord = todaySleepRecord {
                            SleepSummaryCard(record: todayRecord)
                                .padding(.horizontal)
                        } else {
                            EmptySleepCard(selectedDate: selectedDate)
                                .padding(.horizontal)
                        }
                        
                        // Sleep statistics
                        SleepStatsView(records: sleepRecords)
                            .padding(.horizontal)
                        
                        // Recent sleep records
                        if !sleepRecords.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Sleep")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(recentSleepRecords.prefix(7)) { record in
                                    SleepRecordRow(record: record)
                                        .padding(.horizontal)
                                }
                            }
                            .padding(.top)
                        }
                    }
                    .padding(.vertical)
                }
                .navigationTitle("Sleep Tracking")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            selectedDate = Date()
                            isAddSleepVisible.toggle()
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                    }
                }
            }
            .sheet(isPresented: $isAddSleepVisible) {
                SleepInputSheet(selectedDate: selectedDate)
            }
        }
    }
    
    private var todaySleepRecord: SleepRecord? {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return sleepRecords.first { record in
            let recordDay = calendar.startOfDay(for: record.date)
            return recordDay >= dayStart && recordDay < dayEnd
        }
    }
    
    private var recentSleepRecords: [SleepRecord] {
        sleepRecords.sorted { $0.date > $1.date }
    }
}

#Preview {
    SleepScreen()
        .modelContainer(ModelContainer.previewContainer())
}
