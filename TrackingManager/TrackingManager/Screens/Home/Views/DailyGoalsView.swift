//
//  DailyGoalsView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-26.
//

import SwiftData
import SwiftUI

struct DailyGoalsView: View {
    @Query(
        filter: #Predicate<Habit> { $0.statusString == "notactive" },
        sort: \.createdAt
    ) private var allHabits: [Habit]

    @Environment(\.modelContext) private var context
    var allPeriods = TimeOfDays.allCases
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTime: TimeOfDays = .all
    @State private var selectedPeriod: RepeatingFrequency = .daily
    @State private var isVisibleAddView: Bool = false
    @Query private var activeHabits: [HabitSession]

    var body: some View {
        VStack {
            HStack {
                Text("My Goals").viewHeader(for: colorScheme)
                Spacer()
            }.padding(.horizontal, 20)

            PrimaryCardStyle {
                Picker("time", selection: $selectedTime) {
                    ForEach(allPeriods) { tab in
                        Text(tab.name)
                            .tag(tab)
                    }
                }
                .pickerStyle(.segmented)
            }

            List {
                SectionStyle {
                    // Active Goals Section
                    Section(
                        "All Habits (\(allHabits.count))"
                    ) {
                        ForEach(allHabits) { goal in
                            HabitRow(habit: goal)
                                .swipeActions(
                                    edge: .leading,
                                    allowsFullSwipe: true
                                ) {
                                    Button(action: {
                                        goal.markAsActive()
                                    }) {
                                        Label(
                                            "Activate",
                                            systemImage: "checkmark.square"
                                        )
                                    }
                                }
                                .swipeActions(
                                    edge: .trailing,
                                    allowsFullSwipe: true
                                ) {
                                    Button(action: {
                                        // Mark goal as skipped
                                    }) {
                                        Label(
                                            "Skip",
                                            systemImage: "arrow.right"
                                        )
                                    }
                                }
                        }
                    }
                }
                SectionStyle {
                    // Active Goals Section
                    Section(
                        "All Habits (\(activeHabits.count))"
                    ) {
                        //                        ForEach(activeHabits) { goal in
                        //                            HabitRow(habit: goal.habit)
                        //                                .swipeActions(
                        //                                    edge: .leading,
                        //                                    allowsFullSwipe: true
                        //                                ) {
                        //                                    Button(action: {
                        //                                        goal.markAsActive()
                        //                                    }) {
                        //                                        Label(
                        //                                            "Activate",
                        //                                            systemImage: "checkmark.square"
                        //                                        )
                        //                                    }
                        //                                }
                        //                                .swipeActions(
                        //                                    edge: .trailing,
                        //                                    allowsFullSwipe: true
                        //                                ) {
                        //                                    Button(action: {
                        //                                        // Mark goal as skipped
                        //                                    }) {
                        //                                        Label(
                        //                                            "Skip",
                        //                                            systemImage: "arrow.right"
                        //                                        )
                        //                                    }
                        //                                }
                        //                        }
                    }
                }
            }
           
            .listStyle(.plain)
            .background(Color.clear)
        }
    }

}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)

    DailyGoalsView()
        .environment(Toaster())
        .environment(Theme())
        .environment(MoodTracker())
        .modelContainer(container)
}
