//
//  CoreDataSingleManager.swift
//  Crypto
//
//  Created by Youssef Mohamed on 29/01/2026.
//


import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    let container: NSPersistentContainer
    let context: NSManagedObjectContext
    
    init() {
        container = NSPersistentContainer(name: "PortfolioContainer")
        container.loadPersistentStores { (_, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        context = container.viewContext
    }
    
    func save() {
        do {
            try container.viewContext.save()
        } catch let error {
            print("Failed to save context: \(error)")
        }
    }
}
