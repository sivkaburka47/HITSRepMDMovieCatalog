//
//  NetworkService+Review.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension NetworkService: ReviewNetworkProtocol {
    func addReview(
        movieId: String,
        review: ReviewModifyModel,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    ) {
        requestWithoutResponse(endpoint: ReviewEndpoint.add(movieId: movieId, review: review), completion: completion)
    }

    func editReview(
        movieId: String,
        reviewId: String,
        review: ReviewModifyModel,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    ) {
        requestWithoutResponse(
            endpoint: ReviewEndpoint.edit(movieId: movieId, reviewId: reviewId, review: review),
            completion: completion
        )
    }

    func deleteReview(
        movieId: String,
        reviewId: String,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    ) {
        requestWithoutResponse(endpoint: ReviewEndpoint.delete(movieId: movieId, reviewId: reviewId), completion: completion)
    }
}
