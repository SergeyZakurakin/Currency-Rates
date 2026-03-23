//
//  ExchangeView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/6/26.
//

import SwiftUI

enum AmountField: Hashable {
    case from
    case to
}

// MARK: - Exchange Calculator Screen
@MainActor
struct ExchangeView: View {
    @State private var currencyAmount: String = "1"
    @State private var showCurrencySheet = false
    //    @State private var selectedCurrency: Currency = .mxn
    
    @StateObject private var vm: ExchangeViewModel
    
    @FocusState private var focusedField: AmountField?
    
    init(vm: ExchangeViewModel? = nil) {
        _vm = StateObject(wrappedValue: vm ?? ExchangeViewModel())
    }
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Exchange calculator")
                    .font(.messina(.bold, size: 30))
                
                Text(vm.textRate)
                    .foregroundStyle(.green)
                    .font(.messina(.semiBolt, size: 16))
                
                ZStack {
                    VStack(spacing: 16) {
                        CurrencyInputRowView(
                            currency: vm.state.fromCurrency.code,
                            flag: vm.state.fromCurrency.flag,
                            amountText: $vm.fromAmountText,
                            field: .from,
                            focusedField: $focusedField
                        )
                        .onChange(of: vm.fromAmountText) { _, newValue in
                            guard focusedField == .from else { return }
                            vm.updateFromAmount(from: newValue)
                        }
                        
                        CurrencySelectionRowView(
                            currency: vm.state.toCurrency.code,
                            flag: vm.state.toCurrency.flag,
                            amountText: $vm.toAmountText,
                            showCurrencySheet: $showCurrencySheet,
                            field: .to,
                            focusedField: $focusedField
                        )
                        .onChange(of: vm.toAmountText) { _, newValue in
                            guard focusedField == .to else { return }
                            vm.updateToAmount(from: newValue)
                        }
                    }
                    
                    Button {
                        vm.swapCurrencies()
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
        
        
        .onChange(of: vm.state.fromCurrency) { _, _ in
            vm.updateExchangeRate()
        }
        .onChange(of: vm.state.toCurrency) { _, _ in
            vm.updateExchangeRate()
        }
        
        .sheet(isPresented: $showCurrencySheet) {
            CurrencySheetView(
                selectedCurrency: $vm.state.toCurrency,
                hiddenCurrency: vm.state.fromCurrency)
            .presentationDetents([.height(406)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
        }
    }
}

#Preview {
    ExchangeView(
        vm: ExchangeViewModel(networkClient: MockNetworkClient())
    )
}



