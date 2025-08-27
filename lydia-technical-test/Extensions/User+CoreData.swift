//
//  User+CoreData.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 20/08/2025.
//

import Foundation
import CoreData

extension User {
    func toUserEntity(context: NSManagedObjectContext) -> UserEntity {
        let userEntity = UserEntity(context: context)
        
        userEntity.uuid = login.uuid
        userEntity.gender = gender
        userEntity.email = email
        userEntity.phone = phone
        userEntity.cell = cell
        userEntity.nat = nat
        
        userEntity.nameTitle = name.title
        userEntity.nameFirst = name.first
        userEntity.nameLast = name.last
        
        userEntity.locationStreetNumber = Int32(location.street.number)
        userEntity.locationStreetName = location.street.name
        userEntity.locationCity = location.city
        userEntity.locationState = location.state
        userEntity.locationCountry = location.country
        userEntity.locationPostcode = location.postcode.stringValue
        userEntity.locationLatitude = location.coordinates.latitude
        userEntity.locationLongitude = location.coordinates.longitude
        
        userEntity.pictureUrl = URL(string: picture.medium)
        
        userEntity.dobDate = dob.date
        userEntity.dobAge = Int32(dob.age)
        userEntity.registeredDate = registered.date
        userEntity.registeredAge = Int32(registered.age)
        
        userEntity.idName = id.name
        userEntity.idValue = id.value
        
        userEntity.createdAt = Date()
        
        return userEntity
    }
}

extension UserEntity {
    func toUser() -> User {
        let name = Name(
            title: nameTitle ?? "",
            first: nameFirst ?? "",
            last: nameLast ?? ""
        )
        
        let street = Street(
            number: Int(locationStreetNumber),
            name: locationStreetName ?? ""
        )
        
        let coordinates = Coordinates(
            latitude: locationLatitude ?? "",
            longitude: locationLongitude ?? ""
        )
        
        let timezone = Timezone(
            offset: "",
            description: ""
        )
        
        let location = Location(
            street: street,
            city: locationCity ?? "",
            state: locationState ?? "",
            country: locationCountry ?? "",
            postcode: Postcode(from: locationPostcode),
            coordinates: coordinates,
            timezone: timezone
        )
        
        let login = Login(
            uuid: uuid ?? "",
            username: "",
            password: "",
            salt: "",
            md5: "",
            sha1: "",
            sha256: ""
        )
        
        let dob = DateInfo(
            date: dobDate ?? "",
            age: Int(dobAge)
        )
        
        let registered = DateInfo(
            date: registeredDate ?? "",
            age: Int(registeredAge)
        )
        
        let id = UserID(
            name: idName ?? "",
            value: idValue
        )
        
        let picture = Picture(
            large: pictureUrl?.absoluteString ?? "",
            medium: pictureUrl?.absoluteString ?? "",
            thumbnail: pictureUrl?.absoluteString ?? ""
        )
        
        return User(
            gender: gender ?? "",
            name: name,
            location: location,
            email: email ?? "",
            login: login,
            dob: dob,
            registered: registered,
            phone: phone ?? "",
            cell: cell ?? "",
            id: id,
            picture: picture,
            nat: nat ?? ""
        )
    }
}
