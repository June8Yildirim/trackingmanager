//
//  CustomTextField.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//
import SwiftUI

//struct StyledDatePickerElement<Style: DatePickerStyle>: View {
//    @Environment(\.colorScheme) private var colorScheme
//    @Binding var selectedDate: Date
//    var title: String = "Select Date"
//    var styleDate: Style
//
//    var body: some View {
//
//        DatePicker(
//            title,
//            selection: $selectedDate,
//            displayedComponents: [.date, .hourAndMinute]
//        )
//        .datePickerStyle(styleDate)
//        .padding(.horizontal, 14)
//        .foregroundStyle(Color.forest)
//        .padding(10)
//        .background(
//            RoundedRectangle(cornerRadius: 10)
//                .fill(Color.backgroundPrimary(for: colorScheme))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 10)
//                        .schemeStroke(for: colorScheme)
//                )
//                .frame(width: UIScreen.main.bounds.width - 30)
//                .adaptiveShadowStart(for: colorScheme)
//        )
//
//    }
//}

#Preview {
    var selectedDate: Date = Date()
    var title: String = "Select Date"
    StyledDatePickerElement(
        selectedDate: .constant(selectedDate),
        title: title,
        styleDate: .compact
    )
 
}



struct StyledDatePickerElement<Style: DatePickerStyle>: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selectedDate: Date
    var title: String = "Select Date"
    var styleDate: Style
    var displayingComponents: DatePicker.Components = [.date, .hourAndMinute]
    var minimumDate: Date? = nil
    var maximumDate: Date? = nil
    var accentColor: Color? = nil
 
    var body: some View {
        GradientCardViewStyle{
            VStack(alignment: .leading, spacing: 8) {
                
                DatePicker(
                    title, // Empty string if title is shown above
                    selection: $selectedDate,
                    in: dateRange,
                    displayedComponents: displayingComponents
                )
                .datePickerStyle(styleDate)
                .accentColor(accentColor ?? (colorScheme == .dark ? .blue : .forest))
                
            }
        }
        .padding(.horizontal, 10)
    }
    
    private var dateRange: ClosedRange<Date> {
        let minDate = minimumDate ?? Date.distantPast
        let maxDate = maximumDate ?? Date.distantFuture
        return minDate...maxDate
    }
}
//struct StyledDatePickerElement<Style: DatePickerStyle>: View {
//    @Environment(\.colorScheme) private var colorScheme
//    @Binding var selectedDate: Date
//    var title: String = "Select Date"
//    var styleDate: Style
//    var displayingComponents:  DatePicker.Components  = [.date, .hourAndMinute]
//
//    var body: some View {
//
//        DatePicker(
//            title,
//            selection: $selectedDate,
//            displayedComponents: displayingComponents
//        )
//        .datePickerStyle(styleDate)
//        .padding(.horizontal, 14)
//        .foregroundStyle(Color.forest)
//        .padding(10)
//        .background(
//            RoundedRectangle(cornerRadius: 10)
//                .fill(Color.backgroundPrimary(for: colorScheme))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 10)
//                        .schemeStroke(for: colorScheme)
//                )
//                .frame(width: UIScreen.main.bounds.width - 30)
//                .adaptiveShadowStart(for: colorScheme)
//        )
//
//    }
//}

#Preview {
    var selectedDate: Date = Date()
    var title: String = "Select Date"
    StyledDatePickerElement(
        selectedDate: .constant(selectedDate),
        title: title,
        styleDate: .compact
    )
 
}
