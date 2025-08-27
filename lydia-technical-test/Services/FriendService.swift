//
//  FriendService.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 21/08/2025.
//

import Foundation
import CoreData
import UIKit

protocol FriendServiceProtocol {
    func addFriend(_ user: User) async throws
    func removeFriend(uuid: String) async throws
    func getFriends() async throws -> [User]
    func isFriend(uuid: String) async throws -> Bool
    func getFriendsCount() async throws -> Int
}

class FriendService: FriendServiceProtocol {
    
    private var persistentContainer: NSPersistentContainer {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("Could not get app delegate")
        }
        return appDelegate.persistentContainer
    }
    
    private var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func addFriend(_ user: User) async throws {
        try await MainActor.run {
            let request: NSFetchRequest<FriendEntity> = NSFetchRequest(entityName: "FriendEntity")
            request.predicate = NSPredicate(format: "uuid == %@", user.login.uuid)
            
            let existingFriends = try context.fetch(request)
            
            if existingFriends.isEmpty {
                _ = user.toFriendEntity(context: context)
                try context.save()
            }
        }
    }
    
    func removeFriend(uuid: String) async throws {
        try await MainActor.run {
            let request: NSFetchRequest<FriendEntity> = NSFetchRequest(entityName: "FriendEntity")
            request.predicate = NSPredicate(format: "uuid == %@", uuid)
            
            let friends = try context.fetch(request)
            
            for friend in friends {
                context.delete(friend)
            }
            
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    func getFriends() async throws -> [User] {
        return try await MainActor.run {
            let request: NSFetchRequest<FriendEntity> = NSFetchRequest(entityName: "FriendEntity")
            request.sortDescriptors = [NSSortDescriptor(key: "addedAt", ascending: false)]
            
            let friendEntities = try context.fetch(request)
            return friendEntities.map { $0.toUser() }
        }
    }
    
    func isFriend(uuid: String) async throws -> Bool {
        return try await MainActor.run {
            let request: NSFetchRequest<FriendEntity> = NSFetchRequest(entityName: "FriendEntity")
            request.predicate = NSPredicate(format: "uuid == %@", uuid)
            request.fetchLimit = 1
            
            let count = try context.count(for: request)
            return count > 0
        }
    }
    
    func getFriendsCount() async throws -> Int {
        return try await MainActor.run {
            let request: NSFetchRequest<FriendEntity> = NSFetchRequest(entityName: "FriendEntity")
            return try context.count(for: request)
        }
    }
}

enum FriendError: Error, LocalizedError {
    case alreadyFriend
    case notFound
    case saveError(Error)
    case fetchError(Error)
    case deleteError(Error)
    
    var errorDescription: String? {
        switch self {
        case .alreadyFriend:
            return "Cet utilisateur est déjà dans vos amis"
        case .notFound:
            return "Ami non trouvé"
        case .saveError(let error):
            return "Erreur de sauvegarde: \(error.localizedDescription)"
        case .fetchError(let error):
            return "Erreur de récupération: \(error.localizedDescription)"
        case .deleteError(let error):
            return "Erreur de suppression: \(error.localizedDescription)"
        }
    }
}
