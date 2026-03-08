//
//  ExchangeRate.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import Foundation

struct ExchangeRate: Hashable {
    let from: Currency
    let to: Currency
    let rate: Decimal
}
