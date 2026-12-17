//
//  ProfileEndpoint.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

enum ProfileEndpoint: Endpoint {
    case profile
    case update(profile: ProfileModel)

    var path: String {
        return "/api/account/profile"
    }

    var method: HTTPMethod {
        switch self {
        case .profile:
            return .get
        case .update:
            return .put
        }
    }

    var body: Data? {
        switch self {
        case .profile:
            return nil
        case .update(let profile):
            return try? JSONEncoder().encode(profile)
        }
    }
}
