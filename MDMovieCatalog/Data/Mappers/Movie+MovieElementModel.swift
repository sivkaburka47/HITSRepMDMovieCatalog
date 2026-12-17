//
//  Movie+MovieElementModel.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 17.12.2026.
//

import Foundation

extension Movie {
    init(from model: MovieElementModel, isFavorite: Bool = false) {
        self.init(
            id: model.id.uuidString,
            title: model.name ?? "",
            coverImageURL: model.poster.flatMap(URL.init(string:)),
            year: model.year,
            country: model.country ?? "",
            genres: model.genres?.compactMap(\.name) ?? [],
            reviews: model.reviews?.map(\.rating) ?? [],
            isFavorite: isFavorite
        )
    }
}
