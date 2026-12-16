//
//  NetworkService + Auth.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 31.10.2026.
//

import Foundation

extension NetworkService: AuthNetworkProtocol {
    func login(
        credentials: LoginCredentials,
        completion: @escaping (Result<AuthResponse, NetworkServiceError>) -> Void
    ) {
        request(endpoint: AuthEndpoint.login(credentials: credentials), completion: completion)
    }

    func register(
        data: UserRegisterModel,
        completion: @escaping (Result<AuthResponse, NetworkServiceError>) -> Void
    ) {
        request(endpoint: AuthEndpoint.register(data: data), completion: completion)
    }

    func logout(completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        requestWithoutResponse(endpoint: AuthEndpoint.logout, completion: completion)
    }
}
