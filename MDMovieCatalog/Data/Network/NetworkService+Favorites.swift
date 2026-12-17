//
//  NetworkService+Favorites.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension NetworkService: FavoritesNetworkProtocol {
    func fetchFavorites(completion: @escaping (Result<MoviesListModel, NetworkServiceError>) -> Void) {
        request(endpoint: FavoritesEndpoint.favorites, completion: completion)
    }

    func addFavorite(movieId: String, completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        requestWithoutResponse(endpoint: FavoritesEndpoint.add(movieId: movieId), completion: completion)
    }

    func deleteFavorite(movieId: String, completion: @escaping (Result<Void, NetworkServiceError>) -> Void) {
        requestWithoutResponse(endpoint: FavoritesEndpoint.delete(movieId: movieId), completion: completion)
    }
}
