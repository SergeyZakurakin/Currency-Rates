//
//  ExchangeCalculatorView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/6/26.
//

import SwiftUI

// MARK: - Exchange Calculator Screen
struct ExchangeCalculatorView: View {
    @State private var currencyAmount: String = "9.999"
    @State private var showCurrencySheet = false
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Exchange calculator")
                    .font(.messina(.bold, size: 30))

                Text("1 USDc = 18.4097 MXN")
                    .foregroundStyle(.green)
                    .font(.messina(.semiBolt, size: 16))
                
                ZStack {
                    VStack(spacing: 16) {
                        CurrencyInputRowView(currency: "USD", flag: "USD", text: $currencyAmount)
                        
                        CurrencySelectionRowView(flag: "MXN", showCurrencySheet: $showCurrencySheet)
                    }
                    
                    Button {
                        // TODOO
                        //add change logic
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
        .sheet(isPresented: $showCurrencySheet) {
            CurrencySheetView()
                .presentationDetents([.height(406)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }
}

#Preview {
    ExchangeCalculatorView()
}



