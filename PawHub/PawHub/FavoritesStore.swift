//
//  FavoritesStore.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import Foundation

final class FavoritesStore {

    static let shared = FavoritesStore()

    private let key = "favoriteBreeds"

    private init() {}

    var favorites: [Breed] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let breeds = try? JSONDecoder().decode(
                [Breed].self,
                from: data
              ) else {
            return []
        }

        return breeds
    }

    func isFavorite(_ breed: Breed) -> Bool {
        favorites.contains { $0.id == breed.id }
    }

    func toggle(_ breed: Breed) {
        var breeds = favorites

        if let index = breeds.firstIndex(
            where: { $0.id == breed.id }
        ) {
            breeds.remove(at: index)
        } else {
            breeds.append(breed)
        }

        if let data = try? JSONEncoder().encode(breeds) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
