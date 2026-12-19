//
//  DogAPIService.swift
//  PawHub
//
//  Created by Dias Kadyraly on 18.12.2026.
//

import Foundation

class DogAPIService {
    func fetchBreeds() async throws -> [Breed] {
        let url = URL(
            string: "https://api.thedogapi.com/v1/breeds"
        )!
        
        var request = URLRequest(url: url)
        let apiKey = ProcessInfo.processInfo
            .environment["DOG_API_KEY"] ?? ""

        request.setValue(
            apiKey,
            forHTTPHeaderField: "x-api-key"
        )

        let (data, response) = try await URLSession.shared
            .data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        print("HTTP Status:", httpResponse.statusCode)
        guard httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(
            [Breed].self,
            from: data
        )
    }
}
