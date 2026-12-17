//
//  NetworkProtocols.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 31.10.2026.
//

import Foundation

protocol AuthNetworkProtocol {
    func login(credentials: LoginCredentials, completion: @escaping (Result<AuthResponse, NetworkServiceError>) -> Void)
    func register(data: UserRegisterModel, completion: @escaping (Result<AuthResponse, NetworkServiceError>) -> Void)
    func logout(completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
}

protocol MoviesNetworkProtocol {
    func fetchMovies(page: Int, completion: @escaping (Result<MoviesPagedListModel, NetworkServiceError>) -> Void)
    func fetchMovieDetails(id: String, completion: @escaping (Result<MovieDetailsModel, NetworkServiceError>) -> Void)
    func searchFilms(filters: FilmSearchFilters, completion: @escaping (Result<FilmSearchByFiltersResponse, NetworkServiceError>) -> Void)
    func searchPersons(
        name: String,
        page: Int,
        completion: @escaping (Result<PersonByNameResponsePersonByNameResponse, NetworkServiceError>) -> Void
    )
}

protocol FavoritesNetworkProtocol {
    func fetchFavorites(completion: @escaping (Result<MoviesListModel, NetworkServiceError>) -> Void)
    func addFavorite(movieId: String, completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
    func deleteFavorite(movieId: String, completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
}

protocol ProfileNetworkProtocol {
    func fetchProfile(completion: @escaping (Result<ProfileModel, NetworkServiceError>) -> Void)
    func updateProfile(_ profile: ProfileModel, completion: @escaping (Result<Void, NetworkServiceError>) -> Void)
}

protocol ReviewNetworkProtocol {
    func addReview(
        movieId: String,
        review: ReviewModifyModel,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    )
    func editReview(
        movieId: String,
        reviewId: String,
        review: ReviewModifyModel,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    )
    func deleteReview(
        movieId: String,
        reviewId: String,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    )
}
