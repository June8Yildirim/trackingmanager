//
//  MoodReportView.swift
//  HabitTracking
//
//  Mood tab of the report: written summary, trend, habit links and note analysis,
//  each in its own card.
//

import SwiftUI
import SwiftData

struct MoodReportView: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    let habits: [Habit]
    let period: ReportScreen.TimePeriod
    let colorScheme: ColorScheme
    /// The dates to report on; nil = the current week / month / year.
    var interval: DateInterval? = nil
    /// Shown under the new Mood report, which already has its own empty state and
    /// habit comparison: skip those here.
    var embedded = false

    var body: some View {
        let insights = MoodInsights(moods: moods,
                                    habits: habits,
                                    period: interval ?? ReportViewUtils.getPeriodDates(for: period))

        VStack(spacing: 16) {
            if !insights.hasData && embedded {
                EmptyView()
            } else if !insights.hasData {
                RepositoryChartCard(title: "No moods yet", icon: "heart.text.square", tint: Ink.slate.color, colorScheme: colorScheme) {
                    Text("Log your mood, and add a few words about your day, to see your \(periodName) report here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                // 0. Apple Intelligence summary (iOS 26+, only when available)
                MoodAISummarySection(insights: insights, periodName: periodName, colorScheme: colorScheme)

                // 1. Summary
                RepositoryChartCard(title: "Summary", icon: "text.alignleft", tint: MoodInk.color(forScore: insights.averageMood ?? 3), colorScheme: colorScheme) {
                    VStack(alignment: .leading, spacing: 16) {
                        reportSection(insights)
                        breakdownSection(insights)
                    }
                }

                // 2. Trend
                RepositoryChartCard(title: "Mood trend", icon: "chart.xyaxis.line", tint: Ink.tangerine.color, colorScheme: colorScheme) {
                    MoodTrendChart(period: period)
                        .frame(height: 200)
                }

                // 3. Tags
                if !insights.tagStats.isEmpty {
                    RepositoryChartCard(title: "What shapes your mood", icon: "tag", tint: Ink.teal.color, colorScheme: colorScheme) {
                        tagSection(insights.tagStats)
                    }
                }

                // 4. Habits & mood
                if !insights.habitImpacts.isEmpty && !embedded {
                    RepositoryChartCard(title: "Habits and mood", icon: "link", tint: Ink.violet.color, colorScheme: colorScheme) {
                        habitImpactSection(insights.habitImpacts)
                    }
                }

                // 5. Notes
                RepositoryChartCard(title: "Your notes", icon: "text.quote", tint: Ink.clay.color, colorScheme: colorScheme) {
                    VStack(alignment: .leading, spacing: 20) {
                        if !insights.lowDayTopics.isEmpty || !insights.goodDayTopics.isEmpty {
                            topicsSection(low: insights.lowDayTopics, good: insights.goodDayTopics)
                        }

                        if !insights.mismatches.isEmpty {
                            mismatchSection(insights.mismatches)
                        }

                        if insights.notesCount < 3 {
                            Label("Add a short note when you log your mood. The more you write, the more this report can show.",
                                  systemImage: "square.and.pencil")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Label("Analysed on your device. Your notes never leave your phone.", systemImage: "lock.fill")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    // MARK: - Sections

    // MARK: Written report

    private struct ReportLine: Identifiable {
        let icon: String
        let text: String
        var id: String { text }
    }

    private var periodName: String {
        switch period {
        case .week: return "week"
        case .month: return "month"
        case .year: return "year"
        }
    }

    private func reportLines(_ i: MoodInsights) -> [ReportLine] {
        var lines: [ReportLine] = []
        let logged = i.entries.count
        let goodShare = Double(i.goodDays) / Double(logged)
        let lowShare = Double(i.lowDays) / Double(logged)

        // Overall verdict
        let verdict: ReportLine
        if goodShare >= 0.6 {
            verdict = ReportLine(icon: "sun.max.fill",
                                 text: "A mostly good \(periodName): \(i.goodDays) of \(logged) logged days felt good.")
        } else if lowShare >= 0.5 {
            verdict = ReportLine(icon: "cloud.rain.fill",
                                 text: "A tough \(periodName): \(i.lowDays) of \(logged) logged days felt low. Be kind to yourself.")
        } else {
            verdict = ReportLine(icon: "cloud.sun.fill",
                                 text: "A mixed \(periodName): \(i.goodDays) good, \(i.okayDays) okay and \(i.lowDays) low \(i.lowDays == 1 ? "day" : "days").")
        }
        lines.append(verdict)

        // Most frequent moods
        if let top = i.moodCounts.first {
            var text = "You felt \(top.mood.name.lowercased()) \(top.mood.emoji) most often (\(daysText(top.count)))"
            if i.moodCounts.count > 1 {
                let next = i.moodCounts[1]
                text += ", followed by \(next.mood.name.lowercased()) \(next.mood.emoji) (\(daysText(next.count)))"
            }
            lines.append(ReportLine(icon: "face.smiling", text: text + "."))
        }

        // Trend
        switch i.trend {
        case .improving:
            lines.append(ReportLine(icon: "arrow.up.right",
                                    text: "Your mood got better as the \(periodName) went on."))
        case .declining:
            lines.append(ReportLine(icon: "arrow.down.right",
                                    text: "Your mood dipped as the \(periodName) went on."))
        case .steady:
            lines.append(ReportLine(icon: "arrow.right",
                                    text: "Your mood stayed fairly steady through the \(periodName)."))
        case nil:
            break
        }

        // Best and toughest days
        if let best = i.bestDay, best.moodType.score >= 4 {
            lines.append(ReportLine(icon: "star.fill",
                                    text: "Best day: \(dayText(best.moodDate)), \(best.displayEmoji) \(best.displayName.lowercased())\(noteSnippet(best))."))
        }
        if let tough = i.toughestDay {
            lines.append(ReportLine(icon: "cloud.drizzle.fill",
                                    text: "Toughest day: \(dayText(tough.moodDate)), \(tough.displayEmoji) \(tough.displayName.lowercased())\(noteSnippet(tough))."))
        }

        // What the notes say
        if let tone = i.averageNoteScore, i.notesCount >= 2 {
            let toneText = tone >= 3.6 ? "mostly upbeat" : tone <= 2.4 ? "mostly heavy" : "a mix of ups and downs"
            var text = "Your notes were \(toneText)"
            if !i.lowDayTopics.isEmpty {
                text += ". Low days often mention \(listText(i.lowDayTopics.prefix(2).map(\.word)))"
            } else if !i.goodDayTopics.isEmpty {
                text += ". Good days often mention \(listText(i.goodDayTopics.prefix(2).map(\.word)))"
            }
            lines.append(ReportLine(icon: "text.quote", text: text + "."))
        }

        // Tags that lift or lower the mood
        let lifting = i.tagStats.filter { $0.difference >= 0.5 }.prefix(2).map { $0.tag.name.lowercased() }
        let lowering = i.tagStats.filter { $0.difference <= -0.5 }.prefix(2).map { $0.tag.name.lowercased() }
        if !lifting.isEmpty || !lowering.isEmpty {
            var parts: [String] = []
            if !lifting.isEmpty { parts.append("days about \(lifting.joined(separator: " and ")) tend to be better") }
            if !lowering.isEmpty { parts.append("days about \(lowering.joined(separator: " and ")) tend to be harder") }
            let text = parts.joined(separator: ", while ")
            lines.append(ReportLine(icon: "tag.fill", text: text.prefix(1).uppercased() + text.dropFirst() + "."))
        }

        // Strongest habit link
        if let boost = i.habitImpacts.first(where: { $0.difference > 0 }) {
            lines.append(ReportLine(icon: "leaf.fill",
                                    text: "You tend to feel better on days you do \(boost.habit.name)."))
        }

        // Logging consistency
        if logged < i.possibleDays {
            lines.append(ReportLine(icon: "calendar",
                                    text: "You logged your mood on \(logged) of \(i.possibleDays) days. More check-ins make this report more accurate."))
        }
        return lines
    }

    private func reportSection(_ insights: MoodInsights) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(reportLines(insights)) { line in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: line.icon)
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                    Text(line.text)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Breakdown bar

    private func breakdownSection(_ i: MoodInsights) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let total = CGFloat(max(1, i.entries.count))
                HStack(spacing: 2) {
                    if i.goodDays > 0 { Rectangle().fill(MoodInk.color(forScore: 4)).frame(width: geo.size.width * CGFloat(i.goodDays) / total) }
                    if i.okayDays > 0 { Rectangle().fill(MoodInk.color(forScore: 3)).frame(width: geo.size.width * CGFloat(i.okayDays) / total) }
                    if i.lowDays > 0 { Rectangle().fill(MoodInk.color(forScore: 2)).frame(width: geo.size.width * CGFloat(i.lowDays) / total) }
                }
                .clipShape(Capsule())
            }
            .frame(height: 10)

            HStack(spacing: 14) {
                legend("Good", count: i.goodDays, color: MoodInk.color(forScore: 4))
                legend("Okay", count: i.okayDays, color: MoodInk.color(forScore: 3))
                legend("Low", count: i.lowDays, color: MoodInk.color(forScore: 2))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(i.goodDays) good days, \(i.okayDays) okay days, \(i.lowDays) low days")
    }

    private func legend(_ title: String, count: Int, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(title) \(count)")
        }
    }

    // MARK: Text helpers

    private func daysText(_ n: Int) -> String { n == 1 ? "1 day" : "\(n) days" }

    private func dayText(_ date: Date) -> String {
        period == .week
            ? date.formatted(.dateTime.weekday(.wide))
            : date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    private func noteSnippet(_ mood: Mood) -> String {
        let note = (mood.note ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty else { return "" }
        let short = note.count > 60 ? String(note.prefix(57)) + "…" : note
        return " (“\(short)”)"
    }

    private func listText(_ words: [String]) -> String {
        words.count == 2 ? "“\(words[0])” and “\(words[1])”" : words.map { "“\($0)”" }.joined()
    }

    private func habitImpactSection(_ impacts: [MoodInsights.HabitMoodImpact]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(impacts.prefix(3)) { impact in
                HStack(spacing: 10) {
                    Image(systemName: impact.habit.icon)
                        .foregroundStyle(impact.habit.swiftUIColor)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(impact.habit.name).font(.subheadline).fontWeight(.medium)
                        Text(impactText(impact))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: impact.difference > 0 ? "arrow.up.heart.fill" : "arrow.down.heart.fill")
                        .foregroundStyle(impact.difference > 0 ? .green : .orange)
                }
            }
        }
    }

    private func tagSection(_ stats: [MoodInsights.TagStat]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(stats.prefix(5)) { stat in
                HStack(spacing: 10) {
                    Image(systemName: stat.tag.icon)
                        .foregroundStyle(.secondary)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stat.tag.name).font(.subheadline).fontWeight(.medium)
                        Text("\(daysText(stat.count)), mostly \(MoodType.label(forScore: stat.average).lowercased())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if abs(stat.difference) >= 0.3 {
                        Image(systemName: stat.difference > 0 ? "arrow.up.heart.fill" : "arrow.down.heart.fill")
                            .foregroundStyle(stat.difference > 0 ? .green : .orange)
                            .accessibilityLabel(stat.difference > 0 ? "Better than usual" : "Harder than usual")
                    }
                }
            }
            Text("Compared with your average for this period")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }

    private func impactText(_ impact: MoodInsights.HabitMoodImpact) -> String {
        let strength = abs(impact.difference) >= 1 ? "noticeably" : "slightly"
        let done = MoodType.label(forScore: impact.averageWhenDone).lowercased()
        let skipped = MoodType.label(forScore: impact.averageWhenSkipped).lowercased()
        return impact.difference > 0
            ? "Mood is \(strength) better on days you do it (\(done) vs \(skipped))"
            : "Mood is \(strength) lower on days you do it (\(done) vs \(skipped))"
    }

    private func topicsSection(low: [MoodInsights.TopicStat], good: [MoodInsights.TopicStat]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("What you write about")
            if !good.isEmpty {
                topicRow(label: "On good days", topics: good)
            }
            if !low.isEmpty {
                topicRow(label: "On low days", topics: low)
            }
        }
    }

    private func topicRow(label: String, topics: [MoodInsights.TopicStat]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(topics) { topic in
                        HStack(spacing: 4) {
                            Text(topic.word)
                                .foregroundStyle(.primary)
                            Text("\(topic.count)")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
        }
    }

    private func mismatchSection(_ mismatches: [MoodInsights.Mismatch]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Mixed feelings")
            Text("Days where what you wrote doesn't match the mood you picked")
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(mismatches.prefix(3)) { item in
                HStack(alignment: .top, spacing: 10) {
                    Text(item.mood.displayEmoji).font(.title3)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.mood.moodDate, format: .dateTime.weekday(.wide).month().day())
                            .font(.caption.weight(.semibold))
                        Text("“\(item.mood.note ?? "")”")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        Text(item.noteLowerThanMood ? "Your note sounds lower than your mood" : "Your note sounds brighter than your mood")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(.subheadline.weight(.semibold))
    }
}
