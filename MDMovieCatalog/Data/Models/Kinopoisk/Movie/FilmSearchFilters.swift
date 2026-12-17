//
//  FilmSearchFilters.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

struct FilmSearchFilters {
    var countries: [Int]? = nil
    var genres: [Int]? = nil
    var order: FilmSearchOrder = .rating
    var type: FilmSearchType = .all
    var ratingFrom: Double? = nil
    var ratingTo: Double? = nil
    var yearFrom: Int? = nil
    var yearTo: Int? = nil
    var imdbId: String? = nil
    var keyword: String? = nil
    var page: Int = 1
}
