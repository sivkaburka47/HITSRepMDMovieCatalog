//
//  AppDependency.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 18.12.2026.
//

import Foundation

protocol HasAuthService {
    var authService: AuthServiceProtocol { get }
}

protocol HasMoviesService {
    var moviesService: MoviesNetworkProtocol { get }
}

protocol HasFavoritesService {
    var favoritesService: FavoritesNetworkProtocol { get }
}

protocol HasProfileService {
    var profileService: ProfileNetworkProtocol { get }
}

protocol HasReviewService {
    var reviewService: ReviewNetworkProtocol { get }
}

final class AppDependency {
    private let networkService: NetworkService
    private let authServiceInstance: AuthService

    init() {
        let keyChainService = KeyChainService()
        let networkSession = URLSessionWrapper()
        let kinopoiskAPIKey = Bundle.main.object(forInfoDictionaryKey: "KinopoiskAPIKey") as? String ?? ""

        networkService = NetworkService(session: networkSession, kinopoiskAPIKey: kinopoiskAPIKey)
        authServiceInstance = AuthService(authService: networkService, keychainService: keyChainService)
        networkService.tokenRefresher = authServiceInstance
    }
}

extension AppDependency: HasAuthService {
    var authService: AuthServiceProtocol {
        authServiceInstance
    }
}

extension AppDependency: HasMoviesService {
    var moviesService: MoviesNetworkProtocol {
        networkService
    }
}

extension AppDependency: HasFavoritesService {
    var favoritesService: FavoritesNetworkProtocol {
        networkService
    }
}

extension AppDependency: HasProfileService {
    var profileService: ProfileNetworkProtocol {
        networkService
    }
}

extension AppDependency: HasReviewService {
    var reviewService: ReviewNetworkProtocol {
        networkService
    }
}
