//
//  UserDetailViewModel.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 22/08/2025.
//

import Foundation
import UIKit
import Combine

@MainActor
class UserDetailViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var user: User
    @Published var isFriend: Bool = false
    @Published var isLoading: Bool = false
    @Published var profileImage: UIImage?
    @Published var successMessage: String?
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    
    private let friendService: FriendServiceProtocol
    
    // MARK: - Computed Properties
    
    var friendButtonTitle: String {
        return isFriend ? "🗑️ Retirer des amis" : "👤 Ajouter en ami"
    }
    
    var friendButtonBackgroundColor: UIColor {
        return isFriend ? .systemRed : .systemBlue
    }
    
    var userSections: [UserSection] {
        return [
            UserSection(
                title: "Informations personnelles",
                items: [
                    UserInfoItem(key: "Genre", value: user.gender.capitalized),
                    UserInfoItem(key: "Email", value: user.email),
                    UserInfoItem(key: "Téléphone", value: user.phone),
                    UserInfoItem(key: "Mobile", value: user.cell),
                    UserInfoItem(key: "Nationalité", value: user.nat)
                ]
            ),
            UserSection(
                title: "Naissance",
                items: [
                    UserInfoItem(key: "Date de naissance", value: formatDate(user.dob.date)),
                    UserInfoItem(key: "Âge", value: "\(user.dob.age) ans")
                ]
            ),
            UserSection(
                title: "Inscription",
                items: [
                    UserInfoItem(key: "Date d'inscription", value: formatDate(user.registered.date)),
                    UserInfoItem(key: "Ancienneté", value: "\(user.registered.age) ans")
                ]
            ),
            UserSection(
                title: "Adresse",
                items: [
                    UserInfoItem(key: "Rue", value: "\(user.location.street.number) \(user.location.street.name)"),
                    UserInfoItem(key: "Ville", value: user.location.city),
                    UserInfoItem(key: "État/Province", value: user.location.state),
                    UserInfoItem(key: "Pays", value: user.location.country),
                    UserInfoItem(key: "Code postal", value: user.location.postcode.stringValue),
                    UserInfoItem(key: "Coordonnées", value: formatCoordinates(latitude: user.location.coordinates.latitude, longitude: user.location.coordinates.longitude)),
                    UserInfoItem(key: "Fuseau horaire", value: "\(user.location.timezone.offset) - \(user.location.timezone.description)")
                ]
            ),
            UserSection(
                title: "Identifiants",
                items: [
                    UserInfoItem(key: "UUID", value: user.login.uuid),
                    UserInfoItem(key: "Nom d'utilisateur", value: user.login.username),
                    UserInfoItem(key: "Mot de passe", value: "••••••••"),
                    UserInfoItem(key: "Salt", value: user.login.salt.isEmpty ? "N/A" : user.login.salt),
                    UserInfoItem(key: "MD5", value: user.login.md5.isEmpty ? "N/A" : user.login.md5),
                    UserInfoItem(key: "SHA1", value: user.login.sha1.isEmpty ? "N/A" : user.login.sha1),
                    UserInfoItem(key: "SHA256", value: user.login.sha256.isEmpty ? "N/A" : user.login.sha256)
                ]
            ),
            createIdSectionIfNeeded(),
            UserSection(
                title: "Photos",
                items: [
                    UserInfoItem(key: "Grande", value: user.picture.large),
                    UserInfoItem(key: "Moyenne", value: user.picture.medium),
                    UserInfoItem(key: "Miniature", value: user.picture.thumbnail)
                ]
            )
        ].compactMap { $0 }
    }
    
    // MARK: - Initialization
    
    init(user: User, friendService: FriendServiceProtocol = FriendService()) {
        self.user = user
        self.friendService = friendService
    }
    
    // MARK: - Public Methods
    
    func loadData() async {
        await checkFriendStatus()
        await loadProfileImage()
    }
    
    func toggleFriendStatus() async {
        isLoading = true
        clearMessages()
        
        do {
            if isFriend {
                try await friendService.removeFriend(uuid: user.login.uuid)
                isFriend = false
                successMessage = "Ami retiré avec succès!"
            } else {
                try await friendService.addFriend(user)
                isFriend = true
                successMessage = "Ami ajouté avec succès!"
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func clearMessages() {
        successMessage = nil
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func checkFriendStatus() async {
        do {
            isFriend = try await friendService.isFriend(uuid: user.login.uuid)
        } catch {
            print("Erreur lors de la vérification du statut d'ami: \(error)")
        }
    }
    
    private func loadProfileImage() async {
        guard let url = URL(string: user.picture.large) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let image = UIImage(data: data) {
                profileImage = image
            }
        } catch {
            print("Erreur lors du chargement de l'image: \(error)")
        }
    }
    
    private func createIdSectionIfNeeded() -> UserSection? {
        guard !user.id.name.isEmpty else { return nil }
        
        return UserSection(
            title: "Document d'identité",
            items: [
                UserInfoItem(key: "Type", value: user.id.name),
                UserInfoItem(key: "Numéro", value: user.id.value ?? "N/A")
            ]
        )
    }
    
    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = ISO8601DateFormatter()
        let outputFormatter = DateFormatter()
        outputFormatter.dateStyle = .long
        outputFormatter.timeStyle = .none
        outputFormatter.locale = Locale(identifier: "fr_FR")
        
        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        }
        
        let fallbackFormatter = DateFormatter()
        fallbackFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        fallbackFormatter.locale = Locale(identifier: "fr_FR")
        
        if let date = fallbackFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        }
        
        return dateString
    }
    
    private func formatCoordinates(latitude: String, longitude: String) -> String {
        if let lat = Double(latitude), let lon = Double(longitude) {
            return String(format: "%.4f°, %.4f°", lat, lon)
        }
        return "\(latitude), \(longitude)"
    }
}

struct UserSection {
    let title: String
    let items: [UserInfoItem]
}

struct UserInfoItem {
    let key: String
    let value: String
}
