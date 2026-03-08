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
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(flag)
                .resizable()
                .scaledToFill()
                .frame(width: 24, height: 24)
                .clipShape(Circle())
            
            Text(currency)
            
            Spacer()
            
            TextField("", text: $text)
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
    @Previewable @State var currencyAmount = "9.9997"
    CurrencyInputRowView(currency: "USD", flag: "USD", text: $currencyAmount)
    
    
}
