//
//  UserDataFactory.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import Foundation
import Network

protocol UserDataFactoryProtocol {
    func getUsers(count: Int, page: Int, forceRefresh: Bool) async -> Result<[User], Error>
    func refreshData() async -> Result<[User], Error>
    func isOnline() -> Bool
}

class UserDataFactory: UserDataFactoryProtocol {
    
    private let networkService: NetworkServiceProtocol
    private let coreDataService: CoreDataServiceProtocol
    private let networkMonitor: NWPathMonitor
    private let monitorQueue = DispatchQueue(label: "NetworkMonitor")
    
    private var isConnected = false
    
    init(networkService: NetworkServiceProtocol = NetworkService(),
         coreDataService: CoreDataServiceProtocol = CoreDataService()) {
        self.networkService = networkService
        self.coreDataService = coreDataService
        self.networkMonitor = NWPathMonitor()
        
        setupNetworkMonitoring()
    }
    
    private func setupNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            self?.isConnected = path.status == .satisfied
        }
        networkMonitor.start(queue: monitorQueue)
    }
    
    func isOnline() -> Bool {
        return isConnected
    }
    
    func getUsers(count: Int = 10, page: Int = 1, forceRefresh: Bool = false) async -> Result<[User], Error> {
        if !isOnline() {
            return await fetchFromCoreData()
        }
        
        return await fetchFromNetworkAndSave(count: count, page: page)
    }
    
    func refreshData() async -> Result<[User], Error> {
        return await getUsers(count: 10, page: 1, forceRefresh: true)
    }
    
    private func fetchFromNetworkAndSave(count: Int, page: Int) async -> Result<[User], Error> {
        do {
            let userResponse = try await networkService.fetchUsers(count: count, page: page)
            
            if page == 1 {
                try await coreDataService.saveUsers(userResponse.results)
            } else {
                try await coreDataService.appendUsers(userResponse.results)
            }
            
            return .success(userResponse.results)
        } catch {
            return await fetchFromCoreData()
        }
    }
    
    private func fetchFromCoreData() async -> Result<[User], Error> {
        do {
            let users = try await coreDataService.fetchUsers()
            
            if users.isEmpty {
                return .failure(UserDataError.noDataAvailable)
            }
            return .success(users)
        } catch {
            return .failure(error)
        }
    }
    
    deinit {
        networkMonitor.cancel()
    }
}

enum UserDataError: Error, LocalizedError {
    case noDataAvailable
    case networkUnavailable
    
    var errorDescription: String? {
        switch self {
        case .noDataAvailable:
            return "Aucune donnée disponible. Vérifiez votre connexion internet."
        case .networkUnavailable:
            return "Réseau indisponible"
        }
    }
}
