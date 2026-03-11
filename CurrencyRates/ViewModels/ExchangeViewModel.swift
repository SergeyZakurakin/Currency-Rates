//
//  ExchangeViewModel.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/9/26.
//

import SwiftUI

//@MainActor
class ExchangeViewModel: ObservableObject {
    @Published var rates: [Ticker] = []
    
    
    private let networkClient: NetworkClientProtocol
    
    
    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
    }
    
    
    func fetchRates() async {
        do {
            let result = try await networkClient.fetchData()
            await MainActor.run {
                rates = result
                print(rates)
            }
               
            } catch {
                print(error)
            }
        }
    }
