//
//  CurrencySheetView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI



// MARK: - Currency Selection Sheet
struct CurrencySheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: Currency
    
    let currencyItem : [Currency] = Currency.all
    
    let hiddenCurrency: Currency
    
    private var availableCurrencies: [Currency] {
        currencyItem.filter { $0.code != hiddenCurrency.code }
    }
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            VStack {
                HStack {
                    Text("Choose currency")
                        .font(.messina(.bold, size: 24))
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.black)
                            .font(.system(size: 20))
                    }
                }
                
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(availableCurrencies) { item in
                            HStack {
                                Image(item.flag)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 24, height: 24)
                                    .padding(8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.gray.opacity(0.1))
                                    )
                                
                                Text(item.code)
                                    .font(.messina(.semiBolt, size: 16))
                                
                                Spacer()
                                
                                Image(systemName: selectedCurrency.code == item.code ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 20))
                                    .foregroundStyle(selectedCurrency.code == item.code ? .green : .gray)
                            }
                            .onTapGesture {
                                selectedCurrency = item
                                dismiss()
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                    )
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    CurrencySheetPreview()
}

private struct CurrencySheetPreview: View {
    @State private var selectedCurrency: Currency = .mxn
    @State private var hiddenCurrency: Currency = .usd

    var body: some View {
        CurrencySheetView(selectedCurrency: $selectedCurrency, hiddenCurrency: hiddenCurrency)
    }
}
