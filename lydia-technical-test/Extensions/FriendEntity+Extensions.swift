//
//  FriendEntity+Extensions.swift
//  lydia-technical-test
//
//  Created by Teddy Bérard on 21/08/2025.
//

import Foundation
import CoreData

extension FriendEntity {
    func toUser() -> User {
        return User(
            gender: gender ?? "",
            name: Name(
                title: titleName ?? "",
                first: firstName ?? "",
                last: lastName ?? ""
            ),
            location: Location(
                street: Street(
                    number: Int(locationStreetNumber),
                    name: locationStreetName ?? ""
                ),
                city: locationCity ?? "",
                state: locationState ?? "",
                country: locationCountry ?? "",
                postcode: Postcode.string(locationPostcode ?? ""),
                coordinates: Coordinates(
                    latitude: locationCoordinatesLatitude ?? "",
                    longitude: locationCoordinatesLongitude ?? ""
                ),
                timezone: Timezone(
                    offset: locationTimezoneOffset ?? "",
                    description: locationTimezoneDescription ?? ""
                )
            ),
            email: email ?? "",
            login: Login(
                uuid: uuid ?? "",
                username: loginUsername ?? "",
                password: loginPassword ?? "",
                salt: loginSalt ?? "",
                md5: loginMd5 ?? "",
                sha1: loginSha1 ?? "",
                sha256: loginSha256 ?? ""
            ),
            dob: DateInfo(
                date: dobDate ?? "",
                age: Int(dobAge)
            ),
            registered: DateInfo(
                date: registeredDate ?? "",
                age: Int(registeredAge)
            ),
            phone: phone ?? "",
            cell: cell ?? "",
            id: UserID(
                name: idName ?? "",
                value: idValue
            ),
            picture: Picture(
                large: pictureLarge ?? "",
                medium: pictureMedium ?? "",
                thumbnail: pictureSmall ?? ""
            ),
            nat: nat ?? ""
        )
    }
}

extension User {
    func toFriendEntity(context: NSManagedObjectContext) -> FriendEntity {
        let friendEntity = NSEntityDescription.insertNewObject(forEntityName: "FriendEntity", into: context) as! FriendEntity
        
        friendEntity.uuid = self.login.uuid
        friendEntity.firstName = self.name.first
        friendEntity.titleName = self.name.title
        friendEntity.lastName = self.name.last
        friendEntity.email = self.email
        friendEntity.phone = self.phone
        friendEntity.cell = self.cell
        friendEntity.gender = self.gender
        friendEntity.nat = self.nat
        friendEntity.pictureSmall = self.picture.thumbnail
        friendEntity.pictureMedium = self.picture.medium
        friendEntity.pictureLarge = self.picture.large
        friendEntity.dobDate = self.dob.date
        friendEntity.dobAge = Int32(self.dob.age)
        friendEntity.registeredDate = self.registered.date
        friendEntity.registeredAge = Int32(self.registered.age)
        friendEntity.locationStreetNumber = Int32(self.location.street.number)
        friendEntity.locationStreetName = self.location.street.name
        friendEntity.locationCity = self.location.city
        friendEntity.locationState = self.location.state
        friendEntity.locationCountry = self.location.country
        friendEntity.locationPostcode = self.location.postcode.stringValue
        friendEntity.locationCoordinatesLatitude = self.location.coordinates.latitude
        friendEntity.locationCoordinatesLongitude = self.location.coordinates.longitude
        friendEntity.locationTimezoneOffset = self.location.timezone.offset
        friendEntity.locationTimezoneDescription = self.location.timezone.description
        friendEntity.loginUsername = self.login.username
        friendEntity.loginPassword = self.login.password
        friendEntity.loginSalt = self.login.salt
        friendEntity.loginMd5 = self.login.md5
        friendEntity.loginSha1 = self.login.sha1
        friendEntity.loginSha256 = self.login.sha256
        friendEntity.idName = self.id.name
        friendEntity.idValue = self.id.value
        friendEntity.addedAt = Date()
        
        return friendEntity
    }
}
