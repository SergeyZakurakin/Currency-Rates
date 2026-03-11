//
//  NetworkClient.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/8/26.
//

import Foundation

enum NetworkError: Error, LocalizedError {
    
    case badURL
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError
    case noData
    
    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .decodingError:
            return "Failed to decode server data"
        case .noData:
            return "No data received"
        }
    }
}

protocol NetworkClientProtocol {
    func fetchData() async throws -> [Ticker]
}

final class MockNetworkClient: NetworkClientProtocol {
    
    func fetchData() async throws -> [Ticker] {
        [
            Ticker(
                ask: "1459.23",
                bid: "1454.19",
                book: "usdc_ars"
            ),
            
            Ticker(
                ask: "3802.98",
                bid: "3761.83",
                book: "usdc_cop"
            ),
            
            Ticker(
                ask: "17.70",
                bid: "17.69",
                book: "usdc_mxn"
            ),
            
            Ticker(
                ask: "5.20",
                bid: "5.15",
                book: "usdc_brl"
            )
        ]
    }
}

final class NetworkClient: NetworkClientProtocol {
    
    private var urlString: String {
        "https://api.dolarapp.dev/v1/tickers?currencies=MXN,ARS,USD,COP,BRL"
    }
    
    func fetchData() async throws -> [Ticker] {
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.badURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        print("STATUS:", httpResponse.statusCode)
        print("URL:", url.absoluteString)
        print("BODY:", String(data: data, encoding: .utf8) ?? "empty")
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            
        }
        do {
            let decoded = try JSONDecoder().decode([Ticker?].self, from: data)
            return decoded.compactMap { $0 }
        } catch {
            throw NetworkError.decodingError
        }
    }
}


struct RatesResponse: Decodable {
    let tickers: [Ticker]
}

struct Ticker: Decodable {
    let ask: String
    let bid: String
    let book: String
}



