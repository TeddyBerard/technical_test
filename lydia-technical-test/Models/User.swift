//
//  User.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import Foundation

// MARK: - Root Response
struct UserResponse: Codable {
    let results: [User]
    let info: Info
}

// MARK: - User
struct User: Codable {
    let gender: String
    let name: Name
    let location: Location
    let email: String
    let login: Login
    let dob: DateInfo
    let registered: DateInfo
    let phone: String
    let cell: String
    let id: UserID
    let picture: Picture
    let nat: String
}

// MARK: - Name
struct Name: Codable {
    let title: String
    let first: String
    let last: String
}

// MARK: - Location
struct Location: Codable {
    let street: Street
    let city: String
    let state: String
    let country: String
    let postcode: Postcode
    let coordinates: Coordinates
    let timezone: Timezone
}

// MARK: - Street
struct Street: Codable {
    let number: Int
    let name: String
}

// MARK: - Postcode (can be Int or String)
enum Postcode: Codable {
    case int(Int)
    case string(String)
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let intValue = try? container.decode(Int.self) {
            self = .int(intValue)
        } else if let stringValue = try? container.decode(String.self) {
            self = .string(stringValue)
        } else {
            throw DecodingError.typeMismatch(Postcode.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Postcode must be either Int or String"))
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .int(let value):
            try container.encode(value)
        case .string(let value):
            try container.encode(value)
        }
    }
    
    var stringValue: String {
        switch self {
        case .int(let value):
            return String(value)
        case .string(let value):
            return value
        }
    }
    
    init(from string: String?) {
        guard let string = string else {
            self = .int(0)
            return
        }
        
        if let intValue = Int(string) {
            self = .int(intValue)
        } else {
            self = .string(string)
        }
    }
}

// MARK: - Coordinates
struct Coordinates: Codable {
    let latitude: String
    let longitude: String
}

// MARK: - Timezone
struct Timezone: Codable {
    let offset: String
    let description: String
}

// MARK: - Login
struct Login: Codable {
    let uuid: String
    let username: String
    let password: String
    let salt: String
    let md5: String
    let sha1: String
    let sha256: String
}

// MARK: - DateInfo
struct DateInfo: Codable {
    let date: String
    let age: Int
}

// MARK: - UserID
struct UserID: Codable {
    let name: String
    let value: String?
}

// MARK: - Picture
struct Picture: Codable {
    let large: String
    let medium: String
    let thumbnail: String
}

// MARK: - Info
struct Info: Codable {
    let seed: String
    let results: Int
    let page: Int
    let version: String
}

// MARK: - User Extensions for Convenience
extension User {
    var fullName: String {
        return "\(name.title) \(name.first) \(name.last)"
    }
    
    var fullAddress: String {
        return "\(location.street.number) \(location.street.name), \(location.city), \(location.state), \(location.country) \(location.postcode.stringValue)"
    }
    
    var displayPhoneNumber: String {
        return phone.isEmpty ? cell : phone
    }
}
