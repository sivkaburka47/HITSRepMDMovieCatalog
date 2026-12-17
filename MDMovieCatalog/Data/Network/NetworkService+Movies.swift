//
//  NetworkService+Movies.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension NetworkService: MoviesNetworkProtocol {
    func fetchMovies(page: Int, completion: @escaping (Result<MoviesPagedListModel, NetworkServiceError>) -> Void) {
        request(endpoint: MoviesEndpoint.movies(page: page), completion: completion)
    }

    func fetchMovieDetails(id: String, completion: @escaping (Result<MovieDetailsModel, NetworkServiceError>) -> Void) {
        request(endpoint: MoviesEndpoint.details(id: id), completion: completion)
    }

    func searchFilms(filters: FilmSearchFilters, completion: @escaping (Result<FilmSearchByFiltersResponse, NetworkServiceError>) -> Void) {
        request(endpoint: MoviesEndpoint.searchFilms(filters: filters), completion: completion)
    }

    func searchPersons(
        name: String,
        page: Int,
        completion: @escaping (Result<PersonByNameResponsePersonByNameResponse, NetworkServiceError>) -> Void
    ) {
        request(endpoint: MoviesEndpoint.searchPersons(name: name, page: page), completion: completion)
    }
}
