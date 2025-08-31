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
//func createUser(
//    name: String,
//    createdAt: Date,
//    email: String,
//    color: String,
//    subjects: [Subject] = [],
//    context: NSManagedObjectContext = CoreDataManager.shared.context
//)
//    -> User
//{
//    let user = User(context: context)
//    user.id = UUID()
//    user.name = name
//    user.createdAt = createdAt
//    user.email = email
//    user.color = color
//    // TODO: fix createSubjects func
////    let _ = subjects.map { subject in
////        let subjectTmp: [Subject] = createSubjects()
////        user.subjects = NSSet(object: subjectTmp)
////    }
//
//    // Save context
//    do {
//        try context.save()
//        print("Successfully saved all subjects to Core Data")
//    } catch {
//        print("Failed to save subjects: \(error.localizedDescription)")
//    }
//
//    return user
//}
