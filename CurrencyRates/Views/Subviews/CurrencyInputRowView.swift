//
//  CurrencyInputRowView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI

struct CurrencyInputRowView: View {
    let currency: String
    let flag: String
    @Binding var amountText: String
    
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
            
            Spacer()
            
            TextField("", text: $amountText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.messina(.semiBolt, size: 16))
                .foregroundColor(.black)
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
    CurrencyInputRowPreview()
}

private struct CurrencyInputRowPreview: View {
    @State private var amount = "9.9997"
    @FocusState private var focusedField: AmountField?
    
    var body: some View {
        CurrencyInputRowView(
            currency: "USD",
            flag: "USD",
            amountText: $amount,
            field: .from,
            focusedField: $focusedField
        )
        .padding()
        .background(Color.gray.opacity(0.1))
    }
}
