//
//  GithubStyleReportView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-09-14.
//

 
import SwiftUI
import SwiftData

struct GitHubStyleCompletionView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var habits: [Habit]
    @Query private var completions: [HabitCompletion]
    
    @State private var selectedDate: Date?
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var showingYearPicker = false
    
    private let calendar = Calendar.current
    private let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                         "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header with year selection
                    headerView
                    
                    // Contribution graph
                    contributionGridView
                    
                    // Legend
                    legendView
                    
                    // Stats summary
                    statsView
                    
                    // Recent activity
                    recentActivityView
                }
                .padding()
            }
            .navigationTitle("Completion History")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemGroupedBackground))
            .sheet(isPresented: $showingYearPicker) {
                yearPickerSheet
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Text("\(selectedYear)")
                .font(.title2)
                .fontWeight(.bold)
            
            Button(action: { showingYearPicker = true }) {
                Image(systemName: "chevron.down")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(totalCompletionsThisYear) completions")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Contribution Grid
    private var contributionGridView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Completion History")
                .font(.headline)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 53), spacing: 2) {
                // Month labels
                ForEach(0..<12, id: \.self) { month in
                    Text(months[month])
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                        .frame(height: 15)
                }
                
                // Contribution cells
                ForEach(contributionData, id: \.date) { data in
                    contributionCell(for: data)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private func contributionCell(for data: ContributionData) -> some View {
        Rectangle()
            .fill(colorForCompletionCount(data.completionCount))
            .frame(width: 12, height: 12)
            .cornerRadius(2)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(selectedDate == data.date ? Color.blue : Color.clear, lineWidth: 2)
            )
            .onTapGesture {
                selectedDate = data.date
            }
            .tooltip(data.tooltipText)
    }
    
    // MARK: - Legend
    private var legendView: some View {
        HStack {
            Text("Less")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ForEach(0..<5) { level in
                Rectangle()
                    .fill(colorForCompletionLevel(level))
                    .frame(width: 12, height: 12)
                    .cornerRadius(2)
            }
            
            Text("More")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Stats View
    private var statsView: some View {
        HStack(spacing: 20) {
            StatSquareCard(title: "Current Streak", value: "\(currentStreak)", systemImage: "flame.fill", color: .orange)
            StatSquareCard(title: "Longest Streak", value: "\(longestStreak)", systemImage: "trophy.fill", color: .yellow)
            StatSquareCard(title: "Completion %", value: "\(completionPercentage)%", systemImage: "chart.pie.fill", color: .green)
        }
    }
    
    // MARK: - Recent Activity
    private var recentActivityView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
            
            ForEach(recentCompletions.prefix(5), id: \.date) { completion in
                recentActivityRow(completion: completion)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private func recentActivityRow(completion: HabitCompletion) -> some View {
        HStack {
            Circle()
                .fill(completion.habit?.swiftUIColor ?? .blue)
                .frame(width: 8, height: 8)
            
            Text(completion.habit?.name ?? "Unknown Habit")
                .font(.subheadline)
            
            Spacer()
            
            Text(completion.date, style: .relative)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Year Picker
    private var yearPickerSheet: some View {
        NavigationView {
            List(2020...currentYear, id: \.self) { year in
                Button(action: {
                    selectedYear = year
                    showingYearPicker = false
                }) {
                    HStack {
                        Text("\(year)")
                        Spacer()
                        if year == selectedYear {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Select Year")
            .navigationBarItems(trailing: Button("Done") {
                showingYearPicker = false
            })
        }
    }
    
    // MARK: - Helper Functions
    private func colorForCompletionCount(_ count: Int) -> Color {
        switch count {
        case 0: return Color(.systemFill)
        case 1: return Color.green.opacity(0.4)
        case 2: return Color.green.opacity(0.6)
        case 3: return Color.green.opacity(0.8)
        default: return Color.green
        }
    }
    
    private func colorForCompletionLevel(_ level: Int) -> Color {
        switch level {
        case 0: return Color(.systemFill)
        case 1: return Color.green.opacity(0.4)
        case 2: return Color.green.opacity(0.6)
        case 3: return Color.green.opacity(0.8)
        case 4: return Color.green
        default: return Color(.systemFill)
        }
    }
    
    // MARK: - Computed Properties
    private var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }
    
    private var totalCompletionsThisYear: Int {
        completions.filter { completion in
            calendar.component(.year, from: completion.date) == selectedYear
        }.count
    }
    
    private var contributionData: [ContributionData] {
        var data: [ContributionData] = []
        let startDate = calendar.date(from: DateComponents(year: selectedYear, month: 1, day: 1))!
        let endDate = calendar.date(from: DateComponents(year: selectedYear, month: 12, day: 31))!
        
        var currentDate = startDate
        while currentDate <= endDate {
            let completionCount = completions.filter { completion in
                calendar.isDate(completion.date, inSameDayAs: currentDate)
            }.count
            
            data.append(ContributionData(
                date: currentDate,
                completionCount: completionCount,
                tooltipText: tooltipText(for: currentDate, count: completionCount)
            ))
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return data
    }
    
    private func tooltipText(for date: Date, count: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        
        if count == 0 {
            return "No completions on \(formatter.string(from: date))"
        } else {
            return "\(count) completion\(count == 1 ? "" : "s") on \(formatter.string(from: date))"
        }
    }
    
    private var currentStreak: Int {
        // Calculate current streak logic
        var streak = 0
        var currentDate = Date()
        
        while completions.contains(where: { calendar.isDate($0.date, inSameDayAs: currentDate) }) {
            streak += 1
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
        }
        
        return streak
    }
    
    private var longestStreak: Int {
        // Calculate longest streak logic
        // This is a simplified version - you might want a more robust implementation
        return currentStreak // Placeholder
    }
    
    private var completionPercentage: Int {
        let totalDays = Double(calendar.range(of: .day, in: .year, for: Date())?.count ?? 365)
        let completedDays = Double(Set(completions.map { calendar.startOfDay(for: $0.date) }).count)
        return Int((completedDays / totalDays) * 100)
    }
    
    private var recentCompletions: [HabitCompletion] {
        completions.sorted { $0.date > $1.date }
    }
}

// MARK: - Supporting Types
struct ContributionData {
    let date: Date
    let completionCount: Int
    let tooltipText: String
}

struct StatSquareCard: View {
    let title: String
    let value: String
    let systemImage: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Tooltip Modifier
extension View {
    func tooltip(_ text: String) -> some View {
        self.modifier(TooltipModifier(text: text))
    }
}

struct TooltipModifier: ViewModifier {
    let text: String
    @State private var showTooltip = false
    
    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                showTooltip = hovering
            }
            .overlay(alignment: .top) {
                if showTooltip {
                    Text(text)
                        .font(.caption)
                        .padding(8)
                        .background(Color(.systemBackground))
                        .cornerRadius(6)
                        .shadow(radius: 2)
                        .offset(y: -40)
                        .zIndex(1)
                }
            }
    }
}

// MARK: - Preview
#Preview {
    GitHubStyleCompletionView()
        .modelContainer(ModelContainer.habitTrackerContainer)
}
