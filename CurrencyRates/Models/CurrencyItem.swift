//
//  CurrencyItem.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import Foundation

// MARK: - Currency Model
struct CurrencyItem: Identifiable, Hashable {
    let id = UUID()
    let code: String
    let flag: String
}
