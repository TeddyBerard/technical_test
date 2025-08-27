//
//  CoreDataService.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import Foundation
import CoreData
import UIKit

protocol CoreDataServiceProtocol {
    func saveUsers(_ users: [User]) async throws
    func appendUsers(_ users: [User]) async throws
    func fetchUsers() async throws -> [User]
    func deleteAllUsers() async throws
    func getUsersCount() async throws -> Int
}

class CoreDataService: CoreDataServiceProtocol {
    
    private var persistentContainer: NSPersistentContainer {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("Could not get app delegate")
        }
        return appDelegate.persistentContainer
    }
    
    private var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveUsers(_ users: [User]) async throws {
        try await MainActor.run {
            guard let entityDescription = NSEntityDescription.entity(forEntityName: "UserEntity", in: context) else {
                throw CoreDataError.saveError(NSError(domain: "CoreDataError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Entity UserEntity not found"]))
            }
            
            let deleteRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "UserEntity")
            let deleteRequest2 = NSBatchDeleteRequest(fetchRequest: deleteRequest)
            
            do {
                try context.execute(deleteRequest2)
            } catch {
                print("Erreur lors de la suppression: \(error)")
            }
            
            users.forEach { user in
                _ = user.toUserEntity(context: context)
            }
            
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    print("Erreur lors de la sauvegarde: \(error)")
                    throw CoreDataError.saveError(error)
                }
            }
        }
    }
    
    func appendUsers(_ users: [User]) async throws {
        try await MainActor.run {
            guard let entityDescription = NSEntityDescription.entity(forEntityName: "UserEntity", in: context) else {
                throw CoreDataError.saveError(NSError(domain: "CoreDataError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Entity UserEntity not found"]))
            }
            
            let existingIdsRequest: NSFetchRequest<UserEntity> = NSFetchRequest(entityName: "UserEntity")
            existingIdsRequest.propertiesToFetch = ["uuid"]
            
            let existingEntities = try context.fetch(existingIdsRequest)
            let existingIds = Set(existingEntities.compactMap { $0.uuid })
            
            let newUsers = users.filter { !existingIds.contains($0.login.uuid) }
            
            newUsers.forEach { user in
                _ = user.toUserEntity(context: context)
            }
            
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    print("Erreur lors de l'ajout: \(error)")
                    throw CoreDataError.saveError(error)
                }
            }
        }
    }
    
    func fetchUsers() async throws -> [User] {
        return try await MainActor.run {
            let request: NSFetchRequest<UserEntity> = NSFetchRequest(entityName: "UserEntity")
            request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
            
            do {
                let userEntities = try context.fetch(request)
                return userEntities.map { $0.toUser() }
            } catch {
                print("Erreur lors de la récupération: \(error)")
                throw CoreDataError.fetchError(error)
            }
        }
    }
    
    func deleteAllUsers() async throws {
        try await MainActor.run {
            let deleteRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "UserEntity")
            let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: deleteRequest)
            
            do {
                try context.execute(batchDeleteRequest)
                try context.save()
            } catch {
                print("Erreur lors de la suppression: \(error)")
                throw CoreDataError.deleteError(error)
            }
        }
    }
    
    func getUsersCount() async throws -> Int {
        return try await MainActor.run {
            let request: NSFetchRequest<UserEntity> = NSFetchRequest(entityName: "UserEntity")
            
            do {
                return try context.count(for: request)
            } catch {
                print("Erreur lors du comptage: \(error)")
                throw CoreDataError.fetchError(error)
            }
        }
    }
}

enum CoreDataError: Error, LocalizedError {
    case saveError(Error)
    case fetchError(Error)
    case deleteError(Error)
    
    var errorDescription: String? {
        switch self {
        case .saveError(let error):
            return "Erreur de sauvegarde: \(error.localizedDescription)"
        case .fetchError(let error):
            return "Erreur de récupération: \(error.localizedDescription)"
        case .deleteError(let error):
            return "Erreur de suppression: \(error.localizedDescription)"
        }
    }
}
