//
//  FavoritesEndpoint.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

enum FavoritesEndpoint: Endpoint {
    case favorites
    case add(movieId: String)
    case delete(movieId: String)

    var path: String {
        switch self {
        case .favorites:
            return "/api/favorites"
        case .add(let movieId):
            return "/api/favorites/\(movieId)/add"
        case .delete(let movieId):
            return "/api/favorites/\(movieId)/delete"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .favorites:
            return .get
        case .add:
            return .post
        case .delete:
            return .delete
        }
    }
}
