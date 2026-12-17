//
//  Profile+ProfileModel.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension Profile {
    init(from model: ProfileModel) {
        self.init(
            id: model.id,
            nickName: model.nickName,
            email: model.email,
            avatarLink: model.avatarLink,
            name: model.name,
            birthDate: model.birthDate,
            gender: model.gender
        )
    }
}

extension ProfileModel {
    init(from profile: Profile) {
        self.init(
            id: profile.id,
            nickName: profile.nickName,
            email: profile.email,
            avatarLink: profile.avatarLink,
            name: profile.name,
            birthDate: profile.birthDate,
            gender: profile.gender
        )
    }
}
