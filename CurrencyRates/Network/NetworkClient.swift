//
//  NetworkClient.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/8/26.
//

import Foundation

protocol NetworkClientProtocol {
    func fetchdata() async throws -> RatesResponse
}


class MockNetworkClient: NetworkClientProtocol {
    func fetchdata() async throws -> RatesResponse {
        RatesResponse(tickers: [
            Ticker(currency: "MXN", price: 18.4097),
            Ticker(currency: "ARS", price: 873.25)
        ])
    }
}

final class NetworkClient: NetworkClientProtocol {
    
    func fetchdata() async throws -> RatesResponse {
        let url = "https://api.dolarapp.dev/v1/tickers?currencies=MXN,ARS"
        
        guard let url = URL(string: url) else {
            throw URLError(.badURL)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  200...299 ~= httpResponse.statusCode else {
                throw URLError(.badServerResponse)
            }
            return try JSONDecoder().decode(RatesResponse.self, from: data)
        } catch {
            throw URLError(.badServerResponse)
        }
    }
}

struct RatesResponse: Decodable {
    let tickers: [Ticker]
}

struct Ticker: Decodable {
    let currency: String
    let price: Decimal
}



