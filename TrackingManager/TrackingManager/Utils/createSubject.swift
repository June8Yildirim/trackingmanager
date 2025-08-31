//
//  create.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-18.
//
import SwiftUI
import CoreData
// MARK: - Create Subject
//
//func createSubject(
//    title: String,
//    createdAt: Date,
//    room: String,
//    color: String,
//    assignments: [AssignmentModel] = [],
//    timetables: [Timetable] = [],
//    context: NSManagedObjectContext = CoreDataManager.shared.context
//)
//    -> Subject
//{
//    let subject = Subject(context: context)
//    subject.id = UUID()
//    subject.title = title
//    subject.createdAt = createdAt
//    subject.room = room
//    subject.color = color
//    let _ = assignments.map { assign in
//        let assignmentTmp = createAssignment(
//            title: assign.title!,
//            note: assign.note!,
//            color: assign.color!,
//            isCompleted: assign.isCompleted,
//            priority: assign.priority!,
//            dueDate: assign.dueDate!
//        )
//        subject.addToAssignments(assignmentTmp)
//        assignmentTmp.subject = subject
//    }
//    let _ = timetables.map { times in
//        let timeTmp = createTimetable(
//            day: times.day!,
//            startHour: times.startHour,
//            startMinute: times.startMinute,
//            endHour: times.endHour,
//            endMinute: times.endMinute
//        )
//        subject.addToTimetables(timeTmp)
//        timeTmp.subject = subject
//    }
//    // Save context
//    do {
//        try context.save()
//        print("Successfully saved all subjects to Core Data")
//    } catch {
//        print("Failed to save subjects: \(error.localizedDescription)")
//    }
//
//    return subject
//}
