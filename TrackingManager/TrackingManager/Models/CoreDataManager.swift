//
//  CoreDataManager.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

import CoreData
import Foundation
//
//class CoreDataManager {
//    
//    static let shared = CoreDataManager()
//    let persistentContainer: NSPersistentContainer
//    var context: NSManagedObjectContext { persistentContainer.viewContext }
//    static var preview: CoreDataManager {
//        
//        // Create preview instance WITHOUT calling any functions that might reference shared
//        let provider = CoreDataManager(inMemory: true)
//        let context = provider.context
//        
//        // Populate sample data directly here, avoiding external function calls
//        createSampleData(context: context)
//        
//        do {
//            try context.save()
//        } catch {
//            print("Preview context save error: \(error.localizedDescription)")
//        }
//        
//        return provider
//    }
//    
//    private init(inMemory: Bool = false) {
//        persistentContainer = NSPersistentContainer(name: "TrackingManager")
//        if inMemory {
//            persistentContainer.persistentStoreDescriptions.first?.url = URL(
//                fileURLWithPath: "/dev/null"
//            )
//        }
//        persistentContainer.viewContext.mergePolicy =
//        NSMergeByPropertyObjectTrumpMergePolicy
//        
//        persistentContainer.loadPersistentStores { [self] _, error in
//            if let error {
//                fatalError("Unable to initialize Core Data stack \(error)")
//            }
//            
//            // DEBUG: Print all available entities
//            //            let model = persistentContainer.managedObjectModel
//            //            print("✅ Loaded Core Data model with entities:")
//            //            model.entities.forEach { entity in
//            //                print("- \(entity.name ?? "unnamed")")
//            //            }
//            //
//            //            // Now check specifically for Subject
//            //            if NSEntityDescription.entity(
//            //                forEntityName: "Subject",
//            //                in: persistentContainer.viewContext
//            //            ) != nil {
//            //                print("✅ Subject entity found!")
//            //            } else {
//            //                print("❌ Subject entity NOT found - Possible causes:")
//            //                print(
//            //                    "1. Entity name mismatch (check exact spelling in .xcdatamodeld)"
//            //                )
//            //                print("2. Model file not included in target")
//            //                print("3. Missing @objc(Subject) class declaration")
//            //            }
//        }
//        
//        persistentContainer.viewContext.automaticallyMergesChangesFromParent =
//        true
//    }
//    // MARK: - Safe Operations
//    
//    func save() {
//        context.performAndWait {
//            guard context.hasChanges else { return }
//            
//            do {
//                try context.save()
//            } catch {
//                print("Core Data save error: \(error)")
//                context.rollback()
//            }
//        }
//    }
//    private static func createSampleData(
//        context: NSManagedObjectContext = CoreDataManager.preview.context
//    ) {
//        
//        
//        do {
//            try context.save()
//        } catch {
//            fatalError("Failed to save sample data: \(error)")
//        }
//    }
//}
