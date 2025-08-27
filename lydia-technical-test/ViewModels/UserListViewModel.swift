//
//  UserListViewModel.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 21/08/2025.
//

import Foundation
import UIKit

@MainActor
class UserListViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var users: [User] = []
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let userDataFactory: UserDataFactoryProtocol
    private var currentPage: Int = 0
    private let itemsPerPage: Int = 10
    private var canLoadMore: Bool = true
    
    // MARK: - Init
    
    init(userDataFactory: UserDataFactoryProtocol = UserDataFactory()) {
        self.userDataFactory = userDataFactory
    }
    
    // MARK: - Public Methods
    
    func fetchUsers(count: Int = 10, forceRefresh: Bool = false) async {
        if forceRefresh {
            currentPage = 1
            canLoadMore = true
            users = []
        }
        
        isLoading = !forceRefresh && users.isEmpty
        errorMessage = nil
        
        let result = await userDataFactory.getUsers(count: count, page: currentPage, forceRefresh: forceRefresh)
        
        switch result {
        case .success(let fetchedUsers):
            if forceRefresh {
                users = fetchedUsers
            } else {
                users.append(contentsOf: fetchedUsers)
            }
            
            canLoadMore = fetchedUsers.count == count
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func loadMoreUsers() async {
        guard canLoadMore && !isLoadingMore && !isLoading else { return }
        
        isLoadingMore = true
        errorMessage = nil
        currentPage += 1
        
        let result = await userDataFactory.getUsers(count: itemsPerPage, page: currentPage, forceRefresh: false)
        
        switch result {
        case .success(let fetchedUsers):
            users.append(contentsOf: fetchedUsers)
            canLoadMore = fetchedUsers.count == itemsPerPage
            
        case .failure(let error):
            errorMessage = error.localizedDescription
            currentPage -= 1
         }
        
        isLoadingMore = false
    }
    
    func refreshUsers() async {
        await fetchUsers(count: itemsPerPage, forceRefresh: true)
    }
    
    func getUserAt(index: Int) -> User? {
        guard index >= 0 && index < users.count else { return nil }
        return users[index]
    }
    
    func getUserDisplayModelAt(index: Int) -> UserDisplayModel? {
        guard let user = getUserAt(index: index) else { return nil }
        return UserDisplayModel(from: user)
    }
    
    var numberOfUsers: Int {
        return users.count
    }
    
    var isEmpty: Bool {
        return users.isEmpty
    }
    
    var shouldLoadMore: Bool {
        return canLoadMore && !isLoadingMore && !isLoading
    }
}

// MARK: - UserDisplayModel

struct UserDisplayModel {
    let id: String
    let fullName: String
    let imageURL: URL?
    let email: String
    
    init(from user: User) {
        self.id = user.login.uuid
        self.fullName = user.fullName
        self.imageURL = URL(string: user.picture.medium)
        self.email = user.email
    }
}
