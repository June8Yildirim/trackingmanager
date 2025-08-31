//
//  create.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-18.
//
import SwiftUI
import CoreData
// MARK: - Create Assignment

//func createAssignment(
//    title: String,
//    note: String,
//    color: String,
//    isCompleted: Bool,
//    priority: String,
//    dueDate: Date,
//    context: NSManagedObjectContext = CoreDataManager.shared.context
//)
//    -> AssignmentModel
//{
//    let assignment = AssignmentModel(context: context)
//    assignment.id = UUID()
//    assignment.title = title
//    assignment.note = note
//    assignment.isCompleted = isCompleted
//    assignment.priority = priority
//    assignment.dueDate = dueDate
//    assignment.color = color
//    // Save context
//    do {
//        try context.save()
//        print("Successfully saved all Assignments to Core Data")
//    } catch {
//        print("Failed to save Assignment: \(error.localizedDescription)")
//    }
//
//    return assignment
//}
