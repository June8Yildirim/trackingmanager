//
//  EmojiItemIddingView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//
 
import SwiftUI
import SwiftData



struct EmojiItemAddingView: View {
    // Query to fetch all EmojiItems, sorting by timestamp
    @Query(sort: \EmojiItem.timestamp) private var items: [EmojiItem]

    // Access the SwiftData model context to save changes
    @Environment(\.modelContext) private var modelContext

    // State variable to hold the new emoji text from a TextField
    @State private var newEmoji: String = ""
    @State private var title: String = ""

    var body: some View {
        NavigationView {
            VStack {
                Button("Add All Moods") {
                    addItem()
                }
                .buttonStyle(.borderedProminent)
                .padding()
                List {
                    // FIXED: Use proper identifier
                    Text("\(items.count)")
                    ForEach(items) { item in
                        HStack {
                            Text(item.symbol)
                                .font(.body)
                            Spacer()
                            Text(item.title)
                                .font(.body)
                        }
                        .padding()
                        .background(
                            Color(hex: item.color).opacity(0.2)
                        )
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }
                    .listStyle(.plain)
                }
            }
        }

    }

    private func addItem() {
        // Create a new EmojiItem and save it
        for mood in MoodType.allCases {
            withAnimation {
                let newItem = EmojiItem(
                    symbol: mood.emoji,
                    timestamp: Date(),
                    title: mood.name,
                    color: mood.color.hexToString,
                    category: mood.category.rawValue
                )
                modelContext.insert(newItem)  // Insert into the context
                print("Inserted: \(mood.name)")
            }
        }
        do {
            try modelContext.save()
            print("All items saved successfully")
        } catch {
            print(error.localizedDescription)
        }

        print("Completed")
    }

    private func deleteItems(offsets: IndexSet) {
        // Delete the selected items
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
            // Again, autosave handles the rest
        }
    }
}
