//
//  AllHabitScreen.swift
//  HabitTracking
//
//  The Habits tab: your whole collection, not today's check-offs (that's Home).
//  Summary strip, Active / Paused / Archived, search, group and sort, a card per habit,
//  long-press and swipe actions, drag to reorder, and a detail screen per habit.
//

import SwiftUI
import SwiftData

struct AllHabitScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @Query(sort: \Habit.createdAt) private var habits: [Habit]

    @AppStorage("habits.sort") private var sort = HabitListSort.custom
    @AppStorage("habits.grouping") private var grouping = HabitListGrouping.category
    @State private var filter = HabitListFilter.active
    @State private var searchText = ""
    @State private var selectedTag: String?
    @State private var editMode = EditMode.inactive
    @State private var path = NavigationPath()

    @State private var showingAddHabit = false
    @State private var editingHabit: Habit?
    @State private var deletingHabit: Habit?
    @Environment(\.dismiss) private var dismiss

    /// Shown as a sheet from the day bands: needs a way to close.
    private let showsDoneButton: Bool

    init(showsDoneButton: Bool = false) {
        self.showsDoneButton = showsDoneButton
    }

    var body: some View {
        let snapshots = Dictionary(uniqueKeysWithValues: habits.map { ($0.id, HabitSnapshot($0)) })
        Group {
            if horizontalSizeClass == .regular {
                iPadLayout(snapshots)
            } else {
                iPhoneLayout(snapshots)
            }
        }
        .sheet(isPresented: $showingAddHabit) { AddHabitView() }
        .sheet(item: $editingHabit) { AddHabitView(habit: $0) }
        .confirmationDialog(deletingHabit.map { "Delete \($0.name)?" } ?? "",
                            isPresented: .init(get: { deletingHabit != nil }, set: { if !$0 { deletingHabit = nil } }),
                            titleVisibility: .visible,
                            presenting: deletingHabit) { habit in
            Button("Delete Habit and History", role: .destructive) {
                HabitManagement.delete(habit, context: modelContext)
            }
            if habit.status != .archived {
                Button("Archive Instead") {
                    HabitManagement.setStatus(.archived, for: habit, context: modelContext)
                }
            }
        } message: { habit in
            Text("All \(habit.totalDone) check-ins will be deleted. Archiving hides the habit but keeps its history.")
        }
    }

    // MARK: Data

    private func visibleHabits(_ snapshots: [UUID: HabitSnapshot]) -> [Habit] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        let matching = habits.filter { habit in
            filter.includes(habit) && habit.hasTag(selectedTag) && (query.isEmpty
                || habit.name.localizedCaseInsensitiveContains(query)
                || habit.category.displayName.localizedCaseInsensitiveContains(query)
                || habit.tagList.contains { $0.localizedCaseInsensitiveContains(query) })
        }
        return HabitOrdering.sorted(matching, by: sort, snapshots: snapshots)
    }

    private func sections(_ list: [Habit]) -> [HabitGroup] {
        switch grouping {
        case .none:
            return [HabitGroup(id: "all", title: nil, icon: "", habits: list)]
        case .category:
            return HabitCategory.allCases.compactMap { category in
                let items = list.filter { $0.category == category }
                return items.isEmpty ? nil : HabitGroup(id: "c." + category.rawValue, title: category.displayName,
                                                        icon: category.icon, habits: items)
            }
        case .tag:
            // A habit with several tags shows under each of them
            var groups = Habit.cleanTags(list.flatMap(\.tagList)).map { tag in
                HabitGroup(id: "t." + tag.lowercased(), title: "#" + tag, icon: "tag",
                           habits: list.filter { $0.hasTag(tag) })
            }
            let untagged = list.filter { $0.tagList.isEmpty }
            if !untagged.isEmpty {
                groups.append(HabitGroup(id: "t.none", title: "No tag", icon: "tag.slash", habits: untagged))
            }
            return groups
        }
    }

    /// Every tag in use, for the filter chips.
    private var allTags: [String] { Habit.cleanTags(habits.flatMap(\.tagList)) }

    private func count(_ filter: HabitListFilter) -> Int {
        habits.filter(filter.includes).count
    }

    private var canReorder: Bool { sort == .custom && searchText.isEmpty && grouping != .tag && selectedTag == nil }

    /// Applies a drag within one section, then numbers every visible habit in screen order.
    private func move(in section: [Habit], all sections: [[Habit]], from source: IndexSet, to destination: Int) {
        var moved = section
        moved.move(fromOffsets: source, toOffset: destination)
        let ordered = sections.flatMap { $0.map(\.id) == section.map(\.id) ? moved : $0 }
        // Hidden habits (other filters) keep their place after the visible ones
        let rest = HabitOrdering.sorted(habits.filter { h in !ordered.contains { $0.id == h.id } },
                                        by: .custom, snapshots: [:])
        HabitOrdering.renumber(ordered + rest)
        try? modelContext.save()
    }

    // MARK: iPhone

    private func iPhoneLayout(_ snapshots: [UUID: HabitSnapshot]) -> some View {
        let list = visibleHabits(snapshots)
        let grouped = sections(list)
        return NavigationStack(path: $path) {
            List {
                Section {
                    VStack(spacing: 14) {
                        summaryStrip(snapshots)
                        filterPicker
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }

                if list.isEmpty {
                    emptyState
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(grouped) { group in
                        Section {
                            ForEach(group.habits) { habit in
                                card(habit, snapshot: snapshots[habit.id])
                                    .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) { trailingSwipe(habit) }
                                    .swipeActions(edge: .leading, allowsFullSwipe: true) { leadingSwipe(habit) }
                            }
                            .onMove(perform: canReorder ? { source, destination in
                                move(in: group.habits, all: grouped.map(\.habits), from: source, to: destination)
                            } : nil)
                        } header: {
                            if let title = group.title {
                                sectionHeader(title, icon: group.icon, count: group.habits.count)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.backgroundPrimary(for: colorScheme))
            .environment(\.editMode, $editMode)
            .animation(.snappy, value: filter)
            .navigationTitle(showsDoneButton ? "All Habits" : "Habits")
            .searchable(text: $searchText, prompt: "Search habits")
            .toolbar { toolbar }
            .navigationDestination(for: UUID.self) { id in
                if let habit = habits.first(where: { $0.id == id }) {
                    HabitDetailScreen(habit: habit)
                }
            }
        }
    }

    // MARK: iPad

    private func iPadLayout(_ snapshots: [UUID: HabitSnapshot]) -> some View {
        let list = visibleHabits(snapshots)
        return NavigationSplitView {
            List {
                Section {
                    summaryStrip(snapshots, vertical: true)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                }
                Section("Show") {
                    ForEach(HabitListFilter.allCases) { item in
                        Button {
                            filter = item
                            path = NavigationPath()
                        } label: {
                            HStack {
                                Label(item.title, systemImage: icon(for: item))
                                Spacer()
                                Text("\(count(item))").foregroundStyle(.secondary)
                            }
                        }
                        .listRowBackground(filter == item ? Color.accent.opacity(0.15) : nil)
                        .tint(.primary)
                    }
                }
                Section("Group & sort") {
                    Picker("Group by", selection: $grouping) {
                        ForEach(HabitListGrouping.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("Sort by", selection: $sort) {
                        ForEach(HabitListSort.allCases) { Text($0.title).tag($0) }
                    }
                }
            }
            .navigationTitle("Habits")
        } detail: {
            NavigationStack(path: $path) {
                ScrollView {
                    if list.isEmpty {
                        emptyState.padding(.top, 60)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 20, pinnedViews: []) {
                            if !allTags.isEmpty {
                                TagFilterBar(tags: allTags, selection: $selectedTag, ink: .accent)
                            }
                            ForEach(sections(list)) { group in
                                if let title = group.title {
                                    sectionHeader(title, icon: group.icon, count: group.habits.count)
                                }
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 16)], spacing: 16) {
                                    ForEach(group.habits) { habit in
                                        card(habit, snapshot: snapshots[habit.id])
                                    }
                                }
                            }
                        }
                        .padding(20)
                    }
                }
                .background(Color.backgroundPrimary(for: colorScheme))
                .navigationTitle(filter.title)
                .searchable(text: $searchText, prompt: "Search habits")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) { addButton }
                }
                .navigationDestination(for: UUID.self) { id in
                    if let habit = habits.first(where: { $0.id == id }) {
                        HabitDetailScreen(habit: habit)
                    }
                }
            }
        }
    }

    // MARK: Pieces

    private func card(_ habit: Habit, snapshot: HabitSnapshot?) -> some View {
        Button {
            path.append(habit.id)
        } label: {
            HabitCollectionCard(habit: habit, snapshot: snapshot ?? HabitSnapshot(habit))
        }
        .buttonStyle(CardPressStyle())
        .contextMenu { menuItems(habit) }
        .accessibilityHint("Opens the habit's history")
    }

    @ViewBuilder
    private func menuItems(_ habit: Habit) -> some View {
        Button { editingHabit = habit } label: { Label("Edit", systemImage: "pencil") }
        Button {
            HabitManagement.duplicate(habit, context: modelContext)
        } label: { Label("Duplicate", systemImage: "plus.square.on.square") }
        Divider()
        if habit.status == .paused {
            Button { setStatus(.active, habit) } label: { Label("Resume", systemImage: "play.circle") }
        } else if habit.isActiveStatus {
            Button { setStatus(.paused, habit) } label: { Label("Pause", systemImage: "pause.circle") }
        }
        if habit.status == .archived || habit.status == .completed {
            Button { setStatus(.active, habit) } label: { Label("Restore", systemImage: "arrow.uturn.backward.circle") }
        } else {
            Button { setStatus(.archived, habit) } label: { Label("Archive", systemImage: "archivebox") }
        }
        Divider()
        Button(role: .destructive) { deletingHabit = habit } label: { Label("Delete…", systemImage: "trash") }
    }

    @ViewBuilder
    private func trailingSwipe(_ habit: Habit) -> some View {
        // No `role: .destructive`: that would animate the row away before the confirmation
        Button { deletingHabit = habit } label: { Label("Delete", systemImage: "trash") }
            .tint(.red)
        if habit.status == .archived || habit.status == .completed {
            Button { setStatus(.active, habit) } label: { Label("Restore", systemImage: "arrow.uturn.backward") }
                .tint(Ink.fern.color)
        } else {
            Button { setStatus(.archived, habit) } label: { Label("Archive", systemImage: "archivebox") }
                .tint(Ink.slate.color)
        }
        Button { editingHabit = habit } label: { Label("Edit", systemImage: "pencil") }
            .tint(Ink.teal.color)
    }

    @ViewBuilder
    private func leadingSwipe(_ habit: Habit) -> some View {
        if habit.status == .paused {
            Button { setStatus(.active, habit) } label: { Label("Resume", systemImage: "play.fill") }
                .tint(Ink.fern.color)
        } else if habit.isActiveStatus {
            Button { setStatus(.paused, habit) } label: { Label("Pause", systemImage: "pause.fill") }
                .tint(Ink.marigold.color)
        }
    }

    private func setStatus(_ status: HabitStatus, _ habit: Habit) {
        withAnimation(.snappy) {
            HabitManagement.setStatus(status, for: habit, context: modelContext)
        }
    }

    private func summaryStrip(_ snapshots: [UUID: HabitSnapshot], vertical: Bool = false) -> some View {
        let active = habits.filter(\.isActiveStatus)
        let best = active.max { $0.currentStreak < $1.currentStreak }
        let week = weekRate(active, snapshots)
        let tiles = Group {
            HabitStatTile(value: "\(active.count)", label: "Active habits", icon: "square.stack.fill", tint: Color.accent)
            HabitStatTile(value: "\(best?.currentStreak ?? 0)",
                          label: best.map { $0.currentStreak > 0 ? "Top streak · \($0.name)" : "Top streak" } ?? "Top streak",
                          icon: "flame.fill", tint: .orange)
            HabitStatTile(value: week.map { "\(Int(($0 * 100).rounded()))%" } ?? "–",
                          label: "Done this week", icon: "chart.bar.fill", tint: Ink.fern.color)
        }
        return Group {
            if vertical {
                VStack(spacing: 8) { tiles }
            } else {
                HStack(spacing: 8) { tiles }
            }
        }
    }

    /// Done ÷ scheduled for active habits, from the start of this week to today.
    private func weekRate(_ active: [Habit], _ snapshots: [UUID: HabitSnapshot]) -> Double? {
        let calendar = Calendar.app
        let today = calendar.startOfDay(for: Date())
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start else { return nil }
        var scheduled = 0, done = 0
        var day = weekStart
        while day <= today {
            for habit in active where habit.isOnSchedule(day) {
                scheduled += 1
                if snapshots[habit.id]?.doneDays.contains(day) == true { done += 1 }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return scheduled > 0 ? Double(done) / Double(scheduled) : nil
    }

    private var filterPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Show", selection: $filter.animation(.snappy)) {
                ForEach(HabitListFilter.allCases) { item in
                    Text("\(item.title) \(count(item))").tag(item)
                }
            }
            .pickerStyle(.segmented)
            if !allTags.isEmpty {
                TagFilterBar(tags: allTags, selection: $selectedTag.animation(.snappy), ink: .accent)
            }
        }
    }

    private func sectionHeader(_ title: String, icon: String, count: Int) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(title.uppercased())
            Text("\(count)").foregroundStyle(.tertiary)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(Color.textSecondary(for: colorScheme))
        .padding(.top, 6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func icon(for filter: HabitListFilter) -> String {
        switch filter {
        case .active: "checkmark.circle"
        case .paused: "pause.circle"
        case .archived: "archivebox"
        }
    }

    // MARK: Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if editMode.isEditing {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { withAnimation { editMode = .inactive } }
            }
        } else {
            ToolbarItem(placement: .topBarLeading) {
                Menu {
                    Picker("Group by", selection: $grouping) {
                        ForEach(HabitListGrouping.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.menu)
                    Picker("Sort by", selection: $sort) {
                        ForEach(HabitListSort.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.menu)
                    Divider()
                    Button {
                        sort = .custom
                        searchText = ""
                        withAnimation { editMode = .active }
                    } label: {
                        Label("Reorder Habits", systemImage: "arrow.up.arrow.down")
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
                .accessibilityLabel("Group, sort and reorder")
            }
            ToolbarItem(placement: .primaryAction) { addButton }
            if showsDoneButton {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var addButton: some View {
        Button { showingAddHabit = true } label: {
            Image(systemName: "plus.circle.fill").font(.title2)
        }
        .tint(Color.accent(for: colorScheme))
        .accessibilityLabel("Add habit")
    }

    // MARK: Empty states

    @ViewBuilder
    private var emptyState: some View {
        if !searchText.isEmpty {
            ContentUnavailableView.search(text: searchText)
        } else if habits.isEmpty {
            starterSuggestions
        } else {
            switch filter {
            case .active:
                ContentUnavailableView("No active habits", systemImage: "checkmark.circle",
                                       description: Text("Resume a paused habit or add a new one with +."))
            case .paused:
                ContentUnavailableView("No paused habits", systemImage: "pause.circle",
                                       description: Text("Taking a break? Swipe right on a habit to pause it. It leaves Home and stops reminding you, and keeps its history."))
            case .archived:
                ContentUnavailableView("No archived habits", systemImage: "archivebox",
                                       description: Text("Archive habits you've finished with. They're kept for your records and can be restored any time."))
            }
        }
    }

    private var starterSuggestions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Start with one of these")
                .font(.title3.bold())
            Text("Tap + to add it. You can change anything later.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            ForEach(StarterHabit.all.prefix(6)) { starter in
                HStack(spacing: 12) {
                    HabitIconTile(icon: starter.icon, color: Color(hex: starter.colorHex), size: 40)
                    VStack(alignment: .leading) {
                        Text(starter.name).font(.headline)
                        Text(starter.detail).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        withAnimation {
                            let habit = starter.makeHabit()
                            habit.colorHex = HabitColors.pick(preferred: habit.colorHex, avoiding: habits).hex
                            modelContext.insert(habit)
                            try? modelContext.save()
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title2)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accent)
                    .accessibilityLabel("Add \(starter.name)")
                }
                .padding(10)
                .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 14))
            }
            Button("Create your own") { showingAddHabit = true }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
        .padding(.vertical, 8)
    }
}

/// Slight shrink on press, so a card feels tappable without a list highlight.
private struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    AllHabitScreen()
        .modelContainer(ModelContainer.previewContainer())
}
