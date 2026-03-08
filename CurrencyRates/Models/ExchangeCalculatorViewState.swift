//
//  ExchangeCalculatorViewState.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/8/26.
//

import Foundation

struct ExchangeCalculatorViewState {
    var fromCurrency: Currency
    var toCurrency: Currency
    var inputAmount: Decimal
    var exchangeRate: ExchangeRate
}
