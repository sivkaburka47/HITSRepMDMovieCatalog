//
//  NetworkService+Profile.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension NetworkService: ProfileNetworkProtocol {
    func fetchProfile(completion: @escaping (Result<ProfileModel, NetworkServiceError>) -> Void) {
        request(endpoint: ProfileEndpoint.profile, completion: completion)
    }

    func updateProfile(_ profile: ProfileModel, completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        requestWithoutResponse(endpoint: ProfileEndpoint.update(profile: profile), completion: completion)
    }
}
