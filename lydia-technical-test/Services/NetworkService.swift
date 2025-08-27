//
//  NetworkService.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import Foundation

protocol NetworkServiceProtocol {
    func fetchUsers(count: Int, page: Int) async throws -> UserResponse
}

class NetworkService: NetworkServiceProtocol {
    private let baseURL = "https://randomuser.me/api/"
    
    func fetchUsers(count: Int = 10, page: Int = 1) async throws -> UserResponse {
        guard let url = URL(string: "\(baseURL)?results=\(count)&page=\(page)") else {
            throw NetworkError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NetworkError.invalidResponse
        }
        
        do {
            let userResponse = try JSONDecoder().decode(UserResponse.self, from: data)
            return userResponse
        } catch {
            throw NetworkError.decodingError(error)
        }
    }
}

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case noInternetConnection
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL invalide"
        case .invalidResponse:
            return "Réponse du serveur invalide"
        case .decodingError(let error):
            return "Erreur de décodage: \(error.localizedDescription)"
        case .noInternetConnection:
            return "Pas de connexion internet"
        }
    }
}
