//
//  ExchangeView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/6/26.
//

import SwiftUI

// MARK: - Exchange Calculator Screen
struct ExchangeView: View {
    @StateObject private var vm = ExchangeViewModel()
    
    @State private var currencyAmount: String = "9.999"
    @State private var showCurrencySheet = false
    @State private var selectedCurrency: Currency = .mxn
    
    @State private var state = ExchangeCalculatorViewState(
        fromCurrency: .usd,
        toCurrency: .mxn,
        inputAmount: 1,
        exchangeRate: ExchangeRate(
            from: .usd,
            to: .mxn,
            rate: 18.4097))
    
    init(vm: ExchangeViewModel = ExchangeViewModel()) {
           _vm = StateObject(wrappedValue: vm)
       }
    
    private var convertedAmountText: String {
        let result = state.inputAmount * state.exchangeRate.rate
        return result.formatted()
    }
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Exchange calculator")
                    .font(.messina(.bold, size: 30))
               
                Text("1 \(state.fromCurrency.code) = \(state.exchangeRate.rate) \(state.toCurrency.code)")
                     
                    .foregroundStyle(.green)
                    .font(.messina(.semiBolt, size: 16))
                
                ZStack {
                    VStack(spacing: 16) {
                        CurrencyInputRowView(
                            currency: state.fromCurrency.code,
                            flag: state.fromCurrency.flag,
                            text: $currencyAmount)
                        
                        CurrencySelectionRowView(
                            currency: state.toCurrency.code,
                            flag: state.toCurrency.flag,
                            amount: convertedAmountText,
                            showCurrencySheet: $showCurrencySheet)
                    }
                    
                    Button {
                        swipeCurrency()
                    } label: {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Color.green)
                            .clipShape(Circle())
                            .background(
                                Circle()
                                    .fill(Color(red: 244/255, green: 244/255, blue: 244/255))
                                    .frame(width: 40, height: 40)
                            )
                    }
                }
                .padding(.top, 24)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 100)
        }
        
        .task {
                await vm.fetchRates()
            
        }
        
        .onChange(of: currencyAmount) { _, newValue in
            state.inputAmount = Decimal(string: newValue.replacingOccurrences(of: ",", with: ".")) ?? 0
        }
        
        .sheet(isPresented: $showCurrencySheet) {
            CurrencySheetView(
                selectedCurrency: $state.toCurrency,
                hiddenCurrency: state.fromCurrency)
                .presentationDetents([.height(406)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }
    
    private func swipeCurrency() {
        let oldCurrency = state.fromCurrency
        state.fromCurrency = state.toCurrency
        state.toCurrency = oldCurrency
        
        state.exchangeRate = ExchangeRate(
            from: state.fromCurrency,
            to: state.toCurrency,
            rate: state.exchangeRate.rate)
    }
}

#Preview {
    ExchangeView(
        vm: ExchangeViewModel(networkClient: MockNetworkClient())
    )
}



