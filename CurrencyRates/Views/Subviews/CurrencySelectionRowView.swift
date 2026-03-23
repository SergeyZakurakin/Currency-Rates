//
//  CurrencySelectionRowView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI


struct CurrencySelectionRowView: View {
    let currency: String
    let flag: String
    @Binding var amountText: String
    @Binding var showCurrencySheet: Bool
    let field: AmountField
    let focusedField: FocusState<AmountField?>.Binding
    
    var body: some View {
        HStack {
            Image(flag)
                .resizable()
                .scaledToFill()
                .frame(width: 24, height: 24)
                .clipShape(Circle())
            
            Text(currency)
                .font(.messina(.semiBolt, size: 16))
            
            Button {
                showCurrencySheet = true
            } label: {
                Image(systemName: "chevron.down")
                    .foregroundStyle(.black)
            }
            
            Spacer()
            Text(amountText)
                .font(.messina(.semiBolt, size: 16))
        }
        .padding()
        .frame(height: 66)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(.white)
        )
    }
}

#Preview {
    CurrencySelectionRowPreview()
}

private struct CurrencySelectionRowPreview: View {
    
    @State private var showCurrencySheet: Bool = false
    @State private var amountText: String = "18000"
    
    @FocusState private var focusedField: AmountField?
    
    var body: some View {
        CurrencySelectionRowView(
            currency: "MXN",
            flag: "MXN",
            amountText: $amountText,
            showCurrencySheet: $showCurrencySheet,
            field: .to,
            focusedField: $focusedField
        )
        .padding()
        .background(Color.gray.opacity(0.1))
    }
}
