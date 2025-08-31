//
//  create.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-18.
//
import SwiftUI
import CoreData
// MARK: - Create Timetable
//
//func createTime(
//    hour: Int16,
//    minute: Int16,
//    context: NSManagedObjectContext = CoreDataManager.preview.context
//) -> Time {
//    let time = Time(context: context)
//    time.hour = hour
//    time.minute = minute
//    // Save context
//    do {
//        try context.save()
//        print("Successfully saved all Times to Core Data")
//    } catch {
//        print("Failed to save Time: \(error.localizedDescription)")
//    }
//
//    return time
//}
//// MARK: - Create Timetable
//func createTimetable(
//    day: String,
//    startHour: Int32,
//    startMinute: Int32,
//    endHour: Int32,
//    endMinute: Int32,
//    context: NSManagedObjectContext = CoreDataManager.preview.context
//) -> Timetable {
//    let timetable = Timetable(context: context)
//    timetable.day = day
//    timetable.id = UUID()
//    timetable.startHour = startHour
//    timetable.startMinute = startMinute
//    timetable.endHour = endHour
//    timetable.endMinute = endMinute
//    // Save context
//    do {
//        try context.save()
//        print("Successfully saved all TimeTable to Core Data")
//    } catch {
//        print("Failed to save TimeTable: \(error.localizedDescription)")
//    }
//
//    return timetable
//}
