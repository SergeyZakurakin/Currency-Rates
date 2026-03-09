//
//  Currency.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import Foundation

// MARK: - Currency Model
struct Currency: Identifiable, Hashable {
    let id = UUID()
    let code: String
    let flag: String
}


extension Currency {
    
    static let usd = Currency(code: "USD", flag: "USD")
    static let ars = Currency(code: "ARS", flag: "ARS")
    static let eur = Currency(code: "EURc", flag: "EURc")
    static let cop = Currency(code: "COP", flag: "COP")
    static let mxn =  Currency(code: "MXN", flag: "MXN")
    static let brl =  Currency(code: "BRL", flag: "BRL")
    
    static let all: [Currency] = [
        .usd, .ars, .eur, .cop, .mxn, .brl
    ]
}
