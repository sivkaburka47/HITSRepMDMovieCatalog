//
//  Profile.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

struct Profile {
    let id: UUID
    var nickName: String?
    var email: String
    var avatarLink: String?
    var name: String
    var birthDate: String
    var gender: Gender
}
