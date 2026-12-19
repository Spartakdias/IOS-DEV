//
//  Breed.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import Foundation

struct Breed: Codable {
    let id: String
    let name: String
    let breedGroup: String?
    let referenceImageID: String?
    let temperament: String?
    let lifeSpan: String?
    let weight: Measurement?
    let height: Measurement?
    let bredFor: String?
    let origin: String?
    let image: BreedImage?

    struct Measurement: Codable {
        let metric: String?
        let imperial: String?
    }

    struct BreedImage: Codable {
        let url: String?
    }
    

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case temperament
        case weight
        case height
        case origin
        case image
        case breedGroup = "breed_group"
        case referenceImageID = "reference_image_id"
        case lifeSpan = "life_span"
        case bredFor = "bred_for"
    }

    var imageURL: URL? {
        if let url = image?.url,
           let imageURL = URL(string: url) {
            return imageURL
        }

        guard let referenceImageID else {
            return nil
        }

        return URL(
            string: "https://cdn2.thedogapi.com/images/\(referenceImageID).jpg"
        )
    }
}
