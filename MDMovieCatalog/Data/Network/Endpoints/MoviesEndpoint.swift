//
//  MoviesEndpoint.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

enum MoviesEndpoint: Endpoint {
    case movies(page: Int)
    case details(id: String)
    case searchFilms(filters: FilmSearchFilters)
    case searchPersons(name: String, page: Int)

    var host: APIHost {
        switch self {
        case .movies, .details:
            return .kreosoft
        case .searchFilms, .searchPersons:
            return .kinopoisk
        }
    }

    var path: String {
        switch self {
        case .movies(let page):
            return "/api/movies/\(page)"
        case .details(let id):
            return "/api/movies/details/\(id)"
        case .searchFilms:
            return "/api/v2.2/films"
        case .searchPersons:
            return "/api/v1/persons"
        }
    }

    var method: HTTPMethod {
        return .get
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .movies, .details:
            return nil
        case .searchFilms(let filters):
            return filters.queryItems
        case .searchPersons(let name, let page):
            return [
                URLQueryItem(name: "name", value: name),
                URLQueryItem(name: "page", value: String(page))
            ]
        }
    }
}

private extension FilmSearchFilters {
    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "order", value: order.rawValue),
            URLQueryItem(name: "type", value: type.rawValue),
            URLQueryItem(name: "page", value: String(page))
        ]
        countries?.forEach { items.append(URLQueryItem(name: "countries", value: String($0))) }
        genres?.forEach { items.append(URLQueryItem(name: "genres", value: String($0))) }
        if let ratingFrom { items.append(URLQueryItem(name: "ratingFrom", value: String(ratingFrom))) }
        if let ratingTo { items.append(URLQueryItem(name: "ratingTo", value: String(ratingTo))) }
        if let yearFrom { items.append(URLQueryItem(name: "yearFrom", value: String(yearFrom))) }
        if let yearTo { items.append(URLQueryItem(name: "yearTo", value: String(yearTo))) }
        if let imdbId { items.append(URLQueryItem(name: "imdbId", value: imdbId)) }
        if let keyword { items.append(URLQueryItem(name: "keyword", value: keyword)) }
        return items
    }
}
