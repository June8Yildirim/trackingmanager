//
//  Formatter.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

//
//  Formatter.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

import SwiftUI

extension NumberFormatter {
    static let currency: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter
    }()
}

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()

    static let mediumDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    static let timeOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }()
    static let timeAndShortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .medium
        formatter.setLocalizedDateFormatFromTemplate("HH:mm / MMM dd")
        return formatter
    }()

    static let dateAsString: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()

    static let weekDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()
    static let getHour: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH"
        return formatter
    }()
    static let getMinute: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "mm"
        return formatter
    }()
    static let dateAsNumber: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter
    }()

    static let mountName: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter
    }()

}

extension Date {
    func createDateFromComponents(dateString: String, hour: Int, minute: Int)
        -> Date?
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"  // Adjust format to match your dateString

        // Parse the date string
        guard let baseDate = dateFormatter.date(from: dateString) else {
            return nil
        }

        // Create calendar and components
        let calendar = Calendar.current
        var components = calendar.dateComponents(
            [.year, .month, .day],
            from: baseDate
        )
        components.hour = hour
        components.minute = minute
        components.second = 0

        return calendar.date(from: components)
    }

    func previousMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: -1, to: self)!
    }

    func nextMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: 1, to: self)!
    }

    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }
    
    func formattedTimeAndDate() -> String {
        DateFormatter.timeAndShortDate.string(from: self)
    }
    func getMonthName() -> String {
        DateFormatter.mountName.string(from: self)
    }
    func getWeekDay() -> String {
        DateFormatter.weekDay.string(from: self)
    }
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents(
            [.yearForWeekOfYear, .weekOfYear],
            from: self
        )
        return calendar.date(from: components)!
    }
    
    var endOfWeek: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: 6, to: self.startOfWeek)!
    }
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components)!
    }
    
    var endOfMonth: Date {
        let calendar = Calendar.current
        let components = DateComponents(month: 1, day: -1)
        return calendar.date(byAdding: components, to: self.startOfMonth)!
    }
    
    var formattedMonthYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }
    
    var formattedDayOfMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: self)
    }
   
    
    var formattedDayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: self)
    }
    func isSameDay(as date: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: date)
    }
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }
    var formattedMonthDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"  // e.g., "Aug 17"
        return formatter.string(from: self)
    }
    func stringToDate(_ dateString: String, format: String = "yyyy-MM-dd")
        -> Date?
    {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.date(from: dateString)
    }

}

struct FormattersPreview: View {
    let now = Date()
    let sampleAmount = 1234.56

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Currency Formatter
            Group {
                Text("Currency Formatter")
                    .font(.headline)
                Text(
                    NumberFormatter.currency.string(
                        from: NSNumber(value: sampleAmount)
                    ) ?? "Invalid amount"
                )
            }

            // Date Formatters
            Group {
                Text("Date Formatters")
                    .font(.headline)

                VStack(alignment: .leading) {
                    Text(
                        "Short Date: \(DateFormatter.shortDate.string(from: now))"
                    )
                    Text(
                        "Medium Date/Time: \(DateFormatter.mediumDateTime.string(from: now))"
                    )
                    Text(
                        "Time Only: \(DateFormatter.timeOnly.string(from: now))"
                    )
                    Text(
                        "Time & Short Date: \(DateFormatter.timeAndShortDate.string(from: now))"
                    )
                    Text(
                        "Day of Week (EEE): \(DateFormatter.dateAsString.string(from: now))"
                    )
                    Text(
                        "Full Weekday: \(DateFormatter.weekDay.string(from: now))"
                    )
                    Text(
                        "Day as Number: \(DateFormatter.dateAsNumber.string(from: now))"
                    )
                    Text(
                        "Month Name: \(DateFormatter.mountName.string(from: now))"
                    )
                }
            }

            // Date Extensions
            Group {
                Text("Date Extensions")
                    .font(.headline)

                VStack(alignment: .leading) {
                    Text("formattedTimeAndDate: \(now.formattedTimeAndDate())")
                    Text("getMonthName: \(now.getMonthName())")
                    Text("getWeekDay: \(now.getWeekDay())")
                    Text("startOfWeek: \(now.startOfWeek.formattedDate)")
                    Text(
                        "isSameDay (compare to now): \(now.isSameDay(as: Date()).description)"
                    )
                    Text("formattedDate: \(now.formattedDate)")

                    if let dateFromString = now.stringToDate("2023-12-25") {
                        Text(
                            "stringToDate (Christmas 2023): \(dateFromString.formattedDate)"
                        )
                    }
                }
            }
        }
        .padding()
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
    }
}

//struct FormattersPreview_Previews: PreviewProvider {
//    static var previews: some View {
//        FormattersPreview()
//    }
//}
extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
