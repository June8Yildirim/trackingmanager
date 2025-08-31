//
//  SelectedDate.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-14.
//
import SwiftUI

@Observable
class SelectedDate {
    var date: Date
    
    init(date: Date = Date()) {
        self.date = date
    }
    
    func updateDate(_ newDate: Date) {
        self.date = newDate
    }
}
