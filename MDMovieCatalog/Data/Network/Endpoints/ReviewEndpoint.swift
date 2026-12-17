//
//  ReviewEndpoint.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

enum ReviewEndpoint: Endpoint {
    case add(movieId: String, review: ReviewModifyModel)
    case edit(movieId: String, reviewId: String, review: ReviewModifyModel)
    case delete(movieId: String, reviewId: String)

    var path: String {
        switch self {
        case .add(let movieId, _):
            return "/api/movie/\(movieId)/review/add"
        case .edit(let movieId, let reviewId, _):
            return "/api/movie/\(movieId)/review/\(reviewId)/edit"
        case .delete(let movieId, let reviewId):
            return "/api/movie/\(movieId)/review/\(reviewId)/delete"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .add:
            return .post
        case .edit:
            return .put
        case .delete:
            return .delete
        }
    }

    var body: Data? {
        switch self {
        case .add(_, let review), .edit(_, _, let review):
            return try? JSONEncoder().encode(review)
        case .delete:
            return nil
        }
    }
}
