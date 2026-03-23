//
//  ExchangeViewModel.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/9/26.
//

import SwiftUI

enum ActiveAmountField {
    case from
    case to
    case none
}

@MainActor
final class ExchangeViewModel: ObservableObject {
    @Published var rates: [Ticker] = []
    
    @Published var fromAmountText: String = "1"
    @Published var toAmountText: String = "0"
    
    @Published var state = ExchangeCalculatorViewState(
        fromCurrency: .usd,
        toCurrency: .mxn,
        inputAmount: 1,
        exchangeRate: ExchangeRate(
            from: .usd,
            to: .mxn,
            rate: 18.4097))
    
    /// Stores the field currently edited by the user.
    @Published var activeField: ActiveAmountField = .none
    
    private var isUpdatingProgrammatically = false
    
    var textRate: String {
        "1 \(state.fromCurrency.code) = \(formattedRate(state.exchangeRate.rate)) \(state.toCurrency.code)"
    }
    
    private let networkClient: NetworkClientProtocol
    
    var convertedAmountText: String {
        let result = state.inputAmount * state.exchangeRate.rate
        return result.formatted()
    }
    
    
    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
        state.inputAmount = decimalValue(from: fromAmountText) ?? 0
        recalculateToAmount()
    }
    
    
    
    func fetchRates() async {
        do {
            let result = try await networkClient.fetchData()
            //            await MainActor.run {
            rates = result
            updateExchangeRate()
            print(rates)
            //}
            
        } catch {
            print(error)
        }
    }
    
    // formating
    private func formattedRate(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter.string(for: value) ?? "\(value)"
    }
    
    // swap Currencies
    func swapCurrencies() {
        var newState = state
        let oldCurrency = newState.fromCurrency
        newState.fromCurrency = newState.toCurrency
        newState.toCurrency = oldCurrency
        state = newState
        
        state.inputAmount = decimalValue(from: fromAmountText) ?? 0
        updateExchangeRate()
    }
    
    /// Called when the user edits the source amount field.
    func updateFromAmount(from text: String) {
        guard !isUpdatingProgrammatically else { return }
        
        activeField = .from
        fromAmountText = text
        
        var newState = state
        newState.inputAmount = decimalValue(from: text) ?? 0
        state = newState
        
        recalculateToAmount()
    }
    
    /// Called when the user edits the target amount field.
    func updateToAmount(from text: String) {
        guard !isUpdatingProgrammatically else { return }
        
        activeField = .to
        toAmountText = text
        
        guard let toAmount = decimalValue(from: text),
              state.exchangeRate.rate != 0 else {
            var newState = state
            newState.inputAmount = 0
            state = newState
            return
        }
        
        let fromAmount = toAmount / state.exchangeRate.rate
        
        var newState = state
        newState.inputAmount = fromAmount
        state = newState
        
        isUpdatingProgrammatically = true
        fromAmountText = formattedString(from: fromAmount)
        isUpdatingProgrammatically = false
    }
    
    /// Updating text from textfield in Decimal
    //    func updateInputAmount(from text: String) {
    //        var newState = state
    //        newState.inputAmount = Decimal(
    //            string: text.replacingOccurrences(of: ",", with: ".")
    //        ) ?? 0
    //        state = newState
    //    }
    
    /// Extracts target currency code from API book string. Example: "usdc_mxn" -> "MXN".
    private func currencyCode(from book: String) -> String? {
        let parts = book.split(separator: "_")
        guard parts.count == 2 else { return nil }
        return String(parts[1]).uppercased()
    }
    
    /// Converts input string into Decimal.
    private func decimalValue(from text: String) -> Decimal? {
        Decimal(string: text.replacingOccurrences(of: ",", with: "."))
    }
    
    /// Formats Decimal to string for TextField/UI.
    private func formattedString(from value: Decimal) -> String {
        value.formatted()
    }
    
    /// Recalculates target field value from source amount and current rate.
    private func recalculateToAmount() {
        let result = state.inputAmount * state.exchangeRate.rate
        
        isUpdatingProgrammatically = true
        toAmountText = formattedString(from: result)
        isUpdatingProgrammatically = false
    }
    
    /// Finds ticker matching selected target currency.
    private func ticker(for currency: Currency) -> Ticker? {
        rates.first {
            currencyCode(from: $0.book) == currency.code
        }
    }
    
    /// Updates exchange rate in screen state using loaded API data.
    func updateExchangeRate() {
        // USD -> target
        if state.fromCurrency.code == "USD" {
            guard let ticker = ticker(for: state.toCurrency),
                  let rate = Decimal(string: ticker.ask) else {
                return
            }
            
            var newState = state
            newState.exchangeRate = ExchangeRate(
                from: newState.fromCurrency,
                to: newState.toCurrency,
                rate: rate
            )
            state = newState
            recalculateToAmount()
            return
        }
        
        // source -> USD
        if state.toCurrency.code == "USD" {
            guard let ticker = ticker(for: state.fromCurrency),
                  let directRate = Decimal(string: ticker.ask),
                  directRate != 0 else {
                return
            }
            
            let invertedRate = 1 / directRate
            
            var newState = state
            newState.exchangeRate = ExchangeRate(
                from: newState.fromCurrency,
                to: newState.toCurrency,
                rate: invertedRate
            )
            state = newState
            recalculateToAmount()
            return
        }
    }
    
}
    
